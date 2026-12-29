# The Shut Wood: its monsters

The ordinary ones are in [`west_wood_monsters`](../../../monsters/west_wood_monsters), a pack of their own. The bosses, the people and who comes with an event are in the zone's `monsters/`.

Twenty-six kinds that a lair or a den makes, seven bosses of the parts, Mother Alder, and what the events and the bosses call. Each boss has a script (`bosses/`), and each of them can be worked out from
what it says and what's in the room.

| Part | Common | Elite, one to a den | Boss |
|---|---|---|---|
| Tarrant's Hearths | thornling, hedge boar, bramble sprite | | |
| The Bramble Rides | the same, and woodkern, kern archer | kern sergeant | Gib Rooker, the Old Sow |
| The wolf country | grey wolf, heath cat, wolf-wife | pack leader | the Grey Dam |
| The hollows | hollow spinner, silk-bound man, corpse moth | weaving spinner | the Thrum |
| Hollinby | rooted neighbour, ivied goodwife, hollin hound | churchwarden | the Reeve |
| The drowned roots | black bootlace, cap-man, blind lamprey, drowned drover | crowned cap-man | the Bootlace King |
| The druids' ring | asker, hawthorn stag, mistletoe sprite | walking oak | Father Yew |
| The heart | alder ward, carr-wife, heron-man | eldest asker | Mother Alder |

