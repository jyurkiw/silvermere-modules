# The Sallow Mere: its monsters

The ordinary ones are in [`sallow_mere_monsters`](../../../monsters/sallow_mere_monsters), a pack of their own. The bosses, the people and who comes with an event are in the zone's `monsters/`.

Twenty-six kinds that a lair makes, an elite in seven of the parts, seven bosses of the parts, Wat Sallow, and five that only the events bring. Each boss has a script (`bosses/`), and each can be worked out from what it says
and what's in the room.

| Part | Common | Elite, one to a den | Boss |
|---|---|---|---|
| Nan's Landing | ditch eel, bog bullock, mudlark | bell bullock | |
| The Reeds | lantern-man, butterbump, eft spearman, eft netter | eft caller | the Lamplighter |
| The Stilts | mud wels, elver knot, eft raider | | the Dowager |
| The Holms | wet trader, holm archer, holm crab | Dravitt's boatswain | Moll Dravitt |
| The Roofs | slate thief, mob of gulls, drowned slater | lead-gang foreman | the Black-Back |
| The Streets | drowned townsman, drowned goodwife, street conger, drowned watchman | drowned alderman | the Bellman |
| Saint Orrin's | tallow brother, choir shade, stone saint | the cellarer | Abbot Sewell |
| The Sluices | wheel-bound man, weed hag, blind crab | gate warden | the Undershot, Wat Sallow |

A bit over a third of the hunting rooms in every part are lairs, of two or three. An elite has one or two of the common kinds with it.

## The bosses

Back an hour after they die, and Wat after three.

| Boss | What it does | What to do about it |
|---|---|---|
| **The Lamplighter** | lights a lamp every third round, up to four. Each alight gives him 14 a round | DOUSE LAMP, anybody, one at a time |
| **The Dowager** | draws back from the posts, and next round comes through them: 60 to 95 to everybody | HOLD ON |
| **Moll Dravitt** | sets somebody alight for six rounds, 30 a round. At two thirds and at one third two of her crew come | ROLL, or a friend can DOUSE them by name |
| **The Black-Back** | goes up till she's a speck, and next round comes down on everybody: 65 to 100 | GET UNDER the BELL. There's a dry patch under it, and somebody's tally of the times she missed |
| **The Bellman** | asks what the hour is, and two rounds later the water he remembers comes: 75 to 115 to everybody | tell him: SAY MIDNIGHT, or TWELVE. It's when his own bell should have been |
| **Abbot Sewell** | the Long Light comes round the wall. Whoever's looking takes 80 to 125, and he gets 90 back for each of them | SHUT your EYES |
| **The Undershot** | is shut five rounds in nine, and four fifths of what's done to it then is given back | somebody PULLs the CHAIN in the chain room overhead: 260 to it, and it can't shut for eight rounds. A minute to wind it up again |
| **Wat Sallow** | runs the water up, a step every three rounds. From the waist up it takes 4, 9 and then 16 in a hundred of everybody's hit points, every round. At two thirds and one third his wheel-bound men come | somebody HEAVEs at the windlass in the arch to the west, or the east: a step down, and five seconds till the next |

Wat needs at least one person away from the fight, and is better with one at each windlass. The windlass rooms have their own monsters.

## How their numbers are made

Each is a JSON file, with its own numbers written out. They started from these, by the level a kind is for, and a kind that's frail or quick was then moved a little off them. A new one is best started the same way.
What each column should be is in [numbers.md](../../../design/realm/numbers.md).

| For level | exp a kill | hp | ac | mr | dr | accuracy | damage a round | most gold |
|---|---|---|---|---|---|---|---|---|
| 20 | 1250 | 215 | 45 | 55 | 3 | 92 | 44 | 8 |
| 22 | 2000 | 245 | 48 | 58 | 3 | 98 | 49 | 10 |
| 24 | 2700 | 285 | 51 | 61 | 4 | 102 | 56 | 14 |
| 26 | 3100 | 320 | 54 | 64 | 4 | 105 | 62 | 18 |
| 28 | 3700 | 345 | 57 | 67 | 5 | 109 | 63 | 22 |

| Times that | exp | hp | damage | gold | Back after | hpregen |
|---|---|---|---|---|---|---|
| an elite | 2 | 1.6 | 1.25 | 3 | its den's 8 minutes | 14 |
| a part's boss | 15 | 5 | 1.6 | 15 | 1 hour | 35 |
| Wat Sallow | 50 | 13 | 2.1 | 40 | 3 hours | 60 |

