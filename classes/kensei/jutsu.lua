-- The Kensei's jutsu (design/kensei.md, "Suggested jutsu"): Kai powers, invoked as a
-- Mystic's are and paid for in Kai. A jutsu that lasts holds its slot through a stock effect
-- (Dodge for the guards, the troll's heal for Steady Breath, a Dodge of 0 for those whose
-- work is all here); the rest arm a form that this file's hooks carry out.
--
-- An invoke is a quick action: it costs none of the round's energy (every jutsu has energy
-- 0, and the `cast` hook makes sure), and a typed INVOKE keeps the Kensei's auto-combat on
-- (`keeps_combat`). The Mongoose jutsu are in mongoose.lua.

local K = sm.require('packs.kensei.kensei')

local M = {}

-- rounds an armed form waits for its round before it lapses (20 rounds: 1 minute)
M.ARMED = 20
-- percent of a blow's energy Flowing Water and No-Mind take off; they add up
M.FLOW_OFF = 15
M.NOMIND_OFF = 25
-- crit chance added: the first blow of a Quick Draw or Peerless round, Swallow's second
-- cut, every blow of a Sundering round, every blow under No-Mind
M.DRAW_CRIT = 20
M.SWALLOW_CRIT = 10
M.SUNDER_CRIT = 25
M.NOMIND_CRIT = 10
-- Finishing Stroke: below this percent of its most hit points a foe can be finished; a
-- respawn wait of this many hours or more makes a boss, which can't
M.FINISH_PCT = 20
M.BOSS_HOURS = 2

local function spell(id) return sm.id.spell(id) end
local function has(p, id) return p:has_spell(spell(id)) ~= nil end

local function state(p)
  local st = sm.session(p)
  st.blows = st.blows or 0
  st.called = st.called or {}
  return st
end
M.state = state

--- The monster the Kensei is fighting, or last fought, while it's alive and in the
--- Kensei's room; nil when there's none.
function M.foe(p)
  local id = p.target or state(p).foe
  if id == nil then return nil end
  local m = sm.monster(id)
  if m.hp == nil or m.hp <= 0 or m.map ~= p.map or m.room ~= p.room then return nil end
  return m
end

local function is_boss(m) return (m.regenhrs or 0) >= M.BOSS_HOURS end
local function finishable(m) return m.hp * 100 < m.maxhp * M.FINISH_PCT end

-- ---------------------------------------------------------------- invoking

-- what a jutsu needs before it's invoked: nil when it may go, else the line why not
local NEEDS = {
  [ 'spirit_shout' ] = function(p)
    if M.foe(p) == nil then return 'You have no foe before you to shout at.' end
  end,
  [ 'finishing_stroke' ] = function(p)
    local m = M.foe(p)
    if m == nil then return 'You have no foe before you to finish.' end
    if is_boss(m) then return 'The ' .. m.name .. ' is too mighty to fall to a single stroke.' end
    if not finishable(m) then return "The " .. m.name .. " isn't weak enough for a finishing stroke." end
  end,
  [ 'eight_directions' ] = function(p)
    if #sm.room.monsters(p.map, p.room) == 0 then return 'There is no foe here to cut.' end
  end,
}

local function jutsu_id(n)
  for _, id in ipairs(K.JUTSU) do
    if spell(id) == n then return id end
  end
end

-- a typed INVOKE of a jutsu leaves the fight going
sm.on('keeps_combat', function(p, n)
  if K.is_kensei(p) and K.is_jutsu(n) then return true end
end)

sm.on('cast', function(p, target, n, c)
  if not K.is_kensei(p) or not K.is_jutsu(n) then return end
  -- an invoke is a quick action: none of the round's energy
  c.energy, c.energy_if_failed = 0, 0
  local need = NEEDS[jutsu_id(n)]
  local why = need and need(p)
  if why then
    p:tell(why)
    return false
  end
end)

local DONE = {
  quick_draw = function(p, st)
    st.quick, st.quick_fired = M.ARMED, nil
    p:tell('You settle your hand upon the hilt of your blade.')
    p:say_room(p.name .. ' settles a hand upon the hilt of a blade.')
  end,
  spirit_shout = function(p)
    local m = M.foe(p)
    if m == nil then return end
    m:stun(1)
    p:tell('You loose a piercing shout, and the ' .. m.name .. ' freezes!')
    p:say_room(p.name .. ' looses a piercing shout, and the ' .. m.name .. ' freezes!')
  end,
  swallows_return = function(p, st)
    st.swallow = M.ARMED
    p:tell('You poise your blade to turn back like a swallow.')
  end,
  eight_directions = function(p, st)
    st.eight = M.ARMED
    p:tell('You turn your blade outward, ready to cut in every direction.')
  end,
  sundering_cut = function(p, st)
    st.sunder, st.sunder_used = M.ARMED, nil
    p:tell("You fix your eye on the gaps in your foe's armour.")
  end,
  finishing_stroke = function(p)
    local m = M.foe(p)
    if m == nil then return end
    local name = m.name
    p:tell('You step through the ' .. name .. ' with a single finishing stroke!', 'red')
    p:say_room(p.name .. ' cuts the ' .. name .. ' down with a single stroke!')
    m:damage{ amount = m.hp, by = p }
  end,
}

