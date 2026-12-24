# west_wood: debug lines

Feeds of the [debugger](../../tools/debugger): `#debug on west_wood.boss`, or `#debug on west_wood` for all of them.

| Feed | Line | Means |
|---|---|---|
| `boss` | `<boss>: a fight begins, with <n>` | the first round with somebody in the boss's room. It's forgotten, and begins again, when they're all gone or dead |
| `boss` | `<boss> calls <n> of <m>` | how many of its helpers there was room for |
| `alder` | `<player> answered: <quiet, cut or asks>` | what they told her, which decides what they get and the mark |
| `rides` | `<player> left by the <way>, and went <way>` | the rides were moving, and turned them round, with their party |

## The events

Their lines are in the [events](../../systems/events/debug.md) pack's feeds: `events.rides_move`, `events.wolf_moon` and `events.green_night`.

| Command | Does |
|---|---|
| `#debug spawn event rides_move` | the rides go round, by one to three places |
| `#debug spawn event wolf_moon hunting` | without the three minutes of howling first |
| `#debug spawn event green_night` | the hearths, from the first wave |
| `#debug end event <event>` | ends it, and makes every place safe again that was |
