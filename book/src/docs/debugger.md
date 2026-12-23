# The debugger: feeds, output and markers

The `debugger` pack lets you watch what packs are doing while you play. Packs write debug lines to named **feeds**. A character subscribes to the feeds they care about, and the lines are shown on screen, written to a file on the server, or both. When something odd happens, `#mark` drops a numbered marker into the output, so you can find that moment again later.

It needs silvermere-lua's pull requests #64-#67 (pack events, tagged tells, debug files and `sm.now`).

## Turning it on (sysop)

1. **Install the pack:**

   ```text
   silvermere scripts install jyurkiw/silvermere-modules:debugger
   ```

2. **Turn on server-side debug files**, if you want lines written to disk. In `silvermere.toml`:

   ```toml
   [scripts.debug]
   enabled = true    # sm.debug_write may write files; off by default
   file_kb = 1024    # most one file holds before it rolls over to .log.1
   ```

   The files go in `<data_dir>/logs/debug/`. Without this, on-screen output and markers still work, but `#debug mode file` and `#mark export` say that debug files are off.

3. **Restart the server.** `#debug` and `#mark` are commands for operators (the sysop or a game operator) only. For anyone else they're ordinary speech.

## Watching feeds: `#debug`

| Typed | Does |
|---|---|
| `#debug` | lists this character's subscriptions |
| `#debug list` | lists the packs that registered feeds, with what each feed shows, and the packs' own commands |
| `#debug on <pack> [level]` | subscribes to every feed of a pack |
| `#debug on <pack>.<feed> [level]` | subscribes to one feed |
| `#debug off <pack>[.<feed>]` | unsubscribes |
| `#debug off all` | unsubscribes from everything |
| `#debug mode [screen\|file\|both]` | shows or sets where the lines go |
| `#debug <command> ...` | runs a pack's own command, one of those in `#debug list` |

- **Levels:** `error`, `info` and `trace`, from quietest to loudest. A subscription at `info` gets `error` and `info` lines. `info` is the default.
- **Per character:** each character has their own subscriptions and mode, kept across logins. Run two characters at once to watch two feeds, or one feed from two rooms.
- **On screen,** a line looks like `[dbg] war_mage.spellstrike info: triggered on orc for 12`, in cyan. The `[dbg] ` prefix is exact, so a client trigger can hide these lines or log them apart. A line longer than the game's 79 columns is split at spaces, and every piece starts with `[dbg] `. Pieces after the first are indented two spaces.
- **In the file,** a character's lines go to `logs/debug/debugger--<name>.log`, each one starting with the UTC time.

## Markers: `#mark`

| Typed | Does |
|---|---|
| `#mark [text]` | sets the next marker |
| `#mark note <n> <text>` | adds a note to marker `n`, at any time |
| `#mark list` | shows the last 20 markers |
| `#mark export` | writes every marker and its notes to `logs/debug/debugger--<name>-markers.log` |

A marker line looks like this:

```text
[dbg] MARK 0042 2026-12-15T08:35:38Z King 1/2140 orc stuck in the doorway
```

It gives the marker number, the UTC time, the character, the map and room, and your text. It always goes to the screen, so a client capture has it. In `file` or `both` mode it goes into the character's debug file too. Markers are numbered across the whole server and kept with the world. Each export adds a `--- marker export` header and every marker, so the newest export is at the end of the file.

To find a moment later, search the log or capture for `MARK 0042`.

## Making a pack debug-enabled

List the debugger in your `pack.toml`, then register your feeds and log to them:

```toml
depends = ["debugger"]
```

```lua
local dbg = sm.require('packs.debugger.debugger')

dbg.register('war_mage', { feeds = {
  spellstrike = 'Spellstrike triggers and refusals',
  gear = 'gear the class may not use',
} })

sm.on('cast', function(p, target, spell, c)
  dbg.log('war_mage', 'spellstrike', 'info', '%s cast %d', p.name, spell)
  if dbg.wanted('war_mage', 'spellstrike') then
    dbg.log('war_mage', 'spellstrike', 'trace', 'cast table: %s', describe(c))
  end
end)
```

- **`dbg.register(pack, { feeds = { name = description } })`** at load. Use your pack's name. Feed names are lower-case letters, digits, `_` and `-`.
- **`dbg.log(pack, feed, level, format, ...)`** formats with `string.format`. It returns at once when nobody is subscribed, so leave your debug lines in. A bad format doesn't fail your hook: the line says what was wrong with it.
- **`dbg.wanted(pack, feed)`** is true when anyone is subscribed. Check it before building text that costs something, such as walking a table.
- **Choosing levels:** use `info` for decisions (what happened and why), `trace` for the numbers behind them, and `error` for what shouldn't happen.
- **`dbg.command(pack, { words, usage, help, run })`** gives `#debug` a command of your pack's own, for testing things without waiting for them:

  ```lua
  dbg.command('war', {
    words = 'spawn battle',                 -- typed as: #debug spawn battle ...
    usage = '[place]',                      -- shown after the words in #debug list
    help = 'starts a battle now',           -- and what it does
    run = function(p, args)                 -- p is the operator who typed it
      start_battle(args[1] or 'the ford')   -- args: the words after yours, as typed
      p:tell('A battle begins.')
    end,
  })
  ```

  Only operators can run it, as with the rest of `#debug`. `words` are lower-case, one or more. When two commands fit, the one with more words runs. `show`, `list`, `on`, `off` and `mode` are taken, and so are another pack's words: both are an error at load.
- **`dbg.word(pack, { word, usage, help, run })`** gives your pack a `#` word of its own, typed without `#debug`:

  ```lua
  dbg.word('feedback', {
    word = 'feedback',                      -- typed as: #feedback ...
    usage = '<text>',                       -- shown after the word in #debug list
    help = 'notes a problem in this room',  -- and what it does
    run = function(p, words, rest)          -- words: the words after it, as typed
      if rest == '' then return p:tell('#feedback <text>') end
      note(p, rest)                         -- rest: the same text as one string
    end,
  })
  ```

  Only operators can run it, and it's typed whole: `#feed` isn't `#feedback`. The word is lower-case letters, digits and `_`. `debug`, `mark` and another pack's word are an error at load. It needs debugger 0.3.0. The debugger can't see a word a pack takes with `sm.command`, such as room_command's `#room`, so don't reuse one of those.
- **`dbg.operator(p)`** is whether a player is an operator, the test the debugger's own commands use.
- **Document your lines** in a `debug.md` in your pack's folder: each feed, a sample of each line, and what every part of it means. See `classes/war_mage/debug.md`.

## The pieces underneath

The debugger is built on four engine features, documented in silvermere-lua's `docs/scripting.md`:

- **Pack events** (`sm.event`, `sm.on('pack:name')`, `sm.events`, `sm.listening`). Each line the debugger sends also fires `debugger:line` with the pack, feed, level and text, so another pack can listen in.
- **Tagged tells,** `p:tell(text, { tag = 'dbg' })`.
- **Debug files,** `sm.debug_write(name, line)`. Any pack can write `<pack>--<name>.log` files when `[scripts.debug]` is on.
- **The clock,** `sm.now()`.
