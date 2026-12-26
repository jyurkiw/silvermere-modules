-- The Harrier (design/harrier.md): a hunter with druid magic who fights only with bows,
-- slings and thrown weapons. This file is the class and its gear; SNIPE is in snipe.lua.
--
--   * class 20: 4-8 HP a level, 200% experience, Druid-2, fighting 3, Dodge 25
--   * weapons: tagged 'ranged' (ranged_weapons) or 'thrown' (armsman_weapons)
--   * armour: leather, by the class record; a buckler with a one-handed thrown weapon

local H = sm.require('packs.help_format.help_format')

local M = {}

M.CLASS = 20
-- the stock buckler, the one shield a Harrier may use, sold in the Shield Shop
M.BUCKLER = 57
M.SLING = 625
M.NEWHAVEN_WEAPONS = 45

sm.define.class{
  id = 'harrier', number = M.CLASS, name = 'Harrier',
  hp = '4-8', exp = 200, magic = 'Druid-2', fighting = 3,
  -- bows are two-handed; can_use below narrows it to ranged and thrown
  weapons = 'All', armour = 'StuddedRigidLeather',
  abilities = { { name = 'Dodge', value = 25 }, { name = 'Bash', value = 0 } },
  titles = {
    { from = 1, title = 'Fledgling' }, { from = 2, title = 'Slinger' },
    { from = 5, title = 'Fowler' }, { from = 10, title = 'Beater' },
    { from = 15, title = 'Stalker' }, { from = 20, title = 'Archer' },
    { from = 25, title = 'Marsh Hawk' }, { from = 30, title = 'Thornshot' },
    { from = 35, title = 'Sharpshooter' }, { from = 40, title = 'Falconer' },
    { from = 45, title = 'Verderer' }, { from = 50, title = 'Keen Eye' },
    { from = 55, title = 'Stormbow' }, { from = 60, title = 'Master Archer' },
    { from = 65, title = 'Master Harrier' },
    { from = 70, title = 'Grand Huntsman|Grand Huntswoman' },
  },
}

sm.define.help{
  words = 'Harriers',
  text = H.class_help{
    name = 'Harriers', exp = 200,
    text = {
      'Harriers are hunters who choose their ground. They keep enough of the old druid '
        .. 'magic to live by, and they fight with bow, sling and thrown blade and nothing '
        .. 'else. A Harrier would sooner bring the quarry out than go in after it.',
    },
    stats = {
      { 'HP/Level', '4-8' }, { 'Magic', 'Druid-2' }, { 'Combat', 'Average' },
      { 'Weapons', 'Ranged and thrown' }, { 'Armour', 'Leather, and a buckler' },
    },
    abilities = 'Snipe, dodge. (HELP SNIPE)',
  },
}

function M.is_harrier(p) return p ~= nil and p.class ~= nil and p.class == M.CLASS end

-- ---------------------------------------------------------------- the free weapon

-- A new Harrier's weapon, free beside Newhaven's club and quarterstaff, and gone at cleanup
-- as they are.
sm.define.item{
  id = 'hunting_sling', like = M.SLING, name = 'hunting sling',
  desc = { 'A strip of soft hide and two cords, with a pouch of', 'smooth river stones.' },
  weapon_type = 'OneHandBlunt', mindmg = 2, maxdmg = 9, speed = 1000, strreq = 30,
  accuracy = 0, cost = 0, tags = { 'ranged' },
  abilities = { { name = 'DelCleanup', value = 1 } },
}
sm.define.shop{ change = M.NEWHAVEN_WEAPONS, items = { sm.id.item('hunting_sling') } }

-- ---------------------------------------------------------------- gear

local ONE_HANDED = { OneHandBlunt = true, OneHandSharp = true }

--- Whether a Harrier may wield the item.
function M.may_wield(it) return it:has_tag('ranged') or it:has_tag('thrown') end

--- Whether a buckler goes with the weapon: a one-handed throwing weapon, and not a sling.
function M.takes_buckler(it) return it:has_tag('thrown') and ONE_HANDED[it.weapon_type] == true end

--- The weapon in `p`'s hand, or nil.
function M.weapon(p)
  local n = p.weapon
  if n == nil or n == 0 then return nil end
  return sm.item(n)
end

sm.on('can_use', function(p, item, how)
  if not M.is_harrier(p) then return end
  local it = sm.item(item)
  if how == 'wield' then
    if not M.may_wield(it) then
      return 'Harriers fight with ranged and thrown weapons only.'
    end
    if p:wearing('OffHand') ~= nil and not M.takes_buckler(it) then
      return 'You need your other hand for that. Take off your buckler first.'
    end
  elseif how == 'wear' and it.worn == 'OffHand' then
    if item ~= M.BUCKLER then return 'The only shield a Harrier can use is a buckler.' end
    local w = M.weapon(p)
    if w == nil or not M.takes_buckler(w) then
      return 'You can only use a buckler with a one-handed throwing weapon.'
    end
  end
end)

return M
