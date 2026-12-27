# The trade post and its caravans (design)

**Status: the design is finished, and being built.** The bridge, the road, the post with its people, the six
roads out, the siege, and the wizard's tower with its goods are in (`fourways/`), and so is the caravan as far as the park (`caravan/`). Section 8 has what's left. Section 9 has what's settled. Numbers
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
| **With no help** | about 7 caravans in 10 are lost, every wagon. One of four wagons always is |
| **The prize** | a shop in the park for each wagon that arrives with a merchant. Four wagons and eight merchants, all home, and there may be something better |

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
- **Built as** (`fourways/siege.lua`): bands of 3 to 5 in the third and fourth rooms from a gate, patrols of 4 between the first and the
  fourth, and at most 24 monsters out over all seven roads. A band killed is back after 3 minutes, a patrol after 2. *Not measured:* which side
  usually wins.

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

**How a grade's numbers are made,** for a new weapon beside these. Each is a JSON file in `items/tower/`, and starts from the plain weapon's
damage, speed and backstab:

- **Damage,** least and most: fine and silvered add 0 and 1. Glowing adds 1 and 2 to the small ones (shortsword, dagger), 1 and 4 to the
  battle axe and the greatsword, and 1 and 3 to the rest. Silvery adds 2 and 3 to the small ones and 2 and 4 to the rest.
- **Speed:** the plain weapon's; silvery is 50 less. **Backstab:** silvery is 5 better.
- **Quality,** the ability: 1 more than the plain weapon's for fine and silvered, 2 more for glowing and silvery.
- **A bow's** aim is the plain bow's, with 3 for glowing and 5 for fey-oak. Fey-oak's speed is 100 less, and its dodge 7: a stock bow's 5, and 2.

The plain rapier and saber are the ones only Rhudaur's Exotic Weapons Shop sells today. The game spells it *sabre*, and I'd keep that.

**Silver** is 2 more damage a blow to anything the game counts as undead, before its armour takes its share.

**The post's smithy** sells plain metal weapons, the rapier and saber among them (the tower's second floor holds 20 things and has no room
for them), and at Silvermere's prices. Its armour is chainmail, light plate and plate, none of it in stock to start with: each piece has one
chance in ten every four hours of being on its peg, one at most. The other shops of the post are dearer than the city's.

**Bows:**

| | Stock | Glowing (level 10) | Fey-oak (level 20) |
|---|---|---|---|
| **Shortbow** | 2-10 | 3-13 | 4-15 |
| **Longbow** | 3-13 | 4-17 | 6-20 |
| **Crossbow** | 4-16 | 5-20 | 7-23 |
| **Heavy crossbow** | 7-22 | 8-26 | 10-30 |

Fey-oak also gives +2 to dodge, and shoots a little faster. For comparison, the stock sapling longbow is 7-19 at level 30.

The glowing bows aim 3 better than the plain ones and cost 400 gold before markup, as the other glowing weapons do. Fey-oak aims 5 better, and
costs 1,200.

**Drake-scale armour.** The Blue Tower's chain is a step up from plain chain at level 15 and again at 30. Scale has no step until the
crimson at 40, and nothing between. Drake-scale goes there, at **level 20**:

| | Plain scale | **Drake-scale** | Adamantite scale (30, the dwarves) | Crimson (40, Blue Tower) |
|---|---|---|---|---|
| **Tunic** | 200/60 | **225/68** | 240/70 | 280/95 |
| **Leggings** | 70/7 | **82/11** | 90/15 | 100/15 |
| **Gauntlets** | 60/6 | **68/7** | 75/8 | 65/7 |
| **Weight,** tunic | 800 | **700** | 1000 | 1200 |
| **Price,** tunic, before markup | 25 gold | **2,000 gold** | 12,000 gold | 9,000 gold |

The leggings are 640 gold and the gauntlets 320, and each weighs 220.

## 4. The caravan's journey

An event on the events library, like the supply wagon and the raid.

| Stage | How long | What |
|---|---|---|
| **Loading** | 10 minutes | the wagons stand in the yard, where nobody can fight. Word goes round the post, the bridge and the park. The guards join them in the street |
| **To Silvermere** | about 80 minutes | 141 rooms at 30 seconds, and longer for every fight |
| **In the park** | 1 hour | each wagon that made it is a shop |
| **To Khazarad** | about 80 minutes | out of the east gate, through the Darkwood and the valley, to the dwarves' gates |
| **Gone** | | *The merchants retire their wagons and head home...* |

- **How often:** 13 to 21 hours from the start of one to the start of the next, drawn anew each time.
- **Not during a raid.** It won't set out while one is on, and one that's loading waits for it to end. If a raid begins with the caravan out, they meet, and it goes badly.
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
| **Merchant** | 1 or 2 a wagon, and always 2 in a caravan of four | 80 | 20/1 | one with a **crossbow,** or one who casts a **mage's bolts:** 6-20 |
| **Guard** | 2 or 3 a wagon | 300 | 35/3 | two blows of 5-18 |

