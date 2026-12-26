<!-- Written by reference/generate.rs from reference/source. Don't edit it here: see reference/README.md. -->

# Reference index

Full entries, for agents. Open the file named for the one you need. A name that isn't here has no full entry yet: look in `book/src/docs/api/` and `book/src/docs/hooks.md`, and check the code.

Each example is a pack's whole script. It runs in a small practice world ([`reference/practice/practice.lua`](https://github.com/jyurkiw/silvermere-modules/blob/main/reference/practice/practice.lua)): Ann stands in a yard, and north of it is a den that holds two monsters. In what she sees, `> north` is a line she types, and `[a round passes]` is a combat round going by. A test runs every example and compares every line, and makes every listed error happen.

## sm.room: [sm.room.md](sm.room.md)

- `sm.room.on`: Runs your function when somebody enters or leaves a room, each combat round there, or before a monster is made in it.
- `sm.room.spawn`: Makes a wild monster in a room: a kind you name, or one picked from a band.

## hooks: [hooks.md](hooks.md)

- `fighter`: Runs before each blow is rolled, and lets you change the numbers it's rolled from.

## commons.rooms: [commons.rooms.md](commons.rooms.md)

- `rooms.path`: Adds a row of rooms to a graph, one for each step, joined both ways.

## quest_tracker: [quest_tracker.md](quest_tracker.md)

- `quests.start`: Puts a player on one of your quests, so its kills start counting.
