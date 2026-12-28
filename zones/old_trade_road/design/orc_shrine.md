# The orc shrine (design)

Two rooms under the orc hole, and a boss for 4 to 5 characters of about level 12: the **orc
war-shaman**, whose chain lightning jumps from player to player until somebody carries it away
from the others.

**Status: built** (`orc_shrine.lua`, `war_shaman_fight.lua`, `janus_head.lua`). How it works, step
by step, is the book's [war-shaman tutorial](../../../book/src/tutorials/war-shaman.md). The numbers
haven't been tried by a real party yet.

## 1. The place

```
 (collapsed tunnel, NW: scenery)
        \
     [shadowy shrine]        the war-shaman
            |
     [dark entrance]         pitch black without a light
            :  GO HOLE, both ways
     [orc_hole_1]            the sinkhole at the end of the road
```

| Room | Light | What's there |
|---|---|---|
| `dark_entrance`, The Dark Entrance | -225 | Nothing spawns. GO HOLE leads back up; north is the shrine. |
| `shadowy_shrine`, The Shadowy Shrine | -225 | The war-shaman. South is the only way out. |

- **GO HOLE** is a command exit (`rb.command_exit`) in both rooms, with the same words each way.
  The hole's description already has "a small cave leads down".
- **The light:** a player sees nothing below -150, and below -200 it reads "pitch black". A torch
  adds 100 and a lantern 175, for everyone in the room. At -225 one torch gives -125, "barely
  visible".
- **The shrine** is as dark as the entrance.
- **The collapsed tunnel** is in the description only. It has no exit, and could get one later.

The descriptions, in short:

> **The Dark Entrance.** The cave closes in a few steps below the sinkhole, and the last of the
> daylight dies on walls slick with damp. Gnawed bones are heaped to either side of a path worn
> smooth by many feet. War chants roll out of the passage to the north. The hole back up to the
> road is a ragged patch overhead.

> **The Shadowy Shrine.** Runes cover every wall of this chamber, orc and goblin both, daubed in
> blood still wet enough to glisten. A flat stone, black with old offerings, stands in the middle. To the northwest a
> tunnel once led in here, but its roof has come down and choked it with rubble.

## 2. The orc war-shaman

| | War-shaman | Kobold king (the yardstick) |
|---|---|---|
| Hit points | 250 | 250 |
| AC / DR | 30 / 2 | 35 / 2 |
| Experience | 2250 (level 10 times 225) | 2250 |
| Melee | macana, 2 swings of 5 to 14 | 3 swings of 4 to 16 |
| Spells | elemental chaos, chain lightning, poison bolt | none |
| Back after | 1 hour | 3 hours |

- **One alive at a time** (`maxalive = 1`, `regenhrs = 1`), as the shrine's own monster
  (`specmon`).
- **Elemental chaos** is stock spell 30, in his `spells` list at 35%. A monster's spell at one
  player is cast at level 0, so it does the spell's own 7 to 13.
- **The macana** is only the name of his attack. He carries no weapon item, and drops none.
- **His head:** a 25% drop, one item. See section 5.

### Chain lightning

Cast on the first round of the fight, and again whenever it's ready.

1. It hits a random player in the shrine for 8 to 14 lightning. They are now **charged**: a
   lasting effect they can see on themselves.
2. Each round it leaps from the charged player to another, picked at random from the players **in
   the same room as the charged one**, wherever that is. The new one is hit and charged; the old
   one isn't any more.
3. **Never the same player twice in a row.** With nobody else to leap to, it fizzles.
4. It lasts 5 rounds: the cast and up to 4 leaps. Each leap adds 2 to the most it can do.

| Round | 1 | 2 | 3 | 4 | 5 | Whole chain |
|---|---|---|---|---|---|---|
| Damage | 8-14 | 8-16 | 8-18 | 8-20 | 8-22 | 65 on average |

8 to 14 is frost jet (stock 5) before its caster's level counts. A level-11 mage's does 8 to 25,
which the last leap comes close to.

