# War Mage debug feeds

What the War Mage's debug lines mean, line by line. To see them, install the `debugger` pack (see the book's chapter *The debugger*) and, as an operator, type `#debug on war_mage [level]`. Every line has this form:

```text
[dbg] war_mage.<feed> <level>: <text>
```

- **`[dbg]`** is the tag that marks a debug line, for a client to match.
- **`war_mage.<feed>`** is the pack and the feed the line came from.
- **`<level>`** is `info` for decisions, or `trace` for the numbers behind them and for the checks that change nothing.

The numbers come from `war_mage.lua`:
- **`M.SUCCESS_OFF = 10`:** a cast that succeeds costs one blow less 10%.
- **`M.FAIL_OFF = 70`:** a cast that fails costs one blow less 70%.
- **`M.CAST_CAP = 98`:** the cast chance never goes past 98.

## `war_mage.spellstrike`

Spellstrike: whether an auto-combat cast goes through the weapon, and what it costs.

### info: triggered

```text
King channels magic missile at orc rogue: energy 332 (failed 110) of a 369 blow
```

| Part | Meaning |
|---|---|
| `King channels magic missile at orc rogue` | Spellstrike triggered: the auto-combat cast at the monster goes through the weapon, in place of the round's first blow. |
| `of a 369 blow` | One swing of the wielded weapon costs 369 energy. The costs before it are worked out from this. |
| `energy 332` | What the cast costs if it **succeeds**: the blow less 10%. 369 × 90 ÷ 100 = 332, rounded down. |
| `(failed 110)` | What the cast costs if it **fails**: the blow less 70%. 369 × 30 ÷ 100 = 110. |

The line is logged before the cast is rolled, so it gives both prices. The engine then rolls the cast and charges one of them, and the rest of the round's energy goes to ordinary swings, at the blow cost each. Out of the round's 1000 energy:
- **The cast succeeds:** 1000 − 332 = 668 is left, enough for one more swing.
- **The cast fails:** 1000 − 110 = 890 is left, enough for two more swings.

### trace: the chance and the speed bonus

```text
chance 73 + diff 0, fast bonus 0: 0 to the cast, 0 to the blows
```

| Part | Meaning |
|---|---|
| `chance 73` | The War Mage's spellcasting (`p.spellcast`). |
| `+ diff 0` | The spell's difficulty, added to the chance. |
| `fast bonus 0` | The critical-chance bonus a fast weapon would have given the round's first blow. |
| `0 to the cast` | The part of the bonus added to the cast chance, as far as the 98 cap allows. |
| `0 to the blows` | The rest of the bonus, which stays with the blows after the cast. |

The bonus goes to the cast first. Whatever the cast took is cut from the critical chance of the blows that follow (the `round` feed).

### info: refused

```text
King: mana 3 < 5 for magic missile, melee from now
```

The War Mage didn't have the spell's mana (3 of the 5 needed). The player is told "You do not have enough mana to cast that spell.", and the fight goes on as melee.

```text
King: no Spellstrike, melee until CAST is typed
```

After a mana shortage the fight stays melee, even once mana is back, until the player types CAST again.

```text
King typed CAST: Spellstrike is back
```

The player typed CAST after a shortage, so Spellstrike can trigger again.

### trace: casts left as stock

```text
King cast 8: stock (auto false, at monster, weapon 461)
```

The cast went through the stock rules, not Spellstrike. The values in brackets say why:

| Value | Spellstrike needs |
|---|---|
| `auto false` | An auto-combat cast. A typed cast (the one that starts a fight) is `false`. |
| `at monster` | A cast at a monster. `room` or a player is stock. |
| `weapon 461` | A weapon wielded. `0` means unarmed, which is stock. |

```text
King cast fireball: stock, not a single-target attack spell
```

The spell isn't one Spellstrike takes: it must be an auto-combat spell aimed at one target, cost energy, and do damage.

## `war_mage.gear`

### info: refused

```text
King refused large round shield: no shield
```

War Mages can't wear an item that goes in the off hand.

### trace: every check

```text
King may wear item 461 (Weapon)
```

Each wear or wield check that the War Mage rules allow, with the item number and its worn location.

## `war_mage.round`

Only `trace`. It shows the critical-chance cut on the blows after a Spellstrike that took part of the speed bonus. A Spellstrike that took none sets no cut, and there are no lines.

```text
King blow: crit 12 - 4 = 8 (the cast took that much)
```

One blow after the cast: its critical chance was 12, the cast had taken 4 of the speed bonus, so the blow rolls at 8.

```text
King: crit cut of 4 cleared
```

The round is over and the cut is gone. The next round's blows get their full bonus again.
