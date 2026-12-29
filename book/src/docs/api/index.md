# Function reference

Every function a pack can call, one entry each: what it does, what it takes, what it returns, and an example. For how scripts load and run, read [The Lua environment](../lua.md) first. For the functions the *game* calls in *your* pack, see [Hooks](../hooks.md).

| Page | What's on it |
|---|---|
| [Scripts, hooks and events](scripts.md) | Registering hooks and commands, a pack's own events, the clock, debug files, other files |
| [Players](players.md) | `sm.player`, `sm.players` and every `p:` method and field |
| [Monsters and pets](monsters.md) | `sm.monster`, `sm.spawn` and every `m:` method and field |
| [Rooms](rooms.md) | `sm.room.*`: who is there, spawning, casting, moving, exits |
| [Items, spells, loot and saved data](data.md) | `sm.item`, `sm.spell`, `sm.loot.*`, `sm.saved`, `sm.store`, `sm.area_rooms`, `sm.settings` |
| [Definitions, names and numbers](definitions.md) | `sm.define.*`, `sm.id.*`, `sm.stock.*`, `sm.map.*` |
| [commons: combat, walks, spawns, powers, races](commons.md) | The shared helpers |
| [commons: room and monster builders](commons-builders.md) | `commons.rooms` and `commons.monsters`, with every field |

## How to read an entry

- **`p`** is a player and **`m`** a monster: *handles*, small tables that stand for someone in the game. Hooks are given them, and functions such as `sm.players()` return them.
- **A colon or a dot.** `p:heal(5)` is a method, called on one player. `sm.now()` is a plain function. Lua treats the two differently, so `p.heal(5)` is an error.
- **`{ ... }` arguments.** `m:damage{ amount = 5 }` passes one table with named fields, in any order. Lua lets you drop the brackets around it.
- **"Whole number"** means a Lua integer: `5`, not `5.0` or `'5'`. Division with `/` always gives a float, so use `//`: `p.maxhp // 10`.
- **Tier** is where a call is allowed, below.

## Tiers

Each hook runs at a *tier*, which sets how much it may do. A call made below its tier is an error, and the hook stops there.

| Tier | Where your code is | May do |
|---|---|---|
| Blow | Inside one blow: `fighter`, `blow`, the roll hooks, `monster_choice` | Read, tell players, and leave short effects such as a stun |
| Action | Commands, `swing`, `struck`, `cast`, most room hooks | All of that, and change the game: damage, items, spawns, moves, saving |
| Event | `round_tick`, `login`, `monster_loot`, a room's `tick`, clauses | The same as Action, with a bigger instruction budget |
| Load | A file's top level, as the server starts | Register hooks and define records. Nobody is in the game yet |

"Tier: Action" in an entry means Action or Event. To do something bigger from inside a blow, hand it to [`sm.after_blow`](scripts.md#smafter_blowfn).

<details>
<summary>Why can't a blow's hook deal damage?</summary>

The game is halfway through working out that blow. It has picked the target and rolled the numbers, and is about to use them. If a hook killed the target or moved it to another room at that moment, the blow would land on nobody. So the engine refuses, and `sm.after_blow` runs your function as soon as the blow is over.

</details>

## Handles go stale

A handle keeps only an id and reads the game each time you use a field. So `p.hp` is always the current value, and:

- a player who has left the game, or a monster that is dead, reads `nil` for every field;
- don't put a handle in saved data. Save `p.name`, or your own value, instead;
- after something that may have killed a monster, check before going on:

```lua
sm.on('struck', function(p, m, b, move)
  local dealt, died = m:damage{ amount = 5, by = p }
  if not died then p:tell(m.name .. ' has ' .. m.hp .. ' hit points left.') end
end)
```

`m:damage` returns two values. `died` is `true` when the 5 points killed it, and then `m.name` would be `nil`, and joining `nil` to a string is an error.
