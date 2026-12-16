# Armsman debug feeds

What the Armsman's debug lines mean, line by line. To see them, install the `debugger` pack (see the book's chapter *The debugger*) and, as an operator, type `#debug on armsman [level]`. Every line has this form:

```text
[dbg] armsman.<feed> <level>: <text>
```

- **`[dbg]`** is the tag that marks a debug line, for a client to match. A line longer than 79 columns is split, and every piece starts with `[dbg]`.
- **`armsman.<feed>`** is the pack and the feed the line came from.
- **`<level>`** is `info` for decisions, or `trace` for the numbers behind them.

The numbers come from `armsman.lua`. Those marked *setting* can be changed in the pack's settings:

| Name | Default | Meaning |
|---|---|---|
| `M.CHANGE_ROUNDS` | 5 | Rounds after a change of tactic before another. |
| `M.GENERAL` (*setting* `general_cooldown`) | 6 | Rounds after any maneuver before another maneuver or a change of tactic. |
| `COOLDOWNS` | strike 18, kick 12, stomp 12, throw 12, sweep 24 | Each maneuver's own cooldown in rounds. Stomp is 1 less under Threatening. |
| `STOMP_DRAW` (*setting* `stomp_draw`) | 50 | The draw a Stomp adds to a monster's choice of the Armsman. |
| `THREATEN_SHARE` (*setting* `threaten_share`) | 25 | Points Threatening adds to the Armsman's share of the attacks. |
| `M.THROW_DAMAGE` (*setting* `throw_damage`) | 100 | Percent THROW adds to a thrown weapon's damage. |
| `M.MJOLNIR_EXTRA`, `M.GAVEL_EXTRA` | 3, 4 | Extra rounds of cooldown after throwing Mjolnir or the Gavel. |
| `M.BURN_ROUNDS` | 5 | Rounds the Gavel's target burns. |

## `armsman.tactic`

### info: changed

```text
Kasimir: Balanced -> Aggressive, no change for 5 rounds
```

The Armsman took up a new tactic. The next change is refused for `M.CHANGE_ROUNDS`.

### info: refused

| Line | Why |
|---|---|
| `Kasimir refused Destroyer: level 10 < 25` | The tactic opens at a higher level. |
| `Kasimir refused Precise: a second maneuver charge is recovering` | A tactic that doubled a maneuver's charges is held while the second charge recovers. |
| `Kasimir refused Defensive: 3 rounds of the change wait left` | The wait after the last change of tactic, or after a maneuver, isn't over. |
| `Kasimir refused Defensive: shield rule (need)` | The tactic needs a shield (`need`), or forbids one (`forbid`). |

### info: gear fall-back

```text
Kasimir: Precise -> Balanced, the gear broke its shield rule (forbid)
```

A shield was put on or taken off, breaking the tactic's rule, so the Armsman falls back to Balanced.

## `armsman.maneuver`

### info: used

```text
Kasimir kick: charge 1 of 1, recovers in 12 rounds (+0), general 6
```

| Part | Meaning |
|---|---|
| `charge 1 of 1` | The charge used, and how many the maneuver has. It has 2 under the tactic that doubles it: Destroyer for Strike, Throw and Sweep, Aegis for Kick and Stomp. |
| `recovers in 12 rounds` | When that charge is ready again. |
| `(+0)` | Extra rounds added: 3 for Mjolnir, 4 for the Gavel. |
| `general 6` | Rounds before any other maneuver, or a change of tactic. |

```text
Kasimir kicks giant rat: its hit chance -20 for 1 round
```

The Kick landed: the monster's blows have 20 less hit chance until the next round.

```text
Kasimir throw: nothing done, charge 1 given back
```

The maneuver did nothing (no foe, nothing to throw), so the charge comes back and there's no general cooldown.

### info: refused

| Line | Why |
|---|---|
| `Kasimir refused sweep: level 8 < 10` | The maneuver opens at a higher level. |
| `Kasimir refused kick: general cooldown, 6 rounds left` | Another maneuver was used too recently. |
| `Kasimir refused kick: no charge ready, 7 rounds to the next` | Every charge is recovering. The number is the soonest one. |

### trace: after each round

```text
Kasimir after the round: kick 11/0; general 5, tactic wait 5
```

The cooldowns left once a round has ticked. Shown only while something is counting down.

