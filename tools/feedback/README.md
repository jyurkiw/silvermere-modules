# feedback

Notes about the game, made while playing it. An operator types what's wrong where they stand, and it's kept in a table with the time, their character's name and the room:

```text
#feedback the exit west of here has no description
Noted as 12, for map 18, room 31.
```

It hooks in through the [debugger](../debugger), so it's for the people who have `#debug`: the sysop and game operators. To anyone else `#feedback` is no command, and what they typed is ordinary speech.

## Commands

| Typed | Does |
|---|---|
| `#feedback <text>` | notes the text, with the room you stand in |
| `#feedback` | says how it's used |
| `#debug feedback [page]` | shows what was noted, newest first, ten to a page |
| `#debug feedback here [page]` | the same, for the room you stand in |
| `#debug feedback done <id>` | marks one as dealt with. It stays in the list, with `(done)` |

- **Everything after `#feedback` is text.** `#feedback list` notes the word "list". Reading is under `#debug`, so no feedback can be taken for a command.
- **The text is kept as typed,** case, spaces and punctuation, except that spaces before and after it are dropped.
- **The most is 240 characters.** Longer text is refused with a message, never cut. The game itself takes lines of up to 254 characters, `#feedback` included, and drops the first 255 of a longer one before any script sees it, with no message: the rest is then taken as a line of its own, and likely said aloud. So if a very long note gets no `Noted as`, it wasn't kept.

## Installing

```bash
silvermere scripts install jyurkiw/silvermere-modules:tools/feedback --admin-url postgres://...
```

It brings the debugger, and needs 0.3.0 or later: on a server that has an older one, run `silvermere scripts update debugger` first. The first install makes the pack's table, so it needs `--admin-url`, or `--print-sql` for the SQL to run yourself, and `[scripts.tables] enabled = true` in `silvermere.toml`.

Pack tables are PostgreSQL only, as for every pack here that has them. On SQLite, or with pack tables off, the server refuses the pack at install or start and says why. If the script ever runs without its table, or a note can't be stored, it says the feedback was not saved and the server log says why.

## The table

`feedback.entries`, a row for each note:

| Column | Holds |
|---|---|
| `id` | counts up from 1 |
| `written_at` | when, in Unix seconds |
| `name` | the character's name |
| `map`, `room` | the room they stood in |
| `text` | what they typed |
| `done` | whether it's been dealt with |

The room's name isn't there, because scripts can't read it. For the game's own rooms the database has it. A room a pack makes isn't in `rooms`, so its name comes out empty:

```sql
SELECT e.id, to_timestamp(e.written_at) AS written, e.name, e.map, e.room,
       r.name AS room_name, e.text, e.done
FROM feedback.entries e
LEFT JOIN public.rooms r ON r.map = e.map AND r.room = e.room
ORDER BY e.id DESC;
```

Add `WHERE NOT e.done` for what's still open. Read it at any time, but change rows only while the server is down: it holds them in memory and wouldn't see the change.
