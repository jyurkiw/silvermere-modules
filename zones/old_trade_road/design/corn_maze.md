# The corn maze (design)

The cornfield east of Olgam's farm becomes a real maze, grown again every so many restarts. A
drunken bull stumbles about in it with a goblin athame stuck in his hindquarters. That athame is
the only way into the room at the heart of the maze, where a goblin war-shaman keeps the chest.

**Status: built**, and not yet played: the fights' numbers are still a simulation's. The book has a
chapter on [how it works](../../../book/src/tutorials/corn-maze.md) and one on
[monsters that guard each other](../../../book/src/tutorials/guards.md). The settled choices are in section 12. The maze numbers come from a prototype of section 4 run on 1,500 mazes. The
fights are balanced on a simulation, described in section 11. Both, with what they taught, are in
[corn_maze/](corn_maze/notes.md).

## 1. What a player meets

1. From the Cornfield Entrance they step into the southwest corner of a lane that runs all the
   way round the field.
2. Each corner of the lane has a gap in the corn: four ways in, and four paths that never openly
   meet.
3. Inside there are dead ends, goblin camps, and somewhere the bull.
4. Fight him, and after 5 to 9 rounds he staggers off through the corn into another path. A
   player who searches where he vanished can find the gap he made and go after him.
5. Kill him and he drops the athame. One of the four paths ends at the heart. The athame opens it,
   and is used up.
6. Inside is a goblin war-shaman. Kill him and he drops the chest.

## 2. Before it was built

The maze was an open 20 by 20 grid, every room joined to all its
neighbours, with the bull in a lair at 10,10 on a 2-minute wait. The room names
(`olgam_cornfield_maze_x_y`) and the way in, cell 0,0, stayed. The joins, the lair and the wait went.

## 3. The shape

Cells count from 0,0 at the southwest, x east and y north.

| Part | Cells | Notes |
|---|---|---|
| **The lane** | the outer ring, 76 rooms | always open all the way round, never rebuilt |
| **The entrances** | 1,1 - 18,1 - 1,18 - 18,18 | each reached diagonally from the lane's corner beside it |
| **The sections** | the 18 by 18 inside, four quarters of 9 by 9 | SW, SE, NW, NE, each named for its corner |
| **The centre** | 9,9 - 10,9 - 9,10 - 10,10 | a 20 by 20 grid has no single middle room, so it has four, one in each section |
| **The heart** | one of those four, picked at random | the war-shaman's room, joined only to its own section's path |

All four paths run to the centre. Three end in an ordinary dead end beside the heart, and one ends
at the heart's locked way in. From outside, nobody can tell which.

All 400 rooms are always defined, so their numbers never change. A cell the maze doesn't use has
no exits and nothing spawns in it.

## 4. Growing the maze

Everything comes from one random seed, so a maze can be grown again exactly for a bug report.

### The main paths

The four sections are done in random order. Each path starts at its entrance and heads for its
centre cell in alternating legs:

1. **A drunk leg:** 2 to 5 random steps into unused cells.
2. **A sober leg:** A* to the centre cell, of which only the first 2 to 5 steps are taken.

Then drunk again, until it arrives. The A* uses the Manhattan distance as its estimate. Each cell
costs 1, plus 0 to 3 at random so that even the sober legs wander.

**Staying in the section:** a cell outside the path's own quarter costs 4 more for each cell it's
over the line, and more than 2 over isn't allowed. A drunk leg is less likely to pick such a cell
by the same idea. That gives borders that weave into each other.

A path that traps itself, or isn't 24 to 40 rooms long, is thrown away and tried again.

### The false branches

4 or 5 a section. Each starts from a random room of the main path and stumbles 3 to 9 rooms
through unused cells. With no space left, a section may end up with 3; with fewer, the whole maze
is grown again.

### The secret paths

Wherever rooms of two sections lie side by side, there may be a secret path between them.

- Each such place has a 25% chance, up to 4 for each pair of neighbouring sections.
- **Every pair gets at least one,** or the bull couldn't get from one section to the next.
- Never at an entrance or a centre cell.
- Neighbours are NW-NE, NE-SE, SE-SW and SW-NW. Opposite corners aren't.

### Checks before a maze is used

