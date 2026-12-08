-- Flametongue (design/enchants.md): the warlock's weapon burns what it strikes, and the heat it
-- leaves feeds frost jet.
--
--   * level 3, 6 mana, 3 minutes; the scroll is 17 gold at the grizzled warlock and in Newhaven
--   * each landed blow burns for 1-4 more at level 3, rising to 3-7 at level 11
--   * a landed blow may heat the air around the warlock for 2 rounds: the next frost jet
--     that succeeds uses it up and cracks the target with 20% more, as cold

local E = sm.require('packs.warlock_weapon_enchants.enchants')

local M = {}

local S = E.settings('flametongue', { 'proc_pct', 'proc_rounds', 'bonus_pct' })

M.ID = 'flametongue'
M.HEAT = 'flametongue_heat'

E.define{
  id = M.ID, name = 'flametongue', short = 'ftng', level = 3, mana = 6, rounds = 60,
  desc = { 'Sheathes your weapon in flame, burning what it', 'strikes and heating the air for frost jet.' },
  on = 'Your weapon bursts into flame!',
  off = 'The flames around your weapon die away.',
  cost = 17, currency = 'Gold', shops = { E.NEWHAVEN },
}

E.proc_kind(M.HEAT, 'The air around you cools down.')

--- The burn's range for a warlock of `level`: 1-4 at level 3, 3-7 from level 11.
function M.burn_range(level)
  local l = math.max(3, math.min(level, 11)) - 3
  return 1 + l // 4, 4 + l * 3 // 8
end

sm.on('struck', function(p, m, b)
  if not E.on(p, M.ID) then return end
  local lo, hi = M.burn_range(p.level)
  local name = m.name
  local dealt, killed = m:damage{ amount = math.random(lo, hi), element = 'fire', by = p }
  p:tell('Your strike burns ' .. name .. ' for ' .. dealt .. '!')
  if killed then return end
  if math.random(1, 100) <= S.proc_pct and E.proc(p, M.HEAT, S.proc_rounds) then
    p:tell('The air around you heats up.')
  end
end)

sm.on('cast_done', function(p, t, spell, r)
  if spell ~= E.FROST_JET or r.outcome ~= 'success' then return end
  if not E.consume(p, M.HEAT) or r.killed or t == nil or r.damage <= 0 then return end
  local extra = math.max(1, (r.damage * S.bonus_pct + 50) // 100)
  local name = t.name
  local dealt = t:damage{ amount = extra, by = p }
  p:tell(name .. "'s heated body is cracked by cold for " .. dealt .. '!')
end)

return M
