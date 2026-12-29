# Items, spells, loot and saved data

## Records

A record is a *kind* of thing, not one copy of it. These handles are read-only.

### `sm.item(n)`

An item's record, by number. **Tier:** any.

| Field | What it is |
|---|---|
| `name` | Its name |
| `type` | What sort of item it is: `'Weapon'`, `'Armour'`, ... |
| `worn` | Where it's worn |
| `weapon_type`, `armour_type` | Its class of weapon or armour |
| `mindmg`, `maxdmg`, `speed`, `accuracy` | A weapon's numbers. A higher `speed` is a slower weapon |
| `ac`, `dr` | Armour and damage resistance |
| `strreq`, `weight`, `limit`, `cost` | Strength needed, weight, most copies in the world (0 for no limit), price |

A number with no item reads `nil` for every field.

#### `item:has_tag(tag)`

Whether a definition put `tag` on it. Tags are labels only scripts see, for grouping items your own way:

```lua
sm.define.item{ change = 926, tags = { 'thrown' } }

sm.on('fighter', function(attacker, defender, a, d, move)
  if attacker.weapon and sm.item(attacker.weapon):has_tag('thrown') then a.hit_pct = a.hit_pct + 10 end
end)
```

`attacker.weapon` is `nil` when a monster strikes, so the check skips monsters.

### `sm.spell(n)`

A spell's record, by number: `name`, `short` (the word typed to cast it), `level`, `mana`, `energy`, `diff` (difficulty), `type`, `target` (what it can be cast at), `element`, and `damages` (`true` if it does damage). **Tier:** any.

### `sm.monster_kind(n)`

A kind of monster, by number, whether or not one is alive: `sm.monster_kind(sm.id.monster('orc'))`. `nil` when there's no such kind. **Tier:** any, but not at load.

| Field | What it is |
|---|---|
| `number`, `name`, `level`, `exp` | As `sm.define.monster` takes them. A kill pays `exp * level` |
| `maxhp`, `hpregen`, `energy` | The most hit points it's made with, what it heals each slow tick, its energy a round |
| `ac`, `dr`, `magicres`, `bsdefense` | Its armour, damage resistance, magic resistance and defence against backstabs |
| `alignment`, `montype`, `grouprole` | Words: `'ChaoticEvil'`, `'Wanderer'`, `'Leader'` |
| `group`, `maxfollow`, `followpct` | Its group, how many a leader takes along, and the percent it follows a player |
| `charmlvl`, `charmres`, `undead` | |
| `maxalive`, `alive`, `regenhrs`, `genindex` | The most alive at once (0: no limit) and how many are, the hours until a unique one is back, and its place in a room's band |
| `attacks` | A list, one for each attack it uses |
| `spells` | A list of what it casts between rounds: `spell`, `pct`, `level`, `min`, `max` |

