-- The debugger (silvermere-lua design/debug-plan.md, phase 2): a library other packs log
-- through, and the operators' way to watch it.
--
--   local dbg = sm.require('packs.debugger.debugger')
--   -- pack.toml: depends = [{ name = "debugger", source = "jyurkiw/silvermere-modules:tools/debugger" }]
--   dbg.register('war_mage', { feeds = { spellstrike = 'Spellstrike triggers and refusals' } })
--   dbg.log('war_mage', 'spellstrike', 'info', 'triggered on %s for %d', m.name, dmg)
--
-- A line goes to every character subscribed to that pack and feed at that level or
-- above. dbg.log returns at once when nobody is, so packs can leave their lines in.

local M = {}

-- levels, quietest first: a subscription at `info` gets `error` and `info` lines
M.LEVELS = { 'error', 'info', 'trace' }
local RANK = { error = 1, info = 2, trace = 3 }
M.TAG = 'dbg'
M.COLOUR = 'cyan'

local packs = {}     -- pack -> { feeds = { feed -> description }, names = sorted feeds }
local subs = {}      -- session id -> { player = p, feeds = { 'pack.feed' -> rank } }
local listening = {} -- 'pack.feed' -> how many subscribed sessions
local commands = {}  -- 'spawn event' -> { pack, words, usage, help, run }
local own_words = {}  -- 'feedback' -> { pack, word, usage, help, run }
local modes = {}     -- session id -> { screen = bool, file = bool }; screen only by default

local line_event = sm.event{ name = 'line' }

-- who may use the debugger's commands, and the packs' own: the sysop or a game operator
function M.operator(p) return p.sysop == true end

local function check_name(what, s)
  if type(s) ~= 'string' or not s:match('^[a-z][a-z0-9_-]*$') or #s > 32 then
    error('debugger: ' .. what .. ' `' .. tostring(s) .. '`: lower-case letters, digits, _ and -', 3)
  end
end

