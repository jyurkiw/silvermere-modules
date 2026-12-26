# Hooks

A hook is a function the game calls when something happens:

```lua
sm.on('round_tick', function()
  for _, p in ipairs(sm.players()) do
    -- once a combat round, for everyone in the game
  end
end)
```

Hooks run in the order they were registered. A hook that errors is logged and skipped. Each runs under its tier's instruction budget ([The Lua environment](lua.md#the-sandbox)).

The "Used by" column names the packs that use each hook, so their scripts show it at work. For what you can call from inside a hook, see the [function reference](api/index.md). The engine's own notes are silvermere-lua's [Hooks](https://github.com/jyurkiw/silvermere-lua/blob/main/docs/scripting.md#hooks).

A dash under "Return" means the game ignores what your function returns. "Change in place" means the hook is given a table, and you set its fields: `a.hit_pct = a.hit_pct + 10`. Every hook on the event gets the same numbers, so add to a field rather than replacing it, or you undo what another pack did.

## Players and the world

| Hook | Arguments | Return | Tier | Used by |
|---|---|---|---|---|
| `login` | player | — | Event | armsman, pets |
| `logout` | player, still in the game | — | Event | pets |
| `round_tick` | none: walk `sm.players()` | — | Event | armsman, war_mage, warden, warlock_weapon_enchants |
| `medium_tick` | none: every 3 seconds, the beat wild monsters wander on | — | Event | old_trade_road (the Old Bull's wandering) |
| `long_tick` | none: every 30 seconds, after the game's own slow work. It has a budget ten times `medium_tick`'s, for planning that needn't happen on time | — | Long | events |
| `equip_changed` | player | — | Event | armsman |
| `can_use` | player, item number, `"wear"` or `"wield"` | `false` refuses with the stock line; a string refuses with that line | Action | war_mage, warden |
| `can_buy` | player, item number, shop number | asked by LIST for each of a shop's goods, and by BUY: `false` or a string leaves the item out of the list, and BUY refuses with the stock line or that one | Action | old_trade_road (the army camp's shops) |
| `rested` | a resting player, on each rest heal tick (every 21 seconds) | — | Event | default_meditate, warden |
| `level_changed` | player, old level, new level | — | Event | pets |
| `learns_power` | player, spell number | `false` keeps that Kai power out of their book | Action | kensei, sohei |

- **`learns_power`** is asked as TRAIN gives a Kai class the powers of its level, once for each it doesn't have. Without it, every Kai class learns every Kai power: a pack with a Kai class answers it to keep its powers to its own class, and others' away from it.

## Combat

| Hook | Arguments | Return | Tier | Used by |
|---|---|---|---|---|
| `fighter` | attacker, defender, `a`, `d`, move | change the numbers in `a` and `d` that the blow is rolled from | Blow | armsman, war_mage, warlock_weapon_enchants |
| `blow` | attacker, defender, `b`, move | set `b.damage` to change a hit's damage | Blow | armsman |
| `struck` | player, monster, `b`, move | — (a player's blow landed and left the monster alive) | Action | warlock_weapon_enchants |
| `before_attack` | player, monster, `"attack"` or `"cast"` | a monster in the room takes the attack in its place; `false` refuses it, and a string refuses it with that line | Action | [the guard tutorial](../tutorials/guards.md) |
| `swing` | player, monster, blow number | `false` ends the auto-combat round before this blow | Action | armsman, warden, warlock_weapon_enchants |
| `counter` | player, monster, outcome, damage, killed | — (a counter queued with `p:counter{}` was made) | Action | armsman |
| `round_order` | player in auto-combat, before each round | a number above 0 gives them their round before the monsters and everyone else, highest first | Action | kensei |
| `keeps_combat` | player, spell number | `true` keeps auto-combat on through a typed cast of that spell, which otherwise stops it | Action | kensei, sohei |
| `monster_choice` | monster, player | a number added to the monster's odds of attacking that player | Blow | armsman, invisibility |
| `monster_loot` | monster, killer or nil, pet or nil | — (add drops with `m:drop`, items or coins, or `sm.loot.drop`) | Event | pets |

- **`fighter`'s `a` and `d`:** `av`, `dv`, `defalign`, `dr`, `energy`, `mindmg`, `maxdmg`, `dodge`, `crit`, `defmod`, `hit_pct` and `fast_bonus`.
- **`blow`'s `b`:** `outcome` (`"hit"`, `"miss"`, `"dodged"`, `"nodamage"`), `damage` and `critical`. A hit brought to 0 becomes one the armour stopped.
- **`monster_choice`:** a monster attacks the first player it sees that it rolls under 50 for (less 5 for each monster already on them). The number is added to that 50. A monster already following someone attacks them without rolling.

### One blow, roll by roll

These four see each roll of a blow just after the game makes it, and may change it before it counts. They fire for every blow in the game, monsters' too, and run at the Blow tier. Each is given `attacker, defender, r`, and you change `r` in place.

| Hook | What `r` tells you | What you may set | Used by |
|---|---|---|---|
| `hit_roll` | `roll` (1 to 99) and `chance`: it hits when the roll is under the chance | `chance`, or `hit = true` or `false` whatever the roll | commons |
| `crit_roll` | `chance` (percent), `critical` | `critical` | — |
| `damage_roll` | `damage`, `min`, `max`, `critical` | `damage`, before damage resistance comes off | commons |
| `dodge_roll` | `chance`, `dodged` | `dodged` | commons |

- **All of them** also have `r.move` (`'attack'`, `'backstab'`, ...) and `r.extra` (`true` for a script's extra blow).
- **A miss** gets only its `hit_roll`. A hit gets all four, in that order.
- **For lucky criticals and sure hits,** use [`commons.combat`](api/commons.md#commonscombat), which is built on these.

```lua
-- a backstab never misses a monster that's knocked down
sm.on('hit_roll', function(attacker, defender, r)
  if r.move == 'backstab' and defender.down then r.hit = true end
end)
```

`defender.down` is `true` for a monster that's been knocked down. A player has no such field, so for a blow at a player it's `nil` and nothing changes.

## Casting

| Hook | Arguments | Return | Tier | Used by |
|---|---|---|---|---|
| `cast` | player, target or nil, spell number, `c` | change `c`; `false` cancels the cast | Action | war_mage, warden, warlock_weapon_enchants, renew_buffs |
| `cast_done` | player, target or nil, spell number, `r` | — (after the cast went off) | Action | warlock_weapon_enchants |
| `monster_cast` | monster, target player or nil, spell number, `c` | change `c`; `false` cancels the cast | Action | old_trade_road |
| `monster_cast_done` | monster, target player or nil, spell number, `r` | — (after a monster's cast) | Action | — |

- **`cast`'s `c`:**
  - `chance_add`, `energy`, `energy_if_failed`, `then_melee` and `renew` to change. `renew = true` lets a spell that raises a stat be cast again while it's still on.
  - `auto`, `at`, `blow_energy` and `fast_bonus` to read.
- **`cast_done`'s `r`:** `outcome` (`"success"` or `"failed"`), `damage`, `killed`, `auto` and `rolled` (the strength rolled, before resistance).
- **`monster_cast`** runs before every monster cast, before its cast roll. `c.kind` says where it comes from: `"attack"` (a spell attack), `"hit"` (an attack's hit spell), `"spells"` (its spell list), `"create"` or `"death"`.
  - `chance_add` (0) is added to the cast roll's chance for a cast at a player; every hook's adds up.
  - `spell` and `level` may be changed, except for a spell attack's.
  - `false` cancels it: nothing is cast or said. A cancelled spell attack is a normal blow instead.
  - The toad's venom uses it to poison one bite in ten: [Monsters that cast](../tutorials/monster-spells.md#4-deciding-in-lua-monster_cast).
- **`monster_cast_done`'s `r`:** `kind`, `outcome` (`"applied"`, `"resisted"`, `"failed"`, `"tired"` or `"nothing"`), `damage` (the target player's lost hit points) and `killed`.

## Pets

These come with owned monsters. The `pets` pack builds on all of them.

| Hook | Arguments | Return | Tier | Used by |
|---|---|---|---|---|
| `owner_attacks` | a pet owner, the monster they started attacking | — | Action | pets |
| `owner_attacked` | a pet owner, the monster attacking them (each round) | — | Action | pets |
| `pet_attacked` | the pet, the monster attacking it | — | Action | pets |
| `pet_died` | the pet, its killer or nil | — | Event | pets |
| `owner_died` | the owner, a list of their pets | — | Event | pets |
| `pet_left_behind` | the pet, its owner or nil | `true` keeps it where it is | Event | pets |
| `monster_may_attack` | monster, player, `"free"` (its free swing at a player walking out) or `"watching"` (HIDE, SNEAK, CLOSE and LOCK) | `false` holds the monster back | Action | pets |
| `text_race` | player, race number | asked when a text script's `race` line is for another race than the player's. `true` lets them past it, as [`commons.races`](api/commons.md#commonsraces) does for a pack's race | Action | — |
| `pet_refuses` | player, pet, `"attack"`, `"cast"`, `"rob"`, `"use"` or `"give"` | a string replaces the line the player is told | Action | — |

## Rooms

These aren't `sm.on` hooks: register them with [`sm.room.on`](api/rooms.md#smroomonevent-filter-fn), which picks the rooms, or as `on = { ... }` in a room's own definition. Each is called as `fn(ctx, who)`, and `who` is a player or monster.

| Event | When | Return | Tier | Used by |
|---|---|---|---|---|
| `before_enter` | before a player comes in | `false` refuses a walk; a string refuses it with that line | Action | newhaven_arena |
| `after_enter` | once they are in, and have seen the room | — | Action | newhaven_arena |
| `before_exit` | before a player walks out | as `before_enter` | Action | — |
| `after_exit` | once they have gone | — | Action | — |
| `tick` | each combat round, while a player or monster is in the room. `who` is `nil` | — | Event | commons, newhaven_arena |
| `before_spawn` | before a monster is made there. `who` is `nil` | — (set `ctx.refuse`, `ctx.monster` or `ctx.arrive`) | Action | old_trade_road |

| `ctx` field | What it is |
|---|---|
| `event` | The event's name |
| `room` | The room, `ctx.room.map` and `ctx.room.room` |
| `from`, `to` | The room on the other side: `from` when entering, `to` when leaving. The same two fields |
| `how` | `'walk'`, `'teleport'`, `'death'` or `'respawn'` |
| `forced` | `true` for an arrival that can't be refused, such as a teleport |
| `dir` | In `before_exit`, the way they are going |
| `who` | `{ kind, id }`: `kind` is `'player'` or `'monster'` |
| `reason` | In `before_spawn`, why: `'pass'`, `'lair'`, `'specmon'`, `'preload'`, `'script'`, `'summon'`, `'sysop'` or `'action'` |
| `monster` | In `before_spawn`, the kind's number. Set another to have that kind made instead, if its own rules and the room's let it in |
| `refuse` | In `before_spawn`, set this to `true` and nothing is made |
| `arrive` | In `before_spawn`, set this to the line the room sees, `%s` the monster's name |

Only players set off the four enter and exit events for now. Monsters are counted in `tick`.


## Exits

Hooks on one exit. Register them with [`sm.exit.on`](api/rooms.md#smexitonevent-exit-fn), or as `on = { ... }` in an exit's own definition. Each is called as `fn(ctx, who)`; `who` is a player or monster, or nil when nobody did it. All are Action tier.

| Hook | When | Return | Used by |
|---|---|---|---|
| `before_search` | a player searches that way | `false`: nothing is found; `true`: found with no roll | old_trade_road |
| `found` | a hidden exit or a trap was found | — | — |
| `before_pass` | someone is about to go through | `false` refuses; a string refuses a player with that line; `true` lets a monster through a hidden, item, toll or spell exit | old_trade_road |
| `after_pass` | they went through | — | old_trade_road |
| `before_open` | a player tries to open it. `ctx.how` is `"open"`, `"pick"`, `"bash"` or `"key"` | `false` refuses as a failed try; a string refuses with that line | old_trade_road |
| `unlocked`, `opened`, `closed`, `locked`, `hidden` | it changed, whoever or whatever did it | — | old_trade_road (`unlocked`) |

`ctx` has `event`, `room` and `to` (each `{ map, room }`), `dir`, `kind` (the exit's type) and, for the lock events, `how`.

## Other packs' events

A pack may declare events for others to hook, named `'pack:event'`: `sm.on('war:front_moved', fn)`. See [`sm.event`](api/scripts.md#smevent-name-returns-).

## Commands and text clauses

These aren't `sm.on` hooks, but they're the other ways the game calls a script:

- **[`sm.command{ word, min, allow, run }`](api/scripts.md#smcommand--)** adds a command, tried before the stock ones. `allow(p)` limits it (to a class, say), and `run` returning `false` lets the stock command have the line. Used by armsman, pets, war_mage and warden.
- **[`sm.clause(name, fn)`](api/scripts.md#smclausename-fn)** is called by a text script line's `lua name` clause. Returning `false` stops the line. Used by armsman_weapons.
