# Players

A player handle, `p` in these entries, is given to most [hooks](../hooks.md). Its fields are read-only: change a player through the methods.

## Finding players

### `sm.players()`

A list of everyone in the game. **Tier:** any.

```lua
sm.on('round_tick', function()
  for _, p in ipairs(sm.players()) do
    if p.hp < p.maxhp // 4 then p:tell('You are badly hurt!', 'red') end
  end
end)
```

`//` divides and drops the remainder, so `p.maxhp // 4` is a quarter of their hit points, as a whole number.

### `sm.player(id)`

The handle for a player's session id, `p.id`. The id is good for one login: it's for keeping a player in a table of your own, `waiting[p.id] = true`, not for saving. **Tier:** any.

### Telling a player from a monster

`fighter`, `blow` and the roll hooks fire for monsters' blows too, so `attacker` may be either. Only a player has a `class`:

```lua
sm.on('blow', function(attacker, defender, b, move)
  if attacker.class == nil then return end   -- a monster's blow
end)
```

## Fields

| Field | What it is |
|---|---|
| `id` | Their session, for this login only |
| `name`, `full_name` | First name; first and last |
| `level`, `exp` | Level and experience |
| `class`, `class_name` | The class's number and its name |
| `race` | The race's number |
| `hp`, `maxhp` | Hit points now and at most |
| `mana`, `maxmana` | Mana, or Kai for a Kai class |
| `energy`, `maxenergy` | Combat energy left this round, and a round's worth |
| `map`, `room` | Where they are |
| `str`, `int`, `wil`, `agi`, `hea`, `cha` | Strength, intellect, willpower, agility, health, charm |
| `evil` | Evil points |
| `weapon` | The wielded weapon's item number, 0 for none |
| `spellcast` | Their spellcasting |
| `target` | The monster id they are in auto-combat with, or `nil`. `sm.monster(p.target)` is its handle |
| `his` | `his`, `her` or `its`, for your own lines |
| `sysop` | `true` for the sysop and game operators |

Every field is `nil` once the player has left.

## Telling them things

### `p:tell(text, colour)`

One line to the player. **Tier:** any.

| Argument | What it is |
|---|---|
| `text` | The line. |
| `colour` | `'red'`, `'yellow'`, `'green'`, `'cyan'` or `'white'`, or nothing for the usual. Any other is an error. |
| `{ tag, colour }` | In place of a colour: `p:tell('spawned', { tag = 'dbg', colour = 'cyan' })` starts the line with `[dbg] ` for a client's triggers to match. A tag is 1 to 16 lower-case letters, digits and `_`. |

### `p:say_room(text, colour)`

One line to everyone *else* in their room. Pair it with `p:tell` so both sides see something. **Tier:** any.

```lua
p:tell('You raise your shield.')
p:say_room(p.name .. ' raises ' .. p.his .. ' shield.')
```

To reach a room the player isn't in, use [`sm.room.tell`](rooms.md#smroomtellmap-room-text-colour-opts).

## Items, coins and experience

### `p:carries()`

A list of the item numbers in their pack. **Tier:** any.

### `p:wearing(location)`

The item number worn at `location` (`'Head'`, `'OffHand'`, ...), or `nil`. A location the game doesn't have is an error. **Tier:** any.

### `p:give(item)`

Gives one copy of an item.

- **Returns** where it went: `'pack'`, `'floor'` when the pack was full, or `'none'` when nothing was given (a limited item with no copy free, or no such item).
- **Tier:** Action.

```lua
local where = p:give(sm.id.item('throwing_axe'))
if where == 'floor' then p:tell('Your pack is full. The axe falls at your feet.') end
```

Nothing is said to the player, so the script tells them.

### `p:give{ gold = 5, silver = 2 }`

Gives coins: any of `copper`, `silver`, `gold`, `platinum` and `runic`, whole numbers.

- **Returns** `'pack'` when they could carry it all, or `'floor'` when some fell. The dearest coins go in the purse first.
- **Tier:** Action. Nothing is said to the player.

### `p:take(item, count)`

Takes up to `count` copies (1 when left out) from the pack, then the key ring. An item they were wearing comes off when the last copy goes.

- **Returns** how many it took, from 0.
- **Tier:** Action.

```lua
-- three dog pelts for ten silver
sm.command{ word = 'trade', run = function(p)
  local have = 0
  for _, n in ipairs(p:carries()) do if n == PELT then have = have + 1 end end
  if have < 3 then p:tell('Come back with three pelts.') return end
  p:take(PELT, 3)
  p:give{ silver = 10 }
  p:tell('The trader counts out ten silver.')
end }
```

It counts first because `p:take(PELT, 3)` from a player with two would take both. `PELT` is an item number the pack looked up earlier.

### `p:take{ gold = 5, silver = 2 }`

Charges a price, as a shop does: any of `copper`, `silver`, `gold`, `platinum` and `runic`, whole numbers. It's the *value* that's taken. Whatever coins they have pay for it, the dearest first, and a coin is broken when they need change.

- **Returns** `true` and the coins handed over, listed as a shop lists them (`'1 platinum piece, 2 gold crowns'`), or `false` when their purse isn't worth that much. Then nothing is taken.
- A price past what a purse can count, 4,294 runic, is an error.
- **Tier:** Action. Nothing is said to the player.

```lua
sm.command{ word = 'toll', run = function(p)
  local paid, coins = p:take{ gold = 5 }
  if not paid then p:tell('The keeper looks at your purse, and then at the river.') return end
  p:tell('You hand over ' .. coins .. '.')
end }
```

