# Lairs with a budget

Status: **built**, in `commons` 0.10.0 ([lairs.lua](../../systems/commons/lairs.lua)). The zones follow: see [What's next](#whats-next).

- [What it's for](#what-its-for)
- [How it goes](#how-it-goes)
- [The rules](#the-rules)
- [What a monster costs](#what-a-monster-costs)
- [What a party finds](#what-a-party-finds)
- [What a pack can set](#what-a-pack-can-set)
- [Where it runs](#where-it-runs)
- [What it doesn't do](#what-it-doesnt-do)
- [What's next](#whats-next)

## What it's for

A lair should have more in it for a party than for one, as the Newhaven arena and the orc hole do. It grows by **numbers only**: nothing looks at a character's level, and a goblin is the same goblin for everybody.

A lair's size is a **monster budget**, not a count. Each monster has a cost, so a lair of 120 may be five weak ones or two hard ones.

## How it goes

A lair with nothing said but its monster, goblin tribesmen (22 each). Its budget works out at 160.

| Seconds | What happens | In the room | Budget left |
|---|---|---|---|
| 0 | Ann walks in. From 1 to 3 are there before she sees the room: say 2. The cooldown and the window start | 2 | 116 |
| 1 | Bob follows. One time in four he'd bring none. He rolls one | 3 | 94 |
| 2 | Cat follows. The third always brings one, and this time all that's open to her, 67% of the budget | 4 | 72 |
| 3 | Dan is the fourth, and has Bob's luck: none | 4 | 72 |
| 4 | Eve is the fifth. She always brings one, and may bring all that's left | 5 to 7 | 50 to 6 |
| 9 | The window shuts. What was left is gone | | 0 |
| 60 | Ann goes out and in. She's had hers | | 0 |
| 300 | The cooldown is over: a new budget, and nobody has had theirs | | 160 |

## The rules

**Decided by the user (2026-12-28):**

1. A lair has a budget, and each monster takes its cost from it.
2. The budget must pay for the fewest monsters the lair may bring, of its cheapest kinds. A lair whose budget doesn't is not valid.
3. The cooldown starts at the first spawn. At its end the budget is whole again.
4. A character sets off one spawn a cooldown. The list of who has is cleared with the budget.
5. The window, 9 seconds if nothing else is said, starts at the first spawn too. When it shuts, what's left of the budget is gone until the cooldown is over.
6. A spawn is set off by walking in. When a cooldown is over and characters are still in the room, there's a 35% chance that it fills around them. It's tried once each cooldown.
7. Hit points count in the cost.
8. A pack's author can set every number.

**Decided by the user after the first version:**

9. One character finds what the zones have now: from 1 to however many the lair holds, most often 2 or 3. On average that's 30 to 35% of the budget.
10. The budget opens by steps, `shares`: 67% to a party of three and all of it to five.
11. Each one after the first rolls for a new monster. The second and the fourth get none 20 to 35% of the time (`miss`, 25). The third and the fifth always get one, if the budget has one.
12. About 40% of the time (`spend`) as much is spent as can be. Otherwise something may be left.
13. What comes is drawn at random. One that costs too much gives way to the next cheaper, down the list, until one fits or there are none.
14. What a record can't tell of a monster, its author says by hand. Spells give their damage by a function of their level.

**Settled while building:**

- **Survivors are paid for first.** A cooldown can end with monsters alive. Their cost comes off the new budget, wherever they are, so a lair nobody clears doesn't pile up.
- **Everybody still there brings theirs** when it fills by itself: one roll for the room, then a spawn for each of them.
- **A try that fails** leaves the lair ready. Anybody who walks in sets it off, those who stepped out and back too. The next try is a whole cooldown later.
- **Characters are known by name,** so hanging up and coming back doesn't bring more. Any character counts, in the party or not.
- **A spawn that makes nothing starts nothing.** With the boss not back yet, or `when` saying no, the cooldown doesn't begin and nobody is on the list.
- **A budget left out is worked out,** and that's the usual way: what the first character's monsters cost on average, divided by 33%. So a lair is only a list and a `most`, and rule 9 holds in all of them.
- **The first character isn't held to their 33%.** It's an average: three may cost 41%.
- **A roll may reach past the character's share, but only for one monster.** Else the second character would find none whenever the first had found three, and the third couldn't be sure of one. Shares hold back what's spent beyond that one.
- **The 40% is rolled for each character,** and goes as far as their share. For the first it means `most`.
- **From the sixth on** a character is as the fifth: one more, if there's any budget left.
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
- **What a record doesn't tell** is its pack's to say, once for all lairs:
  - `lairs.spell(spell, function(level) return least, most, rounds end)` for a spell whose damage a script does, or that a blow sets off, or that lasts. One that lasts counts no more for being cast again.
  - `lairs.worth(kind, { summons = { { IMP, 2 } } })` for what it calls. Their costs are worked out as any monster's and added. `harm` is damage a round, `hp` what it heals back, and `cost` takes the place of the sum.
  - `lairs.untold()` lists the spells that lairs' monsters cast and nobody has told of, so a zone's test can ask for all of them.
- **What isn't counted at all:** magic resistance, stuns and other hindrances. Say it with `harm`.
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

## What a party finds

Measured over 1,500 rounds of a lair with `most = 3`, one kind of monster and nothing else said:

| Characters | Budget open | Spent, on average | Brings none |
|---|---|---|---|
| 1 | | 34% | never |
| 2 | 50% | 45% | 25% |
| 3 | 67% | 60% | never |
| 4 | 83% | 72% | 25% |
| 5 | 100% | 90% | never |

What's spent is less than what's open, for 60% of the time something is left. For a party of three to *spend* 67%, open 75% to it.

## What a pack can set

Every field, with what it is when left out, is in the [commons README](../../systems/commons/README.md#lairs-with-a-budget). A number is looked for in this order:

1. the lair's own fields;
2. the pack's `[settings.lair]` in its `pack.toml`, for a whole zone at once;
3. `[settings.lair]` of `commons`, for a whole server;
4. the defaults in `lairs.lua`.

The formula's numbers go the same way, in `formula` and `[settings.lair.formula]`.

## Where it runs

- **In Lua, in `commons`,** as dens and arenas do. The engine only got what Lua couldn't see: `sm.monster_kind(n)`, a kind's record with its attacks, and `sm.monster_pool(group, low, high)`, what a room would draw from.
- **In JSON** a room's `lair` with `monsters` or a `budget` is one of these. `worth` and `spell` are Lua only. One with a `monster` and a `most` is still the game's own.
- **One hook for a map,** not one for each lair, so a zone with a hundred of them costs no more at each step than a zone with one.
- **A budget is checked when the server has started,** not while the pack loads: there are no monsters to price before that. Ten lairs are checked a round. One that isn't valid stays empty, and the server's log says which room and why. A pack's test finds them with `lairs.problems()`. All else that's wrong with a lair stops the load.

## What it doesn't do

- **Maps don't show a `band` lair's monsters.** `monsters` are told to the tools as a den's are. A band isn't known until the server runs.
- **`sm.mock.tick`** doesn't play it: the mock has no costs and nobody walks in.
- **The game's own rooms** keep the game's own lairs.

## What's next

- **The Old Trade Road.** The six zones past Fourways are moved in a change of their own. The Old Trade Road's 70 dens each say how often two come and how often three, so they need looking at one by one.
- **Balance for parties.** The zones were measured with one fighter. A party of three or five hasn't been.
- **A standard way to summon,** which would tell `worth` by itself. Each boss's script calls its own now.
