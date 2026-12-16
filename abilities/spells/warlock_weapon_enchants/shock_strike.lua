-- Shock Strike (design/enchants.md): the warlock's weapon shocks what it strikes, and the
-- charge it leaves in the air makes the next lightning bolt cheaper and easier.
--
--   * level 6, 10 mana, 3 minutes; the scroll is 60 gold at the grizzled warlock
--   * each landed blow shocks for 2 more at level 6, rising to 4 at level 12
--   * a landed blow may ionize the air for 2 rounds: the next lightning bolt is easier to
--     cast, uses it up, and gives back 1 mana at level 6, rising to 4 at level 12

local E = sm.require('packs.warlock_weapon_enchants.enchants')

local M = {}

local S = E.settings('shock_strike', { 'proc_pct', 'proc_rounds', 'chance_add' })

M.ID = 'shock_strike'
M.IONIZED = 'shock_strike_ionized'

local CALM = 'The air around you calms.'

E.define{
  id = M.ID, name = 'shock strike', short = 'sbld', level = 6, mana = 10, rounds = 60,
  desc = { 'Charges your weapon with lightning, shocking what', 'it strikes and readying the air for a bolt.' },
  on = 'Your weapon crackles with lightning!',
  off = 'The lightning around your weapon fades.',
  cost = 60, currency = 'Gold', shops = {},
}

E.proc_kind(M.IONIZED, CALM)

--- The shock of a warlock of `level`: 2 at level 6, 4 from level 12.
function M.shock(level) return 2 + (math.max(6, math.min(level, 12)) - 6) // 3 end

--- The mana ionized air gives back: 1 at level 6, 4 from level 12.
function M.refund(level) return 1 + (math.max(6, math.min(level, 12)) - 6) // 2 end

sm.on('struck', function(p, m, b)
  if not E.on(p, M.ID) then return end
  local name = m.name
  local dealt, killed = m:damage{ amount = M.shock(p.level), element = 'lightning', by = p }
  p:tell('Your strike shocks ' .. name .. ' for ' .. dealt .. '!')
  if killed then return end
  if math.random(1, 100) <= S.proc_pct and E.proc(p, M.IONIZED, S.proc_rounds) then
    p:tell('The air around you hums with static electricity!')
  end
end)

-- easier to cast
sm.on('cast', function(p, t, spell, c)
  if spell == E.LIGHTNING_BOLT and E.has_proc(p, M.IONIZED) then
    c.chance_add = c.chance_add + S.chance_add
  end
end)

-- and cheaper: the mana back once it's cast (half of it for a failed cast, which cost
-- half)
sm.on('cast_done', function(p, t, spell, r)
  if spell ~= E.LIGHTNING_BOLT or not E.consume(p, M.IONIZED) then return end
  local back = M.refund(p.level)
  if r.outcome ~= 'success' then back = back // 2 end
  if back > 0 then p:add_mana(back) end
  p:tell(CALM)
end)

return M
