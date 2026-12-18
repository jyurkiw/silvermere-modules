# The ruined farmstead (design)

A side area off the Old Trade Road: a burned-out farm where goblin toad wardens keep the frogs
and toads they tame. It's the road's first place where monsters cast spells, and the book's
tutorial on monster spells is written from it.

## Status

- **Proposed.** Nothing is built. The open questions are at the end.
- **Engine:** everything this design uses is in silvermere-lua `main` (#121, monster spells and
  the Monster school; #115, `p:give`, `p:take`, `p:add_exp`). Modules pins it from
  silvermere-modules#104.
- **Left out on purpose,** so it waits on nothing: hit spells on attacks (E4, #89), scripted
  damage (E7, #117), monsters casting from scripts (E8, #118) and the cast hooks (E9, #119).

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
3. `createspell` and `deathspell`. They're cast at level 1 with no target, so they need a spell
   that works without one: a room spell or a self buff.
4. Through `commons.monsters.build_monster`, which passes the spell fields through as they are.
5. Testing a cast: spawn the monster, call `cast_random` until the player's hit points drop, and
   check that no player can learn the spell.

`monsters.md` section 8 then points to the new tutorial instead of saying spells are refused.

## 2. The place

A farm burned out by the goblins, its well choked with frogspawn. Five rooms, on the road map
(18), off one road room:

```
                 [pond]
                   |
[barn]--[yard]--[ruined farmhouse]
          |
       [lane]
          |
        road room (which one: question 1)
```

- **The lane** joins the road by a plain exit, or by a command exit (GO LANE) if it should be
  hidden like the camp's trail (question 2).
- **The yard and lane:** the frogs, a few at a time.
- **The barn:** the toad wardens' pen, a lair of one goblin toad warden and his frogs.
- **The pond:** the bull frog, the area's hardest monster, in a lair of one.
- **The farmhouse:** nothing spawns; a description and a hint at the pond.
- Built as a `commons.rooms` branch from the road room, as the camp is.

## 3. Monsters

Levels sit between the road (level 1 to 3) and the camp's level-10 NPCs: 3 to 6. All through
`commons.monsters.build_monster`, one file each in `zones/old_trade_road/monsters/`.

| Monster | Level | Casts | Notes |
|---|---|---|---|
| **tame marsh frog** | 3 | **frog spit** (Mon-0), 25%, level 5: small acid damage | Several in the yard and lane. Weak; the area's numbers. |
| **goblin toad warden** | 5 | **croak of command** (Mon-0) as `createspell`: a room buff for the monsters (question 4) | Melee goblin with a goad. One in the barn. |
| **bull frog** | 6 | **frog spit** 20%; **numbing slime** (Mon-0), 10%: a short slow or paralysis copied from a stock one | The pond's lair of one. |
| | | **bursting gland** (Mon-0) as `deathspell`: a poison cloud on the room as it dies | Teaches the death spell. |

- **The spells** are each `like` a stock spell (acid spit 535, poison cloud 142, a stock slow),
  with name, value and duration changed. None is a player spell.
- **The giant cane toad** stays on the road, unchanged; its poison still waits on E4.
- **No stock text** is copied: every name, description and line is new.

## 4. Quests

Through `quest_tracker`, given by the camp's NPCs, so the farmstead feeds the road's level
10-11 path.

- **The tired priest, "Frog venom":** bring him 5 venom glands for an antidote. The bull frog
  and the toad warden drop a gland (a defined item, like the black horse emblem); "give glands"
  or a hand-in at the priest takes them with `p:take` and pays with `p:give` and `p:add_exp`.
  Repeatable or once (question 5).
- **Captain Janus, "The toad wardens":** kill the goblin toad warden (a `kill_named`
  objective), once, after the black horse emblems have started (question 6).

## 5. Tests

As the road's (`zones/old_trade_road/tests/road.rs`):
- the branch's exits both ways and the walk from the road;
- each monster's spells loaded where they should be (the record's slots, cumulative pct);
- a frog casting frog spit at a player in a fight, and no player able to learn a Mon-0 spell;
- the bull frog's death spell going off;
- the quests: the glands dropping, the hand-in and its pay, Janus's kill credit.

## 6. Build order

1. **Support (a strong model):** the monster-spell tutorial's text and `monsters.md` section 8;
   the skills brought up to date (section 7). Before anything below.
2. **Content (Sonnet can do it):** the rooms, the monsters and their spells, the drops, tests.
3. **Content:** the quests.
4. Review before each merge.

## 7. Before Sonnet takes the content

The engine is done for this design. The guidance Sonnet reads isn't:
- **`skills/silvermere-rooms-zones`** says "monsters defined in Lua" aren't covered yet: wrong
  since monster definitions landed, and it would steer Sonnet away from them.
- **No monster skill.** Monsters are spread over the rooms skill (one line) and the commons
  README. A short `silvermere-monsters` skill: `build_monster`, attacks, drops (`monster_loot`
  with a map and `spawn_room` check), spells and the Monster school, and the traps
  (`createspell` at level 1 with no target; cast level 0-127).
- **`monsters.md` section 8** (above).
- **`skills/silvermere-quests`** should name `p:take`, `p:give{gold=}`, `p:add_exp` and
  `p:group()` as the reward and hand-in tools, with Janus's emblems as the example.

## Open questions

1. **Which road room** does the lane leave from? A low-numbered room (3 to 6, near the city)
   suits level 3 to 6 monsters. The direction must be one the room doesn't use.
2. **Plain exit or hidden** (GO LANE, like GO TRAIL)?
3. **Frogs or toads?** The camp's priest talks of goblins wrangling cane toads. Are the tamed
   frogs a second kind (marsh frogs, a bull frog), or more toads?
4. **The toad warden's create spell:** a buff for the monsters in the room, or something on
   himself? A room buff from a monster may need checking: it's cast with no target.
5. **The priest's venom quest:** once, or repeatable like the emblems? And the pay?
6. **Janus's toad warden quest:** wanted, and gated on the emblems?
7. **The name in game:** "the ruined farmstead" for the rooms, or a farm with a name?
