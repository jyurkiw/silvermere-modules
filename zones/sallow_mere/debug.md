# sallow_mere: debug lines

Feeds of the [debugger](../../tools/debugger): `#debug on sallow_mere.tide`, or `#debug on sallow_mere` for all of them.

| Feed | Line | Means |
|---|---|---|
| `tide` | `the water is <low or high>` | it has just turned. It's low for 24 minutes and high for 12, by the server's clock |
| `tide` | `<player> floated up from <room>` | they were in the streets when it rose |
| `tide` | `let down by <player>` | somebody turned the Town Hatch, and the 24 minutes began again |
| `boss` | `<boss>: a fight begins, with <n>` | the first round with somebody in the boss's room. It's forgotten, and begins again, when they're all gone or dead |
| `boss` | `<boss> calls <n> of <m>` | how many of its helpers there was room for |

## The events

Their lines are in the [events](../../systems/events/debug.md) pack's feeds: `events.mere_rise`, `events.sallow_bell` and `events.wet_run`.

| Command | Does |
|---|---|
| `#debug spawn event mere_rise` | the river comes over, till three hatches are up |
| `#debug spawn event sallow_bell` | the bell, and those who come up for the ferry |
| `#debug spawn event wet_run` | Dravitt's people land a cargo |
| `#debug end event <event>` | ends it, and puts the water and the safe rooms back |
