-- Feedback, for operators, through the debugger:
--
--   #feedback <text>             notes the text, with the room you stand in
--   #debug feedback [page]       what was noted, newest first
--   #debug feedback here [page]  the same, for this room
--   #debug feedback done <id>    marks one as dealt with
--
-- Everything after #feedback is text, whatever it says: reading is under #debug so that no
-- feedback can be taken for a command. Kept in the pack's own table (migrations/).

local dbg = sm.require('packs.debugger.debugger')
local utc = sm.require('packs.debugger.markers').utc

local LIMIT = 240   -- characters of text; the game takes lines of up to 254, #feedback included
local PAGE = 10

local entries = sm.store('entries')
local last          -- the newest entry's id, once read

local function add(p, text)
  if not last then
    local newest = 0
    for id in entries:rows() do newest = math.max(newest, id) end
    last = newest
  end
  local id = last + 1
  entries:put{ id = id, written_at = sm.now(), name = p.name, map = p.map, room = p.room, text = text }
  last = id
  return id
end

-- Calls fn. When it fails (no table to write to, a full one), says `problem` and logs why:
-- an error left to the game would hand the line on to it, to be said aloud.
local function try(p, problem, fn, ...)
  local ok, result = pcall(fn, ...)
  if ok then return result end
  p:tell(problem .. ' The server log says why.', 'red')
  sm.log('error', problem .. ' ' .. tostring(result))
end

dbg.word('feedback', {
  word = 'feedback', usage = '<text>', help = 'notes the text, with the room you stand in',
  run = function(p, _, text)
    if text == '' then
      p:tell('#feedback <text> notes it, with the room you stand in. #debug feedback shows what was noted.')
      return
    end
    local length = utf8.len(text) or #text
    if length > LIMIT then
      p:tell(('Not saved: that is %d characters, and %d is the most.'):format(length, LIMIT), 'red')
      return
    end
    local id = try(p, 'Your feedback was not saved.', add, p, text)
    if id then p:tell(('Noted as %d, for map %d, room %d.'):format(id, p.map, p.room)) end
  end,
})

-- the entries, newest first; `at` (a player) for the room they stand in only
local function newest_first(at)
  local list = {}
  for _, e in entries:rows() do
    if not at or (e.map == at.map and e.room == at.room) then table.insert(list, e) end
  end
  table.sort(list, function(a, b) return a.id > b.id end)
  return list
end

local function show(p, at, page)
  local list = try(p, 'The feedback can\'t be read.', newest_first, at)
  if not list then return end
  if #list == 0 then
    p:tell(at and 'No feedback for this room.' or 'No feedback yet.')
    return
  end
  local pages = (#list + PAGE - 1) // PAGE
  page = math.min(page, pages)
  p:tell(('Feedback%s, page %d of %d:'):format(at and ' for this room' or '', page, pages))
  for i = (page - 1) * PAGE + 1, math.min(page * PAGE, #list) do
    local e = list[i]
    p:tell(('%d%s %s %s %d/%d: %s'):format(e.id, e.done and ' (done)' or '', utc(e.written_at),
      e.name, e.map, e.room, e.text))
  end
end

local function finish(id)
  local e = entries:get(id)
  if not e then return 'No feedback ' .. id .. '.' end
  e.done = true
  entries:put(e)
  return 'Feedback ' .. id .. ' is done.'
end

local USAGE = '[here] [page] | done <id>'

-- a whole number typed as digits, from 1 to what the table's id holds; nil for anything else
local function number(word)
  local n = word and word:match('^%d+$') and math.tointeger(tonumber(word))
  return n and n >= 1 and n <= 2147483647 and n or nil
end

dbg.command('feedback', {
  words = 'feedback', usage = USAGE, help = 'shows what #feedback noted, newest first',
  run = function(p, args)
    local first = args[1] and args[1]:lower()
    local id = first == 'done' and number(args[2])
    if id then
      local said = try(p, 'The feedback was not changed.', finish, id)
      if said then p:tell(said) end
      return
    end
    local here = first == 'here'
    local typed = args[here and 2 or 1]
    local page = typed == nil and 1 or number(typed)
    if not page then
      p:tell('#debug feedback ' .. USAGE)
      return
    end
    show(p, here and p or nil, page)
  end,
})
