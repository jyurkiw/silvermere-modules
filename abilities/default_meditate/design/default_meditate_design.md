# Mana Regeneration While Resting

Mana regeneration while resting is doable as a pack mod with no engine change. One piece is missing, though: Lua can't read a class's magelvl yet.

## Health regeneration

The formulas are in crates/silvermere-rules/src/regen.rs. The engine applies them in cycles/slow.rs and cycles/fast.rs.

- Base: max((level + 20) * hea / 750, 1).
- Healing rate: if healrate is non-zero, the result becomes (healrate + 100) * regen / 100. At -100 that cancels regen entirely.
- Standing, hurt players: they get the base amount on the slow tick, every 30 seconds.
- Resting: every 21st fast tick (21 seconds), the base is tripled before the healing rate applies. HP is capped at maxhp, then the prompt is resent and the rested hooks fire.
- Example: level 10 with hea 50 gives 30*50/750 = 2 per slow tick and 6 per rest tick.

## Mana regeneration, for comparison

- Slow tick (30 s): class_stat * (level + 20) * (magelvl + 2) / 1650, then the manarate scaling. The class stat is intel for Mage, wil for Priest, the mean of the two for Druid, and cha for Bard. Kai always gets 1.
- Meditating: every 15th fast tick, the same formula without manarate.
- Resting: stock resting restores no mana, so the mod has to supply it.

## Shape of the mod

The rested(player) hook already exists. It fires on each rest tick (every 21 s), only for a resting player, and runs at Event tier. Per your fix-via-hooks rule, this is a pack-only change. The pack is probably a new one, or a rest-mana module in silvermere-modules.

-- scripts/packs/rest-mana/init.lua  (sketch)
local PCT = { [1] = 0.00, [2] = 0.02, [3] = 0.04, [4] = 0.06 }  -- of maxmana, per rest tick

```
sm.on('rested', function(p)
  if p.maxmana <= 0 or p.mana >= p.maxmana then return end
  local lvl = magelvl_of(p)                -- see the gap below
  local pct = PCT[lvl] or 0
  if pct == 0 then return end
  local n = math.max(1, math.floor(p.maxmana * pct))
  p:add_mana(n)                            -- clamps at maxmana, returns what was given
end)
```

The calls involved:

- sm.on('rested', fn) registers the hook.
- p.mana, p.maxmana, p.level, p.class, p.int, p.wil, p.cha are read-only player fields.
- p:add_mana(n) restores mana, never above the maximum, and returns what it gave. rested runs at Event tier and add_mana is an Action-tier call. I haven't confirmed Event tier may call it, so check that first. The pet-heal test in tests/lua_pets.rs:1237 calls pet:heal from rested, which is a similar case.
- A message to the player (for example p:tell(...)) is optional. Check docs/scripting.md for the exact call.

Instead of a flat percentage, you could reuse the engine formula. It scales with level and stat as well as magelvl, so Mage-3 gains more than Mage-2:
n = stat * (p.level + 20) * (lvl + 2) // 1650, with stat chosen by magery as in class_stat.

## The gap

magelvl and magery live on the class record. The Lua player object exposes only p.class (the class number) and class_name, and I found no sm.class(...) lookup. There are two ways round it:

1. Pack-side table: map class number to {magery, magelvl} in the pack. It's quick, but it duplicates class data and breaks if classes change.
2. Small engine PR: expose p.magelvl and p.magery, or sm.class(n), then do the pack change on top of it. This is cleaner and fits your hook-plus-pack pattern.

I'd go with option 2. I haven't verified the Lua class API exhaustively, so a quick grep for a class accessor in lua/api.rs is worth doing before you commit to the engine change.