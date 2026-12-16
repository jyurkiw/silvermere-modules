# The Smoke Binder

Status: **first draft** (2026-12-11), with open [questions](#questions). It replaces the
"Djinn" stub, whose temporary pets went to the
[Necromancer](../../necromancer/design/necromancer.md) for Control Undead. The numbers are
placeholders for the balance sim.

The Smoke Binder is a pet class that summons genies. It has four of them, each with its own
part to play, and they're frail for what they do. When one dies it needs time before it can
be summoned again, so the Binder's core skill is **the rotation**: which genie is out, when
to switch, and when to spend one. Go through them too fast and the Binder is alone, which a
pet class doesn't want to be. Built on the [pets](../../pets/design/pets.md) pack.

- [Summary](#summary)
- [The class](#the-class)
- [The genies](#the-genies)
- [The rotation](#the-rotation)
- [How a genie fights](#how-a-genie-fights)
- [Each genie](#each-genie)
- [Spells](#spells)
- [Unbinding](#unbinding)
- [What it needs](#what-it-needs)
- [Settings](#settings)
- [Questions](#questions)
- [Decisions](#decisions)

## Summary

- **Four genies**, summoned at levels 1, 6, 12 and 18: the **Jinn** (control), the **Dao**
  (tank), the **Ifrit** (a backstabbing glass cannon) and the **Marid** (healer). Roles
  aren't absolute: each can fight.
- **One genie out at a time.** They scale with the Binder's level all the way, so the
  level-1 Jinn is still worth summoning at 50.
- **Genies are frail for their role.** The Dao holds attention better than it survives it;
  the Ifrit kills fast and dies fast.
- **A genie that dies goes on cooldown.** Lose them too quickly and the Binder runs out.
- **Genies attack three ways:** melee, random secondary attacks they rotate through, and
  tertiary attacks set off by the Binder's spells, in place of their melee.
- **The Binder's spells** are single-target damage, and single-target damage that also buffs
  the genie, alternating as it levels.
- **Its room damage is unbinding a genie**: blowing it up, which puts it on a short
  cooldown. Effect and pure-damage unbindings alternate, from level 11.
- **Genies can't be named**, like the Necromancer's pets.

## The class

A caster. Everything here is a placeholder: see [Questions](#questions).

| | Smoke Binder |
|---|---|
| Hit points | base 3, +4 random a level: a Mage's, a little more, since it sometimes fights alone |
| Combat | 1 (3 in the class record) |
| Magic | to decide: Mage-3, or a Binding realm through the Necromancer's realm hook |
| Weapons | the Mage's |
| Armour | the Mage's (robes) |
| Experience | 140%, the Warden's and the Necromancer's |

## The genies

Each genie is a summoning spell and a new monster record defined by the pack. **Its stats
follow the Binder's level**, all the way to 50: a monster the pets pack would call that
level, times the genie's own multipliers. They're worked out again whenever the Binder's
level changes, as the pets pack's bonus is, keeping the proportion of hit points.

| Level | Genie | Role | Element | Hit points | Damage | Armour |
|---|---|---|---|---|---|---|
| 1 | **Jinn** | control | air (lightning) | 70% | 80% | low |
| 6 | **Dao** | tank | earth (stone) | 110% | 70% | high AC and DR |
| 12 | **Ifrit** | rogue | fire | 50% | 150% | none |
| 18 | **Marid** | healer | water and cold | 75% | 100% | low |

100% is a Warden's pet of the Binder's level. A dedicated tank class's pet or a Warlord's
recruit is tougher than the Dao; the Dao's strength is pulling monsters onto itself.

## The rotation

- **One genie out at a time.** Summoning another sends the one out back to its vessel.
- **A genie sent back** keeps its hit points and regenerates while it's away. No cooldown.
- **A genie that dies goes on cooldown: 5 minutes**, each genie its own. While a genie is on
  cooldown its summoning spell fails: "The Ifrit has not yet re-formed."
- **Cooldowns run only while you're logged in**, as the Necromancer's clocks do.
- **Unbinding** a genie on purpose puts it on a shorter cooldown, 3 minutes: see
  [Unbinding](#unbinding).
- **`genies`** lists the four with their state: out, resting (with its hit points), on
  cooldown (with the time left), or not learned yet.

A Binder who loses the Dao, then the Ifrit, then the Marid in one fight has the Jinn left,
and then nothing for a few minutes.

## How a genie fights

A genie follows and fights as any pet does (pets pack: follow, attack what you attack,
attack what attacks you). Each round its attack is one of three kinds:

1. **Melee**, by default.
2. **A secondary attack**, in place of the melee: a 30% chance each round, one of its
   secondaries picked at random, never the same one twice in a row.
3. **A tertiary attack**, in place of the melee, the round after **the Binder casts a spell**
   at the genie's target. Which one depends on the genie and the spell. A tertiary attack
   takes the place of a secondary that round too.

## Each genie

The secondaries and tertiaries below are a first list to argue about.

### Jinn (control, level 1)

| Kind | Attack | Effect |
|---|---|---|
| Melee | buffets | air damage |
| Secondary | Gust | knocks the target down for a round |
| Secondary | Dust Devil | blinds the target: −10 accuracy for 3 rounds |
| Secondary | Static Lash | lightning damage |
| Secondary | Mirage | the target's next attack goes at nothing |
| Tertiary | Thunderclap | after a damage spell: lightning damage, and the target is stunned a round |

### Dao (tank, level 6)

| Kind | Attack | Effect |
|---|---|---|
| Melee | pummels | stone damage |
| Secondary | Bellow | every monster attacking the Binder or its party turns on the Dao |
| Secondary | Stone Fist | a heavy blow, 150% damage |
| Secondary | Stoneskin | +2 DR for 3 rounds |
| Secondary | Tremor | knocks the target down for a round |
| Tertiary | Bulwark | after any spell: a blow, and the target turns on the Dao |

On top of Bellow, a monster that hits the Binder while the Dao is out has a 25% chance of
turning on the Dao.

### Ifrit (rogue, level 12)

| Kind | Attack | Effect |
|---|---|---|
| Melee | claws | fire damage |
| Opener | Ambush | its first attack on a monster that isn't attacking it: a backstab, triple damage |
| Secondary | Immolate | burns the target: fire damage over 3 rounds |
| Secondary | Searing Strike | +15% crit for the blow |
| Secondary | Flame Lash | fire damage |
| Tertiary | Combust | after a damage spell: double fire damage, triple if the target is burning |

### Marid (healer, level 18)

| Kind | Attack | Effect |
|---|---|---|
| Melee | strikes | water damage |
| Secondary | Ice Spike | cold damage, 125% |
| Secondary | Drown | water damage over 3 rounds |
| Secondary | Healing Tide | heals the most hurt of the Binder and its party |
| Secondary | Riptide | knocks the target down for a round |
| Tertiary | Wellspring | after any spell: heals the Binder for half the spell's damage, and a water blow |

## Spells

Two kinds of attack, both direct and single-target:

- **Damage only.** The first, at level 1, comes with the Jinn.
- **Damage and a buff on the genie that's out.** The first at level 4. They alternate with
  the damage-only spells after that.

The buffs are of two kinds:

- **Elemental** (levels 4, 13, 20, 25 and on): every hit the genie lands does extra damage
  of the spell's element. It lasts 5 rounds; casting again refreshes it. One elemental buff
  at a time: a new one replaces the old.
- **Attack replacement** (levels 8, 30 and 47): the genie's melee becomes a new attack, and
  its tertiary attacks change, both depending on which genie is out.

A first level plan, the names and elements placeholders:

| Level | Spell | Kind | Buff |
|---|---|---|---|
| 1 | Smoke Dart | damage | |
| 4 | Ember Wisp | damage + buff | +fire damage |
| 6 | Summon Dao | summon | |
| 8 | Binding Word | damage + buff | attack replacement |
| 10 | Sand Lash | damage | |
| 11 | Unbind | room, effect | [unbinding](#unbinding) |
| 12 | Summon Ifrit | summon | |
| 13 | Rime Wisp | damage + buff | +cold damage |
| 15 | Rend the Vessel | room, damage | [unbinding](#unbinding) |
| 16 | Scour | damage | |
| 17 | Sunder the Bond | room, effect | [unbinding](#unbinding) |
| 18 | Summon Marid | summon | |
| 20 | Storm Wisp | damage + buff | +lightning damage |
| 22 | Searing Smoke | damage | |
| 23 | Shatter the Vessel | room, damage | [unbinding](#unbinding) |
| 25 | Stone Wisp | damage + buff | +stone damage |
| 27 | Cyclone | damage | |
| 30 | Binding Oath | damage + buff | attack replacement |
| 33 | ... | damage | |
| 35, 40 | ... | damage + buff | elemental |
| 38, 43 | ... | damage | |
| 47 | Binding Name | damage + buff | attack replacement |
| 50 | ... | damage | |

The damage-and-buff spells hit for about 75% of a damage-only spell of their level, since
the buff is part of what you pay for.

### Binding Word (level 8)

| Genie | Its melee becomes | Its tertiaries become |
|---|---|---|
| Jinn | Chain Lightning: lightning that also hits a second monster for half | Thunderclap stuns 2 rounds |
| Dao | Stone Fists: each hit has a 25% chance to turn the target on the Dao | Bulwark adds Stoneskin |
| Ifrit | Burning Claws: every hit burns | Combust spreads the burn to another monster |
| Marid | Tidal Strikes: every hit heals the Binder for 10% of it | Wellspring heals the party, not just the Binder |

It lasts 5 rounds, and goes when the genie is sent back or dies. Binding Oath (30) and
Binding Name (47) are to design.

## Unbinding

The Binder's room damage is blowing up the genie that's out: a controlled destruction.
Every unbinding spell hits **every monster in the room**, never the Binder, its party or
other players' pets, and works on whichever genie is out. What it does on top of the damage
depends on the spell and the genie.

- **The damage** is the genie's current hit points times the spell's multiplier, so a fresh
  genie hits hardest. The Ifrit's multiplier is the largest and the Dao's the smallest, to
  make up for their hit points.
- **The genie goes on cooldown for 3 minutes**, shorter than a death's 5: the Binder chose
  to spend it.
- **Two kinds alternate**, as the single-target spells do: **effect** unbindings, with a
  lower multiplier and an effect that depends on the genie, and **pure damage** unbindings,
  with a higher multiplier and nothing else.

| Level | Spell | Kind |
|---|---|---|
| 11 | Unbind | effect, tier 1 |
| 15 | Rend the Vessel | pure damage |
| 17 | Sunder the Bond | effect, tier 2 |
| 23 | Shatter the Vessel | pure damage |
| and on | ... | alternating |

**Tier 1 (level 11):**

| Genie | The effect on every monster hit |
|---|---|
| Jinn | knocked down for a round |
| Dao | stunned for a round |
| Ifrit | blinded: −10 accuracy for 3 rounds |
| Marid | more water damage, and every member of the Binder's party heals over 3 rounds |

**Tier 2 (level 17):**

| Genie | The effect on every monster hit |
|---|---|
| Jinn | poison gas: poison damage over 3 rounds |
| Dao | shredded: bleeding damage over 3 rounds |
| Ifrit | burning: fire damage over 3 rounds |
| Marid | frozen solid: stunned for a round, then slowed (fewer attacks) for 3 rounds |

## What it needs

Much of this the engine has: Lua can damage a monster by element, stun it, knock it down,
heal it, put a spell on it for a number of rounds, and turn it onto another monster
(`m:attack`), which is the Dao's taunt.

| Piece | Where | Notes |
|---|---|---|
| Genies that follow the owner's level, uncapped | pets pack | the weaker-pet bonus has a cap; genies need their own scaling |
| Pets that can't be named | pets pack | a pack flag; the Necromancer wants it too |
| A roster of four, with cooldowns | the Binder's pack | saved with the character; the clock stops when logged off |
| Choosing a pet's attack each round | engine hook | melee, a secondary or a tertiary in its place |
| A hook when the owner casts a spell | engine hook | sets off tertiary attacks |
| Extra elemental damage on a pet's hit | engine hook | the elemental buffs; the Necromancer's on-hit procs want it too |
| A monster blinded, or attacking nothing | engine hook | Dust Devil, Mirage |
| Healing the party from a pet | engine, maybe | Healing Tide, Wellspring |
| Backstab from a pet | engine hook | the Ifrit's Ambush |
| Room damage from a pet | engine hook | Unbinding; the Necromancer's Detonate wants it too |
| Damage over time and slowed monsters | engine hook | tier-2 unbindings; the Necromancer's breath traits want them too |
| Healing over time for a party | engine, maybe | the Marid's tier-1 unbinding |
| Four genie records | the Binder's pack | new monster records |

## Settings

Every number above goes in `pack.toml`: each genie's multipliers, attacks and chances, the
cooldowns, the secondary chance, the buffs' damage and length, the spells' levels, mana and
damage, and the unbinding multipliers and side effects.

## Questions

1. **The realm.** Mage-3, or a new Binding realm through the Necromancer's realm hook? Which
   stat feeds it?
2. **Hit points, combat, armour, weapons.** Mage-like here, with a little more hit points.
3. **Sending a genie back.** Free here, with no cooldown, so the Binder swaps freely between
   fights. Should swapping cost something (a short cooldown, or the mana to summon)?
4. **Summoning in combat.** An instant cast, as the Necromancer's is?
5. **The cooldown:** 5 minutes after a death here. Longer, shorter, or growing with level?
6. **The attack lists.** Are these the right kinds of secondary and tertiary attacks for
   each genie? Should the Jinn's control be stronger (longer stuns, monsters made to flee)?
7. **Elements.** The engine has fire, cold, poison, stone, water and lightning. Air is
   lightning here. Should the Marid be water, cold, or both?
8. **The level plan** after 27, and what Binding Oath and Binding Name do.
9. **Unbinding past 23.** More tiers of each kind, alternating; what do they do?
10. **Party kills and the Dao.** Should Bellow pull monsters off other party members, or
    only off the Binder?

## Decisions

1. **The class is the Smoke Binder** (2026-12-11), and its first genie is the Jinn.
2. **Four genies:** Jinn (control, level 1), Dao (tank, 6), Ifrit (rogue, 12), Marid
   (healer, 18). Roles aren't absolute.
3. **Genies can't be named**, and **they scale with the Binder's level** to 50.
4. **They're frail for their role.** The Dao holds attention better than it survives; the
   Ifrit is a glass cannon.
5. **A dead genie goes on cooldown**, so the rotation is the class.
6. **Melee, secondary and tertiary attacks**, the tertiary set off by the Binder's spells
   and taking the melee's place.
7. **Damage spells and damage-and-buff spells alternate**, from 1 and 4. Elemental buffs at
   4, 13, 20, 25 and on; attack replacements at 8, 30 and 47.
8. **Room damage comes from blowing up genies.** An unbinding puts the genie on a 3-minute
   cooldown, not 10: a controlled destruction. Its effects come from the spell: effect
   unbindings at 11 (knock down, stun, blind, damage and a party heal over time) and 17
   (poison gas, bleed, burn, freeze and slow), pure damage at 15 and 23, alternating.
