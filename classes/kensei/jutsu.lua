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

-- the stock powers the jutsu are copied from: way of the owl (a self power with fixed
-- numbers) and, for Steady Breath, way of the troll (its heal over time)
M.OWL = 37
M.TROLL = 350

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

sm.define.message{ id = 'jutsu_silent', texts = { '', '', '' } }

local function msg(id, caster, room)
  sm.define.message{ id = id, texts = { caster, '', room } }
  return sm.id.message(id)
end

local function ends(id, ended, started)
  sm.define.message{ id = id, texts = { ended, '', started } }
  return sm.id.message(id)
end

local INVOKE = msg('jutsu_invoke', 'You invoke the %s.', '%s invokes the %s.')

-- name, short, level, Kai, desc; `lasts` (rounds), `value` and `abilities` for a lasting one
local function jutsu(t)
  sm.define.spell{
    id = t.id, like = t.like or M.OWL, name = t.name, short = t.short, desc = t.desc,
    level = t.level, mana = t.kai, energy = 0, diff = 100,
    duration = t.lasts or 0, minval = t.value, maxval = t.value,
    magery = 'Kai', msgnum = t.msgnum or sm.id.message('jutsu_silent'),
    abilities = t.abilities or {},
  }
end

-- a lasting jutsu whose work is all in this file: its slot held by a Dodge of 0
local function held(id, ended, started)
  return { { name = 'Dodge' }, { name = 'DescMsg', value = ends(id, ended, started) } }
end

jutsu{ id = 'quick_draw', name = 'quick draw jutsu', short = 'quic', level = 2, kai = 1,
  desc = { 'You strike first next round, and your first blow', 'is likelier to be critical.' } }
jutsu{ id = 'lingering_mind', name = 'lingering mind jutsu', short = 'ling', level = 3, kai = 2,
  lasts = 60, value = 10, msgnum = INVOKE,
  desc = { 'A watchful calm makes you harder to hit.' },
  abilities = { { name = 'Dodge' },
    { name = 'DescMsg', value = ends('ling_end', 'Your watchful calm fades.',
      'Your mind settles into a watchful calm.') } } }
jutsu{ id = 'spirit_shout', name = 'spirit shout jutsu', short = 'shou', level = 5, kai = 2,
  desc = { 'A shout that freezes your foe: it loses its', 'next attack.' } }
jutsu{ id = 'returning_blade', name = 'returning blade jutsu', short = 'retu', level = 7,
  kai = 6, lasts = 30, value = 0, msgnum = INVOKE,
  desc = { 'Each blow you dodge is answered with a cut,', 'once a round.' },
  abilities = held('retu_end', 'Your blade no longer answers.',
    'Your blade waits to answer every blow.') }
jutsu{ id = 'flowing_water', name = 'flowing water jutsu', short = 'flow', level = 9, kai = 3,
  lasts = 40, value = 0, msgnum = INVOKE,
  desc = { 'Your blows flow like water: each costs less', 'energy.' },
  abilities = held('flow_end', 'Your blade loses its flow.', 'Your blade flows like water.') }
jutsu{ id = 'swallows_return', name = "swallow's return jutsu", short = 'swal', level = 12,
  kai = 4,
  desc = { 'Your next blow that lands is followed at once', 'by a second cut.' } }
jutsu{ id = 'eight_directions', name = 'eight directions jutsu', short = 'eigh', level = 15,
  kai = 6,
  desc = { 'Your next round is one blow at every foe in', 'the room.' } }
jutsu{ id = 'striking_mongoose', name = 'striking mongoose jutsu', short = 'mong', level = 16,
  kai = 6,
  desc = { 'MONGOOSE <direction> [foe]: dart in, strike one', 'foe, and dart back.' } }
jutsu{ id = 'steady_breath', like = M.TROLL, name = 'steady breath jutsu', short = 'stea',
  level = 18, kai = 5, lasts = 10,
  msgnum = msg('stea_invoke', 'You invoke the %s, and your breathing steadies.',
    '%s invokes the %s.'),
  desc = { 'Steady breathing heals your wounds over time.' },
  abilities = { { name = 'Heal' },
    { name = 'DescMsg', value = ends('stea_end', 'Your breathing loses its rhythm.',
      'Your wounds close as you breathe.') } } }
jutsu{ id = 'foreseeing_eye', name = 'foreseeing eye jutsu', short = 'fore', level = 21,
  kai = 6, lasts = 3, value = 40, msgnum = INVOKE,
  desc = { 'You read every attack before it comes, for a', 'few rounds.' },
  abilities = { { name = 'Dodge' },
    { name = 'DescMsg', value = ends('fore_end', 'Your foresight dims.',
      'You see every attack before it comes!') } } }
jutsu{ id = 'sundering_cut', name = 'sundering cut jutsu', short = 'sund', level = 24, kai = 6,
  desc = { "Next round your blows find the gaps in your foe's", 'armour.' } }
jutsu{ id = 'finishing_stroke', name = 'finishing stroke jutsu', short = 'fini', level = 27,
  kai = 8,
  desc = { 'Cut down a foe below a fifth of its health with', 'one stroke.' } }
jutsu{ id = 'no_mind', name = 'no-mind jutsu', short = 'nomi', level = 30, kai = 12,
  lasts = 28, value = 0, msgnum = INVOKE,
  desc = { 'The flurry: cheaper blows, likelier to be', 'critical.' },
  abilities = held('nomi_end', 'Your mind returns to you.', 'Your mind empties; only the blade remains.') }
jutsu{ id = 'dancing_mongoose', name = 'dancing mongoose jutsu', short = 'dmng', level = 32,
  kai = 12,
  desc = { 'MONGOOSE <direction> ALL: strike every foe in', 'the next room, and dart back.' } }
jutsu{ id = 'peerless_blade', name = 'peerless blade jutsu', short = 'peer', level = 35,
  kai = 15, lasts = 60, value = 0, msgnum = INVOKE,
  desc = { 'Every round is a Quick Draw round.' },
  abilities = held('peer_end', 'Your blade is merely excellent again.',
    'Your blade is without peer!') }

sm.define.help{
  words = 'Jutsu',
  text = table.concat({
    'JUTSU (JUT) lists the jutsu you know; INVOKE <jutsu> uses one, paid for in Kai.',
    'Invoking a jutsu costs none of your round\'s energy.',
    '',
    '  Quick Draw (2)        strike first next round, +20 crit on the first blow',
    '  Lingering Mind (3)    +10 dodge for 3 minutes',
    '  Spirit Shout (5)      your foe loses its next attack',
    '  Returning Blade (7)   answer a dodged blow with a cut, once a round',
    '  Flowing Water (9)     your blows cost 15% less energy',
    "  Swallow's Return (12) your next hit is followed by a second cut",
    '  Eight Directions (15) next round, one blow at every foe in the room',
    '  Striking Mongoose (16) MONGOOSE <direction> [foe]: dart through the exit,',
    '                        strike one foe, and dart back; it follows you',
    '  Steady Breath (18)    heal over time',
    '  Foreseeing Eye (21)   +40 dodge for 3 rounds',
    '  Sundering Cut (24)    next round your blows ignore armour, +25 crit',
    '  Finishing Stroke (27) kill your foe outright below 20% of its health',
    '  No-Mind (30)          +10 crit, blows cost 25% less energy',
    '  Dancing Mongoose (32) MONGOOSE <direction> ALL: strike every foe in the',
    '                        next room, and dart back',
    '  Peerless Blade (35)   every round a Quick Draw round, for 3 minutes',
  }, '\n'),
}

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
