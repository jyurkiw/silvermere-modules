-- The #debug command (silvermere-lua design/debug-plan.md, D2), for operators only:
--
--   #debug                          what this character is subscribed to
--   #debug list                     the debug-enabled packs and their feeds
--   #debug on <pack>[.<feed>] [lvl] subscribe (level error, info or trace; info by default)
--   #debug off <pack>[.<feed>]|all  unsubscribe
--
-- Subscriptions are kept with the character (sm.saved) and come back at login.

local dbg = sm.require('packs.debugger.debugger')

local function operator(p) return p.sysop == true end

local function save(p)
  local keep = {}
  for _, s in ipairs(dbg.subscriptions(p)) do keep[s.feed] = s.level end
  sm.saved(p).subscriptions = next(keep) and keep or nil
end

-- 'war-mage.spellstrike' -> 'war-mage', 'spellstrike'; 'war-mage' -> 'war-mage', nil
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

local function list(p)
  local packs = dbg.packs()
  if #packs == 0 then
    p:tell('No pack has registered debug feeds.')
    return
  end
  for _, pk in ipairs(packs) do
    p:tell(pk.pack .. ':')
    for _, f in ipairs(pk.feeds) do p:tell('  ' .. pk.pack .. '.' .. f.name .. ' - ' .. f.description) end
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
    else p:tell('#debug [show|list|on|off]') end
    return true
  end,
}

-- a character's subscriptions come back at login, for the feeds still registered
sm.on('login', function(p)
  if not operator(p) then return end
  local keep = sm.saved(p).subscriptions
  if type(keep) ~= 'table' then return end
  for key, level in pairs(keep) do
    local pack, feed = target(key)
    if dbg.known(pack, feed) then dbg.subscribe(p, pack, feed, level) end
  end
end)
