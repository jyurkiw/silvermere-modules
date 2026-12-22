# A randomly generated area: a cave that's never the same

In this chapter you build a small pack from nothing: a cave under a stock room, with winding tunnels,
dead ends and a bear at the far end. Every time the server starts, the tunnels are different.

All the code is here, and it's complete. Put the blocks in the files they name, one after another, and
it runs. You'll learn how to:

- grow a map with a **random walk**
- **check** it before anybody walks in it
- grow the same one again from a **seed**
- make rooms from it, and keep the seed in a **table** of the pack's own

It helps to have read [New rooms and a new map](old-trade-road.md). When you're done, [the corn
maze](corn-maze.md) shows the same ideas in a big area, with much more going on in it.

## 1. The plan

**The rooms stay, the exits change.** The cave is a square of 8 by 8 rooms. All 64 are always there, with
the same names and numbers. What's random is which of them are joined. A room that isn't used has no exits,
so nobody ever sees it.

This matters because the game remembers where a player is by the room's number. If the rooms themselves came
and went, somebody would log in to a room that no longer exists.

**The cave changes only when the server starts.** Nobody has a tunnel vanish behind them.

**The part that thinks is kept apart from the part that talks to the game.** So there are two scripts:

```text
scripts/packs/cave/
├── pack.toml
├── migrations/postgres/0001_cave.sql    # makes the table
├── grow.lua                             # a seed in, a cave out
└── cave.lua                             # the rooms, the bear, the table
```

## 2. The pack and its table

`pack.toml`:

```toml
name = "cave"
version = "0.1.0"
description = "A cave under the city, different at every start"
requires = ">=1"
depends = [
  { name = "commons", source = "jyurkiw/silvermere-modules:systems/commons" },
]

[data]
db_support = true
database = "postgres"

[data.stores]
cave = { key = "id" }
```

- **`depends`** names `commons`, whose monster builder makes the bear.
- **`[data]`** says that the pack has tables of its own, on PostgreSQL.
- **`[data.stores]`** names the tables a script may use. **`key`** is the column that tells one row from
  another.

`migrations/postgres/0001_cave.sql`:

```sql
CREATE TABLE cave.cave (
  id    INTEGER PRIMARY KEY,   -- always 1: there's one row
  seed  INTEGER NOT NULL       -- the cave for the next start
);
```

One number is all there is to save. The same seed always grows the same cave, so there's no need to write
down 64 rooms.

<details><summary>Is saving only the seed always enough?</summary>

It is until you change the generator. The same seed then grows a different cave. That does no harm here, since
the cave changes at every start anyway.

The corn maze lasts for several starts and is a place players learn, so it saves every room. An update to the
pack can't move its walls.

</details>

<details><summary>Installing a pack that has a table</summary>

The first install has to make the table's place in the database, which takes an administrator's address for
it: `silvermere scripts install` with `--admin-url`, or `--print-sql` to run the commands yourself.
silvermere-lua's [pack-tables.md](https://github.com/jyurkiw/silvermere-lua/blob/main/docs/pack-tables.md) has
the details.

</details>

## 3. grow.lua: the generator

### Its own dice

```lua
-- grow.lua
local M = {}
M.SIZE = 8

-- Dice that always roll the same numbers from the same seed.
local function dice(seed)
  local s = seed
  return function(lo, hi)
    s = s + 0x9E3779B97F4A7C15
    local z = s
    z = (z ~ (z >> 30)) * 0xBF58476D1CE4E5B9
    z = (z ~ (z >> 27)) * 0x94D049BB133111EB
    z = z ~ (z >> 31)
    return lo + (z >> 1) % (hi - lo + 1)
  end
end
```

- **`dice(7)`** gives you a function. Call it `roll`, and `roll(1, 6)` is a number from 1 to 6.
- **The same seed gives the same rolls,** in the same order, on any machine. When a player says "the cave is
  broken", its seed is all you need to see the same cave.
- **Why not `math.random`?** It's the game's own dice. Every fight on the server is rolling them too, so you
  could never get the same numbers twice.

<details><summary>What do the long numbers do?</summary>

It's a well-known recipe called *splitmix64*. Each roll adds a large number to `s`, then mixes the bits up
so that the results look unrelated. `~` between two numbers is "exclusive or", and `>>` moves bits to the right.
You can copy it as it stands.

In the last line, `z >> 1` makes the number positive, and `%` takes the remainder after dividing, which fits it
between `lo` and `hi`.

</details>

### Rooms, and what's next to them

