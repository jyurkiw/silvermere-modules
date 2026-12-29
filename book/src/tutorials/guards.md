# Monsters that protect each other: the goblin warlock

In the corn maze off the Old Trade Road, a goblin warlock stands at the back of its camp and throws
lightning. Attack it while a goblin tribesman is in the room and the tribesman takes the attack
instead:

```text
>attack warlock
goblin tribesman moves to protect goblin warlock
*Combat Engaged*
```

This chapter does that twice: once with one line, using the game's own rule, and once in Lua, so you
can change the rule. You'll use:

- the `Guarded` ability
- the `before_attack` hook, which can move an attack to another monster or refuse it

Read [Monsters from scratch](monsters.md) first. The warlock is
`monsters/old_trade_road_monsters/monsters/maze/goblin_warlock.json`. The Lua version isn't in the pack, because the maze
only needs the one line. The tests run it straight from this page.

## 1. The one-line way

```lua
M.WARLOCK = monsters.build_monster {
    id = 'goblin_warlock', name = 'goblin warlock',
    -- ... its hit points, attacks and the rest ...
    abilities = { { name = 'Guarded', value = M.TRIBESMAN } },
}
```

- **`Guarded`** goes on the monster being protected, not on the guard.
- **`value`** is the guard's kind: its monster number, which `build_monster` returned when the
  tribesman was defined a few lines earlier.

In the pack the warlock is a JSON file, where the same line names the tribesman by its id:

```json
"abilities": [
  { "name": "Guarded", "value": "maze_goblin_tribesman" }
]
```

That's all. The stock game does this too: ordinary bandits guard the warlock bandits.

What the game then does, each time a player **starts** an attack on the warlock:

1. It looks for tribesmen in the room. With none, the attack goes ahead.
2. With several, the last one in the room's list steps in.
3. The attack goes to him, and the player reads the "moves to protect" line.
4. He and the warlock both come after the player.

> **It's asked once an attack, not once a blow.** When the tribesman dies, the fight with him is over.
> The player types ATTACK WARLOCK again, and the next tribesman steps in.

<details><summary>Which attacks count?</summary>

- **ATTACK** and its other kinds, such as KICK or BACKSTAB, when a player types them.
- **A spell typed at the warlock** that starts a fight.

These don't: a spell that hits the whole room, a lasting spell such as a curse, and any attack by a
pet or another monster. A fireball at the room still burns the warlock.

</details>

### What it can't do

There's one kind of guard. It steps in every time, for as long as there's one left. If that's the rule
you want, stop here: it's one line, and there's nothing to go wrong.

## 2. The same thing in Lua

`before_attack` runs at the same moment, just after the game's own rule:

```lua
local G = sm.require('packs.old_trade_road_monsters.monsters.maze_goblins')

sm.on('before_attack', function(player, monster, how)
  if monster.number ~= G.WARLOCK then return end
  local guard
  for _, m in ipairs(sm.room.monsters(monster.map, monster.room)) do
    if m.number == G.TRIBESMAN then guard = m end
  end
  return guard
end)
```

- **`sm.require`** loads another of the pack's files and gives you what it returned: here, the table
  with the goblins' monster numbers.
- **`player`** is whoever is attacking.
- **`monster`** is the one they're attacking. **`monster.number`** is its kind. The hook runs for
  every attack on any monster in the game, so the first line gets out of the way unless it's a
  warlock.
- **`how`** is `'attack'` or `'cast'`. This rule treats both the same, so it isn't used.
- **`sm.room.monsters(map, room)`** lists the wild monsters in a room. It leaves out players' pets,
  which matters: somebody may have charmed a tribesman.
- **`guard = m`** without a `break` keeps the *last* tribesman found, as the game does.
- **`return guard`** gives the attack to him. With no tribesman, `guard` is `nil`, and returning `nil`
  changes nothing.

What you may return:

| Return | What happens |
|---|---|
| nothing, or `nil` | the attack goes ahead |
| a monster | it takes the attack, with the game's own "moves to protect" line |
| `false` | no attack, and nothing is said |
| a string | no attack, and the player reads the string |

