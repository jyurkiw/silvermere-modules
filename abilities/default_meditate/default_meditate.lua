-- Default Meditate (design/default_meditate.md): a caster who rests gets mana back as well
-- as hit points.
--
--   * the stock game gives every caster a tick of mana every 30 seconds, resting or not:
--     casting stat * (level + 20) * (magic level + 2) / 1650, rounded down
--   * resting adds a smaller tick every 21 seconds: settings.rest_pct percent of that, and
--     at least 1
--   * classes without magic, and the Kai classes, rest as they always have

-- under a plain Lua, mock_sm stands in for the server
local sm = sm or require('tools.mock_sm.mock_sm')

local S = sm.settings()
if type(S) ~= 'table' then S = { rest_pct = 50 } end  -- mock_sm has no settings
if math.type(S.rest_pct) ~= 'integer' or S.rest_pct < 1 or S.rest_pct > 100 then
  error('default_meditate: settings.rest_pct must be a whole number from 1 to 100', 0)
end

-- the stat each school of magic casts with, as the engine has it (class_stat in
-- silvermere-rules/src/regen.rs)
local casting_stat = {
  Mage = function(p) return p.int end,
  Priest = function(p) return p.wil end,
  Druid = function(p) return (p.wil + p.int) // 2 end,
  Bard = function(p) return p.cha end,
}

-- each casting class's school and magic level. A script can't read them from the class, so
-- a new casting class needs a line here.
local classes = {
  Mage = { 'Mage', 3 },
  Warlock = { 'Mage', 2 },
  Gypsy = { 'Mage', 2 },
  ['War Mage'] = { 'Mage', 1 },  -- the war_mage pack's
  Priest = { 'Priest', 3 },
  Cleric = { 'Priest', 2 },
  Missionary = { 'Priest', 2 },
  Paladin = { 'Priest', 1 },
  Druid = { 'Druid', 3 },
  Harrier = { 'Druid', 2 },  -- the harrier pack's
  Ranger = { 'Druid', 1 },
  Bard = { 'Bard', 2 },
}

sm.on('rested', function(p)
  local class = classes[p.class_name]
  if not class then return end
  local school, magic_level = class[1], class[2]
  local usual = casting_stat[school](p) * (p.level + 20) * (magic_level + 2) // 1650
  -- add_mana stops at the player's maximum
  p:add_mana(math.max(usual * S.rest_pct // 100, 1))
end)
