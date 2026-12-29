# New rooms and a new map: the Old Trade Road

The `old_trade_road` pack builds a new zone west of the city. So far it does two things:
- it turns a stock room, the Intersection of Westwall St. & Crown St. (1/47), into the city's Western Gate;
- it opens a new map west of the gate, where the Old Trade Road starts.

This tutorial goes through both, and then shows how to add rooms of your own and put monsters in them.

> **The pack's rooms are JSON now.** They were moved out of Lua into [`areas/`](https://github.com/jyurkiw/silvermere-modules/tree/main/zones/old_trade_road/areas), a file for each place, where the studio can show them on a map and change them. The Lua here still works, and is what to use for rooms a script makes up as it goes, like the corn maze's. The code below isn't in the pack any more.

> **Sections 3 to 7 write every room out in full, on purpose.** The gate's change, the first room, every exit and the way back from each are written by hand, so you can see the base structure a room is made of and what each piece does. Real packs don't build zones this way: [section 8](#8-a-zone-as-a-graph-with-commons) builds the same gate and road with commons' room graph, which writes the exits both ways and the descriptions for you, and then goes on to branches and loops. Read sections 3 to 7 to understand rooms; use section 8 to make them.

You'll use:

- `sm.define.room` with `change`, to lay changes over a stock room
- `sm.define.room` with `id` and `map`, to make a new room
- `sm.id.map`, `sm.map.next` and `sm.map.next_room`, for map and room numbers
- `exits`, and `desc` given as one paragraph
- commons' room graph: `rooms.graph`, `rooms.existing`, `rooms.path`, `rooms.link` and `rooms.define`
- the room fields that spawn monsters, and `sm.room.spawn`

The road, its bridge and the orc hole are in [`areas/road.json`](https://github.com/jyurkiw/silvermere-modules/blob/main/zones/old_trade_road/areas/road.json) today. The plan for the whole zone is [`zones/old_trade_road/design/old_trade_road.md`](https://github.com/jyurkiw/silvermere-modules/blob/main/zones/old_trade_road/design/old_trade_road.md). The pack needs silvermere-lua's new rooms and maps (its `rooms/04-new-rooms` branch).

## 1. Draw the map first

A room's exits are only a list of directions. It's easy to send two rooms to the same spot, or to forget a way back. So draw the zone before you write it.

[`tools/zonemap.py`](https://github.com/jyurkiw/silvermere-modules/blob/main/tools/zonemap.py) does this for the Old Trade Road:
- **The walk:** it takes the road as a list of steps (`W W W NW N ...`).
- **The check:** it lays the steps out on a grid and stops if two rooms land on the same square.
- **The drawing:** it prints the map, with the rooms numbered in walking order.

Change `MAIN` and `BRANCH` at its top for your own zone, and run it with `python tools/zonemap.py`.

## 2. A new map

Room numbers start again on each map, so a room is always a map and a number. The pack's rooms go on a map of their own:

```lua
M.MAP = sm.id.map('old_trade_road')
```

- **The first time** the pack is installed, `sm.id.map` gives the name the lowest map number that nothing uses. The game's own maps are 1-17, so on a stock world that's 18.
- **After that,** the number is kept in `scripts/ids.lock`, as `map old_trade_road:old_trade_road = 18`. Another pack installed later gets 19, and this map stays 18.
- **Reading without taking:** `sm.map.next()` tells you which number the next new map would get, and `sm.map.exists(18)` whether the world has a map. Neither takes a number.

## 3. Changing a stock room: an overlay

Room 1/47 stays a stock room. The pack lays changes over it:

```lua
M.GATE = { map = 1, room = 47 }

sm.define.room{ change = M.GATE, name = 'Western Gate',
  desc = [[Before you stands the Western Gates of Silvermere. Smaller than the Main gates
    across the city, they stand over ten feet high, ... while Crown street angles
    off to the east.]],
  exits = { west = 'trade_road_1' } }
```

- **Only the fields you give change.** The gate keeps its stock exits north, south and east, its light, and the rest. `exits` here adds a west exit and touches no other direction.
- **The database never changes.** The change is made in memory each time the server starts. Remove the pack, and the next start has the stock intersection back.
- **Several changes to one room** apply in load order, each over the last.
- **Write your own text.** A change only needs the fields it changes, so there's no need to copy a stock room's text into a pack. Keep it that way, so the pack can be shared without any of the game's files in it.

## 4. Descriptions

`desc` can be one paragraph, as above:
- **Wrapping:** the definition breaks the paragraph into the room's lines, up to 70 characters each, at the spaces.
- **Length:** a room has 7 lines. A paragraph that needs more is an error that says how many it needs.
- **Don't indent.** The game indents a description 4 spaces when it shows it, and wraps it to the player's screen.
- **Line by line:** a list, `desc = { 'line one', 'line two' }`, is kept exactly as written instead.

**Long paragraphs:** write them as a Lua long string, `[[ ... ]]`, as the gate's is. It can go over as many lines of the script as you like:
- **Line breaks count as spaces.** The wrap treats any run of spaces and line breaks as one space, so the script's lines needn't match the room's, and the indent at the start of each line is dropped.
- **Don't build a paragraph with `..`.** Lua joins `'...gates' .. 'across...'` with nothing between them, giving "gatesacross". The server only sees the joined string, so it can't put the space back.
- **The one thing a long string can't hold is `]]`.** If a description ever needs it, use `[=[ ... ]=]`.

## 5. A new room

```lua
sm.define.room{ id = 'trade_road_1', map = M.MAP, name = 'The Old Trade Road',
  desc = 'The old trade road runs west from the Western Gates of Silvermere, ...',
  exits = { east = M.GATE } }
```

- **`id` and `map` make a new room.** The room starts empty: no exits, no monsters and no spawning, except what its definition gives.
- **Its number** is kept in the lock as `room old_trade_road:trade_road_1 = 18/1`. On a new map the rooms count from 1. On one of the world's maps, a new room goes after the highest room already there.
- **Order doesn't matter:** each room's number is given as its definition loads, and the lock keeps it from then on. Adding a room later never moves the others.
- **Commit `ids.lock`** with the pack, as for every other record.
- **`sm.map.next_room(map)`** tells you which number the next new room on a map would get.

## 6. Exits

```lua
exits = { east = M.GATE, west = 'trade_road_2', north = false }
```

- **The directions** are `north`, `south`, `east`, `west`, `northeast`, `northwest`, `southeast`, `southwest`, `up` and `down`, or `n`, `s`, `e`, `w`, `ne`, `nw`, `se`, `sw`, `u` and `d`.
- **Each exit leads to:**
  - **a name:** a room some script makes with `id`, in this pack or any file that loads;
  - **`{ map = m, room = r }`:** any room, the world's or a new one;
  - **`false`:** nothing. This takes away an exit the room had.
- **Across maps:** an exit to another map becomes a Map Change exit, which moves the player onto that map. The gate's west exit and the road's east exit are both Map Change exits.
- **One way only.** An exit is the way out of its own room. Give the other room its way back, or the player is stuck.
- **Checked at start:** an exit to a name no script defines, or to a room that doesn't exist, stops the start with an error naming it.

Locked doors, keys, tolls and the game's other exit types aren't covered yet.

## 7. Making a run of rooms

A road is many rooms that look alike. A short loop makes them from a list of steps. Each room gets its exit back to the room before and its exit on to the room after:

```lua
local BACK = { north = 'south', south = 'north', east = 'west', west = 'east',
               northeast = 'southwest', southwest = 'northeast',
               northwest = 'southeast', southeast = 'northwest' }
local ROAD_DESC = 'The old trade road winds on between the fields...'

-- trade_road_2, trade_road_3, ... west of trade_road_1
local steps = { 'west', 'west', 'west', 'northwest', 'north' }
for i, dir in ipairs(steps) do
  local exits = { [BACK[dir]] = 'trade_road_' .. i }        -- back the way you came
  if steps[i + 1] then
    exits[steps[i + 1]] = 'trade_road_' .. (i + 2)            -- on to the next room
  end
  sm.define.room{ id = 'trade_road_' .. (i + 1), map = M.MAP,
                  name = 'The Old Trade Road', desc = ROAD_DESC, exits = exits }
end
```

- **The first room** needs its way on too: give `trade_road_1` the exit `west = 'trade_road_2'`.
- **Names can come first:** an exit can name a room defined later in the file, or in another file, since the names are checked after every script has loaded.
- **Special rooms** (a bridge, a gate) are easier to read as definitions of their own.

Sections 3 to 7 write every definition out, to show what a room is made of. Section 8 builds
the same rooms with commons.

## 8. A zone as a graph, with commons

The loop above makes one straight road. A zone also branches, loops back on itself, and joins
the rooms that were there before it. [commons](https://github.com/jyurkiw/silvermere-modules/blob/main/systems/commons/README.md#commonsrooms)
builds all of that as a graph:
- **A graph is a plain table** of rooms and their exits, kept by name.
- **The builders only add to it.** They define nothing.
- **One call to `rooms.define` walks it at the end** and makes each room.

By the time `define` runs, every exit is known. So each room gets its way back without you
writing it, and each description names every exit its room ended up with.

The pack lists commons in `depends`, and loads it at the top of its file:

```lua
local rb = sm.require('packs.commons.commons').at_least(2).rooms
local road = rb.graph()
```

### The same gate and road

Here is everything sections 3, 5 and 7 wrote by hand: the gate's change, `trade_road_1`, and
the loop's five rooms west of it. Built with commons, it's this:

```lua
local rb = sm.require('packs.commons.commons').at_least(2).rooms

M.GATE = { map = 1, room = 47 }

local road = rb.graph()
rb.existing(road, 'gate', M.GATE, { name = 'Western Gate',
  desc = [[Before you stands the Western Gates of Silvermere. Smaller than the Main gates
    across the city, they stand over ten feet high, ... while Crown street angles
    off to the east.]] })
rb.path(road, {
  path = { rb.W, rb.W, rb.W, rb.W, rb.NW, rb.N },   -- trade_road_1 west of the gate, then the loop's steps
  origin = 'gate',
  path_id_base = 'trade_road_%d',
  path_map_name = 'The Old Trade Road',
  room_blueprints = {
    room_desc = 'The old trade road winds on between the fields.',
    verb_list = { 'runs', 'spreads out' },
    room_exit_desc = ' The road %s to the %s.',
    room_exit_addt = ', the %s',
    room_exit_addt_final = ', and the %s',
  },
})
rb.define(road, { pack = 'old_trade_road', map = M.MAP })
```

It makes the same records:
- **The gate** gets the same change as section 3: its name, its description, and
  `west = 'trade_road_1'`. Its stock exits stay.
- **`trade_road_1` to `trade_road_6`** are the rooms of sections 5 and 7. Each is joined to the
  one before and the one after, `trade_road_1` to the gate, both ways.
- **What you no longer write:** the `BACK` table, the loop, each room's way back, the first
  room's way on, and the gate's west exit.
- **The one difference** is the descriptions. Each now ends with a sentence naming its exits,
  "The road runs to the east, and the west."

The parts, one at a time:

### Adding a stock room: the gate

Room 1/47 isn't one of the pack's rooms, but the road starts there, so it goes in the graph too:

```lua
M.GATE = { map = 1, room = 47 }

rb.existing(road, 'gate', M.GATE, { name = 'Western Gate',
  desc = [[Before you stands the Western Gates of Silvermere. ...]],
  mongroup = 1 })
```

- **`'gate'` is its name in the graph.** Paths and links use it from then on. Only the graph
  knows the name, and the room keeps its map and number.
- **The room is given by map and number,** `{ map = 1, room = 47 }`, as stock rooms are
  everywhere (section 3).
- **The last table holds the fields to change,** exactly as `change` takes them in section 3:
  the name, the description and the spawn group here.
- **`define` doesn't make it.** It writes the overlay of section 3,
  `sm.define.room{ change = M.GATE, ... }`, with these fields and the exits the graph gives the
  gate. Only those change, so the gate keeps its stock exits north, south and east.
- **Don't reuse a direction it has.** The graph only knows the exits it made, and a path sent
  out through a direction the gate already uses would replace that exit.
- **Only stock rooms.** Another pack's rooms can't be changed, so they can't join your graph.
  Give your room an exit to one, and ask that pack for the way back.

### A path from it

```lua
rb.path(road, {
    path = { rb.W, rb.W, rb.W, rb.W, rb.NW, rb.N, ... },
    origin = 'gate',
    path_id_base = 'trade_road_%d',
    path_map_name = 'The Old Trade Road',
    path_addendum_list = { [2] = 'Flies swarm the rotting carcass of a cow ...' },
    room_blueprints = { room_desc = '...', verb_list = { 'runs', 'spreads out' }, ... },
})
```

- **One room each step:** `trade_road_1`, `trade_road_2`, and so on. Each is reached from the
  one before by its step's direction, and joined to it both ways.
- **Joined to the gate both ways:** `origin = 'gate'` is a room of the graph, so the gate gets
  `west = trade_road_1`, and `trade_road_1` gets its way back east. The two are on different
  maps, so both become Map Change exits.
- **Descriptions** come from the blueprint: the base paragraph, the step's addendum if it has
  one, and a sentence naming the room's exits.

### Branches and loops

```lua
rb.path(road, { path = { rb.N, rb.N }, origin = 'trade_road_6',
    path_id_base = 'farm_track_%d', ... })                        -- a branch
rb.path(road, { path = { rb.S, rb.W, rb.N }, origin = 'trade_road_2',
    to = 'trade_road_4', path_id_base = 'ditch_%d', ... })        -- a loop
rb.link(road, 'farm_track_2', rb.W, 'trade_road_9')               -- a single exit, both ways
rb.room(road, { id = 'shed', name = 'A Shed', desc = '...',
    exits = { south = 'farm_track_2' } })                         -- a room of its own
```

- **A branch** is a path whose `origin` is a room of the graph.
- **A loop** is a path with a `to`: its last direction is the step into that room, so
  `{ S, W, N }` makes two rooms and joins the second to `trade_road_4`.
- **A junction** names all its exits. Here `trade_road_6`'s description would name the farm
  track as well, using the blueprint's second verb ("spreads out") for three exits or more.
- **Mistakes stop the load** with the line that made them: a room name used twice, or one exit
  leading to two rooms.

### Defining it

```lua
rb.define(road, { pack = 'old_trade_road', map = M.MAP })
```

- **`pack` is required.** commons is the file calling `sm.define`, so without it the rooms would
  be named as commons' own. With it, `define` writes each name in full,
  `old_trade_road:trade_road_1`.
- **`map`** is the map of every new room that doesn't give its own. The gate keeps map 1.
- **Order:** rooms are defined in the order they were added, the gate's change among them.

### One file a place

A zone grows, and one long file gets hard to find your way around. The road's pack kept the
road in its main file, and gave each place off it a short file of its own, which returns a
function adding its rooms to the graph:

```lua
-- western_gate.lua
local rb = sm.require('packs.commons.commons').at_least(2).rooms
local SOLDIER = sm.id.monster('royal_army_soldier')

return function(road)
    rb.existing(road, 'gate', { map = 1, room = 47 }, { name = 'Western Gate', ... })
end
```

The main file makes the graph, calls each in order, and defines it all at once:

```lua
local road = rb.graph()
sm.require('packs.old_trade_road.western_gate')(road)   -- first: the road starts from it
rb.path(road, { origin = 'gate', ... })                  -- the road, its bridge, the orc hole
sm.require('packs.old_trade_road.warmage_camp')(road)   -- after: its trail starts from room 6
rb.define(road, { pack = 'old_trade_road', map = M.MAP })
```

- **Order doesn't matter:** a place may join rooms another file adds later, and `define` joins
  them both ways once every room is in. Requiring each place after the rooms it joins still
  reads best.
- **Each file requires its own monsters.** `sm.require` runs a file once, so two files requiring
  the same monster share it.
- **One graph, one `define`:** the rooms all still go into one graph, so exits between files
  are checked like any other, and the room numbers stay as they were.

To check a zone before installing it, run its file under a plain Lua with
[mock_sm](https://github.com/jyurkiw/silvermere-modules/blob/main/tools/mock_sm/README.md),
which prints each definition.

## 9. Monsters in your rooms

A room spawns monsters through its own fields, as the stock rooms do:

| Field | What it does |
|---|---|
| `mongroup` | the monster group the room spawns from |
| `minlevel`, `maxlevel` | the levels it spawns. With `maxlevel = 0`, it spawns nothing on its own |
| `maxmonsters` | how many monsters it holds at most (up to 15) |
| `regendelay` | how long after a kill before it spawns again |
| `room_type = 'Lair'` with `genmonster` or `mongroup` | a lair: it fills up when a player walks in and no other player is there |
| `specmon` | the room's own monster: one of it, brought back when a player walks in and it isn't alive |

```lua
sm.define.room{ id = 'encampment_gate', map = M.MAP, name = 'Royal Military Encampment Gate',
  specmon = SENTRY, exits = { south = 'trade_road_27' } }
```

- **`mongroup` is a monster type,** by number: `1` for Wanderer, `8` for Group3, and so on. A
  monster's `montype` says which type it is.
- **`minlevel` and `maxlevel` are a band of `genindex`,** not of character levels: the room
  spawns the type's monsters whose `genindex` falls in it.

Written out by hand, a lair on the road is:

```lua
sm.define.room{ id = 'trade_road_12', map = M.MAP, name = 'The Western Bridge',
  room_type = 'Lair', mongroup = 8, minlevel = 2, maxlevel = 5, maxmonsters = 3,
  exits = { south = 'trade_road_11', north = 'trade_road_13' } }
```

**The same with commons.** In the graph of section 8, a room's spawning is one more field,
`spawn`, with the type given by name and the fields checked as they're written:

```lua
rb.path(road, {
    path = road_path,
    origin = 'gate',
    path_id_base = 'trade_road_%d',
    path_map_name = 'The Old Trade Road',
    room_blueprints = { ... },
    spawn = rb.spawn_group{ group = 'Wanderer', minlevel = 1, maxlevel = 4 },
    path_spawn_list = {
        [12] = rb.lair{ group = 'Group3', minlevel = 2, maxlevel = 5, maxmonsters = 3 },
    },
})
```

- **`spawn` on the path** gives every room on it the same group. The road's wanderers then
  roam only the road, since a monster wanders only into rooms of its own type.
- **`path_spawn_list`** gives one step its own, here a lair at step 12. It replaces the path's
  group for that room.
- **`rb.lair`** is the same fields with `room_type = 'Lair'`, and needs `maxmonsters`, the lair's
  size.
- **Elsewhere:** `spawn` also goes on `rb.room(road, { ..., spawn = ... })`, and in the fields of
  `rb.existing`, to make a stock room a lair.
- **Mistakes stop the load at your line:** an unknown type, a band upside down, a lair without a
  size, or `spawn` given alongside the raw fields it sets.
- **MudPlay:** `smt mudplay-set` reads these fields, so a stock lair shows on its map as a lair.

The [commons README](https://github.com/jyurkiw/silvermere-modules/blob/main/systems/commons/README.md#roomsspawn_groupopts-and-roomslairopts) has every field.

### Rooms of their own in the middle of the road: the Western Bridge

Rooms 12 to 14 of the road are the Western Bridge: its south end, its middle, where the royal
army squad stands, and its north end. They're on the road, between `trade_road_11` and
`trade_road_15`, but they aren't road rooms: they have their own name, and descriptions of
their own instead of the road's. Written out by hand, they're three more `sm.define.room`s,
each naming the next, and the road rooms on either side name the ends in their exits:

```lua
sm.define.room{ id = 'western_bridge_south', map = M.MAP, name = 'The Western Bridge',
  desc = [[The old trade road gives way to a sturdy wooden bridge over the Silver River. ...]],
  mongroup = 1,
  exits = { south = 'trade_road_11', north = 'western_bridge' } }
sm.define.room{ id = 'western_bridge', map = M.MAP, name = 'The Western Bridge',
  desc = [[This sturdy wooden bridge has seen better days, but a squad of royal army
    soldiers stand guard as a royal engineer studies the bridge, taking stock of what
    repairs are necessary.]],
  mongroup = 1,
  exits = { south = 'western_bridge_south', north = 'western_bridge_north' } }
sm.define.room{ id = 'western_bridge_north', map = M.MAP, name = 'The Western Bridge',
  desc = [[The sturdy wooden bridge ends here, ...]],
  mongroup = 1,
  exits = { south = 'western_bridge', north = 'trade_road_15' } }
-- and trade_road_11 needs north = 'western_bridge_south', trade_road_15 south = 'western_bridge_north'
```

**The same with commons.** The road's path takes the bridge's rooms in `path_room_list`, keyed
by number as `path_addendum_list` is. The three share most of their spec, so a small function
makes each:

```lua
-- A room of the Western Bridge: its name, its own description, and a spawn: the road's
-- wanderers unless it's given one
local function bridge_room(id, desc, spawn)
    return {
        id = id,
        name = 'The Western Bridge',
        desc = desc,
        spawn = spawn or rb.spawn_group{ group = 'Wanderer' },
    }
end

rb.path(road, {
    path = road_path,
    origin = 'gate',
    path_id_base = 'trade_road_%d',
    path_map_name = 'The Old Trade Road',
    room_blueprints = { ... },
    path_room_list = {
        [12] = bridge_room('western_bridge_south', [[The old trade road gives way to ...]]),
        [13] = bridge_room('western_bridge', [[This sturdy wooden bridge has seen ...]]),
        [14] = bridge_room('western_bridge_north', [[The sturdy wooden bridge ends here, ...]]),
    },
})
```

- **The road runs through them:** step 12 of `road_path` leads onto the bridge, steps 13 and 14
  cross it, and step 15 leads off it. There's no `trade_road_12`, `13` or `14`.
- **Each is a room spec of its own,** as `rb.room` takes. It gets nothing of the road's: not the
  name, the blueprint, the exit sentence or the road's `spawn`. That's why each gives its own
  Wanderer group.
- **A list keyed to them is an error:** an addendum, spawn or handler at `[12]`, `[13]` or
  `[14]` stops the load, since a single room carries its own.
- **The other way:** add the bridge's rooms with `rb.room` and join them with `rb.link`, end a
  first path in the south end with `to`, and start a second from the north end with `origin`
  and `path_id_start = 15`, so the road's numbers carry on.

**JUMP into the river.** The bridge has a command of its own: JUMP EAST or JUMP WEST, over the
railing into the Silver River, which carries the jumper to one of two stretches of it. Written
out by hand, it's a script command that only takes the line on the bridge's rooms:

```lua
local BRIDGE = {
  [sm.id.room('western_bridge_south', M.MAP)] = true,
  [sm.id.room('western_bridge', M.MAP)] = true,
  [sm.id.room('western_bridge_north', M.MAP)] = true,
}
sm.command{ word = 'jump', min = 4, run = function(p, words)
  if p.map ~= M.MAP or not BRIDGE[p.room] then return false end  -- not here: not ours
  local way = (words[1] or ''):lower()
  local to
  if way == 'east' or way == 'e' then
    to = math.random(100) <= 40 and 2377 or 2378
  elseif way == 'west' or way == 'w' then
    to = math.random(100) <= 60 and 2381 or 2370
  else
    p:tell('Jump which way? East or west, over the railing into the river.')
    return
  end
  p:tell('You climb the railing and leap into the Silver River!')
  p:say_room(p.name .. ' climbs the railing and leaps into the river!')
  sm.room.move(1, to, p)
end }
```

- **`return false`** hands the line on: anywhere but the bridge, JUMP is the game's own (or
  another room's).
- **`sm.room.move`** moves the player as a teleport does, and shows them the room.

**The same with commons.** A room's spec takes `commands`, keyed by the word, with each
way's rooms and weights. `bridge_room` adds them to all three of the bridge's rooms, as
`commands = jump_into_the_river()`:

```lua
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
            west = { to = { { map = 1, room = 2381, weight = 60 },
                            { map = 1, room = 2370, weight = 40 } }, ... },
        },
    },
},
```

- **`ways`** are the words after JUMP. `east` and `west` also answer to `e` and `w`.
- **`to`** is one room or a weighted list. A room may also be a name in the graph.
- **`room` and `arrive`** are the lines the bridge and the river see.
- **`define` registers it** with the bridge's number, so the check for "on the bridge" is
  written for you.

### A room off the road that spawns like an arena: the orc hole

At the end of the road, northwest of `trade_road_33`, a sinkhole leads down to an orc hole. It isn't a stock lair: it fills
from its own list of monsters, one a player, as [the Newhaven arena](newhaven-arena.md) does.
Written out by hand, that's a room, an exit into it from the road, and a tick hook:

```lua
M.ORC_HOLE_MONSTERS = { 50, 6, 48, 18, 479, M.GOBLIN_TRIBESMAN }

sm.define.room{ id = 'orc_hole_1', map = M.MAP, name = 'The Old Trade Road',
  desc = [[A large sinkhole has opened up beside the road, ...]],
  minlevel = 0, maxlevel = 0,  -- no stock spawns: the hook does them all
  maxmonsters = 5, mongroup = 1,
  exits = { southeast = 'trade_road_33' } }
-- and trade_road_33 needs northwest = 'orc_hole_1' in its own definition

M.ORC_HOLE = sm.id.room('orc_hole_1', M.MAP)
sm.room.on('tick', { map = M.MAP, rooms = { M.ORC_HOLE }, who = 'player' }, function(ctx)
  local map, room = ctx.room.map, ctx.room.room
  local want = math.max(2, math.min(5, #sm.room.players(map, room)))
  local need = want - #sm.room.monsters(map, room)
  for _ = 1, math.min(need, 2) do
    local kind = M.ORC_HOLE_MONSTERS[math.random(#M.ORC_HOLE_MONSTERS)]
    sm.room.spawn(map, room, { monster = kind, no_delay = true })
  end
end)
```

- **The hook** runs each combat round while a player is in the room. It works out how many
  monsters the room should hold, one a player from 2 to 5, and spawns up to 2 a round toward it.
- **`maxlevel = 0`** keeps the game's own spawner out, and `maxmonsters = 5` leaves room for the
  hook's monsters.

**The same with commons.** A single room off another is `rb.side_room`, and a lair filled from
a list is `rb.lair` of type `'arena-spawn'`:

```lua
rb.side_room(road, 'trade_road_33', rb.NW, {
    id = 'orc_hole_1',
    name = 'The Old Trade Road',
    desc = [[A large sinkhole has opened up beside the road, ...]],
    spawn = rb.lair{ type = 'arena-spawn', group = 'Wanderer', monsters = M.ORC_HOLE_MONSTERS,
        min = 2, max = 5, per_round = 2 },
})
```

- **`rb.side_room(road, from, dir, spec)`** adds the room and joins it to `trade_road_33` both
  ways: northwest in, southeast back. If `trade_road_33` already had a northwest exit, the load would stop
  with `room trade_road_33 already has an exit northwest`.
- **`type = 'arena-spawn'`** is the hook above as data. `define` registers the tick hook for the
  room with its number, and sets `minlevel`, `maxlevel` and `maxmonsters` to match.
- **`min`, `max` and `per_round`** are the 2, 5 and 2 of the hand-written loop. `monsters` may
  weight a kind, `{ 50, weight = 3 }`.
- **On a path,** the same lair goes in `path_spawn_list` for one of its steps.
- **The room's own hooks** go in the spec as `on = { after_enter = function(ctx, p) ... end }`.
  A path's rooms take theirs from `path_handler_list = { [5] = { ... } }`, keyed by step.

To see what it spawns without a server, run the file with mock_sm's `run.lua`, which plays a few
combat rounds with as many players as you say:

```powershell
lua54 tools/mock_sm/run.lua zones/old_trade_road/old_trade_road.lua 3 3
```

- **From a hook:** for spawns the fields can't describe, use `sm.room.spawn(map, room, { monster = n })` from a room hook. [The Newhaven arena](newhaven-arena.md) shows how. "Always one engineer" has a field of its own, `always`: see the next section.
- **Your own monsters:** `SENTRY` above is a monster number: a stock one, or one your pack makes with `sm.define.monster` (`sm.id.monster('sentry')`). [Monsters from scratch](monsters.md) shows how to make one, and how a room's `mongroup`, `minlevel` and `maxlevel` choose it.

## 10. Making friendly monsters: the bridge's squad

The Western Bridge is guarded by a royal army squad: soldiers with longswords, archers with
bows, and an engineer studying the repairs. They're friendly. They leave ordinary players
alone, and they only fight outlaws and whoever attacks them.

### What makes a monster friendly

Nothing in a monster says "friendly" by name. Its **type** and its **alignment** decide whom it
starts a fight with:

| Monster | Starts a fight with |
|---|---|
| `montype = 'Guard'`, any alignment but Lawful Evil | outlaws only: players with 40 or more evil points |
| `montype = 'Guard'`, Lawful Evil | anyone who isn't an outlaw |
| Any other type, Lawful Good, Good or Neutral | nobody |
| Any other type, Lawful Evil | anyone who isn't an outlaw, now and then |
| Any other type, any other evil | anyone it sees, now and then |

A Guard also fights back: it attacks first whoever is fighting it.

- **The squad is `Guard`, Lawful Good:** it lets anyone cross the bridge, but an outlaw gets
  attacked on sight, whatever their level. Evil is a choice a player makes.
- **What keeps it fair** is the squad's strength. A Silvermere town guard would splatter a
  level-3 outlaw. The soldiers and archers are an orc sentry's equal, and the engineer an orc
  rogue's, so a low-level evil character can fight them and live.
- **A Lawful Good monster of another type,** a `Wanderer` say, never starts a fight at all,
  outlaws included. Make a friendly monster a Guard when it should stand up for itself.

### Written out by hand

A soldier is its attack lines, three messages for each attack, and the monster:

```lua
sm.define.message{ id = 'soldier_slash',
  texts = { '%s slashes at you for %d damage!', '%s slashes at %s for %d damage!', '' } }
sm.define.message{ id = 'soldier_slash_turned', texts = {
  '%s slashes at you, but your armor turns the blow!',
  '%s slashes at %s%s, but their armor turns the blow!',
  '%s slashes at you, but you dodge!' } }
sm.define.message{ id = 'soldier_slash_missed', texts = {
  '%s slashes at %s%s, who dodges!', '%s slashes at you and misses!',
  '%s slashes at %s%s, but they dodge!' } }
-- ... and the same three for the cleave

sm.define.monster{ id = 'royal_army_soldier', name = 'royal army soldier',
  desc = 'A soldier of the royal army in leather and chainmail, a longsword at the ready.',
  gender = 'He', alignment = 'Lawful Good',
  montype = 'Guard', genindex = 0,   -- friendly, and in no stock Guard room's band
  level = 1, exp = 35, maxhp = 46, hpregen = 4, ac = 15, dr = 1, magicres = 40,
  attacks = {
    { pct = 80, accuracy = 50, min = 2, max = 12, energy = 750,
      hitmsg = sm.id.message('soldier_slash'), defmsg = sm.id.message('soldier_slash_turned'),
      missmsg = sm.id.message('soldier_slash_missed') },
    { pct = 20, accuracy = 40, min = 3, max = 18, energy = 1000,
      hitmsg = sm.id.message('soldier_cleave'), ... },
  } }
```

- **`montype = 'Guard'` and `alignment = 'Lawful Good'`** are what make it friendly.
- **`genindex = 0`:** a room whose `mongroup` is Guard spawns the Guards whose `genindex` falls
  in its band, and every stock Guard room's band starts at 1. At 0, the soldier never turns up
  in Silvermere's streets, only where your pack spawns it.
- **The numbers** are the stock orc sentry's: its hit points, armour and two attacks.

**The archer** is the soldier with a bow. The numbers are the same, and only the words change:

```lua
sm.define.message{ id = 'archer_arrow', texts = {
  '%s fires an arrow into you for %d damage!', '%s fires an arrow into %s for %d damage!', '' } }
sm.define.message{ id = 'archer_arrow_missed', texts = {
  '%s fires an arrow at %s%s, who dodges!', '%s fires an arrow at you and misses!',
  '%s fires an arrow at %s%s, but they dodge!' } }
```

A monster's blows are all made in its room, so a bow is a matter of wording: the archer
shoots from across the bridge with the same accuracy and damage a sword would have.

**The engineer** is weaker, an orc rogue's equal (30 hit points, AC 10, a dagger and a mallet),
and it talks. Its `talktext` answers ASK BRIDGE and ASK REPAIRS, as
[the orc thief's does](monsters.md#talking).

**Spawning the squad.** The bridge holds three: always one engineer, then soldiers and archers
at random. A tick hook does it:

```lua
local SOLDIER, ARCHER = sm.id.monster('royal_army_soldier'), sm.id.monster('royal_army_archer')
local ENGINEER = sm.id.monster('royal_army_engineer')
sm.room.on('tick', { map = M.MAP, rooms = { M.BRIDGE }, who = 'player' }, function(ctx)
  local map, room = ctx.room.map, ctx.room.room
  local here = sm.room.monsters(map, room)
  local has_engineer = false
  for _, m in ipairs(here) do
    if m.number == ENGINEER then has_engineer = true end
  end
  for i = 1, 3 - #here do
    local kind = (i == 1 and not has_engineer) and ENGINEER
      or ({ SOLDIER, ARCHER })[math.random(2)]
    -- no no_delay: the room's regendelay holds the next spawn back after a kill
    if not sm.room.spawn(map, room, { monster = kind }) then return end
  end
end)
```

- **The bridge** has `minlevel = 0, maxlevel = 0` (no stock spawns), `maxmonsters = 3` and
  `regendelay = 5`.
- **Leaving out `no_delay`** makes each spawn wait out the room's `regendelay` after a kill. A
  squad that's been cut down stays down for 5 minutes, instead of coming back the next round.

### The same with commons

Each monster is one `build_monster` call. It writes the attack lines from a verb, as
[the orc thief's commons version](monsters.md#13-the-same-thief-with-commons) shows:

```lua
local ARCHER = monsters.build_monster {
    pack = 'old_trade_road',
    id = 'royal_army_archer', name = 'royal army archer',
    desc = [[A royal army archer in a leather jerkin, a longbow in hand and a quiver at the hip.]],
    gender = 'she', alignment = 'lawful good',
    montype = 'Guard', genindex = 0, followpct = 0,
    level = 1, exp = 35, maxhp = 46, hpregen = 4, energy = 1000,
    ac = 15, dr = 1, magicres = 40,
    attacks = {
        { name = 'arrow', verb = 'fires an arrow into', miss_verb = 'fires an arrow at',
          pct = 80, accuracy = 50, min = 2, max = 12, energy = 750 },
        { name = 'volley', verb = 'looses two arrows into', miss_verb = 'looses two arrows at',
          pct = 20, accuracy = 40, min = 3, max = 18, energy = 1000 },
    },
    arrive = '%s strides in from %s, bow in hand.',
    death = 'The royal army archer crumples, her bow falling from her hands.',
    names = { before = { 'keen-eyed', 'young', 'steady' }, keep = true },
    greeting = 'The archer glances up from her bowstring. "Mind the loose planks."',
}
```

- **The bow is two verbs:** `verb` for a hit ("fires an arrow into you"), `miss_verb` for a
  miss or a blow the armour turns ("fires an arrow at you, but your armor turns the blow!").
  The soldier's file is the same with `slashes at` and `cleaves`.
- **The engineer** adds `answers = { { 'BRIDGE', '...' }, { 'REPAIRS', '...' } }` to its
  `greeting`, and `build_monster` writes the talk block.

In the repository each of them is a JSON file with these same fields, such as
`monsters/old_trade_road_monsters/monsters/road/royal_army_archer.json` (the road's ordinary monsters are
a pack of their own, so another zone can use them), so the pack editor can open it too. The server reads the JSON
before any of the Lua, and the Lua asks for the number by the id:

```lua
local ARCHER = sm.id.monster('royal_army_archer')
```

The road file asks for all three this way, and the bridge's spec in `path_room_list` spawns them with
an arena-spawn lair:

```lua
M.ROYAL_ARMY_SOLDIER = sm.id.monster('royal_army_soldier')
M.ROYAL_ARMY_ARCHER = sm.id.monster('royal_army_archer')
M.ROYAL_ARMY_ENGINEER = sm.id.monster('royal_army_engineer')

-- in path_room_list[13], the middle of the bridge, as bridge_room's spawn:
spawn = rb.lair{ type = 'arena-spawn', group = 'Wanderer',
    always = { M.ROYAL_ARMY_ENGINEER },
    monsters = { M.ROYAL_ARMY_SOLDIER, M.ROYAL_ARMY_ARCHER },
    min = 3, max = 3, per_round = 3, regendelay = 5 },
```

- **`always`** is the hook's "one engineer": the room keeps one of each monster it lists,
  spawned before the list's random ones while there's room. A dead engineer comes back first.
- **`min = 3, max = 3`** is three whatever the number of players, and `per_round = 3` brings
  all three in the first round a player is in the middle of the bridge.
- **`regendelay = 5`** sets the room's delay and turns on waiting it out after a kill.
- **`group = 'Wanderer'`** keeps the road's wanderers free to walk over the bridge.

Run the road under mock_sm to watch the squad form:

```text
-- room 18/13 (old_trade_road:western_bridge), 1 player(s), 2 round(s)
-- round 1: 0 monster(s) in the room
sm.room.spawn(18, 13, { monster = 9003, no_delay = false }) -> monster 1 (the room holds 1)
sm.room.spawn(18, 13, { monster = 9002, no_delay = false }) -> monster 2 (the room holds 2)
sm.room.spawn(18, 13, { monster = 9002, no_delay = false }) -> monster 3 (the room holds 3)
-- round 2: 3 monster(s) in the room
```

9003 is the engineer's number under the mock and 9002 the archer's: the engineer comes
first, then the squad to three.

### Trying it

- **An ordinary player** walks onto the bridge, and the squad forms around them and leaves them
  be. GREET a soldier, or ASK the engineer about the bridge.
- **An outlaw** (40 evil points or more) is attacked on sight, by archers and soldiers alike.
- **Attack one** and it fights back. The others go on leaving you be until you're an outlaw,
  but attacking the royal army earns evil points, so a long fight may make you one. Kill the
  squad, and the bridge stays empty for 5 minutes.

## 11. A way off the road: GO TRAIL and the hidden camp

Off room 6 a narrow game trail leads to a hidden camp of royal army mages. Nothing in the
room's exits says so: you find it by reading the room, and take it by typing GO TRAIL. This is a
**command exit**, a Text exit in MajorMUD's terms, like the Darkwood's GO PATH (1/1398).

### The hint

An addendum on room 6, as the dogs and the goblin have:

```lua
['game_trail'] = 'You almost miss an old game trail heading to the southwest, as your eyes slide over the break in the foliage without really focusing.'
```

The exits sentence still reads "The road runs into the distance to the southeast, and the
north": a command exit isn't listed.

### Written out by hand

A Text exit names two messages: the words that take it (up to 3), and the three lines on the
way through (yours, the room left's and the room reached's, `%s` the player):

```lua
sm.define.message{ id = 'trail_words', texts = { 'go trail', 'enter trail', 'walk trail' } }
sm.define.message{ id = 'trail_way', texts = {
    'You slip off the road and onto a narrow game trail, pushing through the weeds.',
    '%s slips off the road into the weeds, and is gone.',
    '%s pushes through the weeds onto the trail.' } }
sm.define.room{ id = 'trade_road_6', ..., exits = {
    north = 'trade_road_7', southeast = 'trade_road_5',
    -- a free slot of the room: the Text exit sits in it, unlisted
    southwest = { to = 'hidden_trail_1', type = 'text',
                  words = sm.id.message('trail_words'), message = sm.id.message('trail_way') } } }
sm.define.room{ id = 'hidden_trail_1', ..., exits = { northeast = 'trade_road_6', ... } }
```

- **Typing `southwest`** in room 6 does nothing: only the words take the exit.
- **The way back** is a plain northeast exit, listed in the trail room.

### The same with commons

`rb.command_exit` goes wherever a door does. Here it's the exit into the trail's first room, in
the trail path's `path_exit_list`, and the trail ends in the camp with `to`:

```lua
rb.path(road, {
    path = { rb.SW, rb.SW, rb.W, rb.W },
    origin = 'trade_road_6',
    to = 'warmage_camp',
    path_id_base = 'hidden_trail_%d',
    path_map_name = 'Hidden Game Trail',
    path_exit_list = {
        [1] = rb.command_exit{
            words = { 'go trail', 'enter trail', 'walk trail' },
            you = 'You slip off the road and onto a narrow game trail, pushing through the weeds.',
            leave = '%s slips off the road into the weeds, and is gone.',
            arrive = '%s pushes through the weeds onto the trail.',
        },
    },
    room_blueprints = { room_desc = '... You can feel the wards crackling in the air as you walk.', ... },
})
```

- **`define` writes the two messages** for you, named for the room and the direction.
- **The camp is added first** (`rb.room`, and its tents with `rb.side_room`), so the path can
  end in it.
- **No `spawn`** on the trail or the camp: nothing wanders in or spawns there but the NPCs.

### READ MAP: a command that only tells

The command tent has a map. READ MAP is a room command, like the bridge's JUMP, whose way has
no `to`: it tells the player, and the room, and nobody moves. A list of lines is told a line at
a time:

```lua
commands = {
    read = {
        usage = 'Read what? The map is spread out on the rock.',
        ways = {
            map = {
                you = {
                    'The map shows the Old Trade Road winding west from Silvermere. Neat',
                    'marks in the corner show a detachment of the royal army encamped to the',
                    ...
                },
                room = '%s studies the map spread out on the rock.',
            },
        },
    },
},
```

Anywhere else, READ goes on to the game's own command.

### The camp's NPCs

Captain Janus (the command tent) and the tired priest (the medical tent) are friendly like the
bridge's squad (section 10), with one difference: they're `montype = 'NPC'`, not Guards, so
they never attack anyone, outlaws included. Each tent spawns its NPC with an arena-spawn of
one:

```lua
local function camp_npc(npc)
    return rb.lair{ type = 'arena-spawn', group = 'NPC', always = { npc }, monsters = { npc },
        min = 1, max = 1, regendelay = 10 }
end
```

Their talk is `build_monster`'s `greeting` and `answers`. An answer's capitalized words are the
next questions to ask, so the talk leads on:

```lua
greeting = 'Captain Janus looks up from the map and nods curtly. "... ENEMIES, if you\'ve any sense."',
answers = {
    { 'ENEMIES', '"Orcs and goblins. ... under a banner with a black HORSE."' },
    { 'HORSE', '"We don\'t know what the black horse signifies," ... "far greater DANGER ..."' },
    { 'DANGER', 'Janus\'s jaw tightens. "An orc leader. Rides a manticore." ...' },
},
```

ASK finds a keyword anywhere in the question, so `ask janus about the black horse` answers
HORSE.

### Now and then, anywhere on the road

The road's rooms spawn a monster of genindex 4 now and then, one at a time: the goblin
tribesman or the giant cane toad, both `montype = 'Wanderer', genindex = 4`. No stock room is
a Wanderer room, so they spawn only on the road:

```lua
spawn = rb.spawn_group{ group = 'Wanderer', minlevel = 4, maxlevel = 4, maxmonsters = 1,
    regendelay = 10 },
```

The bridge's rooms give their own spawning (the ends no band, so nothing spawns there), and the
lairs keep to their own monster: room 12's is the toad.

## 12. The tests

The tests are in [`zones/old_trade_road/tests/road.rs`](https://github.com/jyurkiw/silvermere-modules/blob/main/zones/old_trade_road/tests/road.rs). They build room 1/47 and its three neighbours as blank rooms, so they need none of the game's files. Then they check:
- the gate's name and description, and that its stock exits are kept;
- that the road is on map 18, with Map Change exits both ways;
- that a player walks out of the gate and back, and is shown the description indented and wrapped.

The tests run the definitions, and then start the scripts again, as the server does at every start.

## 13. Trying it

Install the pack and restart the server (see [Packs](../docs/packs.md)). Walk to the intersection of Westwall St. and Crown St., and go west.

**Removing the pack** removes its rooms and its change to room 1/47 at the next start. A new room's monsters and floor items aren't saved when the server stops, since the database has no such room.
