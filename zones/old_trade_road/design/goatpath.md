# The old goatpath (design)

Orcs and goblins keep turning up at the Western Bridge. The army holds the road north of it, and swears that
nothing has come past the gate. Nothing has. The raiders use an old goatpath through the crags. It crosses the road
behind the orc hole and comes out at the river.

**Status: built** (`goatpath.lua`, and its rooms in `areas/goatpath.json`), and not yet played. The path is a place to level above 10, on a par with the dark cultists, clerics,
priests and paladins under the black house. The raid
that comes down it is a world event, with a design of its own: [raid.md](raid.md).

## 1. The road goes on

Today the road ends at the orc hole. It gets **13 more rooms**, and the hole becomes a turning off it:

- **Room 33 is a fork.** Northwest is the hole, as now. The road goes on north.
- **Rooms 34 to 46:** `N N NW W NW W NW N N NW W NW NW`. It's in worse repair the further it goes: missing stones, grass, then
  hardly a road.
- **Room 36 is the crossing,** just behind the hole, where the goatpath cuts over the road.
- **Room 46 is the Broken Bridge:** a gorge, two stone piers and nothing between them. It's the end of the Old Trade
  Road, and where the next zone starts. It's the old bridge with the red X on Captain Janus's map.

**What lives there:** an orc sentry or a half-orc mercenary, one each in rooms 38, 41 and 44. Nothing at the Broken Bridge itself.

## 2. The map

Dead ends are in `<angle brackets>`, and rooms where one monster lairs have a `*`. It's a sketch, not to scale.

```
 to the Broken Bridge (46)
        \
        [39]--[38]                  <Banner>
                 \                     |
                  \       <Tents>--[  n3  ]--<Cook Fires>
                   \                  |
                    \              [  n2* ]
                     \            /
                      \       [ n1 ]
                       \        |
                       [37]--[ 36 ]     the crossing
                            /     \
                        [ g1 ]    [35]
                          |         |
                        [ g2 ] (hole) [34]
                          |         \  |
                        [ g3*]       [33]  the fork
                          |              \
                        [ g4 ]            the road, and the camp's gate at 28
                          |
<The Weeping Cave>--[ ]--[ ]--[ g5 ]
                          |
                        [ g6*]
                             \
                            [ g7 ]        <The Overlook>
                               |         /
                            [ g8 ]    [ ]
                                 \   /
                                 [ g9*]
                                      \
                                    [ g10 ]--[ g11 ]
                                                   \
                                                  [ g12*]
                                                 /       \
                                  the fold    [ ]       [ g13 ]--[ g14 ]
                                               |                        \
                              <The Hut>-----[    ]                    [ g15*]--[ g16 ]--[ g17*]--[ g18 ] . . [17]
                                               |                                  |                    hidden
                                           <The Pen>                             [ ]
                                                                                /
                                                                              [ ]
                                                                               |
                                                                      <The Sunken Barge>
```

| Part | Rooms | Dead ends |
|---|---|---|
| The main path, crossing to river: `SW S S S S S SE S SE SE E SE SE E SE E E E` from room 36 | 18 | |
| The raiders' camp, north of the road: `N NE N`, then N, W and E | 6 | the Banner, the Tents, the Cook Fires |
| The Weeping Cave, off g5: `W SW W` | 3 | 1 |
| The Overlook, off g9: `NE NE` | 2 | 1 |
| The goatherd's fold, off g12: `SW S`, then W and S | 4 | the Hut, the Pen |
| The reeds, off g16: `S SW S` | 3 | the Sunken Barge |
| **In all** | **36** | **8** |

The layout was checked by script against the road, the hole, the farm lane and the army's camp: no two rooms share a square.

## 3. Ways in

- **From the road,** at the crossing (36), three rooms past the hole. Goat skulls on poles, and a black
  horse daubed on a stone. Nothing says what level it's for. The hole itself has no way onto the path.
- **From the bridge,** a hidden exit west from room 17, found with SEARCH. For an hour after a raid, room 17's description
  gains *"The reeds on the west side have been trampled flat, by a lot of feet."*, and SEARCH always finds it.
- **From inside,** the way out to room 17 is never hidden, so nobody is stuck.

The raiders go through the hidden exit as the Bull goes through his: the exit's `before_pass` lets them.

**LOOK CAMP** from the Overlook shows the army's camp from above: how many wagons are in, and how strong the bridge is.

## 4. The monsters

Set against what's under the black house, in the same two grades: **the lesser** like the dark cultist (50 hit points), and
**the greater** like the dark cleric, priest and paladin (75 to 90). The accuracy and damage are a first set, measured below.

