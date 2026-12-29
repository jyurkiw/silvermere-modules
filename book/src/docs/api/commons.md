# commons: combat, walks, spawns, powers, races

`commons` is the pack of shared helpers. Put it in your `depends`, and require it once at the top of the file:

```toml
depends = [
  { name = "commons", source = "jyurkiw/silvermere-modules:systems/commons" },
]
```

```lua
local commons = sm.require('packs.commons.commons').at_least(2)
```

It does nothing by itself: a helper acts only when a pack calls it. Its room and monster builders have [a page of their own](commons-builders.md).

### `commons.at_least(version)`

Returns commons, or stops your pack loading with a clear error when the server's commons is older than `version`. `commons.VERSION` is the number it checks. It goes up only when a helper changes in a way that breaks its callers.

## `commons.combat`

Lucky criticals and sure blows. The two registering functions are called at load.

### `combat.lucky_crits(fn)`

Rolls a critical's damage more than once and keeps the best.

- **`fn(attacker, defender, r)`** returns how many times to roll, 1 to 5, or `nil` to leave the blow alone. `r.move` is the blow's kind, and `r.extra` is `true` for a script's extra blow.
- **It's asked for every critical in the game,** monsters' too, so check who is striking.
- **When several packs answer,** the highest counts.

```lua
commons.combat.lucky_crits(function(attacker, defender, r)
  if attacker.class_name == 'Armsman' and r.move == 'attack' then return 2 end
end)
```

### `combat.sure_blows(fn)`

Gives a blow a flat chance to land, whatever the armour, and no dodge.

- **`fn(attacker, defender, r)`** returns the chance, 0 to 100, or `nil` to leave the blow alone. The highest answer counts.

### `combat.extra_blow(p, opts)`

