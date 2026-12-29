# realm

What the zones past Fourways have in common: a way to draw a zone as text on one grid they all share, and a way to tell a story
in quests. Installed alone it changes nothing. The zones themselves are planned in [design/realm](../../design/realm).

```lua
local realm = sm.require('packs.realm.realm')
```

## Drawing a zone

```lua
-- zone.lua, required by every file of the zone's
return realm.zone{ pack = 'red_valley', name = 'The Red Valley', road = 'southeast_road' }
```

`road` is the road out of Fourways the zone begins at. A zone's coordinates are its own steps from that road's last room: x grows to
the east, y to the north, and z goes up. Its rooms must be in its **wedge**, 22.5 degrees either side of the way the road goes, so
no zone can reach another. Up and down don't matter to the wedge: a cellar is under its house.

| Call | Does |
|---|---|
| `zone:open_road{ name, desc, to, ... }` | changes the road's last room, so it leads on to `to`, the zone's first room, one step along the road. Other fields are `sm.define.room`'s. Call it before that room's area, which makes the way back |
| `zone:area{ ... }` | draws an area and defines its rooms, below. Returns `{ ids, id, by }`: every room's name in reading order, by `'column,row'`, and by letter |
| `zone:room(name)` | a room's number, for hooks and quests |
| `zone.map` | the zone's map number |
| `zone:inside(x, y)` | whether a place is in the wedge |

### An area

```lua
zone:area{
  id = 'orchard', at = { 3, -2 }, z = 0,       -- where the drawing's top left room is
  rows = {
    '.-.-W',
    '|\\  |',
    '.-1 .',
  },
  legend = {
    ['.'] = { name = 'An Orchard', texts = { '...', '...' }, details = { '...' }, spawn = rb.spawn_group{ ... } },
    ['1'] = { like = '.', spawn = rb.lair{ ... } },
    W = { id = 'well', name = 'The Well', desc = '...' },
  },
  links = { { 'well', rb.D, 'cellar_well' } },
}
```

- **Rooms are at every other letter** of every other row, and the letters between them are the ways: `-` east and west, `|` north
  and south, `/` and `\` across, and `X` both across. A space is nothing.
- **`legend`** says what each letter is. `like` takes another letter's fields first. A room with an `id` is drawn once; the others are
  named `<area>_<column>_<row>`, counted from 0 at the top left.
- **`desc`** is one room's own text. **`texts`** is a list for many rooms: no room has the same one as a neighbour, and all of them are
  used before one is used twice. **`details`** is a list of sentences, and two rooms in three (`detail_pct`) get one after their text, when
  it fits. Texts and details may be written over several lines.
- Every other field is a room's (`spawn`, `on`, `light`, `room_type`, `shopnum`, `trainer`, `minlevel`, ...), as `commons.rooms.room` takes it.
- **`ways`** gives a letter to a way that isn't plain: `ways = { D = rb.door{ lock = 'locked' }, h = rb.hidden_exit{} }`, drawn where `-` or
  `|` would be.
- **`links`** are the ways the drawing can't show: up, down, and to another area, `{ from, direction, to, exit = ... }`. A way to
  another area's room is written in both areas. A door, or an exit with a way back, has to be inside one area.
- Draw each area in a file of its own that the server loads by itself: each file may spend 10 million instructions as the packs load.

It stops the load, saying where, on a way that leads nowhere, a room out of the wedge, and a room on top of another.

## Telling a story

`realm.story('your_pack')` gives a table with these:

| Call | Does |
|---|---|
| `story:quest{ ... }` | defines a quest, below. After the areas its places are in |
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

[tests/realm.rs](tests/realm.rs) draws a small zone and plays its quests. [tests/together.rs](tests/together.rs) loads all six zones and plays what goes
between them, the king's quest and the undelivered post. It takes nine minutes, so it's run by hand: `cargo test --test packs together -- --ignored`. [tests/zones.rs](tests/zones.rs) has the checks every zone's tests call: every way
leads back, no room out of reach, no monster or item that isn't there to be found. `walk_into_lairs` walks into each lair, and whoever lives
there must be in the room as it's shown: in an area drawn here that goes for a shop's keeper too (an `arena-spawn` lair's `always`).
