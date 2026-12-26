# Roadmap

What's built, what's next, and what waits on the server. Each feature's details live in its own
design doc, linked below; this file only keeps track of them. Update it when a feature lands or a
plan changes.

Last updated: 2026-12-22.

## Built

| Pack | What | Design |
|---|---|---|
| `commons` | Shared Lua helpers: room graphs and their builders (paths, side rooms, lairs, spawn groups, doors, command exits, room commands), monster building, `mock_sm` | [README](systems/commons/README.md) |
| `old_trade_road` | A new map west of Silvermere: the Western Gate, the road, the Western Bridge and its royal army squad, lairs, the orc hole, the hidden warmage camp, the giant cane toad, the farmstead's Old Bull and his feud with the goblins, the farmhouse, its barn and the pond's goblin bog warlock, the orc shrine and its war-shaman, and the corn maze, grown again every few server starts, with its Bull and the goblin war-shaman at its heart | [old_trade_road.md](zones/old_trade_road/design/old_trade_road.md), [warmage_camp.md](zones/old_trade_road/design/warmage_camp.md) |
| `newhaven_arena` | Rooms that run on hooks | [newhaven_arena.md](zones/newhaven_arena/design/newhaven_arena.md) |
| `pets` | What a pet does once it's yours | [pets.md](systems/pets/design/pets.md) |
| `warlock_weapon_enchants` | Weapon enchant spells with scripted effects | [enchants.md](abilities/spells/warlock_weapon_enchants/design/enchants.md) |
| `invisibility` | Changing who monsters pick | [invisibility.md](abilities/spells/invisibility/design/invisibility.md) |
| `default_meditate` | Mana while resting | [default_meditate.md](abilities/default_meditate/design/default_meditate.md) |
| Classes | Armsman (and its weapons), Harrier (its Snipe starts combat by itself once silvermere-lua#161 lands: [#210](https://github.com/jyurkiw/silvermere-modules/issues/210)), Kensei, Sohei, War Mage, Warden | `classes/*/design/` |
| `rng_guard` | Each pack's scripts draw from a random stream of their own, so seeded runs match the stock game | [rng_guard.lua](systems/rng_guard/rng_guard.lua) |

## Next, in this repo

0. **The corn maze** ([corn_maze.md](zones/old_trade_road/design/corn_maze.md)) is built, with its two chapters in the
   book, and a third on building a small random area from nothing. Left: play it, and change the fights' numbers where they're wrong. They come from a simulation.
1. **Exit builders, the rest:** `rb.hidden_exit` (found by searching) and `rb.concealed_exit`
   (words reveal it, then you walk it). `rb.door` and `rb.command_exit` are done. One stacked PR
   each.
2. **Spawn arrival lines:** a monster's line when it spawns, through the `before_spawn` hook.
3. **One room graph for every pack:** all packs' rooms in one graph, defined once after every
   pack loads, so a pack can join another's rooms both ways. Open: the server has no hook that
   runs after all packs load. See the commons README, "Later: one graph for every pack".

## Waiting on silvermere-lua

Engine changes are made in silvermere-lua and filed there as issues. E1 to E4 come from
[warmage_camp.md](zones/old_trade_road/design/warmage_camp.md), section 6. E7 to E10 are
the gaps in monster spells and scripted spell effects.

| Issue | What it unblocks |
|---|---|
| E1: changing a pack-defined room, [silvermere-lua#86](https://github.com/jyurkiw/silvermere-lua/issues/86) | Old Forde's shop in the warmage camp |
| E2: removing items from a shop, [silvermere-lua#87](https://github.com/jyurkiw/silvermere-lua/issues/87) | Old Forde as the warlock enchant vendor |
| E3: loading packs in dependency order, [silvermere-lua#88](https://github.com/jyurkiw/silvermere-lua/issues/88) | Old Forde's pack putting the Arena Entrance back |
| E4: `hitspell` on defined monsters, [silvermere-lua#89](https://github.com/jyurkiw/silvermere-lua/issues/89) | The giant cane toad's poison |
| E5: `sm.define.trainer`, [silvermere-lua#93](https://github.com/jyurkiw/silvermere-lua/issues/93) | Pack trainers; pack classes reaching level 11; Janus's series reward |
| E6: a player's group from Lua, [silvermere-lua#94](https://github.com/jyurkiw/silvermere-lua/issues/94) | Group kill credit in the quest tracker |
| E7: `p:damage{}`, scripts damaging a player, [silvermere-lua#117](https://github.com/jyurkiw/silvermere-lua/issues/117) | Scripted damage to players: damage over time, traps, backlash, exploding corpses |
| E8: `m:cast(spell, target)`, a monster casting on purpose, [silvermere-lua#118](https://github.com/jyurkiw/silvermere-lua/issues/118) | Scripted fights: boss phases, monsters reacting to players |
| E9: `monster_cast` and `monster_cast_done` hooks, [silvermere-lua#119](https://github.com/jyurkiw/silvermere-lua/issues/119) | Spell reflection, interrupts, counterspells; bosses changing spells by phase |
| E10: monster spells on defined monsters, and the Monster school (`Mon-0`), [silvermere-lua#120](https://github.com/jyurkiw/silvermere-lua/issues/120) | Pack monsters that cast, with spells of their own kept out of the player schools |
| Stale `active_monsters` rows (an issue comment) | Monsters saved under old names or counts |

Then:
- **Old Forde's pack** (`old_forde_weapon_enchant_vendor`), after E1 to E3 (silvermere-lua#86, silvermere-lua#87, silvermere-lua#88): the warlock enchant
  vendor in the warmage camp, who drops the silver athame (1%).
- **Old Forde's quest:** parts from monster drops, which he forges into a silver athame, so
  nobody has to kill him for one ([Quests](#quests)).
- **The toad's poison,** after E4 (silvermere-lua#89).

## Pack tables

A database space of its own for each pack that asks for one: a PostgreSQL schema, or a
SQLite file. It's big: it splits by database, by layer, and across three repos. The design,
the plan and its decisions are in [pack_tables.md](systems/pack_tables/design/pack_tables.md).

**Built on PostgreSQL** (silvermere-lua #97 to #107, merged 2026-12-18): parts 0, 1, 2 and 4.
- **A pack's space:** its own schema and role, made with `--admin-url` or `--print-sql`.
- **What can block it:** a role or schema already taken stops the install. `scripts db init` makes the space once that's fixed.
- **Tables:** migrations with checksums, and the echo of silvermere's content tables.
- **Install checks:** a pack's reference into silvermere's tables that would block silvermere's own deletes stops the install.
- **Backups:** a restored backup is handed back to the pack.
- **Security:** a pack's SQL runs logged in as its own role.

Next is part 5, then 6: the stores the quest tracker keeps its data in. SQLite (part 3) waits.

**Terminology:** this feature is **pack tables**, never "mod tables" or "module DB".
Silvermere already uses "mod" for Nightmare Redux `.mdb` mods (`/v1/mods`). The book will
say so explicitly.

PostgreSQL comes first in every part, SQLite second. It builds on `silvermere scripts
install` / `update` / `remove`: a pack's space is made and its migrations run as steps of
those.

| Part | What | Where |
|---|---|---|
| 0 | Groundwork: the docs-anchor test; mod-tables.md deleted | silvermere-lua |
| 1 | `[scripts.tables]`, and `[data]` / `[db]` in `pack.toml`, read and checked | silvermere-lua |
| 2 | Spaces on PostgreSQL: schema, role, grants, admin URL, echo, migrations | silvermere-lua |
| 3 | Spaces on SQLite: `data/packs/<pack>/`, the same runner | silvermere-lua |
| 4 | Backups cover the spaces; install checks with docs-pointing errors | silvermere-lua |
| 5 | `sm.store` at the memory level, written behind; `mock_sm` support | silvermere-lua, this repo |
| 6 | The character load level | silvermere-lua |
| 7 | Sharing between packs (after E3, [silvermere-lua#88](https://github.com/jyurkiw/silvermere-lua/issues/88)) | silvermere-lua |
| 8 | Hooks: `character_deleted`, saving, room events | silvermere-lua |
| 9 | Tools show `arena-spawn` lairs (orc hole, bridge, arena): their lists reach smt (needs no spaces; can go first) | this repo, silvermere-tools |
| 10 | Docs: `docs/pack-tables.md`, a book chapter, the skills | all three |

## Quests

Designed in [quests.md](systems/quests/design/quests.md): an API for quest packs, with
**support work** (the engine, `commons`, system packs) kept apart from **pack work** (the
quests). Support work ships with a book page, a skill and copyable tests, so pack work can
be done by cheaper models.

Support work, in order:
1. **`quest_tracker`**, a system pack: kill objectives, progress lines, `QUESTS`, kept in
   its own pack tables from the start
   ([tables.md](systems/quest_tracker/design/tables.md), agreed). After pack tables parts
   5 and 6; PostgreSQL only until SQLite spaces (part 3).
2. **`commons.quests.hand_in`**, for the classic check-take-give quest.
3. **E5** (`sm.define.trainer`), then `trainer =` in `commons.rooms`.
4. **E6** (a player's group), then group credit in the tracker.
5. **`carry` and `visit` objectives.**

Quests planned (pack work, [warmage_camp.md](zones/old_trade_road/design/warmage_camp.md#10-quests)):
- **Captain Janus's series** (the warmage camp): level 11 for finishing it, the road's
  alternative to the graveyard. Leg 1, a kill count at the orc hole, after the tracker.
- **Old Forde's athame quest:** parts from monster drops, forged by Forde. After his pack.

## World events, the army's camp and the goatpath

Four designs that belong together, built but for the camp's shops, and not yet played: the [events library](systems/events/design/events.md), the royal
army's [encampment](zones/old_trade_road/design/army_camp.md) with its supply wagon, and the
[old goatpath](zones/old_trade_road/design/goatpath.md) with [the raid on Silvermere](zones/old_trade_road/design/raid.md).

## The realm past Fourways

Six zones, one for each road out of Fourways, from level 10 to 50: the [design](design/realm/README.md) and its shared parts, [realm](systems/realm) and
[tools/balance](tools/balance), come first, and then a pack for each zone.

## Classes in design

| Class | Status | Design |
|---|---|---|
| Necromancer | second draft, open questions | [necromancer.md](classes/necromancer/design/necromancer.md) |
| Smoke Binder | first draft, open questions | [smoke_binder.md](classes/smoke_binder/design/smoke_binder.md) |
| Warlord | rough draft | [warlord.md](classes/warlord/design/warlord.md) |

The built classes' designs each keep a "Later" or "To fix later" list of their own.
