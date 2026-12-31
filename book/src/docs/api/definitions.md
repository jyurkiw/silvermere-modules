# Definitions, names and numbers

`sm.define.*` adds records to the world, or changes them, as the server starts. The database is never touched: take the pack away, and its records are gone at the next start. All of these are called at a file's top level. Once the game is running, `sm.define` does nothing.

## The three ways to define

| You give | What happens |
|---|---|
| `id = 'name'` | Makes a new record. The name gets a number, kept for good in `ids.lock`. |
| `like = n` | With `id`: starts it as a copy of record `n`, so you give only what differs. |
| `change = n` | Changes the fields you give on a record already in the world. |

```lua
sm.define.item{ id = 'throwing_axe', like = 75, name = 'throwing axe', mindmg = 2, maxdmg = 10 }
sm.define.item{ change = 926, tags = { 'thrown' } }
```

The first makes a new item from a copy of item 75. The second leaves stock item 926 as it is, but for a tag.

A misspelt field, or a number naming a record that doesn't exist, stops the server's start and names your line. `silvermere scripts check` finds these without a start.

## Your own names: `sm.id`

### `sm.id.item(name)` and the rest

The number of a record your scripts name: `sm.id.class`, `sm.id.race`, `sm.id.item`, `sm.id.shop`, `sm.id.spell`, `sm.id.monster`, `sm.id.text`, `sm.id.message` and `sm.id.trainer`.

- **`name`** is the `id` in its definition. The definition may come later, or in another file.
- **Another pack's** is `'pack:name'`: `sm.id.item('armsman_weapons:mjolnir')`.
A name nothing defines stops the start: `sm.id.item("throwing_ax") names a item no script defines`. That check only sees names your files ask for as they load. One used only inside a hook isn't checked, so look your numbers up at the top of the file, and a slip is found at once:

```lua
local AXE = sm.id.item('throwing_axe')
```

### `sm.id.map(name)`

A map number for your zone, the same one at every start: 18 or higher, whichever is free the first time.

### `sm.id.room(name, map)`

The number of a room some script defines with `id`, on that map.

```lua
local MAP = sm.id.map('old_trade_road')
local HALL = sm.id.room('orc_hall', MAP)
```

## The game's own names: `sm.stock`

### `sm.stock.item(name)` and the rest

The number of a stock record by its name: `sm.stock.item('long sword')`. The same for `class`, `race`, `shop`, `spell`, `monster`, `text` and `message`. No such name is an error, and so is a name two records share: the error lists their numbers, so use the one you want.

## The next free numbers: `sm.map`

These only look. Nothing is taken until a definition or `sm.id` does.

| Call | Returns |
|---|---|
| `sm.map.next()` | The number the next new map would get |
| `sm.map.next_room(map)` | The number the next new room on `map` would get |
| `sm.map.exists(map)` | Whether the world has that map |

## What you can define

Each of these has a tutorial that builds one from nothing. The full list of fields for each is in silvermere-lua's [Definitions](https://github.com/jyurkiw/silvermere-lua/blob/main/docs/scripting.md#definitions).

### `sm.define.item{ ... }`

An item. Its fields are `name`, `desc` (up to 6 lines), `cost` and `currency` (`'Copper'` to `'Runic'`), `weapon_type`, `mindmg`, `maxdmg`, `speed`, `accuracy`, `strreq`, `weight`, `limit`, `ac`, `dr`, `classes`, `abilities` and `tags`. [Items, shops and a treasure chest](../../tutorials/armsman-weapons.md).

`abilities` is a list, the same for every kind that has them: `{ { name = 'BackstabMin', value = -15 } }`.

### `sm.define.shop{ ... }`

Usually a change to a stock shop:

```lua
sm.define.shop{ change = 9, items = { sm.id.item('throwing_axe') }, remove = { 75 } }
```

`items` go into its free slots. `remove` takes items out first, and one the shop doesn't sell is an error.

An item given by its number has a shelf for one copy, filled again at a start and in the daily cleanup. Give a table for a real shelf:

