-- World events (design/events.md): things that happen on their own, a raid say, for packs to
-- build on. An event is always in one of its stages, and moves on the game's long tick, every
-- 30 seconds.
--
--   local events = sm.require('packs.events.events')
--
--   events.define{
--     id = 'raid', name = 'The raid',
--     when = { every = { 240, 360 }, players = 1 },  -- minutes after it ends, drawn anew each time
--     -- or, too: first = { 60, 120 }, how long after the server starts, whatever was due before;
--     -- from = 'start', `every` counts from when it began
--     limit = 240,                                   -- the most long ticks it lasts
--     first = 'march',
--     stages = {
--       march = { enter = fn, tick = fn, leave = fn },
--       taken = { tick = fn, no_limit = true },
--     },
--     finish = function(ev, how) end,                -- 'won', 'lost', 'time' or 'stopped'
--   }
--
-- Every function gets `ev`: ev.data (its own values, saved), ev.stage, ev.ticks, ev.small,
-- ev:go(stage), ev:finish(how), ev:say(where, text, colour), ev:credit(p, points) and ev:ranks()
-- for who took part, and ev:band(type, kinds), ev:line(type, list) and ev:bands(type) (bands.lua has those).
--
-- Two that can't go on at once: not_with = { 'other' } keeps either from starting beside the other, and
-- not_during = { 'other' } only this one.
--
-- The schedule: M.schedule() is what's coming, soonest first; M.due(id), M.hasten(id, minutes),
-- M.put_off(id, minutes) and M.due_in(id, minutes) are for a pack to move its events about.
--
-- Where an event is gets saved in this pack's sm.saved_world, so it goes on after a restart.

local dbg = sm.require('packs.debugger.debugger')
local bands = sm.require('packs.events.bands')

local M = {}

M.REST = 4            -- long ticks an event waits after a restart, so players can log in
local MAX_MOVES = 8   -- the most stages passed through at once: more is a loop

local HOWS = { won = true, lost = true, time = true, stopped = true }

local defs = {}       -- id -> the definition
local runs = {}       -- id -> the run, while it's going
local feeds = {}      -- what #debug list says of each event

local started = sm.event{ name = 'started' }
local moved = sm.event{ name = 'stage' }
local finished = sm.event{ name = 'finished' }

local function log(id, level, fmt, ...) dbg.log('events', id, level, fmt, ...) end

-- ---------------------------------------------------------------- what is saved

-- { due, off, run = { stage, ticks, stage_ticks, data, small, credit, bands } }
local function saved(id) return sm.saved_world()[id] or {} end

local function change(id, fn)
  local s = saved(id)
  fn(s)
  sm.saved_world()[id] = next(s) and s or nil
end

local function keep(id)
  local run = runs[id]
  change(id, function(s)
    s.run = run and { stage = run.stage, ticks = run.ticks, stage_ticks = run.stage_ticks,
                      data = run.ev.data, small = run.small,
                      credit = next(run.credit) and run.credit or nil, bands = bands.save(run) } or nil
  end)
end

-- when it's next due, in the server's seconds; nil for one that isn't on a clock
local function set_due(def, wait)
  wait = wait or def.when.every
  change(def.id, function(s)
    s.due = wait and sm.now() + 60 * math.random(wait[1], wait[2]) or nil
  end)
end

-- an event is over: the wait for the next begins, unless it did when this one started
local function wait_again(def)
  if def.when.from ~= 'start' then set_due(def) end
end

-- ---------------------------------------------------------------- moving on

-- An event's own functions run one at a time. ev:go and ev:finish asked for inside one are
-- done once it's over; from anywhere else (a monster's death, say) they're done at once.
--
-- An error in one of them doesn't leave the event half moved: the rest is done, and the error
-- goes on to the engine's log after.
local function call(run, fn, ...)
  if fn == nil then return end
  run.busy = true
  local ok, why = pcall(fn, run.ev, ...)
  run.busy = false
  if not ok and not run.error then run.error = why end
end

local function stage_of(run) return run.def.stages[run.stage] end