- Every room of a section can be reached from its entrance, with no loops.
- No open way joins two sections.
- With the secret paths, the bull can reach every section.
- The heart has exactly one way in.
- There are at least 9 dead ends, and at least 27 camps.

If 60 tries fail, the last maze is kept and the log says so.

### What the prototype gave

| | Least | Usual | Most |
|---|---|---|---|
| Tries for a good maze | 1 | 1 | 7 |
| Main path, rooms | 25 | 29 | 39 |
| Rooms used inside, all four sections | 182 | 215 | 259 |
| False branches a section | 3 (7 times in 6,000) | 4 or 5 | 5 |
| Secret paths | 4 | 6 | 12 |
| Dead ends | 15 | 18 | 20 |

None of the 1,500 failed. One of them, with the heart (`H`) on the NW path:

```
+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+
|                                     |
+ E                       .-.-.-. #-E +       E  an entrance
| |                       |     | |   |       #  a main path
+ #                       #-#-# . #   +       .  a false branch
| |                       |   |   |   |       o  a centre cell
+ #-#                     #   # #-#   +       H  the heart
|   |                     |   | |     |       ~  a secret path
+ . #-#   .               #   #-#     +       +  the lane
| |   |   |               |           |
+ .-.-#   .-.-.           #   .-.     +
|     |       |           |     |     |
+ #-# #   . . .-.   #-#-# #-#   .     +
| | | |   | |   |   |   |   |   |     |
+ # #-#-.-. .   .-.~#   #-# #-.-.     +
| |         |     | |     | |         |
+ # .-.-.-.-. #-#-. # .-. # #-.-.     +
| | |         | |   | | | | |   |     |
+ #-#-#-#-#-#-# #-H o . .-#-# . .     +
|     |       ~       |       | |     |
+ .-. . .-.-. #-# o o . .-.   .-.     +
|   | | |   | | | | | |   |           |
+   .-. .   . # #-#~#~. .-.   .-.-.-. +
|           | |     |   |     |     | |
+       .-. . #-#-# #-.-.     .     . +
|         | |     | |               | |
+   .-. .-. .-#-#-#~# #-#-#-#-#   .-. +
|   | | |     |     | | |     |   |   |
+ .-. . .-. #-# .-.~# # .-.-. #-# .   +
| |   |   | |   | | | |         | |   |
+ .   .   . #-.-. . # #-. .-.   #-#-# +
| |       | |       | | | |         | |
+ #-#-#-# . #-.     # # .-.       #-# +
| |     | | | |     | |           |   |
+ #     #-#-# .-.   #-#           #-# +
| |             |                   | |
+ E             .-.                 E +
|                                     |
+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+
```

### Room text

Every maze room, the lane included, is called "The Cornfield Maze". A section's name appears only in
the database and the sysop command, never in a room's name or description. Showing "Northeast Path"
would tell a player at once that they'd crossed a secret path. A few descriptions are dealt out by the seed, and the exit lines leave out the secret
paths.

## 5. When it's grown again

| Setting (`pack.toml`, `[settings]`) | Default | |
|---|---|---|
| `maze_rebuild_starts` | 6 | a new maze every this many server starts: about twice a year with a monthly restart. 1 is every start, 0 never |
| `bull_rounds_min`, `bull_rounds_max` | 5, 9 | how many combat rounds the Bull fights before he staggers off (section 7) |

**`sys otr rebuild corn-maze`**, for every sysop, brings a new maze at the next restart. `otr` is
the Old Trade Road's own word under SYS, so later commands of the zone go there too.

| Command | |
|---|---|
| `sys otr rebuild corn-maze` | a new maze at the next restart |
| `sys otr rebuild corn-maze cancel` | keep the present one after all |
| `sys otr corn-maze` | the map, the seed, the starts left, where the bull is, which secret paths are active |

The pack takes SYS only for sysops and only when the next word is `otr`. Every other SYS command
goes on to the game as before.

**A maze never changes while the server is up.** The next one is grown and stored ahead of time,
while the game runs: when the command is given, or during the last run before one is due. The
restart then only reads it. So the exits are fixed for the whole run, a restart isn't slowed down,
and a sysop can look at the next maze first (`sys otr corn-maze next`).

- It's grown a slice at a time, six slices a medium tick, since a script may only do so much in one
  go. That usually takes 15 seconds, and a few minutes at worst.