```lua
sm.define.shop{ id = 'camp_store', name = 'Camp Store', like = 3,
  items = { { item = 175, stock = 60, restock = 120, by = 10, chance = 50 } } }
```

- **`like = 3`** starts from stock shop 3: how it deals and what it adds to a price, not its goods.
- **`stock = 60`** is the most the shelf holds.
- **`restock = 120, by = 10, chance = 50`**: every 120 minutes there's a 50% chance of 10 more.
- **`start = 0`** is how many are there the first time, from 0 to `stock`. Left out, the shelf is full at every server start.

A shelf with a `start` keeps its count over a restart, as the game's own shelves do, and `start` isn't used again. So this one begins empty, and gets an axe now and then:

```lua
sm.define.shop{ id = 'smithy', name = 'Smithy', like = 3,
  items = { { item = 175, stock = 1, restock = 240, chance = 10, start = 0 } } }
```

> Give a `restock` time with it. A shelf without one is topped up at every start and in the daily cleanup, so with the usual `chance` of 100 an empty one is full before anybody sees it.

What a shop sells to whom, or when, is for the [`can_buy` hook](../hooks.md).

### `sm.define.class{ ... }`

A character class: `name`, `hp` (`'6-10'` a level), `exp` (percent), `magic` (`'Mage-1'`), `fighting`, `weapons`, `armour`, `abilities` and `titles`. [A class: the War Mage](../../tutorials/war-mage.md).

### `sm.define.race{ ... }`

