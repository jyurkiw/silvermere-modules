-- The Harrier's SNIPE (design/harrier.md, "Snipe"):
--
--   SNIPE <monster> <direction>    draw a monster out of the next room and into yours
--
-- It does no damage. The monster walks in through the exit, with its group if it leads one,
-- angry at the Harrier. There's no round cost and no cooldown: it only works out of combat,
-- and it brings a fight.
--
-- The stock chase follows the trail of rooms a player has walked through, and a sniper may
-- never have been in the monster's room. So the pack walks it through the first exit, and
-- the stock chase has it from there. The walk is the game's own: a monster that never moves,
-- waits for its leader or belongs to another area stays. Never give it any_area, any_map or
-- forced: that's what keeps a boss out of the town.

local harrier = sm.require('packs.harrier.harrier')
local good = sm.require('packs.harrier.good_monsters')

local M = {}

local S = sm.settings()
if math.type(S.good_evil) ~= 'integer' or S.good_evil < 0 or S.good_evil > 300 then
  error('harrier: settings.good_evil must be a whole number from 0 to 300', 0)
end

sm.define.help{
  words = 'Snipe Sniping',
  text = table.concat({
    'SNIPE <monster> <direction> shoots at a monster in the next room: SNIPE ORC NORTH.',
    'It does no harm, but the monster comes after you, and one that leads a group',
    'brings the group. One that follows a leader stays with it: shoot the leader.',
    '',
    'You need a ranged or thrown weapon in hand, and you can\'t be fighting. There must',
    'be an open way there and back. Some monsters never leave their place, and none',
    'will leave its own part of the world.',
    '',
    'Sniping a good creature is an evil act, as attacking one is.',
  }, '\n'),
}

-- ---------------------------------------------------------------- in combat

-- p.target is only the player's own attack. A monster hitting a player who doesn't hit back
-- is a fight too, so each one that attacks a Harrier is noted with the round it was.
local round = 0
sm.on('round_tick', function() round = round + 1 end)

--- Notes that monster `m` is fighting `p`.
function M.note_fight(p, m)
  local s = sm.session(p)
  s.foes = s.foes or {}
  s.foes[m.id] = round
end

sm.on('fighter', function(att, def)
  if att.class == nil and harrier.is_harrier(def) then M.note_fight(def, att) end
end)
sm.on('monster_cast', function(m, p)
  if harrier.is_harrier(p) then M.note_fight(p, m) end
end)

--- Whether `p` is in combat: attacking something, or attacked this round or the last by a
--- monster that's still alive and in the room.
function M.in_combat(p)
  if p.target ~= nil then return true end
  local foes = sm.session(p).foes
  if foes == nil then return false end
  local fighting = false
  for id, when in pairs(foes) do
    local m = sm.monster(id)
    if round - when > 1 or m.hp == nil or m.map ~= p.map or m.room ~= p.room then
      foes[id] = nil
    else
      fighting = true
    end
  end
  return fighting
end

-- ---------------------------------------------------------------- the checks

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

-- the exits a shot goes through, and a monster comes back by
local CLEAR = { normal = true, door = true, gate = true }

local USAGE = 'Usage: SNIPE <monster> <direction>'
-- the one line for no exit and for every exit that won't do, so a hidden one isn't given away
local NO_SHOT = 'You have no shot that way.'

-- the way from `to` back to `from`, by an exit a monster can take now; else nil, and
-- whether there's one that's shut
local function way_back(from, to)
  local exits, shut = sm.room.exits(to.map, to.room), false
  for _, dir in ipairs(sm.room.directions) do
    local e = exits[dir]
    if e and e.map == from.map and e.room == from.room and CLEAR[e.kind] then
      if e.open then return dir end
      shut = true
    end
  end
  return nil, shut
end

