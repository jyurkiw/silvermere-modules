# The Necromancer

Status: **second draft** (2026-12-11), with open [questions](#questions). This one summons a pet
that grows with its kills, decays when it rests or idles, and takes traits at milestones.
The numbers are placeholders for the balance sim.

The Necromancer is a pet class like the [Warden](../../warden/design/warden.md), but a
mage-like caster. Built on the [pets](../../pets/design/pets.md) pack: its pet is a pet like
any other, one at a time, and it dies as often as any other.

- [Summary](#summary)
- [The class](#the-class)
- [Undead and the living](#undead-and-the-living)
- [The pets](#the-pets)
- [Growth](#growth)
- [Decay](#decay)
- [Traits](#traits)
- [Spells](#spells)
- [Messages](#messages)
- [Temporary pets](#temporary-pets)
- [What it needs](#what-it-needs)
- [Settings](#settings)
- [Questions](#questions)
- [Decisions](#decisions)
- [Later](#later)

## Summary

- **A caster with Necromancy-3**, a new magic realm added through an engine hook.
- **It summons its pet**, from eight base kinds, Skeleton to Zombie Dragon, each a spell
  learned at a higher level.
- **A new pet is a little weak**: weaker than another class's pet at its level, not
  useless. The first kills are harder work.
- **The pet grows with the Necromancer's experience** through four stages: **New**, **Established**,
  **Reinforced** and **Girded**.
- **It decays.** Regenerating hit points costs it growth, and so does time, faster when
  the Necromancer is idle. Left long enough, it falls back to New without dying.
- **At milestones the Necromancer gives it traits** with expensive, powerful spells: a
  **major** trait makes it Reinforced, a **minor** trait Girded. Eight base pets and ten
  traits (so far) make many different pets.
- **When it dies, it's gone.** The next one starts at New.
- **Control Undead adds a second, temporary pet**: an undead monster for a few minutes.
- **Detonate spends the grown pet** for room-wide damage that grows with it.

## The class

Like the Mage, apart from the realm:

| | Necromancer | (Mage, for comparison) |
|---|---|---|
| Hit points | base 3, +3 random a level | 3, 3 |
| Combat | 1 (3 in the class record, which counts 2 higher) | 1 |
| Magic | **Necromancy-3** | Mage-3 |
| Weapons | the Mage's | |
| Armour | the Mage's (robes) | |
| Experience | 140%, the Warden's, to check against the Mage's record | |

## Undead and the living

**Undead** means what Turn Undead uses: the monster record's `undead` field is non-zero.
The stock world has 107 monsters with `undead = 1` and 8 with `undead = 255`. The attack
spells' multipliers and Control Undead use it.

## The pets

Each base pet is a summoning spell and a new monster record defined by the pack (not
stock). Its stats are set for its summon level: a monster the pets pack would call that
level. The pets pack's bonus for weaker pets applies as the Necromancer outgrows it, up to
its cap (10 levels), so each base pet is good for about ten levels past its summon level and
the next one takes over before then.

| Summon level | Base pet | Notes |
|---|---|---|
| 1 | Skeleton | the weakest |
| 7 | Zombie | |
| 15 | Ghoul | |
| 21 | Wight | |
| 27 | Darkenbeast | a four-legged amalgamation of rotting, dead flesh |
| 34 | Flesh Golem | |
| 43 | Strigoi | |
| 50 | Zombie Dragon | |

**Stages** scale the pet's hit points and damage. The first two come from growth; the last
two from traits, which growth only lets you cast:

| Stage | The pet | Power |
|---|---|---|
| New | under 3 growth | 80% |
| Established | 3 growth or more | 100% |
| Reinforced | has its major trait (castable from 8 growth) | 100% + the major trait |
| Girded | has its minor trait too (castable from 15 growth) | 100% + both traits |

A New pet at 80% is weaker than a Warden's pet of its level (100%), and the gap closes
after about three good kills. Reinforced and Girded are stronger only through their traits.

**The Necromancer can't name its pets.** The pet's name shows its stage and traits on `look` and its character sheet: "a girded
zombie with weeping claws and a thick hide".

## Growth

**Growth** is the pet's measure of how far along it is, counted in "at-level kills".

- **Any kill that gives the Necromancer experience grows the pet**, whoever made it: the
  Necromancer, the pet or the party.
- **The growth is the experience the Necromancer got, against an at-level kill:**
  `min(experience gained / at-level experience, 1.5)`. The at-level experience is the pets
  pack's level table read the other way: the experience of a monster at the Necromancer's
  level. An at-level kill is worth 1, a tougher one up to 1.5, a weak one little, and one
  that gives no experience nothing. A party kill counts only the Necromancer's share.
- **Reaching 3 growth** makes the pet Established, with a message. Reaching 8 and 15 makes
  it able to take its major and minor traits, with a message saying so.

## Decay

Three things take growth away:

| Cause | Loss | Notes |
|---|---|---|
| Regenerating | 0.5 for each 10% of the pet's maximum hit points regenerated | resting or natural regeneration |
| Time | 1 every 5 minutes | always, in or out of combat |
| Idleness | 1 a minute, in place of the above | when the Necromancer hasn't fought for 10 minutes |

- **Falling below a threshold drops what it allowed**, with a message: below 15 growth the
  minor trait goes (Girded to Reinforced); below 8 the major one goes too (to Established);
  below 3 the pet is New.
- **An idle Girded pet** (15 growth) is back to New in about 25 minutes: 10 minutes before
  idleness starts, then 15 more.
- **Logging off** stops the clock, as it does for the pet's hit points.

**Mana for growth, and growth for damage.** Resting a hurt pet trades growth for hit
points; Reconstitute heals it without costing growth, so mana buys growth back. Detonate
goes the other way: it spends the pet, and all its growth, for the Necromancer's only
room-wide damage until the breath traits.

## Traits

A trait spell targets the Necromancer's pet. There's one spell per trait, and what it gives
depends on what the pet already has:

| The pet has | The spell gives |
|---|---|
| under 8 growth | nothing: refused |
| no trait, 8 growth or more | the trait's **major** form: the pet is Reinforced |
| a major trait, under 15 growth | nothing: refused |
| a major trait, 15 growth or more, no minor | the trait's **minor** form: the pet is Girded |
| a major and a minor trait | the trait's minor form, **replacing** the old minor trait |

- **A major trait can't be replaced** while the pet keeps its stage. It goes only when the
  pet dies or decays below Reinforced.
- **Traits in the same group exclude each other.** A pet with major Weeping Claws can't
  take Hardened Claws as its minor trait. (A spell refused costs no mana.)
- **The spells are expensive**: about a third of the Necromancer's mana at the level it
  learns them.

There are four groups: **claw**, **hide**, **body** and **breath**. The list isn't
complete; more traits can join any group.

| Trait | Group | Major | Minor |
|---|---|---|---|
| Hardened Claws | claw | +3 damage, +1 for each 5 levels of the Necromancer | half that |
| Weeping Claws | claw | 25% of hits poison: level/2 damage a round for 3 rounds | 15% |
| Consume | claw | 10% of rounds, one attack for double damage that heals it as much; 20% below half health | 5%, 10% below half |
| Spiked Hide | hide | attackers take 25% of the damage they deal | 10% |
| Thick Hide | hide | +10 AC, +2 DR | +5 AC, +1 DR |
| Trollhide | hide | regenerates 5% of its maximum hit points a round, in combat too | 2% |
| Alacritous Form | body | one extra attack a round, +5% crit | a 25% chance of an extra attack, +3% crit |
| Fire Breath | breath | 10% of rounds, fire at **every monster in the room** for 1.5 × level | 5% |
| Acid Breath | breath | 10% of rounds, acid on one monster: level damage a round for 3 rounds | 5% |
| Frost Breath | breath | 10% of rounds, frost on one monster for 2 × level, and it's **slowed**: it attacks only every other round for 3 rounds | 5% |

Trollhide's regeneration doesn't cost growth: it's the trait's whole point.

## Spells

The attack spells carry over from the first draft. Three letters of the name are the short
form, as stock spells do.

| Level | Spell | Short | Mana | Kind |
|---|---|---|---|---|
| 1 | Spirit Sap | `ssap` | 1 | attack, half damage to the undead, heals the caster 1–3 |
| 1 | Raise Skeleton | `rske` | 5 | summons a Skeleton |
| 4 | Animus Whip | `anwh` | 3 | attack, 8–14 +1/level to 11, 125% to the undead |
| 5 | Control Undead | `ctrl` | 6 | an undead monster becomes a second, temporary pet |
| 5 | Hardened Claws | `hcla` | 10 | trait |
| 7 | Raise Zombie | `rzom` | 10 | summons a Zombie |
| 8 | Necrotic Bane | `nbane` | 5 | half a lightning bolt, then 75% of the hit for 2 rounds, 125% to the undead |
| 9 | Thick Hide | `thid` | 14 | trait |
| 11 | Detonate | `deto` | 30 | the pet explodes, hitting every monster in the room: see [Detonate](#detonate) |
| 12 | Reconstitute | `reco` | 3 | heals the pet 15–30, +2 a level, without costing growth |
| 13 | Weeping Claws | `wcla` | 18 | trait |
| 15 | Raise Ghoul | `rgho` | 20 | summons a Ghoul |
| 17 | Spiked Hide | `shid` | 22 | trait |
| 21 | Raise Wight | `rwig` | 25 | summons a Wight |
| 23 | Trollhide | `trol` | 28 | trait |
| 27 | Raise Darkenbeast | `rdar` | 30 | summons a Darkenbeast |
| 29 | Consume | `cons` | 34 | trait |
| 31 | Frost Breath | `frbr` | 36 | trait |
| 34 | Raise Flesh Golem | `rfle` | 35 | summons a Flesh Golem |
| 37 | Alacritous Form | `alac` | 42 | trait |
| 39 | Acid Breath | `acbr` | 46 | trait |
| 43 | Raise Strigoi | `rstr` | 45 | summons a Strigoi |
| 45 | Fire Breath | `fibr` | 50 | trait |
| 50 | Raise Zombie Dragon | `rzdr` | 55 | summons a Zombie Dragon |

The trait levels are placeholders: see [Questions](#questions).

**Summoning** is an instant cast, like the healing spells, and works in combat. It
replaces the grown pet you have, whatever its stage, and the new one starts at New.

### Control Undead

*Level 5, 6 mana.* The Necromancer's one temporary pet, and the only way it has two pets at
once.

- Cast on an **undead** monster that isn't a boss. It becomes a **second pet**, beside the
  grown one, as a Warden's `tame` would make it. A new one replaces the old controlled
  undead, never the grown pet.
- **It's temporary:** it lasts 5 minutes, with the warnings at 80% and 90% of that ("<pet>
  is starting to slip your control!", "<pet> is slipping your control!"), then it collapses.
  See [Temporary pets](#temporary-pets).
- **It doesn't grow, take traits or scale**, and it isn't Detonate's or Reconstitute's
  target: those spells only touch the grown pet.
- **Bosses** are monsters worth more than `boss_exp` experience (a setting), and anything
  on the `boss_exclude` list in `pack.toml`.
- The odds are the Warden's: only monsters at or below the Necromancer's level (the pets
  pack's level from experience), 50% plus 5% for each level below, up to 90%. A failure
  angers the monster.

### Detonate

*Level 11, 30 mana (about half a level-11 Necromancer's), learned once.* It kills the grown pet in an explosion that hits
**every monster in the room** for the same damage, and doesn't hit the Necromancer, its
party or other players' pets. The pet and its growth are gone, so the next starts at New.

**It scales with the base pet and the stage:**

```
damage = the pet's current hit points × the stage's multiplier
```

| Stage | Multiplier |
|---|---|
| New | 1 |
| Established | 1.25 |
| Reinforced | 1.5 |
| Girded | 1.75 |

The base pet counts through its hit points: a Wight has far more than a Skeleton. A hurt
pet does less, so Detonate is best on a fresh, grown pet, which makes it a real sacrifice.

**Room damage is meant to be very expensive** for a Necromancer: the mana, and the pet and
its growth. The cheap way to hit a room is a breath trait.

**Traits change it**, major or minor:

| Trait | Detonate |
|---|---|
| Fire Breath | the damage is **fire**: resist fire cuts it |
| Acid Breath | the damage is **acid**, and survivors take the acid's damage over time |
| Frost Breath | the damage is **cold**: resist cold cuts it; survivors are slowed |
| Trollhide | survivors are **poisoned**; and a major Trollhide gives the pet a 25% chance to **get back up** at 10% of its hit points, keeping its growth and traits; it needs healing at once |

Other traits may join this table later.

The engine already deals elemental damage to monsters: a script names the element, and the
monster's resistance cuts it (`damage_monster`, with fire, cold, poison, stone, water and
lightning). Fire and cold need nothing new.

## Messages

| When | The Necromancer sees | The room sees |
|---|---|---|
| A pet rises | "A skeleton claws its way out of the ground to serve you!" | "A skeleton claws its way out of the ground!" |
| Stage up | "<pet> grows stronger: it is now established!" | "<pet> grows stronger!" |
| Stage down | "<pet> withers: it is now new." | |
| A trait lost | "<pet>'s weeping claws wither away." | |
| A trait gained | "<pet>'s claws split and begin to weep!" | the same |
| A minor trait replaced | "<pet>'s hide softens as its claws harden." | the same |
| Refused | "<pet> isn't strong enough to take that." | |

## Temporary pets

The pets pack has no temporary pets yet. Control Undead needs:

- **A lifetime**, saved with the pet. When it runs out, the pet is removed with its own
  message, not "Your pet ... has died."
- **Warnings** at 80% and 90% of the lifetime.
- **Auto-friendly:** the pet is the Necromancer's the moment the spell lands, and fights
  beside it that round. It never attacks the Necromancer or its party.
- **Logging off** stops the clock. The pet leaves with you and comes back with the time it
  had left.
- **Pets have a kind**, so a controlled undead and the grown pet can be out together, and a
  new one replaces only the one of its kind.

This belongs in the pets pack, as a hook any later class can use.

## What it needs

| Piece | Where | Notes |
|---|---|---|
| A Necromancy realm | engine hook | a pack defines a realm: name, mana stat, levels |
| Pet kinds, two at once | pets pack | the grown pet and a controlled undead side by side |
| Temporary pets | pets pack | Control Undead: see [Temporary pets](#temporary-pets) |
| Pets that can't be named | pets pack | a pack flag; the Smoke Binder wants it too |
| Acid damage | engine, maybe | the only breath element the engine lacks: see Questions |
| Pet state from other packs | pets pack | growth and traits saved with the pet row |
| Stage power | pets pack | a multiplier beside the weaker-pet bonus, through `set_bonus` |
| An experience hook | engine hook | growth from each kill's experience for the Necromancer |
| A regeneration hook | engine hook | how much the pet regenerated, to charge growth |
| A pet clock | pets pack | decay over time and when idle, stopped while logged off |
| On-hit procs | engine hook | Weeping Claws' poison, Frost Breath's slow |
| Damage over time on a monster | engine hook | Weeping Claws, Acid Breath (Necrotic Bane needs it too) |
| Slowed monsters | engine hook | Frost Breath: a monster that attacks only every other round |
| On-struck | engine hook | Spiked Hide |
| Extra attacks and crit | engine hook | Alacritous Form |
| A special attack in place of a round | engine hook | Consume and the breaths |
| Room damage from a pet | engine hook | Fire Breath, Detonate |
| Per-round regeneration | pets pack | Trollhide, through the round hook |
| Flat damage, AC and DR | `set_bonus` | Hardened Claws, Thick Hide, if `set_bonus` covers them |
| Eight base pets | the necromancer pack | new monster records |

## Settings

Every number above goes in `pack.toml`: the stage thresholds and power, the growth cap,
the decay rates and idle time, each trait's major and minor values and groups,
the spells' levels and mana, and the base pets.

## Questions

1. **Acid.** The engine's elements are fire, cold, poison, stone, water and lightning; it
   has no acid. Acid Breath and its Detonate could deal unresisted damage, count as poison
   (so poison-immune monsters shrug it off), or wait for a new acid element in the engine.

## Decisions

From the first draft, still standing:

1. **Necromancy is a new realm, through an engine hook** (2026-12-08). Its mana comes from
   Intelligence, like the Mage's.
2. **The experience cost is 140%**, the Warden's, for now.

From this draft (2026-12-11):

3. **Temporary pets are Control Undead's** (the Djinn stub became the Smoke Binder, whose genies aren't temporary).
4. **Necromancer pets grow, decay and take traits**: stages New, Established, Reinforced
   and Girded; a major trait, then a minor one; the minor can be swapped, the major can't.
5. **A dead pet is gone**, and the next starts at New. It dies as often as any other pet.
6. **Eight base pets**, Skeleton to Zombie Dragon.
7. **Reinforced and Girded come from the traits**, not growth: growth lets you cast them.
8. **Growth comes from experience:** any kill that gives the Necromancer experience, in
   proportion to how much.
9. **Reconstitute doesn't cost growth:** mana buys growth back, and Detonate spends growth
   for damage. Detonate stays with the Necromancer.
10. **Four trait groups: claw, hide, body and breath.** Consume is a claw trait. Each breath
    works differently: fire hits the room, acid is damage over time, frost is one target
    and slows it.
11. **Trollhide is a hide trait.**
12. **The trait levels stand** for now.
13. **Control Undead stays, as a temporary second pet** beside the grown one.
14. **No pairs are barred across groups** for now.
15. **Summoning is an instant cast** and works in combat.
16. **Detonate is learned once and scales** with the base pet and the stage; the breath
    traits and Trollhide change it.
17. **Elemental damage uses the engine's elements**, which the resist fire and resist cold
    spells already cut.
18. **A pet that gets back up keeps everything** but its hit points: it's at 10% and needs
    healing at once. Detonate's mana is the price: a Necromancer's room damage is very
    expensive without a breath trait.
19. **Control Undead lasts 5 minutes.**

## Later

- What the Necromancer does with undead the party fights (Turn Undead, or something of its
  own).
- More traits, and traits only some base pets can take.
- Help topic and level titles.
- **Set aside from the first draft** (the Djinn stub held them, and the Smoke Binder doesn't
  use them): marking a monster so a servant rises when it dies, a strong servant that guards
  its caster, and Frenzy (the pet attacks twice for half its hit points).
