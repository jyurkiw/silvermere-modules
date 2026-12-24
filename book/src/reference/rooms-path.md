<!-- Written by reference/generate.rs from reference/source. Don't edit it here: see reference/README.md. -->

# `rooms.path`

Adds a row of rooms to a graph, one for each step, joined both ways.

```lua
rooms.path(g, opts)
```

**Tier:** Load. Nothing is made until `rooms.define`.

## Example

### A track out of the yard, with a branch

```lua
local rooms = sm.require('packs.commons.commons').rooms
local MAP = sm.id.map('practice:practice')

local track = {
  room_desc = 'A muddy track between two hedges.',
  room_exit_noun = 'track',
}
local g = rooms.graph()
rooms.path(g, {
  path = { rooms.E, rooms.E },
  path_id_base = 'track_%d',
  path_map_name = 'A Muddy Track',
  path_addendum_list = { [2] = 'Flies buzz over a puddle.' },
  room_blueprints = track,
  fields = { light = 500 },
})
rooms.path(g, {
  path = { rooms.S },
  origin = 'track_1',
  path_id_base = 'lane_%d',
  path_map_name = 'A Narrow Lane',
  room_blueprints = track,
  fields = { light = 500 },
})
rooms.define(g, { pack = 'example', map = MAP })

sm.command{ word = 'track', run = function(p)
  sm.room.move(MAP, sm.id.room('track_1', MAP), p)
end }
```

What Ann sees:

```text
> track
A Muddy Track
Obvious exits: south, east
> look
A Muddy Track
    A muddy track between two hedges. The track runs to the east, and the
south.
Obvious exits: south, east
> east
A Muddy Track
Obvious exits: west
> look
A Muddy Track
    A muddy track between two hedges. Flies buzz over a puddle. The track runs
to the west.
Obvious exits: west
```

<details>
<summary>Line by line</summary>

- `path = { rooms.E, rooms.E }` makes two rooms, `track_1` and `track_2`. The first direction is the way into `track_1`: with no `origin` there's nowhere to come from, so it only counts the room.
- `[2] = 'Flies buzz ...'` goes into `track_2`'s description, before the sentence about its exits.
- `room_exit_noun = 'track'` writes that sentence. `track_1` names the lane to the south, though the lane was added after it.
- `fields = { light = 500 }` is given to `sm.define.room` as it is: without light, a new room is dark.

</details>

## Parameters

- **`g`** (`table`): The graph, from `rooms.graph`.
- **`opts`** (`PathOpts`): The path.

### The options

| Field | Type | Needed | What it is |
|---|---|---|---|
| `path` | `string[]` | yes | For each room, the way you go to reach it from the one before: `{ rooms.W, rooms.W, rooms.NW }`. |
| `path_id_base` | `string` | yes | The rooms' names, with one `%d` for the number: `'road_%d'` gives `road_1`, `road_2` and so on. |
| `path_map_name` | `string` | no | The name every room of the path shows. |
| `room_blueprints` | `table` | no | How each description is written: `room_desc`, `room_exit_noun` or `room_exit_desc`, and the other fields of `rooms.build_room_desc`. |
| `origin` | `string` \| `table` | no | Where the path starts: a room of the graph, joined both ways. A room outside it, by name or `{ map = m, room = r }`, gets no exit into the path. Nowhere when left out. |
| `to` | `string` \| `table` | no | Where the path ends. The last way in `path` is then the step into it, so the path makes one room fewer. |
| `path_id_start` | `integer` | no | The first room's number. 1 when left out. |
| `path_addendum_list` | `table<integer, string>` | no | More text for a room's description, by room number: `{ [2] = 'Flies buzz.' }`. |
| `path_room_list` | `table<integer, table>` | no | A room of its own in place of the path's, by number: `{ [12] = { id = 'bridge', name = ..., desc = ... } }`. It takes nothing of the path's. |
| `spawn` | `table` | no | What spawns in every room of the path: a `rooms.spawn_group` or a `rooms.lair`. |
| `path_spawn_list` | `table<integer, table>` | no | The same for one room, by number, in place of `spawn`. |
| `path_handler_list` | `table<integer, table>` | no | A room's own hooks, by number: `{ [5] = { tick = function(ctx) ... end } }`. Not together with `fields.on`. |
| `path_exit_list` | `table<integer, table>` | no | The exit into a room, by number, when it isn't a plain one: `{ [5] = rooms.door{ lock = 'locked' } }`. With `to`, one past the last room is the exit into `to`. |
| `fields` | `table` | no | Any other `sm.define.room` fields, for every room of the path: `{ light = 50 }`. |

## Return value

`names` (`string[]`): The new rooms' names, in order.

## How it works

- **It only adds to the graph.** Lay out every path, branch and link first, in any order, then call `rooms.define` once. Each description names the exits its room ends up with, so a branch added later is in it.
- **Every list is keyed by the room's number,** the `%d` of its name, counted from `path_id_start`. `[20]` is always `road_20`.
- **A branch** is another path whose `origin` is a room of the first. **A loop** is one whose `to` is.
- **Room names are your pack's own:** `'road_1'`, not `'my_pack:road_1'`.
- **An exit already in use is an error,** here or at `rooms.define`.

## Common mistakes

### Numbering a list from the start of a later path

With `path_id_start = 13`, the first room is `[13]`, not `[1]`.

### Expecting a way in from a room outside the graph

The path's first room gets the way back, but the other room gets no exit to it. Add a stock room with `rooms.existing` first, and it's joined both ways.

## Errors

Each stops the script at the line that made the call.

| Call | Error |
|---|---|
| `rooms.path(g, { path = {}, path_id_base = 'road_%d' })` | `commons.rooms.path: path is a list of directions` |
| `rooms.path(g, { path = { rooms.N }, path_id_base = 'road' })` | `commons.rooms.path: path_id_base is the rooms' ids with a %d for the step: 'trade_road_%d'` |
| `rooms.path(g, { path = { 'n' }, path_id_base = 'road_%d' })` | `commons.rooms.path: path[1]: n is not a direction` |
| `rooms.path(g, { path = { rooms.N }, path_id_base = 'road_%d', path_addendum_list = { [2] = 'Mud.' } })` | `commons.rooms.path: path_addendum_list[2]: the path has no room 2 (its rooms are 1 to 1)` |

## See also

`rooms.graph`, `rooms.define`, `rooms.link`, `rooms.side_room`, `rooms.existing`, `rooms.build_room_desc`
