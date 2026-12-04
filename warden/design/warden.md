# The Warden 1.0

Status: **built** (2026-12-03): the class and gear in `warden.lua`, taming in `tame.lua`. Every question answered. Two details the build settled: a `tame` happens when it's typed and the round's swings after it are skipped (one attempt a round, and no spell cast by hand in the same round, before or after), and the javelins aren't tagged ranged, since the Armsman's weapons pack already tags them thrown. A fighter who tames the beasts around it and fights
beside them. Built on the [pets](../../pets/design/pets.md) pack. This replaces the old
fork's Warden design (`design/warden.md` in jyurkiw/silvermere), whose companion shared the
Warden's hit points and couldn't die. Here a companion is a real monster that can.

- [Summary](#summary)
- [Taming](#taming)
- [What can be tamed](#what-can-be-tamed)
- [The early game](#the-early-game)
- [The class](#the-class)
- [Messages](#messages)
- [Resting](#resting)
- [Later](#later)
- [Decisions](#decisions)

## Summary

- **Warden 1.0 tames.** There are no leashes yet: a Warden makes a monster its pet with
  `tame`, in place of attacking.
- **Only monsters at or below the Warden's level** can be tamed. A weaker one gets the
  pets pack's bonus, so an early pet stays useful for a while.
- **A failed attempt always angers the monster.** There's no cooldown: taming costs your
  attacks for the round, which is price enough.
- **Taming a new pet makes the old one leave.**

## Taming

```
tame <monster>
```

- **It takes the place of your attacks** for the round, like a spell does.
- **The monster's level** comes from its experience value, through the pets pack's table.
  - **Above your level:** it can't be tamed. "The dire wolf ignores your offer of
    friendship." in red. The attempt costs nothing and doesn't anger it.
  - **At or below your level:** the attempt is rolled.
- **The odds:** 50%, plus 5% for each level the monster is below you, up to 90%. These are
  placeholders for the balance sim, set in `pack.toml`.
- **Success:** the monster stops fighting and becomes your pet, at the hit points it had.
  Your old pet, if any, leaves. Anything else fighting the monster is told it's been tamed,
  and stops.
- **Failure:** the monster is angered. It attacks you, if it wasn't already.
- **Not on a monster another player is fighting**, or one that's someone's pet.

## What can be tamed

A list in `pack.toml`, so the Warden tames beasts and not shopkeepers, guards or the
undead. Warden 1.0 starts with:

| Monster | Level (from experience) | Where |
|---|---|---|
| giant rat | 1 | Newhaven, the sewers |
| filthbug | 1 | the sewers |
| lashworm | 1 | the sewers |
| carrion beast | 2 | Newhaven |
| dire wolf | 18 | the Thrag cave |
| silverfish | 18 | the Silver River |
| dragonfish | 25 | the Silver River |

Monsters the stock charm rules mark as never charmable (charm level 999 and above) are never
on the list. More beasts get added as play-testing finds them.

## The early game

A new Warden tames a **giant rat or carrion beast in Newhaven**. With the bonus for weaker
pets, either should carry the Warden into **the sewers**, where **lashworms and filthbugs**
are tameable too, and maybe into the slums. Pets die and aren't raised, so expect frequent
trips back into the sewers for replacements. That's intended.

The **dire wolves of the Thrag cave** are the first real step up, around level 18.

## The class

Carried over from the old design, to revisit once taming plays well:

| Field | Warden | Note |
|---|---|---|
| HP per level | 7-11 | more than any stock class |
| fighting | 3 | fewer swings of its own; the pet makes up the difference |
| armour | leather; chain from level 10; scale from level 20 | through `can_use` |
| weapons | two-handed and ranged only | ranged items marked by the pack |
| magic | none | taming isn't a spell |
| experience | 140% | for the balance sim to check |
| titles | Cub, Scout, Tenderfoot, ... Huntsman | sixteen ranks, as in the old design |

## Messages

| When | Line |
|---|---|
| the monster is above your level | "The dire wolf ignores your offer of friendship." (red) |
| it isn't on the list | "The kobold ignores your offer of friendship." (red) |
| success | "The giant rat accepts your friendship." Room: "The giant rat accepts Devin's friendship." |
| failure | "The giant rat snarls and attacks you!" |
| someone else's pet, or a monster another player is fighting | "The giant rat is in no state to listen." |

Leaving, dying and the rest come from the pets pack.

## Resting

While the Warden rests, its pet beside it heals faster: on each of the Warden's rest ticks (every 21 seconds) it heals three times its own 30-second rate, as a resting player heals three times theirs. A rat (1 every 30 seconds) fills in about a minute instead of six. The multiplier is `rest_multiplier` in `pack.toml`. In `companion.lua`.

## Later

- **Leashes**, sold or found, for pets that can't be tamed.
- **Summoned companions** at higher levels.
- **PvP.** When Wardens get PvP work, a pet that kills a player needs handling on its own:
  the death goes through the room's safe-Colliseum check like any death (no penalty in a
  safe Colliseum, whoever lands the blow), but the attacker's side (the PvP level range and
  evil points, checked today only for a player's own attack) has to be applied for the pet's
  owner. Today a pet can't attack a player at all.

## Decisions

1. Warden 1.0 tames; no leashes.
2. Taming takes the place of your attacks. No cooldown.
3. Monsters above your level can't be tamed, with a red refusal and no anger.
4. A failed attempt always angers the monster.
5. Only listed beasts can be tamed; never-charmable monsters never are.
6. A new pet makes the old one leave.
7. The odds: 50%, plus 5% a level below you, up to 90%, as starting values for the sim.
