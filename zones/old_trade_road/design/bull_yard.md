# The fenced field: the Old Bull and the goblins

The goblins killed every cow on Olgam's farm. Then they tried for the old bull, and now he's
running them down. The field behind the farmhouse (12 by 8 rooms) is where it's happening, and
a player can walk in on it.

**Status: built** (`bull_yard.lua`, and its rooms in `areas/bull_yard.json`). It needs a silvermere-lua with `medium_tick`,
`m:attack(target, { wild = true })` and `m:walk(dir, { any_area = true })`. The numbers haven't
been tried by a real party yet.

## The Old Bull

- He spawns where he always did (cell 6,4), 15 minutes after he's killed.
- He's made for a party of 8 to work the pasture with him in it: his heaviest blow does 33, and good armour turns
  many of them. He pays 450 experience.
- Every medium tick (3 seconds) he has a 50% chance to take one step, in a random direction
  that stays in the field. The gate isn't one. He goes on with nobody near.
- A blow by him or at him makes him stand for two ticks, so he stays while he's fighting. Alone
  with goblins, with no player there, nobody fights and he wanders on: the game's monsters only
  fight where a player is.
- He attacks goblins first: one, until it's dead, then the next. With none left he attacks
  players. He doesn't follow anyone out of the room.
- His type is `Lair`, so the game doesn't wander him as well.

## The camps

Twelve, none beside another: 1,1 - 9,1 - 6,2 - 3,3 - 11,3 - 0,5 - 8,5 - 11,5 - 4,6 - 1,7 - 7,7 -
10,7. Each holds 2 to 4
goblins, three tribesmen to two huntsmen to one rustler on average.

| When | What spawns |
|---|---|
| a player walks in, the bull isn't there | the whole camp |
| a player walks in, the bull is there | each goblin with a 25% chance; those who ran stay away 3 minutes |
| the bull walks in, a player is there to see it | the camp fills to its 2 to 4, even just after a kill |
| the bull walks in, nobody is there | nothing |

A camp with a goblin still in it isn't filled when a player walks in, and a kill holds the next
camp back 3 minutes.

## The goblins

| | Tribesman | Huntsman | Rustler |
|---|---|---|---|
| Level | 3 | 4 | 5 |
| Hit points | 45 | 58 | 70 |
| Armour / resistance | 14 / 1 | 17 / 1 | 20 / 2 |
| Best attack | 2-9 | 3-11 | 4-12 |
| Experience a kill | 75 | 100 | 140 |

- With the bull in the room, each goblin picks him or one of the players each round, evenly.
- Huntsmen and rustlers stay in their camp. Tribesmen wander, as they do on the road.

## Who fights whom

Only the Old Bull and those three kinds are ever set on each other, and only in the bull's room.
A toad, a hexer or the young bull standing among them is left alone, and goblins never fight
goblins. A goblin the bull kills pays nothing, except to players who were fighting it.
