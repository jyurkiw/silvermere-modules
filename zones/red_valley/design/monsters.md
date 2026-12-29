# The Red Valley: the monsters

The ordinary ones are in [`red_valley_monsters`](../../../monsters/red_valley_monsters), a pack of their own. The bosses, the people and who comes with an event are in the zone's `monsters/`.

What each is for, and what the engine measured with [tools/balance](../../../tools/balance). The ranges they were made to are in [numbers.md](../../../design/realm/numbers.md).

**How to read the tables.** W is a warrior and M a mage, alone, in shop gear, with the level after it. A cell is: fights won, the share of the hit points a won fight took, and experience an hour of fighting and resting. 8 to 12 fights each, so ten points either way
mean nothing. The heroes never run, drink or step out to rest, and in a boss's room they never type a word.
`x2` and `x3` are lairs: a pair is the usual one, and a three is the back room.

## What came out of it

- **Warriors** hunt singles and pairs at every level of a sub-zone's band, and threes at the top of it.
- **Mages** hunt singles. At level 10 a pair beats a mage far more often than not (gnawers are the kindest: 58% won), and a three always does. That's the stock game's way with mages below 20, and numbers.md leaves it so. A mage's way through is the rooms where things wander alone, which are the most of
  them, or company.
- **Over the mark:** at level 10 a warrior makes 13,800 an hour from pairs of gnawers and 15,200 from slumps, and numbers.md allows 13,200. It's under what's allowed from 11 on. A mage of 13 or 14 who beats single things of the manor makes up to a half more
  than allowed (hedge hounds, singers), but loses half of those fights.
- **The elites and the wasp queen** look like far too much an hour (a tusker, 39,000 for a warrior of 13). There's one of each, 10 to 20 minutes apart, so what they come to is 5,000 to 11,000 an hour.
- **Badly out for a mage:** Old Tusker and the wasp queen (hardly ever won before 13), fired claymen, the under-butler, and Harl's champion. They're for a warrior, or two.
- **Claymen** were measured without the wet slip one in four leaves. With it, one fight in eight was lost by a hero who had sat down to rest. Don't sit down.

## The Diggings, 10-12

| | Pays | Hit points | AC | MR | |
|---|---|---|---|---|---|
| **prop gnawer** | 250 | 88 | 34 | 40 | eats pit props. The first thing met |
| **slip hound** | 310 | 92 | 34 | 40 | a farm dog, gone wild on the slip. Follows |
| **mudcreeper** | 370 | 112 | 38 | 45 | a wall of clay that's hungry |
| **claim jumper** | 410 | 108 | 38 | 45 | digs for the wagons at night |
| **toothless gnawer** | 680 | 165 | 36 | 45 | elite, under the nursery cart |

| | W 10 | W 11 | W 12 | M 10 | M 11 | M 12 |
|---|---|---|---|---|---|---|
| **prop gnawer** | 100%, 4, 15.2k | 100%, 2, 16.1k | 100%, 2, 15.5k | 100%, 34, 6.0k | 100%, 29, 5.6k | 100%, 26, 7.3k |
| prop gnawer x2 | 100%, 11, 13.8k | 100%, 13, 14.6k | 100%, 3, 16.7k | 58%, 70, 6.4k | 66%, 71, 6.2k | 66%, 56, 7.1k |
| prop gnawer x3 | 100%, 25, 12.8k | 100%, 22, 13.0k | 100%, 14, 14.7k | 0% | 0% | 0% |
| **slip hound** | 100%, 5, 17.5k | 100%, 11, 12.2k | 100%, 5, 16.0k | 83%, 38, 6.7k | 100%, 49, 5.5k | 91%, 35, 7.1k |
| slip hound x2 | 100%, 33, 9.7k | 100%, 32, 9.3k | 100%, 16, 14.1k | 8%, 51, 8.4k | 16%, 80, 7.2k | 41%, 75, 7.3k |
| slip hound x3 | 75%, 58, 9.3k | 75%, 54, 9.1k | 100%, 42, 9.9k | 0% | 0% | 0% |
| **mudcreeper** | 100%, 12, 12.8k | 100%, 11, 13.0k | 100%, 6, 16.2k | 100%, 47, 6.1k | 91%, 46, 6.3k | 100%, 36, 7.9k |
| mudcreeper x2 | 100%, 41, 9.1k | 91%, 22, 14.2k | 100%, 16, 16.6k | 16%, 74, 8.0k | 33%, 65, 8.9k | 16%, 61, 10.7k |
| **claim jumper** | 100%, 8, 17.4k | 100%, 8, 18.1k | 100%, 5, 20.0k | 100%, 49, 6.4k | 100%, 39, 7.8k | 100%, 22, 10.6k |
| claim jumper x2 | 91%, 30, 13.6k | 100%, 28, 13.2k | 100%, 12, 19.5k | 0% | 16%, 86, 8.2k | 33%, 82, 8.6k |
| claim jumper x3 | 75%, 62, 10.7k | 75%, 56, 11.3k | 100%, 39, 13.2k | 0% | 0% | 0% |
| **toothless gnawer** | 100%, 20, 15.7k | 100%, 14, 16.0k | 100%, 14, 17.7k | 41%, 69, 9.3k | 41%, 64, 8.9k | 91%, 52, 10.2k |