### `p:add_exp(amount)`

Experience, as a kill gives it: the `You gain N experience.` line, their gang's share, and nothing for a player who must train first.

- **Returns** `true` if it was given.
- **Tier:** Action.

## Health and mana

### `p:heal(amount)`

Gives back hit points, never past the most. A player at 0 or below is dying, and isn't healed. **Returns** the points healed. **Tier:** Action.

### `p:damage{ amount, element }`

Hurts the player. `p:damage(5)` is short for `p:damage{ amount = 5 }`.

| Field | What it is |
|---|---|
| `amount` | Whole number, 0 or more. |
| `element` | `'cold'`, `'fire'`, `'stone'`, `'lightning'`, `'water'` or `'poison'`, cut by their resistance to it. Nothing cuts it when left out. |

- **Returns** the damage dealt, and whether they died.
- **Tier:** Action.
- **It says nothing,** and it can kill. Tell them what hurt them.

```lua
local dealt, died = p:damage{ amount = 8, element = 'fire' }
if dealt > 0 and not died then p:tell('The brazier burns you for ' .. dealt .. '!', 'red') end
```

### `p:resist(element)`

Their resistance to an element, in percent. 100 or more lets none through. **Tier:** any.

### `p:add_mana(amount)`

Gives back mana (Kai for a Kai class), never past the most. **Returns** what was given. **Tier:** Action.

### `p:spend_mana(amount)`

Takes mana as a spell's cost would. **Returns** `true`, or `false` with nothing taken if they have too little. **Tier:** Action.

```lua
if not p:spend_mana(6) then p:tell('You lack the mana.') return end
```

## Spells on them

### `p:has_spell(spell)`

The rounds a lasting spell has left on them, or `nil` if it isn't on them. `spell` is its number. **Tier:** any.

### `p:end_spell(spell)`

Ends a lasting spell as its last round would, with its ending line. **Returns** whether they had it. **Tier:** Action.

### `p:book()`

Their spellbook, in the order SPELLS and POWERS list it. **Tier:** any.

- **Returns** a list of `{ spell, level, cost, short, name }`, and `true` if theirs is a Kai class.
- To *show* a list as the game does, use [`commons.powers`](commons.md#commonspowers).

## Combat

### `p:extra_blow{ ... }`

Makes one more weapon blow now, outside the round.

| Field | What it is |
|---|---|
| `target` | The monster to strike (required): a handle. |
| `weapon` | The item number to strike with. Their own weapon when left out. |
| `hit_pct` | Changes the hit chance by this percent of itself: `-20` makes 50 into 40. |
| `damage_pct` | Changes the damage range by this percent. |
| `crit_add` | Added to the critical chance. 1000 makes every hit a critical. |
| `dealt_pct` | The share of the damage the monster takes: 25 is a quarter. 0, or left out, is all of it. |

- **Returns** `{ outcome, damage, killed, critical }`. `outcome` is `'hit'`, `'miss'`, `'dodged'` `'nodamage'` (the armour stopped it), or `'none'` when the monster isn't in their room or is already dead, so no blow was made.
- **Tier:** Action.
- For a flat chance to hit, use [`commons.combat.extra_blow`](commons.md#combatextra_blowp-opts).

```lua
-- Sweep: a weak blow at every monster in the room, in place of the round
sm.on('swing', function(p, m, n)
  if n ~= 1 or not sm.session(p).sweeping then return end
  for _, other in ipairs(p:monsters_here()) do
    p:extra_blow{ target = other, damage_pct = -50 }
  end
  return false
end)
```

`n` is which blow of the round this is, so the sweep happens once, before the first. Returning `false` from `swing` ends the round, which makes the sweep replace it.

### `p:counter{ ... }`

The same blow with the same fields, made when the monster's current attack is over. It works at the Blow tier, so a `blow` hook can answer a miss with it. **Returns** nothing: its result goes to the [`counter`](../hooks.md#combat) hook.

### `p:set_mod(name, value)` and `p:mod(name)`

Sets or reads a standing change to a character. There is one: `'resist'`, percent added to their resistance to every element of attack spells.

- **`set_mod`** replaces the last value, from -100 to 100; 0 takes it away. **Tier:** Action.
- **`mod`** returns the value, 0 when unset. **Tier:** any.

## Who is with them

### `p:monsters_here()`

Handles for the monsters in their room, pets included. For only the wild ones, use [`sm.room.monsters`](rooms.md#smroommonstersmap-room). **Tier:** any.

### `p:group()`

The players in their group, leader first; just the player when they're alone. It counts who follows the leader, wherever they are, so check `other.map` and `other.room` for those present. **Tier:** any.

### `p:pets()`

Handles for the monsters they own. See [Pets](monsters.md#pets). **Tier:** any.

## Moving them

### `p:walk(direction)`

Walks them through an exit as if they had typed it, with every check and line, but at once.

- **`direction`** is `'north'`, `'ne'`, `'up'`, ...
- **Returns** `true` and the way they went, or `false` and why not: `'held'`, `'no_exit'`, `'heavy'`, `'closed'`, `'locked'`, `'refused'` (a rule of the exit, or a room hook) or `'gone'`. They have already been told the usual line.
- **Tier:** Action. It's an error in a `before_enter` or `before_exit` hook. In a blow's hook, use [`commons.walk.player`](commons.md#walkplayerp-dir-opts).

To put someone in a room with no exit to it, use [`sm.room.move`](rooms.md#smroommovemap-room-p).
