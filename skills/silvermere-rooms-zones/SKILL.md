---
name: silvermere-rooms-zones
description: Build Silvermere rooms and zones in a Lua pack — new maps (sm.id.map), new rooms, changes laid over stock rooms, exits both ways, monster spawns, and room hooks (before_enter, after_enter, tick). Use when a pack adds a zone, a shop's room, a back room or upstairs room off a stock room, changes a stock room's name, description or exits, or makes a room behave differently (caps, spawns, arenas).
---

# Rooms and zones

A pack whose main thing is rooms or maps goes in `zones/` (`zones/old_trade_road`). A room that
belongs to another pack's feature, such as a class's shop, stays in that pack.

Read first: `book/src/tutorials/old-trade-road.md` (maps, rooms, exits, spawns) and
`book/src/tutorials/newhaven-arena.md` (room hooks). Reference: silvermere-lua's
`docs/scripting.md#new-rooms-and-maps` and `#room-hooks`.

## New rooms are JSON

Write a new zone's rooms as `areas/<id>.json`, not in Lua: silvermere-lua's `examples/README.md`, "Areas", has the format, a
drawing or a list. `zones/red_valley/areas/` has drawings, `zones/old_trade_road/areas/road.json` a list. Lua is for what a room
*does*: find rooms by a `tag` with `sm.area_rooms()`. The zones past Fourways go by `systems/realm/README.md`. The steps
below are for rooms made in Lua: a changed stock room, or rooms a script works out.

## Steps

1. **Draw it first.** List the rooms and their exits. For a run of rooms use
   `tools/zonemap.py` (edit `MAIN`/`BRANCH`), which stops if two rooms land on one square.
2. **A new map** for a zone: `M.MAP = sm.id.map('my_zone')`. It gets the first unused number
   (18 on a stock world) and keeps it in `ids.lock`. One or two rooms off a city room (a back
   room behind a shop) can go on the stock map instead: `map = 1`.
3. **New rooms:** `sm.define.room{ id = 'smithy_back', map = M.MAP, name = '...', desc = '...',
   exits = { east = { map = 1, room = 355 } } }`. A new room starts with nothing: no exits, no
   monsters, no spawning.
4. **The way in:** lay a change over the stock room. Only the fields given change, and
   `exits` adds or replaces only the directions named:

   ```lua
   sm.define.room{ change = { map = 1, room = 355 }, exits = { west = 'smithy_back' } }
   ```

5. **Exits are one way.** Give every new room its way back. A direction set to `false`
   removes an exit. Before using a direction off a stock room, check the room doesn't already
   use it (read-only DB: `room_exits` for that map and room), or you replace its stock exit.
6. **Descriptions** written new. `desc` as one paragraph is wrapped to 70 columns and may need
   at most 7 lines (the load errors with the count if not). Don't indent it. A list keeps lines
   exactly.