A race new characters can choose. [The Half-dwarf](https://github.com/jyurkiw/silvermere-modules/tree/main/races/half_dwarf) is a whole pack that makes one. Its race is a JSON file, `races/half_dwarf.json`: the same fields, which the server reads before the pack's Lua.

| Field | What it is |
|---|---|
| `id`, `name` | Its name for scripts, and its name in the game. |
| `exp` | Percent added to the class's experience table, 0 to 500. |
| `strength`, `intellect`, `willpower`, `agility`, `health`, `charm` | Each stat's range, least to most: `'40-100'`. A new race needs all six. |
| `hpbonus` | Hit points for each level on top of the class's, -5 to 10. 0 when left out. |
| `cp` | The character points a new character has to spend. 100 when left out, as every stock race has. |
| `abilities` | A list of `{ name = 'ColdDefence', value = 10 }`. |

```lua
sm.define.race{ id = 'gnome', name = 'Gnome', exp = 15,
  strength = '30-80', intellect = '50-120', willpower = '40-100',
  agility = '45-115', health = '35-95', charm = '40-105',
  abilities = { { name = 'ColdDefence', value = 10 } } }
```

`ColdDefence` 10 resists cold by 10; a negative value makes cold hurt more.

> The game's own texts that ask for a race don't know a new one. [`commons.races.counts_as`](commons.md#racescounts_asrace-like) lets it past them as a stock race.

### `sm.define.trainer{ ... }`

A place for a class to train. **Returns** its number, which a room takes as `trainer`.

| Field | What it is |
|---|---|
| `id`, `name` | Its name for scripts, and its name in the game. |
| `trainclass` | The class it trains, or every class when left out. |
| `minlevel`, `maxlevel` | The levels it trains *to*. |
| `markup` | Percent on top of the usual fee. |
| `refuse` | `function(p)`, asked first. Return a line to refuse the player with it, or nothing to go on. |

```lua
sm.define.trainer{ id = 'armsman_super', name = 'Super Armsman Trainer',
  trainclass = sm.id.class('armsman'), minlevel = 11, maxlevel = 11,
  refuse = function(p)
    if not sm.saved(p).janus_done then return 'You are not ready.' end
  end }
sm.define.room{ change = { map = 1, room = 2150 }, trainer = sm.id.trainer('armsman_super') }
```

Both levels are 11 because this trainer only takes a level 10 player to 11, the one level the stock trainers leave to a class's own.

### `sm.define.spell{ ... }`

A new spell always starts from a copy, so `like` is required. Its fields are `name`, `short` (up to 5 letters, the word typed), `desc`, `level`, `mana`, `energy`, `diff`, `duration` (rounds), `minval` and `maxval`, `levelcap`, `element`, `magic` (`'Mage-1'`), `msgnum` and `abilities`. For a spell only monsters cast, use `magic = 'Mon-0'`. [Monsters that cast](../../tutorials/monster-spells.md) and [Spells with scripted effects](../../tutorials/weapon-enchants.md).

> `abilities` *replaces* the copied spell's whole list. Leave it out to keep them, or give `{}` for none.

### `sm.define.monster{ ... }`

A new kind of monster. `name`, `level` and `maxhp` are required. Use [`monsters.build_monster`](commons-builders.md#monstersbuild_monsteropts), which takes the same fields and writes the messages for you. Stock monsters can't be changed yet. [Monsters from scratch](../../tutorials/monsters.md).

### `sm.define.room{ ... }`

A new room (`id` and `map`), or a change to one: `change = { map = 1, room = 47 }`. For more than a room or two, use the [room builders](commons-builders.md#commonsrooms), which join the exits both ways and write the descriptions. [New rooms and a new map](../../tutorials/old-trade-road.md).

```lua
sm.define.room{ change = { map = 1, room = 47 }, exits = { west = 'trade_road_1' } }
```

Only the exits you name change: this one keeps its others. `false` closes one: `exits = { north = false }`. A new room's monsters and floor items aren't saved, so it starts empty at each start, and a lair fills again.

### `sm.define.message{ id, texts }`

A message: up to three texts, whose meaning depends on what uses it. For an attack's hit, the first is what the player sees and the second what the room sees.

```lua
sm.define.message{ id = 'stab', texts = { '%s stabs you for %d damage!', '%s stabs %s for %s damage!', '' } }
```

The game fills in `%s` (a name) and `%d` (a number) in order. They have to match what it sends for that use, so copy the pattern from a stock message or let the builders write it.

### `sm.define.text{ ... }`

A text block: a talk block, a script, a list of names. `id` and `text` make a new one (`link` names the block after it), and `replace = n` with `text` replaces a stock block's whole text.

### `sm.define.lair{ map, room, monsters, max }`

Says that your hooks keep these monsters in a room, for tools that draw the world, such as silvermere-tools' map. It changes nothing in the game. `monsters` is a list of numbers, and `max` is the most there at once.

```lua
sm.define.lair{ map = MAP, room = sm.id.room('orc_cave', MAP), monsters = { ORC, SHAMAN }, max = 4 }
```

You only need it when you call `sm.room.spawn` from hooks of your own. [`spawns.room`, `spawns.den`](commons.md) and `rooms.lair` declare their rooms for you, and a room with `room_type = 'Lair'` shows itself.

### `sm.define.cast{ monster, spell, when }`

Says that your hooks cast this spell for a monster, for tools that show monsters, such as silvermere-tools. It changes nothing in the game. `monster` and `spell` are numbers, and `when` says when it's cast, in words for a person to read.

```lua
sm.define.cast{ monster = SHAMAN, spell = sm.id.spell('poison_bolt'), when = 'every 5 rounds, at one player' }
```

You only need it when you call `m:cast` from hooks of your own. A spell in the monster's `spells`, or an attack's `hitspell`, shows itself.

### `sm.define.map{ map, name }`

Names a map, for tools that list maps, such as silvermere-tools. The game itself has no names for maps, so this changes nothing in it. Without a name, a tool goes by the map's most common room name.

```lua
sm.define.map{ map = sm.id.map('old_trade_road'), name = 'The Old Trade Road' }
```

`map` is the map's number, from [`sm.id.map`](#smidmapname), and `name` is what people should read.

### `sm.define.help{ words, text }`

A HELP topic. `words` is what a player types after HELP. The same words as a stock topic replace it. The [help_format](https://github.com/jyurkiw/silvermere-modules/tree/main/tools/help_format) library draws the stock box around the text.

A topic that Lua doesn't work out is better as a JSON record, `help/<id>.json`: it has the same `words`, and either a `text` or, for a race or class of the pack, a `page` that `help_format` lays out with the record's own numbers ([the War Mage tutorial](../../tutorials/war-mage.md#the-help-topic) has one).
