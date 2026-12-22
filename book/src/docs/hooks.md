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

The "Used by" column names the packs that use each hook, so their scripts show it at work. The full reference, with every field of the tables hooks get, is silvermere-lua's [Hooks](https://github.com/jyurkiw/silvermere-lua/blob/scripts/cast-rolled/docs/scripting.md#hooks).

## Players and the world

| Hook | Arguments | Return | Tier | Used by |
|---|---|---|---|---|
| `login` | player | — | Event | armsman, pets |
| `logout` | player, still in the game | — | Event | pets |
| `round_tick` | none: walk `sm.players()` | — | Event | armsman, war_mage, warden, warlock_weapon_enchants |
| `equip_changed` | player | — | Event | armsman |
| `can_use` | player, item number, `"wear"` or `"wield"` | `false` refuses with the stock line; a string refuses with that line | Action | war_mage, warden |
| `rested` | a resting player, on each rest heal tick (every 21 seconds) | — | Event | default_meditate, warden |
| `level_changed` | player, old level, new level | — | Event | pets |

## Combat

| Hook | Arguments | Return | Tier | Used by |
|---|---|---|---|---|
| `fighter` | attacker, defender, `a`, `d`, move | change the numbers in `a` and `d` that the blow is rolled from | Blow | armsman, war_mage, warlock_weapon_enchants |
| `blow` | attacker, defender, `b`, move | set `b.damage` to change a hit's damage | Blow | armsman |
| `struck` | player, monster, `b`, move | — (a player's blow landed and left the monster alive) | Action | warlock_weapon_enchants |
| `swing` | player, monster, blow number | `false` ends the auto-combat round before this blow | Action | armsman, warden, warlock_weapon_enchants |
| `counter` | player, monster, outcome, damage, killed | — (a counter queued with `p:counter{}` was made) | Action | armsman |
| `monster_choice` | monster, player | a number added to the monster's odds of attacking that player | Blow | armsman, invisibility |
| `monster_loot` | monster, killer or nil, pet or nil | — (add drops with `m:drop` or `sm.loot.drop`) | Event | pets |

- **`fighter`'s `a` and `d`:** `av`, `dv`, `defalign`, `dr`, `energy`, `mindmg`, `maxdmg`, `dodge`, `crit`, `defmod`, `hit_pct` and `fast_bonus`.
- **`blow`'s `b`:** `outcome` (`"hit"`, `"miss"`, `"dodged"`, `"nodamage"`), `damage` and `critical`. A hit brought to 0 becomes one the armour stopped.
- **`monster_choice`:** a monster attacks the first player it sees that it rolls under 50 for (less 5 for each monster already on them). The number is added to that 50. A monster already following someone attacks them without rolling.

## Casting

| Hook | Arguments | Return | Tier | Used by |
|---|---|---|---|---|
| `cast` | player, target or nil, spell number, `c` | change `c`; `false` cancels the cast | Action | war_mage, warden, warlock_weapon_enchants |
| `cast_done` | player, target or nil, spell number, `r` | — (after the cast went off) | Action | warlock_weapon_enchants |
| `monster_cast` | monster, target player or nil, spell number, `c` | change `c`; `false` cancels the cast | Action | old_trade_road |
| `monster_cast_done` | monster, target player or nil, spell number, `r` | — (after a monster's cast) | Action | — |

- **`cast`'s `c`:**
  - `chance_add`, `energy`, `energy_if_failed` and `then_melee` to change.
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
| `pet_refuses` | player, pet, `"attack"`, `"cast"`, `"rob"`, `"use"` or `"give"` | a string replaces the line the player is told | Action | — |

## Commands and text clauses

These aren't `sm.on` hooks, but they're the other ways the game calls a script:

- **`sm.command{ word, min, allow, run }`** adds a command, tried before the stock ones. `allow(p)` limits it (to a class, say), and `run` returning `false` lets the stock command have the line. Used by armsman, pets, war_mage and warden.
- **`sm.clause(name, fn)`** is called by a text script line's `lua name` clause. Returning `false` stops the line. Used by armsman_weapons.
