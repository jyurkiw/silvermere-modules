-- The Armsman: the front-line fighter of the King's Bodyguard and the Royal Army, with ten
-- tactics and five maneuvers (design/Armsman.md, design/armsman-plan.md's decisions).
--
--   * class 21: 6-10 HP a level, 130% experience, no magic, fighting 4, any weapon, any armour
--   * TACTIC: a stance kept with the character, changed at most once every 5 combat rounds
--   * STRIKE, KICK, STOMP, THROW, SWEEP: maneuvers with cooldowns counted in combat rounds

local H = sm.require('packs.help-format.help_format')

local M = {}

-- debug feeds, when the debugger pack is installed (armsman/debug.md says what each line
-- means); without it these calls do nothing
local dbg
do
  local ok, d = pcall(sm.require, 'packs.debugger.debugger')
  if ok and type(d) == 'table' then dbg = d end
end
if dbg then
  dbg.register('armsman', { feeds = {
    tactic = 'tactic changes, refusals and gear fall-backs',
    maneuver = 'maneuvers used or refused, charges and cooldowns',
    combat = 'blow numbers each tactic changes; knockdowns, counters, Strike and Sweep',
    threat = 'monster target choices: Threatening and Stomp',
    throw = 'THROW: the weapon chosen, Mjolnir, the Gavel and its burn',
  } })
end
local function log(feed, level, fmt, ...)
  if dbg then dbg.log('armsman', feed, level, fmt, ...) end
end
local function wanted(feed) return dbg ~= nil and dbg.wanted('armsman', feed) end

sm.define.class{
  id = 'armsman', number = 21, name = 'Armsman',
  hp = '6-10', exp = 130, magic = 'None', fighting = 4,
  weapons = 'All', armour = 'Platemail',
  abilities = { { name = 'Bash', value = 0 } },
  titles = {
    { from = 1, title = 'Recruit' }, { from = 2, title = 'Levy' },
    { from = 5, title = 'Footman' }, { from = 10, title = 'Man-at-Arms' },
    { from = 15, title = 'Sergeant' }, { from = 20, title = 'Veteran' },
    { from = 25, title = 'Shieldbearer' }, { from = 30, title = 'Lieutenant' },
    { from = 35, title = 'Captain' }, { from = 40, title = 'Knight' },
    { from = 45, title = 'Banneret' }, { from = 50, title = 'Commander' },
    { from = 55, title = 'Marshal' }, { from = 60, title = 'Royal Guard' },
    { from = 65, title = "King's Bodyguard" }, { from = 70, title = 'Armsman' },
  },
}

sm.define.help{
  words = 'Armsmen Armsman',
  text = H.class_help{
    name = 'Armsmen', exp = 130,
    text = {
      'Armsmen are the front-line fighters of any party: any weapon, any armour, good '
        .. 'combat and hit points, and no magic of their own. They fight by stance and by '
        .. 'maneuver, and the best of them guard the King.',
    },
    stats = {
      { 'HP/Level', '6-10' }, { 'Magic', 'None' }, { 'Combat', 'Good' },
      { 'Weapons', 'Any' }, { 'Armour', 'Any' },
    },
    abilities = 'Tactics, Maneuvers. (HELP TACTICS, HELP MANEUVERS)',
  },
}

sm.define.help{
  words = 'Tactics',
  text = table.concat({
    'TACTICS (TAC) lists the tactics you know; TACTIC <name> takes another (once every',
    '5 rounds).',
    '  Balanced (1)      no change',
    '  Aggressive (1)    +20% swing speed, +5 crit, the shield gives no armour but may',
    '                    knock your foe down (10 x its DR + its AC percent a round)',
    '  Defensive (1)     shield needed: its armour counts twice; -10% swing speed, no crits',
    '  Precise (5)       no shield: +50% hit chance, +20% least damage, -10% most damage',
    '  Threatening (8)   foes are likelier to attack you; Stomp recovers a round sooner',
    '  Counter (12)      -5/1 armour; 25% chance to strike back when hit, once a round',
    '  Duck and Cover (15) shield needed: +10 + level resistance to every element',
    '  Tranquil (20)     +5% hit chance, swing speed, damage and crit; +5/1 armour',
    '  Destroyer (25)    +20% hit chance; Strike, Sweep and Throw twice before resting',
    '  Aegis (30)        foes hit 10% less often; Kick and Stomp twice before resting',
  }, '\n'),
}

-- pack.toml's [settings]; a script loaded without the pack (the tests) gets the defaults
local S = sm.settings() or {}

local function whole(v, name, lo, hi)
  if math.type(v) ~= 'integer' or v < lo or v > hi then
    error('armsman: settings.' .. name .. ' must be a whole number from ' .. lo .. ' to '
      .. hi, 0)
  end
  return v
end

local STOMP_DRAW = whole(S.stomp_draw or 50, 'stomp_draw', 0, 1000)

-- points THREATENING adds to the armsman's share of the attacks, over an even share of the
-- players in the room: 25 makes it 75% beside one other player, 45% in a room of five
local THREATEN_SHARE = whole(S.threaten_share or 25, 'threaten_share', 0, 100)

-- percent THROW adds to a thrown weapon's damage (100: double)
M.THROW_DAMAGE = whole(S.throw_damage or 100, 'throw_damage', 0, 1000)

-- rounds after any maneuver before another, or a change of tactics
M.GENERAL = whole(S.general_cooldown or 6, 'general_cooldown', 0, 1000)

-- each maneuver's own cooldown in rounds, and its line when it's ready again
local COOLDOWNS = { strike = 18, kick = 12, stomp = 12, throw = 12, sweep = 24 }
local READY = {
  strike = 'You regain your footing.',
  kick = 'You find your balance for another kick.',
  stomp = 'You catch your breath for another challenge.',
  throw = 'Your arm is ready for another throw.',
  sweep = 'Your arms recover from the sweep.',
}
for which, n in pairs(COOLDOWNS) do
  COOLDOWNS[which] = whole((S.cooldowns or {})[which] or n, 'cooldowns.' .. which, 1, 1000)
  local line = (S.ready or {})[which] or READY[which]
  if type(line) ~= 'string' or line == '' then
    error('armsman: settings.ready.' .. which .. ' must be a line of text', 0)
  end
  READY[which] = line
end

local function rounds_word(n) return n .. (n == 1 and ' round' or ' rounds') end

sm.define.help{
  words = 'Maneuvers',
  text = table.concat({
    'MANEUVERS (MAN) lists the maneuvers you know and when each is ready.',
    '',
    string.format('STRIKE (2)  next round, one crushing blow instead of all your blows. %3d rounds',
      COOLDOWNS.strike),
    string.format('KICK (4)    your foe hits 20%% less often next round.                 %3d rounds',
      COOLDOWNS.kick),
    string.format('STOMP (6)   foes turn on you next round.                             %3d rounds',
      COOLDOWNS.stomp),
    string.format('THROW (8)   throw your best throwing weapon at your foe, now.        %3d rounds',
      COOLDOWNS.throw),
    string.format('SWEEP (10)  next round, one blow at every foe here instead.          %3d rounds',
      COOLDOWNS.sweep),
    '',
    "A strike is harder to land but deals a critical hit's damage. With a second",
    'blow in the round, the damage is rolled twice and the better kept; each blow',
    string.format("after the second adds a blow's damage. Thrown weapons deal +%d%% damage.",
      M.THROW_DAMAGE),
    '',
    'After any maneuver you wait ' .. rounds_word(M.GENERAL) .. ' before another, or a change',
    'of tactics. Each maneuver also has its own cooldown, above.',
  }, '\n'),
}

local function armsman_class() return sm.id.class('armsman') end
local function is_armsman(p) return p.class ~= nil and p.class == armsman_class() end

-- ---------------------------------------------------------------- tactics

M.CHANGE_ROUNDS = 5

-- name, the level it opens at, and its shield rule ('need', 'forbid' or nil)
M.TACTICS = {
  { name = 'Balanced', level = 1 },
  { name = 'Aggressive', level = 1 },
  { name = 'Defensive', level = 1, shield = 'need' },
  { name = 'Precise', level = 5, shield = 'forbid' },
  { name = 'Threatening', level = 8 },
  { name = 'Counter Attack', level = 12 },
  { name = 'Duck and Cover', level = 15, shield = 'need' },
  { name = 'Tranquil', level = 20 },
  { name = 'Destroyer', level = 25 },
  { name = 'Aegis', level = 30 },
}
local BY_NAME = {}
for _, t in ipairs(M.TACTICS) do BY_NAME[t.name] = t end

function M.tactic(p) return sm.saved(p).tactic or 'Balanced' end

local function shield_of(p)
  local n = p:wearing('OffHand')
  if n == nil then return nil end
  local s = sm.item(n)
  -- the item's numbers are tenths; the game shows armour and DR as whole points
  return { ac = (s.ac or 0) // 10, dr = (s.dr or 0) // 10, ac_raw = s.ac or 0, dr_raw = s.dr or 0 }
end

local function shield_problem(t, p)
  local has = shield_of(p) ~= nil
  if t.shield == 'need' and not has then
    return 'You must have a shield equipped to use ' .. t.name .. ' Tactics.'
  elseif t.shield == 'forbid' and has then
    return 'You may not have a shield equipped when using ' .. t.name .. ' Tactics.'
  end
end

-- standing numbers a tactic sets (Duck and Cover's resistance)
local function apply_mods(p)
  if M.tactic(p) == 'Duck and Cover' then
    p:set_mod('resist', 10 + p.level)
  else
    p:set_mod('resist', 0)
  end
end

function M.find_tactic(word)
  word = word:lower()
  for _, t in ipairs(M.TACTICS) do
    if t.name:lower():sub(1, #word) == word then return t end
  end
end

-- ---------------------------------------------------------------- maneuvers

-- base cooldown in rounds, the level it opens at, which tactic doubles its charges
M.MANEUVERS = {
  strike = { level = 2, double = 'Destroyer' },
  kick = { level = 4, double = 'Aegis' },
  stomp = { level = 6, double = 'Aegis' },
  throw = { level = 8, double = 'Destroyer' },
  sweep = { level = 10, double = 'Destroyer' },
}
for which, m in pairs(M.MANEUVERS) do
  m.cooldown = COOLDOWNS[which]
  m.ready = READY[which]
end

local function state(p)
  local st = sm.session(p)
  st.cd = st.cd or {}          -- maneuver -> { rounds left for charge 1, charge 2 }
  st.tactic_wait = st.tactic_wait or 0
  st.general = st.general or 0  -- rounds left before any maneuver
  return st
end

function M.cooldown(p, which)
  local m = M.MANEUVERS[which]
  local cd = m.cooldown
  if which == 'stomp' and M.tactic(p) == 'Threatening' then cd = cd - 1 end
  return cd
end

-- takes a charge of `which`: the slot it came from, or nil and the rounds left when none
-- is ready
function M.take_charge(p, which)
  local st = state(p)
  local slots = st.cd[which] or { 0, 0 }
  st.cd[which] = slots
  local charges = (M.tactic(p) == M.MANEUVERS[which].double) and 2 or 1
  for i = 1, charges do
    if slots[i] <= 0 then
      slots[i] = M.cooldown(p, which)
      return i
    end
  end
  local least = slots[1]
  if charges == 2 then least = math.min(slots[1], slots[2]) end
  return nil, least
end

-- a second charge still recovering holds the tactic where it is
function M.locked(p)
  local st = state(p)
  for _, slots in pairs(st.cd) do
    if (slots[2] or 0) > 0 then return true end
  end
  return false
end

local function tick(p)
  local st = state(p)
  for which, slots in pairs(st.cd) do
    for i = 1, 2 do
      if slots[i] > 0 then
        slots[i] = slots[i] - 1
        if slots[i] == 0 then p:tell(M.MANEUVERS[which].ready) end
      end
    end
  end
  if st.general > 0 then st.general = st.general - 1 end
  if st.tactic_wait > 0 then st.tactic_wait = st.tactic_wait - 1 end
  st.stomp = nil
  st.countered = nil
  st.knocked = nil
  if wanted('maneuver') then
    local parts = {}
    for _, which in ipairs({ 'strike', 'kick', 'stomp', 'throw', 'sweep' }) do
      local s = st.cd[which]
      if s and (s[1] > 0 or s[2] > 0) then parts[#parts + 1] = which .. ' ' .. s[1] .. '/' .. s[2] end
    end
    if #parts > 0 or st.general > 0 or st.tactic_wait > 0 then
      log('maneuver', 'trace', '%s after the round: %s; general %d, tactic wait %d', p.name,
        #parts > 0 and table.concat(parts, ', ') or 'all charges ready', st.general, st.tactic_wait)
    end
  end
end

-- monsters a Kick put off balance: monster id -> rounds left
local kicked = {}

sm.on('round_tick', function()
  for _, p in ipairs(sm.players()) do
    if is_armsman(p) then tick(p) end
  end
  for id, left in pairs(kicked) do
    if left <= 1 then kicked[id] = nil else kicked[id] = left - 1 end
  end
end)

-- ---------------------------------------------------------------- the TACTIC command

local SHIELD_NOTE = { need = '(needs a shield)', forbid = '(no shield)' }

--- The TACTICS list: the tactics `p` knows, the one in use marked, each one's shield rule,
--- and when the tactic can next change.
function M.tactics_list(p)
  local now, out = M.tactic(p), { 'Your tactics (* the one you fight with):' }
  for _, t in ipairs(M.TACTICS) do
    if p.level >= t.level then
      local mark = t.name == now and ' * ' or '   '
      local note = SHIELD_NOTE[t.shield]
      out[#out + 1] = note and (mark .. string.format('%-16s', t.name) .. note) or (mark .. t.name)
    end
  end
  local st = state(p)
  if M.locked(p) then
    out[#out + 1] = 'You can change tactics once your maneuvers recover.'
  elseif st.tactic_wait > 0 then
    out[#out + 1] = 'You can change tactics in ' .. st.tactic_wait
      .. (st.tactic_wait == 1 and ' round.' or ' rounds.')
  else
    out[#out + 1] = 'TACTIC <name> takes another.'
  end
  return out
end

-- TACTICS (or TAC, TACT, TACTIC) alone lists them; with a name it takes that one
sm.command{
  word = 'tactics', min = 3,
  allow = is_armsman,
  run = function(p, words, rest)
    local now = M.tactic(p)
    if rest == '' then
      for _, line in ipairs(M.tactics_list(p)) do p:tell(line) end
      return true
    end
    local t = M.find_tactic(rest)
    if t == nil then p:tell('There is no such tactic.') return true end
    if p.level < t.level then
      log('tactic', 'info', '%s refused %s: level %d < %d', p.name, t.name, p.level, t.level)
      p:tell('You have not learned that tactic.')
      return true
    end
    if t.name == now then p:tell('You are already fighting ' .. now .. '.') return true end
    local st = state(p)
    if M.locked(p) then
      log('tactic', 'info', '%s refused %s: a second maneuver charge is recovering', p.name, t.name)
      p:tell('You can\'t change tactics until your maneuvers recover.')
      return true
    end
    if st.tactic_wait > 0 then
      log('tactic', 'info', '%s refused %s: %d rounds of the change wait left', p.name, t.name,
        st.tactic_wait)
      p:tell('You can\'t change tactics for ' .. st.tactic_wait .. ' more rounds.')
      return true
    end
    local why = shield_problem(t, p)
    if why then
      log('tactic', 'info', '%s refused %s: shield rule (%s)', p.name, t.name, t.shield)
      p:tell(why)
      return true
    end
    sm.saved(p).tactic = t.name
    st.tactic_wait = M.CHANGE_ROUNDS
    apply_mods(p)
    log('tactic', 'info', '%s: %s -> %s, no change for %d rounds', p.name, now, t.name, M.CHANGE_ROUNDS)
    p:tell('You take up ' .. t.name .. ' Tactics.')
    p:say_room(p.name .. ' shifts into a ' .. t.name:lower() .. ' stance.')
    return true
  end,
}

-- ---------------------------------------------------------------- the MANEUVERS command

M.MANEUVER_ORDER = { 'strike', 'kick', 'stomp', 'throw', 'sweep' }

--- Whether maneuver `which` is ready for `p`: "ready", "1 of 2 ready", "2 of 2 ready", or
--- "ready in N rounds".
function M.readiness(p, which)
  local slots = state(p).cd[which] or { 0, 0 }
  local charges = (M.tactic(p) == M.MANEUVERS[which].double) and 2 or 1
  local ready, least = 0, nil
  for i = 1, charges do
    if slots[i] <= 0 then
      ready = ready + 1
    elseif least == nil or slots[i] < least then
      least = slots[i]
    end
  end
  if ready == 0 then return 'ready in ' .. rounds_word(least) end
  if charges == 1 then return 'ready' end
  return ready .. ' of 2 ready'
end

--- The MANEUVERS list: the maneuvers `p` knows, whether each is ready, and its cooldown.
function M.maneuvers_list(p)
  local out = {}
  for _, which in ipairs(M.MANEUVER_ORDER) do
    if p.level >= M.MANEUVERS[which].level then
      out[#out + 1] = string.format('  %-7s %-18s %s cooldown', which:upper(),
        M.readiness(p, which), rounds_word(M.cooldown(p, which)))
    end
  end
  if #out == 0 then return { 'You have not learned any maneuvers yet.' } end
  table.insert(out, 1, 'Your maneuvers:')
  local general = state(p).general
  if general > 0 then
    out[#out + 1] = 'You can maneuver again in ' .. rounds_word(general) .. '.'
  end
  return out
end

sm.command{
  word = 'maneuvers', min = 3,
  allow = is_armsman,
  run = function(p)
    for _, line in ipairs(M.maneuvers_list(p)) do p:tell(line) end
    return true
  end,
}

-- a shield worn or taken off can break the tactic's rule: back to Balanced
sm.on('equip_changed', function(p)
  if not is_armsman(p) then return end
  local t = BY_NAME[M.tactic(p)]
  if t and shield_problem(t, p) then
    sm.saved(p).tactic = 'Balanced'
    apply_mods(p)
    log('tactic', 'info', '%s: %s -> Balanced, the gear broke its shield rule (%s)', p.name,
      t.name, t.shield)
    p:tell('Your gear no longer suits ' .. t.name .. ' Tactics; you fall back to Balanced.')
  end
end)

sm.on('login', function(p)
  if is_armsman(p) then apply_mods(p) end
end)

-- ---------------------------------------------------------------- tactics in the fight

local function speed(a, pct)
  a.energy = math.max(200, a.energy * 100 // (100 + pct))
end

-- the numbers of an Armsman's own blow
local function own_blow(p, a, d)
  local t = M.tactic(p)
  if t == 'Aggressive' then
    speed(a, 20)
    a.crit = a.crit + 5
  elseif t == 'Defensive' then
    speed(a, -10)
    a.crit = 0
  elseif t == 'Precise' then
    a.hit_pct = a.hit_pct + 50
    a.mindmg = a.mindmg * 120 // 100
    a.maxdmg = a.maxdmg * 90 // 100
  elseif t == 'Tranquil' then
    a.hit_pct = a.hit_pct + 5
    speed(a, 5)
    a.mindmg = a.mindmg * 105 // 100
    a.maxdmg = a.maxdmg * 105 // 100
    a.crit = a.crit + 5
  elseif t == 'Destroyer' then
    a.hit_pct = a.hit_pct + 20
  end
  -- what a blow of this round costs and rolls, for a readied Strike (the swing hook)
  state(p).round = { energy = a.energy, mindmg = a.mindmg, maxdmg = a.maxdmg,
                     hit_pct = a.hit_pct }
end

-- the numbers of a blow against an Armsman
local function against(p, a, d)
  local t = M.tactic(p)
  local sh = shield_of(p)
  if sh then
    if t == 'Defensive' then
      d.dv = d.dv + sh.ac
      d.dr = d.dr + sh.dr_raw
    elseif t == 'Aggressive' then
      d.dv = d.dv - sh.ac
      d.dr = d.dr - sh.dr_raw
    end
  end
  if t == 'Counter Attack' then
    d.dv = d.dv - 5
    d.dr = d.dr - 10
  elseif t == 'Tranquil' then
    d.dv = d.dv + 5
    d.dr = d.dr + 10
  elseif t == 'Aegis' then
    a.hit_pct = a.hit_pct - 10
  end
end

local function numbers(a, d)
  return string.format('energy %d dmg %d-%d crit %d hit%+d | dv %d dr %d', a.energy, a.mindmg,
    a.maxdmg, a.crit, a.hit_pct, d.dv, d.dr)
end

sm.on('fighter', function(att, def, a, d, mv)
  local show = wanted('combat') and (is_armsman(att) or is_armsman(def))
  local before = show and numbers(a, d)
  if is_armsman(att) then own_blow(att, a, d) end
  if is_armsman(def) then against(def, a, d) end
  -- a monster a Kick put off balance
  if att.class == nil and att.number ~= nil and kicked[att.id] then
    a.hit_pct = a.hit_pct - 20
    log('combat', 'trace', '%s is off balance: hit -20', tostring(att.name))
  end
  if show then
    local who = is_armsman(att) and att or def
    log('combat', 'trace', '%s %s %s -> %s (%s): %s => %s', tostring(att.name), mv,
      tostring(def.name), M.tactic(who), is_armsman(att) and 'own blow' or 'against',
      before, numbers(a, d))
  end
end)

sm.on('blow', function(att, def, b, mv)
  if is_armsman(att) then
    local st = state(att)
    -- Aggressive: the shield's weight behind the blows, once a round
    if M.tactic(att) == 'Aggressive' and not st.knocked and def.down == false then
      local sh = shield_of(att)
      if sh then
        st.knocked = true
        local roll, need = math.random(1, 100), 10 * sh.dr + sh.ac
        log('combat', 'trace', '%s Aggressive shield roll %d vs %d (10 x dr %d + ac %d)',
          att.name, roll, need, sh.dr, sh.ac)
        if roll <= need then
          def:knock_down(1)
          log('combat', 'info', '%s bowls %s over', att.name, tostring(def.name))
          att:tell('You bowl ' .. def.name .. ' over!')
        end
      end
    end
  end
  if is_armsman(def) and M.tactic(def) == 'Counter Attack' then
    local st = state(def)
    if not st.countered and (b.outcome == 'hit' or b.outcome == 'nodamage')
        and att.class == nil and math.random(1, 100) <= 25 then
      st.countered = true
      log('combat', 'info', '%s counters %s (25%%): hit -10, crit +%d', def.name,
        tostring(att.name), def.level)
      def:counter{ target = att, hit_pct = -10, crit_add = def.level }
    end
  end
end)

sm.on('counter', function(p, m, outcome, damage, killed)
  if not is_armsman(p) then return end
  if outcome == 'hit' then
    p:tell('You strike back at ' .. tostring(m.name) .. ' for ' .. damage .. ' damage!')
  else
    p:tell('You strike back at ' .. tostring(m.name) .. ', but miss.')
  end
end)

-- a draw no roll can miss: the monster turns on the armsman
local CERTAIN = 1000

-- Threatening, on one monster's choice of target: whether it turns on the armsman for
-- certain. Otherwise the game's own odds stand, an even share among the n players in the
-- room, so the armsman's share is r + (1 - r)/n; r = share * n/(n - 1) makes it an even
-- share plus THREATEN_SHARE points, whatever the number in the room.
function M.threatened(p)
  local n = #sm.room.players(p.map, p.room)
  if n < 2 then return false end
  return math.random() * 100 * (n - 1) < THREATEN_SHARE * n
end

sm.on('monster_choice', function(m, p)
  if not is_armsman(p) then return 0 end
  local draw = 0
  local threatening = M.tactic(p) == 'Threatening'
  local took = threatening and M.threatened(p)
  if took then draw = CERTAIN end
  if state(p).stomp then draw = draw + STOMP_DRAW end
  if wanted('threat') and (threatening or draw > 0) then
    log('threat', 'trace', '%s choosing among %d players: %s%s, draw %d', tostring(m.name),
      #sm.room.players(p.map, p.room), p.name,
      threatening and (took and ' Threatening took it' or ' Threatening missed') or '',
      draw)
  end
  if took then log('threat', 'info', '%s turns on %s (Threatening)', tostring(m.name), p.name) end
  return draw
end)

-- ---------------------------------------------------------------- maneuvers

local function maneuver(word, fn)
  sm.command{
    word = word, min = #word,
    allow = is_armsman,
    run = function(p, words, rest)
      local m = M.MANEUVERS[word]
      if p.level < m.level then
        log('maneuver', 'info', '%s refused %s: level %d < %d', p.name, word, p.level, m.level)
        p:tell('You have not learned to ' .. word .. ' yet.')
        return true
      end
      local st = state(p)
      if st.general > 0 then
        log('maneuver', 'info', '%s refused %s: general cooldown, %d rounds left', p.name, word,
          st.general)
        p:tell('You can\'t maneuver again for ' .. rounds_word(st.general) .. '.')
        return true
      end
      local slot, left = M.take_charge(p, word)
      if not slot then
        log('maneuver', 'info', '%s refused %s: no charge ready, %d rounds to the next', p.name,
          word, left)
        p:tell('You can\'t ' .. word .. ' for ' .. left .. ' more rounds.')
        return true
      end
      local res = fn(p, rest)
      if res == false then
        -- nothing happened: the charge comes back
        st.cd[word][slot] = 0
        log('maneuver', 'info', '%s %s: nothing done, charge %d given back', p.name, word, slot)
        return true
      end
      if type(res) == 'number' then
        -- a heavier maneuver (Mjolnir, the Gavel) takes longer to recover from
        st.cd[word][slot] = st.cd[word][slot] + res
      end
      -- the general cooldown: no maneuver, and no change of tactics, for a while
      st.general = M.GENERAL
      st.tactic_wait = math.max(st.tactic_wait, M.GENERAL)
      local charges = (M.tactic(p) == m.double) and 2 or 1
      log('maneuver', 'info', '%s %s: charge %d of %d, recovers in %d rounds (+%d), general %d',
        p.name, word, slot, charges, st.cd[word][slot], type(res) == 'number' and res or 0,
        M.GENERAL)
      return true
    end,
  }
end

local function foe(p)
  local t = p.target
  if t == nil then return nil end
  local m = sm.monster(t)
  if m.name == nil then return nil end
  return m
end

maneuver('strike', function(p)
  state(p).strike = true
  p:tell('You set your feet for a crushing strike.')
end)

maneuver('kick', function(p)
  local m = foe(p)
  if not m then p:tell('You aren\'t fighting anything to kick.') return false end
  kicked[m.id] = 1
  log('maneuver', 'info', '%s kicks %s: its hit chance -20 for 1 round', p.name, m.name)
  p:tell('You kick ' .. m.name .. ', knocking it off balance!')
  p:say_room(p.name .. ' kicks ' .. m.name .. ' off balance!')
end)

maneuver('stomp', function(p)
  state(p).stomp = true
  p:tell('You stomp your foot and roar a challenge!')
  p:say_room(p.name .. ' stomps and roars a challenge!')
end)

-- the best throwing weapon in the pack: the one with the most damage, not the wielded one
function M.best_throw(p)
  local best, best_dmg
  for _, n in ipairs(p:carries()) do
    if n ~= p.weapon then
      local it = sm.item(n)
      if it:has_tag('thrown') and not (it:has_tag('mjolnir') or it:has_tag('gavel')) then
        local dmg = (it.mindmg or 0) + (it.maxdmg or 0)
        log('throw', 'trace', '%s could throw %s (item %d): min+max %d', p.name, tostring(it.name), n, dmg)
      if best == nil or dmg > best_dmg then best, best_dmg = n, dmg end
      end
    end
  end
  return best
end

-- a throwing weapon in the pack named by THROW <item>: the first whose name starts with it
function M.named_throw(p, word)
  word = word:lower()
  for _, n in ipairs(p:carries()) do
    if n ~= p.weapon then
      local it = sm.item(n)
      if it:has_tag('thrown') and it.name:lower():sub(1, #word) == word then return n end
    end
  end
  return nil
end

-- Mjolnir and the Incineration Gavel (design/Armsman.md, "Limited throwing weapons"). A
-- plain THROW never picks them; THROW MJOLNIR or THROW INCINERATION does.
M.MJOLNIR_EXTRA, M.GAVEL_EXTRA = 3, 4
M.BURN_ROUNDS = 5

local function landed(r) return r.outcome == 'hit' or r.outcome == 'nodamage' end
local function roll(it, pct) return math.random(it.mindmg, it.maxdmg) * (100 + pct) // 100 end

-- monsters the Gavel set burning: monster id -> { left = rounds, by = the thrower's session }
M.burns = {}

function M.throw_mjolnir(p, m, w)
  local it = sm.item(w)
  p:tell('You hurl Mjolnir, and lightning cracks through the room!')
  p:say_room(p.name .. ' hurls a storm-grey hammer, and lightning cracks through the room!')
  for _, foe_m in ipairs(p:monsters_here()) do
    local name = foe_m.name
    if name ~= nil then
      -- the hammer's blow decides whether it lands; the lightning is the damage
      if landed(p:extra_blow{ target = foe_m, weapon = w, damage_pct = -100 }) then
        local dealt = foe_m:damage{ amount = roll(it, 150), element = 'lightning', by = p }
        p:tell('Lightning strikes ' .. name .. ' for ' .. dealt .. ' damage!')
      end
    end
  end
  if m.name ~= nil then
    m:stun(1)
    p:tell(m.name .. ' reels, stunned!')
  end
  return M.MJOLNIR_EXTRA
end

function M.throw_gavel(p, m, w)
  local it = sm.item(w)
  local name = m.name
  p:tell('You hurl the Incineration Gavel at ' .. name .. '!')
  p:say_room(p.name .. ' hurls a smoking gavel at ' .. name .. '!')
  if landed(p:extra_blow{ target = m, weapon = w, damage_pct = -100 }) then
    local dealt = m:damage{ amount = roll(it, 100), element = 'fire', by = p }
    p:tell('It strikes for ' .. dealt .. ' damage, and ' .. name .. ' bursts into flame!')
    if m.name ~= nil then
      M.burns[m.id] = { left = M.BURN_ROUNDS, by = p.id }
      log('throw', 'info', '%s burns for %d rounds', name, M.BURN_ROUNDS)
    end
  else
    p:tell('It misses.')
  end
  return M.GAVEL_EXTRA
end

sm.on('round_tick', function()
  for id, b in pairs(M.burns) do
    local m = sm.monster(id)
    if m.name == nil then
      M.burns[id] = nil
    else
      local by = sm.player(b.by)
      if by.name == nil then by = nil end
      local dealt = m:damage{ amount = math.random(15, 25), element = 'fire', by = by }
      log('throw', 'trace', '%s burns for %s, %d rounds left', tostring(m.name), tostring(dealt), b.left - 1)
      b.left = b.left - 1
      if b.left <= 0 then M.burns[id] = nil end
    end
  end
end)

maneuver('throw', function(p, rest)
  local m = foe(p)
  if not m then p:tell('You aren\'t fighting anything to throw at.') return false end
  local w
  if rest ~= nil and rest ~= '' then
    w = M.named_throw(p, rest)
    if w == nil then
      log('throw', 'info', '%s: no thrown weapon named %s', p.name, rest)
      p:tell('You have no ' .. rest .. ' to throw.')
      return false
    end
  else
    w = M.best_throw(p)
    if w == nil then
      log('throw', 'info', '%s: nothing tagged thrown in the pack', p.name)
      p:tell('You have nothing to throw.')
      return false
    end
  end
  local it = sm.item(w)
  log('throw', 'info', '%s throws %s (item %d, %d-%d) at %s', p.name, tostring(it.name), w,
    it.mindmg or 0, it.maxdmg or 0, tostring(m.name))
  if it:has_tag('mjolnir') then return M.throw_mjolnir(p, m, w) end
  if it:has_tag('gavel') then return M.throw_gavel(p, m, w) end
  local name, foe_name = it.name, m.name
  -- the foe's name first: a throw that kills leaves no monster to ask
  local r = p:extra_blow{ target = m, weapon = w, damage_pct = M.THROW_DAMAGE }
  if r.outcome == 'hit' then
    p:tell('You throw your ' .. name .. ' at ' .. foe_name .. ' for ' .. r.damage .. ' damage!')
  else
    p:tell('You throw your ' .. name .. ' at ' .. foe_name .. ', but miss.')
  end
  p:say_room(p.name .. ' throws ' .. p.his .. ' ' .. name .. ' at ' .. foe_name .. '!')
end)

maneuver('sweep', function(p)
  state(p).sweep = true
  p:tell('You ready a sweeping blow.')
end)

-- the most blows a round has (the game's MAX_BLOWS)
M.MAX_BLOWS = 6

-- the blows of a round with `pool` energy at `cost` a blow
function M.round_blows(pool, cost)
  return math.min(M.MAX_BLOWS, pool // math.max(1, cost))
end

-- a Strike's damage before armour, from the round's blow `r` and the `blows` it trades: a
-- critical hit's roll (twice the blow's maximum to four times it), rolled twice and the
-- better kept with a second blow; each blow after the second adds an ordinary roll
function M.strike_damage(r, blows)
  local function crit() return math.random(r.maxdmg * 2, r.maxdmg * 4) end
  local dmg = crit()
  if blows >= 2 then dmg = math.max(dmg, crit()) end
  for _ = 3, blows do
    dmg = dmg + math.random(r.mindmg, math.max(r.mindmg, r.maxdmg))
  end
  return dmg
end

-- a readied Strike takes the next round: one blow for all of the round's
local function strike_round(p, m, st)
  local r = st.round
  if r == nil then return end
  local blows = M.round_blows(p.energy, r.energy)
  -- (a blow costs at most the full pool a round starts with, so there is always one)
  if blows < 1 then return end
  st.strike = nil
  local name = m.name
  -- the blow's hit chance, less 25 and plus 1 for each 2 levels; the damage is the strike's
  local b = p:extra_blow{ target = m, hit_pct = r.hit_pct - 25 + p.level // 2,
                          damage_pct = -100 }
  p:say_room(p.name .. ' puts everything into one crushing strike at ' .. name .. '!')
  if b ~= nil and landed(b) then
    local amount = M.strike_damage(r, blows)
    local dealt = m:damage{ amount = amount, armour = true, by = p }
    log('combat', 'info', '%s Strike on %s: %d blows traded, %d rolled, %s dealt', p.name, name,
      blows, amount, tostring(dealt))
    p:tell('Your strike lands with crushing force on ' .. name .. ' for ' .. dealt
      .. ' damage!')
  else
    log('combat', 'info', '%s Strike on %s misses (%d blows traded)', p.name, name, blows)
    p:tell('Your strike misses ' .. name .. '.')
  end
  -- the strike was the round
  return false
end

-- a readied Sweep takes the next round: one blow at every foe here instead of the round's
sm.on('swing', function(p, m, n)
  if n ~= 1 or not is_armsman(p) then return end
  local st = state(p)
  if not st.sweep then
    if st.strike then return strike_round(p, m, st) end
    return
  end
  st.sweep = nil
  log('combat', 'info', '%s Sweep at %d foes', p.name, #p:monsters_here())
  p:tell('You sweep your weapon through your foes!')
  p:say_room(p.name .. ' sweeps ' .. p.his .. ' weapon through ' .. p.his .. ' foes!')
  for _, foe_m in ipairs(p:monsters_here()) do
    -- the name first: a blow that kills leaves the monster without one
    local name = foe_m.name
    if name ~= nil then
      local r = p:extra_blow{ target = foe_m }
      if r ~= nil and r.outcome == 'hit' then
        -- in the red of the game's own damage lines
        p:tell('Your sweep hits ' .. name .. ' for ' .. r.damage .. ' damage!', 'red')
        p:say_room(p.name .. "'s sweep hits " .. name .. ' for ' .. r.damage .. ' damage!',
          'red')
      elseif r ~= nil then
        p:tell('Your sweep misses ' .. name .. '.')
        p:say_room(p.name .. "'s sweep misses " .. name .. '.')
      end
    end
  end
  -- the sweep was the round
  return false
end)

return M
