# World events (design)

Things that happen on their own: a raid, a supply wagon on the road, a night of bad omens. This is the
design of `events`, a system pack that zones build theirs on, as quests are built on `quest_tracker`.

**Status: built.** The book's chapter on a world event shows how to use it. It's designed around two real events, so it holds only what they need:

| Event | What it needs | Designed in |
|---|---|---|
| **The goatpath raid** | groups of monsters on a route, a boss, a city to take, an outcome | [raid.md](../../../zones/old_trade_road/design/raid.md) |
| **The supply wagon** | a thing to escort, that other events can attack | [army_camp.md](../../../zones/old_trade_road/design/army_camp.md) |

**Not to be confused with** *pack events* (`sm.event`, `sm.on('pack:name', fn)`), which are messages between
packs and are built. A world event uses them to tell other packs what it's doing.

## 1. The long tick

Events run on the game's slow cycle: every 30 seconds (`game.sec_slow`). Here it's called the **long tick**.
Scripts can't hook it today, so that comes first, in silvermere-lua:

- **`sm.on('long_tick', fn)`**, with no arguments, after the slow cycle's own work.
- **A budget of its own,** `scripts.budgets.long`, 10,000,000 instructions by default. The largest a running
  hook gets now is 1,000,000. Anything the Action and Event tiers may do is allowed.

