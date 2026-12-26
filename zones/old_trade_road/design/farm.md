# The farm: house, barn and pond

What lives on Olgam's farm, off the Old Trade Road's fork, and the barn and the pond behind it. The bulls'
pasture is [bull_yard.md](bull_yard.md), and the corn maze [corn_maze.md](corn_maze.md).
[ruined_farmstead.md](ruined_farmstead.md) is the first idea for the place, and not what was built.

## The farmhouse

| Where | What | How often |
|---|---|---|
| entrance, kitchen, sitting room, hallway | goblins: a tribesman, sometimes a huntsman, now and then a rustler | one a player, two at most, 3 minutes after the last was killed |
| master bedroom, older boys' room | one of the graveyard's zombies, and two that are each a wild dog or a giant cicada | 5 minutes after it's cleared |
| children's room | 1 to 4 animated bloods | 10 minutes |
| study | two of the graveyard's skeletons and zombies | 5 minutes |
| larder | one or two of them | 5 minutes |
| attic | in about half its rooms, one or two of cicadas, goblin tribesmen and murders of ravens | 5 minutes |

**Animated bloods** are weak and worth 40 experience each. When the last one in the room dies, it casts merge
blood one time in ten, and a **greater animated blood** gets up: four bloods' hit points (200), hardly any
armour, one blow a round that often misses and does 20 to 45. It goes for a player at once and follows them
anywhere, to the road if they get that far. It's worth 1000, but only for six rounds: then it falls apart, and
nobody is paid.

Monsters keep to rooms of their own spawn group. The greater blood is of the Quest group, which the game lets
go anywhere.

## The flocks

Each is one monster. It has a lot of hit points, no damage resistance and next to no armour, attacks 3, 3 and
then 4 times a round, hardly ever misses, and does little damage.

| | Where | Hit points | A hit | Experience | One hit in 20 |
|---|---|---|---|---|---|
| **murder of ravens** | attic, loft | 110 | 2-5 | 200 | blinds for 3 to 5 rounds |
| **plague of rats** | loft | 115 | 2-5 | 200 | gives the rat plague |
| **murder of crows** | corn maze | 180 | 3-8 | 425 | blinds for 3 to 5 rounds |

**The rat plague** does 30 to 45 damage in all over 30 rounds (150 seconds), a bout every 3 rounds. Cure poison
ends it, and those immune to poison never get it.

A scarecrow in a fight calls the crows one round in ten, as the stock half-orc sentry calls a warrior, but not
while a murder of them is in the room.

## The path and the barn

The path west from the cornfield is 12 rooms to the barn's door. Packs of two or three (goblin tribesmen, wild
dogs, giant cicadas) hold rooms 2, 7 and 10. From room 12 a muddy track goes north to the pond.

```
   y 2   stall  stall  stall  stall   floor  floor
   y 1   ladder floor  floor  floor   floor  entrance  <- the path
   y 0   stall  stall  stall  stall   floor  floor
```

- **The stalls** open only on the middle of the barn. Each has a skeletal horse in it 40% of the time, drawn
  anew 10 minutes after it's killed or not drawn.
- **A skeletal horse** is the graveyard's skeleton, a bit stronger (62 hit points, 90 experience). It kicks,
  bites and tramples. One kick in four that hurts stuns for a round.
- **The loft** lies over the whole barn: rotting hay, with a murder of ravens or a plague of rats in about half
  its rooms.
- **JUMP EAST** in the loft's room over the barn's door lands in the path's last room or in the southwest corner
  of the pasture, as likely one as the other, and the landing costs 20 to 30 hit points.

## The pond

Four rooms of track lead north along the outside of the pasture's fence. The pond is a ten-sided
`rooms.polygon` with nine holes, 66 rooms, northwest of the pasture and clear of it. `farm/pond.lua` has its
map. Giant cane toads live all over it, with poison toads among them in four rooms.
The poison toads start fights. The ghostly girl's quest leads through the house, the loft and the pond:
[ghost_quest.md](ghost_quest.md).

**The goblin bog warlock** sits in the middle of it on a giant cane toad. They're one monster:

- The toad bites twice a round (4-12), and a bite may carry the toad venom.
- After nearly half of its rounds he tries a lightning bolt for 25 to 45, and 15% of those work. He gives up no
  bite for it.
- He has 100 hit points and pays nothing.

**When he's beaten** the toad throws him, and he's a monster of his own. The toad's next round is his: it can't
miss, and swallows him whole. No blow of a player's lands on him, he drops nothing, and if the toad is killed
first it takes him with it.

**The toad** then has 60 hit points and does nothing but bite. It's worth 1500 experience and drops 60 gold, 50
silver and one of six fine weapons, etched by its stomach and magical: broadsword, longsword, mace, battle-hammer,
battle axe or handaxe. The two are back an hour later.

## How hard it is

From `farm/fight.py`, beside this file, with plain characters guessed for each level and no healing or spells:

| Fight | Level 8 warrior | Two of level 5 | Level 12 warrior |
|---|---|---|---|
| the warlock and then the toad | wins 96% | 97% | 100% |
| the greater blood, inside 6 rounds | 0% | 37% | 52% |
| four bloods | 100% | 100% | 100% |
| a murder of ravens | 100% | 100% | |

One warrior of level 5 beats the warlock 3% of the time, and a frail level 8 44%. Two of level 8 kill the greater
blood in time 99% of the time.

## Files

| File | What |
|---|---|
| `ruined_farmstead.lua` | the farmhouse and the path |
| `farm/barn.lua` | the barn, its stalls and the loft |
| `farm/pond.lua` | the track and the pond |
| `farm/afflictions.lua` | blinding, the rat plague and the stun |
| `farm/bloods.lua` | the merging, and the greater blood's six rounds |
| `farm/toad_rider.lua` | the warlock's fight and what the toad does with him |
| `farm/etched_weapons.lua` | the six weapons |
| `monsters/` | `animated_bloods`, `murder_of_ravens`, `murder_of_crows`, `plague_of_rats`, `skeletal_horse`, `pond_warlock` |