- **`level`** is 10 for all of them, so `exp` is a tenth of what a kill gives.
- **A blow** does from 0.55 to 1.45 of the damage a round, shared between the blows it has the energy for: 1000 is one blow a round, 500 two. A common one has one, because armour takes the same off each blow.
- **`genindex`** is what rooms pick a kind by. Something only a den, an event or a fight brings has 0.

| | genindex |
|---|---|
| The landing | 3000 ditch eel, 3001 bog bullock, 3002 mudlark |
| The Reeds | 3100 lantern-man, 3101 butterbump, 3102 eft spearman, 3103 eft netter |
| The Stilts | 3200 mud wels, 3201 elver knot, 3202 eft raider |
| The Holms | 3300 wet trader, 3301 holm archer, 3302 holm crab |
| The Roofs | 3400 slate thief, 3401 mob of gulls, 3402 drowned slater |
| The Streets | 3500 drowned townsman, 3501 drowned goodwife, 3502 street conger, 3503 drowned watchman |
| Saint Orrin's | 3600 tallow brother, 3601 choir shade, 3602 stone saint |
| The Sluices | 3700 wheel-bound man, 3701 weed hag, 3702 blind crab |

## What was measured

With `tools/balance`, on silvermere-lua's e105fa16, on 2026-12-23: 12 fights each, a character in shop gear of the level, nobody runs, drinks or rests in the fight, and the first of a party to fall loses it for all. Twelve fights is few: a cell can be out by a quarter.

**One against one,** at the low, middle and top level of its stretch. Each cell is fights won, hit points a won one took, and experience an hour in thousands.