local function ended(run, how)
  local def = run.def
  -- from here it's over, whatever goes wrong: `advance` clears up an event left like this
  run.ending = how
  call(run, stage_of(run) and stage_of(run).leave)
  call(run, def.finish, how)
  bands.clear(run)
  runs[def.id] = nil
  keep(def.id)
  wait_again(def)
  log(def.id, 'info', 'finished: %s, after %d long ticks', how, run.ticks)
  finished(def.id, how)
end

local function settle(run)
  if run.busy then return end
  local moves = 0
  while run.next and not run.ending do
    local to = run.next
    run.next = nil
    moves = moves + 1
    if to.how then
      ended(run, to.how)
    elseif moves > MAX_MOVES then
      run.error = run.error or ('events: ' .. run.def.id .. ' went through ' .. MAX_MOVES .. ' stages at once')
      ended(run, 'stopped')
    else
      call(run, stage_of(run).leave)
      local from = run.stage
      run.stage, run.stage_ticks = to.stage, 0
      log(run.def.id, 'info', 'stage %s, from %s', to.stage, from)
      moved(run.def.id, to.stage, from)
      call(run, stage_of(run).enter)
    end
  end
  if not run.ending then keep(run.def.id) end
  local why = run.error
  run.error = nil
  if why then error(why, 0) end
end

-- ---------------------------------------------------------------- what an event's functions get

local Ev = {}
local RUN = {}   -- the key an `ev` keeps its run under

-- to another stage. Of several asked for in one function the first is done, but an end
-- always comes before a stage
function Ev:go(stage)
  local run = self[RUN]
  if type(stage) ~= 'string' or not run.def.stages[stage] then
    error('ev:go: ' .. run.def.id .. ' has no stage `' .. tostring(stage) .. '`', 2)
  end
  if run.ending or run.next then return end
  run.next = { stage = stage }
  settle(run)
end

function Ev:finish(how)
  if not HOWS[how] then error("ev:finish('won', 'lost', 'time' or 'stopped')", 2) end
  local run = self[RUN]
  if run.ending or run.next and run.next.how then return end
  run.next = { how = how }
  settle(run)
end

-- a line to a room ({ map = n, room = n }), everyone on a map ({ map = n }) or everyone in the
-- game ('all')
function Ev:say(where, text, colour)
  local usage = "ev:say('all', { map = n } or { map = n, room = n }, text, colour or nil)"
  if text == nil then error(usage, 2) end
  if where == 'all' or type(where) == 'table' and math.type(where.map) == 'integer' and where.room == nil then
    for _, p in ipairs(sm.players()) do
      if where == 'all' or p.map == where.map then p:tell(tostring(text), colour) end
    end
  elseif type(where) == 'table' and math.type(where.map) == 'integer' then
    sm.room.tell(where.map, where.room, text, colour)
  else
    error(usage, 2)
  end
end

-- Points for what a player did in it, added to those they have. It's kept by the character's name, so logging off
-- loses nothing, and what the points are worth is for the event to say.
function Ev:credit(p, points)
  if type(p) ~= 'table' or p.class == nil or math.type(points) ~= 'integer' or points < 1 then
    error('ev:credit(player, points): points is a whole number, 1 or more', 2)
  end
  local credit = self[RUN].credit
  credit[p.name] = (credit[p.name] or 0) + points
end

