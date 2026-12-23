# The trade post and its caravans (design)

**Status: a proposal, second draft,** with your answers to the first one in it. Nothing is built. Section 9 has what's still open. Numbers
marked *proposed* are mine to change.

Across the gorge the old trade road turns east, and comes to a trading post straight north of Silvermere. The black horse has it surrounded.
Two or three times in two days a caravan sets out for the city all the same, and most never get there unless somebody walks with them. A wagon
that does opens shop in the park, and sells things nobody else has.

## 1. In short

| | |
|---|---|
| **The bridge** | a new one over the gorge, where the Broken Bridge is now |
| **The road** | about 60 rooms, north and then curving east |
| **The post** | **Fourways:** longer east to west, 12 buildings, 7 roads |
| **Dead ends** | six of the seven roads, 20 rooms each, for zones to come |
| **In the wizard's tower** | a trainer for levels 15 to 30, and shops that fill the Blue Tower's gaps |
| **The caravan** | every **13 to 21 hours.** 3 wagons seven times in ten, otherwise 4. Each with 1 or 2 merchants and 2 or 3 guards |
| **With no help** | about 7 caravans in 10 are lost, every wagon |
| **The prize** | a shop in the park for each wagon that arrives with a merchant |

About 210 new rooms, all on the Old Trade Road's own map. They're numbered after the ones there now, so no room changes its number.

## 2. The way there

**Where it is.** Measured from the fountain, one step a room:

| | East | North |
|---|---|---|
| River Street | 0 | 15 |
| The labyrinth | -13 to 11 | 27 to 46 |
| The Broken Bridge | **-45** | 42 |
| **Fourways' south gate** | **1** | **81** |

That's 35 rooms north of the labyrinth, and straight above the fountain.

**The bridge, 3 rooms.** The two old piers still stand, and somebody has laid new timber over them. *The Broken Bridge* becomes its south end, with a
new description and the same number. The merchants' guild built it. The army had no hand in it, and says so.

**The road, 60 rooms.** The first draft's 20 can't get there: the bridge is 45 rooms west of Silvermere, and the road has to make all of that up.
It winds, and never crosses itself:

```
N NW N NW N N N NE N NE N NE NE E NE N NE E NE NE E E SE E NE E NE NE E NE
E E SE E NE NE E NE E NE NE E NE E E NE N NE E NE NE E NE NE E NE E E NE N
```

It comes up to the south gate, where a signpost says *SOUTH ROAD LEADS TO SILVERMERE!*

**Who lives along it.** It gets harder the further you go:

| | Lives there | As hard as |
|---|---|---|
| **First 20 rooms** | the tribes' orcs and goblins | the road south of the bridge |
| **Next 20** | orcs, with gnoll scouts among them | between the two |
| **Last 20, and round the post** | gnolls, hobgoblins and orcs | the Dragon's Teeth Hills |

The gnolls are the stock ones that live in those hills now: 100 to 130 hit points, armour 40 to 45, 325 to 375 experience. The hobgoblin is stock as well, and a
little above them, with 190 hit points for 650.

### The siege

The post is surrounded, under the same black horse as the orcs near Silvermere. That's how the place *is,* and not an event. Nobody attacks
the post itself.

- **War bands** of gnolls, hobgoblins and orcs keep to the last rooms of every road, just out of bowshot.
- **The Royal Army** walks those rooms in patrols of four, from the gates and back.
- **They fight wherever they meet,** and you can join in, or heal the soldiers, as at the bridge now.
- **No new camp.** The soldiers belong to the gates and the guard house.
- **Inside** you see what a siege does: carts across the side streets, arrows in the roofs, prices to match.
- **Only near players.** With nobody around, neither side is out, so it costs the server nothing.

## 3. The post

```
 NW                                N                                NE
   \                               |                               /
    \  Stables Chandler Tower      |       Inn    Bank   Healer   /
     \    |       |       |        |        |      |       |     /
 W --Gate-St.-----St.-----St.--(Fourways)--St.----St.-----St.--Gate-- E
          |       |       |        |        |      |       |     \
       Tannery Smithy  General     |    Guildhall Yard   Guard    \
                                   |                               SE
                               South Gate
                                   |
                            S, to Silvermere
```

