# When casters learn their spells

This page is for anyone making a caster class to level 50. It shows what kinds of spell the stock casters learn, at what level, and where each one comes from. After that come a [schedule to start from](#a-schedule-to-start-from) and a [checklist](#the-checklist) for your own class.

The short version, for a full caster:

- **Attack on one target:** a new one every 3 to 5 levels, from level 1 to 50.
- **Attack on the whole room:** the first at 11 or 12, then one every 4 to 8 levels. Priests never get one.
- **Utility:** something new every 2 to 4 levels, about as often as attacks. A *better version of the same* utility takes 6 to 13 levels. For a Mage or Druid that's about three times the wait for the next attack.
- **Utility comes early.** Most classes have half or more of it by level 10, and Priests have over a third. A full caster's attacks are spread over the whole climb.
- **Where from:** mostly shops until level 30, drops and chests from 31 to 40, quests from 41 to 50.
- **Never more than 5 levels with nothing new**, for a full caster.

## Who can learn a spell

A spell has a school, a magic level and a character level. A class has a school and a magic level, written `magic = 'Mage-2'`. A character can learn a spell when:

- the school is the same,
- the class's magic level is at least the spell's,
- the character has reached the spell's level, and
- the spell's alignment, if it has one, suits the character.

So the class's magic level decides how much of the school it gets, and how long new spells keep coming:

| Magic level | Classes | Spells a neutral character can learn | The last one comes at |
|---|---|---|---|
| 3 | Mage, Priest, Druid | 58, 50, 53 | 50 |
| 2 | Warlock and Gypsy, Cleric and Missionary | 33, 34 | 40 |
| 1 | Paladin, Ranger | 23, 26 | 25 |

Two schools work differently. Bard songs all have magic level 0, so every Bard can learn all 37. The last is at 40. The Mystic's 18 Kai powers come from training, and the last is at 35.

## Attacks

"Attack" here is anything whose job is damage, with lasting damage such as poison included. A range means the number depends on the character's alignment.

| Class | Attacks learned | One target: at level | Average wait | Whole room: at level | Average wait | Longest wait for any attack |
|---|---|---|---|---|---|---|
| Mage | 25 | 1, 4, 8, 11, 13, 16, 20, 25, 30, 32, 33, 35, 37, 40, 45, 47, 50 | 3.1 | 11, 15, 17, 23, 28, 40, 50 | 6.5 | 5 |
| Warlock, Gypsy | 15 | 1, 4, 8, 11, 13, 16, 20, 25, 30, 32 | 3.4 | 11, 15, 17, 23, 40 | 7.2 | 8 |
| Priest | 12 to 13 | 1, 4, 8, 13, 20, 25, 30, 35, 45, 50 | 5.4 | none | - | 10 |
| Cleric, Missionary | 9 to 10 | 1, 4, 8, 13, 20, 25, 30 | 4.8 | none | - | 5 |
| Paladin | 7 to 8 | 1, 4, 8, 13, 20 | 4.8 | none | - | 5 |
| Druid | 28 to 30 | 1, 4, 8, 10, 13, 18, 20, 22, 23, 30, 35, 37, 40, 45, 50 | 3.5 | 12, 15, 17, 24, 26, 28, 38, 40, 45 | 4.1 to 4.2 | 5 |
| Ranger | 11 | 1, 4, 8, 10, 13, 18, 20 | 3.2 | 12, 15, 17 | 2.5 | 4 |
| Bard | 6 | 3, 10, 11, 16, 22 | 4.8 | 19 | - | 7 |
| Mystic | 4 | 8, 18, 24, 30 | 7.3 | none | - | 10 |

Spells that only hurt the undead count in "Attacks learned" and in the longest wait, but not in the one-target columns. Priests get theirs at 3 and 16.

- One-target attacks come fastest at first: the Mage's first six are 3, 4, 3, 2 and 3 levels apart. From 20 to 30 the wait is 5.
- The first whole-room attack comes after three or four one-target ones.
- Classes that also fight with weapons stop learning attacks early: Paladin and Ranger at 20, Cleric at 30.

## Utility and healing, by what it does

Each cell has the levels where a school gets that kind of spell. The bold number is the average wait from one to the next. `*` marks a level where only some alignments get one.

| What it does | Mage | Priest | Druid | Bard | Mystic |
|---|---|---|---|---|---|
| heal, one person | - | 1, 8, 10, 15, 18, 22, 40, 50* (**6.5 to 7.0**) | 2, 50* (**48.0**) | - | 2 |
| heal, group | - | 10, 17, 24, 30 (**6.7**) | - | - | - |
| heal over time | - | 50* | 11, 15, 32 (**10.5**) | 8, 35 (**27.0**) | 16 |
| cure | - | 7, 12, 13, 14, 18, 23 (**3.2**) | 6, 16 (**10.0**) | - | 6, 35 (**29.0**) |
| armour and guards | 1, 5, 6, 9, 21, 38, 50 (**8.2**) | 5*, 7, 9*, 11, 37* (**4.0 to 8.0**) | 7, 19, 48, 50* (**14.3 to 20.5**) | 24 | 3, 9, 12 (**4.5**) |
| resist an element | 4, 6, 10 (**3.0**) | - | 3, 5, 9, 29 (**8.7**) | 40 | - |
| fight better | 3, 15, 20 (**8.5**) | 2, 6, 10, 15, 19, 25, 45* (**4.6 to 7.2**) | 25 | 2, 21, 28, 30, 40 (**9.5**) | 5, 7, 15, 27 (**7.3**) |
| more blows a round | 12, 22 (**10.0**) | - | - | 15 | 10 |
| raise a stat | - | - | 2 | 4, 5, 6, 7, 9, 23, 24, 26 (**3.1**) | - |
| mana back faster | 16, 47 (**31.0**) | 35*, 37* | 32, 50* (**18.0**) | - | - |
| weaken, one target | 14, 24 (**10.0**) | 2, 9, 11, 19, 42* (**5.7 to 10.0**) | 4, 16 (**12.0**) | 5, 6, 7, 8, 10 (**1.2**) | - |
| weaken, whole room | - | 6, 50* (**44.0**) | - | 3 | - |
| disable, one target | 10, 14, 15 (**2.5**) | 12, 14, 40 (**14.0**) | 14 | 13, 14, 18 (**2.5**) | 21 |
| disable, whole room | 7, 8, 19, 26 (**6.3**) | 21, 25 (**4.0**) | 25 | 12 | - |
| charm a monster | 18 | 16* | 5 | 4 | - |
| stealth | 7 | - | 7 | - | 4 |
| light | 2 | 50* | 1 | - | - |
| look at an item | 5 | - | - | 1 | - |
| open doors | 17 | - | - | - | - |
| carry more | - | - | - | 9 | - |

Three patterns repeat:

- **A main line, upgraded all the way up.** Armour for the Mage, healing for the Priest. It gets five or more steps.
- **A short run.** Resists come at 4, 6 and 10 for the Mage, then stop. Each covers something different, so they aren't upgrades of each other.
- **Once only.** Light, stealth, a charm, opening doors. It works at every level, so it needs no better version.

## How long is the wait?

Average levels between one spell and the next, for everything the class can learn:

| Class | One-target attack | Any attack | Healing, any kind | Utility, any kind | The same utility again | Longest wait for the same utility |
|---|---|---|---|---|---|---|
| Mage | 3.1 | 2.5 | - | 2.0 | 8.2 | 31 |
| Warlock, Gypsy | 3.4 | 3.0 | - | 1.6 | 5.3 | 12 |
| Priest | 5.4 | 4.5 | 3.3 | 2.5 to 3.7 | 6.3 to 10.6 | 26 to 44 |
| Cleric, Missionary | 4.8 | 3.6 | 2.8 | 3.2 to 3.8 | 7.6 | 26 |
| Paladin | 4.8 | 3.2 | 2.8 | 2.9 to 3.3 | 5.7 | 15 |
| Druid | 3.5 | 2.3 | 6.0 to 8.0 | 3.5 to 3.6 | 12.4 to 13.2 | 29 |
| Ranger | 3.2 | 2.1 | 4.7 | 3.0 | 3.0 | 4 |
| Bard | 4.8 | 3.8 | 27.0 | 1.9 | 4.1 | 19 |
| Mystic | 7.3 | 7.3 | 11.0 | 2.7 | 6.2 | 12 |

"The same utility again" is the wait from one spell to the next that does the same job, averaged over every job in the table above that the class gets more than once. Once-only spells have no wait, so they aren't in it.

- **Any new utility** comes about as often as a new attack: every 2.0 levels against 2.5 for the Mage.
- **A better version of a utility you have** takes much longer. A Mage waits 3.1 levels for the next one-target attack and 8.2 for the next step of a utility. For a Druid it's 3.5 against more than 12. A Priest's wait is closer: 5.4 against 6.3 to 10.6.
- **Bards are the other way round.** Songs that help or hinder are their main job, and attacks are the side line.
- **The longest waits are very long.** The Mage's two mana spells are 31 levels apart. That works because the first one stays useful.

The averages hide how early utility comes. This is how many spells of each sort arrive in each ten levels:

| Class | | 1-10 | 11-20 | 21-30 | 31-40 | 41-50 |
|---|---|---|---|---|---|---|
| Mage | attacks | 3 | 7 | 4 | 7 | 4 |
|  | utility | 16 | 10 | 4 | 1 | 2 |
| Warlock, Gypsy | attacks | 3 | 7 | 3 | 2 | 0 |
|  | utility | 12 | 5 | 1 | 0 | 0 |
| Priest | attacks | 4 | 3 to 4 | 2 | 1 | 2 |
|  | healing | 5 | 7 | 4 | 1 | 1 |
|  | utility | 7 to 9 | 7 to 8 | 3 | 1 to 3 | 1 to 3 |
| Cleric, Missionary | attacks | 4 | 3 to 4 | 2 | 0 | 0 |
|  | healing | 5 | 4 | 1 | 0 | 0 |
|  | utility | 6 to 7 | 5 to 6 | 2 | 1 | 0 |
| Paladin | attacks | 4 | 3 to 4 | 0 | 0 | 0 |
|  | healing | 4 | 1 | 0 | 0 | 0 |
|  | utility | 6 to 7 | 3 | 1 | 0 | 0 |
| Druid | attacks | 4 | 8 | 6 | 7 | 3 to 5 |
|  | healing | 2 | 3 | 0 | 1 | 0 to 1 |
|  | utility | 9 | 3 | 3 | 1 | 1 to 3 |
| Ranger | attacks | 4 | 7 | 0 | 0 | 0 |
|  | healing | 2 | 2 | 0 | 0 | 0 |
|  | utility | 9 | 1 | 1 | 0 | 0 |
| Bard | attacks | 2 | 3 | 1 | 0 | 0 |
|  | healing | 1 | 0 | 0 | 1 | 0 |
|  | utility | 15 | 5 | 7 | 2 | 0 |
| Mystic | attacks | 1 | 1 | 2 | 0 | 0 |
|  | healing | 2 | 1 | 0 | 1 | 0 |
|  | utility | 6 | 2 | 2 | 0 | 0 |

A Mage has 16 of 33 utility spells by level 10 and 26 by level 20. Past 30 there are three. From there on, attacks are what a new level brings.

## Where the spells come from

Spells in each school, by source. The Mage, Priest and Druid rows count all alignments.

| School | Levels | Shop | Shop, and drop or chest | Drop, not in a shop | Chest only | Quest or trade | Trainer |
|---|---|---|---|---|---|---|---|
| Mage | 1-10 | 19 | - | - | - | - | - |
| Mage | 11-20 | 12 | 1 | 3 | - | 1 | - |
| Mage | 21-30 | 5 | 2 | 1 | - | - | - |
| Mage | 31-40 | 1 | 1 | 4 | 1 | 1 | - |
| Mage | 41-50 | - | - | - | - | 12 | - |
| Priest | 1-10 | 20 | - | - | - | - | - |
| Priest | 11-20 | 17 | - | 4 | - | - | - |
| Priest | 21-30 | 9 | - | - | - | - | - |
| Priest | 31-40 | 1 | 1 | 2 | 2 | 1 | - |
| Priest | 41-50 | 1 | - | 3 | - | 9 | - |
| Druid | 1-10 | 15 | - | - | - | - | - |
| Druid | 11-20 | 13 | 1 | - | - | - | - |
| Druid | 21-30 | 8 | - | - | 1 | - | - |
| Druid | 31-40 | 1 | 2 | 5 | - | 1 | - |
| Druid | 41-50 | - | - | 1 | - | 11 | - |
| Bard | 1-10 | 18 | - | - | - | - | - |
| Bard | 11-20 | 8 | - | - | - | - | - |
| Bard | 21-30 | 8 | - | - | - | - | - |
| Bard | 31-40 | 3 | - | - | - | - | - |
| Mystic | 1-10 | - | - | - | - | - | 9 |
| Mystic | 11-20 | - | - | - | - | - | 4 |
| Mystic | 21-30 | - | - | - | - | - | 4 |
| Mystic | 31-40 | - | - | - | - | - | 1 |

"Drop" includes a few that are also in a chest, and "Quest or trade" a few that also drop.

- **1 to 10: shops only.** Money and level are the only limits.
- **11 to 30: still shops,** about nine spells in ten. The few drops are extras, such as a mana spell or a group buff. A character without them still has every attack.
- **31 to 40: the change.** Fewer than one in three is in a shop. Most drop from monsters or sit in chests.
- **41 to 50: earned.** Most come from quests, or from someone who trades them for other items.
- **Level 50 is a choice of alignment.** Each of the three schools has nine level 50 spells, three for each alignment. A quest teaches a character the three that suit them.

Bards and Mystics don't follow this. All songs are sold, and all powers are trained. Nothing new comes to either after 40.

## The full lists

What each school gets at every level. Everything is sold in a shop unless it says otherwise in *italics*. `[2]` and `[3]` are the magic level a class needs, and no number means any class of the school.

<details>
<summary>Mage, Warlock and Gypsy</summary>

| Level | Attacks | Utility |
|---|---|---|
| 1 | attack, one target | armour and guards |
| 2 | - | light |
| 3 | - | fight better |
| 4 | attack, one target | resist an element |
| 5 | - | armour and guards; look at an item [2] |
| 6 | - | resist an element; armour and guards [3] |
| 7 | - | disable, whole room; stealth |
| 8 | attack, one target | disable, whole room |
| 9 | - | armour and guards; armour and guards [3] |
| 10 | - | disable, one target; disable, one target [3]; resist an element [3] |
| 11 | attack, one target; attack, whole room | - |
| 12 | - | more blows a round |
| 13 | attack, one target | - |
| 14 | - | disable, one target; weaken, one target |
| 15 | attack, whole room | fight better *drop*; disable, one target [3] *shop or drop* |
| 16 | attack, one target | mana back faster [3] *drop* |
| 17 | lasting damage, whole room | open doors [3] *quest* |
| 18 | - | charm a monster [2] |
| 19 | - | disable, whole room [3] |
| 20 | attack, one target | fight better [3] *drop* |
| 21 | - | armour and guards [3] *drop* |
| 22 | - | more blows a round [3] |
| 23 | attack, whole room [2] | - |
| 24 | - | weaken, one target [2] |
| 25 | attack, one target [2] | - |
| 26 | - | disable, whole room [3] |
| 28 | attack, whole room [3] *shop or drop* | - |
| 30 | attack, one target [2] *shop or chest* | - |
| 32 | attack, one target [2] *drop* | - |
| 33 | attack, one target [3] *chest* | - |
| 35 | attack, one target [3] *shop or drop* | - |
| 37 | attack, one target [3] | - |
| 38 | - | armour and guards [3] *drop* |
| 40 | attack, one target [3] *drop*; attack, whole room [2] *drop or quest*; attack, whole room [3] *drop* | - |
| 45 | attack, one target [3] *quest* | - |
| 47 | attack, one target [3] *quest* | mana back faster [3] *quest* |
| 50 | attack, one target [3] *quest*, one for each alignment; attack, whole room [3] *quest*, one for each alignment | armour and guards [3] *quest*, one for each alignment |

</details>

<details>
<summary>Priest, Cleric, Missionary and Paladin</summary>

| Level | Attacks | Healing | Utility |
|---|---|---|---|
| 1 | attack, one target | heal, one person | - |
| 2 | - | - | fight better; weaken, one target |
| 3 | attack, undead only | - | - |
| 4 | attack, one target | - | - |
| 5 | - | - | armour and guards (good or evil) |
| 6 | - | - | fight better; weaken, whole room |
| 7 | - | cure | armour and guards [3] |
| 8 | attack, one target | heal, one person | - |
| 9 | - | - | armour and guards (good or evil) [3]; weaken, one target |
| 10 | - | heal, group; heal, one person [2] | fight better |
| 11 | - | - | weaken, one target; armour and guards Ã—2, by alignment [3] |
| 12 | - | cure | disable, one target |
| 13 | attack, one target Ã—2, by alignment | cure [2] | - |
| 14 | - | cure [3] | disable, one target |
| 15 | - | heal, one person [2] | fight better Ã—2, by alignment [3] *drop* |
| 16 | attack, undead only | - | charm a monster (evil) [2] |
| 17 | - | heal, group [2] | - |
| 18 | - | cure [3] *drop*; heal, one person [3] *drop* | - |
| 19 | - | - | fight better [2]; weaken, one target [2] |
| 20 | attack, one target | - | - |
| 21 | - | - | disable, whole room [2] |
| 22 | - | heal, one person [3] | - |
| 23 | - | cure [2] | - |
| 24 | - | heal, group [3] | - |
| 25 | attack, one target [2] | - | disable, whole room [3]; fight better |
| 30 | attack, one target [2] | heal, group [3] | - |
| 35 | attack, one target [3] *shop or drop* | - | mana back faster (evil) [3] *drop* |
| 37 | - | - | mana back faster (good) [3]; armour and guards (good or evil) [3] *chest* |
| 40 | - | heal, one person [3] *quest* | disable, one target [2] *drop* |
| 41 | - | cure (good) [3] *not found* | - |
| 42 | - | - | weaken, one target (evil) [3] *drop* |
| 45 | attack, one target [3] *drop* | - | fight better (good) [3]; fight better (evil) [3] *drop or chest* |
| 47 | attack, undead only (good) [3] *not found* | heal, group (good) [3] *not found* | - |
| 50 | attack, one target [3] *quest*, one for each alignment | heal, one person (good or evil) [3] *quest*; heal over time (neutral) [3] *quest* | light (good) [3] *quest*; light (neutral) [3] *quest*; weaken, whole room (evil) [3] *quest* |

</details>

<details>
<summary>Druid and Ranger</summary>

| Level | Attacks | Healing | Utility |
|---|---|---|---|
| 1 | attack, one target | - | light |
| 2 | - | heal, one person | raise a stat |
| 3 | - | - | resist an element |
| 4 | attack, one target | - | weaken, one target |
| 5 | - | - | resist an element; charm a monster |
| 6 | - | cure | - |
| 7 | - | - | armour and guards; stealth |
| 8 | attack, one target | - | - |
| 9 | - | - | resist an element |
| 10 | attack, one target | - | - |
| 11 | - | heal over time | - |
| 12 | attack, whole room | - | - |
| 13 | lasting damage, one target; attack, one target | - | - |
| 14 | - | - | disable, one target |
| 15 | lasting damage, whole room; attack, whole room [2] | heal over time [2] *shop or drop* | - |
| 16 | - | cure | weaken, one target [2] |
| 17 | lasting damage, whole room | - | - |
| 18 | lasting damage, one target | - | - |
| 19 | - | - | armour and guards [2] |
| 20 | attack, one target | - | - |
| 22 | lasting damage, one target [2] | - | - |
| 23 | attack, one target [2] | - | - |
| 24 | attack, whole room [2] | - | - |
| 25 | - | - | disable, whole room [3]; fight better |
| 26 | lasting damage, whole room [3] | - | - |
| 28 | attack, whole room [3] | - | - |
| 29 | - | - | resist an element [3] *chest* |
| 30 | attack, one target [2] | - | - |
| 32 | - | heal over time [3] | mana back faster [3] *drop* |
| 35 | attack, one target [2] *shop or drop* | - | - |
| 37 | attack, one target Ã—2 [3] *drop* | - | - |
| 38 | lasting damage, whole room [2] *shop or drop* | - | - |
| 40 | attack, one target Ã—2 [3] *drop*; attack, whole room [3] *quest* | - | - |
| 45 | attack, one target [3] *drop*; attack, whole room [3] *drop or quest* | - | - |
| 48 | - | - | armour and guards [3] *quest* |
| 50 | attack, one target [3] *quest*, one for each alignment; lasting damage, whole room (good or evil) [3] *quest* | heal, one person (good) [3] *quest* | armour and guards (neutral) [3] *quest*; mana back faster (neutral) [3] *quest* |

</details>

<details>
<summary>Bard</summary>

Every song is sold in a shop.

| Level | Attacks | Healing | Utility |
|---|---|---|---|
| 1 | - | - | look at an item |
| 2 | - | - | fight better |
| 3 | attack, one target | - | weaken, whole room |
| 4 | - | - | raise a stat; charm a monster |
| 5 | - | - | raise a stat; weaken, one target |
| 6 | - | - | raise a stat; weaken, one target |
| 7 | - | - | raise a stat; weaken, one target |
| 8 | - | heal over time | weaken, one target |
| 9 | - | - | carry more; raise a stat |
| 10 | attack, one target | - | weaken, one target |
| 11 | attack, one target | - | - |
| 12 | - | - | disable, whole room |
| 13 | - | - | disable, one target |
| 14 | - | - | disable, one target |
| 15 | - | - | more blows a round |
| 16 | attack, one target | - | - |
| 18 | - | - | disable, one target |
| 19 | attack, whole room | - | - |
| 21 | - | - | fight better |
| 22 | attack, one target | - | - |
| 23 | - | - | raise a stat |
| 24 | - | - | armour and guards; raise a stat |
| 26 | - | - | raise a stat |
| 28 | - | - | fight better |
| 30 | - | - | fight better |
| 35 | - | heal over time | - |
| 40 | - | - | resist an element; fight better |

</details>

<details>
<summary>Mystic</summary>

Every power comes from training. None is bought or found.

| Level | Attacks | Healing | Utility |
|---|---|---|---|
| 2 | - | heal, one person | - |
| 3 | - | - | armour and guards |
| 4 | - | - | stealth |
| 5 | - | - | fight better |
| 6 | - | cure | - |
| 7 | - | - | fight better |
| 8 | attack, one target | - | - |
| 9 | - | - | armour and guards |
| 10 | - | - | more blows a round |
| 12 | - | - | armour and guards |
| 15 | - | - | fight better |
| 16 | - | heal over time | - |
| 18 | lasting damage, one target | - | - |
| 21 | - | - | disable, one target |
| 24 | attack, one target | - | - |
| 27 | - | - | fight better |
| 30 | lasting damage, one target | - | - |
| 35 | - | cure | - |

</details>

"Not found" marks three Priest spells whose scrolls exist, but that no shop, monster, chest or quest we could find gives out.

## A schedule to start from

A plan for a new full caster with 37 spells. That's a little more than a stock magic level 2 class and well under a level 3 one. Swap the kinds for your own.

- **Main** is what the class is for: armour, healing, curses, pets. It gets six steps.
- **Second** is the next most important job, with five steps.
- **Third** is a short run that ends in the twenties.
- **Once** is a spell that needs no better version.

| Level | Attack | Utility | Source |
|---|---|---|---|
| 1 | one target 1 | main 1 | shop |
| 2 | | once: light or the like | shop |
| 3 | | second 1 | shop |
| 4 | one target 2 | | shop |
| 5 | | once | shop |
| 6 | | third 1 | shop |
| 7 | | main 2 | shop |
| 8 | one target 3 | | shop |
| 9 | | once | shop |
| 10 | | second 2 | shop |
| 11 | whole room 1 | | shop |
| 12 | | once: a big one, such as more blows a round | shop |
| 13 | one target 4 | | shop |
| 14 | | third 2 | shop |
| 15 | whole room 2 | | shop |
| 16 | one target 5 | main 3 | shop; main 3 can be a drop |
| 18 | | once | shop |
| 19 | | second 3 | shop or drop |
| 20 | one target 6 | | shop |
| 23 | whole room 3 | | shop |
| 24 | | main 4 | shop |
| 25 | one target 7 | | shop |
| 26 | | third 3 | shop |
| 28 | whole room 4 | | shop and drop |
| 30 | one target 8 | | shop, the last one sold |
| 33 | | second 4 | chest |
| 35 | one target 9 | | drop |
| 38 | | main 5 | drop |
| 40 | one target 10, whole room 5 | | drop, or a trade |
| 45 | one target 11 | | quest or trade |
| 47 | | second 5 | quest or trade |
| 50 | one target 12, whole room 6 | main 6 | quest |

It keeps the stock rhythm: a new attack every 3.3 levels on average, never more than 5 levels with nothing new, and the same utility again after about 10.

To fit it to another sort of class:

| Your class | Change |
|---|---|
| Part caster, part fighter (magic level 2) | Stop after 40. Drop half of the attacks past 20 |
| Fighter with a few spells (magic level 1) | Stop at 25. About five attacks, the main line to step 4 |
| Healer | Make healing the main line and group healing the second. Leave out the whole-room attacks. Give two attacks on the undead |
| Helper, like a Bard | Swap the columns: five or six attacks in all, and something that helps or hinders every two levels |
| Trained powers, like a Mystic | One power at every level from 2 to 10, then one about every 3 levels. No sources to plan |

## The checklist

Copy this into your class's design notes and fill it in.

**The class**

- [ ] The school and magic level are chosen: `magic = 'Mage-2'`.
- [ ] You've counted the stock spells in. A pack can't add a school, so your class shares a stock one and can read every stock scroll of that school up to its magic level. Your own spells come on top.
- [ ] If your spells are for this class only, their scrolls say so with `classes`. Otherwise every class of the school can learn them.
- [ ] The main job is written in one line, and so are the second and third.

**Attacks**

- [ ] There's an attack at level 1.
- [ ] One-target attacks are 3 to 5 levels apart, as far as the class's magic goes.
- [ ] The first whole-room attack is at 11 or later, or there are none, on purpose.
- [ ] No wait for an attack is over 5 levels (up to 10 if attacking isn't the main job).

**Utility**

- [ ] Every utility spell is marked main, second, third or once.
- [ ] The main line has a step at least every 14 levels, up to 50.
- [ ] Each step is worth casting over the last one. If it isn't, make it a once-only spell.
- [ ] Close to half of the utility is in by level 10, and most of it by 20.
- [ ] Nothing the class can't play without waits past level 12.

**The whole list**

- [ ] No more than 5 levels go by with nothing new.
- [ ] No level has more than three new spells, 50 aside.
- [ ] A character's list fits in the spellbook's 100 slots, with the school's stock spells counted.

**Sources**

- [ ] Every spell has a source, and you've learned each one in play from that source.
- [ ] Levels 1 to 10 are all in shops a new character can reach.
- [ ] No attack before 30 is *only* a drop.
- [ ] From 31 on, most are drops, chests or quests, from monsters that suit the level.
- [ ] The level 50 spells come from a quest.
- [ ] If spells have alignments, each alignment gets the same number at the same levels.

### Making each source

| Source | How | See |
|---|---|---|
| The spell | `sm.define.spell`, with `level` and `magic` | [Definitions](api/definitions.md) |
| A scroll that teaches it | an item with the ability `LinkSpell`, set to the spell's number | [Weapon enchants](../tutorials/weapon-enchants.md) |
| Shop | the scroll in a shop's `items` | [Weapon enchants](../tutorials/weapon-enchants.md) |
| Drop | `m:drop(scroll)` in the `monster_loot` hook | [Monsters](api/monsters.md) |
| Chest | the scroll in the chest's loot | [Items, shops and a treasure chest](../tutorials/armsman-weapons.md) |
| Quest | give the scroll as the reward with `p:give`, or teach the spell at once with the `learnspell` clause in a text block | [The quest tracker](../tutorials/quests.md) |
| Training | the Kai school. Every Kai class learns every Kai power unless the `learns_power` hook answers `false` | [Hooks](hooks.md) |

## How this was measured

<details>
<summary>What was counted, and how</summary>

- The numbers come from the stock game data, for spells a player can learn. Spells that only monsters or items cast aren't counted.
- A spell is in a shop if a scroll for it is on the shelf of a shop that has a room. It's a drop if a monster that can appear in the game carries the scroll. Chests, trades and quests were traced through the game's text scripts.
- A spell in both a shop and another source counts as a shop spell in what's said above, since a player can always buy it.
- Every spell was sorted by hand into one job, the main one. An armour spell that also hurts attackers is armour.
- Waits are between levels, not spells: two spells at one level are one arrival. The wait before the first isn't counted.
- The three "not found" Priest spells are in the full lists but not in the counts or waits.
- Spells that packs add aren't counted.

</details>