sm.on('cast_done', function(p, target, n, r)
  if r.outcome ~= 'success' or not K.is_kensei(p) then return end
  local id = jutsu_id(n)
  local f = id and DONE[id]
  if f then f(p, state(p)) end
end)

-- ---------------------------------------------------------------- the rounds

-- Quick Draw and Peerless Blade put the Kensei first
sm.on('round_order', function(p)
  if not K.is_kensei(p) then return end
  if state(p).quick or has(p, 'peerless_blade') then return 1 end
end)

sm.on('fighter', function(att, def, a, d, mv)
  if def.kind_name ~= nil and K.is_kensei(att) then
    local st = state(att)
    st.foe = def.id
    st.blows = st.blows + 1
    if st.blows == 1 and (st.quick or has(att, 'peerless_blade')) then
      a.crit = a.crit + M.DRAW_CRIT
      if st.quick and not st.quick_fired then
        st.quick_fired = true
        att:tell('You draw and strike in a single motion!')
      end
    end
    local off = 0
    if has(att, 'flowing_water') then off = off + M.FLOW_OFF end
    if has(att, 'no_mind') then
      off = off + M.NOMIND_OFF
      a.crit = a.crit + M.NOMIND_CRIT
    end
    if off > 0 then a.energy = a.energy * (100 - off) // 100 end
    if st.sunder then
      d.dr = 0
      d.dv = d.dv // 2
      a.crit = a.crit + M.SUNDER_CRIT
      st.sunder_used = true
    end
  elseif att.kind_name ~= nil and K.is_kensei(def) then
    state(def).foe = att.id
  end
end)

-- the Finishing Stroke call-out, once a foe
local function call_out(p, m)
  local st = state(p)
  if m.hp == nil or m.hp <= 0 or st.called[m.id] or is_boss(m) or not finishable(m) then return end
  if not K.knows(p, spell('finishing_stroke')) then return end
  st.called[m.id] = true
  p:tell('The ' .. m.name .. " staggers: it's open to a finishing stroke!", 'yellow')
end

-- Swallow's Return's second cut
local function swallow(p, m, critical)
  local st = state(p)
  if m.hp == nil or m.hp <= 0 then
    -- the first cut killed it: the form waits for the next hit
    st.swallow = M.ARMED
    return
  end
  local name = m.name
  p:tell('Your blade turns back like a swallow in flight!')
  st.in_swallow = true
  local r = p:extra_blow{ target = m, crit_add = critical and 1000 or M.SWALLOW_CRIT }
  st.in_swallow = nil
  K.blow_lines(p, name, r.outcome, r.damage, r.critical)
end

sm.on('blow', function(att, def, b, mv)
  if def.kind_name ~= nil and K.is_kensei(att) then
    local st = state(att)
    if b.outcome == 'hit' and st.swallow and not st.in_swallow then
      st.swallow = nil
      local critical = b.critical
      sm.after_blow(function() swallow(att, def, critical) end)
    end
    if b.outcome == 'hit' then
      sm.after_blow(function() call_out(att, def) end)
    end
  elseif att.kind_name ~= nil and K.is_kensei(def) then
    local st = state(def)
    if b.outcome == 'dodged' and not st.countered and has(def, 'returning_blade') then
      st.countered = true
      st.counter_name = att.name
      def:counter{ target = att }
    end
  end
end)

sm.on('counter', function(p, m, outcome, damage, killed)
  if not K.is_kensei(p) then return end
  local st = state(p)
  local name = st.counter_name
  if name == nil then return end
  st.counter_name = nil
  p:tell('You answer with a returning cut!')
  K.blow_lines(p, name, outcome, damage, false)
end)

-- Eight Directions: the round is a blow at every foe in the room
sm.on('swing', function(p, m, n)
  if n ~= 1 or not K.is_kensei(p) then return end
  local st = state(p)
  if not st.eight then return end
  st.eight = nil
  p:tell('You cut in all eight directions!')
  p:say_room(p.name .. ' whirls, cutting in every direction!')
  for _, foe in ipairs(sm.room.monsters(p.map, p.room)) do
    if foe.hp ~= nil and foe.hp > 0 then
      local name = foe.name
      local r = p:extra_blow{ target = foe }
      K.blow_lines(p, name, r.outcome, r.damage, r.critical)
    end
  end
  return false
end)

-- an armed form counts down, and lapses with its line
local function count(st, key, p, line)
  if not st[key] then return end
  st[key] = st[key] - 1
  if st[key] <= 0 then
    st[key] = nil
    p:tell(line)
  end
end

sm.on('round_tick', function()
  for _, p in ipairs(sm.players()) do
    if K.is_kensei(p) then
      local st = state(p)
      st.blows = 0
      st.countered = nil
      if st.quick_fired then
        st.quick, st.quick_fired = nil, nil
      else
        count(st, 'quick', p, 'You ease your grip upon your hilt.')
      end
      if st.sunder_used then
        st.sunder, st.sunder_used = nil, nil
      else
        count(st, 'sunder', p, 'Your eye loses the gaps in the armour.')
      end
      count(st, 'swallow', p, 'You let the swallow\'s return go.')
      count(st, 'eight', p, 'You draw your blade back in.')
    end
  end
end)

return M