- **One long street,** 9 rooms from gate to gate, with a short lane north and south from the middle. 12 buildings, six a side.
- **Seven roads:** the old trade road is the **south** road. West, northwest, north, northeast, east and southeast are new.
- **It has been Fourways** since there were four. Nobody has got round to changing the sign.
- **Open to anyone but outlaws,** as the army's camp is. No monsters inside.
- **The wagon yard** is where caravans load. Anyone there can see one getting ready.

**The six dead ends,** 20 rooms each. A few placeholder monsters for levels 15 to 20 live on them, two or three lairs a road, using the kinds above.
Each stops for a reason a later zone can take away, and nothing on them says what comes after:

| Road | Ends at |
|---|---|
| West | a forest that has closed over the road |
| Northwest | the gorge again, with no bridge |
| North | a pass shut by snow |
| Northeast | a wall across the road, and a gate with no handle on this side |
| East | a ferry landing with no ferry |
| Southeast | a landslide |

### The wizard's tower, 5 rooms

A short tower a few steps from the crossroads. Its wizard, **Aldous Pell,** has been thrown out of better ones, and thinks Jorah overcharges.

| Floor | What |
|---|---|
| **Hall** | the wizard, who will talk about Jorah |
| **Second** | light blades |
| **Third** | heavy blades and blunt weapons |
| **Fourth** | bows, crossbows and armour |
| **Top** | the trainer, any class, **levels 15 to 30** |

- **Prices:** the shops add 275%, as the Blue Tower does.
- **The trainer** adds 5,000%, *proposed*. The stock trainers for levels 12 to 30 add 6,000% in Rhudaur and 4,000% at the dwarves'.

### What it sells

The Blue Tower already has the glowing broadsword, the fine silvery broadsword and the silvery longbow, so none of those are here.

**Four grades,** each made from the plain weapon. These follow the stock ones where there are any:

| Grade | Damage | Accuracy | Level | Price before markup | Also |
|---|---|---|---|---|---|
| **Fine** | +0 to +1 | +0 | any | 250 gold | hits a little more surely |
| **Silvered** (new) | +0 to +1 | +2 | 10 | 350 gold | +2 damage to the undead |
| **Glowing** | +1 to +4 | +3 | 10 | 400 gold | magical, and hits what needs magic |
| **Silvery** | +2 to +4, and faster | +5 | 12 | 600 gold | magical, and easier to backstab with |

**Which weapons** (**S** is the stock item, sold again here; **N** is new):

| | Plain | Fine | Silvered | Glowing | Silvery |
|---|---|---|---|---|---|
| **Rapier** 3-12 | S | N | N | N | N |
| **Saber** 3-14 | S | N | N | N | N |
| **Longsword** 3-12 | | N | N | N | N |
| **Shortsword** 2-9 | | N | N | N | N |
| **Dagger** 1-5 | | N | N | N | N |
| **Broadsword** 3-13 | | S | N | | |
| **Battle axe** 4-15 | | N | N | N | |
| **Mace** 3-12 | | S | N | N | S |
| **Warhammer** 4-14 | | N | N | S | |
| **Greatsword** | | S | N | N | |
| **Quarterstaff** 2-12 | | N | N | N | |

The plain rapier and saber are the ones only Rhudaur's Exotic Weapons Shop sells today. The game spells it *sabre*, and I'd keep that.

**Bows:**

| | Stock | Glowing (level 10) | Fey-oak (level 20) |
|---|---|---|---|
| **Shortbow** | 2-10 | 3-13 | 4-15 |
| **Longbow** | 3-13 | 4-17 | 6-20 |
| **Crossbow** | 4-16 | 5-20 | 7-23 |
| **Heavy crossbow** | 7-22 | 8-26 | 10-30 |