- Calling a new maze off starts the present one's count again, or the next tick would grow another.

- The very first start uses a maze grown from a fixed seed, since nothing is stored yet.
- Every start counts, a crash included.
- A new maze clears out the monsters inside. Things lying on the floor stay in their rooms, and
  in a cell that's no longer used they can't be reached until some later maze uses it.

### A character who logged off inside

They're moved to the Cornfield Entrance. A stored character can't be moved while they're offline,
so it happens as they log in, if the server has started since they left. After a start, nobody is
inside.

- "Since they left" is a start number written on the character at `logout`. A crash runs no
  `logout`, so a character found inside with no mark, or an old one, is moved too.
- **It happens at every start,** a new maze or not.
- A character who logs off and on with no restart between stays where they were.
- **The lane counts as inside,** so someone who logs off there is moved as well.

## 6. What's stored

The pack's own tables, as `quest_tracker` has. The pack already needs those, so this adds no new
requirement.

| Table | Columns | Rows |
|---|---|---|
| `maze` | `id`, `seed`, `grown_at`, `heart`, `state` (`now` or `next`) | one, or two while the next is waiting |
| `maze_rooms` | `maze`, `x`, `y`, `section`, `kind` (`main`, `branch`, `centre`, `heart`), `exits`, `camp` | one for each room in use |
| `maze_secrets` | `maze`, `x`, `y`, `direction`, `section_a`, `section_b` | one for each secret path |

- The rooms are what's read at a start. The seed is only for growing the same maze again.
- `maze_starts` is one row: the server's starts, how many the present maze has had, and whether a
  sysop has asked for a new one. It's a table so that the count can be read as it was at the start: a
  script reload then finds the same start number, and isn't taken for a start itself.
- `maze` also has the number of its rooms and secret paths. A maze with rows missing, from a crash
  half way through writing it, is passed over and the present one stays.
- Active secret paths aren't stored: after a restart they're all inactive.

## 7. The bull

The farm has two bulls. This is the one the files call **the Bull**, with the drunken description;
the Old Bull is in the fenced field. This one is there to beat a party up for a while and then run,
so he hits harder than the Old Bull, is easier to hurt, and has far more hit points.

| | The Bull, proposed | The Bull today | Old Bull |
|---|---|---|---|
| Hit points | 800 | 275 | 240 |
| Armour / resistance | 20 / 1 | 35 / 6 | 45 / 2 |
| Gore, 30% | 6-26, accuracy 120 | 4-22, 110 | 4-16, 140 |
| Trample, 40% | 25-85, accuracy 130 | 40-120, 60 | 12-70, 170 |
| Kick, 30% | 5-20, accuracy 110 | 4-18, 90 | 4-12, 110 |
| Damage a round on armour 15 / 35 / 45 | 35 / 32 / 29 | 56 / 34 / 16 | 27 / 26 / 24 |
| Heals every 30 seconds | 10 | 30 | 30 |
| Experience | 10,000, as Leo the Quick | 1,500 | 1,200 |

(The percentages are the proposed ones. The other two use the same three attacks in other shares.)

- **Today he dies too soon:** in two simulated fights in five he never lives to run away.
- **Today armour decides everything:** his trample is so inaccurate that against armour 45 he does
  less than the Old Bull, and against a mage more than twice as much.

His description gains the athame: *"The hilt of a goblin athame juts from his hindquarters, and
every step makes him madder."*

### Moving

| He is... | How he moves |
|---|---|
| **wandering** | every medium tick (3 seconds) a 50% chance of a step, as the bull in the fenced field |
| **fighting** | he stands his ground |
| **staggering off** | a step every medium tick towards his target room, whatever is in the way |

- **Between fights** he also moves house: every 5 to 10 minutes he picks a random room in a
  neighbouring section and makes his way there. Always a neighbour (NW to NE or SW, never straight
  to SE), and always through a secret path, which that opens.
- **He never enters the heart or the lane.**

### Staggering off

1. He's hit, or hits someone: a fight begins, and he draws a number from `bull_rounds_min` to
   `bull_rounds_max`, 5 to 9.
2. Each combat round with a blow by him or at him counts one. It counts the engine's own rounds
   (`round_tick`), so it follows `game.sec_energy` in `silvermere.toml` and no seconds are written
   into the pack. At the default of 5, that's 25 to 45 seconds of fighting.
