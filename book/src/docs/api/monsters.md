# Monsters and pets

A monster handle, `m` in these entries, stands for one monster in the game, not its kind. Its fields are read-only: change a monster through the methods.

## Getting one

Combat hooks and `ctx` tables give you handles. Otherwise: [`p:monsters_here()`](players.md#pmonsters_here), [`sm.room.monsters`](rooms.md#smroommonstersmap-room), or make one with [`sm.room.spawn`](rooms.md#smroomspawnmap-room-spec) (wild) or [`sm.spawn`](#smspawn--) (a pet).

### `sm.monster(id)`

The handle for a live monster's id, `m.id`. Ids are used again once a monster is gone, so keep one only while you know the monster is alive, and never save it. **Tier:** any.

## Fields

| Field | What it is |
|---|---|
| `id` | This monster, while it lives |
| `number` | Its kind: what `sm.id.monster` and `sm.stock.monster` return |
| `name` | The name it's shown by |
| `kind_name` | Its kind's own name, whatever it's shown by |
| `level` | Its level |
| `hp`, `maxhp` | Hit points now and at most |
| `hpregen` | Hit points it heals every 30 seconds |
| `ac`, `dr` | Armour and damage resistance |
| `map`, `room` | Where it is |
| `undead` | `true` for an undead kind, else `false` |
| `cash` | The coins it carries, `{ copper = 25, silver = 3, gold = 0, platinum = 0, runic = 0 }`. A copy, so changing it changes nothing. In `monster_loot` they've dropped already, and it still says how many |
| `spawn_room` | The room on its map it was made in, wherever it is now |
| `down` | `true` while it's knocked down |
| `pinned` | `true` while it's [pinned](#mpin-and-munpin) |
| `regenhrs` | Hours its kind waits to come back after a kill, 0 for none. A long wait is a fair sign of a boss |
| `charm_level` | The level a player needs to charm its kind. 999 and up means never |

Every field is `nil` once it's dead or gone. `m.number` is how you ask *what* it is:

```lua
sm.on('monster_loot', function(m, killer)
  if m.number == sm.id.monster('orc_thief') then sm.loot.drop(m, 'thief_purse') end
end)
```

## Hurting and healing

### `m:damage{ amount, element, by, armour }`

Takes hit points. `m:damage(5)` is short for `m:damage{ amount = 5 }`.

| Field | What it is |
|---|---|
| `amount` | Whole number, 0 or more. |
| `element` | `'cold'`, `'fire'`, `'stone'`, `'lightning'`, `'water'` or `'poison'`, cut by its resistance. Uncut when left out. |
| `by` | The player who gets the kill, its experience and its loot. **Without it, a kill is nobody's.** |
| `armour` | `true` cuts the damage by its damage resistance first, as a weapon blow is. |

- **Returns** the damage dealt, and whether it died.
- **Tier:** Action.

```lua
-- a flaming weapon: 1 to 6 fire after each blow that lands
sm.on('struck', function(p, m, b, move)
  local dealt, died = m:damage{ amount = math.random(1, 6), element = 'fire', by = p }
  if dealt == 0 then return end
  local name = died and 'your foe' or m.name
  p:tell('Flames lick at ' .. name .. ' for ' .. dealt .. '!', 'red')
end)
```

`name` is worked out after the damage because a dead monster's `m.name` is `nil`.

### `m:heal(amount)`

Gives back hit points, never past the most. **Returns** the points healed. **Tier:** Action.

### `m:stun(rounds)` and `m:knock_down(rounds)`

A stunned monster loses its rounds; one knocked down is on the ground (`m.down`) for them. `rounds` is 1 when left out. **Returns** nothing. **Tier:** any, so a blow's hook can leave one.

### `m:resist(element)`

Its resistance to an element, in percent. 100 or more lets none through. **Tier:** any.

### `m:ability(name)`

An ability's total on it, from its record, items and the spells on it, and whether it has it at all. `name` is as `sm.define` writes it. **Tier:** any.

```lua
local amount, has = m:ability('Mute')
```

The second value tells "has it, at 0" from "doesn't have it".

### `m:level_value()`

Its kind's `exp`, the experience per level a kill is worth. Use it to rank monsters. **Tier:** any.

## Spells

### `m:cast(spell, target, level)`

Makes the monster cast a spell now: a boss that heals at half health, say.

| Argument | What it is |
|---|---|
| `spell` | The spell's number. |
| `target` | A player or monster handle in its room, or `nil` for a spell on itself or the whole room. The spell decides which kind it needs. |
| `level` | The cast level, 0 to 127. Its own level when left out. It doesn't count for a spell at one player, which is always cast at level 0, as in the stock game. |

- **Returns** whether the cast went off, and how it ended: `'applied'`, `'killed'`, `'resisted'`, `'failed'`, `'nothing'` (a hook cancelled it, or it needed a target), `'not here'` or `'gone'`.
- **Costs no energy,** and its cast roll always succeeds, but the target can still resist. The `monster_cast` hooks see it, with `c.kind` of `'script'`.
- **Tier:** Action, and never inside a blow: use [`sm.after_blow`](scripts.md#smafter_blowfn).

```lua
sm.on('struck', function(p, m, b, move)
  if m.number ~= SHAMAN or m.hp > m.maxhp // 2 then return end
  if used[m.id] then return end
  used[m.id] = true
  m:cast(MEND)              -- MEND heals its caster, so there is no target
end)
```

`used` is a table of the pack's own, `local used = {}`, which keeps the heal to once a monster. `struck` runs at Action after the blow, so no hand-over is needed.

### `m:add_spell(spell, rounds, value)`

Puts a lasting spell straight on it, with no cast and no resisting.

| Argument | What it is |
|---|---|
| `spell` | The spell's number. |
| `rounds` | How many of its rounds it lasts, 1 or more. |
| `value` | The spell's strength. The spell's most when left out. |

- **Returns** `false` when its five spell slots are full. A spell already on it is renewed.
- **Tier:** Action.

## Behaviour

### `m:anger(p)`

Turns a wild monster on a player in its room, as if they had attacked it. **Returns** `false` for a pet, or a monster in another room. **Tier:** Action.

### `m:walk(direction, opts)`

Walks it through an exit, by the rules it would follow on its own.

| Argument | What it is |
|---|---|
| `direction` | `'north'`, `'ne'`, `'up'`, ..., or a list tried in order until one works. |
| `opts.forced` | `true` pushes it: held, slowed or knocked down, it goes anyway. Closed doors and full rooms still stop it, and a stationary monster never moves. |
| `opts.any_area` | `true` lets it into a room of another monster group, which it otherwise refuses. For a monster only your script moves. |
| `opts.any_map` | `true` lets it through a map change, to a room of another map. Give `any_area` too: the room there is most likely another area's. The rest of its group doesn't follow it across, so walk each one. |
| `opts.quiet` | `true` leaves out the game's lines, for a script that writes its own. |
| `opts.followers` | Whether a group leader's group follows. Left out, they follow a walk but not a push. |

- **Returns** `true` and the way it went, or `false` and why not: `'no_exit'`, `'closed'`, `'locked'`, `'special'` (an exit no monster takes, a map change without `any_map` among them), `'refused'` (another area's room), `'full'`, `'held'`, `'slowed'`, `'down'`, `'waiting'` (for its leader), `'stationary'` or `'gone'`.
- **Tier:** Action, and never inside a blow. [`commons.walk.monster`](commons.md#walkmonsterm-dir-opts) handles that for you, and adds `'random'`.

### `m:drop(item)`

Leaves an item on the floor of its room. **Returns** `true`, or `false` when it couldn't. **Tier:** Action. In `monster_loot`, this is how to add to a kill's drops.

### `m:drop{ gold = 5, silver = 2 }`

Leaves coins on the floor of its room, with any there already: `copper`, `silver`, `gold`, `platinum` and `runic`, whole numbers.

- **Returns** `true`, or `false` when the monster is gone.
- **Tier:** Action. Nothing is said to anyone.

```lua
-- a thief leaves twice the gold it carried
sm.on('monster_loot', function(m)
  if m.number == sm.id.monster('orc_thief') then m:drop{ gold = m.cash.gold } end
end)
```

`monster_loot` runs for a kill in a fight nobody sees as well, with `nil` for the killer.

### `m:set_display_name(name)`

Changes the name it's shown by, and the name players type to target it. `nil` gives back its kind's name.

- **Returns** `false` for an empty name. It's cut to 29 characters.
- **Tier:** Action. A pet's name isn't saved: set it again when you bring the pet back.

### `m:set_bonus{ ... }` and `m:bonus()`

Raises or lowers one monster's stats, without touching its kind.

| Fields | What they change |
|---|---|
| `hp_pct`, `hp` | Its most hit points. The current ones keep their proportion |
| `damage_pct`, `damage` | Both ends of its blows' damage |
| `accuracy_pct`, `accuracy` | Its chance to hit |
| `ac_pct`, `ac` | Its armour |

- **The sum** is `base × (100 + pct) / 100 + flat`: on 40 hit points, `{ hp_pct = 50, hp = 5 }` makes 65. Whole numbers, and negatives lower it.
- **Setting replaces** the last bonus. It doesn't add. `m:set_bonus(nil)` takes it away.
- **`m:bonus()`** returns all eight fields, 0 for those unset.
- **Lost at a restart.** Set it again when a pet comes back.
- **Tier:** `set_bonus` Action, `bonus` any.

```lua
local boss = sm.room.spawn(MAP, ROOM, { monster = ORC })
if boss then
  boss:set_bonus{ hp_pct = 100, damage_pct = 25 }
  boss:set_display_name('Orc Captain')
end
```

`if boss` matters: `sm.room.spawn` returns `nil` when the room is full.

### `m:pin()` and `m:unpin()`

A pinned monster keeps acting with no player near it: a caravan on the road.

- **Returns** whether the monster is there. **Tier:** Action.

<details>
<summary>Why would a monster stop acting?</summary>

The game keeps only so many monsters awake (`game.buffers.monsbuf` in the server's config). Looking at a monster, or fighting it, wakes it and pushes another out. One that's pushed out stays where it is and does nothing until something looks at it again. A pinned one is never pushed out, but it takes up a place, so pin few. Pins are lost at a restart. Pets are pinned for you.

</details>

### `sm.monster_list()`

How many monsters the game keeps awake: `{ size = 300, pinned = 12 }`, the places there are and how many pinned monsters have one. Look before you pin a lot of them. **Tier:** any.

```lua
local list = sm.monster_list()
if list.size - list.pinned < 60 then
  sm.log('warn', 'the caravan needs 60 free places: raise game.buffers.monsbuf')
end
```

60 is twice what this caravan has out at once, so the rest of the world still has room.

## Pets

A pet is an ordinary monster with a player for an owner. It follows them, gives no experience or loot, isn't saved, and leaves the game when they do. The engine never picks a pet's fights: your hooks do, or the [pets](https://github.com/jyurkiw/silvermere-modules/tree/main/systems/pets) pack, which most packs should build on. The [pets tutorial](../../tutorials/pets.md) builds one step by step.

### `sm.spawn{ ... }`

Makes a monster that's already someone's pet.

| Field | What it is |
|---|---|
| `monster` | Its kind's number (required). |
| `owner` | The player who owns it (required): a handle. |
| `map`, `room` | Where. The owner's room when left out. |
| `hp` | Its hit points, up to its kind's most. All of them when left out. |

- **Returns** its handle, or `nil` when the room is full or there's no such kind or room.
- **Tier:** Action. It arrives without a word, so say something.

```lua
local pet = sm.spawn{ monster = WOLF, owner = p, hp = sm.saved(p).wolf_hp }
if pet then p:tell('Your wolf pads up beside you.') end
```

For a player with nothing saved, `sm.saved(p).wolf_hp` is `nil`, which is the same as leaving `hp` out: a full-health wolf.

### `m:owner()` and `m:set_owner(p)`

- **`m:owner()`** returns the owner's handle, or `nil` for a wild monster. **Tier:** any.
- **`m:set_owner(p)`** gives it to a player; `m:set_owner(nil)` makes it wild again. It loses its items and coins as it becomes a pet. **Returns** whether anything changed. **Tier:** Action.

### `m:attack(target)`, `m:stop()` and `m:target()`

- **`m:attack(target)`** sets a pet on a wild monster in its room, or a wild monster on a pet. **Returns** whether it was set: two wild monsters, or two pets, can't fight each other. **Tier:** Action.
- **`m:stop()`** calls it off. **Tier:** Action.
- **`m:target()`** returns the monster it's set on, or `nil`. **Tier:** any.

```lua
-- pets join their owner's fight
sm.on('owner_attacks', function(p, foe)
  for _, pet in ipairs(p:pets()) do pet:attack(foe) end
end)
```

### `m:despawn(reason)`

Takes a monster out of the world without a death: no drops, no experience, no hooks. `reason` is a note for the server's log. **Returns** whether it was there. **Tier:** Action.