| Monster | Hit points | Armour | Attacks a round | Damage | Like |
|---|---|---|---|---|---|
| **Orc sentry** | 46 | 15/1 | 1-2 | 2-12, sometimes 3-18 | the stock one, unchanged. Lesser |
| **Half-orc mercenary** | 60 | 20/1 | 1-2 | 3-12 | the slums' mercenary, tougher. Lesser |
| **Goblin warrior** | 60 | 20/1 | 2 | 2-10, sometimes 3-14 | the cultist. Lesser |
| **Orc warrior** | 85 | 30/2 | 1-2 | 3-15, sometimes 5-20 | the cleric, no spells |
| **Orc berserker** | 90 | 30/3 | 2, or 3 | 2-10, sometimes 4-14 | the paladin |
| **Goblin stalker** | 70 | 25/1 | 2 | 3-11 | |
| **Goblin shaman** | 70 | 15/1 | 1 | 2-8, and a hex 45% of rounds, 4-14 | |
| **Orc mage** | 65 | 10/0 | 1 | 2-7, and a fire bolt 50% of rounds, 6-18 | |
| **Orc priest** | 75 | 10/1 | 1 | 3-12, and a dark prayer 40% of rounds, 4-14 | the priest |

### Orc berserker: going berserk

- **At the end of a round** in which he fought, a 10% chance. *"The orc berserker howls and tears at his own flesh!"*
- **It costs him** 25% of his full hit points (22). With no more than that left he doesn't do it, so he never kills himself.
- **For the next round** he has 150% energy: three blows for his usual two.

### Goblin stalker: the backstab

- **It comes in without a word.** No arrival line is shown, though anyone who looks sees it.
- **Its first blow in a fight is a backstab,** for 1.5 times a swing's damage: 4-16. The others are ordinary. Once it has moved
  to another room it can do it again.
- **Two or three are always out on the paths,** pinned, so they roam with nobody near. Every medium tick (3 seconds) each one that
  isn't fighting has a 35% chance to take a step: a room every 9 seconds or so.
- **They go anywhere on the 36 rooms.** They cross the road at room 36 and don't stop on it.
- **When one dies** and that leaves fewer than two, another comes at once, in a room with no player in it or beside it. The third
  comes back after 5 minutes.

### Orc priest: the larva

> *This gaunt orc was a priest of something else once. Its skin has gone grey and wet, and shapes like tentacles coil
> slowly underneath, as though they were looking for a way out. It smiles at you, and something behind its teeth moves.*

- **5% of its attacks** are the spit: *"The orc priest spits a strange larva at you! It burrows under your skin!"* It has to hit.
- **It's a poison.** It lasts 12 rounds (1 minute), and every 2 to 4 rounds it does 5 to 7: *"Something squirms under your skin for 6
  damage!"* The last bite is in the last round. That's 25 in all on average, and 15 to 42.
- **Any cure poison ends it,** and those immune to poison never get it. A second larva starts the minute again. They don't add up.
- **It otherwise falls quickly,** as the dark priests do.

### How they measure up

One at a time, simulated: damage a round against a lightly and a heavily armoured character, and how long a lone level 12
warrior takes to kill it.

| | Damage, armour 28 | Damage, armour 45 | Rounds to kill |
|---|---|---|---|
| Dark cultist | 5.6 | 0.5 | 2.1 |
| Dark cleric | 4.9 | 2.0 | 4.3 |
| Dark priest | 4.4 | 4.0 | 3.0 |
| Dark paladin | 7.7 | 2.9 | 4.9 |
| Orc sentry | 3.7 | 0.4 | 2.1 |
| Half-orc mercenary | 6.8 | 0.5 | 2.6 |
| Goblin warrior | 6.6 | 0.5 | 2.6 |
| Orc warrior | 8.1 | 3.0 | 4.3 |
| Orc berserker | 9.0 | 2.4 | 4.6 |
| Goblin stalker | 9.8 | 2.9 | 3.2 |
| Goblin shaman | 5.1 | 4.2 | 2.9 |
| Orc mage | 6.4 | 6.0 | 2.5 |
| Orc priest | 6.4 | 4.2 | 3.0 |

A whole lair, black house against goatpath, drawn at random from all of each:

| Party | Lair | Wins | Hit points lost |
|---|---|---|---|
| a warrior alone | 2 | 100% and 100% | 21 and 20 |
| a warrior alone | 3 | 99% and 99% | 45 and 42 |
| a warrior alone | 4 | 88% and 88% | 73 and 71 |
| two fighters | 2 | 100% and 100% | 15 and 14 |
| two fighters | 3 | 100% and 100% | 31 and 31 |
| two fighters | 4 | 100% and 100% | 56 and 54 |
| four, with a priest and a mage | 2 | 100% and 100% | 12 and 12 |
| four, with a priest and a mage | 3 | 100% and 100% | 28 and 28 |
| four, with a priest and a mage | 4 | 100% and 100% | 49 and 52 |