Fey-oak also gives +2 to dodge, and shoots a little faster. For comparison, the stock sapling longbow is 7-19 at level 30.

**Drake-scale armour.** The Blue Tower's chain is a step up from plain chain at level 15 and again at 30. Scale has no step until the
crimson at 40, and nothing between. Drake-scale goes there, at **level 20**:

| | Plain scale | **Drake-scale** | Adamantite scale (30, the dwarves) | Crimson (40, Blue Tower) |
|---|---|---|---|---|
| **Tunic** | 200/60 | **225/68** | 240/70 | 280/95 |
| **Leggings** | 70/7 | **82/11** | 90/15 | 100/15 |
| **Gauntlets** | 60/6 | **68/7** | 75/8 | 65/7 |
| **Weight,** tunic | 800 | **700** | 1000 | 1200 |
| **Price,** tunic, before markup | 25 gold | **2,000 gold** | 12,000 gold | 9,000 gold |

## 4. The caravan's journey

An event on the events library, like the supply wagon and the raid.

| Stage | How long | What |
|---|---|---|
| **Loading** | 10 minutes | the wagons stand in the yard. Word goes round the post, the bridge and the park |
| **To Silvermere** | about 70 minutes | 140 rooms at 30 seconds, and longer for every fight |
| **In the park** | 1 hour | each wagon that made it is a shop |
| **To Khazarad** | about 80 minutes | out of the east gate, through the Darkwood and the valley, to the dwarves' gates |
| **Gone** | | *The merchants retire their wagons and head home...* |

- **How often:** 13 to 21 hours from the start of one to the start of the next, drawn anew each time.
- **Not during a raid.** It won't set out while one is on. If a raid begins with the caravan out, they meet, and it goes badly.
- **A wagon goes with its own people, a room behind the one ahead.** A room holds 15 monsters at the most, and four wagons with everyone are up to 24.
- **To Khazarad they go by road,** 156 rooms and no hidden ways. The packs belong to the old trade road, so nothing comes after them there.
  A player still can.
- **It never stops for players.** Nobody has to be there for it to run, but one player must be in the game.
- **It's saved every half minute,** so a restart carries on from the same place.

### Who goes

All are real monsters a player can meet, follow, heal or attack.

| | How many | Hit points | Armour | Fights |
|---|---|---|---|---|
| **Wagon** | 3, or 4 three times in ten | 400 | 10/4 | never |
| **Merchant** | 1 or 2 a wagon | 80 | 20/1 | one with a **crossbow,** or one who casts a **mage's bolts:** 6-20 |
| **Guard** | 2 or 3 a wagon | 300 | 35/3 | two blows of 5-18 |

- **The guards go first.** While a wagon has a guard standing, 3 blows in 4 meant for the wagon or its merchants hit a guard instead:
  *"The caravan guard moves to protect the trade wagon."* That's the game's own line, and it's the same for a player's blows as for a monster's.
- **Nobody in it heals.** Players can heal and strengthen the guards and the merchants, with any spell they could cast on another player. Not
  the wagons.
- **They and the road's monsters are enemies on sight,** both ways. The royal army and the townspeople are not.
- **A player who attacks any of them** has every guard and merchant in the room on them for the rest of the fight.

### What comes after them

Between 4 and 9 times on the way, in places drawn anew, packs come out at the caravan, **3 to 5 at each wagon.** Gnolls, hobgoblins and orcs do it on the
northern half, and the tribes on the southern. That's on top of whatever lives there.

| Who helps | Every wagon lost | Some get in | All get in | A caravan of 4 with all 4 in |
|---|---|---|---|---|
| **Nobody** | **68%** | 31% | 1% | 1% |
| 1 player | 29% | 67% | 4% | 2% |
| 2 | 5% | 82% | 14% | 6% |
| 4 | 0% | 66% | 34% | 18% |
| 6 | 0% | 49% | 51% | 34% |

From 900 journeys each, by [trade_town/caravan.py](trade_town/caravan.py), with the engine's hit and damage rules.

