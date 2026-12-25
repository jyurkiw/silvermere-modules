# The royal army's encampment (design)

North of the road's last bend the royal army is building a camp to last. Today it's only mentioned: the bridge's
soldiers, Captain Janus's map, the first plan of the road. This is the camp itself, behind the gate at room 28.

**Status: built,** and not yet played, but for the shops, the healer and the trainer, which wait for shop stock in
silvermere-lua. The [goatpath](goatpath.md) goes round it, and the supply wagon is a world event
([events.md](../../../systems/events/design/events.md)).

**The name:** it's the **royal army,** as everywhere in the game's text.

## 1. What it's for

- **A base on the road.** The nearest shop, trainer and healer are all back in the city, 28 rooms away.
- **Where Janus's series leads.** The warmage camp's plan sends a player who has made level 11 here to train.
- **Something to lose.** Raids and wagons change how the camp is doing, and players see it.

It isn't a place to fight. Nothing spawns in it but its own people.

## 2. The map

```
                          [Command Pavilion]
                                  |
             [Infirmary]--[Camp Street, North]--[Field Chapel]
                                  |
[Stockade]----[Barracks]----[Parade Ground]----[Training Yard]
                                  |
         [Quartermaster]--[Camp Street, South]--[Smithy]
                                  |
            [Wagon Yard]--[Inside the Gate]      up: [Watchtower]
                                  |
                                <28>  the Encampment Gate, on the road
```

14 rooms, on the road's map, straight north of room 28. Room 28 keeps its number and its exits south and west, and gets
a name, a text and a sentry of its own, as the road's first plan has them.

| Room | Who | What a player does there |
|---|---|---|
| **Encampment Gate** (28) | 2 sentries | asks to come in |
| **Inside the Gate** | a sergeant | ASK for news: supplies, the last raid, where things are |
| **Watchtower** (up) | an archer | LOOK in a direction. He can see the whole road, and will tell you nothing gets by him. He has never looked west |
| **Wagon Yard** | a wagoner, and the wagons that made it | sees how supplies stand |
| **Quartermaster** | the quartermaster | buys and sells: food, light, arrows, ordinary arms |
| **Smithy** | the smith | sells better armour, when there's iron |
| **Parade Ground** | recruits drilling | a crossroads |
| **Barracks** | off-duty soldiers | rumours |
| **Training Yard** | the master-at-arms | trains, levels 12 and up |
| **Infirmary** | a healer | healing for coin, and cure poison |
| **Field Chapel** | the chaplain | |
| **Stockade** | an orc prisoner | talks, a little: the first hint of the goatpath |
| **Command Pavilion** | the commander | quests, and a map to READ; Old Forde's quest ends with her ([forde_quest.md](forde_quest.md)) |

**The prisoner's hint:** *"Gate. Hah. Goats don't use gate."*

## 3. Who gets in

- **The sentries stop outlaws,** and nobody else. The way in is an exit with a script (`before_pass`), so an outlaw is told
  why: *"Not with that face, you don't."*
- **During a raid** the gate stays open. The army learns of it only if the sheriff's message arrives, and then sends soldiers to
  the bridge ([raid.md](raid.md)). The captain who takes the message is the commander here.
- **It isn't a safe room.** The army's people can be attacked, with the evil points that brings, as at the warmage camp.
- **They're hard to kill here:** sentries as strong as the orc lieutenant, and the commander a good deal past Janus. The
  others in earshot come to help, which `Guarded` and `before_attack` can do.

## 4. Supplies

One number from 0 to 5, kept over restarts. It starts at 3.

| | |
|---|---|
| A wagon arrives | +1 |
| A wagon is lost | -1 |
| Silvermere is taken in a raid | -1 |
| Each day, nothing else happening | one step back towards 3 |

| Supplies | The camp | The bridge |
|---|---|---|
| **0-1** | bare shelves: food and light only. The smithy is cold | a squad of 2 |
| **2-3** | as usual | a squad of 3, as today |
| **4-5** | the smith's best is for sale | a squad of 4 |

**The drift back to 3** is so that a quiet week doesn't leave the camp stripped, or rich for ever.

Training and healing never depend on supplies. A player who came to train shouldn't be turned away for a wagon somebody
else lost.

## 5. The supply wagon

A world event: a wagon goes from the Western Gate to the camp.

- **The way:** room 1 to room 28 and in at the gate, 28 moves, one a long tick. **14 minutes,** if nothing stops it.
- **Who goes along:** a wagoner, 2 soldiers and an archer, as one band. The wagon is a monster too: 210 hit points, and it
  hits nobody.
- **What goes wrong:** one or two ambushes at places picked beforehand: the dead bushes at room 4, the reeds before the
  bridge, the farm fork. Goblins from the road's own kinds, three or four each time,
  however many are escorting.
- **It meets the raid** if both are out. The raiders like the wagon better than the bridge.
- **When:** every 2 to 3 hours, with a player on, was the plan. As built it has no clock yet, and starts only when a sysop
  asks. The sergeant and a crier at the Western Gate say so 2 minutes ahead.
- **Unescorted, it gets through about half the time:** 139 of 300 measured, by the library's unwatched fights
  (`wagons_nobody_helps` in `tests/wagon.rs`).
- **Pay:** 1 gold and some experience for everyone who fought for it, and double from the quartermaster when it's in.
  Each goblin of an ambush also drops three times its coins and 2 gold more ([trade_town.md](trade_town.md), section 4).

**It's for lower levels than the raid:** levels 5 to 8, up to the bridge and past it.

## 6. What it's built with

| Need | State |
|---|---|
| Rooms, NPCs, talk, READ and LOOK | built, `commons` |
| Shops, a trainer | built: `sm.define.shop`, `sm.define.trainer` |
| Stopping outlaws at the gate | built: `before_pass` |
| A shop whose stock depends on supplies | **to check:** a shop's items are set as the server starts. If they can't change while it runs, the shelves follow supplies at the next start, or the good things are a second shop behind the counter |
| Supplies | `sm.saved_world()` |
| The wagon | `events`, with bands |

## 7. In what order

1. **The gate and the camp's rooms,** with everyone in them and their talk. No services.
2. **The services:** quartermaster, smith, healer, and the master-at-arms.
3. **Supplies,** set by a sysop command until the events are there.
4. **The supply wagon,** after `events` has bands.
5. **The commander's quests.**

The first two need nothing from the events library, so they can be built beside it.

## 8. Questions

1. **Who may come in?** *Proposed: everybody but outlaws.* The other way is that Janus sends you with a pass, which makes the
   camp a reward and leaves low levels outside.
2. **What should the smith sell?** Something for level 12 that the city doesn't have is a reason to come. That needs items,
   and you'll have a view on them.
3. **The commander and the others need names.** Yours to give, or shall I propose some?