3. At that number he breaks off. The room sees him lurch away through the corn.
4. His target is a random room in one of the two neighbouring sections. He takes the shortest way,
   and it always includes a secret path.
5. There he stops, and a new fight draws a new number.

- **The count is kept** when the fight breaks off, until he staggers or moves house. Walking out and
  in again doesn't win anybody more rounds.
- **Where he stops he's dazed:** he loses his first round with a player there. It counts as one of
  the fight's.
- A spell that hurts him counts as a blow.

**In the prototype that walk is usually 25 rooms, about 75 seconds.** One in twenty is over 45
rooms, more than 2 minutes.

- While he's going he doesn't attack goblins, and doesn't stop for them.
- Players may hit him as he passes, but it doesn't stop him or start a new count.
- **He heals slowly:** 10 hit points every 30 seconds, down from 30. A usual walk gives him back
  about 25 of his 800.

### Whom he attacks

| He is... | Goblins | Players | Scarecrows |
|---|---|---|---|
| wandering, or arrived | first | when there are no goblins | never |
| staggering off | never | never | never |

So goblins that follow players into the room where he's stopped are what he goes for: running a
camp's goblins into him is a tactic.

**The goblins attack him too.** Each round every goblin in his room picks a target at random, with
him and each player there equally likely: with three players, a quarter of their attacks go to him.
That holds while he's staggering past as well. He just doesn't answer. As with all monsters, they
only fight while a player is in the room.

### Tricks worth knowing

He's meant to be one hell of a fight, and to reward players who know how he works. These are
intended, and each gets a test so that no later change takes it away by accident:

| Trick | Why it works | The catch |
|---|---|---|
| **Lead goblins to him** | he attacks goblins first, so while one stands he isn't hitting you, and they hit him | they hit you too, and one that kills him costs you his experience |
| **Finish him yourself** | only a player's last blow pays | you have to clear the goblins before he's nearly dead, and then he turns on you |
| **Be where he's going** | while he staggers off he never hits back, so whatever you land as he passes is free | you need to know the paths, and with 3 seconds in a room you may get one round or none |
| **Use the paths he opens** | each is a short cut between sections for 30 minutes | someone has to find it with SEARCH |
| **Chase or rest** | he gets back only 10 hit points every 30 seconds, less than a resting party | he may wander on, and his paths close |
| **Small, quick weapons** | he has a resistance of only 1 | that's no help on the rustlers beside him |
| **Keep it short** | each round is a 5% chance of a scarecrow, which leaves him alone and hits you | a scarecrow also draws the goblins off you |

### Dying

- **He drops the athame whoever kills him.** If a goblin gets the last blow, nobody gets his
  experience, however long they fought him.
- He's back 8 hours later in a random room of a random section.
- The stock wait for a one-of-a-kind monster varies by up to an eighth: 7 to 9 hours. That's kept,
  so nobody can set a clock by him. The time is kept over a restart.
- 8 hours also puts him past the Kensei's Finishing Stroke, which spares anything that takes 2
  hours or more.

## 8. The secret paths in play

A secret path is a hidden exit on both sides, laid when the maze is, and it stays there. What
changes is whether it can be found.

| State | Players | The bull |
|---|---|---|
| **inactive** (all of them at first) | SEARCH never finds it, whatever they roll | walks through, and it becomes active |
| **active, not found** | SEARCH that way may find it | walks through |
| **active, found** | an ordinary way through, both ways | walks through |

- **30 minutes** after the bull last used it, it goes back to inactive. If he uses it again, the 30
  minutes start again.
- An inactive path gives the same "you notice nothing" as a wall of corn, so searching ahead of him
  tells nobody anything.
- Searching is otherwise the stock SEARCH, with its usual chance. A found exit hides itself again
  after a while, as any hidden exit does, and can be searched for again while it's active.
- Each side is found separately.
- One that was found and hasn't hidden itself again when it goes inactive still shows among the exits
  for a while, but nobody gets through.
- Someone on the far side when it goes inactive isn't stuck. Every section has its own way out.
- The room sees which way he goes, as it does for any monster. That's the clue where to search.

## 9. The heart

### The athame

