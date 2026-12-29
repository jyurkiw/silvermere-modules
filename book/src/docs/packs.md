# Packs

A pack is a folder of Lua scripts with a `pack.toml` at its top. On a server it lives under `scripts/packs/<name>/`. In this repository, each pack sits in a folder for its kind: `abilities`, `classes`, `items`, `monsters`, `quests`, `races`, `systems`, `tools` or `zones` (the [README](https://github.com/jyurkiw/silvermere-modules#layout) says which goes where). A pack may sit deeper in its kind's folder, as the spells do (`abilities/spells/invisibility`), but never inside another pack. Pack names use underscores.

```text
classes/warden/
├── pack.toml          # the manifest
├── warden.lua         # the scripts: every *.lua file loads, in path order
├── tame.lua
├── companion.lua
├── design/warden.md   # the design notes (not loaded)
└── tests/             # the pack's tests (not loaded; see Testing a pack)
```

## The manifest

```toml
name = "warden"                 # must be the folder's name
version = "0.1.0"
description = "The Warden: a fighter who tames the beasts around it"
requires = ">=1"                # the script API versions it works with
depends = [                     # other packs it needs, and where to get them
  { name = "pets", source = "jyurkiw/silvermere-modules:systems/pets" },
]
origin = "github.com/jyurkiw/silvermere-modules"   # the repository that publishes it

[settings]                      # the pack's own numbers, any TOML
rest_multiplier = 3
[settings.tame]
base_pct = 50
```

- **`requires`** must include the server's script API version (1). `">=1, <3"` gives a range.
- **`depends`** names packs that must be installed too, and `scripts install` brings them along. It looks for each one beside the pack first (in the same folder of the repository), then at the entry's `source`. A plain name (`depends = ["pets"]`) finds only a pack beside it, so give a `source` for any pack in another folder, as the Warden does for `pets`.
- **`origin`** names the repository that publishes the pack: `host/path`, with no `https://` and no `.git`. Every pack here has `origin = "github.com/jyurkiw/silvermere-modules"`. A pack published elsewhere names its own home (`bitbucket.org/them/their-mods`), and a copy or fork keeps the original's. The server only records it for now; it's meant to tell apart two authors' packs with the same name (silvermere-lua's [design/pack-namespaces.md](https://github.com/jyurkiw/silvermere-lua/blob/main/design/pack-namespaces.md)).
- **`[settings]`** is the pack's own configuration. A script reads it with `sm.settings()`, which returns a fresh Lua table each call. A sysop tunes a pack by editing these numbers, without touching its scripts. The change takes a restart.

The server checks every manifest before any script runs. A missing `pack.toml`, a `name` that isn't the folder, an unmet `requires`, a missing dependency or a field the server doesn't know stops the start and names the pack.

## Which servers can run these packs

A server refuses a `pack.toml` field it doesn't know, so a new manifest field needs a server that knows it, and `requires` (the script API version) doesn't cover that. Check this list before adding a field:

| A pack that uses... | needs silvermere |
|---|---|
| `requires = ">=1"`: script API 1 | any release with packs |
| `origin` | the release after 1.2.0. 1.2.0 and earlier refuse it: `unknown field origin` |

Finding packs with `silvermere scripts search`, and packs deeper in a kind's folder, also need the release after 1.2.0.

## Names belong to their pack

Scripts give their new records names: `sm.id.item('throwing_axe')`. Inside a pack, the name is the pack's own. In `scripts/ids.lock` it's `armsman_weapons:throwing_axe`, so two packs can each have a `throwing_axe`. To name another pack's record, give it in full: `sm.id.item('armsman_weapons:mjolnir')`.

A name gets its number the first time it's used: classes from 16, items from 9000, shops from 900, spells from 2000, text blocks and messages from 20000. A new map (`sm.id.map`) gets the first map number nothing uses, from 18, and a new room the next free number on its map, written `map/room` in the lock. The number never changes after that, because characters store their class and items by number. Commit `ids.lock` with the scripts.

Saved values are the pack's own in the same way. `sm.saved(p).tactic` in the `armsman` pack is stored as `armsman:tactic`.

## Library packs and commons

A library pack has no game of its own: other packs `sm.require` its files and list it in `depends`. [help_format](https://github.com/jyurkiw/silvermere-modules/tree/main/tools/help_format) is one (the stock HELP box), and **commons** is the shared one: the friendly API over silvermere's hooks and calls, so the engine keeps only the ways in and each pack doesn't write its own.

A helper more than one pack could use goes in commons, not in the pack that first needs it, and that pack depends on commons. That keeps the server small, since a new behaviour is Lua over the hooks the engine already has.

**Build modules with commons' builders, not longhand.** A run of rooms goes through `commons.rooms`, a monster through `commons.monsters`. Where no builder fits, add one to commons rather than writing every definition out in the pack. The [function reference](api/commons.md) has an entry for each helper, and [every field of the builders](api/commons-builders.md).

```toml
depends = [
  { name = "commons", source = "jyurkiw/silvermere-modules:systems/commons" },
]
```

```lua
local commons = sm.require('packs.commons.commons').at_least(1)
```

- `commons.at_least(n)` stops the pack loading, with a clear error, on a server whose commons is older than the one it was written for. `commons.VERSION` goes up only when a helper changes in a way that breaks its callers.
- Its helpers are grouped by area, each reached as `commons.<area>`.
- **`commons.combat`**: lucky crits and sure blows, on silvermere's roll hooks.
  - `combat.lucky_crits(function(attacker, defender, r) return n end)`, at load: a critical's damage is rolled `n` times (at most 5) and the best kept. `nil` or 1 leaves the blow as the game rolls it.
  - `combat.sure_blows(function(attacker, defender, r) return chance end)`, at load: a flat chance to land (0-100) in place of the game's, and no dodge. `nil` leaves the blow alone.
  - `combat.extra_blow(p, { target = m, hit_chance = 95, crit_rolls = 2, ... })`: `p:extra_blow` with a sure and a lucky option for that blow alone. A pack that only does this calls `combat.use()` at load.
  - The answers are asked for every blow, a player's, a monster's and a script's extra blow, with the roll hook's `r` (`r.move`, `r.extra`), so each picks its own blows.
- **`commons.races`**: `races.counts_as(race, like)`, at load: a pack's race passes the stock text scripts' lines for a stock race, such as the Mystics' fighting forms.
- **`commons.powers`**: the spellbook listed as the stock SPELLS and POWERS list it, over silvermere's read-only `p:book()`.
  - `powers.show(p, 'jutsu')` sends "You have the following jutsu:", the columns (Kai for a Kai class, Mana for any other) and a row a power, or "You have no jutsu.". Left out, the name is the stock one, `powers` or `spells`. It doesn't refuse the wrong class as the stock commands do: the pack's command decides.
  - `powers.lines(p, what)` gives the same lines, for a pack that adds to them before sending each with `p:tell`.
- **`commons.walk`**: walks, over silvermere's `m:walk`, `p:walk` and `sm.room.exits`.
  - `walk.monster(m, dir, { forced, quiet, followers, on_done })`: `dir` is a direction, a list of them tried in order, or `'random'`, every exit of the monster's room in an order from `math.random` (so it follows the rng_guard pack).
  - `walk.player(p, dir, { on_done })`.
  - Each answers `true` and the way it went, or `false` and why not, and gives the same to `on_done`. In a blow's hooks, where the engine's walks can't run, the walk is handed to `sm.after_blow`: it answers `nil` and is made once the blow is over, its answer going to `on_done`. That's how a `blow` hook throws the foe out of the room after the hit lands.
  - `walk.way_back(from, to)`: the direction out of room `to` that leads to room `from` (each `{ map = n, room = n }`), or `nil` (exits needn't go both ways). `walk.shuffled_exits(map, room)`: a room's exits in a random order.
- **`commons.lairs`**: lairs with a budget, that have more in them the more characters walk in.
- **`commons.spawns`**: a room's own list of monsters, over silvermere's room `tick` hook and `sm.room.spawn`.
  - `spawns.room{ map = m, room = r, monsters = { 50, 6, { 18, weight = 3 } }, max = 5 }`, at load: each combat round, while a player is in the room, it spawns from the list, by weight, until the room holds `max` wild monsters. `rooms = { ... }` gives several rooms, each filled on its own.
  - `per_player = true` fills to one monster a player instead, from `min` (1 when left out) to `max`, as an arena does. `per_round` (1) is the most it spawns in a round, `chance` (100) the percent a round spawns at all, and `delay = true` waits out the room's `regendelay` after a kill, which it skips otherwise.
  - `always = { ENGINEER }` names monsters the room keeps one of each: while there's room, each it has none of is spawned before the list's random ones. An engineer among soldiers.
  - Every wild monster in the room counts toward `max`, the list's or not. A room nobody is in doesn't tick, so it fills when a player walks in.
  - It spawns through the game's generator, so the room's `maxmonsters`, its area limit and each kind's alive limit still hold. A room that spawns only from its list sets `maxlevel = 0` (no stock spawns) and `maxmonsters` to at least `max`.
  - `spawns.pick(list)` is one number from a list like `monsters`, by weight.
- **`commons.rooms`**: a zone's rooms as a graph, so paths can branch, loop and meet. The builders only add to the graph, and `define` defines it.
  - `local g = rooms.graph()` starts one.
  - `rooms.path(g, { path = { rooms.W, rooms.NW, ... }, origin, path_id_base = 'trade_road_%d', path_map_name, path_addendum_list, room_blueprints })` adds one room a step, each joined both ways to the one before and the one after. An `origin` in the graph (added before or after the path) makes it a branch, and a `to` in the graph ends it there, joined both ways, closing a loop (the last direction is the step into `to`).
  - `rooms.existing(g, 'gate', { map = 1, room = 47 }, fields)` adds a stock room, so paths start or end at it and get exits both ways. `define` changes it (`change`), adding only the graph's exits and `fields`, and its own exits stay. The [Old Trade Road tutorial](../tutorials/old-trade-road.md#8-a-zone-as-a-graph-with-commons) joins the city's gate this way.
  - `rooms.link(g, from, dir, to)` joins two rooms both ways, and `rooms.room(g, { id, ... })` adds a room of its own.
  - A single room in the middle of a path is `path_room_list = { [12] = { id, name, desc, ... } }` on the path: it takes nothing of the path's, and an addendum, spawn or handler keyed to its number stops the load. Or end one path in the room with `to` and start the next from it, with `path_id_start = 13` to carry the numbering on.
  - `rooms.door{ gate, lock, bonus, open_steps, key }` is a door or gate, the same door from both rooms: on a link (`{ exit = rooms.door{...} }`), into a path's room (`path_exit_list = { [5] = rooms.door{...} }`) or into a side room (`via`).
  - `rooms.command_exit{ words, you, leave, arrive, back }` is an exit taken by its words, never listed, like the Darkwood's GO PATH: a Text exit, given wherever a door is. Its way back is plain unless `back` is another command exit.
  - `rooms.side_room(g, from, dir, { id, ... })` adds one room off a room in the graph, which gets the exit into it while the new room gets the way back. An exit `from` already has stops the load.
  - A room's own hooks are `on = { tick = fn, after_enter = fn, ... }` in a room's spec, and `path_handler_list = { [5] = { ... } }` by step on a path.
  - A room's own commands are `commands = { jump = { usage, ways = { east = { to, you, room, arrive } } } }` in its spec: a word only that room answers, taking the player to one room or one of several by `weight`.
  - `rooms.spawn_group{ group = 'Wanderer', minlevel, maxlevel, maxmonsters, regendelay, genmonster }` and `rooms.lair{ ..., maxmonsters }` are what a room spawns through the game's spawner: a monster type, by name or number, and a band of `genindex`. `rooms.lair{ type = 'arena-spawn', monsters = { ... }, always, min, max, per_round, regendelay }` is a lair filled from a list, one monster a player, like an arena: `define` registers its tick hook through `commons.spawns`. Give one as `spawn` on a room, on `rooms.existing`, on a whole path, or for one step in a path's `path_spawn_list = { [17] = rooms.lair{...} }`. They're checked when called.
  - `rooms.define(g, { pack, map })` defines every room. Each description comes from the shared base, the step's addendum and a sentence naming every exit the room ended up with, a junction's branch included.
  - `rooms.build_room_desc(opts)` writes one such description, and `rooms.room_blueprint_factory(base)` copies a base's description fields for it. `rooms.N` ... `rooms.D` are the directions and `rooms.BACK[dir]` the opposite of each.
- **`commons.monsters`**: a basic monster in one call.
  - `monsters.build_monster{ pack, id, name, ..., attacks = { { name, verb, miss_verb, pct, ... } }, arrive, death, names, greeting, answers }` defines the monster and writes and defines each message and text block it names: each attack's hit, turned and missed lines from its verbs, the arrival and death lines, the name list and the talk block. Other fields go to `sm.define.monster` as they are. Returns the monster's number.
  - `monsters.attack_texts(verb, miss_verb)` and `monsters.name_list(names)` are the pieces it builds with. The [monster tutorial](../tutorials/monsters.md#13-the-same-thief-with-commons) builds its orc thief both ways.
- **`pack`** is required by `rooms.define` and `monsters.build_monster`: the server names a record after the pack whose file calls `sm.define`, which for a builder is commons, so the builder writes each name in full (`old_trade_road:trade_road_1`) to make the records the calling pack's own.
- It registers no hook of its own: installed alone, it changes nothing in the game. A helper does something only when a pack calls it.

## Installing a pack

```bash
silvermere scripts install jyurkiw/silvermere-modules:classes/warden   # brings pets and help_format
silvermere scripts list
silvermere scripts update warden
silvermere scripts remove warden
```

The part after `:` is the pack's folder in the repository. The [README](https://github.com/jyurkiw/silvermere-modules#installing) has the command for every pack here. `install` downloads the pack (and what it depends on), checks it as `scripts check` would, and writes `scripts/packs.lock` and `scripts/ids.lock`. If anything fails, nothing changes. Restart the server to load it.

Scripts are off until `scripts.enabled = true` in `silvermere.toml`. Check a server's scripts without starting it:

```bash
silvermere scripts check --dir scripts
```

More: silvermere-lua's [Packs](https://github.com/jyurkiw/silvermere-lua/blob/main/docs/scripting.md#packs) and [Installing packs](https://github.com/jyurkiw/silvermere-lua/blob/main/docs/scripting.md#installing-packs).
