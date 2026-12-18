-- The quest tracker's tables (design/tables.md). The tracker writes them through its stores;
-- quest packs only call its Lua API.

-- every pack that has registered a quest, numbered once
CREATE TABLE quest_tracker.packs (
  pack_id    INTEGER PRIMARY KEY,           -- given out by the tracker, never changed or reused
  pack_name  TEXT NOT NULL UNIQUE           -- the pack's name from its pack.toml
);

-- every quest: game data, kept in step with the packs' definitions by the tracker's sync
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
