# red_valley: debug lines

The pack writes none of its own. Its two events are events of the [events](../../systems/events) pack, so their lines are in that pack's log, under the feeds `fall` and `supper`: when each started, every stage, the bands sent out and how it ended ([its debug.md](../../systems/events/debug.md)).

| Command | Does |
|---|---|
| `#debug spawn event fall` | the hill groans now, and half a minute later the tunnel's shut |
| `#debug spawn event supper` | the bell rings now |
| `#debug spawn event supper fast` | the same, with everybody walking a room every 3 seconds |
| `#debug end event fall` | opens the tunnel again |
| `#debug end event supper` | takes the guests and the pickers away |