## Redford, 10-12

| | Pays | Hit points | AC | MR | |
|---|---|---|---|---|---|
| **buried villager** | 330 | 108 | 31 | 42 | one of the sixty-two |
| **thatch earwig** | 330 | 96 | 36 | 40 | as long as a bench |
| **slump** | 390 | 128 | 30 | 45 | mud with an idea |
| **chimney thief** | 450 | 112 | 40 | 45 | comes down ropes for the spoons |
| **buried sexton** | 750 | 175 | 38 | 48 | elite, in his shed |

| | W 10 | W 11 | W 12 | M 10 | M 11 | M 12 |
|---|---|---|---|---|---|---|
| **buried villager** | 100%, 7, 16.3k | 100%, 6, 16.1k | 100%, 2, 22.6k | 100%, 55, 5.1k | 100%, 47, 5.9k | 100%, 27, 8.2k |
| buried villager x2 | 100%, 32, 10.7k | 100%, 22, 13.3k | 100%, 10, 20.1k | 8%, 88, 7.2k | 25%, 72, 8.0k | 41%, 85, 6.6k |
| buried villager x3 | 91%, 51, 10.5k | 100%, 43, 11.1k | 83%, 28, 15.2k | 0% | 0% | 0% |
| **thatch earwig** | 100%, 8, 14.2k | 100%, 7, 16.4k | 100%, 5, 16.4k | 100%, 43, 6.6k | 100%, 35, 7.0k | 100%, 26, 9.3k |
| thatch earwig x2 | 100%, 26, 12.2k | 100%, 21, 13.3k | 100%, 13, 17.0k | 16%, 81, 7.9k | 41%, 73, 8.4k | 58%, 83, 6.9k |
| thatch earwig x3 | 91%, 49, 10.7k | 83%, 59, 9.0k | 100%, 37, 11.6k | 0% | 0% | 0% |
| **slump** | 100%, 6, 16.8k | 100%, 7, 17.1k | 100%, 7, 15.6k | 100%, 40, 6.3k | 100%, 39, 6.1k | 100%, 44, 6.9k |
| slump x2 | 100%, 20, 15.2k | 100%, 21, 15.0k | 100%, 15, 15.6k | 0% | 0% | 33%, 82, 8.1k |
| **chimney thief** | 100%, 14, 13.9k | 100%, 13, 14.0k | 100%, 5, 23.6k | 100%, 42, 7.5k | 100%, 56, 6.5k | 100%, 44, 8.3k |
| chimney thief x2 | 100%, 42, 10.8k | 100%, 41, 11.1k | 100%, 15, 19.6k | 16%, 95, 9.1k | 8%, 53, 12.2k | 0% |
| **buried sexton** | 100%, 30, 12.3k | 100%, 29, 12.1k | 100%, 16, 16.5k | 25%, 82, 8.8k | 66%, 73, 8.9k | 66%, 57, 11.1k |

## The Wild Orchards, 10-13

