# Lairs with a budget

Status: **built**, in `commons` 0.10.0 ([lairs.lua](../../systems/commons/lairs.lua)). No zone uses it yet: see [What's next](#whats-next).

- [What it's for](#what-its-for)
- [How it goes](#how-it-goes)
- [The rules](#the-rules)
- [What a monster costs](#what-a-monster-costs)
- [What a pack can set](#what-a-pack-can-set)
- [Where it runs](#where-it-runs)
- [What it doesn't do](#what-it-doesnt-do)
- [What's next](#whats-next)

## What it's for

A lair should have more in it for a party than for one, as the Newhaven arena and the orc hole do. It grows by **numbers only**: nothing looks at a character's level, and a goblin is the same goblin for everybody.

A lair's size is a **monster budget**, not a count. Each monster has a cost, so a lair of 120 may be five weak ones or two hard ones.

## How it goes

A lair with a budget of 132, `min = 2`, `most = 2`, and goblin tribesmen (22 each):

| Seconds | What happens | In the room | Budget left |
|---|---|---|---|
| 0 | Ann walks in. Her two are there before she sees the room. The cooldown and the window start | 2 | 88 |
| 1 | Bob follows her, and brings two | 4 | 44 |
| 2 | Cat follows, and brings two | 6 | 0 |
| 3 | Dan follows. The budget is spent | 6 | 0 |
| 9 | The window shuts. What was left would be gone | | 0 |
| 60 | Ann goes out and in. She's had hers | | 0 |
| 300 | The cooldown is over: a new budget, and nobody has had theirs | | 132 |

## The rules

**Decided by the user (2026-12-28):**

1. A lair has a budget, and each monster takes its cost from it.
2. The budget must pay for the fewest monsters the lair may bring, of its cheapest kinds. A lair whose budget doesn't is not valid.
3. The cooldown starts at the first spawn. At its end the budget is whole again.
4. A character sets off one spawn a cooldown. The list of who has is cleared with the budget.
5. The window, 9 seconds if nothing else is said, starts at the first spawn too. When it shuts, what's left of the budget is gone until the cooldown is over.
6. A spawn is set off by walking in. When a cooldown is over and characters are still in the room, there's a 35% chance that it fills around them. It's tried once each cooldown.
7. Hit points count in the cost, and each spawn is from `min` to `most` monsters.
8. A pack's author can set every number.

**Settled while building:**

- **Survivors are paid for first.** A cooldown can end with monsters alive. Their cost comes off the new budget, wherever they are, so a lair nobody clears doesn't pile up.
- **Everybody still there brings theirs** when it fills by itself: one roll for the room, then a spawn for each of them.
- **A try that fails** leaves the lair ready. Anybody who walks in sets it off, those who stepped out and back too. The next try is a whole cooldown later.
- **Characters are known by name,** so hanging up and coming back doesn't bring more. Any character counts, in the party or not.
- **A spawn that makes nothing starts nothing.** With the boss not back yet, or `when` saying no, the cooldown doesn't begin and nobody is on the list.
- **What's left buys what it can.** A spawn that can't pay for `min` brings fewer.
- **Looking in from next door** sets nothing off. It does in the game's own lairs.
- **A teleport in counts** as walking in.
- **A party may send one in,** wait for the window to shut and share a small lair. That's allowed: they share its experience too, and the cooldown is running.
- **After a restart** monsters it left in the room are still its own, and are paid for.

## What a monster costs

It's what the monster would do to one fighter, always the same one, before that fighter had killed it:

```
rounds = hp / (the fighter's chance to hit its AC * (the fighter's damage - its DR))
harm   = its average damage for its energy, less the fighter's DR, times its chance to hit the fighter's AC
cost   = scale * (rounds * harm) ^ power
```

`power` is 0.5, a square root, so a monster twice as tough that hits twice as hard costs twice as much. The chances to hit are the game's own sum.

- **Spells count:** those it attacks with, at their chance to go off, and those it casts between rounds.
- **What isn't counted:** poison and other effects that last, spells a blow sets off, summoning, healing itself, magic resistance, and all that a script does. For a monster like that, give a `cost` by hand.
- **The fighter is weak on purpose** (attack 90, 25 a round, AC 25, DR 1), so that the first zone's monsters differ. To a zone of level 50 everything is hard and the costs are large, which does no harm: only a lair's own monsters are compared.

Some of them, and [all of them](costs.md):

| Monster | Zone | HP | AC/DR | Cost |
|---|---|---|---|---|
| goblin tribesman | Old Trade Road | 45 | 14/1 | 22 |
| goblin huntsman | Old Trade Road | 58 | 17/1 | 44 |
| raiding hobgoblin | Old Trade Road | 190 | 48/4 | 144 |
| the Old Bull | Old Trade Road | 240 | 45/2 | 193 |
| river eel | Sallow Mere | 172 | 45/3 | 216 |
| pass lynx | Winter March | 396 | 58/5 | 659 |

On damage alone the huntsman (about 20 for 1,000 energy) would cost more than the hobgoblin (17). That's why hit points are in it.

**A budget is written as a number.** If a monster's record changes, its cost does, and the lair may hold one more or one fewer.

## What a pack can set

Every field, with what it is when left out, is in the [commons README](../../systems/commons/README.md#lairs-with-a-budget). A number is looked for in this order:

1. the lair's own fields;
2. the pack's `[settings.lair]` in its `pack.toml`, for a whole zone at once;
3. `[settings.lair]` of `commons`, for a whole server;
4. the defaults in `lairs.lua`.

The formula's numbers go the same way, in `formula` and `[settings.lair.formula]`.

## Where it runs

- **In Lua, in `commons`,** as dens and arenas do. The engine only got what Lua couldn't see: `sm.monster_kind(n)`, a kind's record with its attacks, and `sm.monster_pool(group, low, high)`, what a room would draw from.
- **In JSON** a room's `lair` with a `budget` is one of these. One with a `monster` and a `most` is still the game's own.
- **One hook for a map,** not one for each lair, so a zone with a hundred of them costs no more at each step than a zone with one.
- **A budget is checked when the server has started,** not while the pack loads: there are no monsters to price before that. Ten lairs are checked a round. One that isn't valid stays empty, and the server's log says which room and why. A pack's test finds them with `lairs.problems()`. All else that's wrong with a lair stops the load.

## What it doesn't do

- **Maps don't show a `band` lair's monsters.** `monsters` are told to the tools as a den's are. A band isn't known until the server runs.
- **`sm.mock.tick`** doesn't play it: the mock has no costs and nobody walks in.
- **The game's own rooms** keep the game's own lairs.

## What's next

**Moving the zones over.** The six zones past Fourways have about 460 lairs, made by one helper in each, and the Old Trade Road has 70 dens and 8 plain lairs. The code is a few lines a zone. The numbers are the work, and there's a choice in them:

- **The first character's share.** The zones were measured with one fighter against a full lair of 2 or 3. With `min` and `most` at that number, one character finds what's there today, two find twice as many, and the budget says where it ends.
- **Or a smaller share,** 1 or 2 each. Parties find about what they do now, and one character finds less.

Either way the balance runs should be done again for parties.
