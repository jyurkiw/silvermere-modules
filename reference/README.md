# The full reference

Every function and hook a pack can use, written down once and generated twice:

- **For people:** `book/src/reference/`, a page an entry, part of [the book](https://jyurkiw.github.io/silvermere-modules/).
- **For agents:** `agent/`, a compact file an area. Start at [agent/INDEX.md](agent/INDEX.md).

Both say the same things. Only the layout and the order differ. Change `source/`, never the generated files.

This is a sample: five entries, to settle the format. The rest is still in `book/src/docs/`.

## Writing an entry

An entry is a block of `--:` comments in a file of `source/`, then Lua annotations (`---@param`, `---@return`) on an empty function. Editors with the Lua language server read the annotations as they are.

| Tag | What follows |
|---|---|
| `@entry` | The name: `sm.room.on`. Starts the entry. |
| `@area` | The agents' file it goes in, and its heading in the lists. |
| `@summary` | One sentence: what it does. |
| `@syntax` | How it's written, when that isn't the function line itself: a hook. |
| `@tier` | When it may be called, and at what tier it runs. |
| `@table Class Title` | The fields of a `---@class` in the file. Start the title with `Given:` when the game hands the table to the script. |
| `@returns` | What it returns, when `---@return` can't say it all. |
| `@about` | How it works, in Markdown. |
| `@mistake Title` | Something people really get wrong, and what to do instead. |
| `@error call` | A call that fails. The next line is the exact error. |
| `@example Title` | A `lua` block, the whole script of a pack. The first one is shown at the top of the page, so make it the commonest use. |
| `@transcript` | The example's own: what Ann types (`> north`), `[a round passes]`, and every line she sees. |
| `@note` | The example's own: one argument or line of it, explained. |
| `@see` | Other names, split by commas. |

`[[sm.room.spawn]]` in any text is a link to that entry, or plain code while it has none.

## Checking and generating

```sh
cargo test --test packs reference::                      # checks it all
REFERENCE_WRITE=1 cargo test --test packs reference::    # writes the generated files, then checks
```

The tests ([tests.rs](tests.rs)) make sure that:

- **every example runs** in the [practice world](practice/practice.lua) and shows exactly its transcript. When one doesn't, the failure prints what it did show;
- **every listed error** is the one the call really gives;
- **both versions have every fact** in the source;
- **the generated files** are up to date, and every page is in the book's `SUMMARY.md`.

A new entry's page has to be added to `SUMMARY.md` by hand.