| Kind | exp | hp | ac | dr | mr | Levels | Warrior: low | middle | top | Mage: low | middle | top |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| ditch eel | 1,130 | 194 | 45 | 3 | 55 | 20, 21 | 100%, 14%, 39k | 100%, 9%, 51k |  | 100%, 43%, 20k | 100%, 24%, 33k |  |
| bog bullock | 1,310 | 258 | 41 | 3 | 55 | 20, 21 | 91%, 14%, 11k | 100%, 9%, 61k |  | 100%, 31%, 20k | 100%, 46%, 22k |  |
| mudlark | 1,310 | 215 | 45 | 3 | 55 | 20, 21 | 100%, 10%, 58k | 100%, 12%, 50k |  | 100%, 32%, 23k | 100%, 27%, 32k |  |
| bell bullock | 2,500 | 344 | 45 | 3 | 55 | 21 | 100%, 29%, 48k |  |  | 83%, 65%, 33k |  |  |
| lantern-man | 1,900 | 184 | 52 | 3 | 58 | 20, 22, 23 | 100%, 35%, 34k | 100%, 22%, 48k | 100%, 27%, 39k | 91%, 40%, 38k | 91%, 29%, 53k | 100%, 29%, 52k |
| butterbump | 1,800 | 245 | 48 | 3 | 58 | 20, 22, 23 | 100%, 27%, 39k | 91%, 23%, 14k | 100%, 18%, 53k | 91%, 47%, 28k | 100%, 36%, 38k | 100%, 34%, 40k |
| eft spearman | 2,000 | 245 | 48 | 3 | 58 | 20, 22, 23 | 100%, 26%, 44k | 100%, 18%, 58k | 100%, 18%, 56k | 91%, 51%, 31k | 91%, 44%, 36k | 91%, 38%, 44k |
| eft netter | 2,000 | 265 | 48 | 3 | 58 | 20, 22, 23 | 100%, 26%, 44k | 100%, 19%, 53k | 100%, 18%, 56k | 83%, 44%, 29k | 100%, 31%, 41k | 100%, 29%, 43k |
| eft caller | 4,000 | 392 | 48 | 3 | 58 | 22 | 66%, 56%, 46k |  |  | 8%, 36%, 96k |  |  |
| mud wels | 2,570 | 314 | 47 | 4 | 61 | 21, 23, 24 | 91%, 44%, 30k | 100%, 34%, 39k | 100%, 29%, 41k | 66%, 58%, 36k | 91%, 47%, 18k | 100%, 44%, 44k |
| elver knot | 2,300 | 228 | 56 | 4 | 61 | 21, 23, 24 | 100%, 26%, 49k | 100%, 26%, 48k | 100%, 25%, 41k | 91%, 36%, 49k | 100%, 30%, 56k | 91%, 34%, 58k |
| eft raider | 2,570 | 285 | 51 | 4 | 61 | 21, 23, 24 | 91%, 43%, 36k | 100%, 24%, 56k | 100%, 25%, 52k | 75%, 56%, 39k | 91%, 45%, 48k | 100%, 43%, 52k |
| wet trader | 2,700 | 285 | 51 | 4 | 61 | 23, 24, 25 | 100%, 33%, 45k | 100%, 32%, 46k | 100%, 20%, 66k | 83%, 48%, 32k | 91%, 38%, 59k | 91%, 37%, 61k |
| holm archer | 2,700 | 242 | 48 | 4 | 61 | 23, 24, 25 | 91%, 22%, 21k | 100%, 27%, 55k | 100%, 24%, 58k | 100%, 41%, 57k | 100%, 45%, 52k | 100%, 41%, 53k |
| holm crab | 2,700 | 299 | 54 | 6 | 55 | 23, 24, 25 | 100%, 32%, 45k | 100%, 29%, 49k | 91%, 20%, 21k | 100%, 33%, 51k | 100%, 41%, 49k | 100%, 22%, 63k |
| Dravitt's boatswain | 5,400 | 456 | 51 | 4 | 61 | 24 | 100%, 31%, 89k |  |  | 50%, 70%, 73k |  |  |
| slate thief | 2,700 | 285 | 51 | 4 | 61 | 23, 25, 26 | 91%, 42%, 17k | 100%, 17%, 75k | 100%, 14%, 97k | 100%, 41%, 51k | 100%, 47%, 49k | 91%, 26%, 69k |
| mob of gulls | 2,430 | 228 | 56 | 4 | 61 | 23, 25, 26 | 100%, 22%, 57k | 100%, 19%, 63k | 100%, 13%, 93k | 100%, 34%, 55k | 100%, 35%, 56k | 100%, 35%, 57k |
| drowned slater | 2,840 | 314 | 48 | 4 | 61 | 23, 25, 26 | 100%, 37%, 42k | 100%, 29%, 51k | 100%, 26%, 64k | 91%, 44%, 50k | 100%, 39%, 56k | 91%, 44%, 55k |
| lead-gang foreman | 5,400 | 456 | 51 | 4 | 61 | 24 | 100%, 35%, 79k |  |  | 83%, 60%, 78k |  |  |
| drowned townsman | 3,100 | 320 | 54 | 4 | 64 | 24, 26, 27 | 100%, 38%, 45k | 100%, 28%, 63k | 100%, 26%, 64k | 83%, 54%, 51k | 83%, 42%, 59k | 91%, 49%, 55k |
| drowned goodwife | 3,100 | 282 | 54 | 4 | 64 | 24, 26, 27 | 100%, 36%, 41k | 91%, 38%, 51k | 91%, 34%, 22k | 91%, 48%, 56k | 91%, 51%, 53k | 100%, 42%, 62k |
| street conger | 3,160 | 336 | 54 | 4 | 64 | 24, 26, 27 | 91%, 41%, 43k | 100%, 32%, 56k | 100%, 35%, 51k | 66%, 58%, 49k | 100%, 40%, 61k | 91%, 52%, 50k |
| drowned watchman | 3,350 | 346 | 57 | 4 | 64 | 24, 26, 27 | 83%, 49%, 38k | 100%, 33%, 58k | 100%, 23%, 76k | 83%, 51%, 53k | 100%, 46%, 60k | 100%, 53%, 50k |
| drowned alderman | 6,200 | 512 | 54 | 4 | 64 | 26 | 91%, 43%, 83k |  |  | 50%, 69%, 79k |  |  |
| tallow brother | 3,260 | 352 | 51 | 4 | 64 | 25, 26, 27 | 91%, 38%, 47k | 100%, 24%, 76k | 100%, 29%, 61k | 83%, 58%, 49k | 83%, 40%, 63k | 83%, 46%, 55k |
| choir shade | 3,260 | 272 | 57 | 4 | 64 | 25, 26, 27 | 91%, 46%, 40k | 91%, 44%, 21k | 100%, 37%, 53k | 83%, 62%, 49k | 91%, 56%, 52k | 83%, 51%, 55k |
| stone saint | 3,470 | 336 | 54 | 8 | 54 | 25, 26, 27 | 100%, 43%, 43k | 100%, 40%, 50k | 91%, 39%, 52k | 91%, 46%, 62k | 91%, 45%, 65k | 100%, 28%, 77k |
| the cellarer | 6,200 | 512 | 54 | 4 | 64 | 26 | 100%, 42%, 85k |  |  | 58%, 79%, 68k |  |  |
| wheel-bound man | 3,700 | 345 | 57 | 5 | 67 | 26, 27, 28 | 100%, 30%, 71k | 100%, 27%, 72k | 100%, 35%, 59k | 75%, 49%, 63k | 91%, 53%, 56k | 83%, 53%, 58k |
| weed hag | 3,700 | 293 | 57 | 5 | 67 | 26, 27, 28 | 91%, 41%, 54k | 83%, 44%, 53k | 91%, 42%, 54k | 91%, 61%, 52k | 91%, 50%, 62k | 83%, 57%, 55k |
| blind crab | 3,890 | 362 | 57 | 8 | 60 | 26, 27, 28 | 100%, 46%, 49k | 100%, 38%, 58k | 91%, 43%, 24k | 91%, 54%, 59k | 91%, 44%, 68k | 91%, 41%, 70k |
| gate warden | 7,400 | 552 | 57 | 5 | 67 | 27 | 50%, 54%, 87k |  |  | 33%, 60%, 98k |  |  |
| river eel | 1,000 | 172 | 45 | 3 | 55 | 20, 22 | 100%, 12%, 41k | 100%, 5%, 63k |  | 100%, 30%, 21k | 100%, 35%, 22k |  |
| pale lantern | 1,800 | 184 | 48 | 3 | 58 | 20, 22 | 100%, 26%, 41k | 100%, 19%, 51k |  | 91%, 37%, 36k | 100%, 41%, 37k |  |
| cargo runner | 2,700 | 299 | 51 | 4 | 61 | 24 | 91%, 36%, 18k |  |  | 91%, 42%, 36k |  |  |
| Dravitt's coxswain | 5,400 | 456 | 51 | 4 | 61 | 24 | 100%, 35%, 79k |  |  | 75%, 65%, 75k |  |  |

