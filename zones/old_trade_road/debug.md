# old_trade_road: debug lines

The zone writes with `sm.debug_write`, so its lines appear only when the sysop turns debugging on
(`[scripts.debug]` in silvermere's config), in `<data_dir>/logs/debug/old_trade_road--<name>.log`.

## `maze`

The corn maze's comings and goings, a few lines a server start:

| Line | Means |
|---|---|
| `start 7: maze 2 (next), seed 81372` | the server's 7th start laid out maze 2. In the brackets, where it came from: `first` (nothing stored, so the built-in seed), `now` (the same one as last time) or `next` (a new one, which had been waiting) |
| `growing the next maze from seed 5521` | a new maze is due, or a sysop asked for one |
| `maze 3 is waiting for the next start: seed 5521, 214 rooms` | it's grown and stored |
| `no maze from seed 5521 in 60 tries: the present one stays` | the generator gave up, which no seed tried so far has made it do |
| `maze 3 (next) not used: some of its rows are missing` | a stored maze that can't be laid out, and why. The server went down while it was being written, or someone changed the tables by hand |
| `the Bull is in the maze, at 7,12` | he was made there, column 7 and row 12 counted from the southwest corner |
| `the Bull is dead, back in 471 minutes` | somebody or something killed him |
| `the heart is open: the goblin war-shaman is there` | a player used an athame on the door: he's in the pit under it |

## The raid

The raid is an event of the [events](../../systems/events) pack, so its lines are in that pack's log, under the
feed `raid`: every stage, and every band sent out, arrived or dead. What they mean is in
[its debug.md](../../systems/events/debug.md).

| Command | Does |
|---|---|
| `#debug spawn event raid` | the raid from its start |
| `#debug spawn event raid fast` | the same, with every band walking a room every 3 seconds instead of 15 |
| `#debug spawn event raid taken` | begins with the sheriff and the mayor dead and six raiders in the bank |
| `#debug spawn event raid small` | one band of raiders at a time, as on a server with a short monster list |
| `#debug raid message` | the captain has the sheriff's message, so eight soldiers set out in half a minute. No runner needed |
| `#debug raid army` | in a taken city: the royal army marches in half a minute, not after an hour |
| `SYS EVENTS STAGE raid hunt` | breaks a raid that's going on, as the warchief's death does: the real guards come back |
| `#debug end event raid` | takes every monster of it away and puts the city back as it was |

## The camp's supplies

| Command | Does |
|---|---|
| `#debug supplies` | how well the royal army's camp is supplied, 0 to 5, and how many soldiers that puts on the bridge |
| `#debug supplies 5` | sets it. It still goes back a step towards 3 each day |

## The supply wagon

An event too, `supply_wagon`, with a feed of that name. A raid can go on beside it, and they fight if they meet.

| Command | Does |
|---|---|
| `#debug spawn event supply_wagon` | they shout for it at both ends, and 2 minutes later it leaves the Western Gate |
| `#debug spawn event supply_wagon road` | it leaves at once |
| `#debug spawn event supply_wagon fast` | it walks a room every 3 seconds, not every 30 |
| `#debug end event supply_wagon` | takes it away. Supplies stay as they were |

## The trade caravan

An event too, `trade_caravan`, with a feed of that name in the [events](../../systems/events/debug.md) pack's log. Besides every
event's own lines, it writes:

| Line | Means |
|---|---|
| `3 wagons load` | a caravan of three (or 4) stands in the yard at Fourways. The horns are heard five minutes later |
| `pack of 5 comes out at wagon 2, at 18/1174` | five of them, in the room with the second wagon: map 18, room 1174. One line for each wagon that's left, each time they come out. Fewer than its size when the room is full, and 0 when there was no room for any |
| `wagon burns at 18/1174, 2 things spilled` | a wagon was killed there, by anybody or anything. It burns for 30 minutes |
| `2 of 3 wagons are in the park, with 3 merchants` | everybody who's coming is there: wagons, and merchants who still have one |

| `wagon 2 has on board: 1169 752 47 1861 205` | what it left the yard with, as item numbers |
| `wagon 3 has a prize: Nightfall` | a whole caravan of four got there, and this time there's a prize. Players aren't told |
| `Ayla buys moonblade for 28 platinum` | something was sold in the park |

Its bands are `wagon`, one for each wagon with its people, and `pack`. `band wagon is joined by 2 of 2` is a wagon's guards, who
meet it in the street, and `band wagon has arrived` comes twice for each: at the Fountain, and in its own room of the park.

| Command | Does |
|---|---|
| `#debug spawn event trade_caravan` | a caravan loads in the yard at Fourways, and leaves in 10 minutes. Not in a raid |
| `#debug spawn event trade_caravan road` | it leaves at once |
| `#debug spawn event trade_caravan fast` | it walks a room every 3 seconds, not every 30 |
| `#debug spawn event trade_caravan small` | three wagons, and the fewest and smallest packs |
| `#debug caravan leave` | it has finished loading |
| `#debug caravan ambush` | packs come out at every wagon at the first one's next step |
| `#debug end event trade_caravan` | takes it away, with whatever came out at it. Wagons that burn go on burning |
