# royal_city: debug lines

The city writes to the [debugger](../../tools/debugger) under `royal_city`: `#debug on royal_city`.

| Feed | Line | Means |
|---|---|---|
| `gate` | `the wicket is open for <player>` | they posted the letters, or knocked and were known: anybody can walk in for a minute |
| `bells` | `pull <n>, by <player>` | the nth good pull on the tenor, of the six that ring the bells down |
| a boss's id, as `hob_strake` | `a fight begins` | it's been hurt: its tricks run from now until it's whole again or dead |

## The events

They're events of the [events](../../systems/events) pack, so their stages and bands are in its log, under the feeds
`highcrown_riot` and `highcrown_bells`. What the lines mean is in [its debug.md](../../systems/events/debug.md).

| Command | Does |
|---|---|
| `#debug spawn event highcrown_riot` | the bread riot, from its start |
| `#debug spawn event highcrown_riot looted` | too late: the Bread Hall is shut for an hour |
| `#debug spawn event highcrown_bells` | the bells ring, and the first file sets out in half a minute |
