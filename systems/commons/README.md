# commons

The shared helpers other packs build on. This page has the full fields of the builders,
`commons.rooms` and `commons.monsters`. The book's [Packs](../../book/src/docs/packs.md#library-packs-and-commons)
page has every area in brief.

**Build modules with these, not longhand.** A zone, a road or a monster goes through a builder
where one fits. Where none does, add one here (with its tests) rather than writing every
definition out in the pack.

```toml
depends = [
  { name = "commons", source = "jyurkiw/silvermere-modules:systems/commons" },
]
```

```lua
local commons = sm.require('packs.commons.commons').at_least(1)
local rooms, monsters = commons.rooms, commons.monsters
```

<!-- The book's builders page includes everything from here to the end marker: links out of it are full URLs. -->
<!-- ANCHOR: builders -->
## Your pack's name: `pack`

The builders take `pack`, your pack's name, and it's required. The server names a record after
the pack whose file calls `sm.define`. When a builder calls it, that file is commons, so a
builder writes every name in full (`old_trade_road:trade_road_1`) to make the records your
pack's own. Your own files still name them the short way: `sm.id.monster('goblin_tribesman')`,
`exits = { west = 'trade_road_1' }`. A name you give that already has a `:` is left as it is.

Leave `pack` out and the load stops with an error naming your file, so records never end up
under commons by mistake.

## Checking a file without a server