- The way in is a locked door of woven thorns, and the athame is its key. **USE ATHAME** and the
  direction opens it.
- **It's used up** in the opening. The door stays open for 5 minutes, for the whole party, then
  locks again.
- It can't be picked or bashed.
- As with any key, using one on a door that's already unlocked uses it up for nothing.
- Going out is always possible, locked or not.

### The pit

Behind the door is only the top of a ladder. The ritual is underground, down one more room, and that's where the war-shaman is.

- **What's seen:** drag marks from every side to the hole, the farmers' hats and boots, and rings of bones, the cattle's and then the
  farmers', the last ring unfinished. This is where most of the farmers went. What it was all for, nobody says.
- **The pit is the same room in every maze.** The top of the ladder moves with the heart.
- The way down makes the heart yellow on silvermere-tools' map, so it's easy to find there.
- A character who logs off in the pit comes back outside the field after a restart, as from anywhere in the maze.

### The goblin war-shaman

The orc war-shaman's fight without the chain lightning.

| | Goblin war-shaman | Orc war-shaman |
|---|---|---|
| Hit points | 240 | 250 |
| Armour / resistance | 30 / 2 | 30 / 2 |
| Melee, twice a round | 5-14 | 5-14 |
| Elemental chaos | 35% a round | 35% |
| Every 5 rounds | poison bolt: 10-16, then 3 a round for 5 rounds | chain lightning, or that poison bolt |
| Calls, once | 2 maze huntsmen and a maze rustler | 3 bodyguards |
| Experience | 3,000 | 2,250 |

- His poison bolt goes at one player at random, however many there are.
- As with the orc, the first blow or spell brings his reinforcements, and he doesn't leave his room.
- **He's there each time the door is opened with an athame,** once an opening, so an athame is never
  wasted on an empty room. If the last one is still alive and nobody is in there, he and his go
  first. If somebody is in there fighting him, no second one comes.
- He pays more than the orc, who is back every hour: this one takes the Bull first, every 8 hours.
- The Kensei's Finishing Stroke works on him.

### The chest

- **He always drops it.** It's made like the stock alder chest from the bandit keep's treasure room,
  with a name and description of its own, and gives what that one gives: a few rolls on the same
  treasure, and coins up to the same amounts.
- It's as heavy as the alder chest, so somebody strong has to carry it, or open it there.

## 10. The goblins and the scarecrows

They're for characters of level 10 to 12: the zone ends here. Their numbers come from nights of 3 hours played by a
script, a Warrior, a Cleric and a Warlock in one section without the Bull ([1.0-balance-pass.md](1.0-balance-pass.md)):
the leader should last about 20 nights of 25 at 10, and everybody 25 of 25 at 12.

**The rest of the farm is meant to be much easier:** on par with the slums, or just above them,
perhaps the southern slums. That's work of its own, and none of the maze's numbers or coins go there.

A kill pays the experience on a monster's sheet times its level, which is what's given here.

