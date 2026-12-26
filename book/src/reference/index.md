<!-- Written by reference/generate.rs from reference/source. Don't edit it here: see reference/README.md. -->

# Full reference (sample)

One page a function or hook: every parameter, what it returns, what goes wrong, and examples that are run by the tests. These are the first 5. Everything else is still in the [function reference](../docs/api/index.md) and [Hooks](../docs/hooks.md).

Each example is a pack's whole script. It runs in a small practice world ([`reference/practice/practice.lua`](https://github.com/jyurkiw/silvermere-modules/blob/main/reference/practice/practice.lua)): Ann stands in a yard, and north of it is a den that holds two monsters. In what she sees, `> north` is a line she types, and `[a round passes]` is a combat round going by. A test runs every example and compares every line, and makes every listed error happen.

## sm.room

- [`sm.room.on`](sm-room-on.md): Runs your function when somebody enters or leaves a room, each combat round there, or before a monster is made in it.
- [`sm.room.spawn`](sm-room-spawn.md): Makes a wild monster in a room: a kind you name, or one picked from a band.

## hooks

- [`fighter`](fighter.md): Runs before each blow is rolled, and lets you change the numbers it's rolled from.

## commons.rooms

- [`rooms.path`](rooms-path.md): Adds a row of rooms to a graph, one for each step, joined both ways.

## quest_tracker

- [`quests.start`](quests-start.md): Puts a player on one of your quests, so its kills start counting.