The hunting rooms are a third lairs in every part. Among thornlings a lair is three, and past that two. The named ones (the Nave, the Larder, the Dry End, the
wolf-wives' fire and the like) are three or four, and want a party. An elite has one beside it, a few have more.

## The bosses

| Boss | Hour | What it does | What to do about it |
|---|---|---|---|
| **Gib Rooker** | 1 | blows his horn at two thirds and at one third, and two of his men come each time | be ready for four |
| **The Old Sow** | 1 | hits very hard, once a round | |
| **The Grey Dam** | 1 | heals 28 a round for every whelp alive. Three at first, two more later | the whelps first. Maud says so |
| **The Thrum** | 1 | winds somebody up in silk: 12 a round, and it feeds her | somebody else CUTs the silk with a blade in hand. STRUGGLE works two times in five |
| **The Reeve** | 1 | his bark closes three quarters of every wound | he can't not count when the bell goes. Somebody RINGs the BELL in the tower, for 40 seconds each time |
| **The Bootlace King** | 1 | the caps tremble, and next round their dust takes 45 to 75 off everybody | HOLD your BREATH |
| **Father Yew** | 1 | drinks one of his askers for 240 hit points, when he's hurt | the askers first |
| **Mother Alder** | 2 | puts up suckers. Under two fifths she asks, "Will you stand here with me?" | say NO. Yes, or nothing, costs 30% of all your hit points, and gives her 180 |

## What was measured

With `tools/balance`, on silvermere-lua's e105fa16, on 2026-12-23: 30 fights each, a character in shop gear of the level, nobody runs, drinks or rests in the fight, and the first of a party to fall loses it for all.

**One against one,** at the low, middle and top level of its stretch. Each cell is fights won, hit points a won one took, and experience an hour in thousands.

| Kind | exp | hp | ac | dr | mr | Levels | Warrior: low | middle | top | Mage: low | middle | top |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| thornling | 600 | 130 | 34 | 2 | 48 | 15, 16, 17 | 100%, 11%, 25k | 100%, 7%, 32k | 100%, 8%, 29k | 96%, 34%, 14k | 100%, 36%, 14k | 100%, 30%, 15k |
| hedge boar | 850 | 175 | 38 | 3 | 45 | 15, 16, 17 | 100%, 26%, 18k | 100%, 19%, 23k | 100%, 10%, 33k | 96%, 45%, 16k | 93%, 41%, 16k | 93%, 36%, 18k |
| bramble sprite | 700 | 115 | 42 | 1 | 58 | 15, 16, 17 | 100%, 29%, 15k | 100%, 21%, 20k | 100%, 17%, 22k | 100%, 36%, 17k | 100%, 29%, 20k | 100%, 26%, 21k |
| woodkern | 900 | 180 | 42 | 3 | 46 | 15, 16, 17 | 100%, 10%, 29k | 100%, 8%, 36k | 100%, 8%, 37k | 93%, 54%, 15k | 96%, 44%, 18k | 100%, 42%, 17k |
| kern archer | 850 | 145 | 40 | 2 | 48 | 15, 16, 17 | 96%, 24%, 21k | 100%, 29%, 18k | 100%, 20%, 23k | 86%, 52%, 16k | 93%, 42%, 17k | 100%, 45%, 16k |
| kern sergeant | 1,800 | 290 | 46 | 4 | 50 | 15, 16, 17 | 66%, 69%, 15k | 90%, 56%, 19k | 96%, 49%, 20k | 23%, 71%, 23k | 30%, 58%, 27k | 33%, 75%, 22k |
| grey wolf | 900 | 170 | 42 | 2 | 48 | 16, 17, 18 | 100%, 25%, 20k | 100%, 23%, 21k | 100%, 14%, 33k | 96%, 47%, 17k | 100%, 35%, 18k | 100%, 33%, 23k |
| heath cat | 1,050 | 165 | 48 | 2 | 50 | 16, 17, 18 | 100%, 31%, 19k | 100%, 23%, 23k | 100%, 20%, 30k | 93%, 58%, 17k | 100%, 55%, 17k | 100%, 45%, 24k |
| wolf-wife | 1,300 | 180 | 44 | 2 | 56 | 16, 17, 18 | 100%, 48%, 18k | 100%, 41%, 19k | 100%, 37%, 24k | 90%, 57%, 21k | 90%, 56%, 21k | 90%, 45%, 30k |
| pack leader | 2,100 | 300 | 48 | 3 | 50 | 16, 17, 18 | 73%, 61%, 21k | 96%, 52%, 23k | 100%, 45%, 27k | 23%, 80%, 25k | 30%, 77%, 25k | 43%, 74%, 32k |
| hollow spinner | 1,250 | 200 | 46 | 2 | 52 | 17, 18, 19 | 86%, 47%, 15k | 100%, 29%, 25k | 100%, 28%, 25k | 80%, 55%, 17k | 86%, 55%, 22k | 93%, 35%, 26k |
| silk-bound man | 1,450 | 260 | 40 | 4 | 50 | 17, 18, 19 | 96%, 49%, 17k | 96%, 34%, 25k | 96%, 36%, 24k | 63%, 59%, 21k | 70%, 46%, 28k | 76%, 55%, 26k |
| corpse moth | 1,200 | 150 | 52 | 1 | 60 | 17, 18, 19 | 83%, 53%, 15k | 100%, 42%, 20k | 96%, 40%, 20k | 100%, 56%, 19k | 96%, 51%, 26k | 90%, 51%, 25k |
| weaving spinner | 2,700 | 320 | 50 | 3 | 55 | 17, 18, 19 | 40%, 73%, 21k | 76%, 65%, 25k | 93%, 61%, 25k | 16%, 76%, 30k | 26%, 76%, 35k | 36%, 77%, 36k |
| asker | 1,850 | 225 | 46 | 2 | 62 | 19, 20, 21 | 93%, 53%, 24k | 100%, 34%, 33k | 100%, 27%, 40k | 70%, 70%, 29k | 100%, 51%, 29k | 93%, 48%, 34k |
| hawthorn stag | 1,900 | 265 | 50 | 3 | 55 | 19, 20, 21 | 30%, 76%, 19k | 96%, 29%, 37k | 100%, 28%, 38k | 76%, 66%, 29k | 93%, 55%, 28k | 90%, 43%, 35k |
| mistletoe sprite | 1,750 | 175 | 54 | 1 | 64 | 19, 20, 21 | 80%, 55%, 23k | 96%, 27%, 22k | 100%, 24%, 42k | 93%, 55%, 33k | 96%, 45%, 32k | 100%, 44%, 34k |
| walking oak | 3,800 | 400 | 52 | 7 | 55 | 19, 20, 21 | lost all | 66%, 66%, 26k | 76%, 59%, 38k | 13%, 72%, 57k | 46%, 65%, 45k | 56%, 61%, 51k |
| alder ward | 2,200 | 290 | 50 | 5 | 58 | 20, 21, 22 | 100%, 27%, 43k | 100%, 20%, 53k | 100%, 14%, 33k | 76%, 64%, 29k | 86%, 61%, 31k | 90%, 54%, 33k |
| carr-wife | 2,350 | 240 | 48 | 2 | 64 | 20, 21, 22 | 96%, 42%, 35k | 100%, 38%, 37k | 96%, 33%, 26k | 70%, 50%, 38k | 90%, 60%, 35k | 83%, 54%, 37k |
| heron-man | 2,300 | 235 | 56 | 2 | 58 | 20, 21, 22 | 93%, 41%, 23k | 100%, 30%, 45k | 96%, 22%, 31k | 86%, 50%, 36k | 83%, 43%, 42k | 80%, 35%, 49k |
| eldest asker | 4,800 | 400 | 50 | 4 | 68 | 20, 21, 22 | 53%, 62%, 52k | 83%, 72%, 42k | 80%, 58%, 50k | 6%, 76%, 59k | 13%, 87%, 52k | 30%, 79%, 56k |
| rooted neighbour | 1,600 | 250 | 44 | 4 | 52 | 18, 19, 20 | 76%, 62%, 19k | 83%, 54%, 20k | 100%, 24%, 37k | 63%, 57%, 30k | 60%, 59%, 29k | 96%, 42%, 25k |
| ivied goodwife | 1,500 | 215 | 42 | 2 | 58 | 18, 19, 20 | 96%, 44%, 24k | 100%, 42%, 24k | 96%, 25%, 20k | 60%, 68%, 25k | 80%, 62%, 25k | 96%, 49%, 25k |
| hollin hound | 1,350 | 190 | 50 | 3 | 52 | 18, 19, 20 | 96%, 40%, 22k | 100%, 35%, 24k | 100%, 10%, 55k | 93%, 45%, 30k | 100%, 44%, 30k | 100%, 31%, 25k |
| churchwarden | 3,200 | 360 | 50 | 5 | 56 | 18, 19, 20 | 26%, 80%, 27k | 50%, 67%, 32k | 100%, 19%, 73k | 6%, 74%, 49k | 10%, 81%, 44k | 80%, 69%, 37k |
| black bootlace | 1,400 | 200 | 48 | 3 | 52 | 18, 19, 20 | 93%, 42%, 22k | 93%, 37%, 24k | 96%, 12%, 24k | 90%, 58%, 26k | 86%, 49%, 28k | 100%, 38%, 26k |
| blind lamprey | 1,450 | 190 | 50 | 2 | 52 | 18, 19, 20 | 90%, 56%, 19k | 96%, 49%, 20k | 93%, 20%, 14k | 73%, 38%, 37k | 80%, 53%, 29k | 100%, 35%, 28k |
| drowned drover | 1,750 | 235 | 46 | 3 | 54 | 18, 19, 20 | 80%, 57%, 22k | 70%, 64%, 20k | 96%, 23%, 23k | 60%, 51%, 35k | 70%, 62%, 31k | 90%, 43%, 28k |
| cap-man | 1,650 | 260 | 42 | 4 | 54 | 18, 19, 20 | 90%, 56%, 21k | 93%, 62%, 18k | 96%, 18%, 23k | 70%, 62%, 27k | 63%, 68%, 26k | 90%, 46%, 24k |
| crowned cap-man | 3,400 | 370 | 46 | 5 | 58 | 18, 19, 20 | 33%, 80%, 30k | 50%, 81%, 28k | 96%, 18%, 46k | 6%, 66%, 48k | 6%, 91%, 41k | 70%, 68%, 38k |

**A lair, against a party**

| Lair | Level | Against | Won | Hit points lost | Experience an hour, each |
|---|---|---|---|---|---|
| 3 thornling | 16 | warrior, mage | 86% | 25% | 14,312 |
| 2 rooted neighbour | 19 | warrior, mage | 70% | 43% | 22,030 |
| 2 hollin hound | 19 | warrior, mage | 76% | 26% | 24,115 |
| churchwarden and ivied goodwife | 19 | warrior, mage | 30% | 53% | 31,659 |
| black bootlace and cap-man | 19 | warrior, mage | 80% | 39% | 21,589 |
| 2 drowned drover | 19 | warrior, mage | 60% | 43% | 24,516 |
| 2 blind lamprey | 19 | warrior, mage | 70% | 40% | 12,112 |
| crowned cap-man and cap-man | 19 | warrior, mage | 36% | 51% | 31,893 |
| 2 asker | 20 | warrior, mage | 80% | 30% | 18,067 |
| walking oak and mistletoe sprite | 20 | warrior, mage | 66% | 38% | 35,571 |
| 2 alder ward | 21 | warrior, mage | 80% | 27% | 34,604 |
| eldest asker and alder ward | 21 | warrior, mage | 56% | 41% | 46,809 |
| 2 hollow spinner | 18 | warrior, mage | 76% | 32% | 8,779 |
| 2 silk-bound man | 18 | warrior, mage | 90% | 35% | 20,970 |
| weaving spinner and hollow spinner | 18 | warrior, mage | 50% | 44% | 14,366 |
| 3 rooted neighbour | 19 | warrior, mage, priest | 63% | 34% | 15,758 |
| 4 drowned drover | 19 | warrior, mage, priest | 10% | 46% | 22,601 |
| churchwarden and 3 hollin hound | 19 | warrior, mage, priest | 10% | 51% | 20,311 |
| woodkern and kern archer | 16 | warrior, mage | 90% | 29% | 14,111 |
| kern sergeant and woodkern | 16 | warrior, mage | 76% | 36% | 16,492 |
| 2 grey wolf | 17 | warrior, mage | 86% | 25% | 14,656 |
| pack leader and grey wolf | 17 | warrior, mage | 50% | 35% | 20,839 |
| 3 wolf-wife | 17 | warrior, mage, priest | 76% | 29% | 15,472 |
| pack leader and 2 grey wolf | 17 | warrior, mage, priest | 50% | 20% | 14,763 |

**A boss, against a party**

| Boss | exp | hp | Party | Level | Won | Hit points lost |
|---|---|---|---|---|---|---|
| Gib Rooker | 18,000 | 850 | warrior, mage, priest | 16 | 46% | 36% |
| | | | the same | 17 | 50% | 28% |
| the Old Sow | 6,500 | 620 | the same | 16 | 1 of 1 | 17% |
| the Grey Dam | 26,000 | 950 | the same | 17 | 36% | 41% |
| | | | the same | 18 | 73% | 29% |
| the Thrum | 34,000 | 1,100 | the same | 18 | 53% | 35% |
| | | | the same | 19 | 70% | 30% |
| | | | two warriors, mage, priest | 18 | 90% | 18% |
| the Reeve | 42,000 | 1,300 | the same | 19 | 16% | 36% |
| | | | the same | 20 | 86% | 28% |
| | | | two warriors, mage, priest | 19 | 90% | 21% |
| the Bootlace King | 46,000 | 1,350 | the same | 19 | 26% | 39% |
| | | | the same | 20 | 96% | 21% |
| | | | two warriors, mage, priest | 19 | 90% | 18% |
| Father Yew | 52,000 | 1,350 | the same | 20 | 50% | 40% |
| | | | the same | 21 | 93% | 32% |
| | | | two warriors, mage, priest | 19 | 60% | 37% |
| Mother Alder | 95,000 | 3,000 | three warriors, two mages, priest | 22 | 80% | 22% |
| the Waywarden | 9,000 | 700 | warrior, mage, priest | 16 | 63% | 32% |
| the Green Beadle | 7,000 | 620 | the same | 16 | 90% | 23% |
| the White Hunger | 14,000 | 850 | the same | 18 | 56% | 26% |

## What to make of it

- **None of the bosses' own rules are in the party table.** The tool fights in a room of its own, and the scripts are the boss's room's. The Reeve without the bell, the Dam with her whelps and
  the Thrum's silk are all harder than what's written here, by an amount nobody has measured. Tests show that each rule works, not that it's fair.
- **Mages have it hard alone.** They lose a fifth to two fifths of the fights against the hollows', Hollinby's and the roots' kinds at the low end, and nearly always lose to an elite. The stock game's are behind
  warriors at these levels too. The coppice, the rides' tangle and the pines are where a mage by himself does well.
- **A warrior at 18 and 19 earns less in Hollinby and under it than stock's middle** (17,000 to 25,000 an hour against about 35,000), and at 20 about the same. The step is the better gear that the tool buys at 20.
- **Four pay a warrior more than a fifth over the middle.** At 20 the churchwarden is 73,000 an hour, the hollin hound 55,000 and the crowned cap-man 46,000, where a fifth over is 43,000, and at 21 the alder ward
  is 53,000. The table has them one at a time: the churchwarden and the cap-man always have company. All are under the two to three times that the best stock lairs pay.
- **A lair in the table with four in it, or an elite with three,** is one of the named ones, and wants more than the party it's shown against.
- The lairs of Hollinby and the roots were measured before what a kill there pays went up by about a tenth, so their experience an hour is a tenth low.
- The Old Sow was won once and then didn't come back in time to be fought again. One fight says little.