| | Pays | Hit points | AC | MR | |
|---|---|---|---|---|---|
| **mob of jackdaws** | 340 | 88 | 39 | 40 | takes gold out of a purse, and it all goes to Old Jack's nest |
| **cloud of cider wasps** | 390 | 84 | 43 | 42 | drunk, and poisonous |
| **orchard boar** | 480 | 128 | 37 | 44 | charges |
| **wild picker** | 520 | 122 | 41 | 45 | one of the pickers. Carries supper cards |
| **strangling vine** | 560 | 148 | 33 | 48 | stays where it is |
| **old tusker** | 980 | 190 | 34 | 48 | elite, in the broken tub |
| **Old Jack** | 420 | 135 | 33 | 40 | has one of Pell's stars, and the jackdaws' takings. Meant to be won by anybody of level 10 |
| **queen of the wasp tree** | 1,700 | 235 | 45 | 50 | back 20 minutes after her death |

| | W 10 | W 11 | W 12 | W 13 | M 10 | M 11 | M 12 | M 13 |
|---|---|---|---|---|---|---|---|---|
| **mob of jackdaws** | 100%, 25, 8.1k | 100%, 12, 12.8k | 100%, 8, 15.9k | 100%, 7, 22.5k | 100%, 40, 7.1k | 100%, 47, 6.2k | 100%, 38, 7.2k | 100%, 25, 12.0k |
| mob of jackdaws x2 | 100%, 44, 9.0k | 100%, 34, 10.8k | 100%, 30, 11.3k | 100%, 27, 15.7k | 0% | 0% | 37%, 69, 8.8k | 62%, 45, 15.0k |
| mob of jackdaws x3 | 50%, 86, 7.5k | 37%, 81, 8.0k | 100%, 50, 10.6k | 100%, 37, 17.2k | 0% | 0% | 0% | 12%, 92, 13.8k |
| **cloud of cider wasps** | 100%, 19, 11.1k | 100%, 23, 9.1k | 100%, 8, 21.2k | 100%, 12, 18.3k | 87%, 50, 7.2k | 100%, 35, 8.8k | 100%, 38, 8.4k | 100%, 13, 15.0k |
| cloud of cider wasps x2 | 37%, 43, 10.9k | 87%, 66, 7.0k | 100%, 43, 9.2k | 100%, 31, 16.0k | 12%, 78, 9.2k | 12%, 98, 7.7k | 50%, 69, 9.7k | 37%, 67, 14.0k |
| **orchard boar** | 100%, 26, 9.7k | 100%, 26, 9.3k | 100%, 25, 8.9k | 100%, 11, 18.8k | 87%, 66, 6.6k | 75%, 48, 8.5k | 87%, 50, 8.1k | 100%, 34, 10.2k |
| orchard boar x2 | 62%, 69, 8.2k | 62%, 69, 8.5k | 87%, 52, 9.1k | 100%, 48, 11.8k | 0% | 0% | 0% | 25%, 95, 12.2k |
| **wild picker** | 100%, 25, 11.4k | 100%, 18, 13.8k | 100%, 7, 21.7k | 100%, 9, 21.7k | 100%, 58, 7.4k | 62%, 46, 10.6k | 87%, 40, 10.7k | 100%, 47, 11.4k |
| wild picker x2 | 75%, 66, 9.0k | 87%, 60, 9.6k | 87%, 48, 10.8k | 100%, 44, 13.6k | 0% | 12%, 78, 11.8k | 12%, 94, 9.7k | 37%, 75, 14.1k |
| wild picker x3 | 25%, 91, 11.1k | 25%, 69, 12.7k | 50%, 76, 10.6k | 75%, 66, 14.7k | 0% | 0% | 0% | 0% |
| **strangling vine** | 100%, 28, 11.2k | 100%, 19, 14.1k | 100%, 17, 14.0k | 100%, 12, 20.0k | 37%, 76, 7.3k | 62%, 65, 7.6k | 75%, 51, 9.0k | 87%, 41, 12.0k |
| strangling vine x2 | 50%, 80, 8.8k | 62%, 61, 10.8k | 87%, 52, 10.7k | 100%, 48, 13.7k | 0% | 0% | 0% | 25%, 96, 13.6k |
| strangling vine x3 | 0% | 0% | 25%, 85, 10.3k | 25%, 60, 17.6k | 0% | 0% | 0% | 0% |
| **old tusker** | 100%, 26, 18.1k | 100%, 19, 23.1k | 100%, 12, 27.9k | 100%, 6, 39.1k | 12%, 90, 10.8k | 0% | 12%, 63, 13.3k | 62%, 69, 14.8k |
| **Old Jack** | 100%, 6, 21.0k | 100%, 15, 11.5k | 100%, 6, 20.5k | 100%, 5, 25.8k | 87%, 45, 6.2k | 100%, 59, 6.2k | 100%, 48, 6.9k | 100%, 24, 9.7k |
| **queen of the wasp tree** | 100%, 21, 24.6k | 100%, 18, 26.0k | 100%, 10, 34.9k | 100%, 10, 34.5k | 0% | 0% | 12%, 96, 15.9k | 37%, 87, 23.6k |

