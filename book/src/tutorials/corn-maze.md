# Rooms that change: the corn maze

East of Olgam's farm is a cornfield 20 rooms by 20. Every six times the server starts, its paths are
different. A bull wanders about in it, and after a few rounds of fighting he bolts through the corn and
leaves a hidden path behind him. He has the key to a room at the middle.

This chapter shows how each of those works:

- a **generator**: numbers in, a map out
- doing long work in **slices**, so it fits in a script's budget
- keeping the result in the pack's own **tables**, and making rooms from them
- **scripts on exits**: a hidden path that can't be found yet, and a door that brings a boss
- a monster your script **moves** itself

Read [New rooms and a new map](old-trade-road.md) first. If you want to make a random area of your own, start with
[the cave](random-area.md): it's small, and its code is complete. The files are in `zones/old_trade_road/maze/`:

| File | What's in it |
|---|---|
| `grow.lua` | the generator |
| `maze.lua` | the rooms, the tables, `SYS OTR` |
| `secrets.lua` | the hidden paths |
| `bull.lua` | the Bull |
| `heart.lua` | the door, the room behind it and the pit below |

The code here is cut down to what each section is about. The files have the rest. The plan they were
built from is
[`design/corn_maze.md`](https://github.com/jyurkiw/silvermere-modules/blob/main/zones/old_trade_road/design/corn_maze.md).

## 1. Decide what never changes

A player can be standing in any room when the server stops, and the game remembers them by room number.
So the **rooms** never change. All 400 are always there, with the same names and the same numbers. Only
the **exits** between them change.

A room the maze isn't using this time has no exits and nothing leads to it. Nobody can tell it's there.

The second decision: **exits change only when the server starts.** Changing them under people's feet is
possible, but then someone is always walled in. So the next maze is grown while the game runs, stored,
and used at the next start.

## 2. Growing a path: one drunk, one sober

There are four paths, one from each corner, and all of them have to reach the middle. A path that always
takes the shortest way is dull. One that wanders at random may never arrive. This one takes turns:

1. **A drunk leg:** 2 to 5 steps in random directions, never into a room that's already used.
2. **A sober leg:** work out the best way to the middle, and take only the first 2 to 5 steps of it.

Then drunk again, until it gets there. In `grow.lua`:

```lua
while #path <= PATH_MAX do
  for _ = 1, roll(LEG_MIN, LEG_MAX) do
    -- ... pick a random unused neighbour of `here`, or stop if there's none ...
    step(chosen)
  end
  local way = sober(may, used, extra, here, goal)
  if not way then return nil end
  for i = 1, math.min(#way, roll(LEG_MIN, LEG_MAX)) do step(way[i]) end
  if here == goal then break end
end
if here == goal and #path >= PATH_MIN and #path <= PATH_MAX then return path end
```

- **`here`** is the room the path has got to, and **`goal`** its room in the middle.
- **`roll(lo, hi)`** is a random whole number from `lo` to `hi` (section 3 says why it isn't
  `math.random`).
- **`step(room)`** adds a room to `path`, marks it used and makes it `here`.
- **`may`** is the set of rooms this path may use, **`used`** those that are taken, and **`extra`** a
  random cost of 0 to 3 for each room, which makes even the sober legs bend.
- **`sober(...)`** returns the list of rooms from `here` to `goal`, or `nil` if the path has walled
  itself in.
- **`return nil`** gives up on this try. The caller just tries again. So does a path that comes out
  shorter than 24 rooms or longer than 40.

> **Throwing a bad one away is easier than never making one.** The generator has few rules about what it
> may do, and a strict check at the end.

<details><summary>How does the sober leg find the best way?</summary>

It's the **A\*** search ("A star"). It keeps a list of rooms to look at next, and always takes the most
promising one: the lowest total of *the cost to get there so far* and *the distance still to go*. When
that room is the goal, it's done, and it walks back along the rooms it came from.

The distance still to go is counted as if there were nothing in the way: rooms across plus rooms up.
That guess is never too long, and that's what makes the first way it finds a cheapest one.

The list is kept as a binary heap, a way of storing numbers in a plain Lua table so that the smallest is
always first and adding one is quick. You don't need one for a small map. Sorting the list each time
gives the same answer, only slower.

</details>

After the paths come the **false branches**. Each starts from a random room of a path and stumbles
through unused rooms for 3 to 9 steps. The dead ends make good places for goblin camps.

### Check it

`grow.check(maze)` returns `true`, or `false` and what's wrong. It wants every room reached from its own
corner, no loops, no open way between two of the paths, and one way into the heart. It's used three
times: on a maze just grown, on one read back from the tables, and in the tests, on hundreds.

## 3. The same seed, the same maze

A **seed** is the number a run of random numbers starts from. The same seed gives the same numbers. If a
player reports a broken maze, its seed is all you need to grow it again on your own machine.

`math.random` won't do for that: it's the game's own dice, and every fight on the server is rolling
them. So the generator has its own:

```lua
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

`local roll = dice(7)` makes dice from seed 7, and `roll(1, 6)` rolls one.

<details><summary>What are those numbers?</summary>

It's a published recipe called *splitmix64*. Each call adds a large odd number to `s`, then stirs the
bits until neighbouring values of `s` have nothing in common. `~` is "exclusive or" and `>>` moves the
bits to the right. You can copy it as it is.

The last line fits the result between `lo` and `hi`. `z >> 1` makes it positive, and `%` is the
remainder after dividing.

</details>

There's a second way to lose this: **`pairs()` gives a table's keys in no fixed order.** Anything that
rolls dice inside a `pairs` loop can come out differently each time. The generator goes through its rooms
by number, `for c = 0, 399`, and its sections with `ipairs`.

## 4. Slices: work that's too long for one hook

A script hook may only run so many instructions before the game stops it
([The Lua environment](../docs/lua.md#the-sandbox)). Growing a maze takes a different time for every
seed, and it can take several tries.

So the generator keeps everything it knows in one table, and does a piece at a time:

```lua
local g = grow.start(seed)
-- ... and later, as often as it takes:
grow.step(g)
if g.maze then ... end
```

- **`grow.start(seed)`** returns the table `g`: the dice, what's been grown so far, and what comes next.
- **`grow.step(g)`** does one piece: a try at one path, or one section's branches, or the final check.
- **`g.maze`** is `nil` until it's finished. **`g.failed`** is `true` if 60 tries gave nothing.

`maze.lua` runs a few pieces every medium tick, which is every 3 seconds. Nobody is waiting for it, since
it's for the next start:

```lua
local function go_on_growing()
  for _ = 1, SLICES do
    grow.step(growing)
    if growing.maze then
      store(growing.maze, id + 1, 'next')
      growing = nil
      return
    end
  end
end
```

- **`growing`** is `g` from before, kept between ticks, or `nil` when nothing is being grown.
- **`SLICES`** is 6, few enough to stay well inside the budget.
- **`store(maze, id, state)`** writes it to the tables. `'next'` marks it as waiting.

## 5. Kept in tables, and rooms made from them

A pack's tables are named in its `pack.toml`, and a file in `migrations/postgres/` makes them in the
database. Each has a **key**, which
says what makes a row different from the others:

```toml
maze = { key = "id" }
maze_rooms = { key = ["maze", "x", "y"] }
```

Rooms are made while scripts load, before the game runs. At that moment there's only one way to read a
table:

```lua
local maze_rooms = sm.store('maze_rooms')
for _, r in ipairs(maze_rooms:at_start()) do ... end
```

- **`sm.store(name)`** is one of the pack's tables.
- **`:at_start()`** lists its rows **as they were when the server started**, whatever has been written
  since. Reloading the scripts in the middle of the day gives the same maze as this morning, not the
  one that's waiting.

Then one loop makes all 400:

```lua
for y = 0, 19 do
  for x = 0, 19 do sm.define.room(room_def(x, y)) end
end
```

`room_def(x, y)` looks up what the maze has at that spot, and makes a room with those exits, or one with
none.

> **Never trust what you read back.** The server can go down halfway through writing a maze. `maze.lua`
> counts the rows, runs `grow.check`, and uses the present maze again if anything's wrong. With no
> maze at all it grows one from seed 7.

## 6. A path nobody can find yet

Where two of the four paths pass side by side, there may be a **secret path** between them: an ordinary
hidden exit, there from the start. What's unusual is that SEARCH doesn't find it until the Bull has been
through. That's three scripts on the exit:

```lua
def.exits[dir] = { to = way.to, type = 'hidden', search = true, on = {
  before_search = function()
    if not M.active(s) then return false end
  end,
  before_pass = function(ctx, who)
    if who.number then return who.number == BULL end
    if not M.active(s) then return 'There is no exit in that direction!' end
  end,
  after_pass = function(ctx, who)
    if who.number == BULL then closes[s] = sm.now() + 30 * 60 end
  end,
} }
```

- **`type = 'hidden'`** with **`search = true`** is an exit that SEARCH can find.
- **`on`** is the exit's scripts, by the name of what happens.
- **`before_search`** returning `false` means nothing is found. The player reads the game's usual line, so
  they learn nothing from it.
- **`before_pass`** is asked before anyone goes through. `who` is a player or a monster, and only a monster
  has a `number`. For a monster, `true` lets it through a hidden exit and `false` stops it. For a player, a
  string stops them with that line.
- **`after_pass`** runs once they're through. The Bull's passing is what starts the 30 minutes.
- **`closes[s]`** is when secret path `s` stops working, and **`M.active(s)`** is whether that's still to
  come. `sm.now()` is the time in seconds.

<details><summary>Why refuse a player who has already found it?</summary>

An exit that's been found stays found for a while. If they find it in the 29th minute, it's still in their
list of exits in the 31st. They get the line for walking into a wall, as if it had never been there.

</details>

Both sides get the same three scripts with the same `s`, so either side opens both. Each side still has to
be found on its own.

## 7. A monster your script moves

The game moves monsters by its own rules, and the Bull needs others. Two things hand him over to the
script:

- **`montype = 'Lair'`** in his definition: the game never moves a monster of that type by itself.
- **`b:pin()`**: a monster that nobody has been near for a while can stop acting. A pinned one never does,
  so he goes on wandering with the whole field empty.

Then every medium tick the script decides. He's always doing one of three things:

| | Each medium tick | Each combat round |
|---|---|---|
| **Wandering** | half the time, a step along an open path | |
| **Fighting** | stands his ground | counts the round |
| **Staggering off** | a step towards where he's going | attacks nobody |

### Counting rounds

```lua
sm.on('hit_roll', function(attacker, defender)
  if attacker.number == BULL or defender.number == BULL then hit = true end
end)

sm.on('round_tick', function()
  local b = bull()
  if not b then return end
  if hit and not staggering then
    enough = enough or math.random(ROUNDS_MIN, ROUNDS_MAX)
    fought = fought + 1
    if fought >= enough then set_off(b) end
  end
  hit = false
end)
```

- **`hit_roll`** runs for every blow in the game, so it only makes a note.
- **`round_tick`** runs once a combat round, after all the blows. That's why it counts there: ten blows in
  a round are still one round.
- **`enough or math.random(...)`** draws a number the first time and keeps it after that. Drawing a new one
  each round would make short fights far more common than long ones.
- **`ROUNDS_MIN`** and **`ROUNDS_MAX`** come from `[settings]` in `pack.toml` (`bull_rounds_min` and
  `bull_rounds_max`), so a sysop can change them without touching the code.

### Finding the way

`set_off` picks a random room in a neighbouring section. The four paths never openly meet, so any way there
goes through a secret path. The script doesn't have to plan that: it's what the map is like.

```lua
local function step_towards(from, to)
  local seen, queue, head = { [to] = true }, { to }, 1
  while queue[head] do
    local at = queue[head]
    head = head + 1
    for _, way in ipairs(ways[at]) do
      local dir, room = way[1], way[2]
      if room == from then return grow.BACK[dir] end
      if not seen[room] then
        seen[room] = true
        queue[#queue + 1] = room
      end
    end
  end
end
```

This spreads out from the far end one step at a time, like water, until it touches the room he's in. The
direction it came from is his next step.

- **`ways[at]`** is the list of ways out of a room that he may take, each a direction and a room. The heart
  and the lane aren't in it, so he never goes there.
- **`seen`** stops it going round in circles.
- **`queue`** is the rooms still to look at, in the order they were found, and **`head`** is the next one.
- **`grow.BACK[dir]`** turns a direction round, since the search came the other way.

It's worked out again for every step. That's a few hundred rooms every 3 seconds, which is nothing, and a
bull who has been moved by a sysop still finds his way.

```lua
b:walk(dir, { any_area = true, forced = true })
```

- **`any_area`** lets him into the maze's rooms. A room has a monster group, and a monster of another type
  is otherwise refused.
- **`forced`** moves him even while he's held, slowed or knocked down.

Neither gets him through a hidden exit. That's the `true` from `before_pass` in section 6.

### Coming back

He's back 7 to 9 hours after he dies. A Lua variable would forget that at a restart, so it's saved:

```lua
sm.saved_world().bull_back_at = sm.now() + math.random(7 * 3600, 9 * 3600)
```

**`sm.saved_world()`** is a table that's kept for good, one for the whole pack.

## 8. The door that brings a boss

The Bull drops a goblin athame, and the way into the heart is a door with the athame for its key:

```lua
return { to = to, type = 'door', key = S.ATHAME, lock = 'locked', open_steps = 1,
  on = {
    before_open = function(ctx)
      if ctx.how == 'pick' then return 'There\'s no lock to pick, only thorns.' end
      if ctx.how == 'bash' then return 'You throw yourself at the thorns, and they throw you back.' end
    end,
    unlocked = function() rise() end,
  } }
```

- **`key`** is the item that opens it. It's made `like` a stock key with one use, so the game uses it up.
- **`open_steps`** is how long it stays unlocked. One step is about 5 minutes.
- **`before_open`** is asked for each way of opening it. `ctx.how` is `'open'`, `'pick'`, `'bash'` or
  `'key'`. A string refuses with that line, and returning nothing lets the game decide.
- **`unlocked`** runs as it unlocks. `rise()` puts the goblin war-shaman in the pit under it.

Behind the door is only a ladder down. The pit is **one room that's the same in every maze**, and its way up goes to wherever
the heart is this time:

```lua
exits = { [rb.U] = above }
```

- **`rb.U`** is the direction up, from `commons`.
- **`above`** is the name of the heart's room, `olgam_cornfield_maze_9_10` for one.

> **Always leave a way out.** The exit back is an ordinary one, not a door. If it were a door, it would lock
> too, with a party inside.

**The boss comes with the door, not with the clock.** That way nobody opens it on an empty room. The
shaman's fight is the orc war-shaman's with the lightning taken out ([the boss
chapter](war-shaman.md)).

## 9. Seeing what it's doing

A maze is hard to test by walking in it, so a sysop can ask for the map:

| Command | Does |
|---|---|
| `SYS OTR CORN-MAZE` | draws the maze, with the Bull on it as `B`, and says how many starts it has left |
| `SYS OTR CORN-MAZE NEXT` | the one that's waiting |
| `SYS OTR REBUILD CORN-MAZE` | a new one at the next start |
| `SYS OTR REBUILD CORN-MAZE CANCEL` | not after all |

`grow.lua` makes no game calls, so plain Lua can run it too, from the repository's folder:

```lua
local grow = require('zones.old_trade_road.maze.grow')
for _, line in ipairs(grow.draw(grow.maze(7))) do print(line) end
```

This is worth copying for anything complicated: **keep the part that thinks apart from the part that talks
to the game.** You can run the first a thousand times in a second and look at the results.

## 10. The tests

They're in `zones/old_trade_road/tests/maze.rs`. The ones to copy:

- **Many seeds, every rule.** One maze that looks right proves nothing.
- **A damaged table.** Leave out half the rows, and the present maze is still there.
- **A script reload** in the middle of the day changes nothing.
- **Search a closed path many times.** "Never found" can't be tested with one search.
- **Rounds, over many fights:** never fewer than 5, never more than 9, and each number in between turns up.
- **Every way in without the key:** OPEN, PICKLOCK and BASH, each refused.
