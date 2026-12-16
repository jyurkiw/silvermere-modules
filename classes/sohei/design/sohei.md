# The Warrior Mystic (Sohei)

Status: **built** (2026-12-13) in this pack (`sohei.lua`, `forms.lua`, `gear.lua`), on
commons; the numbers are still placeholders for the balance sim. Where the build differs
from this design, the pack's PR lists it (the Bull's scaling in Lua, Still Water clearing
only the stock slow, the Golden Bell halving blows but not spells, the shortened room
descriptions). A cousin of the Mystic and the Ninja: it builds and spends Kai as the Mystic
does and crits as the Ninja does, but it wears scale, swings a two-handed staff or club, and
has no stealth. Its sister class is the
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
- [Suggested forms (brainstorm)](#suggested-forms-brainstorm)
- [What it's built on](#what-its-built-on)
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

**Invoking a form keeps the fight going**, as a jutsu does: the `keeps_combat` hook answers
`true` for the Sohei's forms, so a typed `INVOKE` mid-fight leaves auto-combat on and the Sohei
doesn't type `attack` again (2026-12-14). The forms' energy is unchanged: the buffs cost
none, and the Meteor and the Hungry Ghost still take the round.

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
   damage is rolled twice and the higher roll taken: `commons.combat.lucky_crits`, answering 2
   for the Sohei's blows while the form lasts. It rolls again on the engine's `damage_roll`
   hook, inside the blow, where the `blow` hook would only see the result.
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

## Suggested forms (brainstorm)

Added 2026-12-12. A first pass at the Sohei's later forms, for testing and brainstorming;
nothing here is decided except that **Way of the Meteor** is one of them, and that every
form is named "Way of the ..." (2026-12-12). They're built against the
Mystic's list, so the two classes level side by side, but they're Chinese-coded and made for a
fighter swinging a great staff or club in scale.

### The Mystic's list, for reference

From the stock data. "Lasts" is the spell's duration field, in the game's own units.

| Level | Power | Kai | Lasts | What it does |
|---|---|---|---|---|
| 2 | way of the swan | 1 | - | heals |
| 3 | way of the owl | 2 | 60 | mind shield |
| 4 | way of the cat | 3 | 60 | stealth |
| 5 | way of the tiger | 3 | 60 | +2 damage (rising with level) |
| 6 | way of the rat | 4 | 60 | immune to poison |
| 7 | way of the boar | 4 | 20 | more damage, less defence |
| 8 | way of the dragon | 3 | - | fire attack, one foe, whole round |
| 9 | way of the monkey | 3 | 40 | dodge |
| 10 | way of the mantis | 6 | 20 | faster blows |
| 12 | way of the tortoise | 3 | 45 | damage resistance |
| 15 | way of the bear | 4 | 30 | more damage, slower and clumsier |
| 16 | way of the troll | 5 | 10 | regeneration |
| 18 | way of the cobra | 6 | 80 | poison strike |
| 21 | hypnotic hands | 7 | 7 | lowers a foe's accuracy |
| 24 | way of the exploding fist | 5 | - | a big punch, one foe |
| 27 | pressure points | 8 | 40 | crit and damage bonuses |
| 30 | hand of death | 12 | 28 | heavy damage over time |
| 35 | purify | 15 | - | cures poison |

The Sohei gives up the Mystic's stealth, dodge and unarmed attacks. Its forms lean into what
it keeps: heavy blows, crits, armour, and hitting a whole room at once.

### The suggestions

Costs and durations are placeholders near the Mystic's at the same level. In game the names
are lower case, as the stock powers are ("way of the iron skin"); the longest is 26
characters, inside the stock limit (the longest stock spell name is 29). Short names were
checked against every stock spell (`mete`, `iron`, `fall` and `skin` are taken). **Attack forms need a
two-handed blunt weapon in hand**: the `cast` hook refuses them otherwise, with "You need a
staff or club for that."

| Level | Form | Short | Kai | Lasts | What it does | Built with |
|---|---|---|---|---|---|---|
| 2 | Way of the Bull | `bull` | 1 | 3 min | +2 to +5 max damage, lucky crits ([above](#way-of-the-bull)) | stock `Damage` + `commons.combat.lucky_crits` |
| 3 | Way of the Lotus | `lotu` | 2 | - | sits in meditation for a moment: heals a little, like the Swan | stock heal |
| 5 | Way of the Ox | `ox` | 3 | 60 | the ox's strength: +10 Strength, so the heaviest staves swing without the weak-arm penalty, and stock's +1 max damage per 10 Strength above 50 follows | stock stat ability |
| 7 | Way of the Ringing Staff | `ring` | 3 | next hit | the staff's rings ring out: the next blow that lands dazes the foe, which loses its next attack | `blow` + the existing `Monster:stun(1)` (it loses its next attack) |
| 9 | Way of the Mountain | `moun` | 4 | 45 | a rooted stance: +10 AC and +2 damage resistance, but 10% slower blows | stock abilities |
| 12 | Way of the Crane | `cran` | 4 | 20 | wide, sweeping strikes: each blow that lands also clips a second foe in the room for half its damage | `blow` + Lua damage (as the Armsman's Sweep makes its own blows) |
| 15 | **Way of the Meteor** | `metr` | 6 | - | hits every foe in the room, each for its own roll ([below](#way-of-the-meteor)) | stock whole-room attack spell |
| 18 | Way of the Iron Skin | `iskn` | 6 | 40 | skin hardened like iron by long temple training: +5 damage resistance, and the first blow that lands on the Sohei each round does half damage | stock abilities + `struck` |
| 21 | Way of the Hungry Ghost | `ghst` | 20 | - | one blow, the whole round: 95% to hit, always a crit, the foe takes a quarter and the Sohei heals 4 times what the foe took: the "oh no" button ([below](#way-of-the-hungry-ghost)) | `swing` + `commons.combat.extra_blow` + `p:heal` |
| 24 | Way of the Typhoon | `typh` | 6 | next hit | the next blow that lands hurls the foe out of the room, into a random adjacent room it could legally walk into ([below](#way-of-the-typhoon)) | `blow` + a forced `commons.walk.monster` ([built with](#built-with)) |
| 27 | Way of the Golden Bell | `bell` | 8 | 28 | the golden-bell art: a ringing ward that halves the next three blows or spells that land, then fades | `struck` + a counter |
| 30 | Way of the Shaking Heavens | `heav` | 12 | 28 | +15 crit chance, and while it lasts crits are rolled three times, keeping the best (Bull's lucky crits, stronger) | `fighter` (`crit`) + `commons.combat.lucky_crits` (3) |
| 35 | Way of the Still Water | `stil` | 15 | - | clears poison and the Sohei's own dazes and slows (built: poison and the stock slow only, [to fix later](#to-fix-later)) | stock cure, plus Lua for the rest |

Notes:

- **The crit line:** the Bull (2) and the Shaking Heavens (30) make the Sohei's crits its
  signature, as the Ninja's backstab is its: a Ninja in armour, swinging for crits.
- **The Ox and the Mountain** stand in for the Mystic's Tiger and Tortoise, bent toward heavy weapons
  and heavy armour.
- **The Crane and the Meteor** are the room-clearing forms the Mystic doesn't have; they're the
  reason to pick up a staff instead of a sword.
- **No stealth, dodge or unarmed forms**, by design.
- **Way of the Elephant is dropped** (2026-12-12): a knock-down on every crit, on the class
  with the most crits, risked being too strong. Way of the Iron Skin moves down to 18 in its
  place, and the Hungry Ghost takes 21.

### Way of the Meteor

The Sohei brings its weapon down on the ground with all its strength, and the earth bursts
into flying shards of stone.

| Field | Value |
|---|---|
| name / short | `way of the meteor` / `metr` |
| level | 15 (placeholder) |
| cost | 6 Kai (placeholder) |
| target | every foe in the room: the stock whole-room attack target (`FullAttack`, the one ice storm uses), which leaves the party alone |
| damage | each foe rolled separately: 8-20 at level 15, +1 min and +2 max every 5 levels after (placeholder) |
| damage type | physical (`DamageArmour`): armour counts, so a heavily armoured foe takes less |
| time | the whole round (energy 1000), like Way of the Dragon |
| needs | a two-handed blunt weapon in hand |

What the players see. A line for each foe, each with its own damage:

```
You smash the ground like a meteor!
Sharp stone shards shred the orc for 14 damage!
Sharp stone shards shred the goblin for 9 damage!
Sharp stone shards shred the goblin for 17 damage!
Sharp stone shards shred the bandit chief for 12 damage!
```

| When | Line |
|---|---|
| the caster | "You smash the ground like a meteor!", then a line for each foe: "Sharp stone shards shred the orc for 14 damage!" |
| the room | "Devin smashes the ground like a meteor!", then the same line for each foe |
| armour stops it all | "Sharp stone shards glance off the orc's armour." |
| no foes in the room | "You smash the ground like a meteor, but there is nothing to hit." The Kai is still spent. |
| no staff or club in hand | "You need a staff or club for that." Nothing is spent. |

Build note: check that the stock whole-room attack spell already prints one line per foe,
each from its own roll. If it prints a single line, the pack prints the per-foe lines from the
`cast_done` hook instead.

### Way of the Typhoon

Replaces Way of the Falling Mountain (one big overhead blow), which was weak, and more damage
isn't what this class lacks: its crits and great weapons already supply that. The Typhoon
gives it control instead. The Sohei winds up and swings like a storm, and the foe is thrown
bodily out of the room.

| Field | Value |
|---|---|
| name / short | `way of the typhoon` / `typh` |
| level | 24 (placeholder) |
| cost | 6 Kai (placeholder) |
| target | self; it fires on the next blow that lands, within 1 minute |
| needs | a two-handed blunt weapon in hand |

What it does:

1. **The blow lands as normal**, with its damage and its chance to crit.
2. **Then the foe is hurled out of the room** through a random exit it could legally walk
   through: the same rules a wandering monster obeys (below). The exits are tried in random
   order until one works.
3. **It lands in a heap:** knocked down for 1 round in the new room.
4. **No legal exit:** it slams into the wall instead, and is knocked down for 2 rounds where it
   stands. The Kai is spent either way.
5. **Never on:** stationary monsters (the game's shopkeepers, bosses that keep to their lair),
   quest monsters, the room's own special monster, and anyone's pet. These take the blow and
   stay put.
6. **After the push:** anyone fighting it stops, as when any foe leaves (the engine already
   tells them their target is gone). The monster may well come back in. It isn't killed, so no
   experience comes from the push itself.

What it's for: splitting a room of foes, getting a monster off a hurt party member, or
clearing the way. It's a fighter's answer to the Mystic's Hypnotic Hands at about the same
level.

Messages (placeholders):

| Who sees it | Line |
|---|---|
| the Sohei | "You swing like a typhoon, hurling the orc out of the room to the north!" |
| the room left | "Devin swings like a typhoon, hurling the orc out of the room to the north!" |
| the room it lands in | "An orc comes flying in from the south and crashes to the ground!" |
| no legal exit | "The orc slams into the wall and crumples to the ground!" (and the room sees it too) |
| a monster it can't move | the blow lands as normal, and "The orc staggers, but holds its ground." |

#### Built with

**No engine work left.** The rules a push needs are the stock move's:

- **Moving a monster through an exit** is `move_monster` (monsters/move_monster.rs), which
  enforces every rule a push needs: monsters keep to rooms of their own area (so a dungeon
  monster can't be pushed into the city), locked doors, gates and keyed exits refuse it,
  special exits (map changes, spell, toll, item, hidden and remote exits) refuse it, a trapped
  exit springs on it, and a full room refuses it.
- **Combat** already drops a target that's left the room, and tells the player
  (combat/autocombat.rs).

The shared [Lua movement design](https://github.com/jyurkiw/silvermere-lua/blob/main/design/lua-movement.md) is in, its
primitives in the engine and its friendly calls in commons (the Kensei's Mongoose jutsu uses
them too):

1. **The push:** `commons.walk.monster(m, 'random', { forced = true, quiet = true, on_done })`,
   over the engine's `m:walk`. A monster's own walk refuses when it's held, half the time when
   it's slowed, while it's getting up, and while it waits for its group leader, and a leader
   takes its group along. A forced walk skips those and takes no followers, but keeps every
   rule of the exit and the room (and still refuses stationary monsters). `'random'` tries
   every exit in an order from `math.random` (so it follows the rng_guard pack), where Flee
   tries one, and the answer says which way it went.
2. **After the blow:** the `blow` hook runs mid-blow, where a walk can't be made, so
   `commons.walk.monster` hands it to the engine's `sm.after_blow`: it's made once the blow is
   over, and `on_done(ok, why)` gets the answer. There the pack knocks the foe down
   (`m:knock_down`) and prints the lines: 1 round in the new room, or 2 against the wall when
   `ok` is false.
3. **A line to another room:** `sm.room.tell(map, room, text)` for the arrival line, in the
   room where the Sohei isn't.
4. **Room hooks** don't run for monster moves yet (no monster move runs them). When they do, a
   push should be `ctx.how = 'push'`, and can't be refused.

Tests on the fixture worlds: a push through an open exit; refused by a locked door, a
map-change exit, another area's room and a full room; a stationary monster stays; with every
exit refused, nothing moves; and the pusher's auto-combat drops the target.

The pack side is about 40 lines of Lua: invoke and hold the charge, fire it in the `blow`
hook on the next hit, check the never-on list, walk it, knock down, print the lines.

### Way of the Hungry Ghost

Added 2026-12-12, from the old Falling Mountain, and set to these rules the same day. The hungry
ghosts of the old tales are spirits whose hunger is never filled; the Sohei calls one into its
weapon, and the blow feeds on the foe's life.

It's an emergency button, not a damage form: **it hits for little and heals for a lot.** The
damage it does is a quarter of what a good crit does; what it buys is most of the Sohei's hit
points back, once, at the price of its Kai for a long while.

| Field | Value |
|---|---|
| name / short | `way of the hungry ghost` / `ghst` |
| level | 21 |
| cost | **20 Kai** (about 10 minutes to earn back; decided 2026-12-12) |
| target | the Sohei's combat target; it takes the whole round |
| needs | a two-handed blunt weapon in hand |

What it does:

1. **One blow, the whole round:** the Sohei's round makes no other blows.
2. **95% to land, flat.** The usual hit roll and the foe's dodge are skipped; a 5% miss does
   nothing and heals nothing, and the Kai is spent.
3. **Always a crit, from doubled damage.** The Sohei's damage range is doubled (weapon,
   Strength and Damage bonuses, the Bull's included), then rolled as a crit: 2x to 4x the
   doubled maximum. Then the target's armour comes off, as for any blow. Call this the
   **roll**.
4. **The foe takes a quarter of the roll.**
5. **The Sohei heals 4 times the damage the foe took**, up to its maximum hit points. Against
   a foe that survives, that's the whole roll; against one with fewer hit points left than its
   quarter, it's 4 times what the foe had left.
6. **No lucky crit:** it's already a crit, and the Bull's second roll doesn't apply.
7. **No cooldown:** the cost is the limit.

The numbers (before armour; the Sohei's crit chance doesn't matter here):

| Sohei | Damage range | Roll (heals, if the foe survives) | Foe takes |
|---|---|---|---|
| level 21: nine-ringed staff (9-28), Str 100, the Bull (+5) | 9-38 | 152-304 (avg 228) | 38-76 (avg 57) |
| level 30: twelve-ringed staff (11-34), Str 100, the Bull | 11-44 | 176-352 (avg 264) | 44-88 (avg 66) |
| level 50: twelve-ringed staff, dwarf Str 110, the Bull, a bard's song of heroism (+10) | 13-55 | 220-440 (avg 330) | 55-110 (avg 83) |

So a Sohei hits for about 100 and heals about 400 at the top end. With 7-11 hit points a
level, that's near a full heal at 21 and most of the pool at 50.

**Weak foes:** the heal is capped at 4 times the damage the foe actually took (decided
2026-12-12), so a Hungry Ghost on a nearly dead rat with 10 hit points left heals only 40. To
heal in full, the Sohei has to use it on a foe that can take the quarter.

**Kai:** a Kai class's pool is its level minus 1, refilled one point each 30-second tick (faster
with a ManaRate item). At 20 Kai the Hungry Ghost is the whole pool at level 21 and costs about
**10 minutes** to earn back. A 20-minute recharge would have meant about 40 Kai and level 41;
20 Kai at level 21 was kept (2026-12-12).

Built with: the `cast` hook holds the charge for the Sohei's next round; in that round the
`swing` hook makes the blow with `commons.combat.extra_blow(p, { target = m,
damage_pct = 100, crit_add = 1000, hit_chance = 95, dealt_pct = 25 })`, heals 4 times the
damage it dealt with `p:heal`, and returns `false` to end the round with its energy spent.
`crit_add = 1000` forces the crit: the chance is squeezed above 40 but still comes out over
100. `hit_chance` is commons' sure blow, on the roll hooks: a flat chance in place of the hit
roll, and no dodge. `dealt_pct` is the engine's: the foe takes a quarter, and the answer's
`damage` is what it took (held to the hit points it had left), which is all the heal needs.
The pack calls `commons.combat.use()` at load, so the roll hooks are in place.

Messages (placeholders):

| When | Line |
|---|---|
| it lands | "A hungry ghost howls through your weapon as it falls on the orc for 100 damage! You drink in 400 hit points." |
| the room | "A ghostly howl rises from Devin's weapon as it falls on the orc!" |
| it misses | "Your weapon falls with a hungry howl, but misses the orc." |
| no target | "There is no one here for the hungry ghost to feed on." Nothing is spent. |

## What it's built on

Behaviour changes come from an engine hook plus Lua in the pack, never hard-coded. Everything
below is built: the engine pieces on silvermere-lua's stacked `engine/*` branches, commons on
silvermere-modules' `commons/*` branches, none merged yet. The pack lists
`depends = [{ name = "commons", source = "jyurkiw/silvermere-modules:systems/commons" }]` and loads it with `sm.require('packs.commons.commons')`.

| Need | Engine (hook or primitive) | commons |
|---|---|---|
| Sohei learn only their forms | `learns_power(player, spell)`, shared with the Kensei | - |
| Lucky crits (Bull 2, Shaking Heavens 3) | the `damage_roll` roll hook | `commons.combat.lucky_crits` |
| The Typhoon's push | `m:walk(dirs, { forced, quiet })`, `sm.after_blow`, `sm.room.exits`, `sm.room.tell` | `commons.walk.monster(m, 'random', ...)` |
| The Hungry Ghost's blow | `p:extra_blow` with `dealt_pct` and `critical`; the `hit_roll` and `dodge_roll` roll hooks | `commons.combat.extra_blow` with `hit_chance` |
| The Hungry Ghost's heal | `p:heal(amount)`, capped at the player's maximum, never from 0 | - |

Already there before: `can_use` (weapons, and shields if needed), `fighter` (Shaking Heavens'
crit), the stock `Damage` spell ability (the max-damage part), `Monster:stun` and
`Monster:knock_down` (Ringing Staff and the Typhoon), `p:extra_blow` and the `swing` hook.

## Questions

1. **Way of the Bull's cost**: 1 Kai is a guess, matching Way of the Swan at the same level.
2. **The meteor hammer is two-handed blunt** here, though it's a rope weapon. Fine as a
   two-hander for the Sohei, or should it be its own type later?
3. **180% experience** is a guess, for the sim to settle.

## To fix later

1. **Way of the Still Water clears only one slow.** The design wants it to clear poison and
   all of the Sohei's own dazes and slows. As built, it cures poison and takes off just the
   stock `slow` (spell 59). `sm.define.spell` merges repeated abilities, so a defined spell
   holds only one `RemoveSpell`. The fix is engine work: either let a defined spell keep
   repeated abilities, or give Lua a way to end a lasting spell on a player
   (`p:remove_spell(n)`, say). Then `cast_done` takes off each slow and daze in a list. Also,
   as in stock, when the removal pass takes a spell off, the rest of that cast doesn't apply:
   with both on, the slow goes on the first invoke and the poison on the second. Accepted for
   now (2026-12-13).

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
   stock `Damage` ability, and lucky crits (now `commons.combat.lucky_crits`).
7. The Jade Ring Armoury up from 1/354 (exit down), five weapons just above Colin's.
8. The Traveling Wagon north of 1/2326 (exit south), eight weapons from level 10 to 30, on a
   par with the Blue Tower.
9. Way of the Hungry Ghost (suggested): 20 Kai at level 21, about a 10-minute recharge; 95% flat
   to hit, always a crit from doubled damage, the foe takes a quarter, the Sohei heals 4 times
   the damage the foe took (2026-12-12).
10. Kai costs: a really powerful form or jutsu is priced as a counter-balance, either costing more
   Kai than comes back while it lasts (the Kensei's Returning Blade Jutsu) or simply being very
   expensive (Way of the Hungry Ghost, 20 Kai and no duration). It isn't a general rule: the
   other forms may cost less than they earn back (2026-12-13).
11. Built on the commons pack: the engine keeps only hooks and primitives, and lucky crits, the
   Hungry Ghost's sure blow and the Typhoon's push are commons calls (2026-12-13).
