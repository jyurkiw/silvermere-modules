# Quest tracker: its tables

Status: **draft** (2026-12-17). The pack tables of `quest_tracker`, the system pack that
tracks quests for other packs ([quests.md](../../quests/design/quests.md)). It's the first
real user of [pack tables](../../pack_tables/design/pack_tables.md), PostgreSQL first.

- [Who writes what](#who-writes-what)
- [The tables](#the-tables)
- [Keys](#keys)
- [The sync at start](#the-sync-at-start)
- [Removing a pack](#removing-a-pack)
- [What this asks of pack tables](#what-this-asks-of-pack-tables)
- [Open questions](#open-questions)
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

-- every quest: game data, rebuilt from the packs' definitions at each start by a sync
CREATE TABLE quest_tracker.quests (
  pack_id            INTEGER NOT NULL REFERENCES quest_tracker.packs (pack_id),
  quest_key          VARCHAR(8) NOT NULL,   -- set by the pack: changing it is destructive
  quest_name         TEXT NOT NULL,         -- the long name
  quest_short_name   VARCHAR(27) NOT NULL,  -- for narrow UI
  quest_description  TEXT NOT NULL,         -- display-formatted
  quest_step         INTEGER NOT NULL DEFAULT 0,  -- order within a multi-step quest
  retired            BOOLEAN NOT NULL DEFAULT false,  -- its pack no longer defines it
  PRIMARY KEY (pack_id, quest_key)
);

-- a character's progress on a quest
CREATE TABLE quest_tracker.quest_character_data (
  pack_id       INTEGER NOT NULL,
  quest_key     VARCHAR(8) NOT NULL,
  character_id  BIGINT NOT NULL REFERENCES public.characters (id) ON DELETE CASCADE,
  status_flags  BIGINT NOT NULL DEFAULT 0,  -- 64 true/false flags; the quest maps them
  status_json   JSONB,                      -- the quest's own per-character data
  PRIMARY KEY (pack_id, quest_key, character_id),
  FOREIGN KEY (pack_id, quest_key) REFERENCES quest_tracker.quests (pack_id, quest_key)
    ON UPDATE CASCADE ON DELETE RESTRICT
);

-- data about a quest that isn't per character; rebuilt with the quests
CREATE TABLE quest_tracker.quest_general_data (
  pack_id    INTEGER NOT NULL,
  quest_key  VARCHAR(8) NOT NULL,
  data       JSONB NOT NULL,
  FOREIGN KEY (pack_id, quest_key) REFERENCES quest_tracker.quests (pack_id, quest_key)
    ON UPDATE CASCADE ON DELETE RESTRICT
  -- its key depends on open question 1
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
- **The docs and the tutorial say so explicitly**, in the quest tracker's book page and its
  skill.

## The sync at start

Quest packs define their quests in Lua at load. Once every pack has loaded, the tracker
compares those definitions with its tables:

| Found | Done |
|---|---|
| A pack not in `packs` | inserted, with the next `pack_id` |
| A quest not in `quests` | inserted |
| A quest already there | its names, description and step updated in place; `retired = false` |
| `renamed_from` naming a quest there | its `quest_key` updated (cascades to progress), then as above |
| A quest in `quests` no longer defined | **`retired = true`**, a warning logged; its progress kept |
| A pack that didn't load | its quests retired, as above; its `pack_id` kept |

`quest_general_data` is rebuilt for each defined quest. Nothing is deleted by the sync, so a
pack set aside for a start, or broken for one, loses nothing.

## Removing a pack

- **Retired rows stay until a purge.** A pack that's uninstalled looks to the tracker like a
  pack that didn't load: its quests are retired, its progress and `pack_id` kept, so
  reinstalling it brings everything back.
- **A purge is deliberate:** a tracker command (name to settle) deletes a retired pack's
  quests, general data and progress, and its `packs` row; or `silvermere scripts remove
  --purge` (silvermere-lua, see below) does it as part of removing the pack.

## What this asks of pack tables

For silvermere-lua's phase 9:

1. **Stores with composite keys (T7).** `quests` is keyed by `(pack_id, quest_key)` and
   progress by `(pack_id, quest_key, character_id)`; T1's store declaration has one `key`
   column. It needs a list:

   ```toml
   [data.stores]
   packs    = { key = ["pack_id"] }
   quests   = { key = ["pack_id", "quest_key"] }
   general  = { key = [...] }                      # open question 1
   progress = { key = ["pack_id", "quest_key", "character_id"], load = "character", character = "character_id" }
   ```

2. **Character-level stores name their character column (T7/T9):** `character =
   "character_id"`, the column that ties a row to a character, so its rows load when that
   character enters.
3. **`JSONB` columns come to Lua as tables** and go back as `JSONB` (T7).
4. **`silvermere scripts remove --purge` (new):** removing a pack also drops its own schema and
   role, and lets packs that hold its rows (the tracker) delete them. Opt-in, since it's
   destructive; without it, removal keeps the data, as pack tables are designed.

## Open questions

1. **`quest_general_data`:** one document per quest (then a `general JSONB` column on
   `quests`, and no table) or several (then a key: a sequence, or a name per document)?
2. **Series:** each step is its own quest, ordered by `quest_step`; what ties the steps of one
   series together (Captain Janus's legs)? A `series_key` column, or the steps sharing a key
   prefix?
3. **The purge command's name and where it lives:** the tracker's own (`QUESTS PURGE` for a
   sysop?), `scripts remove --purge`, or both.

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
