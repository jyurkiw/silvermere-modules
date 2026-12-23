-- Bands (design/events.md, section 3): a few monsters of an event that go somewhere together, and
-- the fights between the event's sides, seen or not. events.lua has the event itself.
--
--   events.define{ ...,
--     sides = {                                         -- kinds at war, wherever they meet
--       raiders = { kinds = { ORC, GOBLIN }, players = true },   -- goes for players too
--       city = { kinds = { GUARD, RUNNER }, first = { RUNNER } },  -- gone for before the others
--     },
--     bands = { raiders = {
--       route = { { map = 18, room = 60 }, { map = 1, room = 297 } },  -- and any between
--       pace = 15,                                      -- seconds a room
--       arrive = 'A band of raiders comes in from %s.', leave = 'The raiders go off to %s.',
--       step = function(ev, band) end, arrived = fn, gone = fn,
--     } },
--   }
--   local band = ev:band('raiders', { ORC, ORC, GOBLIN })
--
-- The monsters are real ones, pinned so that they act with nobody near. Give their kinds the type
-- Lair, which the game never wanders.

local dbg = sm.require('packs.debugger.debugger')

local M = {}

local TICK = 3            -- seconds in a medium tick
local PATIENCE = 4        -- turns a band waits for a member that can't follow
local FAR = 4000          -- the most rooms looked through for the way between two

-- ---------------------------------------------------------------- the way

local FROM = {
  north = 'the north', south = 'the south', east = 'the east', west = 'the west',
  northeast = 'the northeast', northwest = 'the northwest', southeast = 'the southeast',
  southwest = 'the southwest', up = 'above', down = 'below',
}
local BACK = {
  north = 'south', south = 'north', east = 'west', west = 'east', northeast = 'southwest',
  southwest = 'northeast', northwest = 'southeast', southeast = 'northwest', up = 'down', down = 'up',
}
-- the exits a monster takes, but for a shut one
local WALKED = { normal = true, key = true, action = true, door = true, gate = true, block_guard = true,
                 spell_trap = true, map_change = true }

local function key(map, room) return map .. '/' .. room end