- **The guards decide it.** If they didn't step in front, 99% would be lost. So keeping the guards alive is what an escort does.
- **All four in is rare,** since only three caravans in ten have four. With six players that's about one caravan in ten, or one in a week.
- **What I guessed:** each player does 20 to 45 damage a round, helps one wagon at a time, and never dies.
- **What it leaves out:** healing, the monsters that live there, the patrols and the burning wagons.
- **No scaling.** The packs are the same size whoever is there.

I'll measure it again in the real game once it's built, as the raid was, and set the packs to hit 70%.

### What the packs pay

There's no reward for getting the caravan through. Instead, **every monster that comes out in a scripted ambush drops three times its gold, and 2 more:**
never less than 2 gold. That's for the supply wagon's ambushes as well. The raid isn't an ambush, so its raiders pay what they do now.

### A burning wagon

> *A trade wagon burns in the road, canvas and all. You can feel it from here.*

- **It takes the place of a wagon that's killed,** in the same room. It stays 30 minutes, then falls in on itself.
- **1 to 3 fire damage a round to everyone in the room,** players and monsters. Resistance to fire counts.
- **It's a hazard.** It's no longer a monster: it can't be attacked, targeted or put out. Two in a room burn twice.
- **A restart** doesn't put it out early.

**Its merchants** walk on with the other wagons if they live, but a merchant without a wagon doesn't open a shop.

## 5. The shops in the park

Each wagon that arrives with a merchant alive parks in a Park room of its own around the Fountain, so LIST and BUY work as in any shop.

- **Before that they sell nothing.** Ask at the post or on the road and they say so: *"In the park. If there's still a wagon."*
- **Each merchant brings 5 things,** one of each. A wagon with two has 10.
- **Bought is gone.** They don't buy anything.
- **They're drawn as the caravan leaves,** not in the park, so what's lost on the road is really lost.

**What they bring:** any weapon, armour or worn thing in the game that isn't limited, about 350 of level 15 and up, plus a few of the renamed ones below. No quest items.

| Shelf | For levels | Chance, each thing | Price, *proposed* |
|---|---|---|---|
| **Good** | 15 to 25 | 45% | 5 to 30 platinum |
| **Better** | 30 to 40 | 35% | 50 platinum to 2 runic |
| **Best** | 45 and up | 17% | 3 to 10 runic |
| **Renamed** | mostly 40 to 50 | 3% | 8 to 25 runic |

(A runic is 100 platinum, or 10,000 gold.)

- **Something for everyone.** Each wagon always has a weapon, a piece of armour, and something a caster would want.
- **A caravan of four** has at least one *Best* or *Renamed* thing on every wagon, one of them a weapon. So if all four get in, there's plenty for a
  level 50.
- **I set the prices, by level and strength.** The game's own are no guide: most of its level 50 weapons cost 15 platinum in their records.

### The renamed ones

Like a famous limited item, with every number a few points lower, and a name and description of its own. Nothing says what it's a copy of. Twelve
to start with, such as:

| Sold as | Damage | Speed | Accuracy | After | Which has |
|---|---|---|---|---|---|
| **Nightfall** | 26-70 | 3550 | 17 | Dusk | 29-74, 3500, 20 |
| **cinderblade** | 16-37 | 2250 | 0 | hellblade | 18-40, 2200, 0 |
| **ashen scythe** | 18-76 | 3750 | 0 | nightblack scythe | 20-80, 3700, 0 |
| **exile's longsword** | 13-37 | 2050 | 0 | Sword of Ozrinom | 15-40, 2000, 0 |
| **wyrmtooth blade** | 11-32 | 2050 | 0 | dragonfang ninjato | 13-35, 2000, 0 |
| **quicksilver cutlass** | 7-17 | 1600 | 17 | mithril cutlass | 8-18, 1550, 20 |

| Sold as | Armour | After | Which has |
|---|---|---|---|
| **thunderhead corselet** | 365/150 | stormmetal corselet | 380/160 |
| **gilded breastplate** | 200/65 | golden breastplate | 210/70 |

