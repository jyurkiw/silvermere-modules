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

## Your pack's name: `pack`

The builders take `pack`, your pack's name, and it's required. The server names a record after
the pack whose file calls `sm.define`. When a builder calls it, that file is commons, so a
builder writes every name in full (`old_trade_road:trade_road_1`) to make the records your
pack's own. Your own files still name them the short way: `sm.id.monster('goblin_tribesman')`,
`exits = { west = 'trade_road_1' }`. A name you give that already has a `:` is left as it is.

Leave `pack` out and the load stops with an error naming your file, so records never end up
under commons by mistake.

## Checking a file without a server

Under a plain Lua, [mock_sm](../../tools/mock_sm/README.md) stands in for `sm`, and its
`sm.require` finds commons in this repository. Each builder's definitions are printed:

```lua
local sm = sm or require('tools.mock_sm.mock_sm')
local rooms = sm.require('packs.commons.commons').rooms
```

## `commons.rooms`

Lays out a run of rooms from a list of directions, each joined to the next both ways, with
descriptions written from a shared base.

### Directions

`rooms.N`, `rooms.NE`, `rooms.E`, `rooms.SE`, `rooms.S`, `rooms.SW`, `rooms.W`, `rooms.NW`,
`rooms.U` and `rooms.D` are the direction names a room's `exits` take (`'north'`, ...).
`rooms.BACK[dir]` is the opposite: `rooms.BACK[rooms.NE]` is `'southwest'`.

### `rooms.build_rooms_from_path(opts)`

Defines one room for each step of `path`. Each room is joined to the one before it and the one
after it.

| Field | What it is |
|---|---|
| `pack` | Your pack's name (required). |
| `path` | For each room, the direction you go to reach it from the one before: `{ rooms.W, rooms.W, rooms.NW, ... }`. |
| `origin` | Where the first room's way back leads: a room name, or `{ map = m, room = r }`. |
| `map` | The map the rooms are on (`sm.id.map(...)`). |
| `path_id_base` | The rooms' names, with one `%d` for the step: `'trade_road_%d'` gives `trade_road_1`, `trade_road_2`, ... |
| `path_map_name` | The name every room is shown by. |
| `path_addendum_list` | Extra details by step, `{ [2] = 'Flies swarm ...' }`, or nil. Steps it leaves out get none. |
| `room_blueprints` | The description fields of `build_room_desc` below: `room_desc`, `verb_list`, `room_exit_desc`, `room_exit_addt`, `room_exit_addt_final`. |

- **Exits:** room `i` gets an exit back toward room `i - 1`, or `origin` for the first, in the
  direction `rooms.BACK[path[i]]`. It also gets one forward to room `i + 1` in the next step's
  direction. The last room has only its way back.
- **Descriptions:** each room's description is `build_room_desc` of the blueprint, naming the way
  back first, then the way on.
- **The room the road starts from** still needs its own exit to the first room, given in its own
  definition.
- **What it doesn't set:** the rooms come out plain, with no spawns, room type or flags. Give
  those in a later `sm.define.room { change = ... }`, or extend the builder.

```lua
sm.define.room { change = M.GATE, exits = { west = 'trade_road_1' } }

rooms.build_rooms_from_path {
    pack = 'old_trade_road',
    path = { rooms.W, rooms.W, rooms.NW },
    origin = M.GATE,
    map = M.MAP,
    path_id_base = 'trade_road_%d',
    path_map_name = 'The Old Trade Road',
    path_addendum_list = { [2] = 'Flies swarm a dead cow beside the road.' },
    room_blueprints = {
        room_desc = 'The old trade road runs through open fields.',
        verb_list = { 'runs', 'spreads out' },
        room_exit_desc = ' The road %s into the distance to the %s.',
        room_exit_addt = ', the %s',
        room_exit_addt_final = ', and the %s',
    },
}
-- trade_road_2: 'The old trade road runs through open fields. Flies swarm a dead cow beside
-- the road. The road runs into the distance to the east, and the northwest.'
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
| `verb_list` | Two verbs: the first for one or two exits, the second for three or more (a crossroads). |
| `room_exit_desc` | The exits sentence, with two `%s`: the verb, then the directions. |
| `room_exit_addt` | Each middle direction, with one `%s`: `', the %s'`. |
| `room_exit_addt_final` | The last direction, with one `%s`: `', and the %s'`. |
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

A fresh `opts` table for `build_room_desc`, with the description fields copied from `base`.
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
| `arrive` | The arrival line, `<id>_arrives`: two `%s`, its name then where it came from | `arrivemsg` |
| `death` | The death line, `<id>_dies` | `deathmsg` |
| `names` | A name list, `<id>_names` (see `monsters.name_list`) | `namelist` |
| `greeting` | What it says to GREET, `<id>_greeting`, the talk block's link | `talktext` (with `answers`) |
| `answers` | Its ASK answers, `{ { 'KEYWORD', 'answer' }, ... }`: each `<id>_answer_<n>`, listed in the talk block `<id>_talk` in that order | `talktext` |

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

The book's [monster tutorial](../../book/src/tutorials/monsters.md#13-the-same-thief-with-commons)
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