-- who has points, the most first: { { name, points, player }, ... }. `player` is nil for one who has logged off
function Ev:ranks()
  local on, out = {}, {}
  for _, p in ipairs(sm.players()) do on[p.name] = p end
  for name, points in pairs(self[RUN].credit) do
    out[#out + 1] = { name = name, points = points, player = on[name] }
  end
  table.sort(out, function(a, b)
    if a.points ~= b.points then return a.points > b.points end
    return a.name < b.name
  end)
  return out
end

-- a band of these kinds (bands.lua), at the start of its route, or in the room `at`
function Ev:band(type_name, kinds, data, at)
  local run = self[RUN]
  if type(kinds) ~= 'table' or not run.def.bands[type_name] then
    error('ev:band: ' .. run.def.id .. ' has no band `' .. tostring(type_name) .. '`', 2)
  end
  local band = bands.send(run, type_name, kinds, data, at)
  log(run.def.id, 'info', 'band %s sent out: %d of %d', type_name, band and #band.members or 0, #kinds)
  return band
end

-- Several bands of one type, one behind the other (bands.lua): `list` has each one's kinds, the first in front,
-- and `datas` each one's data. Returns the bands.
function Ev:line(type_name, list, datas)
  local run = self[RUN]
  if type(list) ~= 'table' or type(list[1]) ~= 'table' or not (run.def.bands[type_name] or {}).route then
    error('ev:line(type, { { kinds }, ... }, { data, ... }): ' .. run.def.id .. ' needs a band `'
      .. tostring(type_name) .. '` with a route', 2)
  end
  local out = bands.send_line(run, type_name, list, datas)
  log(run.def.id, 'info', 'line of %d bands %s sent out, of %d', #out, type_name, #list)
  return out
end

-- its bands that are still about, of one type or all
function Ev:bands(type_name)
  local out = {}
  for _, band in ipairs(self[RUN].bands) do
    if (type_name == nil or band.type == type_name) and #band:monsters() > 0 then out[#out + 1] = band end
  end
  return out
end

local function new_run(def, was)
  local run = { def = def, stage = was.stage, ticks = was.ticks or 0, stage_ticks = was.stage_ticks or 0,
                small = was.small or false, fast = was.fast or false, credit = was.credit or {},
                bands = {}, member = {}, woken = {}, fighting = {}, meant = {} }
  -- a band's own functions, as the event's
  function run.call(fn, band)
    call(run, fn, band)
    settle(run)
  end
  run.ev = setmetatable({ [RUN] = run, id = def.id, data = was.data or {} }, {
    __index = function(_, k)
      if k == 'stage' or k == 'ticks' or k == 'stage_ticks' or k == 'small' or k == 'fast' then return run[k] end
      return Ev[k]
    end,
  })
  return run
end

-- ---------------------------------------------------------------- after a restart

-- an event that was going on when the server stopped
local function bring_back(def)
  local was = saved(def.id).run
  if not was then
    -- scripts load only as the server starts, so this is once a start
    if def.when.first then set_due(def, def.when.first) end
    return
  end
  local run = new_run(def, was)
  runs[def.id] = run
  if not def.stages[run.stage] then
    -- its definition has changed since
    log(def.id, 'error', 'stopped: it was in stage %s, which is gone', run.stage)
    run.next = { how = 'stopped' }
    return settle(run)
  end
  run.rest = M.REST
  bands.bring_back(run, was.bands)
  log(def.id, 'info', 'back after a restart, in stage %s', run.stage)
  call(run, def.resume)
  settle(run)
end

-- the first time anything is done with an event: whether it was going on
local function look(def)
  if def == nil or def.looked then return false end
  def.looked = true
  bring_back(def)
  return true
end

-- ---------------------------------------------------------------- starting

-- Whether the monsters that act will hold what the event brings, with as many places again for
-- everything else. If not, the event starts small, and the sysops hear about it.
local function crowded(def)
  if not def.monsters then return false end
  local list, want = sm.monster_list(), 2 * def.monsters
  local free = list.size - list.pinned
  if free >= want then return false end
  local line = ('%s starts small: it needs %d free places in the active monster list, and %d of %d are free. '
    .. 'Raise game.buffers.monsbuf to at least %d.'):format(def.name, want, free, list.size, want + list.pinned)
  sm.log('warn', line)
  for _, p in ipairs(sm.players()) do
    if p.sysop then p:tell(line, 'yellow') end
  end
  return true
end

local function rival(def)
  for id in pairs(runs) do
    if def.not_with[id] or def.not_during[id] or defs[id].not_with[def.id] then return id end
  end
end

-- why it can't start, or nil
local function cant_start(id, opts)
  local def = defs[id]
  if not def then return 'There\'s no event ' .. tostring(id) .. '.' end
  look(def)
  if runs[id] then return id .. ' is going on already.' end
  local other = rival(def)
  if other then return id .. ' can\'t go on beside ' .. other .. '.' end
  if opts.stage and not def.stages[opts.stage] then return id .. ' has no stage ' .. opts.stage .. '.' end
end

-- Starts it now. `opts`, for testing: stage, to begin in another one; fast, which bands go by;
-- small, as if the monster list were too short. Returns true, or nil and why not.
function M.start(id, opts)
  opts = opts or {}
  local why = cant_start(id, opts)
  if why then return nil, why end
  local def, first = defs[id], opts.stage or defs[id].first
  local run = new_run(def, { stage = first, fast = opts.fast })
  run.small = opts.small or crowded(def)
  runs[id] = run
  if def.when.from == 'start' then set_due(def) end
  log(id, 'info', 'started in stage %s%s', first, run.small and ', small' or '')
  started(id)
  call(run, stage_of(run).enter)
  settle(run)
  return true
end

-- Ends it: 'stopped' unless `how` says otherwise. Returns true, or nil and why not.
function M.stop(id, how)
  look(defs[id])
  local run = runs[id]
  if not run then return nil, tostring(id) .. ' isn\'t going on.' end
  if run.busy then return nil, id .. ' is in the middle of something.' end
  run.ev:finish(how or 'stopped')
  return true
end

-- Moves a running event to a stage. Returns true, or nil and why not.
function M.go(id, stage)
  look(defs[id])
  local run = runs[id]
  if not run then return nil, tostring(id) .. ' isn\'t going on.' end
  if not run.def.stages[stage] then return nil, id .. ' has no stage ' .. tostring(stage) .. '.' end
  run.ev:go(stage)
  return true
end

-- Whether it starts by itself. Kept over restarts; one that's going on isn't touched.
function M.set_off(id, off)
  if not defs[id] then return nil, 'There\'s no event ' .. tostring(id) .. '.' end
  change(id, function(s) s.off = off and true or nil end)
  if not off and not runs[id] then set_due(defs[id]) end
  return true
end

-- ---------------------------------------------------------------- the schedule

local function clock(id, minutes, name)
  if not defs[id] then error('events.' .. name .. ': no event `' .. tostring(id) .. '`', 3) end
  if minutes ~= nil and (math.type(minutes) ~= 'integer' or minutes < 0) then
    error('events.' .. name .. '(id, minutes): minutes is a whole number, 0 or more', 3)
  end
  look(defs[id])
  return saved(id).due
end

-- When it's next due, in the server's seconds (sm.now), or nil for one with no clock. What's due waits
-- for players, for its rivals, and for itself to be over.
function M.due(id) return (clock(id, nil, 'due')) end

local function move(id, due)
  change(id, function(s) s.due = due end)
  log(id, 'info', 'due in %d min', (due - sm.now()) // 60)
  return due
end

-- Sooner by so many minutes, and no sooner than now. Returns when it's due, or nil with no clock.
function M.hasten(id, minutes)
  local due = clock(id, minutes, 'hasten')
  return due and move(id, math.max(math.min(due, sm.now()), due - 60 * minutes))
end

-- later by so many
function M.put_off(id, minutes)
  local due = clock(id, minutes, 'put_off')
  return due and move(id, math.max(due, sm.now()) + 60 * minutes)
end

-- in so many from now, whatever it was
function M.due_in(id, minutes)
  return clock(id, minutes, 'due_in') and move(id, sm.now() + 60 * minutes)
end

-- The rooms a monster walks through from the first of `points` ({ map, room }) by each of them to the last, as a
-- band's route does: { { map, room, dir }, ... }. Not while the packs load.
M.path = bands.path

-- the running event's `ev`, or nil: for a pack's own hooks to reach it
function M.running(id)
  local run = runs[id]
  return run and not run.ending and run.ev or nil
end

-- every event, sorted by id: { id, name, stages, running, stage, ticks, small, off, due }
function M.list()
  local out = {}
  for id, def in pairs(defs) do
    local s, run, stages = saved(id), runs[id], {}
    for name in pairs(def.stages) do stages[#stages + 1] = name end
    table.sort(stages)
    out[#out + 1] = { id = id, name = def.name, stages = stages, first = def.first, limit = def.limit,
                      running = run ~= nil, stage = run and run.stage, ticks = run and run.ticks,
                      small = run and run.small, off = s.off or false, due = s.due }
  end
  table.sort(out, function(a, b) return a.id < b.id end)
  return out
end

-- The same, the soonest due first; after them those that wait to be started or go by chance.
function M.schedule()
  local out = M.list()
  local function at(e) return not e.off and e.due or math.huge end
  table.sort(out, function(a, b)
    if at(a) ~= at(b) then return at(a) < at(b) end
    return a.id < b.id
  end)
  return out
end

-- ---------------------------------------------------------------- the long tick

local function maybe_start(def)
  local s, when = saved(def.id), def.when
  if s.off then return end
  -- the clock runs with nobody on; what's due waits for them
  if when.every and not s.due then return set_due(def) end
  if #sm.players() < when.players or rival(def) then return end
  if when.every then
    if sm.now() < s.due then return end
  elseif not when.chance or math.random(100) > when.chance then
    return
  end
  M.start(def.id)
end

local function advance(run)
  local def = run.def
  -- a function that ran past its budget was stopped where it was
  run.busy = false
  if run.ending then
    runs[def.id] = nil
    keep(def.id)
    return wait_again(def)
  end
  -- nobody is on: it stands still, and so does its limit
  if #sm.players() == 0 then return end
  if run.rest and run.rest > 0 then
    run.rest = run.rest - 1
    return
  end
  -- counted before its own functions, so one that always fails still ends
  run.ticks, run.stage_ticks = run.ticks + 1, run.stage_ticks + 1
  local stage = stage_of(run)
  if run.ticks >= def.limit and not stage.no_limit then
    run.next = { how = 'time' }
  elseif stage.ticks and run.stage_ticks >= stage.ticks then
    run.next = { stage = stage.next }
  else
    call(run, stage.tick)
  end
  settle(run)
end

local function long_tick(def)
  if look(def) then return end
  if runs[def.id] then
    advance(runs[def.id])
  else
    maybe_start(def)
  end
end

-- What a command asks for, done on the event's next medium tick: a command's own budget is too
-- small to begin a raid with.
local asked = {}

local function soon(id, fn)
  asked[id] = asked[id] or {}
  table.insert(asked[id], fn)
  return true
end

function M.ask_start(id, opts)
  local why = cant_start(id, opts or {})
  if why then return nil, why end
  return soon(id, function() M.start(id, opts) end)
end

function M.ask_stop(id)
  look(defs[id])
  if not runs[id] then return nil, tostring(id) .. ' isn\'t going on.' end
  return soon(id, function() M.stop(id) end)
end

function M.ask_go(id, stage)
  look(defs[id])
  if not runs[id] then return nil, tostring(id) .. ' isn\'t going on.' end
  if not defs[id].stages[stage] then return nil, id .. ' has no stage ' .. tostring(stage) .. '.' end
  return soon(id, function() M.go(id, stage) end)
end

local function medium_tick(id)
  local todo = asked[id]
  asked[id] = nil
  for _, fn in ipairs(todo or {}) do fn() end
  local run = runs[id]
  if not run or run.ending or run.busy then return end
  bands.tick(run)
end

-- ---------------------------------------------------------------- defining

local function whole(v, least) return math.type(v) == 'integer' and v >= least end

local function check(ok, id, what) if not ok then error('events.define ' .. tostring(id) .. ': ' .. what, 3) end end

local function check_stages(def, id)
  check(type(def.stages) == 'table' and next(def.stages) ~= nil, id, 'stages = { name = { enter, tick, leave } }')
  check(type(def.first) == 'string' and def.stages[def.first], id, '`first` names the stage it begins in')
  for name, st in pairs(def.stages) do
    check(type(name) == 'string' and type(st) == 'table', id, 'a stage is name = { enter, tick, leave }')
    for _, key in ipairs{ 'enter', 'tick', 'leave' } do
      check(st[key] == nil or type(st[key]) == 'function', id, 'stage ' .. name .. ': `' .. key .. '` is a function')
    end
    check((st.ticks == nil) == (st.next == nil), id, 'stage ' .. name .. ': `ticks` and `next` go together')
    check(st.ticks == nil or whole(st.ticks, 1), id, 'stage ' .. name .. ': `ticks` is a whole number, 1 or more')
    check(st.next == nil or def.stages[st.next], id, 'stage ' .. name .. ': there\'s no stage ' .. tostring(st.next))
  end
end

local function check_bands(def, id)
  for name, side in pairs(def.sides or {}) do
    check(type(side) == 'table' and type(side.kinds) == 'table', id, 'side ' .. tostring(name) .. ' needs its `kinds`')
    local p = side.protect
    check(p == nil or type(p) == 'table' and type(p.by) == 'table' and type(p.whom) == 'table' and whole(p.pct, 1)
      and p.pct <= 100, id, 'side ' .. tostring(name) .. ': `protect` is { by = { kinds }, whom = { kinds }, pct = 1 to 100 }')
  end
  for name, b in pairs(def.bands or {}) do
    local what = 'band ' .. tostring(name) .. ': '
    check(type(b) == 'table' and whole(b.pace, 1), id, what .. '`pace` is the seconds it takes a room')
    check(b.route == nil or type(b.route) == 'table' and #b.route >= 2, id,
      what .. '`route` is a list of rooms, { map = n, room = n }, two or more')
    for _, key in ipairs{ 'step', 'arrived', 'gone' } do
      check(b[key] == nil or type(b[key]) == 'function', id, what .. '`' .. key .. '` is a function')
    end
  end
end

function M.define(def)
  if type(def) ~= 'table' then error('events.define{ id, name, when, limit, first, stages, finish }', 2) end
  local id = def.id
  check(type(id) == 'string' and id:match('^[a-z][a-z0-9_]*$') and #id <= 32, id, '`id` is lower-case letters, digits and _')
  check(not defs[id], id, 'defined twice')
  check(type(def.name) == 'string', id, 'it needs a `name`')
  check(whole(def.limit, 1), id, '`limit` is the most long ticks it lasts')
  check(def.monsters == nil or whole(def.monsters, 1), id, '`monsters` is the most it has out at once')
  check_stages(def, id)
  check_bands(def, id)
  for _, key in ipairs{ 'finish', 'resume' } do
    check(def[key] == nil or type(def[key]) == 'function', id, '`' .. key .. '` is a function')
  end
  local when = def.when or {}
  check(type(when) == 'table' and not (when.every and when.chance), id, '`when` has `every` or `chance`, not both')
  for _, key in ipairs{ 'every', 'first' } do
    local t = when[key]
    check(t == nil or type(t) == 'table' and whole(t[1], 1) and whole(t[2], t[1]), id,
      '`when.' .. key .. '` is { least, most } minutes')
  end
  check(when.every or not (when.first or when.from), id, '`when.first` and `when.from` need `when.every`')
  check(when.from == nil or when.from == 'start' or when.from == 'end', id, "`when.from` is 'start' or 'end'")
  check(when.chance == nil or whole(when.chance, 1) and when.chance <= 100, id, '`when.chance` is 1 to 100 percent')
  check(when.players == nil or whole(when.players, 1), id, '`when.players` is 1 or more')
  local not_with = {}
  for _, other in ipairs(def.not_with or {}) do not_with[other] = true end
  local not_during = {}
  for _, other in ipairs(def.not_during or {}) do not_during[other] = true end

  defs[id] = {
    id = id, name = def.name, limit = def.limit, monsters = def.monsters, first = def.first,
    stages = def.stages, finish = def.finish, resume = def.resume, not_with = not_with, not_during = not_during,
    sides = def.sides or {}, bands = {},
    when = { every = when.every, first = when.first, from = when.from,
             chance = when.chance, players = when.players or 1 },
  }
  for name, b in pairs(def.bands or {}) do
    local copy = {}
    for k, v in pairs(b) do copy[k] = v end
    defs[id].bands[name] = copy
  end
  defs[id].side_of, defs[id].first_of, defs[id].protected = bands.sides(def)
  feeds[id] = def.name
  dbg.register('events', { feeds = feeds })
  -- hooks for each event, registered while its own file loads: one stopped for running past
  -- its budget doesn't take the others with it
  sm.on('long_tick', function() long_tick(defs[id]) end)
  sm.on('medium_tick', function() medium_tick(id) end)
  if next(defs[id].bands) == nil then return end
  sm.on('round_tick', function() if runs[id] then bands.round(runs[id]) end end)
  sm.on('hit_roll', function(attacker, defender)
    if runs[id] then bands.blow(runs[id], attacker, defender) end
  end)
  -- at any time: some of its monsters may be about after it's over
  if next(defs[id].protected) then
    sm.on('before_attack', function(_, monster) return bands.step_in(defs[id], monster) end)
  end
end

return M