[`p:extra_blow`](players.md#pextra_blow--) with two more fields, for this blow only. It returns the same.

| Field | What it is |
|---|---|
| `hit_chance` | 0 to 100: a sure blow at this chance. |
| `crit_rolls` | 1 to 5: how many times a critical's damage is rolled. |

Your pack must call `combat.use()` at load (or register an answer), or these fields are an error.

```lua
commons.combat.use()

sm.command{ word = 'lunge', run = function(p)
  local m = p.target and sm.monster(p.target)
  if not m then p:tell('You are not fighting anyone.') return end
  local r = commons.combat.extra_blow(p, { target = m, hit_chance = 95, dealt_pct = 50 })
  if r.killed then p:tell('Your lunge finishes it!') end
end }
```

`p.target` is the monster's id, not a handle, so `sm.monster` turns it into one. The lunge lands 95 times in 100 and does half damage.

### `combat.use()`

Puts the hooks `extra_blow` needs in place. Call it at load. **Returns** `commons.combat`.

## `commons.walk`

Walks that work from any hook. The engine's own [`m:walk`](monsters.md#mwalkdirection-opts) and [`p:walk`](players.md#pwalkdirection) can't run inside a blow, so these wait until the blow is over.

### `walk.monster(m, dir, opts)`

| Argument | What it is |
|---|---|
| `dir` | A direction, a list tried in order, or `'random'`: every exit of its room, in a random order. |
| `opts.forced`, `opts.quiet`, `opts.followers` | As [`m:walk`](monsters.md#mwalkdirection-opts)'s. |
| `opts.on_done` | `function(ok, why)`, called once the walk is made: `true` and the way it went, or `false` and why not. |

- **Returns** what `on_done` gets. In a blow's hook it returns `nil`, as the walk hasn't happened yet, so use `on_done` there.
- **Tier:** any, but in a Blow hook the walk itself comes after the blow.

```lua
-- a critical hit throws the monster out of the room
sm.on('blow', function(attacker, defender, b, move)
  if attacker.class_name ~= 'Kensei' or not b.critical then return end
  commons.walk.monster(defender, 'random', { forced = true, quiet = true,
    on_done = function(ok, way)
      if ok then attacker:tell('You hurl it ' .. way .. '!') end
    end })
end)
```

`quiet` leaves out "the orc leaves to the north", so the pack's own line is the only one. `on_done` tells the player only when it really went.

### `walk.player(p, dir, opts)`

The same for a player: one direction, and only `on_done` in `opts`.

### `walk.way_back(from, to)`

The direction that leads out of room `to` back to room `from`, each `{ map = n, room = n }`, or `nil`: not every exit goes both ways. **Tier:** any.

### `walk.shuffled_exits(map, room)`

A list of a room's exit directions, in a random order. **Tier:** any.

## `commons.lairs`

Lairs that grow with the characters who walk in.

### `lairs.lair{ ... }`

Makes a room a lair with a budget. The first character who walks in finds up to `most` monsters, and each one after that brings more, once a cooldown. Each monster takes its cost from the budget. Called at load, once for a room.

The fields are `map` and `room`, and those of [`rooms.lair { type = 'budget' }`](commons-builders.md#lairs-with-a-budget) but `type` and `group`. In `band`, `group` is a number here.

```lua
commons.lairs.lair{ map = MAP, room = HOLE,
  monsters = { { TRIBESMAN, weight = 3 }, { SHAMAN, most = 1 } }, most = 2 }
```

The names are kinds' numbers the pack looked up. For a room you make, `rooms.lair` does this for you. For one of the game's own, set `maxlevel = 0` in the room, or the game goes on making monsters there too.

### `lairs.cost(kind, formula)`

What a kind of monster costs, by its number, with `formula` in place of any of the usual numbers (or `nil`). **Returns** the cost, the rounds it lasts and its damage a round, or `nil` for a kind there isn't. **Tier:** any, but not at load: there are no monsters then.

### `lairs.worth(kind, { ... })`

Says what a kind of monster is worth beyond its record, for its cost in every lair. Called at load, once for a kind.

| Field | What it is |
|---|---|
| `harm` | Damage a round that its scripts do, on average |
| `hp` | Hit points it heals back in a fight |
| `summons` | What it calls: a list of `{ kind, how many in a fight }`. Their costs are worked out and added to its own |
| `cost` | Its cost, in place of what's worked out |

```lua
commons.lairs.worth(CALLER, { harm = 12, summons = { { SPEARMAN, 2 } } })
```

The caller's record has its blows. This adds a scripted wave that does 60 every fifth round, which is 12 a round, and the two spearmen who come when it calls.

### `lairs.spell(spell, function(level) ... end)`

Says what one cast of a spell does, by your own sum, in place of what its record tells. The function is given the level it's cast at, and returns the least and the most damage of the whole cast, and how many rounds that takes (1 when it's left out). Called at load, once for a spell.

```lua
commons.lairs.spell(BOLT, function(level) return 4 + level, 10 + 2 * level end)
commons.lairs.spell(VENOM, function() return 15, 15, 5 end)
commons.lairs.spell(SLOW, function() return 0 end)
```

The bolt does 14 to 30 at level 10. The venom does 15 in all over 5 rounds, and counts as 3 a round however often it's cast, for it doesn't add up. The slow does no damage, and says so.

It's needed for a spell whose damage is a script's, for one that goes on, and for one that a blow sets off (`hitspell`). A plain damage spell's range is in its record.

### `lairs.untold()`

A list of lines, one for each spell that a lair's monster casts and that counts for nothing, for neither its record nor `lairs.spell` says what it does. For a pack's test, which can ask that it's empty. **Tier:** Action, and not at load.

### `lairs.problems()`

A list of lines, one for each lair of any pack that stays empty because it can't be: a budget too small, a monster there isn't. Empty when all is well. For a pack's test. **Tier:** Action, and not at load.

### `lairs.look(map, room)`

How a room's lair stands, or `nil` for a room that isn't one. **Tier:** Action, and not at load.

| Field | What it is |
|---|---|
| `budget`, `least` | Its budget, and the least it has to pay for |
| `costs` | Each kind's cost, by its number |
| `alive` | How many of its monsters are alive |
| `left`, `over` | What's left of the budget and when the cooldown is over, in `sm.now()`'s seconds. `nil` when it's ready to fill |
| `why` | Only for one that can't be: what's wrong with it |

### `lairs.check(t)`

Checks the fields of a `lairs.lair` table, but for its map and room. At load. **Returns** the lair with what was left out filled in, or `nil` and what's wrong. It's for a builder that wants the error where the lair is written.

## `commons.spawns`

### `spawns.room{ ... }`

Keeps a room stocked from a list, as an arena is. Each combat round, while a player is there, it spawns until the room holds enough. Called at load.

| Field | What it is |
|---|---|
| `map`, `room` | The room (required), or `rooms`, a list, each filled on its own. |
| `monsters` | What to spawn (required): kinds' numbers, or `{ number, weight = n }` for one that comes up more often. |
| `max` | The most wild monsters it fills to (required). |
| `per_player`, `min` | `per_player = true` fills to one a player, from `min` (1) up to `max`. |
| `always` | Kinds the room keeps one of each, spawned before the list's random ones. |
| `per_round` | The most it spawns in one round, 1 when left out. |
| `chance` | The percent of rounds that spawn at all, 100 when left out. |
| `delay` | `true` waits out the room's `regendelay` after a kill. |

```lua
commons.spawns.room{ map = MAP, room = BRIDGE,
  monsters = { { SOLDIER, weight = 3 }, ARCHER }, always = { ENGINEER },
  max = 5, per_round = 2, delay = true }
```

The bridge holds five: one engineer always, and the rest three soldiers to each archer, two arriving a round. The names are kinds' numbers the pack looked up.

- **It's empty as a player walks in,** and starts to fill on the next round. A `chance` makes the wait longer: at 25, four rounds on average. For monsters that are there already, use [`spawns.den`](#spawnsden--).
- **Every wild monster counts** toward `max`, the list's or not.
- **The room's own limits still hold.** Give it `maxmonsters` of at least `max`, and `maxlevel = 0` to stop the game's own spawns.
- **For a room you make,** [`rooms.lair { type = 'arena-spawn' }`](commons-builders.md#arena-spawn-lairs) does all of this for you.

### `spawns.den{ ... }`

A lair that's drawn anew each time: how many, and which. It fills all at once as a player walks in, before they're shown the room, and again `delay` minutes after the last of its monsters is dead. Called at load.

| Field | What it is |
|---|---|
| `map`, `room` | The room (required). |
| `monsters` | What to draw from (required), as in `spawns.room`. |
| `count` | How many (required): a number, or a weight for each, as `{ [2] = 1, [3] = 2, [4] = 1 }`. |
| `always` | Kinds it holds one each of, as part of `count`. |
| `few` | Kinds that may be at most half of it, rounded up. |
| `delay` | Minutes after the last death, 0 when left out. |
| `chance` | The percent it draws at all when it's due, 100 when left out. When it doesn't, it stands empty for another `delay` minutes, which it then needs. |
| `when` | A function, or nil: the den fills only while it returns `true`. |

```lua
commons.spawns.den{ map = MAP, room = CAVE, monsters = { { ORC, weight = 2 }, PRIEST },
  count = { [2] = 1, [3] = 2, [4] = 1 }, few = { PRIEST }, delay = 5 }
```

The weights of `count` add up to 4, so it's two monsters a quarter of the time, three half the time, and four a quarter. For a room you make, use [`rooms.lair { type = 'den' }`](commons-builders.md#dens).

### `spawns.pick(list)`

One number from a list like `monsters`, by weight. **Tier:** any.

### `spawns.check(t)`

Checks the fields of a `spawns.room` table, but for its map and room. **Returns** the checked spec, or `nil` and what's wrong. It's for a builder that wants the error where the list is written.

### `spawns.check_den(t)`

The same for a `spawns.den` table.

## `commons.powers`

### `powers.show(p, what)`

Sends the player their spellbook as the stock SPELLS and POWERS lists show it, under your own name for it.

- **`what`** is that name, up to 20 characters. `powers` or `spells` when left out, by the class.
- **It doesn't check the class:** your command's `allow` does.

```lua
sm.command{ word = 'jutsu', min = 3,
  allow = function(p) return p.class == sm.id.class('ninja') end,
  run = function(p) commons.powers.show(p, 'jutsu') end }
-- You have the following jutsu:
```

### `powers.lines(p, what)`

The same lines as a list, to change or add to before you send each with `p:tell`.

## `commons.races`

For packs that add a race with `sm.define.race`.

### `races.counts_as(race, like)`

Lets race `race` past the lines the game's own text scripts have for race `like`. Call it at load. Both are race numbers.

- **Why:** some stock texts have a line for each race they let through. The Mystics' fighting forms name every race but the Half-Ogre, so a new race can't learn them.
- **Only text scripts:** the race's stats and abilities stay its own, and so do the items and exits it may use.
- **One stock race each:** a second, different one is an error, since a text with a line for each race could act twice.

```lua
sm.define.race{ id = 'gnome', name = 'Gnome', exp = 15, --[[ stats ]] }
commons.races.counts_as(sm.id.race('gnome'), sm.stock.race('dwarf'))
```
