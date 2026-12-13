-- The Mongoose jutsu (design/kensei.md, "Striking Mongoose Jutsu"): from the room it stands
-- in, the Kensei darts through an exit, strikes a foe in the next room, and darts back; the
-- foe comes after it. Dancing Mongoose strikes every foe there.
--
-- Two steps, since a script can spend Kai only through an invoke (p:add_mana only gives):
--
--   MONGOOSE <direction> [foe]   readies the dart: checked, nothing spent
--   INVOKE MONG (or DMNG)        pays the Kai and darts
--
-- A readied dart is kept for one minute, and only while the Kensei stays where it readied.

local K = sm.require('packs.kensei.kensei')
local J = sm.require('packs.kensei.jutsu')
local walk = sm.require('packs.commons.commons').walk

local M = {}

-- crit chance added to the Striking Mongoose's blow
M.CRIT = 15

local SHORT = {
  n = 'north', s = 'south', e = 'east', w = 'west', ne = 'northeast', nw = 'northwest',
  se = 'southeast', sw = 'southwest', u = 'up', d = 'down',
}

--- The direction a typed word names, or nil.
function M.direction(word)
  word = word:lower()
  if SHORT[word] then return SHORT[word] end
  for _, d in ipairs(sm.room.directions) do
    if d == word then return d end
  end
end

local function striking() return sm.id.spell('striking_mongoose') end
local function dancing() return sm.id.spell('dancing_mongoose') end

local USAGE = 'Usage: MONGOOSE <direction> [foe], then INVOKE MONG (or DMNG) to dart.'
local NOTHING = 'There is nothing to strike that way.'

-- the monsters in `room` whose name has a word starting with `word`
local function named(foes, word)
  word = word:lower()
  for _, m in ipairs(foes) do
    for w in m.name:lower():gmatch('%S+') do
      if w:sub(1, #word) == word then return m end
    end
  end
end

--- Why `p` can't dart `dir` now (picking `foe`, a word or nil), or nil and the plan:
--- { dir, back, to = { map, room }, from = { map, room }, foe = monster id or nil }.
function M.check(p, dir, foe)
  if p.target ~= nil then return 'You are already fighting!' end
  if not K.has_blade(p) then return 'You need a blade in hand to strike like the mongoose.' end
  local e = sm.room.exits(p.map, p.room)[dir]
  if e == nil then return NOTHING end
  if not e.open then return 'The way ' .. dir .. ' is shut.' end
  local foes = sm.room.monsters(e.map, e.room)
  if #foes == 0 then return NOTHING end
  local pick = nil
  if foe ~= nil and foe ~= '' then
    pick = named(foes, foe)
    if pick == nil then return 'There is no ' .. foe .. ' that way.' end
  end
  local from = { map = p.map, room = p.room }
  local back = walk.way_back(from, e)
  if back == nil then return 'There is no way back from there.' end
  return nil, { dir = dir, back = back, from = from, to = { map = e.map, room = e.room },
    foe = pick and pick.id }
end

local function plan_of(p)
  local st = J.state(p)
  local plan = st.mongoose
  if plan and (plan.from.map ~= p.map or plan.from.room ~= p.room) then
    st.mongoose = nil
    plan = nil
  end
  return plan
end

sm.command{
  word = 'mongoose', min = 4,
  allow = K.is_kensei,
  run = function(p, words, rest)
    if not K.knows(p, striking()) then
      p:tell('You have not learned the mongoose jutsu.')
      return true
    end
    local word, foe = rest:match('^(%S+)%s*(.-)%s*$')
    local dir = word and M.direction(word)
    if dir == nil then
      p:tell(USAGE)
      return true
    end
    local why, plan = M.check(p, dir, foe)
    if why then
      p:tell(why)
      return true
    end
    plan.rounds = J.ARMED
    J.state(p).mongoose = plan
    p:tell('You crouch, ready to dart ' .. dir .. '. INVOKE MONG to strike'
      .. (K.knows(p, dancing()) and ', or DMNG to strike them all.' or '.'))
    return true
  end,
}

-- the check again when the jutsu is invoked: nothing spent when the dart can't go
sm.on('cast', function(p, target, n, c)
  if n ~= striking() and n ~= dancing() then return end
  if not K.is_kensei(p) then return end
  local plan = plan_of(p)
  if plan == nil then
    p:tell(USAGE)
    return false
  end
  local why = M.check(p, plan.dir, nil)
  if why then
    J.state(p).mongoose = nil
    p:tell(why)
    return false
  end
end)

-- the foes to strike, once there
local function targets(p, plan, all)
  local foes = sm.room.monsters(p.map, p.room)
  if all then return foes end
  if plan.foe then
    local m = sm.monster(plan.foe)
    if m.hp ~= nil and m.map == p.map and m.room == p.room then return { m } end
  end
  if #foes == 0 then return {} end
  return { foes[math.random(1, #foes)] }
end

local function dart(p, plan, all, cost)
  local name = p.name
  if all then
    p:tell('You dance through the exit like a mongoose among snakes!')
  else
    p:tell('You dart ' .. plan.dir .. ' like a striking mongoose!')
  end
  p:say_room(name .. ' darts ' .. plan.dir .. '!')
  local ok = walk.player(p, plan.dir)
  if not ok then
    -- the walk was refused (its line told): the Kai comes back
    p:add_mana(cost)
    return
  end
  local foes = targets(p, plan, all)
  sm.room.tell(p.map, p.room, name .. ' darts in from the ' .. plan.back
    .. ', strikes, and is gone!', nil, { except = p })
  for _, m in ipairs(foes) do
    local mname = m.name
    local r = p:extra_blow{ target = m, crit_add = all and 0 or M.CRIT }
    K.blow_lines(p, mname, r.outcome, r.damage, r.critical)
    if not r.killed and m.hp ~= nil then m:anger(p) end
  end
  if #foes == 0 then p:tell('There is nothing left to strike.') end
  if walk.player(p, plan.back) then
    p:tell('You dart back the way you came.')
    p:say_room(name .. ' darts back in from the ' .. plan.dir .. '.')
  else
    p:tell('The way back is shut!', 'red')
  end
end

sm.on('cast_done', function(p, target, n, r)
  if r.outcome ~= 'success' or not K.is_kensei(p) then return end
  if n ~= striking() and n ~= dancing() then return end
  local st = J.state(p)
  local plan = st.mongoose
  st.mongoose = nil
  if plan == nil then return end
  dart(p, plan, n == dancing(), sm.spell(n).mana)
end)

-- a readied dart lapses after a minute
sm.on('round_tick', function()
  for _, p in ipairs(sm.players()) do
    if K.is_kensei(p) then
      local st = J.state(p)
      local plan = st.mongoose
      if plan then
        plan.rounds = plan.rounds - 1
        if plan.rounds <= 0 then
          st.mongoose = nil
          p:tell('You straighten, and let the dart go.')
        end
      end
    end
  end
end)

return M
