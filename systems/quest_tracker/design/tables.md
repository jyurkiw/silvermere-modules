# Quest tracker: its tables

Status: **agreed** (2026-12-17). The pack tables of `quest_tracker`, the system pack that
tracks quests for other packs ([quests.md](../../quests/design/quests.md)). It's the first
real user of [pack tables](../../pack_tables/design/pack_tables.md), PostgreSQL first.

- [Who writes what](#who-writes-what)
- [The tables](#the-tables)
- [Keys](#keys)
- [The sync at start](#the-sync-at-start)
- [Removing a pack](#removing-a-pack)
- [What this asks of pack tables](#what-this-asks-of-pack-tables)
- [Decisions](#decisions)

## Who writes what

- **The tracker owns its tables.** Quest packs depend on it and call its Lua functions
  (`tracker.quest{...}`, `tracker.start(p, ...)`, ...); the tracker writes its own tables.
- **So quest packs need no write access.** `depends = [{ name = "quest_tracker" }]` is enough
  for the Lua API; `tables = "read"` only for a pack whose own SQL reads the tracker's tables
  (a view, say).
- A pack is still free to track its own quests in its own tables. The tracker is a tool, not
  a requirement.

## The tables

```sql
-- every pack that has registered a quest, numbered once
CREATE TABLE quest_tracker.packs (
  pack_id    INTEGER PRIMARY KEY,           -- given out by the tracker, never changed or reused
  pack_name  TEXT NOT NULL UNIQUE           -- the pack's name from its pack.toml
);

-- every quest: game data, kept in step with the packs' definitions at each start by a sync
CREATE TABLE quest_tracker.quests (
  pack_id            INTEGER NOT NULL REFERENCES quest_tracker.packs (pack_id),
  quest_key          VARCHAR(8) NOT NULL,   -- set by the pack: changing it is destructive
  quest_name         TEXT NOT NULL,         -- the long name
  quest_short_name   VARCHAR(27) NOT NULL,  -- for narrow UI
  quest_description  TEXT NOT NULL,         -- display-formatted
  quest_series       VARCHAR(24),           -- the series it belongs to, if any
  quest_step         INTEGER NOT NULL DEFAULT 0,  -- its order within the series
  general            JSONB,                 -- the pack's data about the quest, not per character
  ui_opt_out         BOOLEAN NOT NULL DEFAULT false,  -- left out of the tracker's display
  retired            BOOLEAN NOT NULL DEFAULT false,  -- its pack no longer defines it
  PRIMARY KEY (pack_id, quest_key)
);

-- a character's progress on a quest
CREATE TABLE quest_tracker.quest_character_data (
  pack_id       INTEGER NOT NULL,
  quest_key     VARCHAR(8) NOT NULL,
  character_id  BIGINT NOT NULL REFERENCES public.characters (id) ON DELETE CASCADE,
  complete      BOOLEAN NOT NULL DEFAULT false,  -- the character has finished the quest
  status_flags  BIGINT NOT NULL DEFAULT 0,  -- 64 true/false flags; the quest maps them
  status_json   JSONB,                      -- the quest's per-character data; `objectives` is the tracker's
  PRIMARY KEY (pack_id, quest_key, character_id),
  FOREIGN KEY (pack_id, quest_key) REFERENCES quest_tracker.quests (pack_id, quest_key)
    ON UPDATE CASCADE ON DELETE RESTRICT
);
```

Notes:

- **`characters.id`** changes only when a character is rerolled or force-rerolled, and both
  delete the old row (`characters.rs`, `delete`), so `ON DELETE CASCADE` clears a rerolled
  character's progress. It's the reference pack tables require into silvermere (silvermere-lua
  `docs/pack-tables.md#references-into-silvermere`).
- **`ON DELETE RESTRICT`** inside the tracker's own schema means a delete that would take
  progress with it fails instead of cascading quietly. The install check on references only
  covers keys into silvermere's tables.
- **`general`** is one document per quest, written from the quest's definition at each start,
  for whatever the pack wants. A quest that needs a lot of data is probably several steps.
- **`quest_series` and `quest_step`** order a series' quests. Entering a quest or series,
  and moving through it, is up to the pack that defines it.
- **`complete`** is set by the tracker's `finish`, so packs don't have to give up one of the
  64 flags to mean "done".
- **`status_json.objectives` is the tracker's**: each objective's count, by its id
  (`{"objectives": {"orcs": 4}}`). The rest of `status_json`, and every flag, is the pack's.
  The tracker's `set_data` refuses an `objectives` field and `data` leaves it out.
- **`ui_opt_out`** is a quest's `ui_tracking = { opt_out = true }`, written by the sync. An
  opted-out quest is left out of the tracker's display (the `quests` command, designed
  later). It still keeps its progress here, through the same API, and its pack shows it
  however it likes. **Proposed:** set per quest in its definition, not in the pack's
  `pack.toml`, since the tracker reads definitions, not other packs' manifests.
- **`JSONB` for both documents.** Scripts never query the database (rows load into memory
  and are written back behind), so neither read nor write speed is on a hot path; `JSONB`
  lets tools query inside the documents.
- **`status_flags`** is a Lua 5.4 integer: 64 bits, bitwise operators, the top bit the sign.
- **Lengths** are enforced by PostgreSQL only; the tracker checks `quest_key` (8) and
  `quest_short_name` (27) in Lua, for SQLite later.

## Keys

- **A quest is `(pack_id, quest_key)`.** `pack_id` never changes, as a character's ID never
  does; `quest_key` is the pack's own short name for the quest.
- **`quest_key`:** 1 to 8 characters, lower-case letters, digits and `_`, unique within its
  pack (`orchole1`, `athame`).
- **Changing a quest's key is destructive.** The old key retires and the new one starts with
  no progress, unless the definition says `renamed_from = "oldkey"`: the sync then updates
  the key in place and `ON UPDATE CASCADE` carries every progress row with it.
  **Not built yet:** a store only puts and deletes rows by key, and offline characters'
  progress isn't in memory to move, so `renamed_from` needs a store operation that changes a
  key in place (an `UPDATE`). Until then the tracker refuses `renamed_from` with a line
  saying so.
- **The docs and the tutorial say so explicitly**, in the quest tracker's book page and its
  skill.

## The sync at start

Quest packs define their quests in Lua at load. Once every pack has loaded, the tracker
compares those definitions with its tables:

| Found | Done |
|---|---|
| A pack not in `packs` | inserted, with the next `pack_id` |
| A quest not in `quests` | inserted |
| A quest already there | its names, description, series, step and `general` updated in place; `retired = false` |
| `renamed_from` naming a quest there | its `quest_key` updated (cascades to progress), then as above |
| A quest in `quests` no longer defined | **`retired = true`**, a warning logged; its progress kept |
| A pack that didn't load | its quests retired, as above; its `pack_id` kept |

Nothing is deleted by the sync, so a
pack set aside for a start, or broken for one, loses nothing.

## Removing a pack

- **Retired rows stay until a purge.** A pack that's uninstalled looks to the tracker like a
  pack that didn't load: its quests are retired, its progress and `pack_id` kept, so
  reinstalling it brings everything back.
- **A purge is deliberate:** `silvermere scripts remove <pack> --purge` (silvermere-lua, see
  below). For the tracker that deletes the removed pack's progress, its quests and its
  `packs` row, in that order (progress first, since its key restricts deletes).

## What this asks of pack tables

For silvermere-lua's phase 9:

1. **Stores with composite keys (T7).** `quests` is keyed by `(pack_id, quest_key)` and
   progress by `(pack_id, quest_key, character_id)`; T1's store declaration has one `key`
   column. It needs a list:

   ```toml
   [data.stores]
   packs = { key = "pack_id" }
   quests = { key = ["pack_id", "quest_key"] }
   quest_character_data = { key = ["pack_id", "quest_key"], load = "character", character = "character_id" }
   ```

   As built: a store is the table of its name, and a character-level store's character
   column isn't part of `key` (silvermere fills it in and adds it to the upsert's key).

2. **Character-level stores name their character column (T7/T9):** `character =
   "character_id"`, the column that ties a row to a character, so its rows load when that
   character enters.
3. **`JSONB` columns come to Lua as tables** and go back as `JSONB` (T7).
4. **`silvermere scripts remove --purge` (new):** removing a pack also drops its own schema and
   role, and lets packs that hold its rows (the tracker) delete them, through a hook such as
   `on_pack_purged(name)` run before the pack goes. Opt-in, since it's destructive; without
   it, removal keeps the data, as pack tables are designed.

## Decisions

Made in discussion (2026-12-17):

1. The tracker owns its tables; quest packs write through its Lua API and need no write grant.
2. `JSONB` for the per-character and general documents.
3. Quests are rebuilt from the packs' definitions at each start **by a sync**, never a
   delete-and-insert, since a delete would cascade into progress.
4. A quest is `(pack_id, quest_key)`: `pack_id` from a tracker `packs` table, never changed or
   reused; `quest_key` set by the pack, at most **8** characters, documented as destructive to
   change. No separate numeric `quest_id`.
5. Progress references the quest by that key, `ON UPDATE CASCADE ON DELETE RESTRICT`, and the
   character `ON DELETE CASCADE`.
6. **Retired rows stay until a purge**; the tracker never deletes on its own.
7. **One `general` document per quest**, a `JSONB` column on `quests`; no separate table.
8. **`quest_series VARCHAR(24)`** plus `quest_step` order a series; entry and advancement are
   the defining pack's.
9. **`complete`** on a character's progress row, default false, set when the quest is
   finished; the flags stay the pack's.
10. **Purging is `silvermere scripts remove --purge`.**
11. **Objective counts live in `status_json.objectives`**, kept by the tracker beside the
    pack's own data (2026-12-18).
12. **A quest may opt out of the tracker's display** (`ui_tracking = { opt_out = true }`,
    `ui_opt_out` on `quests`). Opted in, it plays by the tracker's rules and API; opted out, it
    may still keep its data here through `status_json`, and shows its own status
    (2026-12-18).
