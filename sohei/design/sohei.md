# The Warrior Mystic (Sohei)

Status: **rough design** (2026-12-08). Nothing built. The class's numbers are placeholders for
the balance sim; the mace numbers were set against the stock two-handed blunt weapons and the
Blue Tower's (below). More forms come after testing and brainstorming. A cousin of the Mystic
and the Ninja: it builds and spends Kai as the Mystic does and crits as the Ninja does, but it
wears scale, swings a two-handed staff or club, and has no stealth. Its sister class is the
[Sword Saint (Kensei)](../../kensei/design/kensei.md), which shares its Kai and engine hooks.

- [Summary](#summary)
- [The class](#the-class)
- [Level titles](#level-titles)
- [Kai and forms](#kai-and-forms)
- [Way of the Bull](#way-of-the-bull)
- [Weapons and armour](#weapons-and-armour)
- [The stock weapons it measures against](#the-stock-weapons-it-measures-against)
- [The Jade Ring Armoury, above Colin's](#the-jade-ring-armoury-above-colins)
- [The Traveling Wagon](#the-traveling-wagon)
- [Engine hooks needed](#engine-hooks-needed)
- [Questions](#questions)
- [Decisions](#decisions)

## Summary

- **Fighting 4, scalemail, high-crit melee:** the Ninja's bonus crit (Critical 10), and
  nothing else: **no stealth, no dodge, no martial arts**.
- **The feel:** playing one should feel like playing a Ninja in armour, with Kai powers. Its
  damage is in its crits, and its scale stands in for the Ninja's dodge and stealth.
- **Two-handed blunt weapons only.**
- **Kai**, built and spent as the Mystic's is, powers its forms. They stay "powers" (only the
  Kensei renames them).
- **First form, Way of the Bull** (level 2): 3 minutes of +2 maximum damage (rising to +5 at
  level 20), and **lucky crits**: on a critical hit the damage is rolled twice and the higher
  roll taken.
- **New maces:** five in a shop above Colin's Maces (1/354), with an ancient-Chinese feel; and
  higher-level staves and hammers in a Traveling Wagon north of 1/2326, near the Blue Tower,
  on a par with the Tower's weapons.

## The class

Beside the stock classes it borrows from (from the class records; `combat` is fighting + 2):

| Class | HP/level | Exp | Magic | Fighting (`combat`) | Crit | Stealth | Weapons | Armour |
|---|---|---|---|---|---|---|---|---|
| Warrior | 6-10 | 100% | none | 4 (6) | - | no | All | Platemail |
| Ninja | 4-8 | 185% | none | 3 (5) | Critical 10 | yes | All | Padded |
| Mystic | 4-8 | 250% | Kai-1 | 3 (5) | Critical 10 | yes | Limited | Robes |
| **Sohei** | **7-11** | **180%** | **Kai-1** | **4 (6)** | **Critical 10** | **no** | **2-H blunt** | **Scalemail** |

The class record:

| Field | Value | Note |
|---|---|---|
| `name` | `Sohei` | the help topic can call it the Warrior Mystic |
| `number` | 19 | after the Kensei's 18; 16, 17 and 21 are taken |
| `magery` / `magelvl` | `Kai` / `1` | as the Mystic's |
| `weapon` | `All` | narrowed to two-handed blunt by `can_use` |
| `armour` | `Scalemail` | |
| `combat` | `6` | fighting 4 |
| `basehp` / `hplevel` | `7` / `4` | 7-11 HP a level: one more at each end than the Warrior's 6-10 (a level's gain is `basehp` plus 0 to `hplevel`) |
| `exp` | `80` | 180%; placeholder for the sim |
| abilities | `Critical` 10, `Bash` | the Ninja's crit, and only that. No `ClassStealth`, no `Dodge`, no martial arts (`Punch`, `Kick`, `Jumpkick`: in the engine those only give unarmed moves, and don't touch crit or dodge) |

Help topic, in our own words:

> Sohei are the warrior monks of the mountain temples, sworn to guard their gates with staff
> and club. They wear heavy scale beneath their robes and fight with great two-handed weapons,
> and through meditation they gather Kai and spend it on the Ways of their order. A Sohei's
> blows are few but terrible.
>
> HP/Level: 7-11  Magic: Kai  Combat: Good  Weapons: Two-handed blunt  Armour: Scale
> Abilities: Kai powers, critical hits.

### Level titles

Sixteen ranks in the stock level bands, in a new text block after the Kensei's.

| Levels | Title | Levels | Title |
|---|---|---|---|
| 1 | Acolyte | 35-39 | Iron Monk |
| 2-4 | Temple Guard | 40-44 | Temple Champion |
| 5-9 | Gate Warden | 45-49 | Abbot's Fist |
| 10-14 | Iron Novice | 50-54 | Warden of the Gate |
| 15-19 | Warrior Monk | 55-59 | Mountain Abbot |
| 20-24 | Staff Brother | 60-64 | Iron Abbot |
| 25-29 | Temple Defender | 65-69 | Grand Sohei |
| 30-34 | Mountain Guard | 70-110 | Warrior Saint |

## Kai and forms

As the Kensei's ([Kai and jutsu](../../kensei/design/kensei.md#kai-and-jutsu)): Kai is the
Mystic's resource, called Kai on screen; forms are magery-Kai spells the pack defines, invoked with `INVOKE` and paid in Kai; the
list is `powers`. **Sohei learn only Sohei forms, and Mystics and Kensei never learn them**,
which needs the same `learns_power` hook. The first form comes at level 2.

## Way of the Bull

The Sohei calls up the bull's strength: its blows land harder, and its crits find the worst
of the wound.

| Field | Value |
|---|---|
| name / short | `way of the bull` / `bull` (no stock spell uses either) |
| level | 2 |
| cost | 1 Kai (placeholder; the level-2 Mystic power, Way of the Swan, costs 1, and the pool is small at level 2) |
| target | self |
| lasts | 3 minutes |
| built like | Way of the Tiger (stock spell 38), whose effect is the `Damage` ability: an addition to the fighter's blows |

What it does:

1. **+2 maximum damage, scaling to +5 at level 20.** The `Damage` ability's value is set
   through the spell's own scaling fields: +2 at level 2, +1 every 6 levels after (+3 at 8,
   +4 at 14, +5 at 20), capped at level 20. Way of the Tiger does the same with +1 every 10
   levels to a cap of 30, so no Lua is needed for this part; check the stock scaling formula
   when it's built.
2. **Lucky crits.** While it lasts, when one of the Sohei's blows is a critical hit, the
   damage is rolled twice and the higher roll taken. This needs an
   [engine hook](#engine-hooks-needed): the crit's damage is rolled inside the combat rules,
   where the `blow` hook only sees the result.
3. **Duration:** 3 minutes, set in the spell's duration units (Way of the Tiger's is 60);
   confirm the tick length when it's built.

Messages (placeholders):

| When | Line |
|---|---|
| invoked | "You lower your head and call upon the strength of the bull!" Room: "Devin lowers their head, breathing like a charging bull." |
| a lucky crit | the stock critical line, unchanged (the reroll is silent) |
| it wears off | "The strength of the bull leaves you." |

## Weapons and armour

Through `can_use`:

- **Weapons** (`how == 'wield'`): weapon type `TwoHandBlunt` only. Refused: "Sohei fight
  with two-handed staves and clubs." The free quarterstaff in the Newhaven Weapon Shop (1/2141)
  is two-handed blunt, so a new Sohei starts armed. Class-limited stock staves stay limited
  (the Mystic's Kai battle-staff, the Mage and Priest staves).
- **Armour:** scalemail and anything lighter, from level 1 (the class record does it; no hook
  needed).
- **No shield:** a two-handed weapon leaves no hand free. If the stock rules let a shield be
  worn beside a two-hander, refuse `OffHand` items for Sohei in `can_use`, as the War Mage's
  `NoOffHand` does.

## The stock weapons it measures against

DPE is damage per 1000 energy: the average blow times 1000 over the speed, ignoring level,
agility and crits, as the Armsman's weapons were measured. Levels are each item's Min. Level
ability. Prices are base costs in gold; Jorah's shops sell at 275% markup, Colin's at 100%.

**Colin's Maces (1/354), the two-handers, and the Newhaven staff:**

| Weapon | Damage | Speed | Str | Acc | Level | DPE | Price |
|---|---|---|---|---|---|---|---|
| quarterstaff | 2-12 | 1200 | 30 | 0 | - | 5.83 | free |
| iron-capped staff | 2-11 | 1300 | 35 | 0 | - | 5.00 | 4 silver (Mystics only) |
| flail | 5-20 | 2000 | 70 | -1 | - | 6.25 | 8 gold |
| battle-hammer | 6-22 | 2250 | 80 | -2 | - | 6.22 | 9 gold |
| maul | 8-25 | 2600 | 90 | -5 | - | 6.35 | 10 gold |
| great bronzewood club (not in a shop) | 6-23 | 2200 | 80 | 0 | 10 | 6.59 | 1000 gold |

**The Blue Tower's two-handers** (Jorah's 2H, 1/3305, and the blunt ones in Jorah's 1h Blunt,
1/2329):

| Weapon | Type | Damage | Speed | Str | Acc | Level | DPE | Other | Price |
|---|---|---|---|---|---|---|---|---|---|
| black steel halberd | 2-H sharp | 4-26 | 2325 | 80 | -5 | 10 | 6.45 | Quality 1 | 1000 gold |
| massive wooden club | 2-H blunt | 10-30 | 3000 | 100 | -5 | 15 | 6.67 | | 10 gold |
| two-headed pike | 2-H sharp | 8-30 | 3000 | 90 | 0 | 15 | 6.33 | Quality 2 | 700 gold |
| bladed staff | 2-H sharp | 6-23 | 1900 | 65 | 0 | 15 | 7.63 | Quality 1 | 700 gold |
| three-headed flail | 2-H blunt | 9-23 | 1900 | 75 | 0 | 15 | 8.42 | Quality 2 | 200 gold |
| dwarven-craft hammer | 2-H blunt | 8-30 | 2350 | 85 | -10 | 20 | 8.09 | Magical 2, Quality 2 | 2000 gold |
| etched adamant greatsword | 2-H sharp | 10-34 | 2400 | 90 | 2 | 20 | 9.17 | Hits magical 2 | 5500 gold |
| dragontooth trident | 2-H sharp | 15-45 | 3500 | 80 | 3 | 30 | 8.57 | Magical 3, Critical +3 | 100 platinum |
| wicked bone scythe | 2-H sharp | 20-65 | 4400 | 90 | 0 | 40 | 9.66 | Magical 4 | 50 platinum |

So the shop above Colin's sits just above Colin's own two-handers (6.2-6.35) and below the
level-10 bronzewood club (6.59); the Wagon steps from level 10 to 30, keeping pace with the
Tower: about 7.4 at 10, 8.4-8.6 at 15-18, 9.2 at 20, 9.4 at 30.

## The Jade Ring Armoury, above Colin's

**Colin's Maces** is 1/354, shop 18 (Blunt Weapons); its one exit is east, to 1/222. The new
room is **up** from 1/354, with an exit down back to it. 1/354 gains an up exit; its east exit
stays.

```
[new: The Jade Ring Armoury]
          |  (up / down)
[1/354 Colin's Maces] -- [1/222]
```

| Field | Value |
|---|---|
| map / room | 1 / new (the next free room number) |
| name | Colin's Maces, Upper Floor |
| room type | Shop |
| exits | down to 1/354 |
| shop | new: **The Jade Ring Armoury**, a weapon shop at 100% markup selling the five weapons below |

Description (fresh):

> A steep wooden stair opens into a long room under the eaves, hung with red paper lanterns
> that cast a warm, smoky light. Two pillars lacquered a deep crimson hold up the roof beam,
> and between them a bronze incense burner shaped like a crouching lion sends up a thin grey
> thread of smoke. Along the walls, racks of dark wood hold iron-shod staves, chained rods
> and studded clubs, and a silk banner painted with flowing black characters hangs above the
> counter. An old merchant in a quilted blue coat sits behind it, working the beads of a
> counting frame. The stair leads back down to Colin's shop.

The weapons (all two-handed blunt, no class list, no level, no backstab):

| Weapon (game name) | Damage | Speed | Str | Acc | Wt | Price | DPE | Built from |
|---|---|---|---|---|---|---|---|---|
| wolf-teeth club (langyabang) | 6-21 | 2100 | 70 | -1 | 220 | 15 gold | 6.43 | flail |
| metal staff (tiebang) | 8-26 | 2600 | 85 | -3 | 280 | 25 gold | 6.54 | maul |
| three-piece staff (sanjiegun) | 3-14 | 1350 | 40 | 2 | 120 | 20 gold | 6.30 | quarterstaff |
| meteor hammer | 5-18 | 1800 | 55 | 3 | 120 | 30 gold | 6.39 | flail |
| three-ringed staff (xizhang) | 4-15 | 1500 | 45 | 3 | 130 | 40 gold | 6.33 | quarterstaff |

Notes:

- **Names are in English**, in plain ASCII like the stock items, since a telnet client may
  not show accented letters. The Chinese names (langyabang, tiebang, sanjiegun, xizhang,
  liuxing chui) appear only in the look text, without tone marks. The metal staff was a
  tetsubo, a Japanese name; it is the Chinese tiebang now, as the shop is Chinese-coded.
- **The meteor hammer** first came out at 5-19 (DPE 6.67), which beat the level-10 great
  bronzewood club at 30 gold and no level; cut to 5-18.
- **The three-ringed staff** starts the ringed-staff line the Wagon carries on (4, 6, 9 and 12
  rings).

Look text (fresh, ours):

| Weapon | Description |
|---|---|
| wolf-teeth club | A long, heavy club whose head swells into a thick barrel of hardwood, studded all over with iron spikes like a wolf's teeth. Its old name, langyabang, is burned into the haft. |
| metal staff | A long, six-sided staff of solid iron, thickening toward the striking end and set with rows of rounded iron studs. It is heavy enough to break a shield, or the arm beneath it. The merchant calls it a tiebang, an iron rod. |
| three-piece staff | Three short rods of hard red wood joined end to end by iron rings and links of chain. In skilled hands the sanjiegun whirls, folds and strikes from angles no simple staff can reach. |
| meteor hammer | A pair of iron weights, each the size of a fist, joined by a long braided cord. Swung in wide circles, they strike with the force of a falling star, which is what its old name, liuxing chui, means. |
| three-ringed staff | A tall monk's staff of black wood, its head a loop of bronze from which three iron rings hang, chiming softly with each step. The xizhang was meant to warn small creatures of a monk's coming; its weight serves well enough for larger ones. |

## The Traveling Wagon

**1/2326** is Darkwood Forest, Small Clearing; its exits are west (1/2327) and northeast
(1/1404), on the way to the Blue Tower. The new room is **north of 1/2326**, with an exit
south back to it. 1/2326 gains a north exit.

```
             [new: Darkwood Forest, Traveling Wagon]
                          |
[1/2327] -- [1/2326 Darkwood Forest, Small Clearing]
                                                     \
                                                      [1/1404]
```

| Field | Value |
|---|---|
| map / room | 1 / new (the next free room number) |
| name | Darkwood Forest, Traveling Wagon |
| room type | Shop |
| exits | south to 1/2326 |
| shop | new: **The Traveling Wagon**, a weapon shop at 275% markup, the Blue Tower's |

Description (fresh):

> A brightly painted wagon stands at the edge of the trees here, its tall red wheels sunk in
> the soft earth and its shafts propped on a log while two shaggy ponies graze nearby. Bells
> and strings of brass coins hang from its eaves, and its side has been let down on chains to
> make a counter. Behind it, rack upon rack of staves, hammers and clubs gleam in the dim
> forest light, many hung with rings of iron and bronze. A weathered merchant with a long
> braid and a wide straw hat leans on the counter, smoking a slender pipe. The clearing lies
> back to the south.

The weapons (all two-handed blunt, no class list, no backstab):

| Weapon (game name) | Level | Damage | Speed | Str | Acc | Other | Price | DPE | Tower peer (DPE) |
|---|---|---|---|---|---|---|---|---|---|
| four-ringed staff | 10 | 5-18 | 1550 | 50 | 4 | Quality 1 | 600 gold | 7.42 | halberd, L10 (6.45) |
| iron-fanged wolf-teeth club | 12 | 8-26 | 2200 | 75 | 0 | Quality 1 | 800 gold | 7.73 | bladed staff, L15 (7.63) |
| six-ringed staff | 15 | 7-22 | 1700 | 55 | 5 | Magical 1, Quality 2 | 1500 gold | 8.53 | three-headed flail, L15 (8.42) |
| dragon-knot three-piece staff | 15 | 6-21 | 1600 | 50 | 5 | Magical 1, Quality 2 | 1600 gold | 8.44 | three-headed flail, L15 (8.42) |
| black iron war-staff | 18 | 12-36 | 2800 | 90 | -2 | Magical 1, Quality 2 | 1800 gold | 8.57 | dwarven-craft hammer, L20 (8.09) |
| nine-ringed staff | 20 | 9-28 | 2000 | 60 | 6 | Magical 2, Quality 3, Hits magical 2 | 4000 gold | 9.25 | etched adamant greatsword, L20 (9.17) |
| star-metal meteor hammer | 25 | 10-29 | 2200 | 60 | 6 | Magical 3, Quality 3 | 5000 gold | 8.86 | between L20 and L30 |
| twelve-ringed staff | 30 | 11-34 | 2400 | 65 | 8 | Magical 3, Quality 4, Hits magical 3 | 7500 gold | 9.38 | dragontooth trident, L30 (8.57 with Critical +3); bone scythe, L40 (9.66) |

Notes:

- **"Variants of the club and the other staves":** the iron-fanged wolf-teeth club, the
  dragon-knot three-piece staff and the black iron war-staff, one of each from the shop above
  Colin's.
- **The twelve-ringed staff** is the strongest here, above the level-30 trident on DPE but
  without its +3 crit, and below the level-40 scythe.
- **Prices** are placeholders in gold, roughly in the Tower's range for the level; the Tower's
  own prices are uneven (the level-15 three-headed flail is 200 gold, the level-20 greatsword
  5500).

Look text (fresh, ours):

| Weapon | Description |
|---|---|
| four-ringed staff | A staff of polished ironwood topped with a bronze loop that holds four iron rings. They ring like temple bells when it strikes. |
| iron-fanged wolf-teeth club | A wolf-teeth club of seasoned ironwood, its spikes forged long and hooked like fangs. Old blood has darkened the grain between them. |
| six-ringed staff | A tall staff shod in bronze at both ends, its head a double loop strung with six rings that hum faintly with a power of their own. |
| dragon-knot three-piece staff | Three rods of black lacquered wood, each carved with a coiling dragon, joined by links of bright steel. The dragons seem to chase one another when it spins. |
| black iron war-staff | A massive six-sided tiebang of black iron, every face set with pyramid studs. Faint characters are etched along its length, too worn to read. |
| nine-ringed staff | A staff of pale metal-bound wood whose crown is a lotus of bronze holding nine rings. Their chime lingers long after the blow has landed. |
| star-metal meteor hammer | Two weights of dark, faintly glittering metal, said to be forged from a fallen star, joined by a cord of braided silver wire. |
| twelve-ringed staff | An abbot's staff, tall as a man and banded in gold, its head a great ring of bronze from which twelve smaller rings hang. When it moves, the air itself seems to ring. |

## Engine hooks needed

Behaviour changes come from an engine hook plus Lua in the pack, never hard-coded:

1. **Which Kai powers a class learns** (`learns_power`), shared with the Kensei.
2. **Lucky crits.** A field in the `fighter` hook's attacker table, say `crit_rolls` (default
   1): when a blow crits, the combat rules roll its damage that many times and keep the
   highest. Way of the Bull sets it to 2 for the Sohei's blows while the form lasts. A field
   rather than a Bull-only rule, so other packs can use it.

Already there: `can_use` (weapons, and shields if needed), `fighter` (to set `crit_rolls`
while the form lasts), and the stock `Damage` spell ability (the max-damage part).

## Questions

1. **Way of the Bull's cost**: 1 Kai is a guess, matching Way of the Swan at the same level.
2. **The meteor hammer is two-handed blunt** here, though it's a rope weapon. Fine as a
   two-hander for the Sohei, or should it be its own type later?
3. **180% experience** is a guess, for the sim to settle.

## Decisions

1. Fighting 4, scalemail, Critical 10, no stealth, two-handed blunt only, Kai magery: as
   asked. The resource is called Kai on screen (2026-12-08).
2. HP 7-11 a level, one more at each end than the Warrior (2026-12-08).
3. No dodge and no martial arts: the crit bonus is its only class ability past `Bash`. It
   should play like a Ninja in armour with Kai powers (2026-12-08).
4. The weapons are Chinese-coded with English names; the Chinese names, without tone marks,
   are only in the look text (2026-12-08).
5. Class number 19, record weapon `All` narrowed by `can_use`, armour `Scalemail`.
6. Way of the Bull: level 2, 3 minutes, +2 max damage scaling to +5 at level 20 through the
   stock `Damage` ability, and lucky crits through a new `crit_rolls` field.
7. The Jade Ring Armoury up from 1/354 (exit down), five weapons just above Colin's.
8. The Traveling Wagon north of 1/2326 (exit south), eight weapons from level 10 to 30, on a
   par with the Blue Tower.
