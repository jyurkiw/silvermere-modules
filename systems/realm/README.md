# realm

What the zones past Fourways have in common: one grid they all share, and a way to tell a story in quests. Installed alone it changes nothing. The zones themselves are planned in [design/realm](../../design/realm).

```lua
local realm = sm.require('packs.realm.realm')
```

## A zone's rooms

A zone's rooms are its pack's `areas/*.json`, drawn as text. The engine's `examples/README.md` has the format, "Areas". `realm.zone` is
what a zone's Lua knows them by, and what holds them to their place.

```lua
-- zone.lua, required by every file of the zone's that needs its rooms
return realm.zone{ pack = 'red_valley', name = 'The Red Valley', road = 'southeast_road' }
```

`road` is the road out of Fourways the zone begins at. A zone's coordinates are its own steps from that road's last room: x grows to
the east, y to the north, and z goes up. Its rooms must be in its **wedge**, 22.5 degrees either side of the way the road goes, so
no zone can reach another. Up and down don't matter to the wedge: a cellar is under its house.

| Call | Does |
|---|---|
| `zone:open_road{ name, desc, to, ... }` | changes the road's last room, so it leads on to `to`, the zone's first room, one step along the road. Other fields are `sm.define.room`'s, and `via` is an exit of your own in place of the plain one, with hooks on it |
| `zone:room(name)` | a room's number, for hooks and quests |
| `zone:tagged(tag)` | the names of the rooms with that `tag` in their drawing, in reading order |
| `zone.where[name]` | a room's place, `{ x, y, z }` |
| `zone.last` | the road's last room, `{ map, room }`, once `open_road` has been called |
| `zone.map` | the zone's map number |
| `zone:inside(x, y)` | whether a place is in the wedge |

It stops the load, saying which, on a room out of the wedge, a room on top of another, and an area without `at` or on another map.

### An area of a zone's

```json
{
  "id": "orchard",
  "map": "red_valley",
  "at": [21, 62, 0],
  "rows": [
    ".-.-W",
    "|\\  |",
    ".-1 ."
  ],
  "legend": {
    ".": { "name": "An Orchard", "texts": ["...", "..."], "details": ["..."],
           "spawn": { "group": "Group13", "levels": [1020, 1022], "most": 1, "delay": 2 } },
    "1": { "like": ".", "lair": { "band": { "group": "Group13", "levels": [1020, 1022] }, "most": 2, "cooldown": 3 } },
    "W": { "id": "well", "name": "The Well", "desc": "...", "tags": ["wet"] }
  },
  "links": [{ "from": "well", "dir": "down", "to": "cellar_well" }]
}
```

- **`map`** is the pack's name. A zone has one map.
- **`at`** is where the drawing's top left corner is *in the world*, which every pack shares, and not the zone's own steps. Add the end
  of the zone's road to those:

  | Road | Its last room, 0, 0 of the zone's own |
  |---|---|
  | `southeast_road` | 18, 64 |
  | `west_road` | -27, 81 |
  | `east_road` | 21, 80 |
  | `northeast_road` | 18, 97 |
  | `northwest_road` | -23, 97 |
  | `pass_road` | -3, 102 |

- **A way to another area** is in the `links` of both. So is the way back to the road, in the zone's first area:
  `{ "from": "tunnel_mouth", "dir": "northwest", "to": "old_trade_road:southeast_road_20" }`.
- **What a room does** is in Lua: a hook on `zone:room('well')`, or on every room with a tag.
- **Whoever an `arena` has `always`** (a shop's keeper) is in the room as a player walks in, and not a round later.

## Telling a story

`realm.story('your_pack')` gives a table with these:

| Call | Does |
|---|---|
| `story:quest{ ... }` | defines a quest, below.  |
| `story:giver{ clause, quests, starts, ends, idle }` | the `sm.clause` of a person's ASK answer. It also returns the function, for a person in JSON (below), and then `clause` is left out. They talk about the first quest of the list that isn't finished: give it, say it again, or pay for it. `starts` lists quests somebody else pays for, `ends` those somebody else gave. `idle` is what they say with nothing left |
| `story:start(p, key)` | starts a quest without a giver: a letter found, a door opened |
| `story:deed(p, key, id)` | the player has done a deed of the quest |
| `story:state(p, key)`, `story:did(p, key, id)`, `story:ready(p, key)` | how far they are |

| Field of a quest | Means |
|---|---|
| `key` | 1 to 8 letters, digits and `_`, the quest tracker's |
| `name`, `short`, `description` | as the tracker's `name`, `short_name` and `description`. `series` and `step` too |
| `level` | the lowest level it's given at |
| `after` | what comes before it: a quest of this pack by key, another zone's mark (`'west_wood:charcoal'`), or a `function(p)`. A mark of a zone that isn't installed doesn't hold a quest up |
| `not_yet` | what the giver says until then |
| `ask`, `waiting` | what the giver says as it starts, and after that. Each text is a line, a list of lines or a `function(p)` |
| `objectives` | kills, the tracker's. A kill counts for the killer and those of their party who are in the room |
| `places` | rooms to stand in, in any order: `{ id, room or rooms, text }` |
| `deeds` | what a script says has been done, with `story:deed`: `{ id, text }` |
| `bring` | items to have on them, taken when it's paid: `{ item, count, text, take = false }` |
| `done`, `pay` | what the giver says then, and `{ exp, gold, items }` |
| `mark` | a word the other zones can ask for. It's kept as `pack:word` |
| `again` | `{ exp, gold, items, done }`: paid each time the same things are brought again |
| `on_start`, `on_finish` | `function(p)` |

A character who must train before gaining any more experience is told so and keeps what they brought.

### People in JSON

A person's JSON file loads before the story does, so its `run` can't name a file of `story/`. It names the zone's `answers.lua`, and that
finds the story's function when somebody asks:

```lua
-- answers.lua: story/main.lua and story/side.lua each return a table with these functions in it
return realm.answers('red_valley', { main = { 'corrie', 'marl' }, side = { 'cook' } })
```

```lua
-- story/main.lua
M.corrie = story:giver{ quests = { 'props' }, idle = '"Mind the props."' }
```

and in `monsters/people/tam_corrie.json`, `"run": { "lua": "answers.corrie" }`. A name that isn't in `answers.lua` stops the load. One that
its story file doesn't return is in `realm.unanswered()`, which the tests of every zone look at.

`realm.has(p, 'pack:word')` and `realm.mark(p, 'pack:word')` read and give marks by hand, and `realm.installed('pack')` says whether a zone is
installed, once play has begun.

The quests and marks are kept by the [quest tracker](../quest_tracker), so a server needs its PostgreSQL tables.

## Tests

[tests/realm.rs](tests/realm.rs) loads a small zone and plays its quests. [tests/together.rs](tests/together.rs) loads all six zones and plays what goes
between them, the king's quest and the undelivered post. [tests/zones.rs](tests/zones.rs) has the checks every zone's tests call: every way
leads back, no room out of reach, no monster or item that isn't there to be found. `walk_into_lairs` walks into each lair, and whoever lives
there must be in the room as it's shown: in an area drawn here that goes for a shop's keeper too (an `arena-spawn` lair's `always`).