## The Clay Pits, 12-14

| | Pays | Hit points | AC | MR | |
|---|---|---|---|---|---|
| **clayman** | 620 | 152 | 39 | 45 | one in four leaves a wet slip behind it when it's broken |
| **wet slip** | 480 | 122 | 33 | 45 | a clayman that never got to the kiln |
| **kiln imp** | 560 | 112 | 43 | 52 | fire |
| **drowned pitman** | 660 | 142 | 41 | 48 | in the drain and the flooded pit |
| **fired clayman** | 1,300 | 215 | 44 | 50 | elite, among the kilns |

| | W 12 | W 13 | W 14 | M 12 | M 13 | M 14 |
|---|---|---|---|---|---|---|
| **clayman** | 100%, 10, 16.1k | 100%, 9, 18.7k | 100%, 6, 22.4k | 58%, 57, 9.6k | 100%, 60, 11.2k | 91%, 68, 10.0k |
| clayman x2 | 100%, 38, 11.7k | 100%, 33, 14.5k | 100%, 29, 16.6k | 0% | 8%, 71, 15.4k | 16%, 94, 15.0k |
| clayman x3 | 58%, 66, 12.1k | 75%, 53, 15.7k | 75%, 56, 13.7k | 0% | 0% | 0% |
| **wet slip** | 100%, 21, 10.8k | 100%, 14, 17.9k | 100%, 15, 16.7k | 87%, 52, 7.6k | 87%, 61, 9.4k | 100%, 35, 12.2k |
| wet slip x3 | 0% | 37%, 75, 14.0k | 25%, 95, 10.6k | 0% | 0% | 0% |
| **kiln imp** | 100%, 31, 9.7k | 100%, 37, 10.2k | 100%, 27, 14.0k | 100%, 57, 8.2k | 100%, 48, 13.2k | 100%, 25, 14.7k |
| kiln imp x3 | 0% | 0% | 25%, 65, 17.0k | 0% | 0% | 0% |
| **drowned pitman** | 100%, 35, 9.4k | 100%, 22, 15.7k | 100%, 18, 18.0k | 75%, 56, 9.9k | 100%, 50, 13.5k | 100%, 45, 13.6k |
| drowned pitman x2 | 37%, 70, 11.2k | 50%, 67, 13.7k | 87%, 63, 13.8k | 0% | 0% | 0% |
| drowned pitman x3 | 0% | 0% | 0% | 0% | 0% | 0% |
| **fired clayman** | 100%, 53, 11.0k | 100%, 40, 15.8k | 100%, 44, 15.8k | 12%, 99, 12.1k | 12%, 86, 18.3k | 50%, 75, 19.5k |

## Vail Manor, the gardens, 13-15

| | Pays | Hit points | AC | MR | |
|---|---|---|---|---|---|
| **topiary hound** | 720 | 160 | 39 | 48 | a hedge |
| **garden nymph** | 860 | 178 | 40 | 45 | doesn't follow |
| **white peacock** | 740 | 138 | 45 | 52 | its scream carries |
| **topiary bull** | 1,500 | 245 | 40 | 50 | elite, on its lawn |

