-- Shining Strike (design/enchants.md): the warlock's weapon shines like a mirror, the glare
-- blinds what it strikes, and a sunbolt at a blinded monster leaves it stumbling.
--
--   * level 10, 16 mana, 3 minutes; the scroll is 125 gold at the grizzled warlock
--   * each landed blow blinds the monster: 5% off its chance to hit, to the end of the next
--     round; fire resistance may resist it, fire immunity stops it
--   * a sunbolt at a blinded monster uses the glare up and confuses it for 3 rounds

local E = sm.require('packs.warlock_weapon_enchants.enchants')

local M = {}

local S = E.settings('shining_strike',
  { 'accuracy_pct', 'max_stacks', 'glare_rounds', 'confuse_rounds' })

M.ID = 'shining_strike'
M.CONFUSION = 63   -- the stock confusion spell

E.define{
  id = M.ID, name = 'shining strike', short = 'gldf', level = 10, mana = 16, rounds = 60,
  desc = { 'Polishes your weapon to a mirror, its glare', 'blinding what it strikes.' },
  on = 'Your weapon gleams like a mirror!',
  off = 'The gleam fades from your weapon.',
  cost = 125, currency = 'Gold', shops = {},
}

-- the blinded monsters, by id: { stacks, left (rounds), by (the player's id) }
local glared = {}
M.glared = glared

local function mid(m) return rawget(m, 'id') end

--- The glare on monster `m`, or nil.
function M.glare(m) return glared[mid(m)] end

sm.on('struck', function(p, m, b)
  if not E.on(p, M.ID) then return end
  local name = m.name
  local resist = m:resist('fire') or 0
  if resist >= 100 then
    p:tell('The glare from your mirrored weapon does nothing!')
  elseif resist > 0 and math.random(1, 100) <= resist then
    p:tell('The glare from your mirrored weapon is resisted!')
  else
    local g = glared[mid(m)] or { stacks = 0 }
    g.stacks = math.min(g.stacks + 1, S.max_stacks)
    g.left = S.glare_rounds
    g.by = rawget(p, 'id')
    glared[mid(m)] = g
    p:tell('The glare from your mirrored weapon blinds ' .. name .. '!')
  end
end)

-- a blinded monster hits less often
sm.on('fighter', function(att, def, a)
  if att.class ~= nil then return end
  local g = glared[mid(att)]
  if g then a.hit_pct = a.hit_pct - g.stacks * S.accuracy_pct end
end)

-- the glare wears off
sm.on('round_tick', function()
  for id, g in pairs(glared) do
    if g.left <= 1 then
      glared[id] = nil
      local m = sm.monster(id)
      local p = sm.player(g.by)
      local name = m.name
      if name ~= nil and p.name ~= nil then
        p:tell(name .. ' recovers from their blindness.')
      end
    else
      g.left = g.left - 1
    end
  end
end)

-- a sunbolt at a blinded monster
sm.on('cast_done', function(p, t, spell, r)
  if spell ~= E.SUNBOLT or r.outcome ~= 'success' or r.killed or r.damage <= 0 then return end
  if glared[mid(t)] == nil then return end
  glared[mid(t)] = nil
  local name = t.name
  t:add_spell(M.CONFUSION, S.confuse_rounds)
  p:tell('Your Sunbolt blinds ' .. name .. ' and they stumble around blind!')
end)

return M