**A lair of two, alone**

| Lair | Levels | Warrior: low | middle | top | Mage: low | middle | top |
|---|---|---|---|---|---|---|---|
| 2 ditch eel | 20, 21 | 100%, 30%, 41k | 100%, 33%, 36k |  | 33%, 64%, 25k | 75%, 51%, 32k |  |
| 2 bog bullock | 20, 21 | 91%, 47%, 32k | 91%, 40%, 27k |  | 50%, 77%, 26k | 33%, 47%, 34k |  |
| 2 mudlark | 20, 21 | 100%, 41%, 36k | 100%, 39%, 36k |  | 75%, 66%, 26k | 41%, 56%, 35k |  |
| 2 lantern-man | 20, 22, 23 | 41%, 81%, 32k | 58%, 67%, 38k | 83%, 65%, 35k | 25%, 82%, 45k | 25%, 70%, 50k | 58%, 79%, 47k |
| 2 butterbump | 20, 22, 23 | 58%, 69%, 34k | 83%, 45%, 47k | 91%, 52%, 39k | 16%, 73%, 43k | 33%, 64%, 45k | 33%, 83%, 42k |
| 2 eft spearman | 20, 22, 23 | 83%, 65%, 39k | 58%, 60%, 42k | 83%, 48%, 47k | lost all | 33%, 83%, 43k | 33%, 70%, 53k |
| 2 eft netter | 20, 22, 23 | 75%, 57%, 41k | 100%, 51%, 43k | 91%, 44%, 49k | 25%, 83%, 38k | 25%, 81%, 43k | 41%, 78%, 48k |
| 2 mud wels | 21, 23, 24 | 16%, 85%, 39k | 50%, 76%, 43k | 41%, 59%, 53k | 8%, 64%, 54k | 8%, 79%, 53k | 16%, 81%, 54k |
| 2 elver knot | 21, 23, 24 | 50%, 67%, 18k | 50%, 67%, 42k | 83%, 49%, 51k | 8%, 68%, 62k | 33%, 74%, 57k | 58%, 57%, 66k |
| 2 eft raider | 21, 23, 24 | 16%, 78%, 45k | 50%, 56%, 55k | 50%, 64%, 51k | lost all | lost all | 25%, 80%, 60k |
| 2 wet trader | 23, 24, 25 | 41%, 63%, 52k | 41%, 81%, 41k | 83%, 58%, 52k | 8%, 89%, 60k | 16%, 90%, 57k | 33%, 84%, 61k |
| 2 holm archer | 23, 24, 25 | 33%, 73%, 48k | 50%, 65%, 21k | 66%, 54%, 58k | 16%, 49%, 83k | 41%, 77%, 64k | 50%, 59%, 76k |
| 2 holm crab | 23, 24, 25 | 50%, 89%, 19k | 41%, 60%, 51k | 66%, 74%, 42k | 8%, 96%, 55k | 16%, 61%, 79k | 16%, 76%, 68k |
| 2 slate thief | 23, 25, 26 | 66%, 67%, 47k | 58%, 51%, 58k | 83%, 66%, 50k | 25%, 91%, 59k | 41%, 68%, 68k | 58%, 72%, 61k |
| 2 mob of gulls | 23, 25, 26 | 91%, 54%, 51k | 83%, 38%, 67k | 100%, 56%, 52k | 16%, 74%, 61k | 58%, 75%, 59k | 75%, 63%, 66k |
| 2 drowned slater | 23, 25, 26 | 25%, 58%, 62k | 83%, 61%, 51k | 58%, 62%, 59k | 8%, 66%, 63k | 16%, 57%, 82k | 50%, 71%, 65k |
| 2 drowned townsman | 24, 26, 27 | 33%, 82%, 45k | 66%, 63%, 61k | 66%, 55%, 66k | lost all | lost all | 8%, 61%, 93k |
| 2 drowned goodwife | 24, 26, 27 | 8%, 74%, 54k | 58%, 64%, 61k | 41%, 75%, 56k | lost all | 8%, 81%, 70k | 16%, 79%, 70k |
| 2 street conger | 24, 26, 27 | lost all | 8%, 67%, 69k | 25%, 71%, 56k | lost all | 25%, 76%, 73k | lost all |
| 2 drowned watchman | 24, 26, 27 | 16%, 87%, 48k | 33%, 67%, 67k | 33%, 72%, 62k | lost all | 16%, 83%, 72k | 16%, 92%, 66k |
| 2 tallow brother | 25, 26, 27 | 50%, 72%, 52k | 50%, 68%, 62k | 33%, 85%, 50k | 8%, 79%, 76k | 16%, 22%, 98k | 33%, 83%, 67k |
| 2 choir shade | 25, 26, 27 | 8%, 59%, 71k | 16%, 67%, 68k | 16%, 85%, 53k | lost all | lost all | lost all |
| 2 stone saint | 25, 26, 27 | 8%, 70%, 59k | 16%, 80%, 57k | 16%, 83%, 55k | 16%, 80%, 78k | 8%, 88%, 69k | 8%, 79%, 77k |
| 2 wheel-bound man | 26, 27, 28 | 25%, 80%, 63k | 50%, 73%, 64k | 41%, 58%, 77k | lost all | lost all | lost all |
| 2 weed hag | 26, 27, 28 | lost all | 8%, 80%, 64k | 33%, 83%, 57k | lost all | lost all | 16%, 73%, 86k |
| 2 blind crab | 26, 27, 28 | 16%, 85%, 60k | lost all | 16%, 92%, 52k | 8%, 79%, 85k | 8%, 83%, 86k | lost all |
| 2 cargo runner | 24 | 41%, 72%, 45k |  |  | 25%, 74%, 67k |  |  |