| | W 13 | W 14 | W 15 | M 13 | M 14 | M 15 |
|---|---|---|---|---|---|---|
| **topiary hound** | 100%, 14, 19.9k | 100%, 12, 20.5k | 100%, 7, 28.6k | 50%, 47, 17.8k | 91%, 53, 13.6k | 100%, 38, 15.7k |
| topiary hound x2 | 100%, 46, 16.0k | 100%, 38, 17.8k | 100%, 22, 24.9k | 0% | 0% | 16%, 83, 17.6k |
| topiary hound x3 | 58%, 76, 16.1k | 66%, 80, 15.0k | 100%, 46, 21.0k | 0% | 0% | 0% |
| **garden nymph** | 100%, 38, 13.8k | 100%, 32, 14.5k | 100%, 20, 19.6k | 25%, 72, 13.9k | 50%, 50, 19.6k | 91%, 53, 15.8k |
| garden nymph x2 | 16%, 65, 16.8k | 50%, 76, 14.3k | 83%, 56, 17.1k | 0% | 0% | 16%, 81, 20.1k |
| **white peacock** | 91%, 49, 10.8k | 100%, 39, 12.9k | 100%, 28, 15.8k | 66%, 75, 11.8k | 83%, 57, 14.5k | 100%, 50, 14.0k |
| white peacock x2 | 25%, 78, 14.6k | 33%, 71, 14.9k | 58%, 74, 13.4k | 0% | 0% | 0% |
| **topiary bull** | 100%, 47, 18.8k | 100%, 36, 21.8k | 100%, 17, 33.8k | 8%, 80, 23.9k | 41%, 71, 22.3k | 58%, 66, 20.6k |

## Vail Manor, the house, 14-16

| | Pays | Hit points | AC | MR | |
|---|---|---|---|---|---|
| **empty footman** | 880 | 172 | 45 | 50 | a coat |
| **grey maid** | 820 | 140 | 41 | 55 | dusts |
| **hall mastiff** | 900 | 180 | 43 | 48 | one of the dogs that were brought |
| **painted aunt** | 960 | 150 | 39 | 58 | stays in her frame, and casts out of it |
| **under-butler** | 1,750 | 245 | 44 | 55 | elite, in the best cellar |

| | W 14 | W 15 | W 16 | M 14 | M 15 | M 16 |
|---|---|---|---|---|---|---|
| **empty footman** | 100%, 27, 16.3k | 100%, 16, 21.6k | 100%, 10, 35.7k | 75%, 67, 14.5k | 100%, 49, 15.7k | 100%, 39, 18.4k |
| empty footman x2 | 75%, 71, 14.6k | 100%, 36, 22.0k | 100%, 33, 23.8k | 0% | 8%, 76, 23.8k | 0% |
| empty footman x3 | 0% | 58%, 78, 19.2k | 100%, 52, 23.9k | 0% | 0% | 0% |
| **grey maid** | 100%, 36, 16.3k | 100%, 27, 19.2k | 100%, 15, 28.5k | 91%, 49, 17.3k | 100%, 50, 15.5k | 100%, 37, 19.9k |
| grey maid x2 | 41%, 63, 19.6k | 41%, 56, 20.5k | 58%, 61, 19.1k | 0% | 8%, 88, 19.4k | 41%, 68, 22.0k |
| grey maid x3 | 0% | 0% | 8%, 76, 22.6k | 0% | 0% | 0% |
| **hall mastiff** | 100%, 36, 14.9k | 100%, 24, 18.3k | 100%, 16, 24.5k | 41%, 62, 15.9k | 91%, 61, 14.6k | 100%, 46, 16.8k |
| hall mastiff x2 | 33%, 78, 15.9k | 91%, 64, 16.2k | 100%, 42, 22.1k | 0% | 0% | 8%, 95, 18.2k |
| hall mastiff x3 | 0% | 8%, 86, 20.5k | 41%, 84, 20.2k | 0% | 0% | 0% |
| **painted aunt** | 100%, 38, 17.0k | 100%, 27, 21.8k | 100%, 27, 21.4k | 66%, 68, 16.1k | 100%, 56, 16.4k | 100%, 45, 18.8k |
| painted aunt x2 | 25%, 88, 17.8k | 8%, 94, 15.0k | 41%, 84, 16.6k | 0% | 0% | 16%, 80, 22.6k |
| painted aunt x3 | 0% | 0% | 0% | 0% | 0% | 0% |
| **under-butler** | 75%, 66, 17.3k | 100%, 53, 18.5k | 100%, 24, 34.6k | 8%, 96, 22.4k | 33%, 88, 20.6k | 50%, 82, 21.6k |

## The Red Barrows, 14-16

