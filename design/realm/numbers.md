# What a level is worth

Measured with [tools/balance](../../tools/balance): real rounds of the engine, no client. A human warrior and mage of each level, in the best that shops sell within a purse of that level, fought every
monster a stock lair makes, one at a time, six times each. Hit points are half of the highest rolls.
The tables were measured on silvermere-lua's commit 3a4f623. Levels 10, 20, 32 and 45 were run again on e105fa16: of the rows below, most came within a tenth, and the *hard* ones, which rest on five to ten
monsters, moved more.

## The stock game's own

What's here is the middle of the better half: the monsters a player of that level would choose. *Fair* is a fight that takes 15 to 40% of the hit points, *hard* 41 to 75%.

**Warrior**

| Level | Fair: exp | hp | ac | damage a round | exp an hour | Hard: exp | hp | exp an hour |
|---|---|---|---|---|---|---|---|---|
| 10 | 525 | 140 | 30 | 38 | 11,000 | 450 | 120 | 4,000 |
| 13 | 750 | 150 | 30 | 47 | 18,000 | 940 | 240 | 13,000 |
| 16 | 1,500 | 250 | 45 | 58 | 34,000 | 910 | 210 | 10,000 |
| 20 | 1,800 | 225 | 45 | 44 | 36,000 | 2,750 | 275 | 31,000 |
| 24 | 3,500 | 300 | 55 | 49 | 73,000 | 5,500 | 390 | 52,000 |
| 28 | 4,000 | 325 | 57 | 66 | 68,000 | 3,600 | 390 | 45,000 |
| 32 | 4,000 | 370 | 55 | 89 | 103,000 | 5,000 | 445 | 58,000 |
| 36 | 6,000 | 450 | 60 | 81 | 108,000 | 7,250 | 575 | 79,000 |
| 40 | 6,000 | 425 | 58 | 91 | 169,000 | 6,000 | 575 | 79,000 |
| 45 | 5,500 | 400 | 58 | 107 | 87,000 | 11,750 | 800 | 98,000 |

**Mage**

| Level | Fair: exp | hp | magic resistance | damage a round | exp an hour | Hard: exp | hp | exp an hour |
|---|---|---|---|---|---|---|---|---|
| 10 | 375 | 110 | 50 | 19 | 6,400 | 400 | 130 | 5,700 |
| 13 | 450 | 130 | 51 | 28 | 9,600 | 725 | 180 | 12,000 |
| 16 | 725 | 180 | 55 | 30 | 16,000 | 1,390 | 215 | 20,000 |
| 20 | 1,500 | 220 | 60 | 42 | 25,000 | 2,550 | 270 | 32,000 |
| 24 | 2,000 | 225 | 60 | 46 | 48,000 | 3,800 | 300 | 73,000 |
| 28 | 2,350 | 250 | 65 | 44 | 58,000 | 4,100 | 335 | 70,000 |
| 32 | 4,000 | 375 | 65 | 64 | 139,000 | 6,000 | 490 | 119,000 |
| 36 | 5,500 | 400 | 70 | 76 | 154,000 | 6,250 | 500 | 111,000 |
| 40 | 6,250 | 500 | 75 | 95 | 199,000 | 7,125 | 600 | 141,000 |
| 45 | 6,000 | 500 | 75 | 110 | 216,000 | 10,000 | 800 | 163,000 |
| 50 | 7,400 | 510 | 80 | 212 | 183,000 | 6,000 | 650 | 75,000 |

- **A mage is behind a warrior until about level 28,** and level with them or ahead after. That's the stock game's, and we don't mend it. A monster a warrior finds fair is often hard for a mage below 20.
- **An hour's experience** is fighting, resting to 85% and walking six seconds, over and over. A real player does worse, a script about this.
- **The very best stock lairs pay two to three times the middle.** Ours stay under those.

## The ranges for ours

`exp` here is what a kill pays, which is the record's `exp` times its `level`. A monster's `level` is only that multiplier.

| Meant for | exp | hp | ac | mr | dr | damage a round | accuracy | gold it carries |
|---|---|---|---|---|---|---|---|---|
| **10-12** | 250-550 | 80-140 | 20-35 | 40-50 | 1-2 | 15-30 | 55-75 | 0-3 |
| **13-16** | 450-1,200 | 120-220 | 30-45 | 45-55 | 2-3 | 25-45 | 70-90 | 0-6 |
| **17-20** | 900-2,000 | 170-270 | 40-50 | 50-60 | 2-4 | 35-55 | 80-100 | 1-10 |
| **21-24** | 1,600-3,500 | 220-320 | 45-55 | 55-65 | 3-4 | 42-65 | 95-105 | 2-15 |
| **25-28** | 2,300-4,200 | 250-370 | 50-60 | 60-70 | 3-5 | 45-75 | 100-110 | 3-25 |
| **29-34** | 3,500-6,000 | 340-480 | 52-62 | 62-75 | 4-6 | 60-95 | 105-118 | 5-40 |
| **35-40** | 5,000-7,500 | 400-600 | 55-66 | 65-80 | 4-7 | 75-120 | 110-128 | 10-60 |
| **41-45** | 5,800-10,000 | 450-800 | 58-70 | 70-85 | 5-9 | 95-150 | 120-145 | 15-90 |
| **46-50** | 7,000-12,000 | 500-900 | 60-75 | 75-90 | 5-10 | 110-215 | 125-155 | 20-120 |

A damage a round is every blow a monster's 1,000 energy pays for, each at its middle.

| | exp, of a common one's | hp | Fought by |
|---|---|---|---|
| **An elite,** one to a lair | x2 | x1.6 | one, with care |
| **A sub-zone's boss** | x10 to x25 | x4 to x7 | 2 to 4 |
| **A zone's boss** | x40 to x80 | x8 to x14 | a full party |

A boss comes back after an hour at least (`regenhrs`), so none is a farm.

## A band's worth

From one level to the next takes 45,000 at 10, 332,000 at 16, 619,000 at 20, 1.9 million at 28, 5.7 million at 36, 10 million at 40 and 40 million at 50. At stock rates that's a long time past 40. So:

- **Hunting** pays as stock does at the same level, up to a fifth over the *fair* rows above.
- **Quests pay the difference.** Over a zone they come to a quarter to a third of what its band takes. A quest pays 3 to 10% of the level it's for, and the end of the main story 25 to 40%.
- **Quests' gold** is about what a level's training costs, over the zone.

| Zone | The band takes | Its quests, in all |
|---|---|---|
| Red Valley, 10-16 | about 1.0 million | 250,000 to 330,000 |
| Shut Wood, 15-22 | about 4 million | 1.0 to 1.3 million |
| Sallow Mere, 20-28 | about 11 million | 2.7 to 3.6 million |
| Highcrown, 26-34 | about 22 million | 5.5 to 7 million |
| High Fells, 33-42 | about 70 million | 17 to 23 million |
| Winter March, 40-50 | about 220 million | 50 to 70 million |

Only the first time. What can be done again pays a tenth.

## Items

A weapon's or armour's power follows the best a stock shop sells at that level, measured the same way: a boss's drop is up to 15% better than that, a common drop is under it. What a monster drops sells for what it's worth less the shop's cut, so a common
drop in one in ten to twenty keeps the hourly gold near stock's. `cost` is the stock price of what it's like.
