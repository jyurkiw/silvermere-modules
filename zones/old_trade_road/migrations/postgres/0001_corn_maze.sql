-- The corn maze (design/corn_maze.md, section 6). The pack writes these through its stores, and
-- the rooms' exits are read from them when the server starts.
--
-- No foreign keys: a maze's rows may be written in any order, and a maze is only used once its
-- `rooms` and `secrets` counts match the rows there.

-- the maze in play, and the next one while it waits for a restart
CREATE TABLE old_trade_road.maze (
  id        INTEGER PRIMARY KEY,
  state     VARCHAR(4) NOT NULL,       -- 'now' or 'next'
  seed      BIGINT NOT NULL,           -- grows the same maze again; the rows below are what's used
  grown_at  BIGINT NOT NULL,           -- Unix seconds
  heart     VARCHAR(2) NOT NULL,       -- the heart's section: SW, SE, NW or NE
  rooms     INTEGER NOT NULL,          -- how many rows of maze_rooms it has
  secrets   INTEGER NOT NULL           -- and of maze_secrets
);

-- a row for each room in use, but the lane's, which never change
CREATE TABLE old_trade_road.maze_rooms (
  maze     INTEGER NOT NULL,
  x        INTEGER NOT NULL,           -- from the southwest corner, east
  y        INTEGER NOT NULL,           -- and north
  section  VARCHAR(2) NOT NULL,
  kind     VARCHAR(6) NOT NULL,        -- main, branch, centre or heart
  exits    VARCHAR(7) NOT NULL,        -- its open ways inside the maze: n,s,e,w
  camp     INTEGER NOT NULL DEFAULT 0, -- 1: a goblin camp; 2: one with a warlock
  PRIMARY KEY (maze, x, y)
);

-- a row for each secret path: from section_a's room at x,y into section_b's beside it
CREATE TABLE old_trade_road.maze_secrets (
  maze       INTEGER NOT NULL,
  x          INTEGER NOT NULL,
  y          INTEGER NOT NULL,
  direction  VARCHAR(1) NOT NULL,      -- n or e
  section_a  VARCHAR(2) NOT NULL,
  section_b  VARCHAR(2) NOT NULL,
  PRIMARY KEY (maze, x, y, direction)
);

-- one row: the count of server starts, which says when a new maze is due
CREATE TABLE old_trade_road.maze_starts (
  id        INTEGER PRIMARY KEY,           -- always 1
  start_no  INTEGER NOT NULL,              -- the server's starts, all told
  present   INTEGER NOT NULL,              -- the starts the maze in play has had
  wanted    BOOLEAN NOT NULL DEFAULT false, -- a sysop asked for a new one, not grown yet
  held      INTEGER NOT NULL DEFAULT 0     -- the start a sysop called the next one off in
);