7. **Spawns** through the room's fields (`mongroup`, `minlevel`, `maxlevel`, `maxmonsters`,
   `regendelay`, `room_type = 'Lair'`, `specmon`). `maxlevel = 0` spawns nothing on its own.
   A room that spawns from its own list of monsters (a few kinds, weighted, or one a player
   like an arena) uses commons' `spawns.room{ map, room, monsters, max, ... }` rather than a
   tick hook of its own; the pack lists `commons` in `depends`.
   A zone's roads and corridors go through a `commons.rooms` graph: `rooms.path` for each run
   (a branch when its `origin` is a room of the graph, added before or after; a loop when its `to` is, the
   last direction then being the step into it), `rooms.link` to join two rooms directly,
   `rooms.room` for a room of its own, `rooms.grid` for an open area (a field, a square, a
   hall: width by height rooms joined north, south, east and west, cells from `'0,0'` at the
   lower left, its lists keyed `['x,y']`, its `entry` on the edge facing `origin`; `grid_wall_list` for sides with no exit),
   `rooms.polygon` for one that isn't a rectangle (a pond: `vertices` round the edge and `holes`, else as a grid),
   `rooms.existing(g, key, { map, room }, fields)` for a
   stock room the zone joins (the gate; `define` changes it, adding only the graph's exits, so
   never route a path through a direction it already uses), then one `rooms.define(g, { pack, map })`. Build the
   whole graph before `define`, since descriptions name the exits each room has then.
   Stock spawning and stock lairs go in the graph too: `spawn = rooms.spawn_group{ group =
   'Wanderer', minlevel, maxlevel, ... }` or `spawn = rooms.lair{ group, minlevel, maxlevel,
   maxmonsters }` on a room, an existing room, a path (every room), or one step through
   `path_spawn_list`. Don't also give the raw `mongroup`/`minlevel`/... fields. A room filled
   from a list, one monster a player (an orc hole, an arena), is
   `rooms.lair{ type = 'arena-spawn', monsters, min, max, per_round }`, never a hand-written
   `sm.room.on('tick')` loop. A lair that should have more in it for a party than for one is
   `rooms.lair{ type = 'budget', monsters, most, cooldown }`: the first character finds 1 to `most`, those who
   follow bring more, and the budget is worked out when it's left out (`design/lairs/costs.md` lists costs). A monster
   that summons, or whose scripts or spells do damage its record doesn't show, needs `lairs.worth` or `lairs.spell`; the
   pack's test asserts that `commons.lairs.problems()` and `untold()` are empty. One room in the middle of a path that's unlike the rest (a bridge) is `path_room_list = { [n] = spec }`
   on the path; never key an addendum, spawn or handler to its number. A door or gate is `rooms.door{ gate, lock, bonus, open_steps, key }`, given on a link (`{ exit = ... }`), a path's
   `path_exit_list`, or a side room's `via`; commons makes both sides, as the server needs. An exit taken by its words (GO PATH) is
   `rooms.command_exit{ words, you, leave, arrive, back }`, given in the same places; it isn't listed, so hint at it in the description. One room off another is `rooms.side_room(g, from, dir, spec)`
   (it refuses an exit already in use). A word only one room answers (JUMP, CLIMB) is `commands = { word = { usage, ways = { way = { to, you, room, arrive, land, damage } } } }`
   in its spec, with `to` a room or a weighted list; don't hand-write `sm.command` for it. A room's own hooks are `on = {...}` in its spec, or
   `path_handler_list = { [step] = {...} }` on a path. Check spawning with
   `lua54 tools/mock_sm/run.lua <file> [players] [rounds]`. And a zone's monsters through `commons.monsters.build_monster{ pack, ... }`, rather
   than one `sm.define` each (`systems/commons/README.md`). Each monster is a file of its own,
   `monsters/<id>.lua`, returning its number, loaded from the zone's file with
   `sm.require('packs.<pack>.monsters.<id>')` (or a JSON file, as in `zones/old_trade_road/monsters/`). How to
   write the monsters themselves (attacks, drops, spells, groups): `skills/silvermere-monsters`.
   A room that keeps a fixed set of monsters (one of each) is an arena-spawn lair with
   `always`, `min = max` and a `regendelay` (room 13 of the road, before the bridge).
8. **Behaviour** with room hooks, each filtered to a map (and rooms, and `who`):
   - `before_enter`: return a string to refuse the walk with that line. Ignored when
     `ctx.forced` (teleports, summons). Never move anyone from a `before_` hook.
   - `after_enter`: runs after the move; fix forced arrivals here with `sm.room.move`.
   - `tick`: each combat round for each hooked room with someone in it. Use it for spawns with
     `sm.room.spawn(map, room, { group, minlevel, maxlevel, no_delay })`.
   - `sm.room.players` and `sm.room.monsters` (wild monsters only, not pets).

## Traps

- **Names and numbers:** a room's number is given the first time it loads and kept in
  `ids.lock`. Commit the lock. Adding rooms later never moves the old ones.
- **Exits to names** are checked after every script has loaded. A typo stops the start with
  the name, so a test that loads the pack catches it.
- **Across maps** an exit becomes a Map Change exit automatically.
- **Not covered yet:** tolls and some other exit types. Check
  `docs/scripting.md#not-covered-yet` before planning on one, and list the gap in the design
  doc. Monsters are covered: `skills/silvermere-monsters`.
- **Removing the pack** removes its rooms. Their floor items and monsters aren't saved.

## Tests

Build the stock rooms the pack touches as blank rooms (no stock text), with the neighbours
the exits need. Then check names, exits both ways and that a player can walk the route and is
shown the description (`zones/old_trade_road/tests/road.rs`). For hooks, walk players in
(`move_user`), teleport them (`set_user_location`), run `rooms::run_queued` and tick with
`rooms::tick` (`zones/newhaven_arena/tests/arena.rs`).
