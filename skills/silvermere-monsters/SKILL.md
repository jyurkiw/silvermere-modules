---
name: silvermere-monsters
description: Make Silvermere monsters in a Lua pack with commons.monsters.build_monster — stats, attacks and their lines, drops and coins, where they spawn, groups (leaders and followers), and monster magic (a spells list, hit spells on attacks, create and death spells, Monster school spells, and Lua-decided effects through monster_cast and round_tick). Use when a pack adds or changes a monster, or a monster needs to cast, poison or move in a group.
---

# Monsters

A pack's monsters go in its `monsters/` folder, one file each, in one of two ways:

- **JSON** (`monsters/<folder>/<id>.json`), which the pack editor can open: the same fields as
  `build_monster`'s, with `answers` as `{ "keyword", "text" }`, and spells, items and monsters named
  by id (`"hitspell": "toad_venom"`). `notes` is for people: put there what the header comment
  would say. Lua gets its number with `sm.id.monster('<id>')`. All the JSON loads before any Lua.
- **Lua** (`monsters/<id>.lua`), returning `commons.monsters.build_monster{...}`'s answer, the
  monster's number. The pack's main file loads each with
  `sm.require('packs.<pack>.monsters.<id>')`. For a monster with a value only Lua has, such as a
  pack setting (`raid_sheriff` in the road's `raid/city_monsters.lua`).

An answer that runs Lua is `"run": { "lua": "<file>.<function>" }`. That file loads with the JSON, so
keep it free of anything that needs the pack's rooms: see `zones/old_trade_road/answers.lua`.

Read first: `book/src/tutorials/monsters.md` (every field, written out in full: read it to
understand, then build with the builder of its section 13) and
`book/src/tutorials/monster-spells.md` (the goblin hexer and the poison toad: spells, hit
spells, `monster_cast`, scripted poison). Reference: `systems/commons/README.md`
(`monsters.build_monster`) and silvermere-lua's `docs/scripting.md#new-monsters`.

Examples to copy: `monsters/old_trade_road_monsters/monsters/road/` (goblin_tribesman for a plain one,
goblin_hexer for a caster, giant_poison_toad for a hit spell),
`zones/old_trade_road/monsters/road/royal_army_engineer.json` for answers, and
`monsters/old_trade_road_monsters/toad_venom.lua`.

A zone's ordinary monsters go in a pack of their own, `monsters/<zone>_monsters/`, with what they drop and
cast, so other zones can use them; the zone names it in `depends`, and one of them in full:
`<zone>_monsters:<id>`. Its bosses, whoever can be asked something, and what only an event brings stay in the
zone. That pack never names the zone's records: `monsters/tests/packs.rs` loads each one by itself.

## Steps

1. **Pitch the numbers** against a stock monster of the same level (read-only DB:
   `monsters` table): `level`, `exp` (experience is `exp` × `level`), `maxhp`, `ac`, `dr`,
   `magicres`, `energy`. Say in its `notes` (or the header comment) which stock monster it's on par with.
2. **Attacks:** up to 5, their `pct` adding up to 100, each `{ name, verb, miss_verb, pct,
   accuracy, min, max, energy }`. The builder writes the hit, deflect and miss lines from the
   verbs.
3. **Texts:** `desc`, `arrive`, `death`, `names`, `greeting` and `answers`, all new words
   (never stock text).
4. **Where it lives:** a lair or spawn group in the zone's room graph
   (`skills/silvermere-rooms-zones`), or a stock `montype` and `genindex` for wanderers.
5. **Drops:** `items = { { item = n, pct = p } }` and `cash = { silver = 3 }` on the monster;
   for a drop only some kills get (a quest token, one room's monsters only) a `monster_loot`
   hook with `m:drop(item)`, checking `m.map` and `m.spawn_room`
   (`zones/old_trade_road/janus_emblems.lua`).

## Magic

- **As JSON:** a spell may be `spells/<folder>/<id>.json`, with its lines in `texts`
  (`zones/old_trade_road/spells/`). The hooks that go with it stay in Lua. An ability's value that is a
  record's number (`Summon`) is `{ "lua": "<file>.<NAME>" }`, but for `Guarded` and `LinkSpell`, which
  take an id.
- **A spells list:** `spells = { { spell = n, pct = p, level = l } }`, up to 5, chances adding
  to at most 100. One roll after each combat round it fought a player. A spell at one player
  is cast at level 0 (the spell's own minimum to maximum); `level` counts only for spells on
  itself or the room.
- **On a hit:** `hitspell = n` on an attack: cast on every hit of that attack that does damage.
  For "sometimes", either split the attack in two by `pct` (stock way) or cancel the rest in
  a `monster_cast` hook (the toad).
- **Spawning and dying:** `createspell`, `deathspell`: level 1, no target, so a spell on itself
  or the room.
- **A spell only monsters cast:** `sm.define.spell{ ..., magic = 'Mon-0' }`. Always use the
  Monster school for monster-only spells, never Mage-0: no player can learn, be given or cast
  it. `element = 'poison'` (or another element) sets what resists it; a lasting Poison spell is
  ended by every cure poison.
- **Effects the engine doesn't have** (damage over time, chances, reactions): Lua.
  - `monster_cast(m, p, spell, c)` before each cast: `c.kind`, `c.chance_add`, `false` cancels.
  - `round_tick` plus `p:has_spell(n)`, `p:damage{ amount, element }` and `p:end_spell(n)` for
    something that lasts rounds.
  - Never ask for the engine to hard-code a monster rule: if Lua can't reach it, it's an
    engine hook request (`skills/silvermere-engine-hook`), and support work.

- **A mechanic that moves or lasts** (a bolt that leaps, a phase, adds called once): keep it in a
  Lua table on `round_tick`, and use a lasting spell only to show it. Copy
  `zones/old_trade_road/war_shaman_fight.lua`; `book/src/tutorials/war-shaman.md` explains it.
- **Plain spell damage is `DamageNoArmour`.** `DamageArmour` is changed by the target's magic
  resistance, and `Damage` isn't damage at all.

## Groups

`group = 100, grouprole = 'Leader', maxfollow = 4` on the leader and
`group = 100, grouprole = 'Follower', maxfollow = 4` on its followers.

- Use group numbers 100 and up: stock groups are 0 to 27, and a stock follower of your number
  would join your leader.
- **Give followers the leader's `maxfollow`.** After the first follower moves, the limit is
  read from the follower's own `maxfollow`: with 0, only one follows.
- Followers follow only from the leader's room: spawn them together.

## Traps

- **Stock numbers in a pack are fine** (`genmonster = 50`, `MAGIC_MISSILE = 1`) but name each
  in a constant with a comment, and give the pack's tests a blank record under that number.
- **A hook's `false` is silent.** If a cancelled cast should say something, the hook tells
  the player itself.
- **`p:damage` says nothing**, and returns `dealt, died`: tell the player only when they're
  alive (`if not died`).
- **Random rolls in tests:** loop until the outcome happens, with a cap, and check every
  outcome is allowed (`the_toad_venom_poisons_a_tenth_of_bites_ticks_and_wears_off` in
  `zones/old_trade_road/tests/road.rs`).

## Tests

As the road's (`zones/old_trade_road/tests/road.rs`): the record's fields (`known(&w, name)`),
the room spawning it (`rooms::tick` with a player there), a hit spell through
`combat::monster_cast(world, monster, None, player, spell)`, a round through
`lua::fire(w, "round_tick", Tier::Event, ...)`, and a kill's drops. See
`skills/silvermere-pack-testing`.
