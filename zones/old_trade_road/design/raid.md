# The raid on Silvermere (design)

War-horns in the north, and the tribes come down the [goatpath](goatpath.md). They cross the Western Bridge, break into
Silvermere, and go for the sheriff and the mayor in the bank. It's a world event, built on
[events.md](../../../systems/events/design/events.md).

**Status: built** (`raid/`), and not yet played. Section 9 has how often the city falls, measured on the real thing. `#debug event schedule` shows
how long until the next.

**It doesn't scale and it isn't announced.** It gives plenty of warning, in clues players learn to read. Then they find
somewhere safe, or risk their lives for the experience and the gold.

## 1. In short

| | |
|---|---|
| **The boss** | spawns in one room at the north end of the goatpath. Killing him ends the raid at once, and he drops a chest |
| **The raiders** | groups of 6, one every 2 minutes, from the room south of him |
| **They want** | the sheriff and the mayor, in the Bank of Godfrey |
| **The city sends** | groups of 3 watchmen towards the bridge, and a runner to the army's camp |
| **The camp sends** | up to 8 soldiers, if the message gets there |
| **It comes** | 3 to 12 hours after the server starts, then 7 to 21 hours after the last one began. An hour sooner for each orc war-shaman players kill |
| **It lasts** | 2 hours. If the city falls, until it's freed |
| **If nobody helps** | the city falls about 78% of the time |

## 2. The way to the boss, and the boss

- **Where:** the Banner, the dead end north of the raiders' camp. Its usual lair stands empty for the raid.
- **Getting to him is the hard part.** Once there, he's a plain fight.
- **He never leaves it.** He's the way to end the raid, for a party that goes and gets him.
- **His death** ends it at once: *"A war-horn sounds, breaks off, and is not answered."*
- **He drops a chest,** with much better loot than anything on the path. Only from a kill.
- **At 2 hours he's gone,** and so is the chest. That's the kill timer.

### The garrison