Under a plain Lua, [mock_sm](https://github.com/jyurkiw/silvermere-modules/blob/main/tools/mock_sm/README.md) stands in for `sm`, and its
`sm.require` finds commons in this repository. Each builder's definitions are printed:

```lua
local sm = sm or require('tools.mock_sm.mock_sm')
local rooms = sm.require('packs.commons.commons').rooms
```

## `commons.rooms`

Lays out a zone's rooms as a graph: paths of rooms, branches off them, loops back, single
rooms off them, grids of rooms, rooms of their own, and stock rooms the zone joins onto. The builders only add
rooms and exits to the graph, a plain table, and define nothing. `rooms.define` then walks it and defines each room once. By then every exit is known,
so each description names the exits its room ended up with, a junction's branch included.

**The order you add rooms in doesn't matter.** A builder may name a room that's added after it:
a path's `origin` or `to`, a link's `from` or `to`, a side room's `from`, a grid's `origin`, a
door's other side. What it can't finish yet, `define` finishes once every room is in, both ways
as usual. A name that's never added by then is a room outside the graph, as before. Two things
still follow the order:
- **Errors from a link `define` finishes** are raised at `define`'s line, and say which link:
  `room hall already has an exit south: the link from lane_1 north, made once both rooms were added`.
- **A description names its exits in the order they were joined,** so a way back that waited for
  its room comes last.

```lua
local rooms = sm.require('packs.commons.commons').at_least(2).rooms

local g = rooms.graph()
rooms.existing(g, 'gate', { map = 1, room = 47 })                                -- a stock room
rooms.path(g, { path = { rooms.W, rooms.W, rooms.NW }, origin = 'gate', ... })   -- the road
rooms.path(g, { path = { rooms.N, rooms.W }, origin = 'trade_road_2', ... })    -- a branch
rooms.path(g, { path = { rooms.S, rooms.W, rooms.N }, origin = 'trade_road_1',
    to = 'trade_road_2', ... })                                                  -- a loop
rooms.link(g, 'farm_track_2', rooms.SW, 'trade_road_3')                          -- a link
rooms.room(g, { id = 'shed', name = 'A Shed', desc = '...', exits = { south = 'farm_track_2' } })
rooms.side_room(g, 'trade_road_33', rooms.NW, { id = 'orc_hole_1', ... })        -- one room off
rooms.polygon(g, { vertices = { { 2, 0 }, { 5, 1 }, { 6, 4 }, { 1, 5 } }, holes = { '3,3' },
    grid_id_base = 'pond_%d_%d', ... })                                  -- an area of any shape
rooms.grid(g, { width = 3, height = 2, origin = 'farm_track_2', direction = rooms.N,
    entry = { x = 1, y = 0 }, grid_id_base = 'field_%d_%d', ... })                -- a field of rooms
rooms.define(g, { pack = 'old_trade_road', map = M.MAP })
```

**Errors** name your file and line, however deep in commons the mistake was found.

### Directions

`rooms.N`, `rooms.NE`, `rooms.E`, `rooms.SE`, `rooms.S`, `rooms.SW`, `rooms.W`, `rooms.NW`,
`rooms.U` and `rooms.D` are the direction names a room's `exits` take (`'north'`, ...).
`rooms.BACK[dir]` is the opposite: `rooms.BACK[rooms.NE]` is `'southwest'`.

### `rooms.graph()`

An empty graph. Room names in it are your pack's own: `'trade_road_1'`, not
`'old_trade_road:trade_road_1'`. `define` writes them in full.

### `rooms.existing(g, key, room, fields)`

Adds a room that's already in the world, a stock room, to the graph. It goes in under a name
of your choosing, `key`, and from then on it's a room of the graph like any other:
- A path can start at it (`origin = 'gate'`) or end at it (`to = 'gate'`).
- `rooms.link` reaches it.
- Either way it gets its exit to your room as well as the way back, so you don't give it one
  by hand.

| Argument | What it is |
|---|---|
| `key` | Its name in the graph, for `origin`, `to` and `link`: `'gate'`. Only the graph knows this name. It isn't a record, and it never reaches the server. |
| `room` | The room, by map and number: `{ map = 1, room = 47 }`. Stock rooms have no names to go by. |
| `fields` | Other `sm.define.room` fields to change on it (`name`, `desc`, ...), or nil. `spawn` in them is a spawn group or lair to give it (see below). Not `id`, `change`, `map` or `exits`: the graph gives the exits, and the room keeps its map and number. |

Returns `key`.

What `define` does with it:
- **It changes the room, not makes it.** It writes
  `sm.define.room { change = room, exits = { ... }, ...fields }`, the same overlay the road file
  used to write by hand. The database never changes, and removing the pack gives the stock room
  back at the next start.
- **Only the graph's exits are added.** The room keeps its own exits in every other direction.
  The graph doesn't know about them, so don't send a path out through a direction the room
  already uses, or the path's exit replaces the stock one.
- **Its description stays its own.** A room from `existing` takes no blueprint: give `desc` in
  `fields` to change it.
- **Exits to it name it by number.** An exit from one of your rooms leads to `{ map, room }`.
  Across maps, as from map 18 back to the city's map 1, the server makes that a Map Change exit,
  both ways.
- **Only stock rooms.** A room another pack makes can't be changed, so it can't join your graph.
  Reach it with an exit of your own (`origin` for a path that starts there, or a room's
  `exits`), and ask that pack for the way back.

> **Later: one graph for every pack.** The goal is to lift the last limit. Every pack that
> defines rooms would add them to one shared graph, and that graph would be defined once, after
> every pack has loaded. A pack could then join, branch off or loop back to another pack's rooms
> both ways, and each description would name exits other packs added. Two things are open:
> - **A moment at the end of loading.** The server has no hook that runs once all packs have
>   loaded, and the shared graph needs one, or an equivalent in commons.
> - **Names that keep their pack.** The rooms would still need to be named by the pack that
>   added them (`old_trade_road:trade_road_1`), not by whichever pack runs `define`.

```lua
M.GATE = { map = 1, room = 47 }

local g = rooms.graph()
rooms.existing(g, 'gate', M.GATE, { name = 'Western Gate', desc = [[Before you stands ...]] })
rooms.path(g, { path = { rooms.W, rooms.W }, origin = 'gate', path_id_base = 'trade_road_%d', ... })
rooms.define(g, { pack = 'old_trade_road', map = M.MAP })
-- 1/47 gets name, desc and west = trade_road_1, and keeps its exits north, south and east;
-- trade_road_1 gets east = { map = 1, room = 47 }
```

### `rooms.path(g, opts)`

Adds one room for each step of `path`, each joined both ways to the one before it and the one
after it. With `to`, the last step leads into that room instead of a new one. Returns the new
rooms' names, in order.

| Field | What it is |
|---|---|
| `path` | For each room, the direction you go to reach it from the one before: `{ rooms.W, rooms.W, rooms.NW, ... }`. |
| `origin` | Where the path starts. A room of the graph, yours or one from `rooms.existing`, added before or after the path, makes the path a branch off it, joined both ways. A room never added to the graph (a name, or `{ map = m, room = r }`) is outside it, and gets only the first room's way back: give that room's exit to the path in its own definition, or add it with `rooms.existing` instead. Leave it out for a path that starts nowhere. |
| `to` | Where the path ends, or nil. The last direction in `path` is then the step into it, so the path adds one room fewer: `{ rooms.S, rooms.W, rooms.N }` makes two rooms, and the second's north exit is `to`. A room of the graph, added before or after the path, is joined both ways, which closes a loop or joins two paths; a room never added (outside the graph) gets only the exit to it. |
| `path_id_base` | The rooms' names, with one `%d` for the room's number: `'trade_road_%d'` gives `trade_road_1`, `trade_road_2`, ... |
| `path_id_start` | The first room's number, 1 when left out. A path that carries on another's numbering, past a single room between them, starts higher: see [A single room in the middle of a path](#a-single-room-in-the-middle-of-a-path). |
| `path_room_list` | Single rooms by number, in place of the path's own room there: `{ [12] = { id = 'western_bridge', name = ..., desc = ... } }`, or nil. Each is a `rooms.room` spec. |
| `path_map_name` | The name every room is shown by. |
| `path_addendum_list` | Extra details by step, `{ [2] = 'Flies swarm ...' }`, or nil. Steps it leaves out get none. |
| `spawn` | `rooms.spawn_group{...}` or `rooms.lair{...}` for every room of the path, or nil (see below). |
| `path_spawn_list` | A spawn group or lair by step, in place of `spawn` there: `{ [17] = rooms.lair{...} }`, or nil. Any lair type works, an arena-spawn included. |
| `path_exit_list` | The exit into a room by number, an exit builder's (`rooms.door{...}`, `rooms.command_exit{...}`), or nil: `{ [5] = rooms.door{ lock = 'locked' } }` puts a locked door between rooms 4 and 5, both ways. With `to`, the number one past the last room is the exit into `to`. See [Doors and gates](#doors-and-gates-roomsdooropts). |
| `path_handler_list` | A room's own hooks by step, like `path_addendum_list`: `{ [5] = { tick = function(ctx) ... end, after_enter = function(ctx, p) ... end } }`, or nil. Each becomes that room's `on` (see [A room's own hooks](#a-rooms-own-hooks-on)). Not with `fields.on`. |
| `room_blueprints` | The description fields of `build_room_desc` below: `room_desc`, `verb_list`, `room_exit_desc` or `room_exit_noun`, `room_exit_addt`, `room_exit_addt_final`. |
| `fields` | Other `sm.define.room` fields every room of the path takes (`light`, a `map` of their own, ...), or nil. |

**The lists are keyed by the room's number,** the `%d` of its name: the step, counted from
`path_id_start`. `[20]` is always `trade_road_20`, whichever path makes it.

Two paths can't share a `path_id_base` unless their numbers don't overlap: the second's names
would already be in the graph.

#### A single room in the middle of a path

A bridge, a ford, a toll house: one room on a path that isn't like the rest, with its own name
and description. There are two ways to put it there, and both make the same rooms.

**In the path's `path_room_list`,** by number:

```lua
rooms.path(g, {
    path = road_path,
    origin = 'gate',
    path_id_base = 'trade_road_%d',
    path_map_name = 'The Old Trade Road',
    room_blueprints = road,
    path_room_list = {
        [12] = { id = 'western_bridge', name = 'The Western Bridge', desc = [[...]] },
    },
})
```

- **The path runs into it and on out of it:** `trade_road_11` north to `western_bridge`, then
  north to `trade_road_13`. There's no `trade_road_12`.
- **It takes nothing of the path's:** not its name, blueprint, `spawn`, `fields` or exit
  sentence. It's a `rooms.room` spec, so it gives its own `name`, `desc` (or a
  `room_blueprint`), `spawn`, `on` and other fields.
- **A list naming its number is an error.** An addendum, spawn or handler keyed to a single room
  is a mistake: it was meant for a room of the path, and would go nowhere. The load stops with
  `path_addendum_list[12]: room 12 is the single room western_bridge, which takes only its own spec`.

**As two paths meeting it:** add the room with `rooms.room`, end one path in it with `to`, and
start the next from it as `origin`. `path_id_start` carries the numbering on past it:

```lua
rooms.room(g, { id = 'western_bridge', name = 'The Western Bridge', desc = [[...]] })
rooms.path(g, { path = { rooms.W, ..., rooms.N }, origin = 'gate', to = 'western_bridge',
    path_id_base = 'trade_road_%d', ... })                      -- trade_road_1 to 11
rooms.path(g, { path = { rooms.N, ... }, origin = 'western_bridge', path_id_start = 13,
    path_id_base = 'trade_road_%d', ... })                      -- trade_road_13 on
```

This suits a room that joins more than one path, or roads laid out apart. The lists of the
second path are keyed from 13.

### `rooms.link(g, from, dir, to, opts)`

An exit from `from`, a room of the graph, through `dir` to `to`. Either room may be added before
or after the link. When `to` is in the graph too,
it also gets the way back, through `rooms.BACK[dir]`. That's how a loop closes, or two paths
meet. `to` may also be a room outside the graph, which then needs its own exit back in its own
definition. `{ one_way = true }` as `opts` leaves out the way back. `{ exit = rooms.door{...} }`
makes the link a door, the same door both ways ([below](#doors-and-gates-roomsdooropts)), and
`{ exit = rooms.command_exit{...} }` an exit taken by its words ([below](#command-exits-roomscommand_exitopts)).

### `rooms.room(g, spec)`

Adds one room. `spec` holds `sm.define.room`'s fields (`name`, `desc`, `maxlevel`, ...), passed
on as they are, and:

| Field | What it is |
|---|---|
| `id` | Its name (required), not yet in the graph. |
| `exits` | Exits of its own, `{ south = 'farm_track_2' }`. These are one way: use `rooms.link` for both. |
| `room_blueprint` | Description fields, in place of `desc`: the description is written by `define`, naming the room's exits then. |
| `adder_detail` | A sentence for the blueprint's description, after its base. |
| `spawn` | `rooms.spawn_group{...}` or `rooms.lair{...}`, or nil (see below). |
| `on` | The room's own hooks, `{ tick = function(ctx) ... end, ... }`, or nil (see [A room's own hooks](#a-rooms-own-hooks-on)). |
| `commands` | Commands only this room answers, such as JUMP EAST, or nil (see [A room's own commands](#a-rooms-own-commands-commands)). |

Returns the name.

### Doors and gates: `rooms.door(opts)`

A door or gate you can open, close, lock, pick and bash, as the gate at Silvermere's town
gates (1/1 east) is. It's an exit, not a room: give it where an exit is made.
- **On a link:** `rooms.link(g, 'yard', rooms.N, 'shed', { exit = rooms.door{ lock = 'open' } })`.
- **On a path:** `path_exit_list = { [5] = rooms.door{ gate = true, lock = 'locked' } }` is the
  exit into room 5, from room 4 (or from `origin`, for the first room).
- **Into a side room:** `rooms.side_room(g, 'yard', rooms.D, { id = 'cellar', ..., via = rooms.door{} })`.

| Field | What it is |
|---|---|
| `gate` | `true` for a Gate rather than a Door. They play alike: the name is what changes. |
| `lock` | `'open'`, `'closed'` (left out) or `'locked'`. |
| `bonus` | Added to the bash and pick-lock chances, 0 when left out: `-20` is harder, `-250` near hopeless (the door at 9/724 east). Above 0, the door never locks. |
| `open_steps` | Steps it stays open or unlocked once opened, 0 when left out. |
| `key` | The item that unlocks it: a number, or an `sm.id` name (your pack's when it has no `:`), or nil. |

```lua
-- Silvermere's town gate at 1/1 east: a locked gate, no bonus, no key
path_exit_list = { [1] = rb.door{ gate = true, lock = 'locked' } }
-- the keep door at 9/724 east: locked, near hopeless to bash or pick, open a step
rb.link(g, 'keep_yard', rb.E, 'keep_hall', { exit = rb.door{ lock = 'locked', bonus = -250, open_steps = 1 } })
```

- **One door, two rooms:** a door is the same door seen from both rooms. The server opens,
  locks and picks both sides together only when the far room has the matching door back, so
  commons always makes both. A door on a `one_way` link, or to a room outside the graph, is an
  error. So is a door into a path's first room when `origin` isn't in the graph.
- **In the description:** a door is a visible exit, named in the exits sentence like any other.
- **Checked when called:** an unknown field, a `lock` that isn't one of the three, a bonus above
  0 on a locked door, or a negative `open_steps` stops the load at your line.

### Command exits: `rooms.command_exit(opts)`

An exit taken by typing its words rather than its direction, and never listed among the room's
exits: the Darkwood's GO PATH (1/1398 south) is one. It's a Text exit, and it still takes a
direction slot of the room. Give it where an exit is made, as a door is: on a link, in a path's
`path_exit_list`, or as a side room's `via`.

| Field | What it is |
|---|---|
| `words` | 1 to 3 lines that take it: `{ 'go path', 'enter path', 'walk path' }`, or one as a string. |
| `you` | What the player sees going through. |
| `leave` | What the room they leave sees, `%s` the player. |
| `arrive` | What the room they reach sees, `%s` the player. |
| `back` | The way back. Left out, it's a plain exit, listed and taken by its direction. `rooms.command_exit{...}` gives it words of its own. |

```lua
-- the Darkwood's GO PATH, as 1/1398 has it
rb.link(g, 'darkwood_clearing', rb.S, 'small_path', { exit = rb.command_exit{
    words = { 'go path', 'enter path', 'walk path' },
    you = 'You push through the dense foliage, and walk onto a small path.',
    leave = '%s shoves aside the foliage, and disappears among the trees.',
    arrive = 'You hear a loud crashing sound, and %s appears through the trees!' } })
-- a hollow off a clearing, crawled into and out of
rb.side_room(g, 'clearing', rb.E, { id = 'hollow', name = 'Hollow', desc = [[...]],
    via = rb.command_exit{ words = 'crawl in', you = 'You crawl in.', leave = '%s crawls in.',
        arrive = '%s crawls out of the hollow.',
        back = rb.command_exit{ words = 'crawl out', you = 'You crawl out.',
            leave = '%s crawls out.', arrive = '%s crawls out of the hollow.' } } })
```

- **Its messages:** `define` writes the words and the three lines as two of your pack's messages,
  `<room>_<dir>_words` and `<room>_<dir>_way`.
- **Unlisted:** the room's exits sentence leaves it out, and typing its direction doesn't take
  it. Hint at it in the room's description or a path's addendum: "A narrow path leads off
  through the bushes."
- **`back`** needs the far room in the graph and the link both ways. A command exit to a room
  outside the graph, or on a `one_way` link, has no way back of commons' making.
- **Checked when called:** `words` that aren't 1 to 3 lines, a missing `you`, `leave` or
  `arrive`, an unknown field, or a `back` that isn't a command exit stops the load at your line.

### Hidden exits: `rooms.hidden_exit(opts)`

An exit that's found with SEARCH and then taken by its direction. Give it where an exit is made, as a door
is. The way back is a plain exit, so nobody is stuck on the far side.

| Field | What it is |
|---|---|
| `bonus` | Added to the chance that a search finds it, -100 to 100, or nil. |
| `on` | The exit's [hooks](https://jyurkiw.github.io/silvermere-modules/docs/hooks.html#exits), or nil: `before_search`, `found`, `before_pass`, `after_pass`. |

```lua
rb.link(g, 'trade_road_17', rb.W, 'goatpath_18', { exit = rb.hidden_exit{
    on = { before_pass = function(ctx, who)
        if who.number then return is_raider(who) end   -- of the monsters, only a raider
    end } } })
```

- **Unlisted:** the room's exits sentence leaves it out. A hint in the description is up to you.
- **Monsters:** none goes through a hidden exit by itself. A `before_pass` that answers `true` lets one through.
  `who.number` is a monster's kind and nil for a player, whom the hook above leaves to the game's own rule.

### `rooms.side_room(g, from, dir, spec)`

One room off another: a cave beside a road, a shed off a yard. `from` is a room of the graph,
added before or after: a path's, your own or one from `rooms.existing`. It gets the exit `dir` into the new
room, and the new room gets the way back, `rooms.BACK[dir]`. `spec.via` makes the way in a door
(`via = rooms.door{...}`, both sides) or a command exit (`via = rooms.command_exit{...}`). The rest of `spec` is `rooms.room`'s: `id`,
`name`, `desc` or `room_blueprint`, `spawn`, `on`, and any other `sm.define.room` field.

```lua
rooms.side_room(g, 'trade_road_33', rooms.NW, {
    id = 'orc_hole_1',
    name = 'The Old Trade Road',
    desc = [[A large sinkhole has opened up beside the road, ...]],
    spawn = rooms.lair { type = 'arena-spawn', monsters = { 50, 6, 48 }, min = 2, max = 5 },
    on = { after_enter = function(ctx, p) p:tell('War chants echo up from below.') end },
})
```

- **An exit already in use is an error.** If `from` already has an exit `dir` in the graph, the
  load stops with `room trade_road_33 already has an exit northwest` (at `define`, when `from` is
  added after the side room). So does a path or link that
  later tries to use that exit. The graph only knows the exits it made, so for a stock room,
  check its own exits yourself.
- **Its way back is made for it.** A `spec.exits` that gives that direction is an error. It may
  give other exits of its own, one way.
- **Its hooks** go straight in the spec as `on`. A path's rooms take theirs from
  `path_handler_list` instead.
- **Returns** the new room's name.

### `rooms.grid(g, opts)`

A field, a market square, a hall of pillars: rooms in rows and columns, each joined both ways to
its neighbours north, south, east and west. One cell, the entry, is joined to `origin`.

Cells are numbered from `0,0` in the **lower left**: x grows to the east and y to the north. A
3 by 2 grid entered from a lane to its south:

```text
y 1   field_0_1  field_1_1  well
y 0   field_0_0  field_1_0  field_2_0
                    ^ lane (north into 1,0)
```

```lua
local field = rooms.grid(g, {
    width = 3, height = 2,
    origin = 'farm_lane_3', direction = rooms.N, entry = { x = 1, y = 0 },
    grid_id_base = 'olgam_field_%d_%d',
    grid_map_name = 'A Trampled Field',
    room_blueprints = field_blueprint,
    grid_addendum_list = { ['0,1'] = 'A scarecrow leans against a broken post.' },
    grid_room_list = { ['2,1'] = { id = 'olgam_well', name = 'An Old Well', desc = [[...]] } },
    spawn = rooms.spawn_group { group = 'Wanderer', minlevel = 2, maxlevel = 3 },
    grid_spawn_list = { ['0,0'] = rooms.lair { group = 'Wanderer', genmonster = M.TAME_FROG, maxmonsters = 2 } },
})
-- field['1,0'] is 'olgam_field_1_0', field['2,1'] is 'olgam_well'
```

| Field | What it is |
|---|---|
| `width`, `height` | The grid's size in rooms, 1 or more each. |
| `origin` | The room the grid joins, as a path's `origin`: a room of the graph, added before or after the grid, is joined both ways; one never added (a name, or `{ map = m, room = r }`) gets only the way back. Leave it out, with `direction` and `entry`, for a grid on its own, and join it later with `rooms.link`. |
| `direction` | The way from `origin` into the grid: `rooms.N`, ... `rooms.U` or `rooms.D`. |
| `entry` | The cell `origin` leads into, `{ x = 1, y = 0 }`. It must be on the edge facing `origin` (below). |
| `grid_id_base` | The rooms' names, with two `%d`, for x then y: `'olgam_field_%d_%d'` gives `olgam_field_0_0`, `olgam_field_1_0`, ... |
| `grid_map_name` | The name every room is shown by. |
| `grid_room_list` | Single rooms by cell, in place of the grid's own room there: `{ ['2,1'] = { id = 'olgam_well', ... } }`, each a `rooms.room` spec. It keeps its exits to its neighbours, but takes nothing else of the grid's (name, blueprint, spawn, `fields`), so the lists below can't name its cell. |
| `grid_addendum_list` | Extra details by cell, `{ ['0,1'] = '...' }`, or nil. |
| `grid_wall_list` | Sides with a wall, by cell: `{ ['0,1'] = { rooms.E, rooms.W } }`, or nil. There's no exit through a wall from either room, so naming it from one is enough. A side with no neighbour may be named too, so a row of stalls can share one list. |
| `spawn` | `rooms.spawn_group{...}` or `rooms.lair{...}` for every room, or nil. |
| `grid_spawn_list` | A spawn group or lair by cell, in place of `spawn` there. |
| `grid_handler_list` | A room's own hooks by cell: `{ ['1,1'] = { after_enter = function(ctx, p) ... end } }`. Not with `fields.on`. |
| `room_blueprints` | The description fields of `build_room_desc`, as a path's. |
| `fields` | Other `sm.define.room` fields every room takes, or nil. |

**The lists are keyed `'x,y'`,** a string: `['2,1']`. Spaces are allowed (`['2, 1']`), but a
cell named twice, a key that isn't `x,y`, or a cell outside the grid stops the load:
`grid_addendum_list[3,1]: the grid has no cell 3,1 (x is 0 to 2, y is 0 to 1)`. To build the keys
in a loop, write `('%d,%d'):format(x, y)`.

**The entry is on the edge facing `origin`:**

| Going `direction` into the grid | The entry is on |
|---|---|
| north | the bottom row, y = 0 |
| south | the top row, y = height − 1 |
| east | the left column, x = 0 |
| west | the right column, x = width − 1 |
| northeast | the bottom row or the left column |
| northwest | the bottom row or the right column |
| southeast | the top row or the left column |
| southwest | the top row or the right column |
| up, down | any cell |

Anything else stops the load:
`entry 1,1: going north into the grid, the entry is on the bottom row (y = 0)`.

- **Only north, south, east and west inside.** No grid room has a diagonal, up or down exit to
  another grid room, so each one has those free: the entry takes one for its way back to
  `origin`, and a `rooms.link` or `rooms.side_room` can use the rest (a cellar under one cell, a
  path leaving a corner).
- **Field names are a grid's own.** A path's name given by habit is caught:
  `path_map_name is not a field of a grid (a grid has grid_map_name)`.
- **Returns** the rooms' names by cell, `'x,y'` = name.
- **More than one way in:** add them with `rooms.link` from the cells, after the grid.

### `rooms.polygon(g, opts)`

A pond, a wood, a cavern: an area of any shape. It's a grid with everything outside a polygon left out, and any
holes you poke in it. Give the corners in order round the edge, and every cell inside or on a side is a room:

```text
y 4         o  o
y 3   o  o  o  o  o
y 2   o  o  o  .  o
y 1   o  o  .  o  o
y 0      o  o  o
            ^ lane (north into 2,0)
```

```lua
local pond = rooms.polygon(g, {
    vertices = { { 1, 0 }, { 3, 0 }, { 4, 1 }, { 4, 3 }, { 3, 4 }, { 2, 4 }, { 0, 3 }, { 0, 1 } },
    holes = { '3,2', '2,1' },
    origin = 'farm_lane_3', direction = rooms.N, entry = { x = 2, y = 0 },
    grid_id_base = 'olgam_pond_%d_%d',
    grid_map_name = 'A Green Pond',
    room_blueprints = pond_blueprint,
})
-- pond['0,1'] is 'olgam_pond_0_1'
```

| Field | What it is |
|---|---|
| `vertices` | The corners, 3 or more, in order round the edge, either way: `{ x, y }` each, numbers 0 or more. They needn't be whole. The sides mustn't cross. |
| `holes` | Cells left out, `{ '3,2', '2,1' }`, each inside the polygon, or nil. |

**Every other field is [`rooms.grid`](#roomsgridg-opts)'s,** but `width` and `height`, which it doesn't take: `origin`, `direction`,
`entry`, the `grid_` lists, `spawn`, `room_blueprints` and `fields`. The rooms keep the names and keys of
their cells on the square grid, so a shape moved off `0,0` has no `pond_0_0`.

- **The entry** has no room of the polygon on the side `origin` is on: going north, none south of it.
  A cell beside a hole will do. Up and down reach any cell.
- **In one piece.** A room that no other reaches, because of the shape or a hole, stops the load:
  `cell 0,1 is cut off from cell 2,0`. Diagonals don't count, since no exit goes that way. Walls
  (`grid_wall_list`) aren't looked at.
- **It doesn't know what's around it.** Two areas may be drawn over the same ground on a map: work out where it
  lies from its entry.

### `rooms.spawn_group(opts)` and `rooms.lair(opts)`

What a room spawns: a stock lair, an arena-spawn lair, or a room monsters appear in and wander
through. Pass either one as `spawn`:
- on `rooms.room` or `rooms.side_room`;
- in `rooms.existing`'s fields;
- on `rooms.path`, for every room;
- in `path_spawn_list`, for one step.

`rooms.lair` takes a `type`, which says which kind of lair it is:

| `type` | What it is |
|---|---|
| `'basic'` (left out) | A stock lair, filled by the game's own spawner from a monster type. The fields below. |
| `'arena-spawn'` | A lair filled from a list of monsters, as an arena is: one monster a player. Its own fields, [below](#arena-spawn-lairs). |
| `'budget'` | A lair that grows with the characters who walk in, until its budget is spent. Its own fields, [below](#lairs-with-a-budget). |
| `'den'` | A lair drawn anew each time from a list: so many monsters, on odds you give. Its own fields, [below](#dens). |

The fields of `rooms.spawn_group` and a basic `rooms.lair`:

| Field | What it is |
|---|---|
| `group` | The monster type the room spawns (required): a name, `'Wanderer'`, `'Group3'`, `'Lair'`, ..., or its number. `rooms.GROUPS` lists the names: `Lair` 0, `Wanderer` 1, `NPC` 2, `Living` 3, `Random` 4, `Guard` 5, `Group1` to `Group30` 6 to 35, `Arena` 36, `Angel` 37, `Quest` 38. A monster belongs to the type its `montype` names. |
| `minlevel`, `maxlevel` | The band of `genindex` the room spawns from: only monsters of the type whose `genindex` is in it. Not character levels, despite the names. Give both or neither: leave them out for a lair of its `genmonster`, or a room that only sets its group. |
| `maxmonsters` | The most monsters the room holds, 1 to 15. Required for a lair, where it's the lair's size. |
| `regendelay` | Minutes after a kill before the room spawns again, or nil. |
| `genmonster` | One monster number the room may spawn as well as the band, or nil. A stock one, or `sm.id.monster('...')` for one your pack makes. Only one: for several, use an [arena-spawn lair](#arena-spawn-lairs) and its `monsters` list. |

They become the room's `mongroup`, `minlevel`, `maxlevel`, `maxmonsters`, `regendelay` and
`genmonster`. `rooms.lair` also sets `room_type = 'Lair'`.

- **A spawn group:** while players are in the room, the spawner now and then makes a monster from
  the band, or the room's `genmonster`, up to `maxmonsters`. The type's monsters also wander
  only into rooms whose `mongroup` is their type, so one group on a whole road keeps its
  wanderers on it.
- **A lair:** when a player walks in and no other player is there, it fills up to `maxmonsters`
  from the band. `smt mudplay-set` shows it as a lair in MudPlay.
- **Only a group:** `rooms.spawn_group{ group = 'Wanderer' }` sets just the room's type, so that
  type's monsters may wander in. The Old Trade Road's rooms do this.
- **Checked when called:** an unknown type, half a band or one whose `minlevel` is above its
  `maxlevel`, a lair with no `maxmonsters`, a size over 15, several
  monsters where `genmonster` takes one, or an unknown field stops the load at your line.
- **One or the other:** a room given `spawn` can't also give `mongroup`, `minlevel`,
  `maxlevel`, `maxmonsters`, `regendelay`, `genmonster` or `room_type` itself. Neither can a
  path's `fields` alongside its `spawn`. An arena-spawn lair may stand beside `room_type`: a shop
  with its keeper, say.
- **A step's lair replaces the path's group** for that room. It doesn't add to it.
- **No spawning:** a room with no `spawn` spawns nothing from the graph. A stock room keeps what
  it had. For a room that must never spawn on its own, give `maxlevel = 0` instead of `spawn`.

```lua
rooms.path(g, {
    path = road_path,
    origin = 'gate',
    path_id_base = 'trade_road_%d',
    path_map_name = 'The Old Trade Road',
    room_blueprints = road,
    spawn = rooms.spawn_group { group = 'Wanderer', minlevel = 1, maxlevel = 4 },
    path_spawn_list = {
        [17] = rooms.lair { group = 'Group3', minlevel = 2, maxlevel = 5, maxmonsters = 3 },
    },
})
rooms.existing(g, 'gate', M.GATE, { name = 'Western Gate',
    spawn = rooms.spawn_group { group = 'Wanderer', minlevel = 1, maxlevel = 2, maxmonsters = 2 } })
```

#### Lairs with a budget

`rooms.lair { type = 'budget', ... }` has more in it for a party than for one. The first character who walks in finds
from `min` to `most` monsters. Each one after that rolls for one more, or several, once. Each monster takes its cost from
the lair's budget, and when that's spent no more come. Nobody's level makes a difference. Most lairs need only
`monsters` and `most`.

| Field | What it is | Left out |
|---|---|---|
| `type` | `'budget'` (required). | |
| `monsters` | The monsters it draws from: numbers, or `{ number, weight = n, cost = n, most = n }`. `weight` is how often against the others, `cost` is used in place of what's worked out, and `most` is the most of that kind alive at once. | give this or `band` |
| `band` | In place of `monsters`, what the game would draw from: `{ group = 'Group13', minlevel = 2000, maxlevel = 2002 }`. They're `genindex` numbers, not levels. | |
| `budget` | What all its monsters may cost together. | worked out, so that the first character's monsters are on average the first of `shares` |
| `min`, `most` | The fewest and the most that come for the first character. | 1, 3 |
| `shares` | Percent of the budget open to the first, the second and each later character. Past the end, the last one counts. The first only sizes a budget that's left out. | `{ 33, 50, 67, 83, 100 }` |
| `miss` | Percent that the first (always 0), the second and each later character brings none. | `{ 0, 25, 0, 25, 0 }` |
| `spend` | Percent that a character brings all that their share pays for; the first, `most`. Else the first brings any number from `min` to `most`, and the others one. | 40 |
| `cooldown` | Minutes from the first that came until the budget is whole again and everybody may bring more. | 5 |
| `window` | Seconds from the first that came in which other characters bring theirs. Then what's left of the budget is gone until the cooldown is over. `false`: it stays open all the cooldown. | 9 |
| `auto` | When a cooldown is over with characters still in the room, the percent it fills around them. Tried once a cooldown. 0: never. | 35 |
| `limit` | The most of its monsters alive at once, whatever the budget, 1 to 15. | 15 |
| `always` | Kinds that come first, one of each, when it starts to fill. They're paid for, and part of the first character's share. | none |
| `when` | A function. Monsters come only while it returns `true`. | always |
| `formula` | Numbers for working out costs, in place of the usual ones (below). | |
| `group` | The room's monster type, by name or number, for wanderers. It spawns nothing from it. | |

```lua
rooms.side_room(g, 'path_9', rooms.NE, {
    id = 'goblin_hole', name = 'A Goblin Hole', desc = '...',
    spawn = rooms.lair { type = 'budget',
        monsters = { { TRIBESMAN, weight = 3 }, { SHAMAN, most = 1 } },
        most = 2, cooldown = 5 },
})
```

A tribesman costs 22 and a shaman 42. One character finds one or two of them, and the budget comes to 140. A party of
five that walks in together finds from three to six.

- **A character's roll** may bring any monster that what's left of the whole budget pays for, so somebody who's sure of
  one gets it. `shares` hold back only what comes after that one.
- **One that costs too much** gives way to the next cheaper of the list, until one fits or there are none.

- **A budget has to pay for `min` of its cheapest,** and for `always`. One that doesn't leaves the lair empty, and the
  server's log says which room and why. In a pack's test, `commons.lairs.problems()` lists them, in a hook. One that's
  left out always does.
- **What a monster costs** is what it would do to one weak fighter before that fighter killed it: its hit points, AC
  and DR, times its damage for its energy and how often it hits. Twice as tough and twice as hard is twice the cost. What
  a script does, poison and summoning aren't in a monster's record. Say what they do with
  [`lairs.worth` and `lairs.spell`](https://github.com/jyurkiw/silvermere-modules/blob/main/book/src/docs/api/commons.md#commonslairs),
  or give the monster a `cost` here.
  [Every zone monster's cost](https://github.com/jyurkiw/silvermere-modules/blob/main/design/lairs/costs.md) is listed.
- **Those still alive when a cooldown ends** are paid for out of the new budget, so it never piles up.
- **For a boss,** give it `most = 1` in the list: one comes, whoever walks in.

**For a whole pack,** put the numbers most of its lairs share in its `pack.toml`. A lair's own fields go before them:

```toml
[settings.lair]
cooldown = 8
auto = 20

[settings.lair.formula]
damage = 60
```

<details><summary>The formula's numbers</summary>

They're the fighter each monster is measured against, always the same one:

| Number | What it is | Usual |
|---|---|---|
| `attack` | Their attack value, against the monster's AC | 90 |
| `damage` | What they do in a round when all of it lands. The monster's DR comes off | 25 |
| `ac` | Their armour class, against the monster's accuracy | 25 |
| `dr` | What each blow at them loses | 1 |
| `least` | The least a monster counts as doing in a round, for one that hardly hurts | 1 |
| `power` | How fast the cost rises. 0.5 is a square root | 0.5 |
| `scale` | What it's all multiplied by. It changes the size of the numbers and nothing else, so change the budgets with it | 10 |

For monsters of level 40 a stronger fighter tells them apart better. Only the monsters of one lair are ever compared.

</details>

The reasons for all this are in [design/lairs](https://github.com/jyurkiw/silvermere-modules/blob/main/design/lairs/README.md).

#### Dens

`rooms.lair { type = 'den', ... }` is a lair that's different each time. When a player walks in it
draws how many there are, and which. They're all there at once, before the player is shown the room, and it draws again some minutes after the
last of them is dead.

| Field | What it is |
|---|---|
| `type` | `'den'` (required). |
| `monsters` | The monsters it draws from (required): numbers, or `{ number, weight = n }` for one drawn more often. |
| `count` | How many (required): a number, or a weight for each, `{ [2] = 1, [3] = 2, [4] = 1 }`. |
| `always` | Kinds it holds one each of, or nil. They're part of `count`, and the rest comes from `monsters`. |
| `few` | Kinds there shouldn't be many of, such as casters, or nil. At most half the lair, rounded up, is of these. |
| `delay` | Minutes from the death of the last of them until it draws again. 0 when left out. |
| `chance` | The percent it draws at all when it's due, 100 when left out. When it doesn't, it stands empty for another `delay` minutes, so it needs a `delay`. For a row of stalls that shouldn't all be full. |
| `when` | A function, or nil. The den fills only while it returns `true`: one that stands empty during an event, say. Those already in it stay. |
| `group` | The room's monster type, by name or number, for wanderers, or nil. It spawns nothing from it. |

```lua
rooms.side_room(g, 'path_9', rooms.NE, {
    id = 'cave', name = 'A Wet Cave', desc = '...',
    spawn = rooms.lair { type = 'den', monsters = { { ORC, weight = 2 }, PRIEST },
        count = { [2] = 1, [3] = 2, [4] = 1 }, few = { PRIEST }, delay = 5 },
})
```

Four times out of eight this cave holds three, and two or four the rest of the time (`count`'s weights add up to 4: a quarter,
half, a quarter). Two orcs are drawn for each priest, but never more than one priest in a lair of two.

- **Its monsters count wherever they are.** One that has followed a player out is still alive, so the den waits for it.
- **Others in the room don't count:** something that wandered in neither fills the den nor stops it filling.
- **Against `arena-spawn`:** an arena tops itself up while you fight, one a player. A den is one fight, and then quiet.

#### Arena-spawn lairs

`rooms.lair { type = 'arena-spawn', ... }` fills the room from a list of monsters, as the orc
hole and the Newhaven arena do. Each combat round while players are in it, it spawns up to
`per_round` monsters, until the room holds one monster a player, at least `min` and at most
`max`. Monsters already in the room count toward that, the list's or not.

| Field | What it is |
|---|---|
| `type` | `'arena-spawn'` (required). |
| `monsters` | The monsters it spawns (required): numbers, or `{ number, weight = n }` for one drawn more often. Stock numbers, or `sm.id.monster('...')` for your own. |
| `max` | The most monsters it fills to (required), 1 to 15. |
| `min` | The fewest it fills to, even with one player: 0 to `max`, 1 when left out. |
| `per_round` | The most it spawns in one round, 1 when left out. |
| `always` | Monsters the room keeps one of each, or nil: `{ ENGINEER }`. While the room has room for more, each it has none of is spawned before the list's random ones, so a squad always has its engineer. At most `max` of them. |
| `chance` | The percent of rounds that spawn at all, 100 when left out. |
| `delay` | `true` waits out the room's `regendelay` after a kill. Left out, it doesn't. |
| `regendelay` | The minutes after a kill before it spawns again, 1 or more, or nil. It becomes the room's `regendelay` and turns `delay` on, so a squad cut down stays down a while. Not with `delay = false`. |
| `group` | The room's monster type, by name or number, for wanderers, or nil. It spawns nothing from it. |

- **The room:** it gets `minlevel = 0` and `maxlevel = 0`, so the game spawns nothing in it on
  its own, and `maxmonsters = max`, so there's room for the list's monsters. It stays a
  Normal room, not a stock Lair.
- **The handler:** `define` registers the room's tick hook through
  [`commons.spawns.room`](https://github.com/jyurkiw/silvermere-modules/blob/main/book/src/docs/packs.md#library-packs-and-commons), with the
  room's number, so you never write the `sm.room.on` loop yourself.
- **It goes through the game's generator,** so the room's `maxmonsters`, its area limit and
  each monster's alive limit still hold.
- **A room nobody is in doesn't tick,** so it's empty as a player walks in, and starts to fill on the next combat
  round. A `chance` makes the wait longer: with `chance = 25` it's four rounds on average, and more than ten about
  one time in twenty. For monsters that are there when the player walks in, use a [den](#dens).
- **Checked when called:** an empty or bad `monsters`, a `min` above `max`, a `max` over 15, or
  a field it doesn't take stops the load at your line.
- **MudPlay** doesn't show it as a lair, since its monsters come from a hook, not from the room's
  fields. See the road design's pinned note.

```lua
rooms.side_room(g, 'trade_road_33', rooms.NW, {
    id = 'orc_hole_1', name = 'The Old Trade Road', desc = '...',
    spawn = rooms.lair { type = 'arena-spawn', group = 'Wanderer',
        monsters = { 50, 6, 48, 18, 479, M.GOBLIN_TRIBESMAN }, min = 2, max = 5, per_round = 2 },
})
```

To check what it spawns without a server, run the pack's file with mock_sm's
[`run.lua`](https://github.com/jyurkiw/silvermere-modules/blob/main/tools/mock_sm/README.md#playing-combat-rounds), which plays a few rounds
and prints each spawn.

> **Later: a room's own spawn line.** A spawning monster announces itself with its kind's
> `arrivemsg`, the same in every room. Once silvermere-lua has a `before_spawn` hook that can
> set the line ([jyurkiw/silvermere-lua#79](https://github.com/jyurkiw/silvermere-lua/issues/79)),
> `rooms.spawn_group` and `rooms.lair` will take an `arrive` field for it.

### A room's own commands: `commands`

A word that does something only in one room: JUMP off a bridge, CLIMB a tree, SWIM a river.
Each way the command can be given takes the player somewhere, to one room or one of several
by weight, with a line for them and for the rooms they leave and land in. Give `commands` in
a room's spec (`rooms.room`, `rooms.side_room`, a path's `path_room_list`) or in
`rooms.existing`'s fields:

```lua
path_room_list = {
    [12] = {
        id = 'western_bridge', ...,
        commands = {
            jump = {
                usage = 'Jump which way? East or west, over the railing into the river.',
                ways = {
                    east = {
                        to = { { map = 1, room = 2377, weight = 40 },
                               { map = 1, room = 2378, weight = 60 } },
                        you = 'You climb the east railing and leap into the Silver River!',
                        room = '%s climbs the east railing and leaps into the river!',
                        arrive = '%s plunges into the river from the bridge above!',
                    },
                    west = { ... },
                },
            },
        },
    },
},
```

| Field | What it is |
|---|---|
| the key | The command word: `jump`. Letters, digits and `_`, starting with a letter. |
| `ways` | The words that may follow it (required), each a way: `east`, `west`, `rope`, .... A way named after a direction also answers to its short name, so `jump e` works. |
| `usage` | The line for the word alone or with a way it doesn't know, or nil. Without it, such a line goes on to the game's own commands. |
| `min` | The fewest letters of the word a player may type, 1 to its length. The whole word when left out, so `j` doesn't take over other commands. |

Each way:

| Field | What it is |
|---|---|
| `to` | Where it leads: one room, or a list of them each with `weight` (1 when left out). A room is a name in the graph or `{ map = m, room = r }`. `{ { map = 1, room = 2377, weight = 40 }, { map = 1, room = 2378, weight = 60 } }` lands in 2377 40% of the time. Left out, the way only tells: READ MAP, LOOK UNDER BED. |
| `you` | The player's line (required), or a list of lines told one at a time. |
| `room` | The line the others in the room see, `%s` the player's name, or nil. |
| `arrive` | The line the room they land in sees, `%s` the player's name, or nil. Only with `to`. |
| `land` | The player's line once they're there, or nil. Only with `to`. |
| `damage` | `{ least, most }`: hit points the landing costs them, drawn each time, or nil. It can kill. Only with `to`. |

- **Only in its room:** each command is a script command (`sm.command`) that takes the line
  only from a player standing in its room. Anywhere else, the line goes on to the next script
  and then the game, so two rooms may each have their own JUMP.
- **The move** is a teleport's (`sm.room.move`): the player sees the room they land in, and
  their followers stay behind.
- **Checked when called:** an unknown field, a way with no `you`, an empty `to`, a bad weight or
  a `min` out of range stops the load at your line. A `to` naming a room the graph doesn't have
  stops it at `define`.
- **Testing it:** a command needs a server to type into, so mock_sm only prints its
  registration. The road's tests (`zones/old_trade_road/tests/road.rs`) type JUMP and count the
  landings.

**For a room that's already made,** `rooms.commands(map, room, commands)` gives it the same commands. Each `to` is a
room by its map and number.

### A room's own hooks: `on`

A room can carry its own [room hooks](https://github.com/jyurkiw/silvermere-lua/blob/main/docs/scripting.md#room-hooks),
for logic only it has: a line when someone walks in, a door that won't open, a trap. They're
`sm.define.room`'s `on` field, `{ event = function, ... }`, with the events `before_enter`,
`before_exit`, `after_enter`, `after_exit` and `tick`. Each is called as `fn(ctx, who)`.
- **On a single room:** give `on` in the spec of `rooms.room` or `rooms.side_room`, or in
  `rooms.existing`'s fields.
- **On a path's rooms:** give `path_handler_list`, keyed by step, as `path_addendum_list` is:

  ```lua
  rooms.path(g, {
      ...,
      path_handler_list = {
          [5] = { after_enter = function(ctx, p) p:tell('Crows watch you from the fence.') end },
      },
  })
  ```

- **Checked when called:** each value must be a function. A step the path doesn't have is an
  error.
- **With a lair:** an arena-spawn lair's tick and a room's own `tick` both run.

### `rooms.define(g, opts)`

Defines every room of the graph, in the order they were added, with `sm.define.room`. A room
from `rooms.existing` is changed rather than made (see above). First it finishes the links that
named a room added after them, in the order they were made.

| Field | What it is |
|---|---|
| `pack` | Your pack's name (required). |
| `map` | The map of every room that doesn't give its own. |

- **Exits:** each room gets every exit the graph holds for it. One exit used for two different
  rooms stops the load with the room and the direction, at the line that made the second one.
- **Descriptions:** a room with a blueprint gets `build_room_desc` of it, naming its exits in
  the order they were made. On a path that's the way back first, then the way on, then any
  branch or link. Three exits or more take the blueprint's second verb.
- **Arena-spawn lairs:** once such a room is defined, `define` registers its spawn list's tick
  hook with the room's number.
- **What it doesn't set:** the rooms come out plain, with no flags, and with no spawning unless
  they're given a `spawn`. Give other fields in a room's spec or a path's `fields`.

```lua
local g = rooms.graph()
rooms.existing(g, 'gate', M.GATE)
local road = {
    room_desc = 'The old trade road runs through open fields.',
    verb_list = { 'runs', 'spreads out' },
    room_exit_desc = ' The road %s into the distance to the %s.',
    room_exit_addt = ', the %s',
    room_exit_addt_final = ', and the %s',
}
rooms.path(g, {
    path = { rooms.W, rooms.W, rooms.NW },
    origin = 'gate',
    path_id_base = 'trade_road_%d',
    path_map_name = 'The Old Trade Road',
    path_addendum_list = { [2] = 'Flies swarm a dead cow beside the road.' },
    room_blueprints = road,
})
rooms.path(g, {
    path = { rooms.N },
    origin = 'trade_road_2',
    path_id_base = 'farm_track_%d',
    path_map_name = 'A Farm Track',
    room_blueprints = road,
})
rooms.define(g, { pack = 'old_trade_road', map = M.MAP })
-- trade_road_2: 'The old trade road runs through open fields. Flies swarm a dead cow beside
-- the road. The road spreads out into the distance to the east, the northwest, and the north.'
```

A description is wrapped to the room's lines and may need at most 7. A long base and an
addendum can run past that, and the load then stops with the count.

### `rooms.build_room_desc(opts)`

A room's description: the base paragraph, an optional detail, then a sentence naming the
exits. Returns the text.

| Field | What it is |
|---|---|
| `room_desc` | The base paragraph. |
| `directions_out` | The exits, a list of direction names, in the order the sentence names them. With none, there is no exits sentence. |
| `verb_list` | Two verbs: the first for one or two exits, the second for three or more (a crossroads). `{ 'runs', 'spreads out' }` when left out. |
| `room_exit_desc` | The exits sentence, with two `%s`: the verb, then the directions. Give this or `room_exit_noun`. |
| `room_exit_noun` | A word to write that sentence from, in place of `room_exit_desc`: `'road'` gives `' The road %s to the %s.'`. A `room_exit_desc` given as well wins. |
| `room_exit_addt` | Each middle direction, with one `%s`: `', the %s'` when left out. |
| `room_exit_addt_final` | The last direction, with one `%s`: `', and the %s'` when left out. |
| `adder_detail` | A sentence between the base and the exits, or nil. |

```lua
rooms.build_room_desc {
    room_desc = 'A square.', directions_out = { rooms.N, rooms.E, rooms.S },
    verb_list = { 'runs', 'spreads out' }, room_exit_desc = ' The road %s to the %s.',
    room_exit_addt = ', the %s', room_exit_addt_final = ', and the %s',
}
-- 'A square. The road spreads out to the north, the east, and the south.'
```

### `rooms.room_blueprint_factory(base)`

A fresh `opts` table for `build_room_desc`, with the description fields (`room_exit_noun` among them) copied from `base`.
`directions_out` and `adder_detail` start as nil: set them for each room. One `base` then
serves every room on a road.

## `commons.monsters`

Defines a basic monster in one call. A monster with two attacks takes eleven definitions or
more by hand (six messages for its attacks, an arrival, a death, a name list and a talk block,
and the monster). Here you write the words and the builder defines each record.

### `monsters.build_monster(opts)`

Defines the monster and every record it names, and returns the monster's number. `opts` takes
all of `sm.define.monster`'s fields, passed on as they are, plus these:

| Field | Defines | Named in the monster as |
|---|---|---|
| `pack` | (required) your pack's name: every record below is in its namespace | |
| `attacks` | For each attack with a `verb`: its hit, turned and missed messages, `<id>_<name>`, `<id>_<name>_turned`, `<id>_<name>_missed` | the attack's `hitmsg`, `defmsg`, `missmsg` |
| `arrive` | The arrival line, `<id>_arrives`, with two `%s`. **Their order depends on `names`:** with a name list the name comes first, then where it came from (`'%s arrives from %s.'`); without one the game gives where it came from first (`'From %s, %s shuffles in.'`), as the stock game does. A monster that only spawns (no direction) gets `nowhere` | `arrivemsg` |
| `death` | The death line, `<id>_dies` | `deathmsg` |
| `names` | A name list, `<id>_names` (see `monsters.name_list`) | `namelist` |
| `greeting` | What it says to GREET, `<id>_greeting`, the talk block's link | `talktext` (with `answers`) |
| `answers` | Its ASK answers, `{ { 'KEYWORD', 'answer' }, ... }`: each `<id>_answer_<n>`, listed in the talk block `<id>_talk` in that order. An answer with `clause = 'name'` runs that [`sm.clause`](https://github.com/jyurkiw/silvermere-lua/blob/main/docs/scripting.md#the-lua-clause-in-text-scripts) after its text, through a script block `<id>_answer_<n>_lua` the answer links to | `talktext` |

An attack takes the game's fields (`pct`, `accuracy`, `min`, `max`, `energy`) and:

- **`name`:** its part of its messages' names (`stab` gives `goblin_tribesman_stab`). Left out,
  it's the attack's place in the list.
- **`verb`:** what a hit does: "the goblin *stabs* you for 5 damage!".
- **`miss_verb`:** what a turned or missed blow does: "the goblin *lunges at* you and misses!".
  Left out, it's `verb`.
- **`hitmsg`, `defmsg`, `missmsg`:** any the attack gives itself is kept, and the builder writes
  only the others. An attack with no `verb` gets none written: it keeps its own, or the game's
  lines (a monster without a `weapon` must give all three).

ASK matches the keywords in the order given, and the first match answers, so put long
keywords before short ones they contain.

An answer that must do something, or say something that depends on the player, names a
clause: the game shows the answer's text, then runs the clause with the player who asked.
Clause names are shared by every pack, so start yours with your pack's name.

```lua
sm.clause('old_trade_road_forde_that', function(p)
    p:tell('"That what? Speak up."')
end)
-- in build_monster's answers:
{ 'THAT', 'Old Forde eyes you.', clause = 'old_trade_road_forde_that' },
```

```lua
monsters.build_monster {
    pack = 'old_trade_road',
    id = 'goblin_tribesman', name = 'goblin tribesman',
    desc = [[A wiry goblin in patchwork hide armor, armed with a crude spear.]],
    gender = 'it', alignment = 'chaotic evil',
    level = 3, exp = 25, maxhp = 45, hpregen = 3, energy = 1000,
    ac = 14, dr = 1, bsdefense = 0,
    montype = 'Wanderer', genindex = 4, followpct = 40,
    attacks = {
        { name = 'stab', verb = 'stabs', miss_verb = 'lunges at',
          pct = 80, accuracy = 35, min = 2, max = 9, energy = 350 },
        { name = 'throw', verb = 'throws offal at',
          pct = 20, accuracy = 25, min = 1, max = 5, energy = 200 },
    },
    cash = { copper = 25, silver = 3 },
    arrive = '%s arrives from %s.',
    death = 'The goblin tribesman collapses into a heap and expires!',
    names = { before = { 'small', 'cowardly', 'greasy' }, keep = true },
    greeting = 'The goblin tribesman grins at you and says, "I\'ll take your coin, and your life!"',
}
```

The book's [monster tutorial](https://github.com/jyurkiw/silvermere-modules/blob/main/book/src/tutorials/monsters.md#13-the-same-thief-with-commons)
builds its orc thief both ways.

### `monsters.attack_texts(verb, miss_verb)`

An attack's three messages, each a list of the three texts the game reads, in its order
(silvermere-lua's `design/monsters-survey.md`, section 6):

| Message | Text 1 | Text 2 | Text 3 |
|---|---|---|---|
| `hit` | "%s *verb* you for %d damage!" (to the player) | "%s *verb* %s for %d damage!" (to the room) | unused, `''` |
| `turned` | "%s *miss_verb* you, but your armor turns the blow!" (to the player) | "... %s%s, but their armor turns the blow!" (to the room) | "%s *miss_verb* you, but you dodge!" (a dodge, to the player) |
| `missed` | "%s *miss_verb* %s%s, who dodges!" (a dodge, to the room) | "%s *miss_verb* you and misses!" (to the player) | "... %s%s, but they dodge!" (to the room) |

A text the game reads can't be empty, or it sends a blank line, so every read text is filled.

### `monsters.name_list(names)`

The text of a name list, a line each:

| Field | Line | Effect |
|---|---|---|
| `before = { 'small', ... }` | `B:small` | a word before its name: "small goblin tribesman" |
| `after = { ... }` | `A:...` | a word after its name |
| `replace = { ... }` | `F:...` | a name in place of its own |
| `keep = true` | `N:` | its own name, unchanged |

The lines go in that order, with `N:` last. The game walks the list and stops at each line
with a 1-in-10 chance, so the last line is the likeliest: with `keep = true`, most spawns keep
their own name.
<!-- ANCHOR_END: builders -->

## `commons.areas`

For the server, not for your Lua. When a pack's `areas/*.json` gives a room an `arena`, a `den`, a `lair` with a budget or `commands`, the
server hands them to this file, which makes them with `commons.spawns`, `commons.lairs` and `commons.rooms`. So a pack with any of
them needs `commons` in its `depends`: 0.9.0 or later, and 0.10.0 for a `lair` with a budget.

One call is for libraries: `areas.arenas(map)`, from 0.11.0, is the list of the arenas made on a map so far, each a table with its `map`,
`room`, `always` and `delay`. [realm](../realm) uses it to have a shop's keeper in the shop as a player walks in.
