# The Djinn

Status: **stub** (2026-12-11). This holds the temporary-pet design that started in the
Necromancer's first draft, which now grows its pets instead (see
[necromancer.md](../../necromancer/design/necromancer.md)). Everything about the class itself
is still open: see [Questions](#questions).

- [What moved here](#what-moved-here)
- [Temporary pets](#temporary-pets)
- [Raised servants](#raised-servants)
- [Spending a servant](#spending-a-servant)
- [Questions](#questions)

## What moved here

These came from the first Necromancer draft and still need the Djinn's theme. The numbers
are the old placeholders.

| Was (Necromancer) | Idea | Here |
|---|---|---|
| Minor Animation | mark a monster; a weak servant rises when it dies, for 3 minutes | [Raised servants](#raised-servants) |
| Greater Animation | the same, with a stronger servant that scales and guards, for 10 minutes | [Raised servants](#raised-servants) |
| Frenzy | the pet attacks twice next round, for half its hit points | [Spending a servant](#spending-a-servant) |
| Detonate | the pet explodes, hitting the room for its current hit points | [Spending a servant](#spending-a-servant) |
| Temporary pets | lifetimes, warnings, auto-friendly, the logged-off clock, pet kinds | [Temporary pets](#temporary-pets) |

## Temporary pets

The pets pack has no temporary pets yet. The Djinn needs:

- **A lifetime.** A raised servant has a lifetime, saved with the pet. When it runs out,
  the pet is removed with its own message, not "Your pet ... has died."
- **Warnings for every timed pet:** at 80% of its lifetime "<pet> is starting to fade!",
  and at 90% "<pet> is fading!". (The Necromancer's wording was "fall apart"; the Djinn's
  should fit whatever it summons.)
- **Auto-friendly:** a raised servant is the Djinn's pet the moment it appears, and starts
  fighting beside it that round. It never attacks the Djinn or its party.
- **Logging off** with a temporary pet: the clock stops. The pet leaves with you and comes
  back with the time it had left.
- **Pets have a kind.** A new pet of a kind replaces the one of that kind you have. One pet
  at a time for now, but the pets pack should key pets by kind rather than assume exactly
  one. The Necromancer needs the same (its grown pets are a kind).

This belongs in the pets pack, as a hook any summoner can use.

## Raised servants

From the old Animation spells:

- **Mark, then raise.** A spell marks a living monster and does nothing else. When the
  marked monster dies, by anyone's hand, a servant appears in its place as the Djinn's
  pet. The mark lasts until the monster dies or leaves the room, or the caster does.
- **A weak servant** (the old small skeleton): 12 hit points, the giant rat's attacks and
  armour, lasts 3 minutes, doesn't scale.
- **A strong servant** (the old gestalt minion): lasts 10 minutes, scales with the
  caster's level, and its hit points are rolled when it appears:

  ```
  hp = 50% of the caster's maximum hit points
     + (casting stat - 50) / 5      -- at least 0
     + 1d(level)
  crit: 10% + 1% for each 10 of the casting stat over 50 → hp doubled
  ```

- **Guarding:** every 3 to 5 rounds, at random, the strong servant steps in front of the
  caster, and the monster that hit the caster hardest last round attacks the servant
  instead that round.

## Spending a servant

- **Frenzy:** the pet attacks twice next round, and loses half its current hit points
  when the spell lands (never fatal).
- **Detonate:** the pet dies in an explosion that hits every monster in the room for its
  current hit points. It doesn't hit the caster, its party or other players' pets. Tuned
  so a full-health strong servant roughly matches dancing blades at the same level.

These suit temporary pets: spending one costs little when it's about to expire anyway.

## Questions

1. **What is the Djinn?** A caster, a hybrid, a melee class? Which realm (Mage, a new one
   through the realm hook, or something of its own)? Weapons, armour, combat, experience?
2. **What does it summon?** Bound spirits, elementals, something else? That decides the
   servants' names, messages and the "fade" wording.
3. **Does it keep the mark-on-death mechanic**, or summon servants straight out of the
   air?
4. **Detonate stays with the Necromancer** (it spends a grown pet for room damage). Does
   the Djinn get its own version too, or only Frenzy?
