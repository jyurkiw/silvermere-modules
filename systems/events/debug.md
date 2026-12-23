# events: debug lines

Every world event is a feed of its own in the [debugger](../../tools/debugger), under its own id:
`#debug on events.goatpath_raid`, or `#debug on events` for all of them.

| Line | Means |
|---|---|
| `started in stage <stage>` | it has begun; `, small` when the active monster list was too short for it (the server's log says by how much) |
| `stage <stage>, from <stage>` | it moved |
| `band <type> sent out: <n> of <m>` | how many of its monsters there was room for |
| `line of <n> bands <type> sent out, of <m>` | several bands, one behind the other, and how many of the bands there was any room for |
| `band <type> is joined by <n> of <m>` | more of them came into its room, as many as there was room for |
| `band <type> has arrived: <n> of them` | at the end of its route |
| `band <type> is dead, at step <n> of <m>` | the last of it fell, that far along its route |
| `due in <n> min` | a script or a sysop moved its clock |
| `finished: <how>, after <n> long ticks` | it's over: `won`, `lost`, `time` (its limit) or `stopped` (a sysop, or a fault) |
| `back after a restart, in stage <stage>` | the server stopped while it was going on; it waits 4 long ticks (2 minutes) and carries on |
| `stopped: it was in stage <stage>, which is gone` | an error: the event's definition changed while the server was down |

## Commands

| Command | Does |
|---|---|
| `#debug spawn event` | lists the events and their stages |
| `#debug spawn event <event> [stage] [fast] [small]` | starts it now, in that stage: `small` as if the monster list were too short, and `fast` for the event's own use |
| `#debug end event <event>` | ends it as `stopped` |
| `#debug event schedule` | each event's name, and hours:minutes until it next starts, the soonest first. `-` is one that won't start by itself |
| `#debug event due <event> <minutes>` | has it due in so many minutes, to see it start by itself |

A fault in an event's own function goes to the server's log, as any script's does, and the event goes on.
