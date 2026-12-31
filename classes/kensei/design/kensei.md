# The Sword Saint (Kensei)

Status: **built** (2026-12-13) as the `kensei` pack: the class, the weapon rule, the four swords
and Kurogane's Forge, and all fifteen jutsu below, on silvermere-lua's PR #61 (spending Kai from a
command, a room's flags, and keeping auto-combat through an invoke). The class's numbers are
placeholders for the balance sim; the sword numbers were run against the stock game data (below).
More jutsu come after testing and brainstorming. A cousin of the Mystic and the Ninja: it builds and spends
Kai as the Mystic does, and crits as they do, but it fights with one blade and fights well.
Its sister class is the [Warrior Mystic (Sohei)](../../sohei/design/sohei.md).

- [Summary](#summary)
- [The class](#the-class)
- [Level titles](#level-titles)
- [Kai and jutsu](#kai-and-jutsu)
- [Quick Draw Jutsu](#quick-draw-jutsu)
- [Weapons and armour](#weapons-and-armour)
- [The new swords](#the-new-swords)
- [Against the katana and the ninjato](#against-the-katana-and-the-ninjato)
- [Helfgrim's back room](#helfgrims-back-room)
- [Suggested jutsu (brainstorm)](#suggested-jutsu-brainstorm)
- [What it's built on](#what-its-built-on)
- [Questions](#questions)
- [Decisions](#decisions)

## Summary

- **Fighting 5**, the same as the Witchunter, and the Mystic's and Ninja's **added crit**
  (Critical 10) and **dodge** (Dodge 25). No stealth and no martial arts.
- **One-handed edged weapons only:** swords, daggers and knives. No axes, maces, ranged
  weapons or shields. The one exception is the club sold in Newhaven, so a new Kensei has a
  starting weapon.
- **Armour:** leather only, at every level. Dodge makes up for it.
- **Kai**, built and spent as the Mystic's is, powers its forms. The forms are called
  **jutsu**: `jutsu` and `jut` list them, and `powers` still works.
- **First jutsu, Quick Draw Jutsu** (level 2, 1 Kai): the Kensei goes first next round, and its first
  attack has a better chance to crit.
- **New swords** in a back room of Helfgrim's Blades (1/355), kept by a smith from a foreign
  land: the kodachi, chokuto, tachi and tanto. Anyone who can wield one-handed blades can use
  them.

## The class

Beside the stock classes it borrows from (from the class records; "fighting" is the 1-5 scale
of the class help, and the record's `combat` is fighting + 2):

| Class | HP/level | Exp | Magic | Fighting (`combat`) | Crit | Dodge | Stealth | Weapons | Armour |
|---|---|---|---|---|---|---|---|---|---|
| Witchunter | 6-10 | 130% | none | 5 (7) | - | - | no | All | Scalemail |
| Ninja | 4-8 | 185% | none | 3 (5) | Critical 10 | 25 | yes | All | Padded |
| Mystic | 4-8 | 250% | Kai-1 | 3 (5) | Critical 10 | 25 | yes | Limited | Robes |
| **Kensei** | **4-8** | **200%** | **Kai-1** | **5 (7)** | **Critical 10** | **25** | **no** | **1-H blades** | **Leather** |

The class record:

| Field | Value | Note |
|---|---|---|
| `name` | `Kensei` | the help topic can call it the Sword Saint |
| `number` | 18 | 16 (War Mage), 17 (Warden) and 21 (Armsman) are taken; 19 goes to the Sohei |
| `magery` / `magelvl` | `Kai` / `1` | as the Mystic's |
| `weapon` | `Any 1-H` | as the Warlock's: stock then refuses two-handers and anything worn in the off hand (shields). `can_use` narrows it to blades |
| `armour` | `Studded Rigid Leather` | the heaviest leather; the record alone keeps chain, scale and plate off, so no `can_use` check is needed for armour |
| `combat` | `7` | fighting 5 |
| `basehp` / `hplevel` | `4` / `4` | 4-8 HP a level, the Ninja's (a level's gain is `basehp` plus 0 to `hplevel`) |
| `exp` | `100` | 200%; placeholder for the sim |
| abilities | `Critical` 10, `Dodge` 25, `Bash` | the Mystic's and Ninja's crit and dodge. No `ClassStealth`, and no martial arts (`Punch`, `Kick`, `Jumpkick`): in the engine those only give unarmed moves, and don't touch crit or dodge |

Help topic, in our own words, in the stock box (`help/kensei.json`, laid out by `help_format`):

> Kensei are swordsmen who have given their lives to a single blade. They carry no shield and
> want none, and they scorn the axe and the mace. Through long discipline they gather Kai and
> spend it on jutsu, the sword forms of their school, striking first and striking true.
>
> HP/Level: 4-8  Magic: Kai  Combat: Excellent  Weapons: One-handed blades
> Armour: Leather
> Abilities: Jutsu, critical hits, dodge. (HELP JUTSU)

### Level titles

Sixteen ranks in the stock level bands. A new text block, after the War Mage's 3019.

| Levels | Title | Levels | Title |
|---|---|---|---|
| 1 | Deshi | 35-39 | Blademaster |
| 2-4 | Novice Blade | 40-44 | Kengo |
| 5-9 | Swordsman | 45-49 | Sword Sage |
| 10-14 | Kenshi | 50-54 | Master of the Draw |
| 15-19 | Duelist | 55-59 | Edge of Heaven |
| 20-24 | Blade Adept | 60-64 | Grand Kengo |
| 25-29 | Iai Adept | 65-69 | Living Blade |
| 30-34 | Wandering Blade | 70-110 | Sword Saint |

## Kai and jutsu

- **Kai, as the Mystic's.** (The request called it Ki; the game's word, Kai, is kept on
  screen.) A Kensei's magery is `Kai`, so it gets the Mystic's pool:
  it grows with level, it refills on the slow cycle as the Mystic's does, and the status line
  and party list show it as Kai.
- **Jutsu are Kai powers.** Each is a spell with magery `Kai`, defined by the pack with
  `sm.define.spell`, invoked with `INVOKE` (or its short name) like a Mystic's power, and paid
  for in Kai.
- **`jutsu` and `jut`**: a pack command (`sm.command{ word = 'jutsu', min = 3 }`, allowed for
  Kensei only) that shows the same list as `powers`, under the heading "jutsu":
  `commons.powers.show(p, 'jutsu')`. `powers` keeps working, since the engine's Kai check lets
  it. `spells` is refused as it is for a Mystic.
- **The first jutsu comes at level 2.** More come later.
- **Kensei learn only jutsu; Mystics never learn jutsu.** Today the engine hands every Kai
  class every Kai power at its level (`update_kai_powers` walks all magery-Kai spells). Left
  alone, a level-2 Kensei would learn Way of the Swan and a level-2 Mystic would learn
  Quick Draw Jutsu. The engine's `learns_power` hook sorts it out
  ([What it's built on](#what-its-built-on)).

## Quick Draw Jutsu

From iaijutsu, the art of the draw: the Kensei settles its hand on the hilt and strikes
before the foe can.

| Field | Value |
|---|---|
| name / short | `quick draw jutsu` / `quic` |
| level | 2 |
| cost | 1 Kai (the same as Way of the Swan, the Mystic's level-2 power) |
| target | self |
| lasts | until the Kensei's next combat round ends, or 1 minute if no fight starts (placeholder) |

What it does:

1. **The Kensei goes first next round.** Its next combat round is walked before every other
   player's. The medium cycle walks players in session order and then monsters, so "first"
   puts it ahead of the rest of its party and of any other player in the room (the PvP case).
   The engine's `round_order` hook does it ([What it's built on](#what-its-built-on)).
2. **Its first attack that round crits more often:** +20 crit chance on the first blow only
   (placeholder for the sim). Done in the `fighter` hook: raise `a.crit` on the Kensei's first
   blow of the round, counted per round and reset in `round_tick`.
3. **Invoking it costs no blows.** A stock casting
   round makes no blows; Quick Draw Jutsu is meant to be paired with an attack, so invoking it in
   combat is a quick action like the Armsman's instant maneuvers, done in the `cast` hook.
4. **No cooldown**: Kai is the limit. At level 2 the pool holds about one use.

Messages (placeholders):

| When | Line |
|---|---|
| invoked | "You settle your hand upon the hilt of your blade." Room: "Devin settles a hand upon the hilt of a blade." |
| the round it fires | "You draw and strike in a single motion!" |
| it lapses unused | "You ease your grip upon your hilt." |

## Weapons and armour

**Weapons**, through `can_use` (`how == 'wield'`), as the Warden does it:

- **One-handed edged weapons:** one-handed sharp weapons the pack tags `blade`. The stock
  one-handed sharp type also holds the axes, which a Kensei may not use, so the type alone
  isn't enough. The pack tags the stock blades by number, picked from the game data when it's
  built: the swords (shortsword, longsword, broadsword, scimitar, falchion, khopesh sword,
  rapiers, the katanas, and the magical and Blue Tower swords: glowing, silvery, etched
  adamant, starsteel, sunsword and the like) and the daggers and knives (dagger, stiletto,
  knife, the throwing daggers and kris). Hatchets and axes are left untagged. The new blades
  are tagged when they're defined. Class-limited blades stay limited (the ninjatos are Ninja
  items, and the Mage, Mystic and Priest daggers are theirs).
- **The Newhaven club** (stock item 90, sold in the Newhaven Weapon Shop, 1/2141): the one
  exception, so a new Kensei can arm itself for free.
- **Refused:** "Kensei fight with a single blade." Two-handers and shields are already
  refused by the `Any 1-H` class record.

**Armour:** leather only, at every level: anything up to studded rigid leather. The class
record's armour field does it, as it does for the stock classes, so there's no hook.

## The new swords

Sold by a smith from a foreign land in a new room behind Helfgrim's Blades. Each is the
Japan-coded equivalent of a Helfgrim sword: a little better, and dearer. They're one-handed
sharp weapons with no class list, so **anyone who can wield one-handed blades can use them**.
The stock sword each is built from (`like` in `sm.define.item`) gives every field not listed.

Damage per 1000 energy (DPE) is the rough guide the Armsman's weapons used: the average blow
times 1000 over the speed, ignoring level, agility and crits. Backstab is the weapon's share
of a backstab: the engine doubles the weapon's min and max and adds the item's Backstab
Min./Max. abilities (`fighter.rs`). `BS acc` is the item's Backstab AV ability: having it at
all lets a weapon backstab, and half its value adds to the backstab's accuracy.

| Sword | Built from | Damage | Speed | Str | Acc | Wt | Price | DPE | BS acc | BS min/max | Backstab dmg (avg) |
|---|---|---|---|---|---|---|---|---|---|---|---|
| tanto | sacrificial dagger | 2-8 | 1000 | 30 | 4 | 40 | 10 gold | 5.00 | 0 | 0 / 0 | 4-16 (10) |
| kodachi | shortsword | **3-11** | 1000 | 30 | 0 | 65 | **18 gold** | 7.00 | -5 | -2 / -4 | 4-18 (11) |
| chokuto | longsword | **5-13** | 1350 | 45 | 0 | 90 | **84 gold** | 6.67 | -10 | -4 / -8 | 6-18 (12) |
| tachi | broadsword | **5-15** | **1450** | 50 | 0 | 100 | **195 gold** | 6.90 | -15 | -4 / -10 | 6-20 (13) |

How each follows the request, from the stock numbers:

| Sword | Stock sword | Stock numbers | Change asked | Price asked |
|---|---|---|---|---|
| tanto | sacrificial dagger | 2-8, speed 1000, Str 30, Acc 4, 10 gold | same stats | same price: 10 gold |
| kodachi | shortsword | 2-9, speed 1000, 6 gold, BS acc +5 | +1 min, +2 max: 3-11 | 3x: 18 gold |
| chokuto | longsword | 3-12, speed 1350, 12 gold, BS acc -10 | +2 min, +1 max: 5-13 | 7x: 84 gold |
| tachi | broadsword | 3-13, speed 1500, 13 gold, BS acc -15 | +1 min, +1 max, 50 faster: 4-14 at 1450, then raised to 5-15 (below) | 15x: 195 gold |

Notes:

- **The tanto drops what made the sacrificial dagger special:** its class list (Mages,
  Mystics and Priests only), its evil flag and its one-time spell. It keeps the dagger's
  damage, speed, strength, accuracy, weight and price. The stock sacrificial dagger has no
  Backstab AV and can't backstab; the tanto gets BS acc 0 so it can, being a knife.
- **Accuracy stays stock** (0) on the three swords, which leaves the katana's +6 as one of
  its leads.
- **Prices are in gold** (currency 2), at Helfgrim's markup (100%).
- **A Kensei can use all four,** the tanto included, since it may use any one-handed blade.
- **The tachi is raised to 5-15** (2026-12-08). On the request's numbers (4-14 at 1450, DPE
  6.21) it came out behind the chokuto: the same average blow (9), a slower swing, and more
  than twice the price. At 5-15 it hits harder per blow than any of the others (average 10)
  and its DPE (6.90) is above the chokuto's; the kodachi still leads on DPE, as the stock
  shortsword does, since a light blade swings more often but hits softer against armour.
  It stays well under the katana.

Look text (fresh, ours):

| Sword | Description |
|---|---|
| tanto | A short, single-edged knife with a plain wooden hilt wrapped in dark cord. The blade is no longer than a hand, and wickedly keen. |
| kodachi | A short, gently curved sword, its blade shorter than a forearm. The hilt is bound in braided silk over pale rayskin, and a small round guard of blackened iron sits above it. |
| chokuto | A straight, single-edged sword of an older style, its blade marked along the edge with a cloudy temper line. The pommel is a plain ring of bronze. |
| tachi | A long, deeply curved sword meant to be worn edge-down, hung from a lacquered scabbard by two cords. The steel shows a wandering grain like wood. |

## Against the katana and the ninjato

The two stock blades the new swords must not displace. Neither is sold in a normal shop (the
katana turns up in the recycler shops; the ninjato is sold in the Ninja supply shop, 1/2308,
and is a Ninja item).

| Weapon | Damage | Speed | Str | Acc | DPE | Other | BS acc | Backstab dmg (avg) | Price |
|---|---|---|---|---|---|---|---|---|---|
| **katana** | 7-17 | 1350 | 60 | 6 | **8.89** | Critical +2, Quality 5 | -5 | 14-34 (24) | 5000 gold |
| **ninjato** | 3-13 | 1400 | 35 | 3 | 5.71 | Ninja only | 0 | **6-26 (16)** | 100 gold |
| tachi | 5-15 | 1450 | 50 | 0 | 6.90 | | -15 | 6-20 (13) | 195 gold |
| chokuto | 5-13 | 1350 | 45 | 0 | 6.67 | | -10 | 6-18 (12) | 84 gold |
| kodachi | 3-11 | 1000 | 30 | 0 | 7.00 | | -5 | 4-18 (11) | 18 gold |
| tanto | 2-8 | 1000 | 30 | 4 | 5.00 | | 0 | 4-16 (10) | 10 gold |

**The katana:** none of the new swords beats it. Its minimum (7), maximum (17), DPE (8.89),
accuracy (+6) and crit (+2) are each above the best of the four (5, 15, 7.00, +4, none). So
**no adjustment was needed**, and none cascades down the price list.

**The ninjato:** on plain swings the kodachi (7.00), tachi (6.90) and chokuto (6.67) all beat it
(5.71). Without penalties the chokuto and tachi would also out-backstab it: doubled, 5-13 is
10-26 (18) and 5-15 is 10-30 (20), against the ninjato's 6-26 (16). With the penalties above,
every new sword backstabs for 10-13 on average against the ninjato's 16, and with worse
backstab accuracy (BS acc -5 to -15 against 0; the tanto ties at 0 but hits for 10). A Ninja's
damage is in the backstab, so the ninjato stays the better Ninja weapon. (The stock katana
already out-backstabs the ninjato; that's stock, and left alone.)

## Helfgrim's back room

**Helfgrim's Blades** is 1/355, shop 5 (the Sword Shop); its one exit is east, to 1/221. The
new room is **west of 1/355**, with an exit east back to it. 1/355 gains a west exit
(`sm.define.room{ change = ... , exits = { west = ... } }`); its east exit stays.

```
[new: Helfgrim's Blades, Back Room] -- [1/355 Helfgrim's Blades] -- [1/221]
```

| Field | Value |
|---|---|
| map / room | 1 / new (the next free room number the build gets) |
| name | Helfgrim's Blades, Back Room |
| room type | Shop |
| exits | east to 1/355 |
| shop | new: **Kurogane's Forge**, a weapon shop at 100% markup selling the tanto, kodachi, chokuto and tachi |

Description (fresh):

> Helfgrim has given this back room over to a smith from a land far across the sea. Paper
> screens in frames of pale wood have been set against the stone walls, and the floor is laid
> with woven straw mats. A small charcoal forge glows in one corner beside a water trough and
> a row of whetstones, each finer than the last. On a low stand of black lacquer, curved
> blades rest in their scabbards, edges turned upward. The smith, a lean, quiet man with his
> sleeves tied back, kneels before a half-polished blade and pays you no mind. The doorway
> east leads back into Helfgrim's shop.

## Suggested jutsu (brainstorm)

Added 2026-12-12. A first pass at the Kensei's later jutsu, for testing and brainstorming;
nothing here is decided. They level beside the Mystic's powers (the stock list is in the
[Sohei doc](../../sohei/design/sohei.md#the-mystics-list-for-reference)) and the Sohei's forms,
at about the same costs.

**Who the Kensei is, in its jutsu:** the Sohei is the heavy hitter, with great weapons, armour,
huge crits and whole-room attacks. The Kensei is the **duelist**:
- **It strikes first:** Quick Draw Jutsu, and Peerless Blade at the top.
- **It dodges and answers:** its Dodge 25 is its armour, and its jutsu make dodges count.
- **It swings often:** fighting 5 and quick blades mean many blows a round, and every blow is
  a chance to crit. That makes multi-crit rounds its signature, where the Sohei's is one huge
  crit.
- **It cuts through:** one armour-piercing cut, and one finishing stroke.

It gets one room attack (Eight Directions) and one heal (Steady Breath), both weaker than the Sohei's, and it
alone can strike into the next room (the Mongoose jutsu).

**Names:** every jutsu is "<English name> Jutsu", since the game is in English (decided
2026-12-12): "Quick Draw Jutsu", "Striking Mongoose Jutsu". The help text may name the
Japanese sword-art term it's drawn from (iaijutsu, zanshin, kaeshi-waza, tsubame gaeshi, ...)
as flavour. Short names were checked against every stock spell (`swif`, `brea`, `draw` and
`danc` are taken).

"Lasts" is the spell's duration field: it counts down once a medium cycle, every 3 seconds, so
60 is 3 minutes. Kai comes back 1 point every 30 seconds (one point per 10 duration units).

| Level | Jutsu | Short | Kai | Lasts | What it does | Built with |
|---|---|---|---|---|---|---|
| 2 | Quick Draw Jutsu | `quic` | 1 | next round | goes first next round, +20 crit on the first blow ([above](#quick-draw-jutsu)) | `round_order` + `fighter` |
| 3 | Lingering Mind Jutsu | `ling` | 2 | 60 (3 min) | watchful calm: +10 dodge | stock `Dodge` ability |
| 5 | Spirit Shout Jutsu | `shou` | 2 | - | a shout that freezes one foe: it loses its next attack | `Monster:stun(1)` |
| 7 | Returning Blade Jutsu | `retu` | 6 | 30 (90 s) | each blow the Kensei dodges is answered with a counter-blow, at most one a round; costs twice the Kai earned back while it lasts ([below](#returning-blade-jutsu)) | `blow` (a monster's blow, outcome "dodged") + `Player:counter` |
| 9 | Flowing Water Jutsu | `flow` | 3 | 40 (2 min) | blows cost 15% less energy: about 17.6% more blows over a fight, short of the 6-blow cap ([below](#flowing-water-jutsu)) | `fighter` (`a.energy`) |
| 12 | Swallow's Return Jutsu | `swal` | 4 | next hit | the next blow that lands is followed at once by a second cut, at +10 crit; if the first was a crit, so is the second ([below](#swallows-return-jutsu)) | `blow` (`b.critical`) + `Player:extra_blow` |
| 15 | Eight Directions Jutsu | `eigh` | 6 | - | the whole round: one ordinary blow at every foe in the room, each with its own hit and crit roll | `swing` + `Player:extra_blow` for each foe |
| 16 | **Striking Mongoose Jutsu** | `mong` | 6 | - | from the next room: darts through the exit, strikes one foe at +15 crit, and darts back ([below](#striking-mongoose-jutsu)) | `commons.walk`, `sm.room.exits`, `p:extra_blow`, `m:anger` ([built with](#built-with)) |
| 18 | Steady Breath Jutsu | `stea` | 5 | 10 (30 s) | steady breathing heals over time, like Way of the Troll: the Kensei's only heal | stock heal over time |
| 21 | Foreseeing Eye Jutsu | `fore` | 6 | 3 rounds | reads every attack before it comes: +40 dodge, briefly | stock `Dodge` ability |
| 24 | Sundering Cut Jutsu | `sund` | 6 | next round | every blow of the Kensei's next combat round ignores armour: no damage resistance and half the foe's defence, at +25 crit ([below](#sundering-cut-jutsu)) | `fighter` (`d.dr`, `d.dv`, `a.crit`) + `round_tick` |
| 27 | Finishing Stroke Jutsu | `fini` | 8 | instant | kills the Kensei's target outright when it's below 20% of its maximum hit points, and the Kensei is told when one is; bosses are immune ([below](#finishing-stroke-jutsu)) | `cast` + `blow` + `Monster:damage`, and a new `regenhrs` read |
| 30 | No-Mind Jutsu | `nomi` | 12 | 28 (84 s) | the flurry: +10 crit and blows cost 25% less energy | `fighter` (`a.crit`, `a.energy`) |
| 32 | **Dancing Mongoose Jutsu** | `dmng` | 12 | - | the higher form: darts into the next room, strikes every foe there once, and darts back | as Striking Mongoose, with a blow at each foe |
| 35 | Peerless Blade Jutsu | `peer` | 15 | 3 min | every round is a Quick Draw round: first, with +20 crit on the first blow, at no Kai each | `round_order` + `fighter` |

Notes:

- **Dodge and counter** (Lingering Mind, Returning Blade, Foreseeing Eye) is the Kensei's defence. It wears
  leather, so it lives by not being hit, and Returning Blade turns every miss into a blow back.
- **The flurry** (Flowing Water, No-Mind) is where its multi-crits come from: more blows at a
  higher crit chance. The two stack to 40% cheaper blows; stock caps a round at 6 blows, which
  holds them in. The sim should check the pair against the Sohei's Shaking Heavens.
- **No engine work left:** every hook and primitive the jutsu need is in silvermere-lua, and
  the friendly calls are the commons pack's ([What it's built on](#what-its-built-on)). The
  rest uses hooks and calls the engine always had: the
  `blow` hook fires on a monster's blows at a player too, with the outcome, and the `fighter`
  hook can change energy, crit and the defender's armour.

### Returning Blade Jutsu

It lasts 30 duration units, 90 seconds, in which the Kensei earns back 3 Kai. It costs 6, so it
can't be kept up for ever: run back to back, it drains 3 Kai each 90 seconds. With a ManaRate
item doubling the regen, it about breaks even, which is what that item is for. (Decided
2026-12-12, for its power; the other jutsu may cost less than comes back, 2026-12-13.)

### Flowing Water Jutsu

What it actually does: **each blow costs 15% less energy.** In auto-combat each round adds the
player's full 1000 energy to what's left over from the last one, and blows are struck while the
next one fits, to at most 6 a round. The leftover carries over, so over a fight the blows come
to 1000 divided by a blow's cost a round on average. A blow 15% cheaper gives 1 / 0.85, **about
17.6% more blows over a fight**, whatever the Kensei's cost (one round may gain a blow and the
next not). The 6-blow cap still holds: a Kensei already near it gains less, and one at it
gains nothing.

It doesn't raise the fast-blow
crit bonus (blows under 200 energy crit more): that's worked out before the `fighter` hook
runs, from the stock cost. It's only "more blows", and that's kept as it is (decided
2026-12-13).

### Swallow's Return Jutsu

The next blow that lands is followed at once by a second cut, `p:extra_blow` at the same foe.
**If the first blow was a crit (`b.critical`), the second is one too** (`crit_add = 1000`);
otherwise the second is at +10 crit. Decided 2026-12-12.

### Sundering Cut Jutsu

**Every blow of the Kensei's next combat round** ignores armour: the foe's damage resistance
counts as 0, its defence is halved, and each blow is at +25 crit. It's set off by invoking and
spent at the end of that round (`round_tick`), whether the blows land or not. Decided
2026-12-12. Invoking it in combat costs no blows, as Quick Draw Jutsu doesn't, so it's used
the round before.

### Finishing Stroke Jutsu

Decided 2026-12-12.

- **Instant:** invoking it costs none of the round's blows (as Quick Draw Jutsu), and it
  strikes the Kensei's combat target at once.
- **The kill:** if the target is below 20% of its maximum hit points, the stroke kills it,
  every hit point it has left (`Monster:damage`), with no roll. If it's healthier, nothing
  happens and **nothing is spent**: "The orc isn't weak enough for a finishing stroke."
- **The call-out:** after each of the Kensei's blows (the `blow` hook), when its target has
  just dropped below 20%, the Kensei is told once per foe: "The orc staggers: it's open to a
  finishing stroke!" Only a Kensei who knows the jutsu gets the line, and never about a boss.
- **Bosses are immune:** any monster whose respawn wait is more than an hour (stock
  `regenhrs` of 2 or more) can't be finished: "The dragon is too mighty to fall to a single
  stroke." Nothing is spent. In the stock data that's about 150 of 1,300 monster kinds.
  Lua reads it as `m.regenhrs`.

Messages (placeholders):

| When | Line |
|---|---|
| it lands | "You step through the orc with a single finishing stroke!" Room: "Devin cuts the orc down with a single stroke!" |
| the call-out | "The orc staggers: it's open to a finishing stroke!" |
| too healthy | "The orc isn't weak enough for a finishing stroke." |
| a boss | "The dragon is too mighty to fall to a single stroke." |

### Striking Mongoose Jutsu

Added 2026-12-12. The mongoose darts in, bites, and is gone before the snake can strike. The
Kensei stands in one room, darts through an exit into the next, cuts a foe there, and is back
where it started before the foe can answer.

| Field | Value |
|---|---|
| name / short | `striking mongoose jutsu` / `mong`; the higher form `dancing mongoose jutsu` / `dmng` (`danc` is taken) |
| level | 16 (placeholder) |
| cost | 6 Kai (placeholder) |
| how it's used | `mongoose <direction> [foe]`: `mongoose east`, or `mongoose east orc` to pick one |
| target | one foe in the adjacent room through that exit: the one named, or one at random |
| needs | a one-handed blade in hand, and not already fighting |

What it does:

1. **Darts through the exit,** as an ordinary walk with every rule a walk has: a locked door, a
   hidden or special exit, a room that refuses the Kensei, or too heavy a load stops it, and
   nothing is spent.
2. **Strikes once:** an ordinary blow at the foe, at +15 crit.
3. **Darts back** the way it came. If the way back is shut (a one-way exit, a door that closed),
   the Kensei is stuck in the foe's room, and the fight is on.
4. **The foe is angered** and comes after the Kensei, through the exit, if it can.

What it's for: **pulling.** A party waiting in a quiet room sends the Kensei to cut one monster
out of a crowded room, and that one follows it back alone. It's also an opening blow on a foe
that hasn't seen it coming.

**In a party** (decided 2026-12-12), the dart is a real walk, with the stock rules for parties:
- **The Kensei leads the party:** the party follows it, in and back, as it follows any walk.
- **The Kensei is a member:** walking off leaves the party, as it does for any member who walks
  away from the leader. It has to ask to be invited back.

**Refused before anything moves,** with nothing spent:
- no exit that way, or no foe in that room: "There is nothing to strike that way."
- the room through the exit is one where fighting isn't allowed (a safe room)
- the Kensei is already in a fight

**Dancing Mongoose Jutsu** (level 32, 12 Kai) is the higher form: the same dart in and back,
with one ordinary blow at **every foe in that room**, each with its own hit and crit roll. Then
the whole room comes after the Kensei. That's a pull of everything at once, for a party that
can take it.

Messages (placeholders):

| Who sees it | Line |
|---|---|
| the Kensei | "You dart east like a striking mongoose!" then the blow's line, then "You dart back the way you came." |
| the room left | "Devin darts east!" and later "Devin darts back in from the east." |
| the foe's room | "Devin darts in from the west, strikes, and is gone!" |
| stuck in the foe's room | "The way back is shut!" |
| Dancing Mongoose | "You dance through the room like a mongoose among snakes!" then each blow's line |

#### Built with

Nothing new: the shared [Lua movement design](https://github.com/jyurkiw/silvermere-lua/blob/main/design/lua-movement.md)
in silvermere-lua is in, its primitives in the engine and its friendly calls in commons
(the Sohei's Typhoon uses them too).

- **The command:** `mongoose <direction> [foe]` (min. `mong`), a pack command. The stock
  `INVOKE` looks for its target in the caster's own room and the `cast` hook doesn't see the
  words typed, so `invoke mong east orc` can't work; `invoke mong` alone answers with the
  usage. The jutsu is still a spell in the Kensei's book, so it's learned at its level and
  listed by `jutsu`; the command checks the book (`p:has_spell`) and spends the Kai
  (`p:add_mana`).
- **Looking before the dart:** `sm.room.exits(map, room)` gives the room through the exit,
  `sm.room.monsters(map, room)` who's there, and `commons.walk.way_back(from, to)` the exit
  back. No foe, a safe room, or no way back: refused, nothing spent.
- **The dart:** `commons.walk.player(p, dir)`, the same path as a typed move, with every
  check and room hook a walk has, answering whether the player went and why not. A member who
  walks off leaves the party, and a leader's followers step after it. (`sm.room.move` is a
  teleport, which skips the exit's rules and the party, so it won't do.) A command runs at
  the Action tier, so the walk is made at once.
- **The blow:** `p:extra_blow{ target = m, crit_add = 15 }`; Dancing Mongoose makes one at each
  foe.
- **The foe follows:** `m:anger(p)`.
- **Back:** `commons.walk.player(p, back)`.

Tests on the fixture worlds: a dart through an open exit and back; refused by a locked door, an
empty room and a safe room, with nothing spent; stuck when the way back is one-way; the struck
foe follows; a leader's party follows it in and back; a member who uses it leaves the party;
Dancing Mongoose strikes each foe once.

## What it's built on

Behaviour changes come from an engine hook plus Lua in the pack, never hard-coded. Everything
below is built: the engine pieces on silvermere-lua's stacked `engine/*` branches, commons on
silvermere-modules' `commons/*` branches, none merged yet. The pack lists
`depends = [{ name = "commons", source = "jyurkiw/silvermere-modules:systems/commons" }]` and loads it with `sm.require('packs.commons.commons')`.

| Need | Engine (hook or primitive) | commons |
|---|---|---|
| Kensei learn only jutsu, Mystics never do | `learns_power(player, spell)` in `update_kai_powers`: `false` keeps a power from a class | - |
| Quick Draw Jutsu goes first | `round_order(player)`, asked before the medium cycle walks the players: higher goes first | - |
| `jutsu` lists the book | `p:book()`, the book as POWERS lists it (read-only) | `commons.powers.show(p, 'jutsu')` |
| The Mongoose's dart | `p:walk(dir)`, `sm.room.exits`, `sm.room.monsters` | `commons.walk.player`, `commons.walk.way_back` |
| Finishing Stroke leaves bosses alone | `m.regenhrs`, the monster's respawn wait | - |

Already there before: `can_use` (weapons), `fighter` (Quick Draw Jutsu's crit), `cast` (to make
the invoke free of blows), `round_tick` (to reset per-round counts), `blow`, `p:extra_blow`,
`m:anger`.

## Questions

1. **Quick Draw Jutsu's crit bonus**: +20 on the first blow, flat. Should it rise with level?
2. **Dodge 25** is the Mystic's and Ninja's value; the sim may want it moved, since the Kensei
   also has fighting 5.
3. **200% experience** is a guess, for the sim to settle.
4. **Does the Mongoose come back?** As written it darts back after the blow (a pull). Or it
   stays in the foe's room and the fight starts there (a charge)?

## Decisions

1. Fighting 5, Critical 10, one-handed edged weapons (swords, daggers, knives; no axes) and the
   Newhaven club, Kai magery: as asked.
2. Leather armour only, at every level, with Dodge 25 instead; no stealth; no martial arts,
   just the crit bonus (2026-12-08).
3. The resource is called Kai on screen, as the stock game calls it (2026-12-08).
4. HP 4-8 a level, the Ninja's (2026-12-08).
5. Class number 18, record weapon `Any 1-H` narrowed by `can_use`, armour `Studded Rigid Leather`.
6. `jutsu`/`jut` list the powers (`commons.powers`); `powers` still works.
7. Quick Draw Jutsu: level 2, 1 Kai, first next round, +20 crit on the first blow (placeholder).
   Invoking it costs none of the round's blows (2026-12-08).
8. The four blades as the table, at the request's ratios, except the tachi, raised to 5-15
   (2026-12-08); none beats the katana, so no cascade; backstab penalties keep the ninjato the
   better Ninja weapon. The long sword is named `tachi` (2026-12-08).
9. Kurogane's Forge, west of 1/355, exit east back.
10. Every jutsu is named "<English name> Jutsu" (Quick Draw Jutsu, Striking Mongoose Jutsu, ...),
   since the game is in English (2026-12-12).
11. Returning Blade Jutsu costs more Kai than comes back while it lasts, for its power: 6 Kai for
   90 seconds (2026-12-12). Costing more than comes back is a counter-balance for really
   powerful forms and jutsu, not a general rule (2026-12-13).
12. Swallow's Return Jutsu: a crit is followed by a crit. Sundering Cut Jutsu: every blow of the
   next round. Finishing Stroke Jutsu: instant, a call-out at 20%, and bosses (a respawn wait
   over an hour) immune (2026-12-12).
13. Flowing Water Jutsu stays as written: 15% cheaper blows and nothing more (2026-12-13).
14. Built on the commons pack: the engine keeps only hooks and primitives, and the jutsu list
   and the Mongoose's walks are commons calls (2026-12-13).