```lua
-- grow.lua
-- The four ways: a name, the step it takes across and up, and the way back.
local WAYS = {
  { 'north', 0, 1, 'south' }, { 'south', 0, -1, 'north' },
  { 'east', 1, 0, 'west' }, { 'west', -1, 0, 'east' },
}

-- One number for each place on the square.
function M.place(x, y) return y * M.SIZE + x end

local function add(cave, x, y, kind)
  local room = { x = x, y = y, kind = kind, exits = {} }
  cave.at[M.place(x, y)] = room
  cave.list[#cave.list + 1] = room
  return room
end

-- The ways from `room` to a place inside the square that isn't used yet.
local function free_ways(cave, room)
  local out = {}
  for _, way in ipairs(WAYS) do
    local x, y = room.x + way[2], room.y + way[3]
    local inside = x >= 0 and x < M.SIZE and y >= 0 and y < M.SIZE
    if inside and not cave.at[M.place(x, y)] then out[#out + 1] = way end
  end
  return out
end
```

- **`x`** counts rooms to the east and **`y`** rooms to the north, both from 0. The southwest corner is 0,0.
- **`cave.list`** has the rooms in the order they were dug, and **`cave.at`** finds one by its place. Two ways
  to look up the same rooms.
- **`room.exits`** will be `{ north = other_room }`: a direction, and the room it leads to.
- **`free_ways`** is the one rule of digging: never leave the square, and never dig into a room that's there.

> **That rule is why the cave has no loops.** Every room is dug from exactly one other. So there's exactly one
> way between any two rooms, and a dead end is really dead.

### The random walk

```lua
-- grow.lua
-- Digs up to `steps` rooms from `from`, in random directions. Returns the last room and how
-- many it dug: fewer than `steps` when it has boxed itself in.
local function walk(cave, roll, from, steps, kind)
  local here = from
  for dug = 0, steps - 1 do
    local ways = free_ways(cave, here)
    if #ways == 0 then return here, dug end
    local way = ways[roll(1, #ways)]
    local there = add(cave, here.x + way[2], here.y + way[3], kind)
    here.exits[way[1]] = there
    there.exits[way[4]] = here
    here = there
  end
  return here, steps
end
```

- **`ways[roll(1, #ways)]`** picks one of the ways. `#ways` is how many there are.
- **`here.exits[...] = there`** and the line after it are the way on and the way back. Always set both
  together, and you can't make a one-way tunnel by mistake.
- **`here = there`** moves the digger along.

### A whole cave

One long walk makes the main tunnel, and a few short ones off it make the dead ends:

```lua
-- grow.lua
local MAIN = 14          -- rooms from the mouth to the den
local SIDES = 6          -- side tunnels tried
local LEAST = 20         -- rooms a cave needs to be worth exploring

local function try(seed, roll)
  local cave = { seed = seed, at = {}, list = {} }
  cave.mouth = add(cave, 0, 0, 'tunnel')
  local last, dug = walk(cave, roll, cave.mouth, MAIN, 'tunnel')
  if dug < MAIN then return nil end
  last.kind, cave.den = 'den', last
  for _ = 1, SIDES do
    -- from any room of the main tunnel but the mouth and the den
    local from = cave.list[roll(2, MAIN)]
    walk(cave, roll, from, roll(2, 4), 'side')
  end
  return cave
end
```

- **`cave.mouth`** is where players come in, and **`cave.den`** is the far end.
- **`return nil`** gives up on a cave whose main tunnel got stuck too early. One in five does, and it doesn't
  matter: the next try costs almost nothing.
- **`cave.list[roll(2, MAIN)]`**: the main tunnel was dug first, so its rooms are at the front of the list. The
  mouth is number 1 and the den is number `MAIN + 1`, so 2 to `MAIN` is everything between them.
- **Side tunnels never start from the den,** so there's one way in, and players know the end when they see it.

### Check it, and try again

```lua
-- grow.lua
-- Whether a cave can be used: true, or false and what's wrong.
function M.check(cave)
  if #cave.list < LEAST then return false, 'too small' end
  -- walk everywhere from the mouth, and count the rooms
  local seen, queue, head = { [cave.mouth] = true }, { cave.mouth }, 1
  while queue[head] do
    for _, way in ipairs(WAYS) do
      local there = queue[head].exits[way[1]]
      if there and there.exits[way[4]] ~= queue[head] then return false, 'a way with no way back' end
      if there and not seen[there] then
        seen[there] = true
        queue[#queue + 1] = there
      end
    end
    head = head + 1
  end
  if #queue ~= #cave.list then return false, 'a room nobody can reach' end
  if not seen[cave.den] then return false, 'no den' end
  return true
end

function M.grow(seed)
  local roll = dice(seed)
  for _ = 1, 100 do
    local cave = try(seed, roll)
    if cave and M.check(cave) then return cave end
  end
  error('no cave from seed ' .. seed)
end
```

`check` starts at the mouth and goes everywhere it can, one step at a time:

- **`queue`** is the rooms found so far, **`head`** the one it's looking at, and **`seen`** stops it adding a room
  twice.
