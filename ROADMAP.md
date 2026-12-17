# Roadmap

What's built, what's next, and what waits on the server. Each feature's details live in its own
design doc, linked below; this file only keeps track of them. Update it when a feature lands or a
plan changes.

Last updated: 2026-12-17.

## Built

| Pack | What | Design |
|---|---|---|
| `commons` | Shared Lua helpers: room graphs and their builders (paths, side rooms, lairs, spawn groups, doors, command exits, room commands), monster building, `mock_sm` | [README](systems/commons/README.md) |
| `old_trade_road` | A new map west of Silvermere: the Western Gate, the road, the Western Bridge and its royal army squad, lairs, the orc hole, the hidden warmage camp, the giant cane toad | [old_trade_road.md](zones/old_trade_road/design/old_trade_road.md), [warmage_camp.md](zones/old_trade_road/design/warmage_camp.md) |
| `newhaven_arena` | Rooms that run on hooks | [newhaven_arena.md](zones/newhaven_arena/design/newhaven_arena.md) |
| `pets` | What a pet does once it's yours | [pets.md](systems/pets/design/pets.md) |
| `warlock_weapon_enchants` | Weapon enchant spells with scripted effects | [enchants.md](abilities/spells/warlock_weapon_enchants/design/enchants.md) |
| `invisibility` | Changing who monsters pick | [invisibility.md](abilities/spells/invisibility/design/invisibility.md) |
| Classes | Armsman (and its weapons), Kensei, Sohei, War Mage, Warden | `classes/*/design/` |
| `rng_guard` | Each pack's scripts draw from a random stream of their own, so seeded runs match the stock game | [rng_guard.lua](systems/rng_guard/rng_guard.lua) |

## Next, in this repo

1. **Exit builders, the rest:** `rb.hidden_exit` (found by searching) and `rb.concealed_exit`
   (words reveal it, then you walk it). `rb.door` and `rb.command_exit` are done. One stacked PR
   each.
2. **Spawn arrival lines:** a monster's line when it spawns, through the `before_spawn` hook.
3. **A clearer `rb.lair` error** when `genmonster` is given several monsters (it takes one;
   an arena-spawn takes `monsters`).
4. **One room graph for every pack:** all packs' rooms in one graph, defined once after every
   pack loads, so a pack can join another's rooms both ways. Open: the server has no hook that
   runs after all packs load. See the commons README, "Later: one graph for every pack".

## Waiting on silvermere-lua

Engine changes are made in silvermere-lua and filed there as issues. E1 to E4 come from
[warmage_camp.md](zones/old_trade_road/design/warmage_camp.md), section 6.

| Issue | What it unblocks |
|---|---|
| E1: changing a pack-defined room, [silvermere-lua#86](https://github.com/jyurkiw/silvermere-lua/issues/86) | Old Forde's shop in the warmage camp |
| E2: removing items from a shop, [silvermere-lua#87](https://github.com/jyurkiw/silvermere-lua/issues/87) | Old Forde as the warlock enchant vendor |
| E3: loading packs in dependency order, [silvermere-lua#88](https://github.com/jyurkiw/silvermere-lua/issues/88) | Old Forde's pack putting the Arena Entrance back |
| E4: `hitspell` on defined monsters, [silvermere-lua#89](https://github.com/jyurkiw/silvermere-lua/issues/89) | The giant cane toad's poison |
| Stale `active_monsters` rows (an issue comment) | Monsters saved under old names or counts |

Then:
- **Old Forde's pack** (`old_forde_weapon_enchant_vendor`), after E1 to E3 (silvermere-lua#86, silvermere-lua#87, silvermere-lua#88): the warlock enchant
  vendor in the warmage camp, who drops the silver athame (1%).
- **Old Forde's quest:** helps warlocks, and war mages if installed, make or earn a silver athame
  without killing him.
- **The toad's poison,** after E4 (silvermere-lua#89).

## Quests planned

- **Captain Janus** (the warmage camp): a quest giver, an alternative to the graveyard trainer
  for going from level 10 to 11.
- **Old Forde's athame quest** (above).

## Classes in design

| Class | Status | Design |
|---|---|---|
| Necromancer | second draft, open questions | [necromancer.md](classes/necromancer/design/necromancer.md) |
| Smoke Binder | first draft, open questions | [smoke_binder.md](classes/smoke_binder/design/smoke_binder.md) |
| Warlord | rough draft | [warlord.md](classes/warlord/design/warlord.md) |

The built classes' designs each keep a "Later" or "To fix later" list of their own.