- **The guards go first.** While a wagon has a guard standing, 3 blows in 4 meant for the wagon or its merchants hit a guard instead:
  *"caravan guard moves to protect trade wagon"*. That's the game's own line. For a monster it's drawn every round. For a player it's drawn once, as
  they start an attack, because the game can't turn a fight that has begun: when that guard is dead they attack again, and it's drawn again.
- **Nobody in it heals,** not even with time. Players can heal and strengthen the guards and the merchants, **one at a time:** spells on a whole room or
  party don't touch them. Nothing mends a wagon.
- **They and the road's monsters are enemies on sight,** both ways. The royal army and the townspeople are not.
- **A player who attacks any of them** has every guard and merchant in the room on them for the rest of the fight.

### What comes after them

Several times on the way, in places drawn anew, packs come out at the caravan, one at each wagon. Gnolls, hobgoblins and orcs do it on the
northern half, and the tribes on the southern. That's on top of whatever lives there.

| | Times | At each wagon |
|---|---|---|
| **A caravan of three** | 4 to 7 | 3 to 5 |
| **A caravan of four** | 6 to 8 | 6 to 8 |

The places are at least 5 rooms apart, and none is within sight of the post or of the city's gate. **A pack that wins** stands about for 10 minutes, and goes when
nobody's looking, if the burning wagon hasn't killed it first.

**Four wagons are a richer prize, and more of the horde comes for them.** The horns on the hills say so before it sets out: one for three wagons, and a
whole ring of them for four. Nobody is told what that means.

**Measured in the real game, with nobody helping:** 432 caravans of three and 432 of four, by the test `caravans_nobody_helps`.

| Wagons that got in | None | 1 | 2 | 3 | 4 |
|---|---|---|---|---|---|
| **Three set out** | 53% | 26% | 13% | 8% | |
| **Four set out** | 100% | 0% | 0% | 0% | 0% |

**That's 67% of all caravans lost whole,** so the packs stay as they were drawn up. With 5 to 7 packs for three wagons it's 77%.

What help is worth has only been simulated:

| Who helps | Three wagons: all lost | all get in | Four wagons: all lost | all get in | **all, and all 8 merchants** |
|---|---|---|---|---|---|
| **Nobody** | 61% | 1% | 100% | 0% | 0% |
| 1 at level 20 | 19% | 12% | 100% | 0% | 0% |
| 3 at level 20 | 0% | 94% | 0% | 0% | 0% |
| 6 at level 20 | 0% | 100% | 0% | 10% | **4%** |
| 6 at level 35 | 0% | 100% | 0% | 73% | **41%** |
| 6 at level 50 | 0% | 100% | 0% | 95% | **67%** |
| 10 at level 50 | 0% | 100% | 0% | 100% | **94%** |

From 400 journeys each, by [trade_town/caravan.py](trade_town/caravan.py), with the engine's hit and damage rules.

- **With nobody there,** the simulation has about 73% of all caravans lost whole, a little more than the game.
- **A few level 20s** can bring three wagons home. Four wagons take a crowd, and characters a long way past the road's own level.
- **The guards decide it.** Keeping them alive is what an escort does.
- **What I guessed:** what a player does in a round, from 20-45 damage at level 20 to 100-180 at 50; one in three heals, one guard or merchant a round, and
  a dozen times between fights; they all help one wagon at a time; and none of them ever dies. The last makes the table kinder than the road will be.
- **What it leaves out:** the monsters that live there, the patrols and the burning wagons.
- **No scaling.** The packs go by the caravan, never by who is with it.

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

**What they bring:** weapons, armour and worn things that aren't limited, and that a shop sells or a monster drops somewhere. **Nothing any quest gives or
asks for:** that's for earning. That leaves about 100 things of level 15 and up.

| Shelf | For levels | Chance, each thing | Price |
|---|---|---|---|
| **Good** | 15 to 25 | 60% | 5 to 30 platinum |
| **Better** | 30 to 40 | 33% | 50 platinum to 2 runic |
| **Best** | 45 and up | 7% | 2 to 4 runic |

(A runic is 100 platinum, or 10,000 gold.)

- **Something for everyone.** Each wagon always has a weapon, a piece of armour, and something a caster would want.
- **I set the prices, by level and strength.** The game's own are no guide.
- ***Best* is a short list,** eight things: the lunar chainmail, the ethereal sabre, the platinum gauntlets and a few more. Nearly everything else at that level
  belongs to a quest.

- **Not on any shelf:** a cursed thing, or one the nightly cleanup takes away.
- **A merchant who died on the way sells nothing.** A wagon with one of its two left has the first 5 of its 10, and one with none is no shop.
- **How it's done:** a stock shop has the same shelf and prices for good, so these are the pack's own LIST, BUY and LOOK, in the wagon's room while it's there. No
  room is changed. The lists and prices are in `caravan/goods.lua`.

### The prize

**One thing, at the very most, in a whole caravan,** for 8 to 25 runic. All of this has to be so:

1. the caravan set out with **four** wagons;
2. **all four wagons** reach the park;
3. **all eight merchants** are alive when they do;
4. and then it's **an even chance** whether there is one.

