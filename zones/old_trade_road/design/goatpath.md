# The old goatpath, and the raid (design)

Orcs and goblins keep turning up at the Western Bridge. The army holds the road north of it, and swears that
nothing has come past the gate. Nothing has. The raiders use an old goatpath through the crags, from the orc hole
down to the river.

**Status: draft,** nothing built. The raid is a world event, built on [events.md](../../../systems/events/design/events.md).

## 1. Why there's a path at all

The orc hole is at the very end of the road. To reach the bridge by road, a raider has to walk past the
encampment gate (room 28). The goatpath goes round behind it:

```
 (hole)
   |   \
   g1   [33]                       [camp]
  /         \                         |
 g2          [32]--[31]--[30]--[29]--<28>  the gate
 |                                    |
 g3                                  [27]
 |                                    |
 g4                                  [26]
   \                                  |
    g5                               [25]
    |                                    \
    g6                                    [24]--[23]--[22]--[21]
      \                                                         \
       g7                                                        [20]
         \                                                        |
          g8--g9                                                <19>  farm lane
                \                                                 |
                 g10                                             [18]
                    \                                             |
                     g11--g12                                     |
                             \                                    |
                              g13--g14--g15--g16 . . . . . . . . [17]
                                                    hidden        |
                                                                {16}  the bridge
```

**16 rooms:** from the hole, `S SW S S SE S SE SE E SE SE E SE E E E`, then east into room 17, on the bridge's
north bank. It was checked against the road, the farm lane and the gate: no two rooms share a square.

It's no shorter than the road, which has 16 rooms between the hole and room 17 too. It isn't a shortcut. It's a way not
to be seen.

## 2. Finding it

- **From the hole** it's an ordinary exit south. Whoever has fought their way that far may see it.
- **From the bridge** it's a hidden exit west from room 17, found with SEARCH.
- **After a raid** has come through, room 17's description gains a line for an hour, *"The reeds on the west side have
  been trampled flat, by a lot of feet."*, and SEARCH finds the way every time.
- **From inside,** the way out to room 17 is never hidden, so nobody is stuck.

The raiders go through the hidden exit as the Bull goes through his: the exit's `before_pass` lets them.

## 3. The rooms

"The Old Goatpath" is every room's name. There are five stretches, each with a text or two of its own.

| Rooms | Stretch | What's there |
|---|---|---|
| 1-2 | **Below the hole** | bones, spilled pitch, black horse daubed on a rock |
| 3-6 | **The crags** | a ledge with a drop. Loose stones |
| 7-9 | **The overlook** | a flat rock with a view of the camp. Goblins lie here and count wagons |
| 10-12 | **The goatherd's fold** | a dry-stone pen and a hut with no roof. The goats are long gone, all but one |
| 13-16 | **The reeds** | mud and willow by the river, and the sound of the bridge's planks |

**What lives there between raids.** For levels 6 to 9, a step above the road:

- **The overlook** is a lair: two goblin huntsmen and a hexer on watch.
- **The crags and the reeds** have a goblin or two wandering.
- **The old billy goat,** one of him, in the fold. He belongs to nobody, charges anybody, and knocks people down.

**LOOK CAMP** from the overlook shows the camp from above: a line for how many wagons are in and how strong the
bridge is. It's how the raiders know, and a player can read it too.

## 4. The raid

### Its course

| Stage | Long ticks | What happens |
|---|---|---|
| **Muster** | 4 (2 minutes) | Drums at the hole. Players on the road from room 25 north hear them. The bands gather |
| **March** | 17 for each band | The three bands come down the goatpath, 2 long ticks apart, one room a tick. The last is at the river after 21 |
| **The bridge** | up to 20 | They fight the squad and anyone else there, for all three of its rooms |
| **The road** | 13 | If they win the bridge, they go on to the city, room 13 down to room 1 |
| **The gate** | up to 6 | They hammer on the Western Gate. If nobody stops them, it counts as lost |

Unopposed, it takes about 17 minutes of walking from the hole to the gate, 33 rooms, and the fighting on top.

**It stops at room 1.** The game doesn't let a monster walk onto another map, and the gate is on the city's. That suits
us: no level 1 character meets an orc band inside the walls.

### The bands

| Band | Who |
|---|---|
| **First** | 2 huntsmen, 2 tribesmen |
| **Second** | 1 hexer, 1 rustler, 2 tribesmen, 1 orc sentry |
| **The banner** | the raid leader, 2 orc sentries, 1 rustler |

- **The raid leader** is new: an orc with about 180 hit points, on a par with Captain Janus. He carries the black
  horse banner, and it's what the bounty pays best for.
- **More players, more raiders:** one more tribesman or huntsman a band for every 2 players on the road's map past
  the first 2, up to 8 a band.
- **They already drop emblems.** Whatever the orc hole spawns has a 10% chance of a black horse emblem, wherever it
  dies, so TURN IN EMBLEMS works with no change.

### Who fights whom

- Raiders and the army are at war, as the goblins and the bulls are. Nobody else is drawn in.
- **The squad on the bridge** only exists today while a player is there. During a raid the event puts one there itself, so
  the bridge is always defended.
- A soldier's kill pays the players who were fighting that raider, as the game does.

### How it ends

| End | How | What follows |
|---|---|---|
| **Won** | the leader is dead, or no raiders are left | experience by what each player did; Janus's gate squad cheers; the camp's supplies hold |
| **Lost** | they reach the gate and stay 3 minutes | they go home; supplies fall by 1; for an hour the bridge has no squad and a goblin lair instead |
| **Time** | 80 long ticks (40 minutes) | they slip away; nothing gained or lost |

**A loss is felt but heals by itself.** No player's things or progress are ever taken.

## 5. A quest: how are they getting past us?

From the camp's commander, for players who find the camp before the path:

1. The commander is sure that nothing has passed the gate, and asks the player to find out how they do it.
2. The player walks the goatpath from one end to the other.
3. Reporting back pays once. After it, SEARCH at room 17 always works for that player.

It needs the quest tracker's `visit` objectives, which aren't built, or a few lines of the pack's own.

## 6. In what order

1. **The rooms:** the path, its hidden end, the lookouts, the goat. Works with no events at all.
2. **LOOK CAMP,** once the camp has supplies to show.
3. **The raid,** once `events` has bands: muster, march and the bridge first; then the road, the gate and the scaling.
4. **The quest.**

## 7. Tests

- Every room is reached from both ends, and nobody is ever stuck inside.
- The hidden end can't be found without SEARCH, and is always found after a raid.
- No goatpath room shares a square with another room, checked by the zone map script.
- A raid with nobody there reaches the gate, and ends.
- A raid met on the path never reaches the bridge.
- The server stopped in each stage carries on from it.
- Raiders and soldiers fight only each other and players.

## 8. Questions

1. **What level is the raid for?** *Proposed: 2 to 4 characters of level 8 to 10,* since the road leads up to Janus's
   level 11. The maze is already there for 11 to 13.
2. **Is losing the bridge for an hour too hard on low levels?** The road beyond it is theirs too. *Proposed: keep it, with
   goblins no stronger than the road's own.*
