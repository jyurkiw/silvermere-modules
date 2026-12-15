-- Markers (silvermere-lua design/debug-plan.md, D4), for operators: a numbered line to
-- search a log or a capture for later.
--
--   #mark [text]              set marker n: `[dbg] MARK 0042 <time> <name> <map>/<room> text`
--   #mark note <n> <text>     add a note to marker n
--   #mark list                the last 20 markers
--   #mark export              writes every marker, with its notes, to the server-side file
--                             logs/debug/debugger--<name>-markers.log beside the debug log
--
-- The marker line always goes to the screen (so a client capture has it) and to the
-- character's debug file when their mode includes the file. Markers are numbered across the
-- whole server and kept with sm.saved_world.

local dbg = sm.require('packs.debugger.debugger')

local M = {}

local function operator(p) return p.sysop == true end

-- Unix seconds -> 2026-12-15T08:00:00Z (UTC; days to a civil date, Hinnant's algorithm)
function M.utc(t)
  t = math.floor(t or 0)
  local days, secs = t // 86400, t % 86400
  local z = days + 719468
  local era = (z >= 0 and z or z - 146096) // 146097
  local doe = z - era * 146097
  local yoe = (doe - doe // 1460 + doe // 36524 - doe // 146096) // 365
  local y = yoe + era * 400
  local doy = doe - (365 * yoe + yoe // 4 - yoe // 100)
  local mp = (5 * doy + 2) // 153
  local d = doy - (153 * mp + 2) // 5 + 1
  local m = mp < 10 and mp + 3 or mp - 9
  if m <= 2 then y = y + 1 end
  return string.format('%04d-%02d-%02dT%02d:%02d:%02dZ', y, m, d, secs // 3600, secs % 3600 // 60, secs % 60)
end

local function store() return sm.saved_world() end

local function line(mk)
  local text = mk.text ~= '' and (' ' .. mk.text) or ''
  return string.format('MARK %04d %s %s %d/%d%s', mk.n, M.utc(mk.time), mk.name, mk.map, mk.room, text)
end

function M.set(p, text)
  local s = store()
  local n = (s.last_marker or 0) + 1
  s.last_marker = n
  local mk = { n = n, time = sm.now(), name = p.name, map = p.map, room = p.room, text = text or '', notes = {} }
  s:update('markers', function(list)
    list = list or {}
    list[#list + 1] = mk
    return list
  end)
  local l = line(mk)
  p:tell(l, { tag = dbg.TAG, colour = 'yellow' })
  if dbg.mode(p).file then sm.debug_write(dbg.file_name(p), l) end
  return mk
end

function M.note(n, text)
  local found = false
  store():update('markers', function(list)
    for _, mk in ipairs(list or {}) do
      if mk.n == n then
        mk.notes[#mk.notes + 1] = text
        found = true
      end
    end
    return list
  end)
  return found
end

function M.all() return store().markers or {} end

-- every marker, as the lines of the marker file
function M.export_lines()
  local out = {}
  for _, mk in ipairs(M.all()) do
    out[#out + 1] = line(mk)
    for _, note in ipairs(mk.notes) do out[#out + 1] = '    note: ' .. note end
  end
  return out
end

sm.command{
  word = '#mark', min = 4,
  allow = operator,
  run = function(p, words, rest)
    local sub = words[1] and words[1]:lower()
    if sub == 'note' then
      local n = tonumber(words[2])
      local text = rest:match('^%S+%s+%S+%s+(.+)$')
      if not n or not text then
        p:tell('#mark note <number> <text>')
      elseif M.note(n, text) then
        p:tell('Noted on marker ' .. n .. '.')
      else
        p:tell('No marker ' .. n .. '.', 'red')
      end
    elseif sub == 'list' then
      local all = M.all()
      if #all == 0 then p:tell('No markers yet.') return true end
      for i = math.max(1, #all - 19), #all do
        local k = #all[i].notes
        p:tell(line(all[i]) .. (k > 0 and (' (' .. k .. (k == 1 and ' note)' or ' notes)')) or ''))
      end
    elseif sub == 'export' then
      local name = dbg.file_name(p) .. '-markers'
      local lines = M.export_lines()
      if not sm.debug_write(name, '--- marker export, ' .. #M.all() .. ' markers') then
        p:tell('Server debug files are off: the sysop turns them on with [scripts.debug].', 'yellow')
        return true
      end
      for _, l in ipairs(lines) do sm.debug_write(name, l) end
      p:tell('Exported ' .. #M.all() .. ' markers to debugger--' .. name .. '.log.')
    else
      M.set(p, rest)
    end
    return true
  end,
}

return M