**What that leaves out:** the characters are guesses, nobody flees or uses class powers, and curses, resistances and
dodging aren't there. The script is [goatpath/balance.py](goatpath/balance.py).

### What they pay

| Grade | Who | Experience | Coins, up to |
|---|---|---|---|
| **Greater** | shaman, mage, priest | 150 | 25 silver and 3 gold |
| | orc warrior, stalker | 155 | 25 silver and 3 gold |
| | berserker | 160 | 25 silver and 3 gold |
| **Lesser** | goblin warrior, half-orc mercenary | 50, as the dark cultist | 10 silver |
| | orc sentry, the stock one | its own 35 | its own 7 silver |

## 5. Who is where

**On the main path** a lair is **one monster**: n2, g3, g6, g9, g12, g15 and g17. The rooms between are empty, but for the stalkers.

**In a dead end** it's **2 to 4, on a curve:** 2 a quarter of the time, 3 half, 4 a quarter. It's drawn when a player walks into an empty
one, and it fills again 5 minutes after the last is killed.

| Where | Who, the likeliest first |
|---|---|
| Main path | goblin warrior, orc warrior, half-orc mercenary, orc sentry, berserker |
| **The Tents** | orc warriors, berserkers |
| **The Cook Fires** | goblin warriors, half-orc mercenaries, a shaman |
| **The Banner** | berserkers, an orc warrior, an orc mage |
| **The Weeping Cave** | orc priests, an orc warrior. The walls are wet, and it isn't water |
| **The Overlook** | goblin warriors, a goblin shaman |
| **The Hut** | orc mages, an orc sentry |
| **The Pen** | goblin warriors, orc warriors. The goats are long gone |
| **The Sunken Barge** | goblin shamans, goblin warriors, an orc priest |

**At most one priest, mage or shaman in a lair of 2,** and two in a larger one, except the Weeping Cave. Four casters at once would
hurt far more than the table above says.

## 6. The raid

Every few hours the tribes come down this path to Silvermere, with a boss at the Banner while it lasts. That's
[raid.md](raid.md). They leave the path's own monsters alone, and the other way round.

**Emblems:** today only what the orc hole spawned drops a black horse emblem (10%). The raiders and the goatpath's own orcs and
goblins should too, so Janus's bounty pays here as well. That's one check in `janus_emblems.lua`.

## 7. A quest: how are they getting past us?

From the camp's commander, for players who find the camp before the path:

1. The commander is sure that nothing has passed the gate, and asks the player to find out how they do it.
2. The player walks the goatpath from one end to the other.
3. Reporting back pays once. After it, SEARCH at room 17 always works for that player.

It needs the quest tracker's `visit` objectives, which aren't built, or a few lines of the pack's own.

## 8. What it's built with

| Need | How |
|---|---|
| Berserk | a `fighter` hook makes his blows cost two thirds as much for a round, which is 150% energy |
| Backstab | a `damage_roll` hook on the stalker's first blow, and `m:walk` with `quiet` |
| Stalkers | pinned, type `Lair`, walked by the pack on `medium_tick`, as the Bull is |
| The larva | a second attack at 5% with a `hitspell`, and its bites on `round_tick`, as the toad's venom |
| Shaman, mage and priest | each its own spell in the Monster school |
| **2 to 4 on a curve** | **missing:** `commons`' lairs hold a fixed number, or one for each player. A small addition to `commons` first |

Nothing here needs a change to silvermere-lua. Only the raid does.

## 9. In what order

1. **The road's 13 rooms,** the fork, the crossing and the Broken Bridge.
2. **Lairs that roll how many,** in `commons`.
3. **The fighters:** goblin and orc warriors, the mercenary, the sentry, the berserker.
4. **The casters:** shaman, mage, and the priest with his larva.
5. **The goatpath's 36 rooms,** its lairs and its hidden end.
6. **The stalkers.**
7. **LOOK CAMP,** once the camp has supplies to show.
8. **The raid** ([raid.md](raid.md)).
9. **The quest.**

## 10. Tests

- Every room is reached from both ends, and nobody is ever stuck inside. No way leads from the hole to the path.
- The hidden end can't be found without SEARCH, and is always found after a raid.
- No two rooms share a square, checked by the zone map script.
- A dead end holds 2, 3 or 4, in about the proportions above, and a main path lair one.
- A berserker pays 22 hit points and has three blows for exactly one round, and never kills himself.
- A stalker's first blow is a backstab, and its second isn't. After a walk it is again.
- There are 2 or 3 stalkers after a kill, after an hour with nobody on, and after a restart.
- The larva lasts 12 rounds, bites 3 to 6 times, and any cure poison ends it.