-- a pack's feeds: { feeds = { name = 'what it shows', ... } }. Registering again replaces.
function M.register(pack, spec)
  check_name('pack', pack)
  if type(spec) ~= 'table' or type(spec.feeds) ~= 'table' then
    error('debugger.register(pack, { feeds = { name = description } })', 2)
  end
  local feeds, names = {}, {}
  for feed, desc in pairs(spec.feeds) do
    check_name('feed', feed)
    feeds[feed] = tostring(desc)
    names[#names + 1] = feed
  end
  table.sort(names)
  packs[pack] = { feeds = feeds, names = names }
end

-- the registered packs, sorted: { { pack = 'war_mage', feeds = { { name, description } } } }
function M.packs()
  local out = {}
  for pack, p in pairs(packs) do
    local feeds = {}
    for _, f in ipairs(p.names) do feeds[#feeds + 1] = { name = f, description = p.feeds[f] } end
    out[#out + 1] = { pack = pack, feeds = feeds }
  end
  table.sort(out, function(a, b) return a.pack < b.pack end)
  return out
end

function M.known(pack, feed)
  local p = packs[pack]
  return p ~= nil and (feed == nil or p.feeds[feed] ~= nil)
end

-- whether anyone would see a line of `pack`'s `feed`: check it before building costly text
function M.wanted(pack, feed)
  return (listening[pack .. '.' .. feed] or 0) > 0
end

-- the words #debug has of its own: no pack may take them
local OWN = { show = true, list = true, on = true, off = true, mode = true }

-- a #debug command of a pack's own, for operators:
--   dbg.command('events', { words = 'spawn event', usage = '[name] [stage]',
--     help = 'starts a world event', run = function(p, args) ... end })
-- `run` gets the operator and a list of the words typed after its own, as they were typed.
-- One pack's words can't be taken by another; registering them again from the same pack
-- replaces them.
function M.command(pack, spec)
  check_name('pack', pack)
  if type(spec) ~= 'table' or type(spec.words) ~= 'string' or type(spec.run) ~= 'function'
      or type(spec.usage or '') ~= 'string' or type(spec.help or '') ~= 'string' then
    error('debugger.command(pack, { words = string, run = function, usage = string or nil, help = string or nil })', 2)
  end
  local words = {}
  for w in spec.words:gmatch('%S+') do
    check_name('command word', w)
    words[#words + 1] = w
  end
  if #words == 0 then error('debugger.command: no words', 2) end
  if OWN[words[1]] then error('debugger.command: `' .. words[1] .. "` is #debug's own", 2) end
  local key = table.concat(words, ' ')
  if commands[key] and commands[key].pack ~= pack then
    error('debugger.command: `' .. key .. "` is " .. commands[key].pack .. "'s", 2)
  end
  commands[key] = { pack = pack, words = words, key = key, usage = spec.usage or '',
                    help = spec.help or '', run = spec.run }
end

-- the packs' commands, sorted by their words
function M.commands()
  local out = {}
  for _, c in pairs(commands) do out[#out + 1] = c end
  table.sort(out, function(a, b) return a.key < b.key end)
  return out
end

-- the command `words` begin with, the one with the most words when several fit, and the
-- words after it; nil when there's none
function M.find_command(words)
  local best
  for _, c in pairs(commands) do
    local fits = #words >= #c.words and (not best or #c.words > #best.words)
    for i = 1, fits and #c.words or 0 do
      if words[i]:lower() ~= c.words[i] then fits = false break end
    end
    if fits then best = c end
  end
  if best then return best, { table.unpack(words, #best.words + 1) } end
end

-- a command of a pack's own, typed as #<word> without the #debug, for the same operators:
--   dbg.word('feedback', { word = 'feedback', usage = '<text>', help = 'notes a problem',
--     run = function(p, words, rest) ... end })
-- `run` gets the operator, the words typed after it, and the same text as one string, as it
-- was typed. The word is typed whole. One pack's word can't be taken by another;
-- registering it again from the same pack replaces it.
local TAKEN = { debug = true, mark = true }
function M.word(pack, spec)
  check_name('pack', pack)
  if type(spec) ~= 'table' or type(spec.word) ~= 'string' or type(spec.run) ~= 'function'
      or type(spec.usage or '') ~= 'string' or type(spec.help or '') ~= 'string' then
    error('debugger.word(pack, { word = string, run = function, usage = string or nil, help = string or nil })', 2)
  end
  local word = spec.word
  if not word:match('^[a-z][a-z0-9_]*$') or #word > 32 then
    error('debugger.word: `' .. word .. '`: lower-case letters, digits and _', 2)
  end
  if TAKEN[word] then error('debugger.word: #' .. word .. " is the debugger's own", 2) end
  local had = own_words[word]
  if had and had.pack ~= pack then
    error('debugger.word: #' .. word .. ' is ' .. had.pack .. "'s", 2)
  end
  own_words[word] = { pack = pack, word = word, usage = spec.usage or '', help = spec.help or '',
                      run = spec.run }
  if had then return end
  sm.command{
    word = '#' .. word,
    allow = M.operator,
    run = function(p, words, rest)
      own_words[word].run(p, words, rest)
      return true
    end,
  }
end

-- the packs' own # words, sorted
function M.words()
  local out = {}
  for _, w in pairs(own_words) do out[#out + 1] = w end
  table.sort(out, function(a, b) return a.word < b.word end)
  return out
end

-- subscribes the character to a feed at a level (nil: info); `feed` nil means every feed
-- of the pack. Returns the feeds it now has, or nil and why.
function M.subscribe(p, pack, feed, level)
  level = level or 'info'
  if not RANK[level] then return nil, 'no level ' .. tostring(level) .. ' (error, info, trace)' end
  local reg = packs[pack]
  if not reg then return nil, 'no debug feeds for ' .. tostring(pack) end
  if feed ~= nil and not reg.feeds[feed] then return nil, pack .. ' has no feed ' .. tostring(feed) end
  local s = subs[p.id]
  if not s then s = { player = p, feeds = {} } subs[p.id] = s end
  local list = feed and { feed } or reg.names
  for _, f in ipairs(list) do
    local key = pack .. '.' .. f
    if not s.feeds[key] then listening[key] = (listening[key] or 0) + 1 end
    s.feeds[key] = RANK[level]
  end
  return list
end

-- unsubscribes the character: one feed, a pack's feeds (feed nil) or all (pack nil)
function M.unsubscribe(p, pack, feed)
  local s = subs[p.id]
  if not s then return 0 end
  local n = 0
  for key in pairs(s.feeds) do
    local kp, kf = key:match('^(.-)%.(.*)$')
    if (pack == nil or kp == pack) and (feed == nil or kf == feed) then
      s.feeds[key] = nil
      listening[key] = listening[key] - 1
      n = n + 1
    end
  end
  if next(s.feeds) == nil then subs[p.id] = nil end
  return n
end

-- the character's subscriptions, sorted: { { feed = 'pack.feed', level = 'info' } }
function M.subscriptions(p)
  local out = {}
  local s = subs[p.id]
  if s then
    for key, rank in pairs(s.feeds) do out[#out + 1] = { feed = key, level = M.LEVELS[rank] } end
  end
  table.sort(out, function(a, b) return a.feed < b.feed end)
  return out
end

-- where a character's lines go: on screen (tagged tells), to their server-side file
-- (`<data_dir>/logs/debug/debugger--<name>.log`, when the sysop has [scripts.debug] on), or both
function M.mode(p)
  local m = modes[p.id]
  if not m then return { screen = true, file = false } end
  return { screen = m.screen, file = m.file }
end

function M.set_mode(p, screen, file)
  if not screen and not file then return nil, 'lines must go somewhere: screen, file or both' end
  modes[p.id] = { screen = screen and true or false, file = file and true or false }
  return true
end

-- the character's debug file name: their name, lower case, letters and digits only
function M.file_name(p)
  local n = tostring(p.name):lower():gsub('[^a-z0-9]', '')
  if n == '' then n = 'session' .. tostring(p.id) end
  return n
end

-- the game wraps lines at 79 columns, which would leave the rest of a long line without
-- its `[dbg] ` tag; so a line is split at spaces into pieces that each fit with the tag,
-- the pieces after the first indented two spaces
M.WIDTH = 79
function M.pieces(text)
  local room = M.WIDTH - #M.TAG - 3
  local out, rest = {}, text
  while #rest > room do
    local cut = room
    local space = rest:sub(1, room + 1):match('^.*() ')
    if space and space > room // 2 then cut = space - 1 end
    out[#out + 1] = rest:sub(1, cut)
    rest = '  ' .. rest:sub(cut + 1):gsub('^ +', '')
  end
  out[#out + 1] = rest
  return out
end

-- tells a tagged line, split so every piece keeps the tag
function M.tell(p, text, colour)
  for _, piece in ipairs(M.pieces(text)) do
    p:tell(piece, { tag = M.TAG, colour = colour or M.COLOUR })
  end
end

-- delivers one finished line to one subscriber, by their mode
function M.deliver(p, text)
  local m = modes[p.id]
  if not m or m.screen then M.tell(p, text) end
  if m and m.file then sm.debug_write(M.file_name(p), text) end
end

-- a debug line: `fmt` and its arguments as string.format takes them
function M.log(pack, feed, level, fmt, ...)
  local key = pack .. '.' .. feed
  if (listening[key] or 0) == 0 then return end
  local rank = RANK[level]
  if not rank then error('debugger.log: no level ' .. tostring(level), 2) end
  local ok, text = pcall(string.format, tostring(fmt), ...)
  if not ok then text = tostring(fmt) .. ' (bad format: ' .. tostring(text) .. ')' end
  local line = key .. ' ' .. level .. ': ' .. text
  for _, s in pairs(subs) do
    local want = s.feeds[key]
    if want and rank <= want then M.deliver(s.player, line) end
  end
  line_event(pack, feed, level, text)
end

-- a character leaving drops their live subscriptions (D2 keeps them across logins)
sm.on('logout', function(p)
  M.unsubscribe(p)
  modes[p.id] = nil
end)

return M
