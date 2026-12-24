# winter_march: debug lines

Feeds of the [debugger](../../tools/debugger): `#debug on winter_march.cold`, or `#debug on winter_march` for all of them.

| Feed | Line | Means |
|---|---|---|
| `pass` | `<player> was let in by the hand` | they stood there with a bare hand in the snow, and she knows them from now on |
| `cold` | `<player> is freezing, in <room>` | they've stood still out of doors, or been out in a storm, till it has begun to hurt |
| `cold` | `<player> lit <place>` and `a fire at <room>, for <n> seconds` | a fire-pit or a brazier |
| `boss` | `<boss>: a fight begins, with <n>` | the first round with somebody in the boss's room. It's forgotten, and begins again, when they're all gone or dead |
| `boss` | `<boss> calls <n> of <m>` | how many of its helpers there was room for |
| `boss` | `he calls them all; the field <answers or is silent>` | the Hollow King's last call. The field answers if anybody in the room has given the Marshal his letter |
| `story` | `<who> signs the sheet for <player>` | a name on the Relief's answer |
| `story` | `the Marshal has been answered by <player>` | with either letter |
| `story` | `<player> has finished the story` | and has the mark `winter_march:answer` |

## The events

Their lines are in the [events](../../systems/events/debug.md) pack's feeds: `events.march_ranks`, `events.march_storm` and `events.march_reckoning`.

| Command | Does |
|---|---|
| `#debug spawn event march_ranks` | five companies set out for home, and shut the pass if three get there |
| `#debug spawn event march_storm` | two minutes' lull, and then the storm |
| `#debug spawn event march_reckoning` | the bailiffs, at three places on the wall |
| `#debug end event <event>` | ends it, and the storm with it |