- **When it's done,** `queue` holds every room a player could reach. If that's fewer than there are, something
  is cut off.

`walk` can't make a room nobody can reach, so why look? Because you'll change `walk` one day. The check still
says what a good cave is, however the cave was made.

- **`M.grow`** tries up to 100 caves from one seed. The dice go on from where they were, so each try is a different
  cave. The hundred tries are part of what the seed decides.

<details><summary>Why a limit of 100 at all?</summary>

So that a mistake can't run for ever. If you set `MAIN` to 70, no cave can ever have that many rooms. Without
the limit the loop would never end, and the game would stop the script for running too long, with nothing to tell
you why. With it, the server's log says `no cave from seed 7`.

</details>

### Draw it

```lua
-- grow.lua
-- The cave as lines of text: M the mouth, D the den, o a tunnel, . a side tunnel.
function M.draw(cave)
  local marks, lines = { tunnel = 'o', side = '.', den = 'D' }, {}
  for y = M.SIZE - 1, 0, -1 do
    local row, below = '', ''
    for x = 0, M.SIZE - 1 do
      local room = cave.at[M.place(x, y)]
      row = row .. (room == cave.mouth and 'M' or room and marks[room.kind] or ' ')
        .. (room and room.exits.east and '-' or ' ')
      below = below .. (room and room.exits.south and '|' or ' ') .. ' '
    end
    lines[#lines + 1] = row
    if y > 0 then lines[#lines + 1] = below end
  end
  return lines
end

return M
```

The rows go from the top down, since north is up on a map. Each room is followed by `-` if it's joined to the one
on its right, and each row by a line of `|` for the joins down.

## 4. Look at some caves

`grow.lua` doesn't use the game at all, so you don't need a server to try it. In the folder it's in, make a file
`try.lua` and run it with `lua try.lua`:

```lua
local grow = require('grow')
for _, line in ipairs(grow.draw(grow.grow(20))) do print(line) end
```

Seed 20 gives:

```text
  .-.-o-o
      | |
  .-. o o-o-D
    | |   |
    .-o   .-.-.
      |       |
.     o       .
|     |
.-.-o-o
    |
o-o-o-.
|   | |
o .-. .-.
| |     |
M .     .
```

Try other seeds, then change `MAIN`, `SIDES` and `LEAST` and look again. This is the fun part, and it's how you
find out what makes a good cave. Delete `try.lua` afterwards, or the server will load it as one of the pack's
scripts.

## 5. cave.lua: from a cave to rooms

```lua
-- cave.lua
local monsters = sm.require('packs.commons.commons').at_least(1).monsters
local grow = sm.require('packs.cave.grow')

local MAP = sm.id.map('cave')
local OUTSIDE = { map = 1, room = 47 }      -- the way in, down from here
local store = sm.store('cave')

local row = store:at_start()[1]
local cave = grow.grow(row and row.seed or 1)
```

- **`sm.require`** loads another file and gives you what it returned.
- **`sm.id.map('cave')`** is a map of the pack's own. It gets a free number the first time and keeps it.
- **`OUTSIDE`** is a stock room, a street corner by the west wall. Use any room that has no exit down.
- **`store:at_start()`** lists the table's rows as they were **when the server started**. It's the only way to
  read a table while the scripts load, and this is where the rooms are made. `[1]` is the first row.
- **`row and row.seed or 1`** is the row's seed, or 1 when there's no row yet: the very first start.

<details><summary>What if a sysop reloads the scripts in the middle of the day?</summary>

Nothing changes. `at_start()` gives the same answer all day, even after a new seed has been written, so the same
cave is grown again.

</details>

### The bear

```lua
-- cave.lua
local BEAR = monsters.build_monster {
  pack = 'cave',
  id = 'cave_bear', name = 'cave bear',
  desc = 'A bear the size of a cart, grey about the muzzle, and not pleased to be woken.',
  gender = 'it', alignment = 'neutral',
  level = 5, exp = 40, maxhp = 90, hpregen = 5, energy = 1000,
  ac = 15, dr = 1, bsdefense = 0,
  montype = 'Wanderer', genindex = 0, maxalive = 1, regenhrs = 1, followpct = 0,
  attacks = {
    { name = 'claws', verb = 'rakes', miss_verb = 'swipes at',
      pct = 100, accuracy = 60, min = 4, max = 14, energy = 500 },
  },
  cash = { gold = 5 },
}
```

[Monsters from scratch](monsters.md) explains each field. The ones that matter here:

- **`genindex = 0`** keeps the game from spawning it anywhere else.
- **`maxalive = 1`** and **`regenhrs = 1`**: there's one, and it's back an hour after it dies.
- **`followpct = 0`** keeps it in its den.

### The rooms

