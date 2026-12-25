# Parties to test

One TOML file is one party, and as many changed copies of it as you like to compare.

```sh
export SILVERMERE_DB=C:/path/to/silvermere.db MUDPLAY=C:/path/to/MudPlay
balance walk parties/classes.toml                       # all of it, on every core
balance walk parties/classes.toml --levels 8 --nights 5 # a quick look
balance walk parties/classes.toml --loop "Elder Grove Darkwood Ring Loop" --levels 14,16,18
```

| File | What it asks |
|---|---|
| `classes.toml` | How does each default class do in a party of three? Warrior, Cleric and Warlock, with one of them swapped |
| `armor.toml` | What is heavy armor worth? The same three, and only what one of them may wear changes |
| `crowd.toml` | At how many monsters is an area spell worth its mana? |
| `warlock.toml` | What is chainmail worth to a Warlock? |
| `level20.toml` | What is the attack spell of level 20 worth to a caster? |
| `four.toml` | Does the tool agree with a party that was really played in the Elder Grove? |
| `five.toml` | A full party with its finds, and a sample of what can be set |
| `five-at-8.toml` | The same five two levels earlier, with the sword they had then |

## The file

```toml
name = "Classes"
loop = "Caverns Under Black House"   # a stock loop of MudPlay, by its name
levels = [6, 8, 10]
nights = 25                          # may be left out, as may all below
hours = 8
packs = ["war_mage"]                 # for a class or a thing of a pack
# rooms = ["old_trade_road:larder"]  # a loop through a pack's own rooms, as `pack:room id`; the way
                                     # between two is found, and `loop` is then only its name
money = 900                          # gold a head

[[member]]                           # one for each; the first one leads
class = "Warrior"

[[swap]]                             # the party again, with one of them changed
out = "Warrior"                      # who
in = ["Paladin", "Ranger"]           # for whom: a party for each
```

A `[[swap]]` can also set anything a member can. Without `in`, the class stays, and only that changes: `out = "Mage"` and `armor = "plate"`. Somebody swapped in doesn't take over what was set for the one they replace.

## A member

Only `class` is needed. What you leave out follows [`defaults.toml`](../defaults.toml).

| Setting | |
|---|---|
| `race = "Dwarf"` | |
| `level = -2` | two levels behind the party. Without the minus, a level of its own |
| `stats = "str+hea+agi"` | where the points go, ten at a time in turn. `"str>hea"` fills one before the next |
| `weapon = "battle axe"` | something found: it costs nothing, and is always used |
| `wears = ["bone charm"]` | more finds. The rest is bought, as usual |
| `shield = true` | a shield, and a weapon that leaves a hand for it |
| `armor = "plate"` | what if its class could wear this? `robes`, `padded`, `leather`, `chain`, `scale` or `plate` |
| `backstab = false` | opens with a backstab, or doesn't |
| `spells = "crowd"` | strikes by hand and saves its mana: spells at a crowd, and a bolt when the mana is full anyway. Or `"all"`, or `"none"` |
| `crowd = 5` | the least monsters `spells = "crowd"` throws an area spell at |
| `wait_for_mana = true` | the party stops for its mana |
| `slow = true` | a leader carrying so much that it walks slowly |
| `rest_below`, `rest_mana_below`, `heal_below`, `bless_above`, `run_below` | in percent, as in `[rules]` |

Two things of one name: give the item's number instead, `weapon = 361`.

A name or a setting that's misspelled stops the run and is named.

## What comes out

For each level and party: experience a night for them all together, how that compares with the party as it stands, gold and laps; and for each member its experience, how many nights it lasted, how long it was attacked, and its backstabs. `>` marks whoever is under test. Every single night is in `results/nights-<name>.csv`.

Whoever has lasting spells first tries eight nights each way, on dice of their own: all of them on itself, only the cheap ones, and those with blessings for the others. It plays the nights that count in the way that paid the party most. What it tried is in `results/tried-<name>.txt`.

Each night has a world of its own, and night 7 starts from the same dice for every party. So the same command gives the same answer again, whatever `--threads` says.
