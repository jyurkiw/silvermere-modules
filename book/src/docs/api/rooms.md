# Rooms

These work on any room, by its map and room numbers, whether or not a player is there. To *make* or change a room, see [Definitions](definitions.md#smdefineroom--) and the [room builders](commons-builders.md#commonsrooms).

Your own rooms' numbers come from `sm.id.map('old_trade_road')` and `sm.id.room('trade_road_1', MAP)`. In a room hook, `ctx.room.map` and `ctx.room.room` are the room it's running for. A room that doesn't exist is not an error: nobody is in it, and nothing spawns there.

## Who is there

### `sm.room.players(map, room)`

A list of the players in the room. **Tier:** any.

### `sm.room.monsters(map, room)`

A list of the *wild* monsters in the room. Pets are left out. **Tier:** any.

```lua
if #sm.room.monsters(MAP, HALL) == 0 then
  for _, p in ipairs(sm.room.players(MAP, HALL)) do p:tell('The hall falls silent.') end
end
```

`#` is a list's length, so `== 0` means no wild monsters are left.

## What lies there

### `sm.room.items(map, room)`

The items in view on the floor: a list with an entry for each slot, `{ item, count, uses }`.

- **`item`** is the item's number, and **`count`** how many copies the slot holds, 1 or more.
- **`uses`** is the uses left, or `nil` for an item that has none to count.
- **Tier:** any.

### `sm.room.hidden_items(map, room)`

The same for what's hidden there, with one more field: `found`, whether a search has turned it up. Looking this way finds nothing for anybody. **Tier:** any.

### `sm.room.coins(map, room)`

The coins in view: `{ copper, silver, gold, platinum, runic }`, each 0 when there are none. **Tier:** any.

### `sm.room.hidden_coins(map, room)`

The same for hidden coins. **Tier:** any.

## Making things happen

### `sm.room.drop(map, room, item, opts)`

Leaves an item in the room.

| Field of `opts` | What it is |
|---|---|
| `hidden` | `true` hides it, for a search to find. In view when left out. |
| `count` | How many, 1 to 100. 1 when left out. |
| `uses` | The uses it has left. The item's own when left out. |

- **Returns** how many were left there. It's fewer than you asked for when the room's slots are full (17 in view, 15 hidden) or a limited item has no copy free, and 0 when there's no such item or room.
- **Tier:** Action.

```lua
if sm.room.drop(MAP, HALL, sm.id.item('throwing_axe'), { hidden = true, count = 2 }) == 0 then
  sm.room.tell(MAP, HALL, 'Something clatters away down a crack.')
end
```

`== 0` means nothing was left there.

### `sm.room.take(map, room, item, opts)`

Takes an item off the floor, whether or not a player could pick it up. `opts` has `count`, as `sm.room.drop`'s, and `hidden`: `true` takes from what's hidden instead, found or not.

- **Returns** how many were taken.
- **Tier:** Action.

### `sm.room.spawn(map, room, spec)`

Makes a wild monster. Name a kind, or let the room's own generator pick from a band.

| Field of `spec` | What it is |
|---|---|
| `monster` | The kind's number. |
| `group` | In place of `monster`: the monster type to pick from, by number. Any when left out. |
| `minlevel`, `maxlevel` | With `group`: the band to pick from. `maxlevel` must be above 0. They are the kinds' `genindex`, not levels, despite the names. |
| `no_delay` | `true` skips the room's wait after a kill (`regendelay`). |
| `crowd` | `true` lets it into a room that has its `maxmonsters` already, for one that joins a fight. |

- **Returns** its handle, or `nil` when nothing was made: the room's `maxmonsters`, its area's limit or the kind's own limit is full.
- **Tier:** Action.
- To keep a room stocked from a list, use [`commons.spawns.room`](commons.md#spawnsroom--) rather than writing the loop.

```lua
local orc = sm.room.spawn(MAP, HALL, { monster = sm.id.monster('orc_thief'), no_delay = true })
if orc then sm.room.tell(MAP, HALL, 'An orc drops from the rafters!', 'yellow') end
```

### `sm.room.cast(map, room, spell, target)`

The room itself casts a spell on a player or monster in it, as a stock room's spell does, resistance and all. Use it for traps, shrines and hazards.

- **`target`** is a player or monster handle.
- **Returns** `false` when they aren't in that room, or there's no such spell.
- **Tier:** Action.

### `sm.room.tell(map, room, text, colour, opts)`

One line to everyone in the room.

- **`colour`** is as [`p:tell`](players.md#ptelltext-colour)'s, or `nil`.
- **`opts`** is `{ except = p }` to leave out a player, or `{ except = { p, q } }` for two.
- **Tier:** any.

```lua
sm.room.tell(p.map, p.room, p.name .. ' pulls the lever.', nil, { except = p })
p:tell('You pull the lever.')
```

`nil` holds the colour's place, since `opts` is the fifth argument.

### `sm.room.move(map, room, p)`

Puts a player in the room, as a teleport does. They see it, and their followers stay behind.

- **Returns** `false` when the room isn't there or something stopped the move.
- **Tier:** Action. It's an error in `before_enter` and `before_exit`: refuse the move there, or move them from `after_enter`.

## What the room is like

### `sm.room.exits(map, room)`

The exits as they are now, by direction: `exits.north`, `exits.up`. Each is:

| Field | What it is |
|---|---|
| `map`, `room` | Where it leads |
| `kind` | The exit's type: `'normal'`, `'door'`, `'gate'`, `'map_change'`, `'hidden'`, ... |
| `open` | `false` for a shut door or gate |
| `locked` | `true` for a locked one |

A direction with no exit is `nil`. **Tier:** any.

```lua
local exits = sm.room.exits(p.map, p.room)
if exits.north and not exits.north.open then p:tell('The way north is shut.') end
```

`exits.north and` comes first because indexing `nil`, when there's no north exit, would be an error.

### `sm.room.directions`

Not a function: the list of direction names, `north` to `down`. `pairs(exits)` comes in no fixed order, so walk this list when the order matters:

```lua
for _, dir in ipairs(sm.room.directions) do
  if exits[dir] then p:tell(dir) end
end
```

### `sm.room.flags(map, room)`

The room's flags, each `true` or `false`: `protected` (no fighting), `patrol`, `owned`, `specalive` (its own special monster is alive), `cleanup`, `entryspell` and `ganghouse`. Empty for a room that doesn't exist. **Tier:** any.

### `sm.room.set_protected(map, room, on)`

Changes whether anyone may fight in a room, while the game runs.

- **`on`** is `true` to protect it, `false` to lift its protection, or `nil` to give it back its own.
- **It isn't saved.** After a restart the room is as it was defined, so set it again if it should last.
- **It counts for everyone.** In a room whose protection is lifted players can attack each other too, not only your monsters.
- **Returns** `false` for a room that doesn't exist. **Tier:** Action.

```lua
sm.room.set_protected(1, 297, false)   -- the bank, while the raid is in it
sm.room.set_protected(1, 297, nil)     -- and afterwards
```

## Hooks on rooms

### `sm.room.on(event, filter, fn)`

Calls `fn(ctx, who)` when something happens in the rooms `filter` picks. Only at load. [Room hooks](../hooks.md#rooms) lists the events and what's in `ctx`.

| Field of `filter` | What it is |
|---|---|
| `map` or `maps` | The map, or a list of maps (required). |
| `rooms` | A list of room numbers. Every room of the map when left out. |
| `room_type` | Only rooms of this type: `'Lair'`, `'Shop'`, ... |
| `who` | `'player'` or `'monster'`: only for them. |

```lua
sm.room.on('before_enter', { map = 1, rooms = { 2150 } }, function(ctx, p)
  if p.level > 3 and not ctx.forced then return 'The arena master waves you away.' end
end)
```

A string from `before_enter` refuses the move and is the line the player sees. `ctx.forced` is `true` for a teleport or a respawn, which can't be refused.

A room your pack makes can carry its hooks in its own definition instead, as `on = { before_enter = fn }`.

### `sm.exit.on(event, exit, fn)`

Calls `fn(ctx, who)` when something happens to one exit: it's searched for, gone through, opened or locked. Only at load. [Exit hooks](../hooks.md#exits) lists the events.

| Field of `exit` | What it is |
|---|---|
| `map`, `room` | The room the exit leads out of, by number. |
| `dir` | Which way: `'north'` or `'n'`, `'northeast'` or `'ne'`, `'up'` or `'u'`, ... |

```lua
sm.exit.on('before_open', { map = 1, room = 2150, dir = 'north' }, function(ctx, p)
  if ctx.how == 'bash' then return 'The door is iron. Your shoulder is not.' end
end)
```

An exit is the way out of one room. A door between two rooms is two exits, and a hook hears only its own side. An exit your pack makes can carry its hooks in its definition, beside its type: `north = { to = 'vault', type = 'door', on = { before_open = fn } }`.