| | Pays | Hit points | AC | MR | |
|---|---|---|---|---|---|
| **cairn crow** | 640 | 140 | 45 | 48 | the way in, for a mage |
| **barrow hound** | 940 | 170 | 45 | 50 | follows |
| **barrow wight** | 1,080 | 200 | 45 | 54 | sits up when a lamp is lit |
| **red thane** | 1,180 | 215 | 49 | 50 | one of Harl's own |
| **bone singer** | 1,020 | 160 | 39 | 60 | casts |
| **lord's champion** | 2,250 | 290 | 46 | 55 | elite, in the guardroom |

| | W 14 | W 15 | W 16 | M 14 | M 15 | M 16 |
|---|---|---|---|---|---|---|
| **cairn crow** | 100%, 35, 11.7k | 100%, 36, 10.9k | 100%, 24, 15.9k | 83%, 50, 14.7k | 91%, 38, 14.5k | 100%, 38, 13.8k |
| cairn crow x2 | 16%, 62, 15.8k | 33%, 76, 11.8k | 91%, 59, 13.7k | 0% | 8%, 75, 17.7k | 33%, 58, 19.6k |
| **barrow hound** | 100%, 35, 15.0k | 100%, 21, 20.7k | 100%, 18, 25.4k | 50%, 76, 15.0k | 91%, 60, 15.3k | 100%, 53, 16.1k |
| barrow hound x3 | 0% | 8%, 83, 21.8k | 8%, 99, 18.1k | 0% | 0% | 0% |
| **barrow wight** | 83%, 40, 16.2k | 100%, 37, 15.6k | 100%, 15, 32.2k | 41%, 88, 14.3k | 75%, 66, 15.7k | 100%, 59, 16.3k |
| barrow wight x2 | 0% | 41%, 73, 17.2k | 91%, 66, 18.6k | 0% | 0% | 0% |
| **red thane** | 50%, 64, 10.9k | 83%, 57, 11.0k | 100%, 27, 20.6k | 50%, 71, 18.1k | 66%, 67, 17.3k | 100%, 63, 17.1k |
| red thane x2 | 0% | 0% | 58%, 67, 19.4k | 0% | 0% | 0% |
| **bone singer** | 100%, 56, 13.5k | 100%, 29, 22.5k | 100%, 20, 29.5k | 41%, 59, 20.2k | 91%, 63, 16.0k | 91%, 54, 17.4k |
| bone singer x2 | 8%, 85, 19.5k | 25%, 73, 20.3k | 41%, 64, 22.6k | 0% | 0% | 8%, 95, 20.6k |
| **lord's champion** | 8%, 81, 18.4k | 58%, 68, 19.0k | 100%, 56, 22.0k | 0% | 16%, 70, 33.3k | 41%, 80, 27.1k |

## The bosses

One of each. Every one of them shows what it's about to do, and there's a word in the warning that gets out of its way. No word was typed in these fights, so a party that reads does better.

| | Pays | Hit points | Back after | The word | Two warriors, mage, priest | Warrior, mage, priest |
|---|---|---|---|---|---|---|
| **Grandfather Mould** | 5,200 | 470 | 75 minutes | JUMP | 80% at 10, 90% at 11, 90% at 12 | 50% at 11, 83% at 12 |
| **Reeve of Redford** | 6,800 | 560 | 80 | PAY (and it costs 5 gold) | 50% at 11, 80% at 12, 100% at 13 | 50% at 11, 100% at 12 |
| **Duchess** | 11,000 | 720 | 90 | CLIMB | 50% at 12, 90% at 13, 80% at 14 | 0% at 12, 33% at 13 |
| **Kilnwife** | 15,500 | 780 | 80 | DUCK. Two imps at half | 60% at 13, 100% at 14, 100% at 15 | 0% at 13 and 14 |
| **Mrs Harbottle** | 24,000 | 1,100 | 90 | CUT. Footmen, then maids | 0% at 14, 80% at 15, 100% at 16 | not measured |
| **Harl** | 62,000 | 2,100 | 120 | KNEEL. Two thanes, twice | not measured | not measured |

**Harl** is for six: three warriors, two mages and a priest won 0% at 15, 40% at 16. With his thanes, silent, he's the hardest thing in the valley, and is meant to be.

## The night of the supper

**Late guests** (130 hit points, no experience) and **hungry pickers** (100, 380) are only there while [the supper](events.md) goes on. They weren't measured alone: the pickers are a wild picker with less to it.
