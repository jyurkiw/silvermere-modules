-- The #debug command (silvermere-lua design/debug-plan.md, D2), for operators only:
--
--   #debug                          what this character is subscribed to
--   #debug list                     the debug-enabled packs and their feeds
--   #debug on <pack>[.<feed>] [lvl] subscribe (level error, info or trace; info by default)
--   #debug off <pack>[.<feed>]|all  unsubscribe
--   #debug mode [screen|file|both]  where the lines go (screen by default); file is the
--                                   server-side log, when the sysop has [scripts.debug] on
--   #debug <a pack's words> ...     a pack's own command (dbg.command); #debug list has them,
--                                   and the packs' own # words (dbg.word)
--
-- Subscriptions are kept with the character (sm.saved) and come back at login.

local dbg = sm.require('packs.debugger.debugger')

local operator = dbg.operator

local function save(p)
  local keep = {}
  for _, s in ipairs(dbg.subscriptions(p)) do keep[s.feed] = s.level end
  sm.saved(p).subscriptions = next(keep) and keep or nil
end

local MODES = { screen = { true, false }, file = { false, true }, both = { true, true } }

local function mode_name(m)
  if m.screen and m.file then return 'both' end
  return m.file and 'file' or 'screen'
end

local function mode(p, words)
  local want = words[2] and words[2]:lower()
  if want == nil then
    p:tell('Debug lines go to: ' .. mode_name(dbg.mode(p)))
    return
  end
  local m = MODES[want]
  if not m then
    p:tell('#debug mode screen, file or both', 'red')
    return
  end
  dbg.set_mode(p, m[1], m[2])
  sm.saved(p).mode = want ~= 'screen' and want or nil
  p:tell('Debug lines go to: ' .. want)
  if m[2] and not sm.debug_write(dbg.file_name(p), 'debug file opened') then
    p:tell('Server debug files are off: the sysop turns them on with [scripts.debug].', 'yellow')
  end
end

-- a pack's own command, if `words` begin with one
local function packs_own(p, words)
  local c, args = dbg.find_command(words)
  if not c then return false end
  c.run(p, args)
  return true
end

-- 'war_mage.spellstrike' -> 'war_mage', 'spellstrike'; 'war_mage' -> 'war_mage', nil
local function target(word)
  local pack, feed = word:match('^([^.]+)%.(.+)$')
  if pack then return pack, feed end
  return word, nil
end

local function show(p)
  local list = dbg.subscriptions(p)
  if #list == 0 then
    p:tell('You are subscribed to no debug feeds. #debug list shows them.')
    return
  end
  p:tell('Your debug feeds:')
  for _, s in ipairs(list) do p:tell('  ' .. s.feed .. ' (' .. s.level .. ')') end
end

local function command_line(typed, c)
  return typed .. (c.usage ~= '' and ' ' .. c.usage or '') .. (c.help ~= '' and ' - ' .. c.help or '')
end

local function list(p)
  local packs, commands, words = dbg.packs(), dbg.commands(), dbg.words()
  if #packs == 0 then p:tell('No pack has registered debug feeds.') end
  for _, pk in ipairs(packs) do
    p:tell(pk.pack .. ':')
    for _, f in ipairs(pk.feeds) do p:tell('  ' .. pk.pack .. '.' .. f.name .. ' - ' .. f.description) end
  end
  if #commands + #words > 0 then
    p:tell('Commands:')
    for _, c in ipairs(commands) do p:tell('  ' .. command_line('#debug ' .. c.key, c)) end
    for _, w in ipairs(words) do p:tell('  ' .. command_line('#' .. w.word, w)) end
  end
end

local function on(p, words)
  if not words[2] then
    p:tell('#debug on <pack>[.<feed>] [error|info|trace]')
    return
  end
  local pack, feed = target(words[2]:lower())
  local level = words[3] and words[3]:lower() or 'info'
  local ok, why = dbg.subscribe(p, pack, feed, level)
  if not ok then
    p:tell(why, 'red')
    return
  end
  save(p)
  p:tell('Debug on: ' .. pack .. '.' .. table.concat(ok, ', ' .. pack .. '.') .. ' (' .. level .. ')')
end

local function off(p, words)
  if not words[2] then
    p:tell('#debug off <pack>[.<feed>] or #debug off all')
    return
  end
  local n
  if words[2]:lower() == 'all' then
    n = dbg.unsubscribe(p)
  else
    local pack, feed = target(words[2]:lower())
    n = dbg.unsubscribe(p, pack, feed)
  end
  save(p)
  p:tell('Debug off: ' .. n .. (n == 1 and ' feed' or ' feeds'))
end

sm.command{
  word = '#debug', min = 4,
  allow = operator,
  run = function(p, words)
    local sub = words[1] and words[1]:lower() or 'show'
    if sub == 'show' then show(p)
    elseif sub == 'list' then list(p)
    elseif sub == 'on' then on(p, words)
    elseif sub == 'off' then off(p, words)
    elseif sub == 'mode' then mode(p, words)
    elseif not packs_own(p, words) then
      p:tell('#debug [show|list|on|off|mode], or a command from #debug list')
    end
    return true
  end,
}

-- a character's subscriptions come back at login, for the feeds still registered
sm.on('login', function(p)
  if not operator(p) then return end
  local m = MODES[sm.saved(p).mode or 'screen']
  if m then dbg.set_mode(p, m[1], m[2]) end
  local keep = sm.saved(p).subscriptions
  if type(keep) ~= 'table' then return end
  for key, level in pairs(keep) do
    local pack, feed = target(key)
    if dbg.known(pack, feed) then dbg.subscribe(p, pack, feed, level) end
  end
end)