**A lair, against a party**

| Lair | Level | Against | Won | Hit points lost | Experience an hour, each |
|---|---|---|---|---|---|
| bell bullock and bog bullock | 20 | warrior, mage | 100% | 18% | 24,420 |
| 2 ditch eel | 20 | warrior, mage | 100% | 15% | 21,224 |
| 2 mudlark | 20 | warrior, mage | 100% | 19% | 25,041 |
| bell bullock and bog bullock | 21 | warrior, mage | 100% | 21% | 30,079 |
| 2 ditch eel | 21 | warrior, mage | 100% | 16% | 25,505 |
| 2 mudlark | 21 | warrior, mage | 91% | 13% | 27,346 |
| eft caller and eft spearman | 22 | warrior, mage | 83% | 33% | 50,562 |
| 2 eft spearman | 22 | warrior, mage | 91% | 20% | 39,189 |
| 2 lantern-man | 22 | warrior, mage | 100% | 23% | 45,449 |
| 3 lantern-man | 22 | warrior, mage | 66% | 42% | 40,979 |
| bell bullock | 21 | warrior, mage | 100% | 13% | 30,440 |
| eft caller | 22 | warrior, mage | 100% | 18% | 49,231 |
| Dravitt's boatswain | 24 | warrior, mage | 100% | 19% | 67,578 |
| lead-gang foreman | 24 | warrior, mage | 100% | 12% | 74,104 |
| drowned alderman | 26 | warrior, mage | 100% | 14% | 78,087 |
| the cellarer | 26 | warrior, mage | 100% | 13% | 89,280 |
| gate warden | 27 | warrior, mage | 100% | 13% | 93,201 |
| 2 wet trader | 24 | warrior, mage | 83% | 24% | 61,248 |
| wet trader and holm archer | 24 | warrior, mage | 100% | 24% | 53,285 |
| 2 holm crab | 24 | warrior, mage | 91% | 25% | 49,592 |
| 2 mud wels | 24 | warrior, mage | 100% | 29% | 40,372 |
| 2 slate thief | 24 | warrior, mage | 100% | 28% | 49,953 |
| drowned slater and mob of gulls | 24 | warrior, mage | 100% | 25% | 47,609 |
| Dravitt's boatswain and wet trader | 24 | warrior, mage | 83% | 34% | 61,623 |
| lead-gang foreman and slate thief | 24 | warrior, mage | 91% | 37% | 60,067 |
| 2 drowned townsman | 26 | warrior, mage | 100% | 31% | 48,242 |
| drowned townsman and drowned goodwife | 26 | warrior, mage | 83% | 34% | 47,794 |
| 2 street conger | 26 | warrior, mage | 75% | 28% | 71,748 |
| 2 tallow brother | 26 | warrior, mage | 91% | 28% | 22,764 |
| 2 stone saint | 26 | warrior, mage | 66% | 38% | 53,242 |
| tallow brother and choir shade | 26 | warrior, mage | 75% | 38% | 20,324 |
| drowned alderman and drowned watchman | 26 | warrior, mage | 58% | 39% | 61,581 |
| 2 wheel-bound man | 27 | warrior, mage | 100% | 38% | 52,735 |
| weed hag and blind crab | 27 | warrior, mage | 100% | 34% | 50,930 |
| gate warden and wheel-bound man | 27 | warrior, mage | 50% | 52% | 23,041 |
| 3 drowned townsman | 26 | warrior, mage, priest | 91% | 20% | 42,998 |
| 3 tallow brother | 26 | warrior, mage, priest | 91% | 16% | 41,630 |
| the cellarer and 2 tallow brother | 26 | warrior, mage, priest | 91% | 24% | 48,055 |
| 3 wheel-bound man | 27 | warrior, mage, priest | 91% | 19% | 41,803 |
| 2 weed hag and blind crab | 27 | warrior, mage, priest | 91% | 25% | 44,753 |
| 3 wet trader | 24 | warrior, mage, priest | 100% | 21% | 33,183 |
| cargo runner | 24 | warrior, mage | 100% | 13% | 47,032 |
| Dravitt's coxswain | 24 | warrior, mage | 100% | 19% | 62,845 |
| 2 cargo runner | 24 | warrior, mage | 91% | 22% | 50,793 |
| Dravitt's coxswain and 2 cargo runner | 24 | warrior, mage | 58% | 46% | 64,249 |
| cargo runner | 24 | warrior, mage, priest | 100% | 7% | 34,870 |
| Dravitt's coxswain | 24 | warrior, mage, priest | 100% | 11% | 49,719 |
| 2 cargo runner | 24 | warrior, mage, priest | 100% | 13% | 36,252 |
| Dravitt's coxswain and 2 cargo runner | 24 | warrior, mage, priest | 91% | 22% | 41,929 |

