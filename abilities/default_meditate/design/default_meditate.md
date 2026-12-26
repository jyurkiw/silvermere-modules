# Default Meditate: mana while resting

In the stock game a player gets some hit points every 30 seconds whatever they're doing, and
more every 21 seconds while they `REST`. Mana only has the first of those. With this pack,
resting gives casters mana every 21 seconds too, in smaller ticks than the 30-second one.

## The rule

The usual tick, which the stock game gives every caster every 30 seconds, is:

```text
casting stat * (level + 20) * (magic level + 2) / 1650, rounded down
```

Each rest tick gives `rest_pct` percent of that (a setting, 50 by default), rounded down and
at least 1. It never goes past the caster's maximum. The casting stat depends on the class's school of magic:

| School | Casting stat | Classes (magic level) |
|---|---|---|
| Mage | intellect | Mage (3), Warlock (2), Gypsy (2), War Mage (1) |
| Priest | willpower | Priest (3), Cleric (2), Missionary (2), Paladin (1) |
| Druid | the mean of willpower and intellect, rounded down | Druid (3), Harrier (2), Ranger (1) |
| Bard | charm | Bard (2) |

Example: a level 10 Mage with 90 intellect gets 90 * 30 * 5 / 1650 = 8 mana every 30 seconds,
and 4 more every 21 seconds while resting.

Everyone else rests as before: classes without magic, and the Kai classes (Mystic, Kensei,
Sohei).

## Beside the stock regeneration

| | How often | Mana |
|---|---|---|
| Any caster, whatever they're doing | every 30 seconds | the usual tick, scaled by "Alter Mana Regeneration" |
| Meditating | every 15 seconds | the usual tick |
| Resting, with this pack | every 21 seconds | half the usual tick |

Resting adds to the 30-second regeneration, as meditating does, so any 30 seconds of resting
have two or three separate ticks of mana: the stock one, and one or two rest ticks. Meditating is still the
faster way to get mana back; resting also gives hit points.

The stock numbers are in silvermere-lua's `crates/silvermere-rules/src/regen.rs`, and the
ticks that use them in `crates/silvermere-engine/src/cycles/`. A script can't read "Alter Mana
Regeneration", so it doesn't change the rest tick.

## How it's built

One `rested` hook, which the engine fires on every rest tick, hurt or not. No engine change.

**The class table.** A script can read a player's class name but not the class's school or
magic level, so the pack keeps its own table of them, by class name. A class it doesn't name
gets no mana, so a new casting class needs a line in `default_meditate.lua`, and so does a
stock class whose name or magic is changed.

## Later

Let scripts read a class's school and magic level (a silvermere-lua change). The table could
then go, and new casting classes would work without being listed.