An attack has `type` (`'normal'`, `'spell'` or `'rob'`), `pct` (how often it's the one chosen), `energy`, and `min` and `max` damage. A normal one has `accuracy`, and `hitspell` when a hit casts something. A spell has `spell` (its number), `chance` (the percent it goes off) and `level`; its `min` and `max` are 0 when it does no damage.

```lua
local k = sm.monster_kind(m.number)
if k.regenhrs > 0 then p:tell('This one matters: ' .. k.name) end
```

A field it doesn't have is an error, so a typing mistake shows.

### `sm.monster_pool(group, minlevel, maxlevel)`

A list of the kinds a room with this `mongroup`, `minlevel` and `maxlevel` draws from, by number. All three are whole numbers: a `group` of -1 is any, and a level of 0 is no limit at that end. They're `genindex` numbers, not characters' levels. **Tier:** any, but not at load.

## Saved data

Four places to keep something. Pick by how long it should last:

| Use | Kept | For |
|---|---|---|
| a local table | until the server stops | working values |
| [`sm.session(p)`](#smsessionp) | until the player logs off | this visit: a stance, a cooldown |
| [`sm.saved(p)`](#smsavedp-pack) | for good, with the character | a choice, a quest's progress |
| [`sm.saved_world()`](#smsaved_worldpack) | for good, for everyone | an event's score |
| [`sm.store(name)`](#smstorename) | for good, in your own database table | many rows of the same shape |

### `sm.session(p)`

A plain table for this login, dropped when the player leaves. Put anything in it. Every pack shares the one table, so start your keys with your pack's name. **Tier:** any.

```lua
local s = sm.session(p)
s.warden_howled = true
```

### `sm.saved(p, pack)`

Values kept with the character for good. Assigning a key saves it, and `nil` removes it.

- **Values** are strings, numbers, `true`/`false`, and tables of those. Not handles or functions: save an id or a name.
- **Your keys are your own.** Another pack's `tactic` is a different value.
- **`pack`** reads another pack's values, `sm.saved(p, 'armsman').tactic`. They can't be written.
- **Limits:** 64 KiB a value and 256 KiB for your pack on one character, unless the sysop changed them. Going over is an error, and nothing is saved.
- **Tier:** any to read, Action to write.

```lua
local s = sm.saved(p)
s.tactic = 'guard'
p:tell('Your tactic: ' .. (s.tactic or 'none'))
```

**Reading a table gives a copy.** This is the usual mistake:

```lua
local s = sm.saved(p)
s.pet = { name = 'Fang', hp = 30 }
s.pet.hp = 25                        -- changes a copy, and saves nothing

local pet = s.pet                    -- right: read it, change it, put it back
pet.hp = 25
s.pet = pet
```

#### `saved:update(key, fn)`

Does those three steps at once: reads the value, saves what `fn` returns, and returns that. `fn` gets `nil` for a key that isn't set.

```lua
sm.saved(p):update('kills', function(n) return (n or 0) + 1 end)
```

#### `saved:keys()`

A list of your pack's keys on this character, in order. `update` and `keys` can't themselves be used as keys.

### `sm.saved_world(pack)`

The same, for values that belong to the world and not to a character, with the same `update` and `keys`. A pack may hold 4 MiB.

```lua
local day = sm.saved_world():update('siege_day', function(n) return (n or 0) + 1 end)
```

### `sm.store(name)`

One of your pack's own database tables, held in memory. It needs a table made by the pack's migrations and named in `pack.toml`: silvermere-lua's [pack-tables.md](https://github.com/jyurkiw/silvermere-lua/blob/main/docs/pack-tables.md#stores) covers that, and [quest_tracker](https://github.com/jyurkiw/silvermere-modules/tree/main/systems/quest_tracker) is a pack that does it.

A row is a table by column name, and its key is one or more of the columns.

| Call | What it does |
|---|---|
| `store:get(key, ...)` | A copy of the row with that key, one value for each key column, or `nil`. **Tier:** any |
| `store:put(row)` | Adds the row, or replaces the one with the same key. A column the table doesn't have, or a value of the wrong type, is an error. **Tier:** Action |
| `store:delete(key, ...)` | Removes it. **Returns** whether there was one. **Tier:** Action |
| `store:rows()` | For a `for` loop: every key and row, in key order. **Tier:** any |
| `store:at_start()` | A list of the rows as they were when the server started. The only one that works while scripts load, so a pack can make rooms from its table. **Tier:** any |

A store whose rows are kept by character (`load = "character"`) takes the player first: `store:get(p, key)`, `store:put(p, row)`, `store:delete(p, key)`, `store:rows(p)`.

```lua
local cargo = sm.store('cargo')      -- at the top of the file

sm.command{ word = 'load', run = function(p)
  local crate = cargo:get(17)
  if not crate then return end
  crate.qty = crate.qty + 1
  cargo:put(crate)                   -- without this, only the copy changed
end }
```

Naming the store at the top of the file is fine, but its rows can only be read once the game runs.

## Loot

### `sm.loot.table(name, entries)`

Names a weighted table of drops. At load. Every pack shares the names, so start yours with your pack's.

Each entry is `{ weight, ... }`: its first value is a whole-number weight, and the rest says what it gives.

| Field | What it is |
|---|---|
| `item` | The item's number. |
| `nothing` | `true` for an entry that gives nothing. |
| `limited` | `true` checks that a copy of a limited item is free. |
| `otherwise` | The item to give when it isn't. Nothing when left out. |

```lua
sm.loot.table('road_bandit', {
  { 1,  item = sm.id.item('jewelled_dagger'), limited = true, otherwise = LONG_SWORD },
  { 10, item = LONG_SWORD },
  { 89, nothing = true },
})
```

The weights add to 100 here, so they read as percents, but any total works: an entry's chance is its weight out of the total.

### `sm.loot.drop(m, name)`

Rolls the table and leaves the item in the monster's room. **Returns** the item's number, or `nil` for nothing. **Tier:** Action.

```lua
sm.on('monster_loot', function(m, killer)
  if m.number == BANDIT then sm.loot.drop(m, 'road_bandit') end
end)
```

### `sm.loot.give(p, name)`

Rolls the table and gives the item to a player. **Returns** the item's number and where it went (`'pack'` or `'floor'`), or `nil`. **Tier:** Action.

### `sm.loot.roll(name)`

Rolls the table and **returns** the entry it picked, giving nothing: for a script that does something else with it. An entry may carry fields of your own for this. **Tier:** any.

## Your pack's rooms

### `sm.area_rooms(pack)`

The rooms of your pack's areas in JSON (`areas/*.json`), so a script can find rooms by what they are and not by a list of names. Works at load and in the game.

- **`pack`** reads another pack's: `sm.area_rooms('red_valley')`.
- **Returns** a list with a table for each room, in the order they're drawn:
  - `id` is the room's name in the pack, for `sm.id.room`.
  - `area` is its area's `id`, and `map` its map's name.
  - `name` is what players see it called.
  - `tags` is the list of the `tags` its letter has. The game itself never reads those: they're for this.
  - `at` is its place in the world, `{ x, y, z }`, or `nil` when the area gives none.
- **Rooms made in Lua** with `sm.define.room` aren't in it. A pack with no areas gives an empty list.

```lua
local MAP = sm.id.map('winter_march')
local cold = {}
for _, r in ipairs(sm.area_rooms()) do
  for _, tag in ipairs(r.tags) do
    if tag == 'cold' then cold[sm.id.room(r.id, MAP)] = true end
  end
end
```

`sm.id.room(r.id, MAP)` turns the name into the number that hooks and `sm.room` take, so `cold[ctx.room.room]` then says whether a room is out of doors.

## Settings

### `sm.settings(pack)`

The `[settings]` of your `pack.toml`, as a table. Works at load and in the game.

- **`pack`** reads another pack's: `sm.settings('armsman')`.
- **Returns** a fresh copy each time, so changing it changes nothing. A pack with no settings gives an empty table.
- **Edits to the file** take a restart.

```toml
[settings]
rest_multiplier = 3
```

```lua
local REST = sm.settings().rest_multiplier or 1
```