- **Short-circuiting it:** the charged player walks out alone, and it has nowhere to go. If the
  others follow, it keeps leaping among them. It can leap to a bystander in the dark entrance.
- **The next cast** is 5 rounds after the last one, whether or not that chain fizzled. So
  breaking a chain early buys the rounds it had left, and there's never more than one.
- **His death** ends it at once.
- **Lightning resistance** cuts each hit.
- **A charged player who dies or logs out:** it leaps on from where they were.

### Poison bolt

Cast in place of chain lightning when it's ready and only one player is in the shrine, on the
same 5-round wait. The stock spell (35) does 21 to 35 at the level a druid learns it
(10), with a lasting poison bite after, so this is a spell of our own:

| | |
|---|---|
| **Hit** | 10 to 16 poison |
| **After** | 3 poison a round for 5 rounds |
| **In all** | 28 on average, against 65 for a full chain spread over a group |
| **Answers** | cure poison ends it; a kang is immune |

## 3. The orc bodyguards

When the fight starts he calls for help and three arrive, **once in his life**: leaving and coming
back doesn't bring more, and there are never more than three alive.

| | Bodyguard | Orc sentry (stock 18) |
|---|---|---|
| Hit points | 60 | 46 |
| AC / DR | 22 / 1 | 15 / 1 |
| Experience | 75 | 35 |
| Attacks | the sentry's | 80% 2 to 12, else 3 to 18 |

They stay when he dies.

## 4. The lines

They are in `war_shaman_fight.lua` and `shaman_fights.lua`. "Looking for a way out", on the charged player's skin, is the
hint to run.

## 5. The head

- **TURN IN HEAD** to Captain Janus in the command tent: 5000 experience and 250 gold for a
  character's first, 500 and 50 for each after, to the player who hands it in. One head a kill, so a group decides who gets it.
- Janus's TURN IN EMBLEMS already owns the word TURN there, so the head is a second thing that
  command takes, not a command of its own.
- An answer to ASK JANUS SHAMAN tells players about the bounty.

## 6. How it's built

Its two rooms are `areas/orc_shrine.json`, and `orc_shrine.lua` says how the war-shaman and his guards come
into it. The monsters are under `monsters/`. No engine change is expected.

- **The fight starts** at the first blow either way, or a player's spell at him.
- **Chain lightning is a real cast by him** (`m:cast`), so another pack's `monster_cast` hook can
  stop it. The leaps aren't casts.
- **The charge** is a Monster school spell with no effect of its own, as the toad venom is. The
  room the player stands in puts it on them (`sm.room.cast`), because a script has no call that
  does and he may be in another room. It lasts a round or two, so none is left behind.
- **The leap** runs on `round_tick`, not the shrine's `tick`, because the bolt leaves the room.
  `p:damage` does the damage.

The chain itself is kept in Lua. The charge only shows it, so nothing that touches a player's
spells changes the fight.

## 7. Tests

- GO HOLE both ways; the dark entrance without a light, and with one torch.
- The chain: never the same player twice in a row; the damage of each round; ends after 5; a
  second cast no sooner than 5 rounds after the first.
- The charged player leaves alone and it fizzles; leaves with another and it goes on; he dies and
  it ends.
- One player in the shrine gets the poison bolt; cure poison ends it; a kang is immune.
- Three bodyguards, once in his life.
- The head: 25%, handed in for the full reward once and the smaller one after; TURN IN EMBLEMS still works.
- A fight run by the game's own combat rounds.

## 8. Decided

1. **The shrine is as dark as the entrance:** bring a torch.
2. **A charged player who dies:** the bolt leaps on from where they fell.
3. **The head:** 5000 experience and 250 gold for a character's first, 500 and 50 for each after.
4. **The Kensei's Finishing Stroke** works on him. He's a low-level boss.
5. **The name** is the Shadowy Shrine.

Settled in the build: he and his bodyguards don't follow players out; the bolt doesn't leave the
road's map, and passes over anyone knocked out; a cast another pack interrupts still spends the
5-round wait.
