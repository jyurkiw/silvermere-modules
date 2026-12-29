# The Winter March: its monsters

The ordinary ones are in [`winter_march_monsters`](../../../monsters/winter_march_monsters), a pack of their own. The bosses, the people and who comes with an event are in the zone's `monsters/`.

Forty-four kinds, elites among them, that the rooms make, seven bosses of the parts, the Hollow King, and six kinds that only the events bring. Nobody here is wicked, much. Most of them are waiting for something.

| Part | Common | Elite, one to a den | Boss |
|---|---|---|---|
| Ysolde's Drift | snow tick, pass lynx, mule in harness, snowed-in carter | hospice hound | Wagon-Master Hugh Dray |
| The Frozen Field | nameless pikeman, nameless archer, badge crow, lost drummer, dead troop horse | nameless serjeant | Paymaster Ebbet Crole |
| The Burned Halls | hill reaver, hill bowwoman, hearth-wight, soot-wolf, ash-wife | hall-warden | Skarde Halfburned |
| Under the Ice | glass pike, lodger in the ice, hoar spider, cold drake, frozen pontooneer | bronze-helmed lodger | the Landlady |
| The Long Walls | wall pikeman, wall crossbowman, dead sapper, rime climber, trench-wight | serjeant of the wall | Captain-Engineer Rufus Hale |
| The Marshal's Hall | guardsman of the Own, black horse lancer, staff clerk, black charger | colour-serjeant | Adjutant Sefton Grey |
| The Hollow King's Country | hollow coat, frost bailiff, white stag, snow bride, guest at the table | hollow knight | the Chamberlain |
| The Seat | crownsman, rime herald, lady of the cold | empty champion | the Hollow King |

