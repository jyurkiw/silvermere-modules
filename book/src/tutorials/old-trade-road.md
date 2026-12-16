# New rooms and a new map: the Old Trade Road

The `old_trade_road` pack builds a new zone west of the city. So far it does two things:
- it turns a stock room, the Intersection of Westwall St. & Crown St. (1/47), into the city's Western Gate;
- it opens a new map west of the gate, where the Old Trade Road starts.

This tutorial goes through both, and then shows how to add rooms of your own and put monsters in them.

You'll use:

- `sm.define.room` with `change`, to lay changes over a stock room
- `sm.define.room` with `id` and `map`, to make a new room
- `sm.id.map`, `sm.map.next` and `sm.map.next_room`, for map and room numbers
- `exits`, and `desc` given as one paragraph
- the room fields that spawn monsters, and `sm.room.spawn`

The script is [`zones/old_trade_road/old_trade_road.lua`](https://github.com/jyurkiw/silvermere-modules/blob/main/zones/old_trade_road/old_trade_road.lua), and the plan for the whole zone is [`zones/old_trade_road/design/old_trade_road.md`](https://github.com/jyurkiw/silvermere-modules/blob/main/zones/old_trade_road/design/old_trade_road.md). The pack needs silvermere-lua's new rooms and maps (its `rooms/04-new-rooms` branch).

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

## 8. Monsters in your rooms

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

- **From a hook:** for spawns the fields can't describe, such as "at least one engineer", use `sm.room.spawn(map, room, { monster = n })` from a room hook. [The Newhaven arena](newhaven-arena.md) shows how.
- **Your own monsters:** `SENTRY` above is a monster number: a stock one, or one your pack makes with `sm.define.monster` (`sm.id.monster('sentry')`). [Monsters from scratch](monsters.md) shows how to make one, and how a room's `mongroup`, `minlevel` and `maxlevel` choose it.

## 9. The tests

The tests are in [`zones/old_trade_road/tests/road.rs`](https://github.com/jyurkiw/silvermere-modules/blob/main/zones/old_trade_road/tests/road.rs). They build room 1/47 and its three neighbours as blank rooms, so they need none of the game's files. Then they check:
- the gate's name and description, and that its stock exits are kept;
- that the road is on map 18, with Map Change exits both ways;
- that a player walks out of the gate and back, and is shown the description indented and wrapped.

The tests run the definitions, and then start the scripts again, as the server does at every start.

## 10. Trying it

Install the pack and restart the server (see [Packs](../docs/packs.md)). Walk to the intersection of Westwall St. and Crown St., and go west.

**Removing the pack** removes its rooms and its change to room 1/47 at the next start. A new room's monsters and floor items aren't saved when the server stops, since the database has no such room.
