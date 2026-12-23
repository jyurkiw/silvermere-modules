# The corn maze: notes from the prototype and the balancing

What was tried for [corn_maze.md](../corn_maze.md), and what came of it. Written 2026-12-22. Nothing
here is loaded by the game.

| Script | What | Takes |
|---|---|---|
| `grow.py` | grows 1,500 mazes, prints what they measure, draws one | about 25 seconds |
| `walk.py` | how far the Bull walks when he staggers off | about 10 seconds |
| `fight.py` | the fights, simulated | about 15 seconds |

All are plain Python 3. `grow.py` and `walk.py` use fixed seeds, so they give the same answer each
time. `fight.py` moves by a few percent when it's changed.

## The generator

- Drunk legs of 2 to 5 steps with sober A* legs of 2 to 5 between them work: 1,500 mazes, no
  failures, at most 7 tries. The usual main path is 29 rooms, the usual maze 215.
- **Paths must stay off each other's centre cells,** or a path that arrives early walls another out.
- **Every pair of neighbouring sections needs a secret path.** By chance alone some pairs have none,
  and the Bull couldn't cross. The generator puts one in.
- There were always at least 15 dead ends, so the first 7 to 9 camps always fit. (The
  pack now has 27 to 30, on the paths as well.)
- **The Bull's walk** to a random room of a neighbouring section: usually 25 rooms, 45 or fewer in 95%,
  66 at most. At a step every 3 seconds that's 75 seconds, 135, and 198.
- **Not measured yet:** what growing a maze costs in Lua, against the 1,000,000 instructions a hook
  may run.

## How fights work in the engine

Read from silvermere-lua, and what `fight.py` follows:

- **To hit:** `100 - defence² / (attack² / 140)`, held to 10 to 99. So accuracy 60 is nearly useless
  against armour 45, and accuracy 120 hardly notices it.
- **A round is 1,000 energy.** Attacks are picked at random until one can't be paid for, which ends the
  round. So costs decide the attacks a round, and a dear attack wastes what's left.
- **A critical** does 2 to 4 times the attack's most. A monster's chance is always 0. A `fighter` hook
  can set it. Above 40% only a third counts.
- **Damage resistance** comes straight off each blow, so it matters most against small ones.
- **A monster's listed spell at one player is cast at level 0,** whatever level the list says.
- **`Guarded`** (ability 146) names one kind of monster. The last one of that kind in the room takes the
  attack, when ATTACK is typed or a spell is cast at the guarded one. The bandits guard the warlock
  bandits and Leo, and the warlock bandits guard the bandit leaders.
- **A monster's kill of a monster** pays the players who were fighting the dead one. Its drops fall
  whoever killed it.

## The Bull

- **At 275 hit points he dies too soon:** four characters kill him before he runs in 42% of fights.
- **His trample's accuracy of 60 was the oddity.** He did 56 a round against armour 15, and 17 against
  45, less than the Old Bull's 24. Raising it to 130 and cutting the damage from 40-120 to 25-85
  gives 35 and 29.

What was tried with the new attacks, four characters and then five:

| Hit points | Four win | He runs | Never runs | Five win | He runs | Never runs |
|---|---|---|---|---|---|---|
| 500 | 100% | 0.6 | 43% | 100% | 0.2 | 82% |
| 600 | 96% | 0.8 | 20% | 100% | 0.4 | 56% |
| 700 | 94% | 1.1 | 3% | 100% | 0.7 | 34% |
| **800** | 87% | 1.3 | 0% | 99% | 0.9 | 17% |
| 900 | 80% | 1.5 | 0% | 98% | 1.1 | 3% |

A stronger set of attacks (trample 40-110, about 45 damage a round) was dropped: at 600 hit points four
characters lost a third of the fights, and lost two or three of their number.

## The others

- **The first rustler** (4-14) did no more than the huntsman, so he went to 5-16 with better accuracy.
- **The first scarecrow** made only 1.75 attacks a round. Cheaper attacks bring it to 2.06.
- **The war-shaman** at 240 hit points costs four characters about one of their number.

## What the simulation leaves out

- **The characters are guesses:** a warrior, a ranger, a priest, a mage, and a rogue as the fifth, at
  level 12. Everything else rests on them.
- Players never flee, change targets well, or use their classes' own powers.
- No goblins or scarecrows in the Bull's fights, so none of his tricks are measured.
- Magic resistance and dodging aren't there.

Leo with three bandits beats this party 4 times in 10. That's the check that the bandit keep really is
the harder end of this range.

## The rest of the farm

Meant to be on par with the slums or just above, perhaps the southern slums. **Still to do:** the
farm's monsters against that, and monster work in the southern slums themselves. What spawns on Slum
Street today, by the rooms' spawn bands (which of them are the southern slums is still to be checked):

| Band | Monsters | Hit points | Armour | Experience |
|---|---|---|---|---|
| 5 to 7 | thug, orc rogue | 28-30 | 10-14 | 20-22 |
| 8 to 9 | orc sentry, mercenary, orc lieutenant, half-ogre bodyguard | 46-60 | 15-25 | 35-120 |
| dark cultists' streets | dark cultist | 50 | 15 | 50 |

The farm's goblins now: tribesman 45 hit points and 75 experience, and in the unmerged fenced field
huntsman 58 and 100, rustler 70 and 140. So they pay two to three times what the slums do for about the
same hit points. The Old Bull (240 hit points, 26 damage a round) is far above either.