**A boss, against a party**

| Boss | exp | hp | Party | Level | Won | Hit points lost |
|---|---|---|---|---|---|---|
| the Lamplighter | 30,000 | 1,103 | warrior, mage, priest | 21 | 66% | 31% |
| the Lamplighter | 30,000 | 1,103 | two warriors, mage, priest | 21 | 91% | 17% |
| the Lamplighter | 30,000 | 1,103 | warrior, mage, priest | 22 | 83% | 24% |
| the Lamplighter | 30,000 | 1,103 | two warriors, mage, priest | 22 | 100% | 11% |
| the Dowager | 40,500 | 1,354 | warrior, mage, priest | 22 | 50% | 38% |
| the Dowager | 40,500 | 1,354 | two warriors, mage, priest | 22 | 91% | 19% |
| the Dowager | 40,500 | 1,354 | warrior, mage, priest | 23 | 83% | 27% |
| the Dowager | 40,500 | 1,354 | two warriors, mage, priest | 23 | 91% | 13% |
| Moll Dravitt | 40,500 | 1,425 | warrior, mage, priest | 23 | 91% | 24% |
| Moll Dravitt | 40,500 | 1,425 | two warriors, mage, priest | 23 | 91% | 17% |
| Moll Dravitt | 40,500 | 1,425 | warrior, mage, priest | 24 | 91% | 21% |
| Moll Dravitt | 40,500 | 1,425 | two warriors, mage, priest | 24 | 100% | 13% |
| the Bellman | 46,500 | 1,600 | warrior, mage, priest | 25 | 91% | 26% |
| Abbot Sewell | 51,150 | 1,680 | warrior, mage, priest | 25 | 41% | 39% |
| the Bellman | 46,500 | 1,600 | two warriors, mage, priest | 25 | 91% | 14% |
| Abbot Sewell | 51,150 | 1,680 | two warriors, mage, priest | 25 | 75% | 19% |
| the Bellman | 46,500 | 1,600 | warrior, mage, priest | 26 | 100% | 24% |
| Abbot Sewell | 51,150 | 1,680 | warrior, mage, priest | 26 | 50% | 32% |
| the Bellman | 46,500 | 1,600 | two warriors, mage, priest | 26 | 100% | 14% |
| Abbot Sewell | 51,150 | 1,680 | two warriors, mage, priest | 26 | 83% | 15% |
| the Undershot | 55,500 | 1,811 | warrior, mage, priest | 27 | 83% | 31% |
| the Undershot | 55,500 | 1,811 | two warriors, mage, priest | 27 | 75% | 23% |
| the Undershot | 55,500 | 1,811 | warrior, mage, priest | 28 | 75% | 30% |
| the Undershot | 55,500 | 1,811 | two warriors, mage, priest | 28 | 100% | 18% |
| Wat Sallow | 185,000 | 4,485 | three warriors, two mages, priest | 27 | 58% | 18% |
| Wat Sallow | 185,000 | 4,485 | three warriors, two mages, priest | 28 | 83% | 19% |
| the Black-Back | 40,500 | 1,354 | warrior, mage, priest | 24 | 100% | 25% |
| the Black-Back | 40,500 | 1,354 | two warriors, mage, priest | 24 | 100% | 12% |
| the Black-Back | 40,500 | 1,354 | warrior, mage, priest | 25 | 100% | 22% |
| the Black-Back | 40,500 | 1,354 | two warriors, mage, priest | 25 | 100% | 13% |