| Instructions | Time, measured |
|---|---|
| 1,000,000 (today's `medium_tick`) | 4 ms |
| **10,000,000 (proposed)** | **34 ms** |
| 50,000,000 | 235 ms |

That was plain Lua 5.4 with the engine's way of counting, on one machine. It's to be measured again in the
engine. The world waits while a script runs, so 34 ms once in 30 seconds is nothing, and 235 ms is a hitch
players might feel.

**What the long tick is for, and what it isn't:**

| On the long tick | On the faster ticks |
|---|---|
| start and end events, change stages | who hits whom this round (`round_tick`) |
| send out new bands | a player walking in or dying (room hooks) |
| save the event's state | bands walking, and fights nobody is watching (`medium_tick`, every few seconds) |

**A band's pace is its own.** The raid walks a room every 15 seconds, so bands move on the 3-second tick and only the planning is on
the long one.

## 2. An event

```lua
local events = sm.require('packs.events.events')

events.define{
  id = 'goatpath_raid', name = 'The raid on Silvermere',
  when = { every = { 240, 360 }, players = 1 },
  limit = 240,                       -- long ticks: 2 hours
  monsters = 90,                     -- the most it has out at once
  first = 'raid',
  stages = {
    raid  = { enter = sound_the_horns, tick = send_groups },
    taken = { enter = stop_the_guards, tick = is_it_free, no_limit = true },
  },
  finish = function(ev, how) ... end,
}
```

- **`when`**: `every = { 240, 360 }` is minutes, drawn anew each time. `players = 1` waits until that many are
  in the game. Other ways to start: `chance = 5` (percent, each long tick), or neither, for one that only a
  sysop or another event starts.
- **`limit`**: the most long ticks it may last. Then it ends with `how = 'time'`. Every event needs one, so
  none can hang. A stage may have `no_limit`, if something else is sure to end it.
- **`stages`**: it's always in one. `enter` and `leave` run once and `tick` every long tick. `ticks` moves on to
  the next by itself.
- **`monsters`**: the most it has out at once. The game's active monster list must have twice that free, or the event starts with
  `ev.small` set, and a warning goes to the server log and every admin online. What small means is the event's to say.
- **`finish`** runs once, however it ends: `'won'`, `'lost'`, `'time'` or `'stopped'`.

Each of these functions gets **`ev`**:

| | |
|---|---|
| `ev.data` | the event's own values. Saved after every long tick |
| `ev:go('bridge')` | to another stage |
| `ev:finish('won')` | the end |
| `ev:say(where, text)` | a line to a room, a map, or everyone |
| `ev:band{ ... }` | a band of monsters (section 3) |
| `ev:credit(p, points)`, `ev:ranks()` | who took part, and how much |

**Clues, not announcements.** An event never says what it is or tells players what to do. It makes sounds and signs that can be
learned: a war-horn, drums, birds going up. A big one gives plenty of warning that way. It doesn't scale to who is on, and
it can be too much for whoever is in its way.

**Several at once:** one event of a kind at a time, always. Two different ones may run together unless either
names the other in `not_with`. The raid and the wagon should meet.
`not_during` is the same one way: a caravan doesn't set out in a raid, but a raid can begin with a caravan out.

## 3. Bands

A band is a few monsters that go somewhere together. Both events need them, so the library has them.

```lua
local band = ev:band{ id = 'first', monsters = { LEADER, TRIBESMAN, TRIBESMAN }, route = GOATPATH, pace = 15 }
```

- **Every `pace` seconds** it takes one step along its route.
- **A fight holds it.** With a blow struck by it or at it since its last step, it stays.
- **One line for the band,** not one a monster: *"A band of raiders comes down the path from the north."*
- **The monsters are real and pinned,** so players can meet, follow or ambush them anywhere. The game keeps 300
  monsters awake by default.
- **They're of type `Lair`,** which the game never wanders, and walk with `any_area`. The Bull does the same.

### Several in a line

A caravan is too many monsters for one room, which holds 15. So it's several bands, each a room behind the one ahead:

```lua
local bands = ev:line('wagons', { { WAGON, ESCORT }, { WAGON, ESCORT } }, { { name = 'first' }, { name = 'second' } })
```

- **They start in one room,** and the first goes on. The next follows as soon as it would still be a room behind.
- **One ahead that's held up by a fight holds those behind it.** One behind that's held up doesn't hold those ahead.
- **When a band is dead,** the next closes up to the one before it.
- **It never goes into a room that can't take all of it,** for four turns. Then those there's room for go in, and the rest catch up.
- **`band:hold()`** keeps a band where it is until `band:hold(false)`, and **`band:join(kinds)`** adds to it on the way. With more than
  15 at the start, have some join later.
- **`band:go_to`** takes a band out of its line.

### Who stands in front

```lua
sides = { caravan = { kinds = { WAGON, MERCHANT, ESCORT },
                      protect = { by = { ESCORT }, whom = { WAGON, MERCHANT }, pct = 75 } } }
```

- **Between monsters** it's asked every round: with an escort in the room, 75 in 100 of the rounds meant for a wagon go to an escort. One who has
  stepped in front of somebody stays there, so it isn't another each round.
- **For a player's attack** it's asked as they start it, by the game's own rule for guards (`before_attack`), and once: the game has no way to turn a
  fight that has begun. When the escort is dead they have to attack again, and are asked again.
- **The line is the game's** for both: *"caravan guard moves to protect trade wagon"*.
- **A spell on the whole room** hits everybody in it, as ever.

### Fights nobody sees

The game's monsters fight only where a player is. A raid that reaches the bridge with nobody there would stand
and stare at the squad. So each time a band would step, it and its enemies in an unwatched room fight the
rounds of that time instead (3 in 15 seconds), blow by blow, by the game's own hit rule.

When a player walks in, it carries on as an ordinary fight with whatever is left. The rounds are then
`round_tick`'s, as in the bulls' feud.

## 4. Restarts

A pack's rooms start empty: the monsters in them aren't saved. So after every long tick the library saves where
the event is: its stage, `ev.data`, and each band's room, kinds and hit points.

- **At a start** it clears away any of its monsters the database kept (those in the game's own rooms), puts the bands back and waits 4 long ticks before going on, so players can log in.
- **It's kept in `sm.saved_world()`,** not in tables. It's a few hundred bytes, and that way the pack works on
  SQLite too, and installs with no database step.
- **An event whose definition has changed** so its stage is gone ends as `'stopped'`.

## 5. Nobody on

- Events don't start with fewer than `players` in the game.
- If the last player leaves, a running event stops where it is and goes on when somebody is back. Its `limit`
  stands still too.

## 6. For the sysop

| Command | Does |
|---|---|
| `SYS EVENTS` | each event: running and in which stage, or when it's next due |
| `SYS EVENTS START goatpath_raid` | starts it now |
| `SYS EVENTS STAGE goatpath_raid bridge` | jumps to a stage, for testing |
| `SYS EVENTS STOP goatpath_raid` | ends it as `'stopped'` |
| `#debug event schedule` | the events, and hours:minutes until each next starts |
| `SYS EVENTS OFF goatpath_raid`, `ON` | no more until it's put on again, over restarts |

### For testing: `#debug spawn event`

For operators, through the `debugger` pack, so events can be tried without waiting for them:

| Command | Does |
|---|---|
| `#debug spawn event` | lists the events and their stages |
| `#debug spawn event goatpath_raid` | starts it now, whatever `when` says |
| `#debug spawn event goatpath_raid taken` | starts it in that stage |
| `#debug spawn event goatpath_raid fast` | bands walk a room every 3 seconds |
| `#debug spawn event goatpath_raid small` | as if the active monster list were too short |
| `#debug end event goatpath_raid` | ends it as `'stopped'`, and cleans up |

- **What it needs:** `#debug` only knows its own words today. The debugger gets `dbg.command(pack, { words = 'spawn event', usage = ..., run = fn })`, a
  small pull request, and `events` registers these with it.
- **A feed too,** `events.goatpath_raid`: groups sent out, fights and who's left, stages. `#debug on events` shows it live.

Each event's `when` is in its own pack's `[settings]`, so times change without touching code.

## 7. For other packs

The library fires pack events: `events:started`, `events:stage` and `events:finished`, each with the event's
name. The quest tracker could count "beat 3 raids" from the last one.

## 8. What can go wrong

- **A slow event.** Each event should run in a hook of its own, so that one stopped for running over its budget
  doesn't take the others with it. The engine switches a file off after 3 stops in a row, by the file that
  registered the hook. **To check first:** which file that is when a library registers a pack's function.
- **An event nobody can finish.** `limit` covers it.
- **Players who feed on it.** Rewards go by what someone did, through `ev:credit`, not by being there.
- **Too much noise.** Lines go to the people nearby. Zone-wide ones are for the start of something big and its end.

## 9. In what order

Each is a pull request that works by itself.

1. **silvermere-lua:** `long_tick` and its budget, measured in the engine, and the active monster list's size. The raid needs five
   more ([raid.md](../../../zones/old_trade_road/design/raid.md#10-what-the-engine-needs)).
2. **The debugger:** `dbg.command`.
3. **The library:** define, stages, `when`, `limit`, saving, `SYS EVENTS`, `#debug spawn event`. Tested with a small event that has no
   monsters.
4. **Bands:** routes, holding, unwatched fights, restarts.
5. **The raid,** after the goatpath's rooms.
6. **Credit and rewards.**
7. **The supply wagon,** after the camp's rooms.
8. **The book:** a tutorial on a small event, complete on the page and tested from it.

## 10. Questions

1. **How often:** a raid every 4 to 6 hours. *Is that right for your player numbers?*

## Later

- **Day and night:** a hook when the game's day turns, for events that belong to a time. There's none now.
- **The game's own channels** for announcements. Until then, lines go to each player.
- **Seasons and dates:** `when = { on = '12-24' }`.
- **A caravan** with cargo that players can invest in. That one does need tables.
