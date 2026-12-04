-- Athame (design/enchants.md): the warlock's weapon becomes a ritual blade, surging with
-- arcane power, and an eldritch bolt leaves an anomaly the next one sets off.
--
--   * level 17, 24 mana, 5 minutes; the scroll is 1.2 platinum (120 gold) at the Blue
--     Tower
--   * a fifth of landed blows, and every critical one, surge for 40-65 more as fire, cold
--     or lightning
--   * an eldritch bolt makes an arcane anomaly for 3 rounds: the next eldritch bolt sets
--     it off as a fireball through the room; otherwise it settles and gives back 6-9 mana

local E = sm.require('packs.warlock_weapon_enchants.enchants')

local M = {}

local S = E.settings('athame', { 'surge_pct', 'surge_min', 'surge_max', 'anomaly_rounds',
  'explosion_min', 'explosion_max', 'mana_min', 'mana_max' })
for _, k in ipairs({ 'surge', 'explosion', 'mana' }) do
  if S[k .. '_min'] > S[k .. '_max'] then
    error('warlock_weapon_enchants: settings.athame.' .. k .. '_min is above ' .. k .. '_max', 0)
  end
end

M.ID = 'athame'
M.ANOMALY = 'athame_anomaly'

E.define{
  id = M.ID, name = 'athame', short = 'atng', level = 17, mana = 24, rounds = 100,
  desc = { 'Makes your weapon a ritual blade, surging with', 'arcane fire, frost and lightning.' },
  on = 'Your weapon thrums with arcane power!',
  off = 'The arcane power drains from your weapon.',
  -- 1.2 platinum
  cost = 120, currency = 'Gold', shops = { E.BLUE_TOWER },
}

E.proc_kind(M.ANOMALY, 'The anomaly settles on your skin. You feel energized!', function(p)
  p:add_mana(math.random(S.mana_min, S.mana_max))
end)

-- the surge's elements and what they do
M.SURGES = {
  { element = 'fire', verb = 'burning' },
  { element = 'cold', verb = 'freezing' },
  { element = 'lightning', verb = 'electrocuting' },
}

sm.on('struck', function(p, m, b)
  if not E.on(p, M.ID) then return end
  if not b.critical and math.random(1, 100) > S.surge_pct then return end
  local s = M.SURGES[math.random(1, #M.SURGES)]
  local name = m.name
  local dealt = m:damage{ amount = math.random(S.surge_min, S.surge_max), element = s.element, by = p }
  p:tell('Power surges around you, ' .. s.verb .. ' ' .. name .. ' for ' .. dealt .. '!')
end)

-- the monsters in the player's room an explosion hits: not anyone's own
local function caught(p)
  local out = {}
  for _, m in ipairs(p:monsters_here()) do
    if m:owner() == nil then out[#out + 1] = m end
  end
  return out
end

sm.on('cast_done', function(p, t, spell, r)
  if spell ~= E.ELDRITCH_BOLT or r.outcome ~= 'success' then return end
  if E.consume(p, M.ANOMALY) then
    local amount = math.random(S.explosion_min, S.explosion_max)
    p:tell('An explosion rocks the room for ' .. amount .. '!')
    for _, m in ipairs(caught(p)) do
      m:damage{ amount = amount, element = 'fire', by = p }
    end
  elseif E.on(p, M.ID) then
    E.proc(p, M.ANOMALY, S.anomaly_rounds)
    p:tell('An arcane anomaly forms nearby and floats towards you.')
  end
end)

return M