- **Whatever else the first one does** (resistances, stats, extra damage) is a few points lower too. A power that can't be lowered is left off.
- **They aren't limited.** There can be as many as the caravans bring.

## 6. When somebody attacks them

Players may, and some will. It shouldn't be the cheap way to a runic sword:

- **A killed wagon spills 1 to 3 things from the *Good* shelf,** as ordinary items on the ground. The rest burns. Nothing dearer is ever spilled.
- **A merchant** drops a purse of 20 to 60 gold. **A guard** drops the sword and mail they wear, one time in four.
- **It makes you an outlaw by degrees,** as killing any good person in the city does. *To check:* how much each kind counts.
- **It's the same whoever kills them.** So a pack that wins leaves the same things lying there.

## 7. For the looting pack, later

You want a pack one day where monsters pick up what friendly people and dead players drop, and use it. That isn't designed here. This is
what I'd do now so it fits:

- **What's dropped is real.** Everything in section 6 is an ordinary item on the floor of a room, from one function, however the owner died.
- **Guards wear what they drop.** Their gear is listed as real items in one table, not only as numbers in their attacks. A later pack can read
  that a guard has a sword, and what kind.
- **Who fights whom is one table,** the caravan's sides, with no lists of kinds hidden elsewhere.
- **A signal when a wagon spills,** with the room, so a looter needn't search every room for it.

**What that pack will need from the engine,** none of it needed now:

- reading and taking what's on a room's floor;
- knowing which of it came from a dead player;
- a monster that carries a chosen item, and fights better for it.

## 8. What it's built with

| Part | |
|---|---|
| Rooms, shops, trainer, talk | built |
| The journey, sides, packs, fights nobody sees, restarts | built: `events` |
| Healing the guards | built: `friendly_spells` |
| A wagon that's a monster, ambushes | built, for the supply wagon |
| **Guards who step in front** | against a player, the engine has it. Between monsters, **new in `events`,** which picks who hits whom |
| **Several wagons in a line** | **new in `events`** |
| **Taking a player's money** | **new in the engine:** scripts can give coins, but not take them. The park shops need it, since their stock changes while the server runs |
| **Coins from an ambush** | **new in the engine:** a script can drop an item, but not coins |
| **Burning wagon,** the damage each round | a script |
| **Drops from a fight nobody sees** | **to check** |

**The build order,** each a pull request:

1. Engine: taking coins, and dropping them.
2. Ambushes that pay, for the supply wagon at once.
3. The bridge, the road, and the post with its people. No services.
4. The new weapons, bows and armour, and the tower with its shops and trainer.
5. The six roads out, the war bands and the patrols.
6. The caravan as far as the park, its enemies, and the burning wagons. Measure the 70%.
7. The shops in the park, the renamed items, and the way to Khazarad.
8. `#debug spawn event trade_caravan`, `debug.md`, and a chapter in the book.

**Room on the server:** about 45 monsters at once at worst, half of them the caravan itself. The raid needs 75.

## 9. Still open

**Settled:** 70% is the whole caravan's; the trade road is the south road; no escort pay, ambushes pay instead; a few placeholder monsters on the dead
ends; the names; on to Khazarad and gone; a burning wagon is a hazard; every 13 to 21 hours.

1. **Is a 60-room road all right?** It has to be about that long to end up north of Silvermere. The other way is to put the post nearer the bridge, and
   not above the city.
2. **Quest weapons in the shops?** About 45 level 50 weapons aren't sold or dropped anywhere, such as the AngelCrusher and the Judicator, and look like quest
   rewards. They aren't limited, so *by your rule they're in.* That lets people buy what others had to earn.
3. **Are the prices right?** 3 to 10 runic for the best unlimited things, and 8 to 25 for the renamed ones.
4. **Should four wagons come in together more often?** With six players it's about one caravan in ten. Fewer ambushes would raise that, but would lose
   fewer than 70% when nobody helps.
