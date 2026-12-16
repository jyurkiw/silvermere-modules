-- The pets pack's commands (design/pets.md, "Commands" and "The character sheet"):
--
--   COMPANION                  your pet's character sheet
--   NAME COMPANION <name>      names it: letters only, up to name_max of them
--   FREE                       lets it go
--   PET, SCRATCH, BELLYRUB     social actions with your pet, with a line for the room

local pets = sm.require('packs.pets.pets')

local S = sm.settings()

local NAME_MAX = S.name_max or 7
if math.type(NAME_MAX) ~= 'integer' or NAME_MAX < 1 or NAME_MAX > 10 then
  error('pets: settings.name_max must be a whole number from 1 to 10', 0)
end

local SOCIALS = S.socials or {}

-- HELP COMPANION: what a pet does and the commands for it, however the pet was had (the
-- Warden's TAME help sends players here)
sm.define.help{
  words = 'Companion Companions Pets',
  text = table.concat({
    'A companion is a beast of your own. It follows you, attacks what you attack, and',
    'defends you against what attacks you. One weaker than you fights harder, and the',
    'further below you it is, the more. Its kills are yours. You have one at a time.',
    '',
    'It stays with you when you log off and is back beside you when you return. A',
    'companion that dies is gone for good, and one that outlives you wanders off.',
    '',
    '  COMPANION               its level, hit points, kills and bonus',
    '  NAME COMPANION <name>   names it: letters only, up to ' .. NAME_MAX .. ' of them',
    '  FREE                    lets it go',
    '  PET, SCRATCH, BELLYRUB  show it some affection',
  }, '\n'),
}

local function no_pet(p) p:tell('You have no companion.') end

--- Whether `s` starts with `prefix`, any case, the prefix taken as typed (no patterns).
local function starts(s, prefix)
  return s:lower():sub(1, #prefix) == prefix:lower()
end

--- The pet as its owner hears it ("Fang", "your giant rat") and as the room does
--- ("Fang", "Devin's giant rat").
local function called(p, m)
  local rec = pets.record(p)
  if rec and rec.name then return rec.name, rec.name end
  return 'your ' .. m.kind_name, p.name .. "'s " .. m.kind_name
end

-- ---------------------------------------------------------------- COMPANION

local function pad(text, width)
  return text .. string.rep(' ', math.max(1, width - #text))
end

local function bonus_text(b)
  if b == nil or (b.hp_pct == 0 and b.damage_pct == 0 and b.accuracy == 0) then
    return 'none'
  end
  return '+' .. b.hp_pct .. '% hit points and damage, +' .. b.accuracy .. ' accuracy'
end

--- The sheet's lines, laid out like the player's own.
function pets.sheet(p, m)
  local rec = pets.record(p) or {}
  local rows = {
    { 'Name: ' .. (rec.name or '(not named)'), 'Kind: ' .. m.kind_name },
    { 'Level: ' .. pets.level_of(m) .. ' (' .. p.name .. "'s: " .. p.level .. ')',
      'Bonus: ' .. bonus_text(m:bonus()) },
    { 'Hits: ' .. m.hp .. '/' .. m.maxhp, 'Armour: ' .. m.ac },
    { 'Kills: ' .. (rec.kills or 0), 'Companion since: level ' .. (rec.since or p.level) },
  }
  local out = {}
  for i, r in ipairs(rows) do out[i] = pad(r[1], 31) .. r[2] end
  return out
end

sm.command{
  word = 'companion', min = 4,
  run = function(p, words, rest)
    local m = pets.pet_of(p)
    if m == nil then no_pet(p) return true end
    for _, line in ipairs(pets.sheet(p, m)) do p:tell(line) end
    return true
  end,
}

-- ---------------------------------------------------------------- NAME COMPANION

sm.command{
  word = 'name', min = 4,
  run = function(p, words, rest)
    local what, name = rest:match('^(%S+)%s*(.-)%s*$')
    if what == nil or #what < 4 or not starts('companion', what) then
      return false
    end
    local m = pets.pet_of(p)
    if m == nil then no_pet(p) return true end
    if name == '' or #name > NAME_MAX or name:find('%A') then
      p:tell("A companion's name is letters only, up to " .. NAME_MAX .. ' of them.')
      return true
    end
    local before = called(p, m)
    pets.update(p, function(rec) rec.name = name end)
    m:set_display_name(name)
    p:tell((before:gsub('^%l', string.upper)) .. ' is now called ' .. name .. '.')
    return true
  end,
}

-- ---------------------------------------------------------------- FREE

sm.command{
  word = 'free', min = 4,
  run = function(p, words, rest)
    local m = pets.pet_of(p)
    if m == nil then no_pet(p) return true end
    pets.leaves(p, m)
    return true
  end,
}

-- ---------------------------------------------------------------- PET, SCRATCH, BELLYRUB

local function social_line(kind, action, who)
  local k = SOCIALS[kind]
  local s = (k and k[action]) or (SOCIALS.default and SOCIALS.default[action])
  return s and s[who]
end

local function fill(text, pet, owner)
  return (text:gsub('{pet}', function() return pet end):gsub('{owner}', function() return owner end))
end

for _, action in ipairs({ 'pet', 'scratch', 'bellyrub' }) do
  sm.command{
    word = action, min = #action,
    run = function(p, words, rest)
      local m = pets.pet_of(p)
      -- without a pet, or naming something else, the line is someone else's
      if m == nil then return false end
      if rest ~= '' and not starts(m.name, rest)
        and not m.kind_name:lower():find(rest:lower(), 1, true) then
        return false
      end
      local you, room = social_line(m.kind_name, action, 'you'), social_line(m.kind_name, action, 'room')
      if you == nil then return false end
      local to_owner, to_room = called(p, m)
      p:tell((fill(you, to_owner, p.name):gsub('^%l', string.upper)))
      if room then p:say_room((fill(room, to_room, p.name):gsub('^%l', string.upper))) end
      return true
    end,
  }
end