**The three rooms between the crossing and him** (n1, n2 and n3 on the goatpath's map) each hold **8 orcs and goblins,** drawn from the path's kinds, more
warriors and berserkers than casters.

- **They're there when a player walks in,** as a lair is. A room that's been cleared stays clear for the rest of the raid.
- **Nobody gets past them.** The way on from each room is shut to players until its eight are dead: they fight for the first room, then the
  second, then the third, and only then is the way to him open. The Tents and the Cook Fires are shut with it. The way back is always open.
  Any that ran after somebody and stayed there come back to their room when the next player tries to pass.
- **You can't rest.** While a player is anywhere from n1 to the boss's room, a chasing group of 4 comes out of the Tents or the Cook Fires every 2 to 3
  minutes and goes straight for them. It keeps on for as long as anyone is there, the fight with the boss included.
- **The raiding groups** leave from n3 every 2 minutes too, and fight anyone in their way.

### The boss himself

- **1,500 hit points,** armour 35/3, two blows a round of 5-18, now and then 10-28. That's all: no spells, no tricks, and he never leaves the room.
- **Every fifth round he calls an orc,** a runt of 25 hit points that a group kills in a round.

### How hard it is

Simulated with parties of level 12, by [goatpath/boss.py](goatpath/boss.py). The whole climb is three rooms of 8, a chasing group after each, and
then him, with little rest between:

| | Four players | Six |
|---|---|---|
| Kill him | 77 to 80% | nearly always |
| Never reach him | 10 to 15% | nearly never |
| His own fight, coming to it fresh | 30 rounds (2½ minutes), won 99% | 18 rounds |

With rooms of 6 four players nearly always make it, so 8 is where the climb starts to hurt. **It leaves out mana:** the simulated priest never runs dry, so
real parties will do worse, and the chasing groups will count for more. A lone player has no chance.

### The war chest

Between two stock chests:

| Chest | What it gives, on average |
|---|---|
| **Alder chest** | about 6 gems worth 850 gold, and 3 or 4 pieces of gear, a glowing broadsword or gilded robes most often. Little of it is above level 10 |
| **The war chest** | the table below: 2 or 3 pieces, some of them level 15 to 25 |
| **Large chest,** in the Royal Treasure Vault (8/707) | 4 pieces for levels 15 to 25, out of four kinds: the diamond-studded ring, the mithril-runed tunic, the large silvery cross and the pristine scroll. And one roll from the alder chest's table |

> *An iron-bound war chest with a rearing black horse burned into the lid. It has been carried a long way by people who didn't
> look after it.*

| | How many | What |
|---|---|---|
| **Coin** | always | 50 to 100 gold |
| **Small gems** | 4 to 6 | the stock ones worth 10 to 100 gold |
| **A large gem** | 1 | garnet, topaz, pearl, aquamarine or an opal: 500 to 1,000 gold |
| **Good gear** | 2 | from the first list below, each as likely as the next |
| **Something magical** | 1 in 2 chests | from the second |
| **The prize** | 1 in 10 chests | from the third |
| **The black horse banner** | always | new, below |
| **The tribes' war-horn** | 1 in 10 chests | new, below |

| List | Stock items |
|---|---|
| **Good gear** | glowing broadsword, glowing warhammer, dwarven axe, dwarven hammer, three-headed flail, black steel halberd, bladed staff, ashwood staff; fine breastplate, silvery plate corselet, runed chainmail hauberk, ogre-skin shirt, runed robes, silvery shield |
| **Magical** | elven cloak, elven boots, eagle helm, ethereal amulet, fingerbone bracelet, crimson cloak |
| **The prize** | gauntlets of power, belt of might, shadow cloak, mithril ring |

**Two new items:**

- **The black horse banner:** a quest item. TURN IN BANNER to Captain Janus, or to the royal army's captain in the camp, for **50,000 experience, split
  evenly over the group:** four players get 12,500 each. One a chest, and it can be turned in after every raid that's won.
- **The tribes' war-horn:** USE HORN, once a day, and the whole zone hears what it hears when a raid begins. That's all it does. Whoever has learned what the
  horns mean will run for it.

**Left out on purpose:** the large chest's own four pieces, so there's still a reason to go there, and starsteel, adamantite, the vorpal sword and
the sunsword.

**To check first:** that a pack's chest can open by a script of the pack's, as the stock ones open by a spell and a table.

## 3. The raiders

- **Groups of 6,** drawn at random from the goatpath's own nine kinds, but for the stalker: warriors and mercenaries mostly,
  sentries, and now and then a berserker, a shaman, a mage or a priest. They pay what those pay.
- **A group every 2 minutes,** and never more than 48 raiders alive.
- **A room every 15 seconds.** A fight holds a group until it's over.
- **They attack any player they meet,** of any level.

**The route, 71 rooms, about 18 minutes with nothing in the way:**

| Leg | Rooms |
|---|---|
| The raiders' camp, over the road, down the goatpath | 22 |
| The Western Bridge and the road south | 17 |
| The Western Gate and Crown Street | 18 |
| Bridge Street, down to Silver Street | 5 |
| Silver Street and Sovereign Street to the bank | 9 |

In the simulation the first group is in the bank after about 25 minutes.

## 4. The city

**While the raid is on:**

- **City guards** are replaced by event ones: 100 hit points, armour 35/3, two blows of 5-18, **no regeneration.** One is
  better than any raider, but they wear down. A post is filled again 7½ minutes after it falls (5 in the first plan, which made the city too strong).
- **Watchmen,** like the army's soldiers at the Western Gate (46 hit points), leave the sheriff's street in groups of 3 every
  3 minutes and make for the bridge. At most 12 are out at once. No regeneration.
- **The sheriff and the mayor** are in the bank, as event versions: the sheriff 500 hit points, armour 50/5, three blows of 10-30.
  The mayor 250, armour 35/1, two blows of 6-20. The real ones are away until it's over. The stock sheriff has 1,000 hit points and gets 150
  back every 30 seconds, so no raid would ever kill him.
- **The bank stops being a protected room,** or nobody could fight in it, players included. That also lets players attack each
  other there, until the raid is over.

**Players can heal and strengthen the defenders.** None of them heals by itself, so a priest standing with them can turn a fight:

- **Who:** everyone the event puts on the city's side: city guards, watchmen, the camp's soldiers, the runner and his bodyguards, the
  sheriff and the mayor.
- **What:** any healing or buff that can be cast on another player, cast the same way: `cast mend sheriff`, `cast bless soldier`.
- **Not** spells for the caster alone, or a party's area spells, which don't reach pets either.
- **Never the raiders,** nor any ordinary monster.

**If both die, Silvermere is taken:**

- Guards stop spawning in the city. Raiders already there stay, and hold the bank and Bridge Street.
- It stays taken until **no raider is left in the bank or on Bridge Street.** Then the real guards, sheriff and mayor come back.
- Players free it by killing them all, or the counter-attack does.

**When raiders are unpinned.** Unpinned, a raider stays where it is, and wakes when a player comes near. It still counts as holding the city until
it's dead.

| Where it is | When |
|---|---|
| **On the goatpath or the Old Trade Road** | at once, when the boss dies or leaves |
| **In Silvermere** | when a third are left of those there as the last new group came in |

The counter-attack pins those in a room again as it walks in.

**The counter-attack:** an hour after the city falls, if nobody has freed it, the royal army marches from the camp to the bank. Groups of 8 with an officer, each soldier
as strong as an event city guard, one group every 10 minutes until the bank and Bridge Street are clear. Players can go with them, and heal them. It comes whether
or not the message ever got through.

## 5. The message

**The runner** starts from the sheriff's room on Silver Street as the raid begins. Anyone there sees it:

> *The sheriff presses a sealed letter into a runner's hands. "Get this missive to the royal camp on the other side of the Silver
> River. We need assistance!"*

- **He has 30 hit points,** and two bodyguards of 20. There's one of him a raid. They walk a room every 15 seconds: 57 rooms, about
  14 minutes.
- **Raiders go for him first,** before anyone else in the room. One or two blows kill him.
- **On his own he never makes it:** not once in 400 simulated raids. He meets the first group on the road south of the bridge.
- **He can be escorted.** Clear the way ahead of him.

| How the message gets there | Who is paid | Experience |
|---|---|---|
| **The runner arrives.** 15 seconds after he walks into the captain's room, he hands it over | every player in the room then | 5,000 |
| **He's dead, and a player brings the letter.** He drops a *request for aid*; TURN IN REQUEST to the captain | everyone in that player's party | 3,000 |

It counts once a raid, whichever way. The letter crumbles when the raid ends.

**Then the camp sends soldiers:** up to 8, topped up to 8 every 5 minutes, walking the 16 rooms from the captain's tent to the bridge. They
fight there until they die. No regeneration, so they wear down too.

## 6. How it ends

| End | How | What follows |
|---|---|---|
| **The boss dies** | players | the horns break off. No more raiders come. **The real guards return at once,** at full strength, and hunt down any raiders left in the city. Those outside it are unpinned and stay about until somebody kills them |
| **2 hours, city standing** | the clock | the boss leaves. No chest. Otherwise as if he had died: the real guards return, and raiders outside the city are unpinned |
| **The city is taken** | the sheriff and the mayor both dead | it runs past the 2 hours, until the city is freed |

**Once the city is taken,** the boss still leaves at 2 hours, and no new groups come after that. Killing him before then brings the real
guards back, and they free the city.

## 7. The clues

| When | Who | What |
|---|---|---|
| It begins | the road, the goatpath, the camp and the whole city | *"Far to the north, a war-horn sounds. Another answers it, and another."* |
| The first minutes | the road from room 25 on | *"Drums are beating, somewhere behind the orc hole."* |
| A group is 3 rooms away or less | those rooms, on the goatpath | *"Loose stones clatter down the rocks."* |
| One nears the river | the bridge and the rooms beside it | *"The birds go up out of the reeds, all at once."* |
| One is through the gate | the city | *"Bells begin to ring along the west wall."* |
| The city is taken | road and city | *"The bells stop."* |
| The boss dies | everyone who heard the start | *"A war-horn sounds, breaks off, and is not answered."* |

**Where a player learns what they mean,** by asking about HORNS:

- **Captain Janus:** *"One horn, they're boasting. Three, they're coming. Get off the road."*
- **The sergeant at the army's camp:** they always hear the horns, and never see a raid go by.
- **The orc prisoner:** *"Horn for the road? No. Horn for the goats."*

**Where it's safe:** the warmage camp, the army's camp, and any part of the city off the route.

## 8. Is the server big enough?

Only monsters on the active monster list act, and it has `game.buffers.monsbuf` places (300 by default). The raid had at most
75 monsters out at once in the simulation, and a party on its way to the boss wakes about 15 more.

- **At the start it checks:** the places that aren't already held by pinned monsters (pets, say) must be at least twice the raid's
  peak, so about 180. The default passes.
- **If they aren't,** it writes a warning to the server log and shows it to every admin logged in: *"The raid on Silvermere needs 180 free places on
  the active monster list and has 90. Running the small version. Raise game.buffers.monsbuf."*
- **The small version** has the boss, the runner and the city's defenders, but only **one group of raiders at a time.** The next comes when the
  last is dead.

**The small version can't take the city by itself:** in 200 simulated raids no group ever reached the bank. It's still a raid with a boss to hunt.

## 9. The numbers

Whole raids with no players, 400 of each by the plan's simulation, [goatpath/raid.py](goatpath/raid.py), and 60 of each by the game itself
(`raids_nobody_stops` in `tests/raid_city.rs`):

| | The city falls, simulated | The city falls, built |
|---|---|---|
| Nobody helps | 70% | 78% |
| The camp helps from 10 min | 39% | 33% |
| The camp helps from 30 min | 44% | 38% |
| The camp helps from 60 min | 54% | 45% |

The counter-attack frees what falls: 15 taken cities of 15, 78 to 80 minutes after the fall.

**What moves it most,** in the simulation, is the sheriff's hit points: 450 gives about 80%, 550 about 57%. That's the one to turn once it's been tried on a server.
It goes in `[settings]` with the rest.

**What both leave out:** players and their healing. 60 raids are enough to tell 70% from 30%, not from 80%.

## 10. What the engine needs

| Gap | For |
|---|---|
| **`long_tick`,** with its budget | the event itself ([events.md](../../../systems/events/design/events.md)) |
| **Monsters through a map change** | the road and the city are different maps, and no monster can walk between them |
| **Lifting a room's protection** while running | fighting in the bank |
| **`before_spawn` that refuses a spawn, or changes its kind** | event guards for real ones, and no guards in a taken city |
| **The active monster list's size, and how much is pinned** | section 8 |
| **Helpful spells on a friendly monster:** a field on its kind, say `friendly_spells = true` | healing and buffing the defenders. The engine allows it for pets only |
| **A line in the server's log from a script** | section 8. Showing it to the admins online works today |

Each is a small pull request of its own in silvermere-lua, with its tests.

## 11. In what order

1. The engine's seven.
2. The events library, with bands, unwatched fights and its debug command.
3. The goatpath's rooms and monsters.
4. **The march:** the boss, the raiders, the route as far as the gate. The horns.
5. **The city:** event guards, the watchmen, the bank, taken and freed.
6. **The message:** the runner and the letter. It needs the army's camp, at least the way to the captain's tent.
7. **The soldiers,** the server check and the small version.
8. **The counter-attack.**
9. **The war chest** and its two new items.

## 12. Tests

- The boss's death ends it in every stage, and the real guards are back in the same tick.
- A garrison room holds 8, and once cleared stays clear. No player gets past one that isn't, and anyone can go back. A chasing group finds the players within 3 minutes, every time, and none comes when nobody is there.
- The boss calls one orc every fifth round, and does nothing else.
- Two hours with nobody near ends it, and he drops nothing.
- The boss's death or leaving unpins every raider outside the city in the same tick. In the city the pins go when a third are left, and a room of unpinned ones still
  counts as held.
- A banner pays 50,000 in all, split over the group, from either captain, once.
- An hour after the fall the counter-attack marches, and frees a city no player goes near.
- Every chest holds two pieces of gear, and nothing from outside the lists.
- Both chiefs dead: no guard spawns anywhere in the city until the bank and Bridge Street are clear. Then the real sheriff and mayor are back, once each.
- The bank is protected again after every kind of end, and after a restart.
- Escorted, the runner delivers 15 seconds after he arrives, and pays those in the room. Killed, he drops one letter, and it pays the party, once.
- Soldiers come after either, never more than 8, and nobody in the event regenerates.
- A heal and a buff land on every kind of defender, and the buff changes its fights, watched or not. Neither can be cast on a raider.
- A short monster list warns in the log and to admins only, and there's never a second group.
- The server stopped in each stage carries on from it.

## 13. Still to settle

Nothing. The numbers are first ones, to be tried on a server.
