-- The Warden (design/warden.md): a fighter who tames the beasts around it and fights beside
-- them. This file is the class and its gear; taming is in tame.lua.
--
--   * class 17: 7-11 HP a level, 140% experience, no magic, fighting 3
--   * armour: leather; chain from level 10; scale from level 20
--   * weapons: two-handed, and ranged weapons (tagged 'ranged' here) of any kind

local H = sm.require('packs.help-format.help_format')

local M = {}

M.CLASS = 17

sm.define.class{
  id = 'warden', number = M.CLASS, name = 'Warden',
  hp = '7-11', exp = 140, magic = 'None', fighting = 3,
  -- the widest the record allows; can_use below narrows it by level and weapon
  weapons = 'All', armour = 'Scalemail',
  abilities = { { name = 'Bash', value = 0 } },
  titles = {
    { from = 1, title = 'Cub' }, { from = 2, title = 'Scout' },
    { from = 5, title = 'Tenderfoot' }, { from = 10, title = 'Venturer' },
    { from = 15, title = 'Star Scout' }, { from = 20, title = 'Life Scout' },
    { from = 25, title = 'Explorer' }, { from = 30, title = 'Rover' },
    { from = 35, title = 'Pioneer' }, { from = 40, title = 'Frontiersman' },
    { from = 45, title = 'Voyageur' }, { from = 50, title = 'Long Hunter' },
    { from = 55, title = 'Pathfinder' }, { from = 60, title = 'Bush Ranger' },
    { from = 65, title = 'High Tracker' }, { from = 70, title = 'Huntsman' },
  },
}

sm.define.help{
  words = 'Wardens',
  text = H.class_help{
    name = 'Wardens', exp = 140,
    text = {
      'Wardens live in the wild places, and the beasts there are their allies. A Warden '
        .. 'tames a beast to fight beside it, and swings less often than a warrior: the beast '
        .. 'makes up the difference. A tamed beast that dies is gone, and a Warden goes out '
        .. 'and tames another.',
    },
    stats = {
      { 'HP/Level', '7-11' }, { 'Magic', 'None' }, { 'Combat', 'Average' },
      { 'Weapons', 'Two-handed and ranged' },
      { 'Armour', 'Leather; chain from level 10; scale from level 20' },
    },
    abilities = 'Taming. (HELP TAMING, HELP COMPANION)',
  },
}

local function is_warden(p) return p.class ~= nil and p.class == sm.id.class('warden') end
M.is_warden = is_warden

-- ---------------------------------------------------------------- armour

-- armour types, lightest first, as the game orders them
local ARMOUR_ORDER = {
  Natural = 0, Robes = 1, Padded = 2, SoftLeather = 3, SoftStuddedLeather = 4,
  RigidLeather = 5, StuddedRigidLeather = 6, Chainmail = 7, Scalemail = 8, Platemail = 9,
}

-- the heaviest armour from each level, and the words for it
M.ARMOUR_STEPS = {
  { level = 1, heaviest = 'StuddedRigidLeather', words = 'leather' },
  { level = 10, heaviest = 'Chainmail', words = 'chainmail' },
  { level = 20, heaviest = 'Scalemail', words = 'scalemail' },
}

--- The heaviest armour type a Warden of `level` may wear.
function M.armour_limit(level)
  local limit = M.ARMOUR_STEPS[1].heaviest
  for _, s in ipairs(M.ARMOUR_STEPS) do
    if level >= s.level then limit = s.heaviest end
  end
  return limit
end

--- Why a Warden of `level` can't wear armour of `armour_type`, or nil when it can.
function M.armour_refusal(level, armour_type)
  local rank = ARMOUR_ORDER[armour_type]
  if rank == nil or rank <= ARMOUR_ORDER[M.armour_limit(level)] then return nil end
  for _, s in ipairs(M.ARMOUR_STEPS) do
    if rank <= ARMOUR_ORDER[s.heaviest] then
      return 'You may not wear ' .. s.words .. ' until level ' .. s.level .. '.'
    end
  end
  return 'Wardens may not wear armour that heavy.'
end

-- ---------------------------------------------------------------- weapons

-- The stock bows, crossbows and slings. Stock has no ranged combat: these fight as the melee
-- items they are, and the tag only says a Warden may use them, one-handed or not. (The
-- javelins are left to the Armsman's throwing weapons.)
M.RANGED = {
  208,  -- shortbow
  591,  -- longbow
  592,  -- composite bow
  610,  -- silvery longbow
  623,  -- crossbow
  624,  -- heavy crossbow
  625,  -- sling
  626,  -- staff-sling
  632,  -- double crossbow
  1201, -- sapling longbow
  1229, -- runed longbow
  1476, -- blackwood longbow
  1486, -- elven longbow
  1644, -- greatbow
  1907, -- bow of silver
  1913, -- dynamite longbow
}
for _, n in ipairs(M.RANGED) do
  sm.define.item{ change = n, tags = { 'ranged' } }
end

local TWO_HANDED = { TwoHandBlunt = true, TwoHandSharp = true }

--- Whether a Warden may wield the item: any two-hander, and any ranged weapon.
function M.may_wield(it)
  return TWO_HANDED[it.weapon_type] == true or it:has_tag('ranged')
end

sm.on('can_use', function(p, item, how)
  if not is_warden(p) then return end
  local it = sm.item(item)
  if how == 'wield' then
    if not M.may_wield(it) then
      return 'Wardens fight with two-handed and ranged weapons only.'
    end
  elseif how == 'wear' and it.armour_type ~= nil then
    return M.armour_refusal(p.level, it.armour_type)
  end
end)

return M
