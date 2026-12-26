# The Harrier

Status: **built** (2026-12-24) as the `harrier` pack: the class and gear in `harrier.lua`, Snipe in
`snipe.lua`. One thing waits on [silvermere-lua#161](https://github.com/jyurkiw/silvermere-lua/issues/161):
sniping doesn't yet start the Harrier's own attack, so they type `attack`
([#210](https://github.com/jyurkiw/silvermere-modules/issues/210)). Numbers marked *placeholder*
are for the balance sim.

A hunter with druid magic who fights only with bows, slings and thrown weapons, and who picks
the ground: **Snipe** draws a monster out of the next room and into the Harrier's. It fills the
gap in druid magic between the Druid (Druid-3) and the Ranger (Druid-1), as the Warlock does
for the Mage.

- [The class](#the-class)
- [Weapons, armour and the buckler](#weapons-armour-and-the-buckler)
- [Snipe](#snipe)
- [The hunting sling](#the-hunting-sling)
- [What it's built on](#what-its-built-on)
- [Questions](#questions)
- [Decisions](#decisions)

## The class

| Class | HP/level | Exp | Magic | Fighting (`combat`) | Dodge | Weapons | Armour |
|---|---|---|---|---|---|---|---|
| Druid | 4-7 | 190% | Druid-3 | 2 (4) | - | Any blunt | Leather |
| Ranger | 5-9 | 250% | Druid-1 | 4 (6) | - | All | Leather |
| Warlock | 4-8 | 185% | Mage-2 | 3 (5) | - | Any 1-H | Chainmail |
| **Harrier** | **4-8** | **200%** | **Druid-2** | **3 (5)** | **25** | **Ranged and thrown** | **Leather** |

| Field | Value | Note |
|---|---|---|
| `number` | 20 | 16-19 and 21 are taken by built classes |
| `magery` / `magelvl` | `Druid` / `2` | the stock druid spells up to magic level 2; the last comes at 38 |
| `weapon` | `All` | bows are two-handed records; `can_use` narrows it |
| `armour` | `Studded Rigid Leather` | the heaviest leather, as the Druid, Ranger and Kensei |
| `basehp` / `hplevel` | `4` / `4` | *placeholder* |
| `combat` | `5` | fighting 3 (Average), on par with the Cleric and Warlock |
| `exp` | `100` | 200%, *placeholder*: the Warlock's 185% and a little for dodge and Snipe |
| abilities | `Dodge` 25, `Bash` | 25 is what the Mystic, Ninja and Kensei have |

### Level titles

Sixteen ranks in the stock level bands. `male|female` is the stock form for a title that differs.

| Levels | Title | Levels | Title |
|---|---|---|---|
| 1 | Fledgling | 35-39 | Sharpshooter |
| 2-4 | Slinger | 40-44 | Falconer |
| 5-9 | Fowler | 45-49 | Verderer |
| 10-14 | Beater | 50-54 | Keen Eye |
| 15-19 | Stalker | 55-59 | Stormbow |
| 20-24 | Archer | 60-64 | Master Archer |
| 25-29 | Marsh Hawk | 65-69 | Master Harrier |
| 30-34 | Thornshot | 70-110 | Grand Huntsman\|Grand Huntswoman |

## Weapons, armour and the buckler

- **Weapons:** anything tagged `ranged` or `thrown`, and nothing else.
  - `ranged`: the 16 stock bows, crossbows and slings. The tags are in the small
    `ranged_weapons` pack, which the Warden uses too.
  - `thrown`: the Armsman's weapons pack (`items/armsman_weapons`): throwing daggers, axes and
    hammers, javelins, chakrams.
  - **No shuriken.** Neither tag is on them, so nothing extra is needed.
- **Stock has no ranged combat.** These weapons fight as the melee items they are. Snipe is what
  makes the Harrier an archer.
- **A sling gets no buckler,** one-handed or not: it isn't a throwing weapon.
- **Off hand:** the stock buckler shield (item 57, sold by the Shield Shop, 41) and no other
  shield, and only with a **one-handed thrown weapon**.
  - Wearing the buckler is refused unless such a weapon is wielded.
  - Wielding anything else is refused while the buckler is on.
  - The engine already refuses a two-handed weapon with a full off hand.

## Snipe

```
snipe <monster> <direction>
```

From level 1. The Harrier shoots at a monster in an adjacent room. **It does no damage.** The
monster comes after the Harrier as if the Harrier had fought it and run, and may bring its
friends.

**It's instant, with no round cost and no cooldown.** You must be out of combat to snipe, and
sniping starts combat: the combat is the cooldown.

### What happens

1. The checks below run, in order. A refused shot costs nothing.
2. The shot is loosed. If the monster is good, the Harrier gets its [evil points](#good-monsters).
3. The monster walks through the exit into the Harrier's room, at once (`m:walk`), its group with
   it if it leads one. If it can't, the Harrier is told why and may try again.
4. It's angry at the Harrier (`m:anger`), and the Harrier engages it, as if they had typed
   `attack`. From there it's an ordinary stock fight and chase: leave, and it follows your trail.

There's no roll. A failed roll would cost nothing but typing the command again, so the "try" is
all in the checks.

### Out of combat

The Harrier is in combat while either is true:

- they're attacking something (`p.target`);
- a monster has attacked them in this round or the last, and is still alive and in the room.
  `p.target` doesn't show that, so the pack notes it from the combat hooks. A monster just sniped
  counts from the moment it arrives.

### Good monsters

Stock charges **10 evil points** for attacking a good monster. Snipe charges the same
(`p:add_evil(10)`), when the shot is loosed, whether or not the monster can come.

- **The list:** Lua can't see a monster's alignment, so the pack carries the kind numbers of every
  Good and Lawful Good stock monster in `good_monsters.lua` and loads them into a table at
  startup. A shot looks up `m.number`. There are 155: 71 Good and 84 Lawful Good.
- **Made by a script** (`tools/good_monsters.py`) that reads the game database (read-only) and writes the file, so it can be
  made again. It holds numbers only.
- **Neutral monsters aren't on it.** Stock charges nothing for them.
- **Monsters from other packs** aren't in the stock database. `good_monsters.add(number)` counts
  one. No zone calls it yet, so their good monsters cost nothing to snipe.
- **The order matters:** charge first, then anger. The stock attack doesn't charge for a monster
  that's already following you, so engaging afterwards can't charge twice.
- **Someone the game won't let do evil can't snipe a good monster:** a character forced lawful, or
  one with over 300 evil points. Stock refuses their attack too. So does tournament play, where
  nobody is charged: a good monster can't be sniped there.
- **The amount is a setting,** `good_evil`. At 0 nobody is charged or refused.
- **Evil warnings don't stop a shot,** though they'd stop a stock attack: `p:add_evil` passes over
  them.

### Friends

The stock group rules decide, so a pull behaves like a chase:

- **A group leader** brings the followers in its room, up to its kind's `maxfollow`.
- **A follower** never leaves a room its leader is in. A shot at one can't pull it alone: "The
  orc won't leave its leader." Shoot the leader and take the lot.
- **A monster with no group** comes alone.

Only the monster shot is angered. Friends pick targets as any monster does, so other players in
the room are fair game to them.

### The boundary checks

| # | Check | Refused when |
|---|---|---|
| 1 | Class | not a Harrier |
| 2 | Weapon | no `ranged` or `thrown` weapon wielded |
| 3 | Fighting | [in combat](#out-of-combat) |
| 4 | Way out | no exit that way, or it's shut or locked |
| 5 | Kind of exit | anything but a plain exit or an open door or gate. They all get the "no exit" line, so Snipe never gives a hidden one away |
| 6 | Map | the exit leads to another map (a kind of exit, so the same line) |
| 7 | Way back | the far room has no exit straight back that a monster can take, or it's shut |
| 8 | Protected | either room is protected |
| 9 | Target | no such monster there. Pets are never targets |
| 10 | Taken | another player, or a pet, is fighting it |

The rest are found when the monster tries to move, and the engine enforces them. The shot has been
loosed, and nothing comes:

| `m:walk` says | Meaning | The Harrier sees |
|---|---|---|
| `stationary` | it never moves: many shopkeepers and fixtures | "It doesn't move." |
| `refused` | your room belongs to another area, or an exit script says no | "It won't come this way." |
| `waiting` | its leader is there | "The orc won't leave its leader." |
| `full` | no place in your room | "There's no room for it here." |
| `held`, `slowed`, `down` | it can't move now | "It can't reach you." |

**`refused` is the important one.** It keeps monsters in their own area, so a boss can't be drawn
out into a town. Snipe must never pass `any_area`, `any_map` or `forced` to `m:walk`.

### Lines

| When | Line |
|---|---|
| shot, to the Harrier | "You loose a shot to the north. The orc turns your way!" |
| shot, to the room | "Devin looses a shot to the north." |
| shot, in the far room | "A shot flies in from the south and startles the orc!" |
| arrival | the stock arrival line |
| engaging | the stock `*Combat Engaged*` lines |

The throwing weapons say "throw" for "loose a shot". A thrown weapon isn't used up: ammunition
isn't tracked, as with the Armsman.

## The hunting sling

Newhaven's weapon shop (45) has only a free club and a free quarterstaff, and a Harrier can use
neither. It gets a third free weapon, beside them:

| Item | Damage | Speed | Str | Accuracy | Damage per 1000 energy | Price |
|---|---|---|---|---|---|---|
| club (stock) | 3-8 | 1000 | 40 | 0 | 5.50 | free |
| quarterstaff (stock) | 2-12 | 1200 | 30 | 0 | 5.83 | free |
| sling (stock) | 2-9 | 1200 | 30 | 0 | 4.58 | 5 gold |
| **hunting sling** | **2-9** | **1000** | **30** | **0** | **5.50** | **free** |

`like` the stock sling (625), one-handed, tagged `ranged`. As with the club and the quarterstaff,
it's deleted at cleanup (`DelCleanup`), so nobody hoards them.

It beats the stock sling at no price. That's the same oddity the free club has, and the cleanup
is what a bought sling is for.

## What it's built on

**One engine change: `p:attack(m)`,** for silvermere-lua. A script can't start a player's
auto-combat today, and "sniping starts combat" needs it. It would do what a typed `attack` does.
Everything else is there: `m:walk`, `m:anger`, `p:add_evil`, `sm.room.exits`, `sm.room.monsters`
and `sm.room.flags`.

Without it the monster still comes and attacks, but the Harrier has to type `attack`. That build
would work for testing.

**Why Snipe walks the monster itself.** The engine's chase follows the *player's trail*, the rooms
the player has walked through. A sniper may never have been in the monster's room, and `m:anger`
refuses a player in another room. So the pack walks the monster through the first exit, and the
stock chase takes over.

**Worth asking for later:** `m.group` and `m.group_role`, so a shot at a follower can bring its
leader.

**Tests to write:** one for each row of both check tables; a leader bringing its followers; a good
monster charged once, and an evil or neutral one not at all; no hidden exit given away; the
buckler in both orders.

## Questions

None open. The *placeholder* numbers wait for the balance sim.

## Decisions

1. The class is the Harrier; Warden was taken.
2. Druid-2 magic. Ranged and thrown weapons only, and no shuriken.
3. Leather armour and added dodge.
4. A buckler may be used with a one-handed thrown weapon. Not with a sling.
5. Snipe comes at level 1, does no damage, and makes the monster chase the Harrier as if they had
   run from it. It may bring friends.
6. Newhaven gets a newbie ranged weapon.
7. Snipe only works out of combat. It's instant, with no round cost and no cooldown, and it starts
   combat, which is the cooldown.
8. Sniping a good monster gives evil points, from a list of good monsters' numbers kept in the
   pack's memory.
9. Fighting 3, on par with the Cleric and Warlock.
10. The last title is Grand Huntsman or Grand Huntswoman. The rest are drafts.
