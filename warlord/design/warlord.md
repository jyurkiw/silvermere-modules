# The Warlord

Status: **rough draft** (2026-12-09), the first round of questions answered. The orders and
formations are new in this draft and open for review. Every number is a placeholder for the
balance sim.

The Warlord is a leader who fights from behind a shield. A melee fighter with a one-handed
weapon and a shield, in any armour, who wins humanoid enemies over to fight beside it, and
directs them with orders and formations. It's the third pet class, after the
[Warden](../../warden/design/warden.md) (who tames beasts) and the
[Necromancer](../../necromancer/design/necromancer.md) (who raises the dead). Built on the
[pets](../../pets/design/pets.md) pack, with a *recruit* as its kind of pet.

- [Summary](#summary)
- [The class](#the-class)
- [Recruiting](#recruiting)
- [Who can be recruited](#who-can-be-recruited)
- [Recruit accuracy](#recruit-accuracy)
- [Orders](#orders)
- [Formations](#formations)
- [Messages](#messages)
- [Decisions](#decisions)
- [Later](#later)

## Summary

- **Any one-handed melee weapon, and a shield.** Nothing two-handed, nothing ranged.
- **All armour**, from level 1.
- **Fighting 3**, like the Warlock, Cleric and Ninja. **The recruit does a large part of
  the damage.**
- **It recruits humanoids** where the Warden tames beasts: `recruit <monster>`, in place of
  its attacks for the round. One recruit at a time, as loyal as a Warden's pet.
- **Orders and formations**, the Armsman's maneuvers and tactics turned toward the recruit.

## The class

| Field | Warlord | Note |
|---|---|---|
| HP per level | 6, +4 random | the Warrior's |
| fighting | 3 (5 in the class record, which counts 2 higher) | the Warlock's, Cleric's and Ninja's |
| armour | all | |
| weapons | every one-handed melee weapon | through `can_use` |
| shields | yes | |
| magic | none | recruiting isn't a spell |
| abilities | `recruit`, [orders](#orders), [formations](#formations) | |
| experience | 140% | the Warden's, for the balance sim to check |
| titles | to write | |

## Recruiting

```
recruit <monster>
```

The Warden's `tame`, with a leader's differences:

- **It takes the place of your attacks** for the round, like `tame` and a spell do.
- **Only humanoids** on the [recruit list](#who-can-be-recruited).
- **Only at or below your level** (the pets pack's level from experience). Above it: "The
  orc lieutenant laughs at your offer." The attempt costs nothing and doesn't anger it.
- **The odds:**
  - 50%, plus 5% for each level the monster is below you,
  - plus the Charisma bonus, (Charisma − 50) / 5 %,
  - plus 10% when the monster is below half its hit points (beat it down, then offer
    terms),
  - up to 90%.
- **Success:** the monster stops fighting and becomes your recruit, at the hit points it
  had. Anything else fighting it is told it has switched sides, and stops. Your old
  recruit, if any, leaves.
- **Failure:** it's angered, and attacks you if it wasn't already.
- **Not on a monster another player is fighting**, or one that's someone's pet.
- **A recruit scales** with the pets pack's bonus for weaker pets, like a Warden's pet.
- **A recruit is as loyal as a Warden's pet:** no upkeep, no desertion.

## Who can be recruited

The stock monster records have no "humanoid" marker. Their type field groups monsters by
region, not by kind, so a giant rat and an orc rogue share a type. So, like the Warden's,
the list is in `pack.toml`:

| Monster | Experience | Level (from experience) |
|---|---|---|
| kobold thief | 13 | 1 |
| orc rogue | 22 | 2 |
| kobold slave | 25 | 3 |
| orc sentry | 35 | 3 |
| bandit | 55 | 4 |
| orc lieutenant | 55 | 4 |
| dark goblin archer | 80 | 6 |
| dark goblin | 150 | 12 |
| black orc | 160 | 12 |

To fill in: thugs, cutpurses, the nomadic tribesmen, the serpentkin, the gnoll scouts,
mercenaries and so on. Never shopkeepers, guards, trainers or named characters.

## Recruit accuracy

A recruit does much of the Warlord's damage, so its hit chance matters more than a Warden's
pet's. The cross-check is in the pets design, [pet accuracy](../../pets/design/pets.md#pet-accuracy).
In short, stock monster accuracy is far too low for fighting other monsters. The kobold
slave hits only 10% of the time, and the orc rogue and kobold thief under 40%, where a
fighting-3 player of their level hits about 65%. The pets pack fixes it for every pet
class: a pet attacks with the better of its own accuracy and a fighting-3 player's attack
value at its level.

## Orders

Like the Armsman's maneuvers. **Five orders by level 10**, one each at 2, 4, 6, 8 and 10.
Each has its own cooldown, and every order starts a **general cooldown of 6 rounds**
before any other order or a formation change. Each has a ready line when its own cooldown
ends. An order that needs the recruit fails without one ("You have no one to command.").

| Level | Order | The Armsman's | Does | Own cooldown |
|---|---|---|---|---|
| 2 | **Charge** | Strike | The recruit's next round of attacks: −25% accuracy (+1% per 2 of your levels), double damage on a hit | 18 |
| 4 | **Shield Bash** | Kick | You bash your target with your shield: −20% accuracy for 1 round. Needs a shield. Instant | 12 |
| 6 | **Hold the Line** | Stomp | Foes attacking your recruit turn on you: a draw of 50 toward you, for the monsters fighting your recruit. Instant | 12 |
| 8 | **Flank** | Throw | The recruit circles the foe: its next round of attacks can't be dodged and gets +10% crit | 12 |
| 10 | **Rally** | Sweep | The recruit gets back 20% of its maximum hit points, and loses any lasting debuff | 24 |

Ready lines, in `pack.toml` like the Armsman's:

| Order | Ready line |
|---|---|
| Charge | "Your recruit is ready to charge again." |
| Shield Bash | "You set your shield for another bash." |
| Hold the Line | "You're ready to hold the line again." |
| Flank | "Your recruit is ready to flank again." |
| Rally | "Your voice is ready to rally again." |

## Formations

Like the Armsman's tactics: one at a time, `formation <name>`. A change is refused during
the general cooldown. The `formations` command lists them, with ` * ` on the current one.

| Formation | From level | The Armsman's | Does |
|---|---|---|---|
| **Column** | 1 | Balanced | Nothing. The default |
| **Spearhead** | 1 | Aggressive | Recruit +20% swing speed and +5% crit. You lose your shield's armour |
| **Shield Wall** | 1 | Defensive | Needs a shield. Your shield's armour is doubled, and the recruit gets half your shield's armour. Both of you −10% attack speed |
| **Vanguard** | 8 | Threatening | Foes have an extra (10 + 0.5 a level)% chance to attack you rather than your recruit. Hold the Line's cooldown is 1 shorter |
| **Pincer** | 15 | Precise | Recruit +20% accuracy against your target. You −5 armour |
| **Phalanx** | 25 | Aegis | Foes −10% accuracy against you and the recruit. A second charge of Shield Bash and Hold the Line |
| **Warband** | 30 | Destroyer | Recruit +20% damage. A second charge of Charge and Flank |

The formations follow the Armsman's tactics closely, so the armsman pack's tactic code is
the model. The second charges and the general cooldown work the same way.

## Messages

| When | You see | The room sees |
|---|---|---|
| Recruit, success | "The orc rogue lowers its weapon and falls in behind you." | "The orc rogue lowers its weapon and falls in behind Brannoc." |
| Recruit, failure | "The orc rogue spits at your offer and attacks!" | "The orc rogue spits at Brannoc's offer and attacks!" |
| Above your level | "The orc lieutenant laughs at your offer." | |
| Not humanoid | "The giant rat doesn't understand you." | |
| Charge | "You order the orc rogue to charge!" | "Brannoc orders the orc rogue to charge!" |
| Shield Bash | "You slam your shield into the kobold thief, knocking it off balance!" | the same, with your name |
| Hold the Line | "You bellow and step in front of the orc rogue!" | the same, with your name |
| Flank | "The orc rogue circles around the kobold thief!" | the same |
| Rally | "You rally the orc rogue!" | "Brannoc rallies the orc rogue!" |
| Formation | "You form up in a Shield Wall." | "Brannoc forms up in a Shield Wall." |

## Decisions

Answered on 2026-12-09:

1. **Fighting 3**, the Warlock's, Cleric's and Ninja's. The recruit is a large part of the
   damage, so [recruit accuracy](#recruit-accuracy) is checked against players'.
2. **Every one-handed melee weapon.**
3. **The odds include the Charisma bonus and the hurt-monster bonus.**
4. **Recruits scale** with the pets pack's bonus.
5. **One recruit at a time.**
6. **As loyal as a Warden's pet.**
7. **Orders and formations**, like the Armsman's maneuvers and tactics.
8. **The recruit list is in `pack.toml`.**

Open, for this draft:

- The five orders and seven formations above: the right effects, and the right levels?
- Rally's healing makes the Warlord the only class besides the Necromancer that heals a
  pet. Keep it, or make Rally something else, such as fear removal and +accuracy?

## Later

- Level titles and a help topic.
- Orders and formations past level 30.