| | Hit points | Armour | Attacks | Accuracy | Experience |
|---|---|---|---|---|---|
| **goblin tribesman** (the maze's) | 45 | 22 / 1 | 2 of 4-13 | 75 | 84 |
| **goblin huntsman** (the maze's) | 65 | 32 / 1 | 2 of 6-18 | 95 | 168 |
| **goblin rustler** (the maze's) | 90 | 40 / 3 | 2 of 8-23 | 105 | 252 |
| **goblin warlock** | 60 | 20 / 1 | 1 of 4-15, and lightning bolt | 84 | 196 |
| **scarecrow** | 200 | 10 / 0 | 2 of 3-10, criticals | 75 | 450 |
| *stock bandit* | 55 | 20 / 1 | 2 of 3-12 | | 125 |
| *stock warlock bandit* | 60 | 20 / 1 | 1 of 3-12, and smite | | 125 |
| *stock bandit leader* | 100 | 40 / 2 | 1 of 4-18 | | 275 |

- **The names stay the same.** The maze's tribesman, huntsman and rustler are separate monsters from
  the farm's, called the same.
- **They hit hard and don't last long.** More hit points instead made every fight longer, so a party of 10 was hurt more
  and earned less.
- **Coins:** every goblin in the maze drops up to 2 gold in place of copper and silver. Goblins on the
  rest of the farm keep the coins they have.
- **They follow** 60% of the time (the tribesman his usual 40%), and now and then stroll out of their
  camp.

### The camps

- **27 to 30,** drawn again for each maze and shared out evenly: 6 to 8 a section. The dead ends of
  the false branches come first, then any room of a branch or a main path. No two are joined by an
  open way, and none is in a section's way in or its centre, or one step from either. (It was 7 to 9,
  in dead ends only, until pack 0.25.0. A maze kept from before has too few, so the server grows
  another at its next start.)
- **2 to 4 goblins each:** tribesmen, huntsmen and rustlers, 3 to 2 to 1. When a camp fills, and what
  the Bull does to it, are as in the fenced field.
- **One camp in three has a warlock,** never more than one, and always at least one tribesman to
  guard it.

### The goblin warlock

- **Lightning bolt,** a 17% chance each round: 16 to 32 damage, changed by magic resistance as the
  stock spells are (50 changes nothing, and in the stock game anyone under 50 takes half). That's the
  mage's own bolt at about level 10. A monster's listed spell is cast at level 0, which would make
  the stock one much weaker, so the pack has its own copy under the same name.
- **The tribesmen guard it.** Attack the warlock, or cast at it, with a tribesman in the room, and
  the tribesman steps in: he's the one attacked.
- **This is the game's own rule,** the one that has bandits guard their warlocks and Leo, and
  the warlocks guard the bandit leaders. A monster's "Guarded" ability names the kind that guards it:

```lua
abilities = { { name = 'Guarded', value = sm.id.monster('maze_goblin_tribesman') } }
```

- It works once per attack, when the player types it, not every round. Kill the tribesman, attack
  again, and the next tribesman steps in. Spells that hit the whole room still hit the warlock.
- A monster can have one kind of guard, so huntsmen and rustlers don't.
- The Bull and the scarecrows aren't stopped by it. It's only for players' attacks.

### The scarecrow

> A man of rotten straw in a dead farmer's coat, hung on nothing. It turns its sacking face to you,
> and lurches.

- **A pile of hit points:** 200, with next to no armour.
- **Two attacks a round on average,** and a **25% chance of a critical hit** on each. A critical does
  two to four times its most, 18 to 40. Monsters in this game never land criticals by themselves, so
  a `fighter` hook gives it the chance.
- **It joins fights.** Each round there's fighting in a maze room, a 5% chance that one turns up: a
  scarecrow in the next room walks in, if no player is there with it, or else a new one comes out of
  the corn, even into a room with two monsters already. That's 19% over 4
  rounds, 40% over 10. It's one roll a room, however many are fighting, and none if there's a
  scarecrow there already. Not in the heart or the lane.
- **It wanders** by itself as well, and never lives in a camp.
- **It attacks players and goblins,** but isn't mad about goblins as the Bull is: each round with
  goblins there it goes for one of them 25% of the time, and otherwise for a player. A goblin it's
  hitting hits back, half the time.
- **It and the Bull ignore each other.**
- **Neither living nor undead:** it has the game's "Non Living" ability, as golems do, and isn't
  marked undead. Spells against the undead don't work on it, nor do those that need a living target.
- **It calls the crows:** one round in ten of its fight with a player, a murder of crows comes down, however full
  the room is, but not while one is there ([farm.md](farm.md), "The flocks").
- **It drops nothing,** coins included.

### Natural spawns

Every other room in use: two monsters at most, 3 minutes after a kill, from the maze's huntsman, its
rustler, the scarecrow and the murder of crows. They get places of their own in the spawn group, so none of them turns up
elsewhere on the farm. The giant cane toad no longer spawns here. It's far too weak.

Nothing spawns in the heart, and nothing in the pit but the war-shaman and those he calls.

## 11. How it's built

### What silvermere-lua needs

| Need | Why | State |
|---|---|---|
| `medium_tick`, `m:attack` with `wild`, `m:walk` with `any_area` | the bull's steps and the feud | written for the fenced field, not merged |
| **A wild kill that pays nobody:** `m:attack(target, { wild = true, exp = false })` | the last blow by a goblin, the Bull or a scarecrow. Today the experience would go to the players who were fighting the dead monster. It has to cover a monster hitting back as well | **new,** a small addition to the fenced field's change before it's merged |
| **`before_attack`**, a hook as a player's attack or spell starts | the book's guard written in Lua. The maze itself doesn't need it | **new** (see the book, below) |
| **Scripts on exits and doors** | a secret path that can't be found yet, the bull going through one, the heart's door opening | **new**, designed in silvermere-lua's `design/exit-scripts.md` |
| **Reading a pack's tables while its scripts load** | the exits come from the stored maze | **new.** Today a store can only be read once the game runs |

**The exits' scripts** carry most of the mechanics:

| Exit | Script | Does |
|---|---|---|
| a secret path | `before_search` | nothing to find until the bull has been through |
| a secret path | `before_pass` | lets the bull through a hidden exit; no other monster |
| a secret path | `after_pass` | the bull went through: active for 30 minutes |
| the heart's door | `before_open` | no picking and no bashing |
| the heart's door | `unlocked` | the goblin war-shaman is there |

**Reading at load:** a pack's rows as they were when the server started, read only. Scripts load
twice at a start and again on a world reload, and each time must see the same maze.

### Files

| File | What |
|---|---|
| `maze/grow.lua` | section 4: a seed in, a maze out. No game calls, so it can be tested by itself |
| `maze/maze.lua` | the rooms, laying a maze out, storing it, `sys otr`, characters logged off inside |
| `maze/bull.lua` | section 7 |
| `maze/secrets.lua` | section 8 |
| `maze/heart.lua` | section 9: the door, the room and his fight |
| `monsters/maze/*.json` | what they all are: the tribesman, huntsman, rustler and warlock, the scarecrow, the crows, the Bull and the war-shaman |
| `monsters/old_trade_road_monsters/monsters/maze_goblins.lua` | the goblins' numbers, their group and the warlock's bolt |
| `monsters/old_trade_road_monsters/monsters/scarecrow.lua`, `maze/scarecrows.lua` | its call and its critical hits, and how it joins fights |
| `monsters/goblin_war_shaman.lua` | the athame and the chest |
| `shaman_fights.lua` | the call for help, the wait between casts and the poison bolt, shared by both shamans |
| `goblin_feud.lua` | camps and who fights whom, taken out of `bull_yard.lua` so both fields share it |

### In what order

0. Merged first: the fenced field and its engine change, and the orc war-shaman.
1. silvermere-lua: scripts on exits and doors.
2. silvermere-lua: a pack's tables read at load. Separately, `before_attack` for the guard tutorial.
3. The generator, its tables, the rebuild rules and `sys otr`. A maze to walk in.
4. The maze's goblins, camps, spawns and the shared feud. Then the scarecrow.
5. The bull and the secret paths.
6. The heart: the athame, the goblin war-shaman and the chest.
7. The book: a chapter on the generator, the bull and scripts on exits, and the guard tutorial.

Each is a pull request that works by itself.

### The book: a monster that steps in

A tutorial of its own, *Monsters that protect each other*, built on the goblin warlock.

1. **The one-line way:** the `Guarded` ability, what it does and what it doesn't: one kind of guard,
   every time, once an attack.
2. **The same thing in Lua,** so a pack can change the rule. It needs a hook that doesn't exist yet: a
   script can see an attack today, but can't move it to another monster. With it:

```lua
local WARLOCK, TRIBESMAN = sm.id.monster('goblin_warlock'), sm.id.monster('maze_goblin_tribesman')

sm.on('before_attack', function(player, monster, how)
  if monster.number ~= WARLOCK then return end
  local guard
  for _, m in ipairs(player:monsters_here()) do
    if m.number == TRIBESMAN then guard = m end      -- the last one, as the game picks
  end
  return guard                                       -- the attack goes to him; nil changes nothing
end)
```

3. **What the ability can't do,** each a few lines more: a chance to step in, several kinds of guard,
   the healthiest guard first, a guard who only steps in so many times, a line of the pack's own.
4. **Don't use both** on one monster: which runs first, and why the hook would be asked about the
   guard and not the warlock.
5. **Testing it,** with the test that runs the ability and the Lua side by side and wants the same
   guard, the same line and the same target for ATTACK and for a spell.

Every argument is explained, the longer ones in a fold-out, as in the other chapters.

**`before_attack(player, monster, how)`**: `how` is `'attack'` or `'cast'`. It may return a monster in
the same room, which the attack goes to with the game's own "moves to protect" line, or `false` or a
string to refuse. It runs where the game's own guard rule does, just after it. Without a hook nothing
changes.

### The balance

Simulated with the engine's hit, critical and damage rules, for four characters of level 12: a
warrior, a ranger, a priest who heals and a mage. Their numbers are my guesses at ordinary gear, so
the bandits were run too, to compare.

| Fight | Rounds | Damage taken, whole party | Deaths a fight |
|---|---|---|---|
| Bandit leader, warlock, 3 bandits | 6 | 118 | 0.05 |
| Camp: warlock, tribesman, huntsman, rustler, with scarecrows | 5 | 79 | 0.03 |
| Scarecrow alone | 3 | 30 | 0.03 |
| Goblin war-shaman and his three | 10 | 273 | 0.8 |
| Leo and 3 bandits | 8 | 409 | 2.7, and lost 42% of the time |

The Bull, with the party half healed between bouts:

| Party | They win | He runs away | Deaths a fight |
|---|---|---|---|
| 3 | 57% | 1.8 times | 1.7 |
| 4 | 87% | 1.3 times | 1.5 |
| 5 | 99% | 0.9 times | 0.9 |

The simulated players never flee, and stand and die where real ones would leave. The simulation has
no goblins helping against the Bull, and no scarecrows joining in there.

### Tests

- **The generator:** 500 seeds, every check in section 4, and the same maze twice from one seed.
- **Its cost:** a script hook may run 1,000,000 instructions. To be measured first thing: if growing
  a maze takes more, it's spread over several ticks, which costs nobody anything as the game goes on.
- **Rebuilds:** the count, 0 and 1, the command and its cancel, a restart that keeps the maze, and a
  world reload that doesn't change it.
- **SYS:** every stock SYS command still works, and a player who isn't a sysop gets what they get now.
- **Logged off inside:** with a restart, without one, and after a crash.
- **The goblins:** each kind's coins, a warlock never without a tribesman when its camp fills, and the
  tribesman stepping in for an attack and for a spell. The farm's own goblins keep their strength and their coins.
- **The scarecrow:** about 5% a round over many fights, never two that way, never in the heart or the
  lane, about 25% criticals, and it never touches the Bull nor he it. No other monster lands a critical.
- **A goblin kills the Bull:** the athame drops and nobody gains experience. The same for a goblin the
  Bull or a scarecrow kills, and a scarecrow a goblin kills. On the rest of the farm nothing changes.
- **The bull:** 5 to 9 rounds, always a neighbouring section, no goblins on the way, goblins first
  once there, never in the heart or the lane.
- **Secret paths:** never found while inactive, in 1,000 searches; found while active; inactive again
  30 minutes after his last use; no goblin ever goes through one.
- **The heart:** no way in without the athame, the athame gone after, open to the party, locked after
  5 minutes, one war-shaman an opening, and a chest every time.

### Risks

- **The numbers** rest on guessed characters. They're to be played before they're called done.
- **Easy goblins to farm:** 2 gold a goblin is more than a bandit's 1. Worth watching.
- **Losing him.** Finding a secret path is a dice roll. A party that fails it walks out, round the
  lane and in at another corner. That's part of the maze, but it may feel long.
- **Hard to see coming:** his trample does up to 85, and he wanders. That can kill a level 12 mage in
  one or two rounds, and the farm around the maze is for much lower levels.

## 12. Questions

Settled: the bulls' names stay as the files have them; the exits stay fixed and a secret path only
becomes findable; the athame is used up; a goblin war-shaman in the heart drops the chest; a new maze
every 6 starts or by `sys otr rebuild corn-maze`; the Bull changes sections every 5 to 10 minutes;
levels 11 to 13, as the bandits around Leo; tribesmen guard warlocks; the Bull has 800 hit points; 3
gold a goblin in the maze only; and in the maze no monster's last blow on another pays experience.

Also settled: he fights for 5 to 9 combat rounds, at the server's own round length, before he staggers
off, both numbers in `pack.toml`; once off, he takes a step every medium tick (`game.sec_med`, 3 seconds
by default); the lane is inside the maze for someone who logs off there; and every room is "The Cornfield
Maze" to a player, with nothing to say which path it's on.
