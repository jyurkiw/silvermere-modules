# The Lua environment

Scripts are Lua 5.4. Everything a script does to the game goes through the `sm` table. This page is an overview. The [function reference](api/index.md) has every function, with what it takes and returns.

## How scripts run

Every `*.lua` file under `scripts.dir` runs, in path order, **twice**:

1. **To collect definitions.** `sm.define.*` calls add records (classes, items, spells, shops, text, messages, help) to the world before it loads. The database is never changed: remove a script and its records are gone at the next start.
2. **In the game.** The hooks the file registers with `sm.on`, `sm.command` and `sm.clause` are kept.

`sm.define.*` does nothing on the second run, and hooks are ignored on the first, so one file does both. Work that both runs need, such as reading settings or looking up numbers, runs both times.

`sm.require('lib.tables')` runs another file first and returns what it returned, as Lua's `require` does.

## The sandbox

- **Libraries:** `table`, `string`, `math` and `utf8`. There's no `io`, `os` or `debug`, and no coroutines.
- **`math.random`** draws from the game's own seeded generator, so a seeded test replays exactly.
- **RNG_guard.** By default scripts share the server's random stream, so a pack that draws numbers (with `math.random`, or through the game's rolls for it, such as an extra blow) takes numbers the stock game would have used. A seeded server then comes out differently with the pack installed. With the [rng_guard](https://github.com/jyurkiw/silvermere-modules/tree/main/systems/rng_guard) pack installed, every pack draws from a stream of its own, and the server's stream sees only the stock game's draws. Packs don't change for it, and can't tell which stream they have.
- **Budgets:** every call into a script may run only so many instructions, by the kind of hook it is:

  | Tier | Default | For |
  |---|---|---|
  | Blow | 10,000 | `fighter`, `blow`, `monster_choice`: hooks inside one blow |
  | Action | 100,000 | commands, `can_use`, `cast`, `cast_done`, `swing`, `struck`, `counter`, the pet hooks that set a target |
  | Event | 1,000,000 | `round_tick`, `medium_tick`, `login`, `logout`, `equip_changed`, `monster_loot`, `rested`, `level_changed`, and the other pet events |
  | Long | 10,000,000 | `long_tick` |
  | Load | 10,000,000 | loading a file |

  Some calls need at least a given tier. Reading fields and telling players work anywhere. Dealing damage, giving items, writing saved values, spawning or owning monsters need Action. A sysop can change the budgets in `[scripts.budgets]`.
- **Errors:** a hook that errors or runs out of budget is logged and skipped, and the game goes on as if it weren't there. After 3 budget stops in a row, its file is switched off until a sysop turns it back on (`/scripts on FILE`).

## Definitions

```lua
sm.define.class{ id = 'warden', name = 'Warden', hp = '6-10', exp = 140, ... }
sm.define.item{ id = 'throwing_axe', like = 75, name = 'throwing axe', mindmg = 2, maxdmg = 10 }
sm.define.item{ change = 926, tags = { 'thrown' } }       -- a stock item, tagged
sm.define.shop{ change = 174, items = { sm.id.item('invisibility_scroll') } }
sm.define.spell{ id = 'mercy', like = 129, name = 'mercy', short = 'mrcy', level = 14, mana = 8 }
sm.define.message{ id = 'mercy_lines', texts = { 'The divine mercy leaves you.', '', 'You are granted divine mercy.' } }
```

- `id = 'name'` makes a new record. `like = n` starts it as a copy of record `n`. `change = n` changes the fields given on a record already in the world.
- `sm.stock.item('long sword')` looks up a stock record by name. `sm.id.item('throwing_axe')` gives the number of one of your own.
- `tags = { 'thrown' }` puts labels on a record that scripts read with `sm.item(n):has_tag('thrown')`.

The fields each kind takes are in [Definitions](https://github.com/jyurkiw/silvermere-lua/blob/main/docs/scripting.md#definitions).

## The game API

The objects scripts get and use:

- **Players:** `sm.player(id)`, `sm.players()`, and the handles hooks are given. They have read-only fields (`name`, `level`, `class`, `hp`, `mana`, `map`, `room`, `weapon`, ...) and methods: `p:tell(text, colour)`, `p:say_room(text)`, `p:give(item)`, `p:has_spell(n)`, `p:end_spell(n)`, `p:damage{ amount, element }`, `p:resist(element)`, `p:heal(n)`, `p:add_mana(n)`, `p:extra_blow{...}`, `p:pets()`, `p:group()`, ...
- **Monsters:** `sm.monster(id)` and the handles hooks are given. They have fields (`name`, `hp`, `maxhp`, `ac`, `dr`, `level`, ...) and methods: `m:damage{ amount, element, by, armour }`, `m:heal(n)`, `m:stun(rounds)`, `m:add_spell(n, rounds)`, `m:anger(p)`, `m:attack(other)`, `m:set_owner(p)`, `m:set_bonus{...}`, `m:set_display_name(name)`, `m:ability(name)`, `m:resist(element)`, ...
  - **Two wild monsters** fight only when a script names both: `m:attack(other, { wild = true })`. A plain `m:attack` between them returns false, so no monster is ever drawn into a fight by accident. Set each on the other for a feud, and `m:stop()` to end it. They fight only while a player is in the room, unless you add `unseen = true` and pin them: then the fight goes on with nobody there.
  - **`m:walk(dir, { any_area = true })`** takes a monster into rooms of another monster group, which it otherwise refuses. For a monster that only its script moves: give it the type `Lair`, so the game doesn't wander it too. With `any_map = true` it goes through a map change as well.
  - `zones/old_trade_road/bull_yard.lua` uses both.
- **Records:** `sm.item(n)` and `sm.spell(n)`, read-only.
- **State:**
  - `sm.saved(p)`: values kept with a character across logoffs.
  - `sm.saved_world()`: values kept for the whole world.
  - `sm.session(p)`: a plain table for this login only.
  - Reading a saved value gives a copy. Assign it back, or use `s:update(key, fn)`, to save a change.
- **Loot:** `sm.loot.table`, `sm.loot.roll`, `sm.loot.give`, `sm.loot.drop`: weighted tables, with a fallback for limited items.
- **Settings:** `sm.settings()` reads the pack's `[settings]`.
- **Commands and clauses:** `sm.command{ word, min, allow, run }` adds a command (tried before the stock ones). `sm.clause(name, fn)` is called by a text script's `lua` clause.

Every field and method has an entry in the [function reference](api/index.md): [players](api/players.md), [monsters and pets](api/monsters.md), [rooms](api/rooms.md), [items, spells, loot and saved data](api/data.md) and [definitions](api/definitions.md).