- **Nobody is told** what was or wasn't there. It's on one merchant's list, or it isn't.
- **It's drawn in the park,** unlike the rest, so there's never one to be had by robbing the caravan.
- **How rare:** three caravans in ten have four wagons, so one in seven at the very best. That's one in five days, if nobody ever loses a merchant.

**What it is:** like a limited item that a **boss drops,** with every number a few points lower, and a name and description of its own. Nothing says what
it's a copy of. No item that any quest gives or asks for is copied. Twelve to start with:

| Sold as | Damage | Speed | Accuracy | After | Which has | Dropped by |
|---|---|---|---|---|---|---|
| **Nightfall** | 26-70 | 3550 | 13 | Dusk | 29-74, 3500, 15 | Darken Beast Lord |
| **ashen scythe** | 18-76 | 3750 | 0 | nightblack scythe | 20-80, 3700, 0 | death minion |
| **exile's longsword** | 13-37 | 2050 | 8 | Sword of Ozrinom | 15-40, 2000, 10 | Ozrinom the Vampire Lord |
| **cinderblade** | 16-37 | 2250 | 0 | hellblade | 18-40, 2200, 0 | Devil Fiend Malivek |
| **wyrmtooth blade** | 11-32 | 2050 | 8 | dragonfang ninjato | 13-35, 2000, 10 | Shadow Master |
| **headsman's axe** | 17-68 | 4050 | 0 | mithril executioner's axe | 19-72, 4000, 0 | Bloody Executioner |
| **emberfall hammer** | 12-40 | 2550 | 8 | brimstone hammer | 14-43, 2500, 10 | Dreadlord of Blood |

| Sold as | Armour | After | Which has | Dropped by |
|---|---|---|---|---|
| **thunderhead corselet** | 365/152 | stormmetal corselet | 380/160 | storm giant commander |
| **duskmail corselet** | 325/142 | shadowy corselet | 340/150 | Lord Feyr |
| **stargazer's helm** | 113/46 | star helm | 120/50 | Dreadlord of Blood |
| **claret doublet** | 275/42 | scarlet doublet | 290/45 | Ozrinom the Vampire Lord |
| **ravensilk robes** | 140/0 | black dragon robes | 150/0 | Shadow Master |

- **Whatever else the first one does** (resistances, stats, extra damage) is a few points lower too. A power that can't be lowered is left off. What's bad about it stays, but for a curse: the first of three of them can't be put down again, and these can.
- **They aren't limited.** They're rare because of what it takes.

## 6. When somebody attacks them

Players may, and some will. It shouldn't be the cheap way to a runic sword:

- **A killed wagon spills 1 to 3 things from the *Good* shelf,** as ordinary items on the ground. The rest burns. Nothing dearer is ever spilled.
- **A merchant** drops a purse of 20 to 60 gold. **A guard** drops the sword and mail they wear, one time in four.
- **It makes you an outlaw by degrees,** as attacking any good person in the city does: 10 evil points, and at 40 you're an outlaw. The game counts them only as
  an attack starts, on somebody who isn't after you already, and they all are after the first. So **each one killed is 10 more:** a merchant, a guard or a wagon, for
  whoever killed it. The game stops counting past 300.
- **A merchant's purse** is an item. USE PURSE has the gold in it.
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
| **Taking a player's money** | `p:take{ gold = 5 }`, new in the engine for this: it pays as a shop does, and makes change |
| **Coins from an ambush** | `m:drop{ gold = 5 }`, new in the engine. `ambush.lua` pays them, the supply wagon's ambushers too |
| **Burning wagon,** the damage each round | a script |
| **Drops from a fight nobody sees** | they fall as any others do, and `monster_loot` runs with no killer |

**The build order,** each a pull request:

1. Engine: taking coins, and dropping them.
2. Ambushes that pay, for the supply wagon at once.
3. The bridge, the road, and the post with its people. No services. **Built.**
4. The new weapons, bows and armour, and the tower with its shops and trainer. **Built.** The smithy too.
5. The six roads out, the war bands and the patrols. **Built.**
6. The caravan as far as the park, its enemies, and the burning wagons. Measure the 70%. **Built.**
7. The shops in the park, and the prize. **Built.** Then the way to Khazarad.
8. `#debug spawn event trade_caravan`, `debug.md`, and a chapter in the book.

**Room on the server:** about 60 monsters at once at worst, 24 of them the caravan itself, and up to 24 more for the siege. The raid needs 75.

## 9. Settled

- **Lost caravans:** 70% is the whole caravan's chance with nobody helping, over caravans of three and four together.
- **The road** is 60 rooms, and is the post's south road. The post is north of Silvermere.
- **Pay:** none for the escort. Ambushes drop three times the gold, and 2 more.
- **The shops:** nothing that belongs to a quest. One prize at most, copied from limited boss drops only.
- **Four wagons home** takes high-level help. The bigger rewards are gated behind the realm working together.
- **The rest:** the names, placeholder monsters on the dead ends, on to Khazarad and gone, a burning wagon is a hazard, and every 13 to 21 hours.

Nothing is waiting for an answer.