-- The shortest way between two rooms: { { map, room, dir }, ... }, each with the way on to the
-- next, or nil when there's none.
local function way(from, to)
  local start, goal = key(from.map, from.room), key(to.map, to.room)
  local came, queue, at = { [start] = {} }, { { map = from.map, room = from.room } }, 1
  while queue[at] and not came[goal] and at <= FAR do
    local r = queue[at]
    at = at + 1
    local exits = sm.room.exits(r.map, r.room)
    for _, dir in ipairs(sm.room.directions) do
      local e = exits[dir]
      if e and WALKED[e.kind] and e.open ~= false and not came[key(e.map, e.room)] then
        came[key(e.map, e.room)] = { by = r, dir = dir }
        queue[#queue + 1] = { map = e.map, room = e.room }
      end
    end
  end
  if not came[goal] then return nil end
  local back, r, dir = {}, { map = to.map, room = to.room }, nil
  while r do
    back[#back + 1] = { map = r.map, room = r.room, dir = dir }
    local c = came[key(r.map, r.room)]
    r, dir = c.by, c.dir
  end
  local out = {}
  for i = #back, 1, -1 do out[#out + 1] = back[i] end
  return out
end

-- The rooms from the first of `points` through each of them to the last.
function M.path(points)
  local out = { { map = points[1].map, room = points[1].room } }
  for i = 2, #points do
    local leg = way(points[i - 1], points[i])
    if not leg then
      error(('events: no way for a monster from room %s to %s'):format(
        key(points[i - 1].map, points[i - 1].room), key(points[i].map, points[i].room)), 0)
    end
    out[#out].dir = leg[1].dir
    for j = 2, #leg do out[#out + 1] = leg[j] end
  end
  return out
end

-- ---------------------------------------------------------------- a band

local Band = {}
Band.__index = Band
local RUN = {}   -- the key a band keeps its run under

local function spec_of(band) return band[RUN].def.bands[band.type] end

local function log(band, fmt, ...)
  dbg.log('events', band[RUN].def.id, 'info', 'band %s ' .. fmt, band.type, ...)
end

local function call(band, name)
  local run, fn = band[RUN], spec_of(band)[name]
  if fn then run.call(fn, band) end
end

-- its monsters that are still alive, forgetting the others
function Band:monsters()
  local out, left = {}, {}
  for _, x in ipairs(self.members) do
    local m = sm.monster(x.id)
    -- a dead one's id may be another monster's by now
    if m and m.number == x.kind then
      out[#out + 1], left[#left + 1] = m, x
    else
      self[RUN].member[x.id] = nil
    end
  end
  self.members = left
  return out
end

-- the room it's in, or comes from while it's walking
function Band:where()
  local r = self.path[self.at]
  return r.map, r.room
end

function Band:at_end() return self.at == #self.path end

-- the rooms ahead of it, the nearest first, at most `n`
function Band:ahead(n)
  local out = {}
  for i = self.at + 1, math.min(#self.path, self.at + n) do
    out[#out + 1] = { map = self.path[i].map, room = self.path[i].room }
  end
  return out
end

-- Off to another room from where it is: true, or false when there's no way
function Band:go_to(map, room)
  local here_map, here_room = self:where()
  local ok, path = pcall(M.path, { { map = here_map, room = here_room }, { map = map, room = room } })
  if not ok then return false end
  self.path, self.at, self.points = path, 1, { path[1], { map = map, room = room } }
  self.come = false
  return true
end

local function forget(band)
  local run = band[RUN]
  for _, x in ipairs(band.members) do run.member[x.id] = nil end
  for i, b in ipairs(run.bands) do
    if b == band then table.remove(run.bands, i) break end
  end
end

-- it leaves the world
function Band:dismiss()
  for _, m in ipairs(self:monsters()) do m:despawn() end
  forget(self)
end

-- The event is done with it: its monsters stay where they are, and wake as any others do when a
-- player comes near.
function Band:release()
  for _, m in ipairs(self:monsters()) do
    m:stop()
    m:unpin()
  end
  forget(self)
end

local function add(band, kind, hp)
  local map, room = band:where()
  local m = sm.room.spawn(map, room, { monster = kind, no_delay = true, crowd = true })
  if not m then return end
  m:pin()
  if hp and hp < m.maxhp then m:damage(m.maxhp - hp) end
  band.members[#band.members + 1] = { id = m.id, kind = kind }
  band[RUN].member[m.id] = band
end

local function make(run, type_name, path, at)
  local band = setmetatable({ [RUN] = run, type = type_name, path = path, at = at, members = {}, data = {},
                              stuck = 0, wait = 0 }, Band)
  run.bands[#run.bands + 1] = band
  return band
end

local function pace_of(band) return band[RUN].fast and TICK or spec_of(band).pace end

local function route_of(run, type_name)
  local spec = run.def.bands[type_name]
  -- worked out the first time: the rooms aren't there yet while the packs load
  spec.path = spec.path or M.path(spec.route)
  return spec.path
end

-- A band of these kinds at the start of its route; `at` is another room for it to start in, with
-- no route until band:go_to. nil when there was no room for any of it.
function M.send(run, type_name, kinds, data, at)
  local path = at and { { map = at.map, room = at.room } } or route_of(run, type_name)
  local band = make(run, type_name, path, 1)
  band.data, band.wait = data or {}, pace_of(band)
  if at then band.points = { { map = at.map, room = at.room } } end
  for _, kind in ipairs(kinds) do add(band, kind) end
  if #band.members == 0 then
    forget(band)
    return nil
  end
  return band
end

-- ---------------------------------------------------------------- walking

local WALK = { any_area = true, any_map = true, quiet = true }

local function tell(map, room, text, dir)
  if text and #sm.room.players(map, room) > 0 then sm.room.tell(map, room, text:format(FROM[dir])) end
end

-- One step. A member that couldn't follow the last one catches up first, for a while.
local function step(run, band)
  local map, room = band:where()
  local here, behind = {}, {}
  for _, m in ipairs(band:monsters()) do
    if m.map == map and m.room == room then here[#here + 1] = m else behind[#behind + 1] = m end
  end
  for _, m in ipairs(behind) do
    local back = way(m, { map = map, room = room })
    if back then m:walk(back[1].dir, WALK) end
  end
  if #here == 0 or band:at_end() then return end
  if #behind > 0 and band.stuck < PATIENCE then
    band.stuck = band.stuck + 1
    return
  end
  local dir, moved = band.path[band.at].dir, 0
  for _, m in ipairs(here) do
    if m:walk(dir, WALK) then moved = moved + 1 end
  end
  if moved == 0 then return end
  band.at, band.stuck = band.at + 1, 0
  local spec, to_map, to_room = spec_of(band), band:where()
  tell(map, room, spec.leave, dir)
  tell(to_map, to_room, spec.arrive, BACK[dir])
  call(band, 'step')
end

-- ---------------------------------------------------------------- the sides

-- { [kind] = side } and { [kind] = true } for those gone for first
function M.sides(def)
  local side_of, first = {}, {}
  for name, side in pairs(def.sides or {}) do
    for _, kind in ipairs(side.kinds) do side_of[kind] = name end
    for _, kind in ipairs(side.first or {}) do first[kind] = true end
  end
  return side_of, first
end

-- the monsters in a room that are on a side: { [side] = { handle, ... } }, and how many sides
local function by_side(run, map, room)
  local out, n = {}, 0
  for _, m in ipairs(sm.room.monsters(map, room)) do
    local side = run.def.side_of[m.number]
    if side then
      if not out[side] then
        out[side], n = {}, n + 1
      end
      table.insert(out[side], m)
    end
  end
  return out, n
end

local AT_WAR = { wild = true, unseen = true }

-- Whom each one fights next round. It keeps to the enemy it has, but one whose side goes for
-- players too draws again each round from everybody there.
local function take_sides(run, map, room, sides)
  local players = #sm.room.players(map, room)
  for side, ours in pairs(sides) do
    local foes, first = {}, {}
    for other, theirs in pairs(sides) do
      if other ~= side then
        for _, m in ipairs(theirs) do
          foes[#foes + 1] = m
          if run.def.first_of[m.number] then first[#first + 1] = m end
        end
      end
    end
    local hunts = run.def.sides[side].players and players > 0
    for _, m in ipairs(ours) do
      if not m.pinned then
        -- asleep it has no strength for a blow
        m:pin()
        run.woken[m.id] = m.number
      end
      run.fighting[m.id] = true
      if #first > 0 then
        m:attack(first[math.random(#first)], AT_WAR)
      elseif hunts and math.random(#foes + players) > #foes then
        m:stop()
      elseif hunts or not m:target() then
        m:attack(foes[math.random(#foes)], AT_WAR)
      end
    end
  end
end

-- those that were only woken for a fight, once it's over
local function let_sleep(run)
  for id, kind in pairs(run.woken) do
    if not run.fighting[id] then
      local m = sm.monster(id)
      if m and m.number == kind then m:unpin() end
      run.woken[id] = nil
    end
  end
end

-- ---------------------------------------------------------------- the ticks

local function quiet(run) return #sm.players() == 0 or (run.rest or 0) > 0 end

-- once a combat round
function M.round(run)
  run.fighting = {}
  if quiet(run) then
    -- nobody on: the event stands still, and so do its fights
    if not run.stopped then
      run.stopped = true
      for _, band in ipairs(run.bands) do
        for _, m in ipairs(band:monsters()) do m:stop() end
      end
      for id in pairs(run.woken) do
        local m = sm.monster(id)
        if m then m:stop() end
      end
    end
    return
  end
  run.stopped = false
  local seen = {}
  for _, band in ipairs(run.bands) do
    local map, room = band:where()
    if not seen[key(map, room)] then
      seen[key(map, room)] = true
      local sides, n = by_side(run, map, room)
      if n > 1 then take_sides(run, map, room, sides) end
    end
  end
  let_sleep(run)
end

-- a blow struck by one of them or at it: its band stands and fights
function M.blow(run, attacker, defender)
  for _, who in ipairs{ attacker, defender } do
    local band = who.class == nil and run.member[who.id]
    if band then band.fought = true end
  end
end

-- every medium tick
function M.tick(run)
  if quiet(run) then return end
  -- a copy: a band may end, or another be sent out, on the way
  for _, band in ipairs({ table.unpack(run.bands) }) do
    if #band:monsters() == 0 then
      forget(band)
      log(band, 'is dead, at step %d of %d', band.at, #band.path)
      call(band, 'gone')
    else
      band.wait = band.wait - TICK
      if band.wait <= 0 then
        band.wait = pace_of(band)
        local _, n = by_side(run, band:where())
        if band.fought or n > 1 then
          band.fought = false
        else
          step(run, band)
        end
        if band:at_end() and not band.come and #band.members > 0 then
          band.come = true
          log(band, 'has arrived: %d of them', #band.members)
          call(band, 'arrived')
        end
      end
    end
    if run.ending then return end
  end
end

-- ---------------------------------------------------------------- saving, and after a restart

function M.save(run)
  if #run.bands == 0 then return nil end
  local out = {}
  for i, band in ipairs(run.bands) do
    local members = {}
    for _, m in ipairs(band:monsters()) do members[#members + 1] = { kind = m.number, hp = m.hp } end
    out[i] = { type = band.type, at = band.at, come = band.come, points = band.points, data = band.data,
               members = members }
  end
  return out
end

-- The bands a server stopped with. The game keeps monsters in its own rooms over a restart, but
-- not in a pack's: any of theirs still about go first.
function M.bring_back(run, saved)
  local rooms, kinds, back = {}, {}, {}
  for _, s in ipairs(saved or {}) do
    if run.def.bands[s.type] then
      local path = s.points and M.path(s.points) or route_of(run, s.type)
      back[#back + 1] = { s = s, path = path }
      for _, r in ipairs(path) do rooms[key(r.map, r.room)] = r end
      for _, x in ipairs(s.members) do kinds[x.kind] = true end
    end
  end
  for _, r in pairs(rooms) do
    for _, m in ipairs(sm.room.monsters(r.map, r.room)) do
      if kinds[m.number] then m:despawn() end
    end
  end
  for _, b in ipairs(back) do
    local band = make(run, b.s.type, b.path, math.min(b.s.at, #b.path))
    band.data, band.come, band.points, band.wait = b.s.data or {}, b.s.come, b.s.points, pace_of(band)
    for _, x in ipairs(b.s.members) do add(band, x.kind, x.hp) end
  end
end

-- the event is over: whatever it hasn't released goes
function M.clear(run)
  for _, band in ipairs({ table.unpack(run.bands) }) do band:dismiss() end
  run.fighting = {}
  let_sleep(run)
end

return M