The numbers of a level are [below](#how-their-numbers-are-made). At least a third of the hunting rooms in every part are lairs, of two or three. An elite has one or two of the common kinds with it.

## The bosses

Back an hour after they die, and the Hollow King after three. Everybody in the party who's been asked for what a boss carries finds one.

| Boss | What it does | What to do about it |
|---|---|---|
| **Hugh Dray** | digs, and brings the roof in: 22 in a hundred of everybody's hit points. A mule comes at 60 and at 30 in a hundred | the roof says something two rounds before. Step out |
| **Ebbet Crole** | SIGN HERE, he says to somebody. In three rounds they've signed, for 30 in a hundred, and he's better for it. At a half, two men come out of the queue | say NO. It puts him off his stroke, too |
| **Skarde** | holds his torch to the thatch. Two rounds later it comes down: 24 in a hundred to everybody. At two thirds, two reavers | step out; or, once he's under 40 in a hundred, stay, for he doesn't get out from under it either |
| **The Landlady** | breathes in, and two rounds later out: 45 in a hundred, cold, and somebody may be held by it. At two thirds and one third, two drakes | step out, or have cold resistance. A heart of ice in the dish at the rent table keeps the drakes at home for a quarter of an hour |
| **Rufus Hale** | lights a fuse. Three rounds later it's 240 to everybody. At a half, two sappers through the wall | STAMP on it, or CUT it |
| **Sefton Grey** | writes somebody down as ABSENT: three rounds at 9 in a hundred, and he hits harder. He rings for the Own at three quarters and a half, and at a quarter for a horse | out of the room isn't absent any longer |
| **The Chamberlain** | wants manners. DINNER IS SERVED, or a bow. Two rounds later whoever hasn't is corrected, for 32 in a hundred. Guests get up at 60 and at 30 | SIT, and BOW. If nobody was rude it's at a loss for two rounds |
| **The Hollow King** | calls somebody by name, and in three rounds, if nobody has come for them, 35 in a hundred and a hold. Opens the coat: 900 of cold, shared among whoever's there. Under 35 he puts it round one of them, who's held | any of the others ANSWERs. Don't be few. Hurt him by 3 in a hundred and they fall out, and he's open while he does it |

At 15 in a hundred the Hollow King calls everybody at once, and none of them can answer. If anybody there has given the Marshal his letter, four thousand men do it for them: he stands for four rounds, and has hardly a blow left in him. If nobody
has, it's 40 in a hundred to all, he's better by a twelfth, and it's a long way down again.

| Boss | exp | hp | ac | dr | mr |
|---|---|---|---|---|---|
| Wagon-Master Hugh Dray | 89,600 | 2585 | 60 | 5 | 72 |
| Paymaster Ebbet Crole | 100,800 | 2860 | 61 | 6 | 74 |
| Skarde Halfburned | 115,200 | 3163 | 63 | 6 | 76 |
| the Landlady | 155,520 | 4158 | 65 | 7 | 78 |
| Captain-Engineer Rufus Hale | 129,600 | 3465 | 65 | 7 | 78 |
| Adjutant Sefton Grey | 147,200 | 3795 | 67 | 7 | 80 |
| the Chamberlain | 164,800 | 4125 | 69 | 8 | 82 |
| the Hollow King | 618,000 | 9750 | 69 | 8 | 82 |
| the Taken Serjeant | 147,200 | 3795 | 67 | 7 | 80 |

The Marshal, the sentries and the people of the Relief can be fought by anybody who insists, and aren't worth it.

Those the events bring:

| Kind | exp | hp | ac | dr | mr |
|---|---|---|---|---|---|
| marching man | 6,300 | 520 | 61 | 6 | 74 |
| marching serjeant | 14,400 | 920 | 63 | 6 | 76 |
| white rider | 16,200 | 1109 | 65 | 7 | 78 |
| reckoner | 18,400 | 1104 | 67 | 7 | 80 |
| bailiff's man | 8,100 | 630 | 65 | 7 | 78 |

## What was measured

With `tools/balance`, on silvermere-lua's e105fa16, on 2026-12-23 and 24: 10 fights each, or 12 and 30 for a few of the first. A character is in shop gear of the level, nobody runs, drinks or rests in the fight, and the first of a party to fall loses it for all.
Ten fights is few: a cell can be out by a quarter.

**One against one,** at the bottom and the top of its stretch. Each cell is fights won, hit points a won one took, and experience an hour in thousands.

| Kind | exp | hp | ac | dr | mr | Levels | Warrior: low | high | Mage: low | high |
|---|---|---|---|---|---|---|---|---|---|---|
| snow tick | 4,600 | 409 | 58 | 5 | 70 | 40, 41 | 100%, 11%, 202k | 100%, 12%, 183k | 100%, 18%, 175k | 100%, 18%, 181k |
| pass lynx | 4,750 | 396 | 58 | 5 | 70 | 40, 41 | 100%, 7%, 279k | 100%, 11%, 207k | 100%, 12%, 193k | 100%, 13%, 191k |
| mule in harness | 5,600 | 508 | 60 | 5 | 72 | 40 | 100%, 15%, 185k |  | 100%, 18%, 194k |  |
| snowed-in carter | 5,600 | 470 | 60 | 5 | 72 | 40 | 100%, 14%, 198k |  | 100%, 18%, 194k |  |
| hospice hound (elite) | 11,200 | 752 | 60 | 5 | 72 | 40 | 100%, 28%, 219k |  | 100%, 31%, 264k |  |
| nameless pikeman | 6,300 | 520 | 61 | 6 | 74 | 42, 44 | 100%, 14%, 223k | 100%, 13%, 237k | 100%, 20%, 212k | 100%, 12%, 264k |
| nameless archer | 6,300 | 468 | 61 | 6 | 74 | 42, 44 | 100%, 24%, 148k | 100%, 17%, 201k | 100%, 17%, 261k | 100%, 27%, 181k |
| badge crow | 5,670 | 458 | 64 | 6 | 74 | 42, 44 | 100%, 22%, 140k | 100%, 17%, 176k | 100%, 23%, 195k | 100%, 26%, 169k |
| lost drummer | 6,300 | 468 | 61 | 6 | 74 | 42, 44 | 100%, 25%, 150k | 100%, 18%, 192k | 100%, 19%, 249k | 100%, 25%, 192k |
| dead troop horse | 6,300 | 562 | 61 | 6 | 74 | 42, 44 | 100%, 24%, 145k | 100%, 18%, 176k | 100%, 23%, 213k | 100%, 14%, 243k |
| nameless serjeant (elite) | 12,600 | 832 | 61 | 6 | 74 | 42, 44 | 100%, 43%, 174k | 100%, 36%, 196k | 100%, 41%, 246k | 100%, 43%, 230k |
| hill reaver | 7,200 | 575 | 63 | 6 | 76 | 44, 46 | 100%, 21%, 178k | 100%, 23%, 164k | 100%, 22%, 253k | 100%, 26%, 211k |
| hill bowwoman | 7,200 | 518 | 63 | 6 | 76 | 44, 46 | 100%, 20%, 190k | 100%, 18%, 220k | 100%, 14%, 320k | 100%, 30%, 184k |
| hearth-wight | 7,200 | 610 | 63 | 6 | 76 | 44, 46 | 100%, 25%, 158k | 100%, 29%, 135k | 100%, 24%, 227k | 100%, 27%, 196k |
| soot-wolf | 6,620 | 529 | 63 | 6 | 76 | 44, 46 | 100%, 26%, 146k | 100%, 32%, 118k | 100%, 26%, 195k | 100%, 35%, 151k |
| ash-wife | 7,200 | 506 | 63 | 6 | 76 | 44, 46 | 100%, 34%, 123k | 100%, 24%, 167k | 100%, 28%, 207k | 100%, 29%, 189k |
| hall-warden (elite) | 14,400 | 920 | 63 | 6 | 76 | 44, 46 | 90%, 52%, 168k | 100%, 54%, 154k | 100%, 46%, 255k | 100%, 46%, 239k |
| glass pike | 7,200 | 518 | 66 | 6 | 76 | 44, 46 | 100%, 39%, 108k | 100%, 26%, 148k | 100%, 29%, 195k | 100%, 20%, 261k |
| lodger in the ice | 7,200 | 604 | 63 | 6 | 76 | 44, 46 | 100%, 26%, 150k | 100%, 25%, 155k | 100%, 30%, 191k | 100%, 22%, 236k |
| hoar spider | 7,200 | 518 | 63 | 6 | 76 | 44, 46 | 100%, 26%, 159k | 100%, 23%, 173k | 100%, 28%, 202k | 100%, 28%, 197k |
| cold drake | 8,100 | 643 | 65 | 7 | 78 | 46, 48 | 100%, 36%, 126k | 90%, 37%, 140k | 100%, 37%, 171k | 90%, 40%, 174k |
| frozen pontooneer | 8,100 | 630 | 65 | 7 | 78 | 46, 48 | 100%, 40%, 117k | 100%, 36%, 136k | 100%, 27%, 223k | 100%, 24%, 271k |
| bronze-helmed lodger (elite) | 16,200 | 1008 | 65 | 7 | 78 | 46, 48 | 80%, 67%, 146k | 80%, 63%, 168k | 90%, 59%, 219k | 90%, 50%, 280k |
| wall pikeman | 8,100 | 630 | 65 | 7 | 78 | 46, 48 | 100%, 33%, 135k | 100%, 36%, 137k | 100%, 23%, 268k | 100%, 18%, 321k |
| wall crossbowman | 8,100 | 567 | 65 | 7 | 78 | 46, 48 | 100%, 34%, 136k | 100%, 31%, 157k | 100%, 23%, 268k | 100%, 34%, 198k |
| dead sapper | 8,100 | 649 | 65 | 7 | 78 | 46, 48 | 100%, 30%, 145k | 100%, 31%, 154k | 100%, 32%, 189k | 100%, 36%, 194k |
| rime climber | 8,100 | 580 | 68 | 7 | 78 | 46, 48 | 100%, 36%, 126k | 100%, 26%, 182k | 100%, 27%, 224k | 100%, 22%, 288k |
| trench-wight | 8,100 | 649 | 65 | 7 | 78 | 46, 48 | 100%, 33%, 136k | 100%, 24%, 186k | 100%, 44%, 148k | 100%, 35%, 192k |
| serjeant of the wall (elite) | 16,200 | 1008 | 65 | 7 | 78 | 46, 48 | 100%, 65%, 142k | 90%, 51%, 192k | 80%, 52%, 249k | 100%, 39%, 334k |
| guardsman of the Own | 9,200 | 690 | 67 | 7 | 80 | 48, 50 | 100%, 43%, 127k | 100%, 45%, 122k | 100%, 38%, 201k | 100%, 24%, 207k |
| black horse lancer | 9,200 | 690 | 67 | 7 | 80 | 48, 50 | 100%, 50%, 116k | 100%, 38%, 144k | 100%, 32%, 237k | 100%, 27%, 183k |
| staff clerk | 9,200 | 607 | 67 | 7 | 80 | 48, 50 | 100%, 34%, 162k | 100%, 32%, 163k | 100%, 25%, 285k | 100%, 34%, 192k |
| black charger | 9,200 | 745 | 67 | 7 | 80 | 48, 50 | 90%, 42%, 137k | 100%, 47%, 118k | 100%, 31%, 237k | 100%, 32%, 179k |
| colour-serjeant (elite) | 18,400 | 1104 | 67 | 7 | 80 | 48, 50 | 60%, 73%, 167k | 60%, 71%, 172k | 90%, 47%, 335k | 100%, 49%, 255k |
| hollow coat | 9,200 | 662 | 67 | 7 | 80 | 48, 50 | 100%, 48%, 119k | 100%, 27%, 197k | 100%, 18%, 362k | 100%, 22%, 205k |
| frost bailiff | 9,200 | 690 | 67 | 7 | 80 | 48, 50 | 90%, 37%, 147k | 100%, 43%, 129k | 100%, 30%, 263k | 100%, 12%, 184k |
| white stag | 9,200 | 704 | 67 | 7 | 80 | 48, 50 | 100%, 49%, 117k | 100%, 35%, 152k | 100%, 36%, 209k | 100%, 29%, 203k |
| snow bride | 9,200 | 621 | 67 | 7 | 80 | 48, 50 | 90%, 39%, 149k | 100%, 37%, 147k | 100%, 33%, 234k | 100%, 20%, 239k |
| guest at the table | 10,300 | 765 | 69 | 8 | 82 | 50 | 100%, 39%, 160k |  | 100%, 35%, 223k |  |
| hollow knight (elite) | 20,600 | 1200 | 69 | 8 | 82 | 48, 50 | 20%, 75%, 193k | 60%, 72%, 185k | 60%, 56%, 312k | 90%, 43%, 282k |
| crownsman | 10,300 | 780 | 69 | 8 | 82 | 50 | 100%, 48%, 127k |  | 90%, 35%, 210k |  |
| rime herald | 10,300 | 675 | 69 | 8 | 82 | 50 | 80%, 48%, 134k |  | 100%, 44%, 180k |  |
| lady of the cold | 10,300 | 705 | 69 | 8 | 82 | 50 | 100%, 46%, 134k |  | 100%, 23%, 152k |  |
| empty champion (elite) | 20,600 | 1176 | 69 | 8 | 82 | 48, 50 | 30%, 69%, 200k | 80%, 68%, 188k | 90%, 60%, 290k | 100%, 35%, 313k |

**In the numbers a lair has them:**

| Lair | Level | Who | Won, lost, an hour |
|---|---|---|---|
| snowed-in carter x2 | 40 | mage | 93%, 48%, 191k |
| snowed-in carter x2 | 40 | warrior | 100%, 41%, 157k |
| snowed-in carter x3 | 40 | mage | 36%, 75%, 201k |
| snowed-in carter x3 | 40 | warrior | 63%, 69%, 147k |
| nameless pikeman x2 | 42 | mage | 83%, 61%, 173k |
| nameless pikeman x2 | 42 | warrior | 83%, 57%, 133k |
| hill reaver x2 | 44 | mage | 50%, 67%, 173k |
| hill reaver x2 | 44 | warrior | 60%, 73%, 129k |
| hill reaver x3 | 44 | mage | 20%, 83%, 223k |
| hill reaver x3 | 44 | warrior | 20%, 86%, 163k |
| wall pikeman x2 | 46 | mage | 60%, 65%, 208k |
| wall pikeman x2 | 46 | warrior | 40%, 79%, 127k |
| wall pikeman x3 | 46 | mage | lost every one |
| wall pikeman x3 | 46 | warrior | lost every one |
| guardsman of the Own x2 | 48 | mage | 40%, 79%, 220k |
| guardsman of the Own x2 | 48 | warrior | 10%, 62%, 224k |
| guardsman of the Own x3 | 48 | warrior and mage | 37%, 41%, 196k |
| guardsman of the Own x3 | 48 | warrior, mage and priest | 87%, 24%, 151k |
| crownsman x3 | 50 | warrior and mage | 62%, 73%, 53k |
| crownsman x3 | 50 | warrior, mage and priest | 75%, 23%, 132k |

**The bosses,** on a copy of the packs in which they come back at once, and outside their own rooms: what their scripts do isn't in this, for or against. The experience an hour is what it would be if there were another straight away, and there isn't, for an hour.

| Boss | Level | Who | Won, lost, an hour |
|---|---|---|---|
| Wagon-Master Hugh Dray | 41 | mage | lost every one |
| Wagon-Master Hugh Dray | 41 | warrior | lost every one |
| Wagon-Master Hugh Dray | 41 | warrior and mage | 87%, 36%, 503k |
| Wagon-Master Hugh Dray | 41 | warrior, mage and priest | 100%, 15%, 395k |
| Paymaster Ebbet Crole | 43 | mage | lost every one |
| Paymaster Ebbet Crole | 43 | warrior | lost every one |
| Paymaster Ebbet Crole | 43 | warrior and mage | 62%, 34%, 555k |
| Paymaster Ebbet Crole | 43 | warrior, mage and priest | 100%, 24%, 382k |
| Skarde Halfburned | 45 | mage | lost every one |
| Skarde Halfburned | 45 | warrior | lost every one |
| Skarde Halfburned | 45 | warrior and mage | 75%, 41%, 648k |
| Skarde Halfburned | 45 | warrior, mage and priest | 100%, 27%, 453k |
| the Landlady | 46 | mage | lost every one |
| the Landlady | 46 | warrior | lost every one |
| the Landlady | 46 | warrior and mage | 37%, 79%, 635k |
| the Landlady | 46 | warrior, mage and priest | 62%, 28%, 539k |
| Captain-Engineer Rufus Hale | 46 | mage | lost every one |
| Captain-Engineer Rufus Hale | 46 | warrior | lost every one |
| Captain-Engineer Rufus Hale | 46 | warrior and mage | 12%, 59%, 657k |
| Captain-Engineer Rufus Hale | 46 | warrior, mage and priest | 87%, 26%, 538k |
| Adjutant Sefton Grey | 48 | mage | lost every one |
| Adjutant Sefton Grey | 48 | warrior | lost every one |
| Adjutant Sefton Grey | 48 | warrior and mage | 25%, 68%, 735k |
| Adjutant Sefton Grey | 48 | warrior, mage and priest | 62%, 28%, 597k |
| the Chamberlain | 50 | mage | lost every one |
| the Chamberlain | 50 | warrior | lost every one |
| the Chamberlain | 50 | warrior and mage | 12%, 59%, 688k |
| the Chamberlain | 50 | warrior, mage and priest | 50%, 39%, 161k |
| the Hollow King | 50 | warrior, mage and priest | lost every one |
| the Hollow King | 50 | five: 2 warriors, 2 mages, a priest | 25%, 43%, 1091k |
| the Hollow King | 50 | six: 2 and 2, and 2 priests | 50%, 20%, 878k |
| the Hollow King | 50 | eight: 3 and 3, and 2 priests | 62%, 25%, 704k |

## What to make of it

- **The stock's own fair hour** (numbers.md) is 169,000 for a warrior at 40 and 87,000 at 45; for a mage 199,000, 216,000 and 183,000 at 40, 45 and 50. Mages are about where they should be, mostly from a tenth under to a fifth over, and up to a half over
  on what's soft. Warriors are about right at 40, and from 45 on they earn 120,000 to 190,000 here, one and a half times the stock's middle or more, and up to two and a half times on the softest kinds. The stock's 45 is a dip, and ours goes on level through it.
- **What came out badly.** From the Long Walls on, a lair of two is an even fight or worse for anybody alone, and a lair of three is lost; three together win it four times in five. An elite there is a hard fight for one warrior, who loses the
  hollow knight four times in five at 48. The hollow coat pays a mage of 48 far too well, one at a time (362,000 an hour, and 205,000 at 50). The Chamberlain beats three people half the time.
- **A boss is for three,** and nobody alone has beaten one. **The Hollow King** beat a party of six half the time and of eight three in eight, with no script. He's for a full party. The scripts add a good deal to that for one that stands
  there, and take some of it off for one that does as the tables say.
- **Not measured:** the events' kinds, the bosses' scripts in a fight, anything but warriors, mages and priests, and anybody in the zone's own gear.

## How their numbers are made

Each is a JSON file, with its own numbers written out. They started from these, by the level a kind is for, and a kind that's frail or quick was then moved a little off them. A new one is best started the same way.
What each column should be is in [numbers.md](../../../design/realm/numbers.md).

| For level | exp a kill | hp | ac | mr | dr | accuracy | damage a round | most gold |
|---|---|---|---|---|---|---|---|---|
| 38 | 5000 | 430 | 58 | 70 | 5 | 114 | 84 | 22 |
| 40 | 5600 | 470 | 60 | 72 | 5 | 118 | 92 | 28 |
| 42 | 6300 | 520 | 61 | 74 | 6 | 123 | 100 | 36 |
| 44 | 7200 | 575 | 63 | 76 | 6 | 128 | 110 | 44 |
| 46 | 8100 | 630 | 65 | 78 | 7 | 133 | 121 | 54 |
| 48 | 9200 | 690 | 67 | 80 | 7 | 138 | 133 | 64 |
| 50 | 10300 | 750 | 69 | 82 | 8 | 142 | 146 | 76 |

| Times that | exp | hp | damage | gold | Back after | hpregen |
|---|---|---|---|---|---|---|
| an elite | 2 | 1.6 | 1.25 | 3 | its room refills | 15 |
| a part's boss | 16 | 5.5 | 1.7 | 20 | 1 hour | 60 |
| the zone's own boss | 60 | 13 | 2.1 | 60 | 3 hours | 120 |

- **`level`** is 10 for all of them, so `exp` is a tenth of what a kill gives.
- **A blow** does from 0.55 to 1.45 of its share of the damage a round. `energy` is 1000 for one blow a round, 500 for two.
- **`genindex`** is what rooms pick a kind by. Something only a den, an event or a fight brings has 0.