```lua
-- cave.lua
local TEXT = {
  tunnel = [[The tunnel is just high enough to stand in. Water has worn the walls smooth, and
    something with claws has scratched them again.]],
  side = [[The rock closes in here until your shoulders brush both sides. The air is stale, and
    nothing has disturbed the dust.]],
  den = [[The tunnel opens into a round chamber. Bones are trodden into the floor, and a bed of
    bracken in the middle is still warm.]],
  rock = 'Solid rock.',
}

local function id(x, y) return ('cave_%d_%d'):format(x, y) end

for y = 0, grow.SIZE - 1 do
  for x = 0, grow.SIZE - 1 do
    local room = cave.at[grow.place(x, y)]
    local def = { id = id(x, y), map = MAP, name = 'A Winding Cave', exits = {},
      desc = TEXT[room and room.kind or 'rock'] }
    if room then
      for way, there in pairs(room.exits) do def.exits[way] = id(there.x, there.y) end
      if room == cave.mouth then def.exits.up = OUTSIDE end
      if room == cave.den then def.specmon, def.maxmonsters = BEAR, 1 end
    end
    sm.define.room(def)
  end
end

sm.define.room{ change = OUTSIDE, exits = { down = id(cave.mouth.x, cave.mouth.y) } }
```

- **All 64 are defined every time,** used or not, always in the same order. That's what keeps their numbers the
  same from one cave to the next.
- **`('cave_%d_%d'):format(x, y)`** puts the two numbers into the name: `cave_3_5`.
- **`def.exits[way] = id(...)`** turns "that room there" into a room's name, which is what the game wants.
- **`specmon`** is the room's own monster, and it needs **`maxmonsters`** to leave it space.
- **`change = OUTSIDE`** adds a way down to a stock room and leaves the rest of it alone. The database isn't
  touched.

> **`pairs` is fine here and wrong in `grow.lua`.** It gives the exits in no fixed order. That's harmless for
> filling in a table. In the generator, dice rolled inside a `pairs` loop could come out differently each time.

## 6. A new cave for the next start

```lua
-- cave.lua
local chosen = false
sm.on('medium_tick', function()
  if chosen then return end
  chosen = true
  store:put{ id = 1, seed = math.random(1, 1000000) }
end)
```

- **`medium_tick`** runs every 3 seconds. **`chosen`** makes the script do this once.
- **`store:put`** writes the row, over the one that was there. The game saves it to the database.
- **Here `math.random` is right.** This is the one number that should be a surprise.

Nothing in the game changes now. The seed waits in the table until the next start reads it.

<details><summary>Why not write it as the file loads?</summary>

A table can only be written once the game is running. The first tick is the first good moment.

</details>

## 7. Somebody was asleep in there

A player who logs off inside comes back to the same room number. By then it may be solid rock with no exits. So
anyone who logs in inside the cave is put outside:

```lua
-- cave.lua
sm.on('login', function(p)
  if p.map == MAP and sm.room.move(OUTSIDE.map, OUTSIDE.room, p) then
    p:tell('Falling pebbles wake you, and you scramble out of the cave.')
  end
end)
```

- **`p.map == MAP`**: the cave has its map to itself, so this one test covers all of it.
- **`sm.room.move`** returns whether they were moved, so the line is only told if it's true.

This moves them even when the server hasn't restarted. It's the simple rule, and a fair one: nobody can camp at the
den by logging off there. The corn maze has the longer version, which lets them stay if it's still the same maze.

> **Every changing area needs an answer to this.** It's the easiest thing to forget, and the player it happens to
> is stuck until a sysop finds them.

## 8. Try it

Start the server, go to the room you chose, and walk down. Then restart it and look again: a few
seconds after each start a seed is written, and the next start uses it.

## 9. The tests

`book/tests/random_area.rs` builds the pack from the blocks on this page and tests:

- **500 seeds,** each checked, each grown twice to see that it's the same cave.
- **A walk to the den** and back out, room by room, with the bear there.
- **A restart** gives another cave, and reloading the scripts doesn't.
- **Room numbers** are the same in both.
- **Somebody asleep inside** wakes up outside.

If you write only one of these, write the first. One cave that looks right tells you little, and 500 take a moment.

## 10. Where to go from here

- **Rooms that differ.** Give `TEXT.tunnel` several descriptions, and let `roll` pick one for each room as it's dug.
- **Monsters on the way.** Give tunnel rooms a `mongroup` and a level band
  ([Monsters in your rooms](old-trade-road.md#9-monsters-in-your-rooms)).
- **Something in the dead ends.** `room.kind == 'side'` with only one exit is a dead end: a good place for a small
  lair.
- **A cave that lasts.** Count the starts in the table, and choose a new seed every fifth one.
- **A bigger one.** A walk that wanders gets stuck more often as it gets longer. [The corn maze](corn-maze.md) takes
  turns between wandering and heading for the goal, does its work a slice at a time, and adds hidden paths and a
  bull.