-- the first monster whose name, or a word of it, starts with `word`
local function named(monsters, word)
  word = word:lower()
  for _, m in ipairs(monsters) do
    local name = m.name:lower()
    if name:sub(1, #word) == word then return m end
    for w in name:gmatch('%S+') do
      if w:sub(1, #word) == word then return m end
    end
  end
end

--- Whether someone else is fighting `m`: another player, or a pet.
function M.taken(p, m)
  if m:target() ~= nil then return true end
  for _, q in ipairs(sm.players()) do
    if q.id ~= p.id and q.target == m.id then return true end
    for _, pet in ipairs(q:pets()) do
      local t = pet:target()
      if t ~= nil and t.id == m.id then return true end
    end
  end
  return false
end

-- "the orc", but "Captain Janus"
local function the(name)
  if name:match('^%u') then return name end
  return 'the ' .. name
end
local function The(name) return (the(name):gsub('^%l', string.upper)) end

--- Why `p` can't snipe the monster `word` names to the `dir` now, or nil and the plan:
--- { m, back }.
function M.check(p, word, dir)
  local w = harrier.weapon(p)
  if w == nil or not harrier.may_wield(w) then
    return 'You need a ranged or thrown weapon in hand to snipe.'
  end
  if M.in_combat(p) then return 'You are already fighting!' end
  local e = sm.room.exits(p.map, p.room)[dir]
  if e == nil or not CLEAR[e.kind] then return NO_SHOT end
  if not e.open then return 'The way ' .. dir .. ' is shut.' end
  local back, shut = way_back(p, e)
  if back == nil then
    if shut then return 'The way back from there is shut.' end
    return 'Nothing could reach you from there.'
  end
  if sm.room.flags(p.map, p.room).protected then return 'You may not fight here.' end
  if sm.room.flags(e.map, e.room).protected then return 'You may not fight in there.' end
  local m = named(sm.room.monsters(e.map, e.room), word)
  if m == nil then return 'There is no ' .. word .. ' that way.' end
  if M.taken(p, m) then return 'Someone else is fighting ' .. the(m.name) .. '.' end
  return nil, { m = m, back = back }
end

-- ---------------------------------------------------------------- the shot

local TO = { up = 'upward', down = 'downward' }
local FROM = { up = 'from above', down = 'from below' }
local function towards(dir) return TO[dir] or 'to the ' .. dir end
local function from(dir) return FROM[dir] or 'from the ' .. dir end

-- why a monster didn't come (m:walk's reason): what the Harrier is told
local STAYS = {
  stationary = "%s doesn't move.",
  refused = "%s won't come this way.",
  waiting = "%s won't leave its leader.",
  full = "There's no room for %s here.",
}
local CANT = "%s can't reach you."

local function shoot(p, dir, plan)
  local m, back = plan.m, plan.back
  local name = m.name
  -- An evil act is charged first: the monster is after the player once it's angry, and the
  -- stock game charges nothing for attacking one that is. Someone the game won't let do evil
  -- (forced lawful, or too evil already) may not attack a good monster, so may not snipe one.
  if S.good_evil > 0 and good.is_good(m) and not p:add_evil(S.good_evil) then
    p:tell('You may not attack ' .. the(name) .. '.')
    return
  end
  local throws = harrier.weapon(p):has_tag('thrown')
  local act, acts = 'loose a shot ', ' looses a shot '
  if throws then act, acts = 'throw your weapon ', ' throws a weapon ' end
  p:tell('You ' .. act .. towards(dir) .. '. ' .. The(name) .. ' turns your way!')
  p:say_room(p.name .. acts .. towards(dir) .. '.')
  sm.room.tell(m.map, m.room, (throws and 'A thrown weapon' or 'A shot') .. ' flies in '
    .. from(back) .. ' and startles ' .. the(name) .. '!')
  local came, why = m:walk(back)
  if not came then
    local line = STAYS[why] or CANT
    p:tell((line:format(why == 'full' and the(name) or The(name))))
    return
  end
  -- anger is false if something on the way (a trap, a script) killed or moved it
  if m:anger(p) then M.note_fight(p, m) end
end

sm.command{
  word = 'snipe', min = 3,
  allow = harrier.is_harrier,
  run = function(p, words, rest)
    local word, last = rest:match('^%s*(.-)%s+(%S+)%s*$')
    local dir = last and M.direction(last)
    if dir == nil or word == '' then
      p:tell(USAGE)
      return true
    end
    local why, plan = M.check(p, word, dir)
    if why then
      p:tell(why)
      return true
    end
    shoot(p, dir, plan)
    return true
  end,
}

return M
