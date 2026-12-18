# Quest support: an API for quest packs

Status: **draft** (2026-12-17). What packs need to make quests, and what's built for them,
kept apart from the quests themselves. Quest packs (the warmage camp's, Old Forde's) are
designed with their zones and only use what this doc provides. Refreshes the "Quests" section
of silvermere-lua's
[lua-integration-plan.md](https://github.com/jyurkiw/silvermere-lua/blob/main/design/lua-integration-plan.md#quests)
(2026-12-02) against what's built since.

- [Summary](#summary)
- [Two kinds of work](#two-kinds-of-work)
- [How MajorMUD quests work](#how-majormud-quests-work)
- [What's built](#whats-built)
- [The quest tracker pack](#the-quest-tracker-pack)
- [commons.quests: the classic quest](#commonsquests-the-classic-quest)
- [Trainers in a pack](#trainers-in-a-pack)
- [Gating what a quest unlocks](#gating-what-a-quest-unlocks)
- [Where pack tables come in](#where-pack-tables-come-in)
- [Engine issues](#engine-issues)
- [Order of work](#order-of-work)
- [Open questions](#open-questions)
- [Decisions](#decisions)

## Summary

- **An API, not a quest engine.** Packs make quests and do the heavy lifting; common work
  goes into `commons` and one system pack.
- **The classic MajorMUD quest works today** with stock text-block clauses: talk to a
  giver, gather, come back, hand in, get a reward.
- **The modern quest tracks progress** (kills of a kind, a named monster) instead of a heap
  of low-drop items. That's a new system pack, **`quest_tracker`**, that quest packs depend on.
- **Pack trainers** need one engine change, `sm.define.trainer`. Without it, pack classes
  can't reach level 11 at all.
- **Progress lives in `sm.saved`** behind the tracker's own interface, and moves to a pack
  tables store when [pack tables](../../pack_tables/design/pack_tables.md) land. Quest packs
  don't change when it does.

## Two kinds of work

| Support work (this doc) | Pack work (elsewhere) |
|---|---|
| Engine issues (E5, E6) | Captain Janus's quest series ([warmage_camp.md](../../../zones/old_trade_road/design/warmage_camp.md#10-quests)) |
| `commons.quests` helpers | Old Forde's athame quest (same doc) |
| The `quest_tracker` system pack | Later quests |
| Pack tables, when they land | |

A quest pack never reaches past the support work: if it needs something the support work
doesn't give, that's a support change first.

**Why the split matters:** support work (the engine, `commons`, system packs) is done with
the strongest model and reviewed closely. Pack work is meant to be done by cheaper models.
So no support piece is finished until a pack author can use it from the docs alone:

- **a book page** with a worked example;
- **a skill** (`skills/`) that says which calls to use and which never to touch;
- **errors that say what to do**, at load time, when a pack misuses it;
- **tests** a pack can copy, running on `mock_sm`.

A pack PR that changes `commons`, a system pack or the engine is out of bounds for pack work.
**Cheaper models never touch silvermere-lua at all**, for any reason: engine issues are
filed for support work to pick up.

## How MajorMUD quests work

- **The giver tells you what to do.** You `ASK` or `GREET` an NPC, and its answers send you
  off.
- **You do it,** usually killing monsters or one monster, and gathering items they drop.
  MajorMUD never tracked progress anywhere but your inventory.
- **You hand in.** Back at the giver, a dialogue keyword checks your inventory, takes the
  items and gives the reward: an item, money, experience, or an ability (the meditation
  quest).
- **The problem it leaves:** progress is items, and items are drops, so a quest is a heap
  of low-drop-chance items ("why don't any of these boars have livers?").

## What's built

| Need | How, today |
|---|---|
| Talk | `build_monster`'s `greeting` and `answers` (ASK matches a keyword anywhere in the question) |
| Check, take and give items | stock clauses on a talk line: `checkitem`, `takeitem`, `giveitem` |
| Experience, abilities, spells | stock clauses: `addexp`, `giveability` / `addability`, `checkability`, `learnspell` |
| Move a player | stock `teleport`, or `sm.room.move` |
| Logic | a `lua` clause on the same line, calling `sm.clause` |
| Per-character state | `sm.saved(p)`; world state `sm.saved_world()` |
| Kills | `sm.on('monster_loot', fn(m, killer))` |
| Rewards from Lua | `p:give(item)`, `p:carries()` |
| Rooms | `sm.room.on('before_enter' ...)` and the other room hooks; every stock exit type |
| New commands | `sm.command` |

**What's missing:** taking an item or money, or adding experience, from Lua (only through
stock clauses on the same line); a player's group, from Lua; hooks for a level gained and a
death; a shared quest log. **Kill tracking only sort of works:** a pack can count with
`monster_loot` and `sm.saved` (the integration plan's kobold example), but every quest pack
would build its own counter, its own messages and its own way to show progress.

## The quest tracker pack

A system pack, `systems/quest_tracker`, that defines and enables tracking. MMO style: a
quest has objectives, the player sees progress as it happens, and a command lists what
they're on.

```lua
local tracker = sm.require('packs.quest_tracker.tracker')

tracker.quest{
  id = 'janus_orc_hole',                       -- the pack's own name, qualified by the pack
  name = 'The orc hole',
  giver = 'Captain Janus',
  objectives = {
    { id = 'orcs', kind = 'kill', count = 10,
      where = { map = M.MAP, room = M.ORC_HOLE },       -- optional: kills here only
      monsters = M.ORC_HOLE_MONSTERS,                    -- optional: these kinds only
      text = 'Orcs slain at the orc hole' },
  },
}

tracker.start(p, 'janus_orc_hole')     -- from the giver's lua clause
tracker.done(p, 'janus_orc_hole')      -- every objective met?
tracker.finish(p, 'janus_orc_hole')    -- marks it finished; the pack gives the reward
```

- **Objectives** (first set): `kill` (N of some kinds, optionally in a place), `kill_named`
  (one monster number), `carry` (an item, checked when asked), `visit` (a room). Quest packs
  register them; the tracker counts and reports.
- **Progress shown as it happens:** "Orcs slain at the orc hole: 4/10", then "...: done",
  through `p:tell`.
- **`QUESTS`** lists the character's active quests and each objective's progress, and
  `QUESTS DONE` the finished ones.
- **Credit is the pack's call.** The tracker gives a quest's `credit(m, killer)` function the
  monster and the killer (and, with E6, the killer's group in the room), and counts for the
  players it returns. The default is the killer alone.
- **Rewards are the pack's.** `finish` only records the quest as finished. The pack's
  hand-in line gives the reward with stock clauses or `p:give`.
- **Storage:** the tracker's own pack tables from the start, designed in
  [quest_tracker/design/tables.md](../../quest_tracker/design/tables.md). Quest packs only
  call the tracker.
- **As built:** a pack calls through `tracker.for_pack('<pack>').define{ key = ... }` (a
  quest's key is 1-8 characters, per tables.md), not `tracker.quest{ id = ... }` as sketched
  above. The book's [quest tutorial](../../../book/src/tutorials/quests.md) has the API.
- **Repeatable quests and resets** (`repeat = true`, or a reset after so many hours): in the
  first version or later, see [open questions](#open-questions).

## commons.quests: the classic quest

Helpers in `commons` for the hand-in shape, so a pack doesn't hand-write clause lines:

```lua
local quests = sm.require('packs.commons.commons').quests

-- an answer that checks and takes the items, then gives the reward, or says what's missing
answers.livers = quests.hand_in{
  take = { { BOAR_LIVER, 3 } },
  give = { item = HUNTING_KNIFE, exp = 500 },
  done = '"Three livers. Here, take this."',
  short = '"Three livers, I said. Come back when you have them."',
}
```

- It writes the talk line with stock `checkitem` / `takeitem` / `giveitem` / `addexp` (and
  `giveability` for ability rewards), so the stock engine does the work.
- With the tracker, an objective can stand in for an item (`needs = { tracker = 'janus_orc_hole' }`).
- Exactly which helpers go in is settled when the first two quests are built.

## Trainers in a pack

**How stock trains** (from the world data):

| Trainer | Levels | Class |
|---|---|---|
| A class's Training Room (shops 14-31) | 1-10 | that class |
| Training Room (38) | 1-10 | every class (`trainclass` 0) |
| A class's Super trainer (49-63), in its tomb under the graveyard | **11 only** | that class |
| High Level Trainer (64) | 12-20 | every class |
| Titan Trainer (74, the aged titan) | 21-50 | every class |
| Rhudaur, Dwarven, Etheral, Hydra, Amazon... | various | every class |

A trainer is a shop of the Training type with `trainclass`, `minlevel`, `maxlevel` and
`markup`, and TRAIN refuses a class it doesn't teach and a level outside its range
(`progression/train.rs`).

**The gap:** level 11 is only ever a class's own Super trainer. A pack class (the Armsman,
the War Mage...) trains 1-10 at the universal Training Room and 12 and up at the universal
trainers, but **no trainer anywhere trains it to 11**. And `sm.define.shop` takes only
`like`, `name` and `items`, so a pack can copy a trainer but not set its class or levels.

**The fix, E5:** `sm.define.trainer`.

```lua
sm.define.trainer{
  id = 'armsman_super', name = 'Super Armsman Trainer',
  trainclass = sm.id.class('armsman'),   -- or omitted: every class
  minlevel = 11, maxlevel = 11, markup = 500,
  refuse = function(p) ... end,          -- optional: see Gating
}
sm.define.room{ ..., trainer = sm.id.trainer('armsman_super') }
```

- The engine makes it the Training shop stock expects, so TRAIN, the fee and the level
  checks all work unchanged.
- A room takes it as it takes a shop (`trainer =` on `sm.define.room` and on `commons.rooms`
  specs).
- Numbered from the lock like shops.

## Gating what a quest unlocks

Three ways, the pack's choice:

1. **The stock way: an ability and an exit.** The hand-in gives a hidden ability
   (`giveability`), and the way in is an **Ability exit** (type 23) that lets only those
   with it through. Stock has Class (13), Level (15) and Alignment (20) exits the same way.
   Works today: `sm.define.room` takes every exit type.
2. **A room hook:** `before_enter` checks `sm.saved(p)` or the tracker and refuses. Works
   today.
3. **TRAIN refuses:** the trainer's room is open, and TRAIN answers "You haven't progressed
   far enough to use this trainer." Stock's own too-low refusal works this way off the
   level range (the aged titan's trainer, 21-50). For a quest, the trainer's `refuse`
   function (part of E5) returns a line to refuse with.

## Where pack tables come in

Confirmed (2026-12-17):

- a quest log you can query (every quest, every character);
- progress shared across a group or the world;
- tools showing quests;
- not losing progress shape when a pack's quests change.

Kill counts themselves don't need pack tables: the tracker starts on `sm.saved` and moves to
a store behind the same interface.

## Engine issues

Filed on silvermere-lua, numbered after the roadmap's E1 to E4:

- **E5. `sm.define.trainer`** ([silvermere-lua#93](https://github.com/jyurkiw/silvermere-lua/issues/93)), as [above](#trainers-in-a-pack): a training shop with its
  class, levels and markup, given to a room with `trainer =`, and an optional `refuse`
  function TRAIN asks first.
- **E6. A player's group from Lua** ([silvermere-lua#94](https://github.com/jyurkiw/silvermere-lua/issues/94)): `p:group()` (the members, leader first) and whether
  each is in the room, so a quest's credit can include the group.

## Order of work

Support work only; the quests are in their own designs. Each step ships with its book page, its skill section and copyable tests ([Two kinds of work](#two-kinds-of-work)), or it isn't done.

1. **The tracker pack:** objectives `kill` and `kill_named`, progress lines, `QUESTS`,
   `sm.saved` storage, `mock_sm` tests. Credit: the killer alone until E6.
2. **`commons.quests.hand_in`.**
3. **E5** (silvermere-lua), then `trainer =` in `commons.rooms`.
4. **E6** (silvermere-lua), then group credit in the tracker.
5. **`carry` and `visit` objectives.**
6. **The tracker's store**, when pack tables have stores.

## Open questions

1. **Repeatable quests:** in the tracker's first version, or later?
2. **`QUESTS` and abandoning:** may a player drop a quest (`QUESTS DROP <name>`)?
3. **Hidden quests:** may a pack start a quest without listing it until a step is met?

## Decisions

Made in discussion (2026-12-17):

1. **The quest system is an API for packs**, not a quest engine. Packs do the heavy lifting;
   common work goes into `commons`.
2. **Support work and pack work are kept apart.** Quest packs use only what support provides.
3. **A system pack tracks objectives** (`quest_tracker`), MMO style, and quest packs depend
   on it.
4. **Kill credit is up to each pack.**
5. **The tracker stores in `sm.saved` behind one interface**, and moves to pack tables when
   they land; quest packs don't change.
6. **Pack trainers come through `sm.define.trainer`**, given to rooms.
7. **A quest trainer may be gated** by the room (an exit or `before_enter`) or by TRAIN
   refusing with a "not progressed far enough" line.
