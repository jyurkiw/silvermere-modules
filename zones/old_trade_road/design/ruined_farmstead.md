# The ruined farmstead (design)

A side area off the Old Trade Road: a burned-out farm where goblin toad wardens keep the frogs
and toads they tame. It's the road's first place where monsters cast spells, and the book's
tutorial on monster spells is written from it.

The farm was built another way: [farm.md](farm.md) is what's there now.

## Status

- **Proposed.** Nothing is built. The open questions are at the end.
- **Engine:** everything this design uses is in silvermere-lua, merged or in review:
  - monster spells and the Monster school (#121, merged);
  - `p:give`, `p:take`, `p:add_exp` (#115, merged);
  - hit spells, monster groups (leaders and followers), spell `element` (#122);
  - the `monster_cast` and `monster_cast_done` hooks, `p:damage`, `p:resist`, `p:end_spell`,
    `m:ability` (#123, stacked on #122).
- **Before content work starts:** #122 and #123 merged, and modules' `Cargo.lock` bumped to them.

## 1. Why: the tutorial gap

The book teaches spell creation already: Invisibility (`invisibility.md`), copying a stock
self buff, and the weapon enchants (`weapon-enchants.md`), spells with scripted effects.

Monster spells aren't in it. `monsters.md` section 8 still says `spells`, `createspell` and
`deathspell` are refused, which stopped being true with #121.

The farmstead gives a new tutorial, **"Monsters that cast: the ruined farmstead"**, after the
monster tutorial:

1. A spell only monsters cast: `sm.define.spell{ like = ..., magic = 'Mon-0' }`, and why the
   Monster school keeps it out of the player schools.
2. A monster's `spells` list: each `pct` its own chance, at most 100 together, at most 5, and the
   cast `level`.
3. A hit spell on a bite, decided in Lua: the `monster_cast` hook rolls the 10% and cancels
   the rest; `round_tick` and `p:damage` do the poison's damage; `p:end_spell` ends it early.
4. The Monster school keeping the venom out of every player's spellbook, and the stock cure
   poison and racial immunity working on it as on any poison.
5. Leaders and followers: the warden and his frogs as a group.
6. Testing: a bite's venom cancelled and let through, the ticks, the cure, a kang.

`monsters.md` section 8 then points to the new tutorial instead of saying spells are refused.

## 2. The place

A farm burned out by the goblins, its well choked with frogspawn. Five rooms, on the road map
(18), off one road room:

```
                 [pond]
                   |
[barn]--[yard]--[ruined farmhouse]
          |
       [lane*]
        /
    road room (old road room #19)
```

- **The lane** joins the road by a plain exit. It is several rooms away from the road.
- **The yard and lane:** the frogs, a few at a time.
- **The barn:** the toad wardens' pen, a lair of one goblin toad warden and his frogs.
- **The pond:** the bull frog, the area's hardest monster, in a lair of one.
- **The farmhouse:** nothing spawns; a description and a hint at the pond.
- Built as a `commons.rooms` branch from the road room, as the camp is.

## 3. Monsters

Levels sit between the road (level 1 to 3) and the camp's level-10 NPCs: 3 to 6. All through
`commons.monsters.build_monster`, one file each in `zones/old_trade_road/monsters/`.

| Monster | Level | Group | Notes |
|---|---|---|---|
| **goblin toad-warden** | 5 | leader | Melee goblin with a goad. Wanders the farmstead with his frogs behind him. |
| **tame frog** | 3 | follower | Weak; the area's numbers. Its bite carries the toad venom (below). |
| **bull frog** | 6 | solo | The pond's lair of one. Its bite carries the venom too. |

- **Leaders and followers, no TAME command.** The stock group rules do it: the warden is
  `grouprole = 'Leader'`, the frogs `grouprole = 'Follower'`, one `group` number for both
  (100 or above: stock groups use 0 to 27).
  - Give the frogs the warden's `maxfollow` (4). The original reads the limit from the first
    follower's own `maxfollow` after it moves, so followers with 0 let only one follow.
  - Followers only follow from their leader's room: the barn spawns the warden and his frogs
    together (a `commons.rooms` lair with a list).
- **The giant cane toad** on the road gets the venom bite too.
- **No stock text** is copied: every name, description and line is new.

### The toad venom

Since built, it lasts 6 rounds (30 seconds) and ends with a round's damage.

The one new spell. A **Monster school** spell (`magic = 'Mon-0'`) the frogs' and toad's bite
carries as its `hitspell`, so it's tried on every bite that does damage. Lua decides the rest:

| | |
|---|---|
| **Spell** | `toad_venom`, Mon-0, `element = 'poison'`, lasting 7 rounds (35 seconds). Its one ability is `Poison` at 0: it marks the player poisoned without the stock 30-second poison level. |
| **Chance** | A `monster_cast` hook: for `toad_venom` with `c.kind == 'hit'`, `math.random(100) > 10` returns `false` (cancelled, nothing said). 10% of damaging bites poison. |
| **Damage** | A `round_tick` hook (every 5-second round): each player with the venom (`p:has_spell`) takes 1 or 2, weighted to 1, through `p:damage{ amount, element = 'poison' }`, and is told. |
| **Resisting** | After each tick, a roll to shake it off early: `p:end_spell(VENOM)`. |
| **Average** | 7 over the spell's 7 rounds with the numbers below; at most 14. |
| **Cure** | Cure poison from any priest or druid ends it: the stock Cure Poison ends a lasting spell whose element is Poison. |
| **Kang** | Racial Poison Immunity: the stock `Poison` ability skips the immune, so a kang never gets the spell; and `p:damage` with `element = 'poison'` deals them 0 (`p:resist('poison')` is 100). |

The numbers (question 8), each giving an average of 7 over the 7 rounds:

| 2 damage | Per round | Resist a round | Rounds on average | Runs all 7 rounds |
|---|---|---|---|---|
| 10% | 1.10 | 3.2% | 6.4 | 82% |
| 20% | 1.20 | 6.1% | 5.8 | 68% |
| **25%** (proposed) | 1.25 | 7.5% | 5.6 | 62% |
| 30% | 1.30 | 8.9% | 5.4 | 57% |

## 4. Quests

Through `quest_tracker`, given by the camp's NPCs, so the farmstead feeds the road's level
10-11 path.

- **The tired priest, "Frog venom":** bring him 5 venom glands for an antidote. The bull frog
  and the toad warden drop a gland (a defined item, like the black horse emblem); "give glands"
  or a hand-in at the priest takes them with `p:take` and pays with `p:give` and `p:add_exp`.
  Repeatable or once (question 4).
- **Captain Janus, "The toad wardens":** kill the goblin toad warden (a `kill_named`
  objective), once, after the black horse emblems have started (question 5).

## 5. Tests

As the road's (`zones/old_trade_road/tests/road.rs`):
- the branch's exits both ways and the walk from the road;
- the warden and frogs in one group: when the warden walks, his frogs come along;
- a bite's venom: cancelled by the 10% roll, let through, ticking 1 or 2 a round, ended early
  by the resist roll, ended by cure poison, never on a kang; no player able to learn it;
- the quests: the glands dropping, the hand-in and its pay, Janus's kill credit.

## 6. Build order

1. **Support (a strong model):** after #122 and #123 merge and the lock bump, the
   tutorial's text and `monsters.md` section 8;
   the skills brought up to date (section 7). Before anything below.
2. **Content (Sonnet can do it):** the rooms, the monsters, the venom, the drops, tests.
3. **Content:** the quests.
4. Review before each merge.

## 7. Before Sonnet takes the content

The engine is done for this design (#122 and #123 to merge). The guidance Sonnet reads isn't:
- **`skills/silvermere-rooms-zones`** says "monsters defined in Lua" aren't covered yet: wrong
  since monster definitions landed, and it would steer Sonnet away from them.
- **No monster skill.** Monsters are spread over the rooms skill (one line) and the commons
  README. A short `silvermere-monsters` skill: `build_monster`, attacks, drops (`monster_loot`
  with a map and `spawn_room` check), groups (and the `maxfollow` trap), hit spells, spells
  and the Monster school, the `monster_cast` hooks and `p:damage`, and the traps (a
  single-target list spell is cast at level 0; `createspell` at level 1 with no target).
- **`skills/silvermere-combat-scripting`** should point at the monster cast hooks for monster
  behaviour (interrupts, mute, boss phases).
- **`monsters.md` section 8** (above).
- **`skills/silvermere-quests`** should name `p:take`, `p:give{gold=}`, `p:add_exp` and
  `p:group()` as the reward and hand-in tools, with Janus's emblems as the example.

## Open questions

1. **Which road room** does the lane leave from? A low-numbered room (3 to 6, near the city)
   suits level 3 to 6 monsters. The direction must be one the room doesn't use.
2. **Plain exit or hidden** (GO LANE, like GO TRAIL)?
3. **Frogs and toads:** tame frogs and a bull frog at the farmstead, and the venom on the road's
   cane toad too?
4. **The priest's venom quest:** once, or repeatable like the emblems? And the pay?
5. **Janus's toad warden quest:** wanted, and gated on the emblems?
6. **The name in game:** "the ruined farmstead" for the rooms, or a farm with a name?
7. **The resist roll:** a flat chance a round, or one that grows with the player's health?
8. **The numbers:** 25% for 2 damage with a 7.5% resist a round, or another row?
