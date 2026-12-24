# high_fells: debug lines

The fells write to the [debugger](../../tools/debugger) under `high_fells`: `#debug on high_fells`.

| Feed | Line | Means |
|---|---|---|
| a boss's id, as `king_skarn` | `a fight begins` | it's been hurt: its tricks run from now until it's whole again or dead |

## The events

They're events of the [events](../../systems/events) pack, so their stages and bands are in its log, under the feeds `lifting`, `storm` and `flight`. What the lines mean is in
[its debug.md](../../systems/events/debug.md).

| Command | Does |
|---|---|
| `#debug spawn event lifting` | the cows stand up, and the reivers set out a minute and a half later |
| `#debug spawn event storm` | the note, and the storm a minute later |
| `#debug spawn event flight` | the birds stop, and it goes over a minute later (nothing does within three hours of Scathe's death) |