| Part | Meaning |
|---|---|
| `kick 11/0` | Rounds left on charge 1 and charge 2. Only maneuvers with a charge recovering are listed; `all charges ready` if none are. |
| `general 5` | Rounds left before another maneuver. |
| `tactic wait 5` | Rounds left before a change of tactic. |

## `armsman.combat`

### trace: every blow involving an Armsman

```text
Kasimir attack giant rat -> Aggressive (own blow): energy 400 dmg 2-8 crit 5 hit+0 | dv 10 dr 0 => energy 333 dmg 2-8 crit 10 hit+0 | dv 10 dr 0
```

| Part | Meaning |
|---|---|
| `Kasimir attack giant rat` | The attacker, the kind of blow (the engine's move: `attack`, `bash`, `smash` and so on), and the defender. |
| `-> Aggressive` | The Armsman's tactic. |
| `(own blow)` / `(against)` | The Armsman is attacking, or being attacked. |
| left of `=>` | The blow's numbers before the tactic: energy cost, damage range, critical chance, hit-chance adjustment, then the defender's defence value and damage reduction. |
| right of `=>` | The same numbers after the tactic, and after a Kick's −20 if the attacker is off balance. |

What each tactic changes:

| Tactic | Own blow | Against |
|---|---|---|
| Aggressive | 20% faster, crit +5 | the shield's AC and DR taken off |
| Defensive | 10% slower, crit 0 | the shield's AC and DR added |
| Precise | hit +50, min damage +20%, max damage −10% | — |
| Counter Attack | — | dv −5, dr −10 |
| Tranquil | hit +5, 5% faster, damage +5%, crit +5 | dv +5, dr +10 |
| Destroyer | hit +20 | — |
| Aegis | — | the attacker's hit −10 |

```text
giant rat is off balance: hit -20
```

A Kick from earlier this round is cutting the monster's hit chance.

### info and trace: tactic effects

```text
Kasimir Aggressive shield roll 37 vs 61 (10 x dr 1 + ac 6)
Kasimir bowls giant rat over
```

Under Aggressive, once a round, the shield can knock the foe down. The `trace` line is the roll (1 to 100) and what it must be at or under. The `info` line says it worked.

```text
Kasimir counters giant rat (25%): hit -10, crit +10
```

Under Counter Attack, a blow that reached the Armsman got a counter-blow back (25% chance, once a round), with 10 less hit chance and the Armsman's level added to the critical chance.

### info: Strike and Sweep

```text
Kasimir Strike on giant rat: 3 blows traded, 74 rolled, 61 dealt
Kasimir Strike on giant rat misses (3 blows traded)
```

A readied Strike took the round. `3 blows traded` is the blows the round would have had. `74 rolled` is the damage before armour: a critical roll, the better of two with 2 or more blows, plus one ordinary roll per blow after the second. `61 dealt` is the damage after armour.

```text
Kasimir Sweep at 3 foes
```

A readied Sweep took the round: one blow at each of the monsters here.

## `armsman.threat`

```text
giant rat choosing among 2 players: Kasimir Threatening took it, draw 1000
giant rat turns on Kasimir (Threatening)
```

A monster is choosing whom to attack. Shown when the Armsman fights Threatening or has just Stomped.

| Part | Meaning |
|---|---|
| `among 2 players` | The players in the room. Threatening needs at least 2. |
| `Threatening took it` | Threatening's roll succeeded: the monster attacks the Armsman for certain (draw 1000). `missed` means the game's own odds stand. |
| `draw 1000` | What the Armsman adds to the monster's choice. A Stomp adds `STOMP_DRAW` (50) on top. |

The `info` line appears only when Threatening took the monster.

## `armsman.throw`

```text
Kasimir could throw throwing knife (item 9000): min+max 12
Kasimir throws throwing knife (item 9000, 4-8) at giant rat
```

The `trace` lines list each thrown weapon in the pack that a plain THROW considered, with min + max damage; the highest wins. Mjolnir and the Gavel are never considered: they must be named. The `info` line is the one thrown, with its damage range.

| Line | Meaning |
|---|---|
| `Kasimir: no thrown weapon named rope` | THROW ROPE, and nothing tagged `thrown` starts with that name. |
| `Kasimir: nothing tagged thrown in the pack` | A plain THROW with nothing to throw. |
| `giant rat burns for 5 rounds` | The Gavel landed and set the monster burning. |
| `giant rat burns for 19, 4 rounds left` (trace) | A round of the Gavel's burn: the damage dealt (15 to 25 before resistance), and the rounds left. |
