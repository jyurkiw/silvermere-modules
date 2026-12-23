-- What #feedback notes, a row each. The pack writes it through its store.
CREATE TABLE feedback.entries (
  id          INTEGER PRIMARY KEY,            -- counts up from 1, given out by the pack
  written_at  BIGINT NOT NULL,                -- Unix seconds
  name        TEXT NOT NULL,                  -- the character's name
  map         INTEGER NOT NULL,               -- the room they stood in
  room        INTEGER NOT NULL,
  text        TEXT NOT NULL,                  -- as typed
  done        BOOLEAN NOT NULL DEFAULT false  -- dealt with
);
