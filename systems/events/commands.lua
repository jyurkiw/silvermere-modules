-- The sysop's commands for the world events, and the debugger's for testing them:
--
--   SYS EVENTS                         every event: going on, or when it's next due
--   SYS EVENTS START <event>           starts it now
--   SYS EVENTS STAGE <event> <stage>   moves it to a stage
--   SYS EVENTS STOP <event>            ends it, as 'stopped'
--   SYS EVENTS OFF <event>, ON         whether it starts by itself
--
--   #debug spawn event [event] [stage] [fast] [small]
--   #debug end event <event>
--   #debug event schedule                 their names, and hours:minutes until each next starts
--   #debug event due <event> <minutes>    has it start by itself in so many
--
-- Each is done within 3 seconds, on the next medium tick.

local events = sm.require('packs.events.events')
local dbg = sm.require('packs.debugger.debugger')

local function minutes(ticks) return ('%d min'):format(ticks // 2) end

local function state(e)
  if e.running then
    return ('going on, in stage %s, for %s%s'):format(e.stage, minutes(e.ticks), e.small and ', small' or '')
  end
  if e.off then return 'off' end
  if not e.due then return 'starts by chance, or when it\'s started' end
  local left = (e.due - sm.now()) // 60
  return left > 0 and ('due in %d min'):format(left) or 'due as soon as enough players are on'
end

local function show(p)
  local list = events.list()
  if #list == 0 then return p:tell('No pack has defined a world event.') end
  for _, e in ipairs(list) do p:tell(('%s (%s): %s'):format(e.id, e.name, state(e))) end
end

-- what was done, or why it wasn't
local function answer(p, done, ok, why) p:tell(ok and done or why) end

local USAGE = 'SYS EVENTS [START | STOP | ON | OFF <event>] [STAGE <event> <stage>]'

sm.command{
  word = 'sys', min = 3,
  allow = function(p) return p.sysop end,
  run = function(p, words)
    -- every other SYS command is another pack's, or the game's
    if (words[1] or ''):lower() ~= 'events' then return false end
    local what, id = (words[2] or ''):lower(), (words[3] or ''):lower()
    if what == '' then return show(p) end
    if id == '' then return p:tell(USAGE) end
    if what == 'start' then answer(p, id .. ' begins.', events.ask_start(id))
    elseif what == 'stop' then answer(p, id .. ' ends.', events.ask_stop(id))
    elseif what == 'on' then answer(p, id .. ' starts by itself again.', events.set_off(id, false))
    elseif what == 'off' then answer(p, id .. ' won\'t start by itself.', events.set_off(id, true))
    elseif what == 'stage' then
      local stage = (words[4] or ''):lower()
      answer(p, id .. ' goes to stage ' .. stage .. '.', events.ask_go(id, stage))
    else p:tell(USAGE) end
  end,
}

dbg.command('events', {
  words = 'spawn event', usage = '[event] [stage] [fast] [small]', help = 'starts a world event',
  run = function(p, args)
    if not args[1] then
      for _, e in ipairs(events.list()) do
        p:tell(('%s: %s'):format(e.id, table.concat(e.stages, ', ')))
      end
      return
    end
    local opts, id = {}, args[1]:lower()
    for i = 2, #args do
      local word = args[i]:lower()
      if word == 'fast' or word == 'small' then opts[word] = true else opts.stage = word end
    end
    answer(p, id .. ' begins.', events.ask_start(id, opts))
  end,
})

-- hours:minutes until it next starts, a minute begun counting as one; a dash for one that won't by itself
local function countdown(e)
  if e.off or not e.due then return '-' end
  local n = math.max(0, (e.due - sm.now() + 59) // 60)
  return ('%d:%02d'):format(n // 60, n % 60)
end

dbg.command('events', {
  words = 'event schedule', help = 'the world events, and hours:minutes until each next starts',
  run = function(p)
    local list = events.schedule()
    if #list == 0 then return p:tell('No pack has defined a world event.') end
    for _, e in ipairs(list) do p:tell(('%-40s %6s'):format(e.name, countdown(e))) end
  end,
})

dbg.command('events', {
  words = 'event due', usage = '<event> <minutes>', help = 'has a world event start by itself in so many minutes',
  run = function(p, args)
    local id, n = (args[1] or ''):lower(), math.tointeger(tonumber(args[2]))
    if not n or n < 0 then return p:tell('#debug event due <event> <minutes>') end
    for _, e in ipairs(events.list()) do
      if e.id == id then
        return p:tell(events.due_in(id, n) and ('%s is due in %d min.'):format(id, n) or id .. ' has no clock.')
      end
    end
    p:tell('There\'s no event ' .. id .. '.')
  end,
})

dbg.command('events', {
  words = 'end event', usage = '<event>', help = 'ends a world event as stopped',
  run = function(p, args)
    local id = (args[1] or ''):lower()
    answer(p, id .. ' ends.', events.ask_stop(id))
  end,
})