## What to make of it

- **None of the bosses' own rules are in the party table.** The tool fights in a room of its own, and the scripts belong to the boss's room. The Lamplighter's lamps, the Undershot's shell and Wat's water make them harder than
  what's written here, by an amount nobody has measured. Tests show that each rule works, not that it's fair.
- **A lair is for a party, or for the top of its stretch.** Alone, a warrior wins about half of the pairs at the middle level, and hardly any against congers, weed hags and blind crabs. A mage alone loses nearly every pair from the Stilts
  on. One of a kind he does well against everywhere. A warrior and a mage together win most pairs, and three with a priest win most threes.
- **The best paid:** a warrior at 26 on the roofs, about 95,000 an hour against 84,000 for a fifth over stock's middle, and at 20 mudlarks, 58,000 against 43,000, one at a time. The other warrior figures over the line are over by a sixth at most.
- **Mages are over it by up to a third at the low end** of the reeds and the Stilts (lantern-men and elver knots, 37,000 to 53,000 where a fifth over is 30,000 to 43,000). They're frail, and die to magic.
- **The Abbot is the hardest for three,** and a party of three wins half its fights with him without his light. He wants four.
- **Wat** was measured with six, who won most of theirs at 28. With his water, his helpers and two people away at the windlasses, he's a good deal harder than that.
- A figure far below its neighbours (a bog bullock at 20, a holm archer at 23) is one long rest or a lost fight among twelve, not a weak kind.
