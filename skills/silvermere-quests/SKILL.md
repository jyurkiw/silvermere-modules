---
name: silvermere-quests
description: Make a quest pack for silvermere-modules with the quest_tracker system pack — defining quests and kill objectives, starting, checking and finishing them from a giver's talk, kill credit, a pack's own per-character quest data, and testing it. Use when writing or changing any quest, a quest giver, or a hand-in. Never change systems/quest_tracker itself from a quest pack.
---

# Making a quest pack

Read first: `book/src/tutorials/quests.md`. The tracker's API is the top of
`systems/quest_tracker/tracker.lua`; its tables are `systems/quest_tracker/design/tables.md`.

## Use

- `depends = [{ name = "quest_tracker" }]` in your `pack.toml`. No `[data]` section.
- `local quests = sm.require('packs.quest_tracker.tracker').for_pack('<your pack name>')`,
  the name exactly as your `pack.toml` has it.
- `quests.define{ key, name, description, objectives, ... }` at the file's top level, never
  in a hook.
- `quests.start(p, key)`, `state`, `done`, `progress(p, key, id)`, `finish` from talk and hooks.
- `credit = function(m, killer, pet) return { ... } end` for kill credit other than the killer.
- `quests.flags` / `set_flags` and `quests.data` / `set_data` for your own per-character notes.
- **Rewards:** `p:give(item)` or `p:give{ gold = n, silver = n, copper = n }` (what the purse
  can't carry goes on the floor), `p:add_exp(n)`, and stock clauses on a talk line.
- **Hand-ins:** `p:take(item, n)` takes up to `n` and says how many it took: Janus's "turn in
  emblems" (`zones/old_trade_road/janus_emblems.lua`) takes them all and pays once.
- **A group's members:** `p:group()` (the leader first), for credit or rewards shared by a
  party.
- **Drops for a quest:** a `monster_loot` hook with `m:drop`, checking `m.map` and, for one
  room's monsters only, `m.spawn_room` (Janus's emblems drop only from the orc hole's own
  spawns, not the slum monsters it borrows).

## Never

- **Never change a quest's `key`** after it ships: progress on the old key stops counting.
  `renamed_from` isn't supported yet.
- **Never edit `systems/quest_tracker`** (or `commons`, or silvermere-lua) from a quest pack.
  If the tracker lacks something, stop and say so: it's support work.
- **Never use `objectives`** as a field of `set_data`'s table: it's the tracker's.
- **Never use `sm.store('quests')`** or the tracker's other stores: they're the tracker's
  own. Call its API.
- **Never count kills yourself** for a tracked quest (`monster_loot` plus your own counter):
  that's what objectives are for.

## Rules the tracker enforces at load

- `key`: 1-8 of `a-z`, `0-9`, `_`; unique in your pack.
- `name` and `description` are required; `short_name` at most 27 characters (give one when
  `name` is longer).
- Objective `id`: 1-24 of `a-z`, `0-9`, `_`; `text` required. `kind = 'kill'` needs
  `count >= 1` (and optional `monsters`, `where`); `kind = 'kill_named'` needs `monster`.
- `series` at most 24 characters; `step` a whole number, 0 or more.

## Opting out of the display

`ui_tracking = { opt_out = true }` keeps a quest out of the tracker's display (the `QUESTS` command). The tracker still keeps its progress; the pack shows it itself.

## Testing

Copy `systems/quest_tracker/tests/tracker.rs`: `pack_stores::install` the tracker's stores
from its `pack.toml` and migration, load the tracker's files before yours, and call
`w.pack_stores.load_character(account, Vec::new())` for each test player before using a
character's quests. Check the lines a player sees (`Orcs slain at the orc hole: 4/10`) and
`state`/`done` after kills. See `skills/silvermere-pack-testing`.
