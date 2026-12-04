-- Accretion Blade (design/enchants.md): the warlock's blows knock loose debris that
-- gathers in the air, then pummels the monster at the end of the next round of blows or
-- on each meteor of a meteor swarm.
--
--   * level 22, 28 mana, 5 minutes; the scroll is 2,750 gold at the aged titan
--   * half of landed blows, and every critical one, add a stack of floating debris
--   * at 3 stacks the debris is active: after the warlock's next round of blows it
--     pummels the monster last struck for 5-9 a stack, or each meteor that round takes
--     9-12 a stack. Either clears every stack. Unused, it crumbles after 2 rounds
--   * all of it is cut by the monster's armour

local E = sm.require('packs.warlock_weapon_enchants.enchants')

local M = {}

local S = E.settings('accretion_blade', { 'proc_pct', 'activate_at', 'active_rounds',
  'melee_min', 'melee_max', 'meteor_min', 'meteor_max' })
for _, k in ipairs({ 'melee', 'meteor' }) do
  if S[k .. '_min'] > S[k .. '_max'] then
    error('warlock_weapon_enchants: settings.accretion_blade.' .. k .. '_min is above '
      .. k .. '_max', 0)
  end
end
if S.activate_at < 1 or S.active_rounds < 1 then
  error('warlock_weapon_enchants: settings.accretion_blade.activate_at and active_rounds '
    .. 'must be 1 or more', 0)
end

M.ID = 'accretion_blade'

E.define{
  id = M.ID, name = 'accretion blade', short = 'acbl', level = 22, mana = 28, rounds = 100,
  desc = { 'Your blows knock loose debris that gathers', 'and pummels your foe.' },
  on = 'Grit and stone begin to cling to your weapon.',
  off = 'The grit falls away from your weapon.',
  cost = 2750, currency = 'Gold', shops = { E.AGED_TITAN },
}

--- 'detritus' or 'debris', at random for each line; `cap` for a line's first word.
local function word(cap)
  local w = math.random(1, 2) == 1 and 'detritus' or 'debris'
  return cap and (w:sub(1, 1):upper() .. w:sub(2)) or w
end

local function mid(m) return rawget(m, 'id') end

--- The player's debris: { stacks, active, fresh (activated this round), left (rounds),
--- swung (blows this round), meteored, mon (the monster last struck) }.
local function debris(p)
  local st = sm.session(p)
  st.accretion = st.accretion or { stacks = 0 }
  return st.accretion
end
M.debris = debris

local function clear(d)
  d.stacks, d.active, d.fresh, d.left, d.swung, d.meteored = 0, false, false, nil, false, false
end

--- `n` rolls of min-max, summed.
local function roll(n, lo, hi)
  local total = 0
  for _ = 1, n do total = total + math.random(lo, hi) end
  return total
end

sm.on('swing', function(p, m)
  local d = debris(p)
  if d.active then d.swung, d.mon = true, mid(m) end
end)

sm.on('struck', function(p, m, b)
  local d = debris(p)
  d.mon = mid(m)
  if not E.on(p, M.ID) then return end
  if not b.critical and math.random(1, 100) > S.proc_pct then return end
  d.stacks = d.stacks + 1
  p:tell(word(true) .. ' float around the room!')
  if not d.active and d.stacks >= S.activate_at then
    d.active, d.fresh, d.left, d.swung = true, true, S.active_rounds, false
    p:tell('The area is thick with ' .. word() .. '!')
  end
end)

-- each meteor that round, while the debris is active
sm.on('cast_done', function(p, t, spell, r)
  if spell ~= E.METEOR_SWARM or r.outcome ~= 'success' or r.killed or t == nil then return end
  local d = debris(p)
  if not d.active then return end
  d.meteored = true
  local name = t.name
  local dealt = t:damage{ amount = roll(d.stacks, S.meteor_min, S.meteor_max), armour = true,
    by = p }
  p:tell('The ' .. word() .. ' pummel ' .. name .. ' for ' .. dealt .. ' damage!')
end)

local function crumble(p) p:tell('The ' .. word() .. ' crumble to the floor.') end

-- the end of each combat round: meteors cleared it, a round of blows sets it off, or it
-- waits and in time crumbles
sm.on('round_tick', function()
  for _, p in ipairs(sm.players()) do
    local d = sm.session(p).accretion
    if d == nil then
      -- nothing gathered
    elseif not d.active then
      if d.stacks > 0 and not E.on(p, M.ID) then clear(d) end
    elseif d.meteored then
      clear(d)
    elseif d.fresh then
      d.fresh, d.swung, d.left = false, false, d.left - 1
      if d.left <= 0 then
        clear(d)
        crumble(p)
      end
    elseif d.swung then
      local m = d.mon and sm.monster(d.mon)
      local name = m and m.name
      local stacks = d.stacks
      clear(d)
      if name == nil then
        crumble(p)
      else
        local dealt = m:damage{ amount = roll(stacks, S.melee_min, S.melee_max), armour = true,
          by = p }
        p:tell(word(true) .. ' pummel ' .. name .. ' for ' .. dealt .. '!')
      end
    else
      d.left = d.left - 1
      if d.left <= 0 then
        clear(d)
        crumble(p)
      end
    end
  end
end)

return M