<details><summary>What if I return the wrong thing?</summary>

The monster has to be a wild one in the same room. A pet, a monster next door, a dead one or a
player is ignored: the attack goes ahead, and the server's log says why.

</details>

<details><summary>What if two packs both answer?</summary>

A refusal always wins. Otherwise the first monster named takes the attack.

</details>

## 3. Changing the rule

This is what the Lua is for. Here three quarters of attacks are met, by a tribesman or a huntsman,
whichever has the most hit points, and each of them does it twice at most:

```lua
local G = sm.require('packs.old_trade_road_monsters.monsters.maze_goblins')

local GUARDS = { [G.TRIBESMAN] = true, [G.HUNTSMAN] = true }
local CHANCE = 75
local TIMES = 2

local stepped = {}    -- [a guard's id] = how often it has stepped in

sm.on('before_attack', function(player, monster)
  if monster.number ~= G.WARLOCK then return end
  if math.random(100) > CHANCE then return end
  local best
  for _, m in ipairs(sm.room.monsters(monster.map, monster.room)) do
    local willing = GUARDS[m.number] and (stepped[m.id] or 0) < TIMES
    if willing and (best == nil or m.hp > best.hp) then best = m end
  end
  if best == nil then return end
  stepped[best.id] = (stepped[best.id] or 0) + 1
  player:tell('The warlock snaps its fingers, and something jumps.', 'yellow')
  return best
end)

sm.on('monster_loot', function(m) stepped[m.id] = nil end)
```

- **`GUARDS`** is a table with a monster number for each key. `GUARDS[m.number]` is `true` for a guard
  and `nil` for anything else, which `if` treats as false.
- **`CHANCE`**: `math.random(100)` gives a whole number from 1 to 100, so it's over 75 a quarter of the
  time, and then nobody steps in.
- **`best == nil or m.hp > best.hp`** takes the first willing one, then swaps for any healthier one.
  `hp` is what it has now.
- **`stepped[m.id] or 0`** reads the count, or 0 for one that never has. `m.id` is this one goblin,
  where `m.number` is its kind.
- **`player:tell`** adds a line of your own. The game's "moves to protect" line still follows it.
- **`monster_loot`** runs as a monster dies. Ids are used again, so without this a newborn goblin
  could be given a dead one's count.

<details><summary>Shouldn't <code>stepped</code> be saved?</summary>

It's a note about a fight, and it's gone after a restart. The worst that can happen is that a guard
steps in twice more. Something players would mind losing belongs in `sm.saved_world()` or a pack's own
table.

</details>

### Refusing an attack

Return a string instead of a monster. This one makes the warlock untouchable while three or more
goblins are around it:

```lua
local G = sm.require('packs.old_trade_road_monsters.monsters.maze_goblins')

sm.on('before_attack', function(player, monster)
  if monster.number ~= G.WARLOCK then return end
  if #sm.room.monsters(monster.map, monster.room) > 3 then
    return "You can't get near it for goblins."
  end
end)
```

- **`#`** is how many there are in the list, and the warlock is one of them. So `> 3` is the warlock
  and three others.

Use it sparingly. A player who is refused with no idea why thinks the game is broken, so say what's in
the way.

## 4. Use one or the other

Don't put `Guarded` on a monster that has a `before_attack` rule too. The game's rule goes first. When
its guard has stepped in, your hook is asked about **the guard**, not the warlock: `monster.number` is
the tribesman's, and your first line returns. You'd see your rule work only when there are no
tribesmen, which is confusing to track down.

To try section 3 on the maze's warlock, take the `abilities` out of `goblin_warlock.json` first.

## 5. The tests

The best test of a rule you've written again is to hold it up against the original. `book/tests/guards.rs`
does the same attack twice, with the ability and then with the Lua from section 2, and wants the same
lines on the player's screen and the same goblin attacked. It does so for ATTACK and for a spell, since
those are two different places in the game.

Section 3 is tested by its rules: about three attacks in four are met, the healthiest guard goes first,
and after twice each nobody is left who will.

- **Test the empty room too.** A guard rule that works with a guard there is half a rule. The other half
  is that with none, the warlock can be hit.
