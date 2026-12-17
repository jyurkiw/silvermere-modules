# Pets

Status: **ready for review** (2026-12-02), every question answered. The `pets` pack: what a pet does once it's yours, however
you got it. Built on silvermere-lua's engine pieces (`design/pets.md` there). The Warden's
taming is in [warden.md](../../warden/design/warden.md); leashes and summoned pets come
later and use this pack too.

- [Summary](#summary)
- [Behaviour](#behaviour)
- [A pet's level](#a-pets-level)
- [The bonus for weaker pets](#the-bonus-for-weaker-pets)
- [Commands](#commands)
- [The character sheet](#the-character-sheet)
- [Losing a pet](#losing-a-pet)
- [Saving](#saving)
- [Settings](#settings)
- [Later](#later)
- [Decisions](#decisions)

## Summary

- A pet is **the actual monster**, with its stock stats and its own hit points. One pet at a
  time.
- It **follows you everywhere**, attacks **what you attack**, and otherwise attacks **what
  attacks you**.
- **It can die, for good.** No resurrection, no lives.
- **No inventory.** You can't give it anything or take anything from it.
- You can **name it**, look at its **character sheet**, and **pet, scratch and belly-rub**
  it.
- A pet **weaker than you gets a bonus** that scales with the gap, up to a cap. It doesn't
  level up.
- **You can't put it away.** You can only let it go, with `free`.
- **Other players can't attack it.**

## Behaviour

A pet has no will of its own. Each round, in this order:

1. **Follow.** It goes wherever you go: every exit you take, every teleport and map change
   that moves you. The rope-and-grapple pits in the Black House and the room spells of the
   poison swamp and the Silver River don't strand it or hurt it. Fish follow too: for now
   they "swim through the air".
2. **Attack what you attack.** When you attack a monster, your pet attacks it too.
3. **Attack what attacks you.** When nothing you're attacking is in the room, it attacks a
   monster that's attacking you.
4. **Defend itself.** A monster it attacks may fight back at it; that's how a pet gets hurt.

A monster your pet kills counts as your kill: you get the experience and the loot. The kill
is added to the pet's kill count.

## A pet's level

Stock monsters have no usable level, so the pack works one out from the monster's
**experience value**, which grows with how tough it is. A table in `pack.toml` turns
experience into a level:

| Experience at least | Level |
|---|---|
| 0 | 1 |
| 15 | 2 |
| 25 | 3 |
| 40 | 4 |
| 60 | 6 |
| 100 | 9 |
| 150 | 12 |
| 250 | 15 |
| 350 | 18 |
| 500 | 21 |
| 725 | 25 |
| 1000 | 28 |
| 1500 | 32 |

These starting values come from the stock world: the median experience of monsters at
each of the stock charm levels, smoothed. They're for the balance sim to tune. With them:
giant rat (9 experience) is level 1, carrion beast (17) level 2, dire wolf (350) level 18,
dragonfish (725) level 25.

## The bonus for weaker pets

A pet below its owner's level gets a bonus to its hit points, damage and accuracy. The
bonus grows with each level of difference, up to a cap. Past the cap, a stronger pet is the
only way up.

```toml
[bonus]
per_level_pct = 4    # hit points and damage, for each level the pet is below its owner
accuracy_per_level = 1
max_levels = 10      # the gap stops counting here: at most +40% and +10 accuracy
```

- The bonus is worked out when you get the pet, and **again whenever your level changes**
  while you have it.
- Hit points keep their proportion: a pet at half health stays at half health.
- A pet at your level or above gets no bonus. (Taming refuses those above you; a summoned
  pet might be stronger, which is fine.)

The numbers are placeholders for the balance sim.

## Commands

| Command | Does |
|---|---|
| `companion` | shows your pet's [character sheet](#the-character-sheet) |
| `name companion <name>` | names it. Letters only, up to `name_max` characters (7 by default), capitalised as typed. It can be renamed any time |
| `free` | lets it go: "Your pet Fang leaves you." It wanders off and disappears |
| `pet [name]`, `scratch [name]`, `bellyrub [name]` | social actions with your pet, with replies written for each kind of monster, and a line for the room |

Until it's named, a pet goes by its kind: "your giant rat".

`give` to your pet, and taking or stealing from it, are refused: "Fang has no use for
that."

## The character sheet

`companion` shows a sheet laid out like the player's own:

```
Name: Fang                     Kind: giant rat
Level: 1 (Devin's: 4)          Bonus: +12% hit points and damage, +3 accuracy
Hits: 14/14                    Armour: 2
Kills: 37                      Companion since: level 2
```

## Losing a pet

| What happens | The pet | You're told |
|---|---|---|
| It's killed | gone for good | "Your pet Fang has died." |
| You `free` it | wanders off and disappears | "Your pet Fang leaves you." |
| You get a new pet | the old one wanders off and disappears | "Your pet Fang leaves you." |
| You die | disappears | "Your pet Fang leaves you." |
| You log off | leaves with you, and comes back when you return | nothing |

A pet that leaves never turns back into a wild monster beside you.

## Saving

The pet is kept in a store at the `character` load level ([pack tables](../../pack_tables/design/pack_tables.md#load-levels)): its rows load when you enter the game and are saved when you
leave. The row holds the monster's number, its name, its current hit points, its kill
count, and the level you were when you got it. The bonus isn't saved; it's worked out
again from your level and the pet's.

## Settings

In `pack.toml`:

| Key | Default | Notes |
|---|---|---|
| `name_max` | 7 | the longest pet name. The pack check refuses more than 10 (a character's first name limit), so a name always fits the monster name lines |
| `[levels]` | the table above | experience to level |
| `[bonus]` | above | the bonus per level, and its cap |
| `[socials.<kind>]` | written per kind | the replies to `pet`, `scratch` and `bellyrub`, with a default for kinds not listed |

## Later

- **Leashes:** an item that brings a particular pet. Using it can't be undone; when the
  pet dies you need another leash.
- **Summoned pets**, for higher levels: summoned again after death. World-limited items
  with cooldowns, and others with charges.
- **Water creatures** that keep to water rooms, and the limited item that lets them swim
  through the air.
- **Players attacking pets.**

## Decisions

1. Pets are the actual monster, with their own hit points, and die for good.
2. One pet at a time. A new one makes the old one leave.
3. Follow; attack what you attack; attack what attacks you, in that order.
4. A pet's kill is its owner's kill, and counts on the pet's sheet.
5. No inventory, no levelling. A weaker pet gets a bonus that scales with the level gap, up
   to a cap, and is worked out again when its owner's level changes.
6. A pet's level comes from its experience value, through a table in `pack.toml`.
7. A pet that dies is gone. One that's freed, replaced or outlived wanders off and
   disappears.
8. Players can't attack pets for now.
9. Names are short: 7 characters by default, never more than 10.
10. `companion` shows the pet's character sheet; `name companion <name>` names it.
