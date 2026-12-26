<!-- Written by reference/generate.rs from reference/source. Don't edit it here: see reference/README.md. -->

# `fighter`

Runs before each blow is rolled, and lets you change the numbers it's rolled from.

```lua
sm.on('fighter', function(attacker, defender, a, d, move)
  -- change a and d
end)
```

**Tier:** Blow: 10,000 instructions, and you may only read, change `a` and `d`, and tell players things. For anything more, use `sm.after_blow`.

## Example

### Make a player's blows sure and strong

```lua
sm.on('fighter', function(attacker, defender, a, d, move)
  if attacker.number then return end    -- a monster's blow
  a.hit_pct = a.hit_pct + 900
  a.mindmg, a.maxdmg = a.mindmg + 5, a.maxdmg + 5
end)

sm.command{ word = 'whistle', run = function(p)
  sm.room.spawn(p.map, p.room, { monster = sm.id.monster('practice:wolf') })
end }
```

What Ann sees:

```text
> whistle
grey wolf just arrived from the north.
> attack wolf
*Combat Engaged*
[a round passes]
You whap grey wolf for 8 damage!
[a round passes]
You beat grey wolf for 12 damage!
You beat grey wolf for 14 damage!
You gain 20 experience.
*Combat Off*
```

<details>
<summary>Line by line</summary>

- `if attacker.number`: only a monster has a `number`, so this leaves monsters' blows alone.
- `a.hit_pct + 900` asks for ten times the chance, which stops at the most there is, 99%.
- `a.mindmg + 5, a.maxdmg + 5` adds 5 to every hit.

</details>

## Parameters

- **`attacker`** (`Player` \| `Monster`): Who strikes.
- **`defender`** (`Player` \| `Monster`): Who is struck at.
- **`a`** (`Fighter`): The attacker's numbers, to change.
- **`d`** (`Fighter`): The defender's numbers, to change.
- **`move`** (`'attack'` \| `'backstab'` \| `'bash'` \| `'smash'` \| `'punch'` \| `'kick'` \| `'jumpkick'`): The kind of blow. A monster's is always `'attack'`.

### Fields of `a` and `d`

| Field | Type | What it is |
|---|---|---|
| `av` | `integer` | Attack value. Counts for the attacker. |
| `dv` | `integer` | Defence value. Counts for the defender. |
| `defalign` | `integer` | Defence against the foe's alignment, added to `dv`. Counts for the defender. |
| `dr` | `integer` | Damage resistance in tenths: 25 takes 2 off each hit. Counts for the defender. |
| `energy` | `integer` | The energy the blow costs, 1 or more. Counts for the attacker. |
| `mindmg` | `integer` | The least a hit does, 0 or more. Counts for the attacker. |
| `maxdmg` | `integer` | The most a hit does, raised to `mindmg` if it's under it. Counts for the attacker. |
| `dodge` | `integer` | Dodge rating. Below 0, it's a chance to be caught off guard instead. Counts for the defender. |
| `crit` | `integer` | Critical chance in percent. Over 40, only a third of the rest counts. 0 for a monster unless you set it. Counts for the attacker. |
| `defmod` | `integer` | Added to the attacker's `av` when they roll to hit, so above 0 it makes this fighter easier to hit. Counts for the defender. |
| `hit_pct` | `integer` | A change to the final chance to hit, in percent of it: 50 makes 40% into 60%. 0 to start with. The result stays between 10% and 99%. Counts for the attacker. |
| `fast_bonus` | `integer` | How much of `crit` came from a fast weapon. Changing it does nothing. |

## Return value

Nothing: what your function returns isn't read. Change `a` and `d` in place.

## How it works

- **It runs for every blow in the game:** players', monsters' and pets'. Check `attacker` first, and leave early. A monster's handle has a `number`, its kind, and a player's doesn't.
- **Each side has all the fields, but each field counts for one side only.** `a.dv` or `d.maxdmg` changes nothing.
- **Every `fighter` hook gets the same `a` and `d`,** in the order they were registered, and sees what the last one did. So add to a field (`a.av = a.av + 10`), or you undo another pack's work.
- **Nothing carries over.** Both sides are worked out afresh for the next blow.
- **The move's own changes come after yours.** A bash or a smash adds to the damage and never criticals, whatever `crit` says.
- **It isn't a count of blows.** It also runs for a blow the attacker turns out not to have the energy for, which is never struck. To act on blows that happened, use `blow` or `struck`.

## Common mistakes

### Leaving a fraction in a field

The fields are whole numbers. One left as 20.5 is ignored without a word, and the blow is rolled from the old number. Round it: `a.maxdmg = a.maxdmg * 3 // 2`. The second example shows it.

### Setting `a.damage`

There's no such field, and nothing has been rolled yet. Set `mindmg` and `maxdmg`, or change the damage once it's rolled with `damage_roll` or `blow`.

### Asking a handle for a field it hasn't got

`attacker.is_player` doesn't exist, and a missing field is `nil`, not an error. A hook that starts `if not attacker.is_player then return end` never does anything. Use `attacker.number`.

## More examples

### What a fraction does

```lua
local half = false

sm.on('fighter', function(attacker, defender, a, d, move)
  a.hit_pct = 900
  if not half then
    a.mindmg, a.maxdmg = 3, 3
  else
    a.mindmg, a.maxdmg = 20.5, 20.5    -- wrong: ignored
  end
end)

sm.command{ word = 'whistle', run = function(p)
  sm.room.spawn(p.map, p.room, { monster = sm.id.monster('practice:wolf') })
end }
sm.command{ word = 'half', run = function(p)
  half = true
  p:tell('Now with halves.')
end }
```

What Ann sees:

```text
> whistle
grey wolf just arrived from the north.
> attack wolf
*Combat Engaged*
[a round passes]
You whap grey wolf for 3 damage!
> half
Now with halves.
[a round passes]
You beat grey wolf for 7 damage!
You beat grey wolf for 9 damage!
```

<details>
<summary>Line by line</summary>

- With `3, 3` every hit does 3.
- With `20.5, 20.5` they do neither 20 nor 21, but whatever the weapon rolls: the fraction was never read.

</details>

## See also

`blow`, `hit_roll`, `crit_roll`, `damage_roll`, `dodge_roll`, `struck`
