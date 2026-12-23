# World events (design)

Things that happen on their own: a raid, a supply wagon on the road, a night of bad omens. This is the
design of `events`, a system pack that zones build theirs on, as quests are built on `quest_tracker`.

**Status: draft,** nothing built. It's designed around two real events, so it holds only what they need:

| Event | What it needs | Designed in |
|---|---|---|
| **The goatpath raid** | bands of monsters on a route, fights with the army, an outcome | [goatpath.md](../../../zones/old_trade_road/design/goatpath.md) |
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
| move bands along their routes, one room a tick | a player walking in or dying (room hooks) |
| work out fights nobody is watching | |
| save the event's state | |

**One room every 30 seconds** is a good pace for a raid. A player who hears about it has time to get there.

## 2. An event

```lua
local events = sm.require('packs.events.events')

events.define{
  id = 'goatpath_raid', name = 'The goatpath raid',
  when = { every = { 240, 360 }, players = 1 },
  limit = 100,
  first = 'muster',
  stages = {
    muster = { ticks = 4, enter = beat_the_drums, leave = send_the_bands },
    march  = { tick = march },
    bridge = { tick = fight_for_the_bridge },
  },
  finish = function(ev, how) ... end,
}
```

- **`when`**: `every = { 240, 360 }` is minutes, drawn anew each time. `players = 1` waits until that many are
  in the game. Other ways to start: `chance = 5` (percent, each long tick), or neither, for one that only a
  sysop or another event starts.
- **`limit`**: the most long ticks it may last. Then it ends with `how = 'time'`. Every event needs one, so
  none can hang.
- **`stages`**: it's always in one. `enter` and `leave` run once and `tick` every long tick. `ticks` moves on to
  the next by itself.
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

## 3. Bands

A band is a few monsters that go somewhere together. Both events need them, so the library has them.

```lua
local band = ev:band{ id = 'first', monsters = { LEADER, TRIBESMAN, TRIBESMAN }, route = GOATPATH }
```

- **Each long tick** it takes one step along its route.
- **A fight holds it.** With a blow struck by it or at it since the last long tick, it stays.
- **One line for the band,** not one a monster: *"A band of raiders comes down the path from the north."*
- **The monsters are real and pinned,** so players can meet, follow or ambush them anywhere. The game keeps 300
  monsters awake, so a raid of 15 is no strain. The library refuses more than 40 for all events together.
- **They're of type `Lair`,** which the game never wanders, and walk with `any_area`. The Bull does the same.

### Fights nobody sees

The game's monsters fight only where a player is. A raid that reaches the bridge with nobody there would stand
and stare at the squad. So on the long tick, a band and its enemies in an unwatched room trade the damage they'd
do in the 6 rounds of 30 seconds, worked out from their attacks.

When a player walks in, it carries on as an ordinary fight with whatever is left. The rounds are then
`round_tick`'s, as in the bulls' feud.

## 4. Restarts

A pack's rooms start empty: the monsters in them aren't saved. So after every long tick the library saves where
the event is: its stage, `ev.data`, and each band's room, kinds and hit points.

- **At a start** it puts the bands back and waits 4 long ticks before going on, so players can log in.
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
| `SYS EVENTS OFF goatpath_raid`, `ON` | no more until it's put on again, over restarts |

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

1. **silvermere-lua:** `long_tick` and its budget, measured in the engine.
2. **The library:** define, stages, `when`, `limit`, saving, `SYS EVENTS`. Tested with a small event that has no
   monsters.
3. **Bands:** routes, holding, unwatched fights, restarts.
4. **The raid,** after the goatpath's rooms.
5. **Credit and rewards.**
6. **The supply wagon,** after the camp's rooms.
7. **The book:** a tutorial on a small event, complete on the page and tested from it.

## 10. Questions

1. **How often:** a raid every 4 to 6 hours. *Is that right for your player numbers?*

## Later

- **Day and night:** a hook when the game's day turns, for events that belong to a time. There's none now.
- **The game's own channels** for announcements. Until then, lines go to each player.
- **Seasons and dates:** `when = { on = '12-24' }`.
- **A caravan** with cargo that players can invest in. That one does need tables.
