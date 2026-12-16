-- The Kensei's blades (design/kensei.md, "Weapons and armour", "The new swords",
-- "Helfgrim's back room"): the stock one-handed blades tagged 'blade', and four new swords
-- sold by Kurogane, a smith from over the sea, in a back room west of Helfgrim's Blades.

local M = {}

-- ---------------------------------------------------------------- the stock blades

-- The stock one-handed sharp weapons that are blades: swords, sabres, scimitars, rapiers,
-- katanas and ninjatos, daggers, dirks, knives and krises. The axes, hatchets, sickles,
-- spears, javelins, whips, chakrams, shuriken, claws, fangs and horns of the same weapon
-- type are left untagged. A class-limited blade (the ninjatos, the Mage and Mystic daggers)
-- stays limited by its own class list.
M.BLADES = {
  64,   -- longsword
  65,   -- broadsword
  67,   -- shortsword
  68,   -- dagger
  69,   -- knife
  70,   -- stiletto
  72,   -- scimitar
  76,   -- falchion
  115,  -- jeweled longsword
  204,  -- bloodstained shortsword
  205,  -- moonblade
  218,  -- laen longsword
  220,  -- vorpal sword
  221,  -- sunsword
  265,  -- golden broadsword
  272,  -- starsteel scimitar
  295,  -- fine broadsword
  325,  -- hellblade
  342,  -- mithril cutlass
  350,  -- crystal shortsword
  351,  -- ebony ninjato
  352,  -- flametongue
  356,  -- silver rapier
  359,  -- jeweled scimitar
  361,  -- glowing broadsword
  364,  -- ninjato
  369,  -- emerald-hilted rapier
  372,  -- soulsword
  453,  -- warpblade
  458,  -- black scimitar
  493,  -- skull sword
  497,  -- katana
  512,  -- sabre of inquisition
  514,  -- sabre
  523,  -- fine silvery broadsword
  609,  -- flaming scimitar
  612,  -- curved black dagger
  633,  -- rapier
  635,  -- serpentine sword
  636,  -- serpentine dagger
  646,  -- Magebane sword
  686,  -- ebony kris
  711,  -- wavy-bladed dagger
  749,  -- holy avenger
  822,  -- adamantite katana
  823,  -- jeweled adamantite longsword
  917,  -- gleaming shard
  926,  -- fine throwing knife
  932,  -- spectral sword
  953,  -- gleaming dagger
  954,  -- enchanted dagger
  955,  -- Spirit Dagger of Goijar
  969,  -- serrated scimitar
  1004, -- ruby ninjato
  1005, -- etched adamant broadsword
  1023, -- nexus blade
  1082, -- midnight glare
  1084, -- azure shamshir
  1165, -- red iron dagger
  1168, -- khopesh sword
  1249, -- deathblade
  1257, -- bloodstained broadsword
  1295, -- fangblade
  1327, -- blackened dirk
  1334, -- Draka's Blade
  1337, -- sacrificial dagger
  1338, -- curved bone dagger
  1350, -- ice crystal falchion
  1355, -- blizzardfang
  1435, -- soulblighter
  1449, -- Darkbane
  1453, -- longsword
  1454, -- ethereal dagger
  1487, -- Sword of Ozrinom
  1495, -- dragonfang ninjato
  1498, -- diamond longsword
  1505, -- diamond scimitar
  1506, -- Solarblade
  1508, -- Angel's talon
  1511, -- Demonslayer
  1530, -- Caladbolg
  1590, -- Windblade
  1592, -- acid slasher
  1594, -- jeweled dirk
  1596, -- vorpal cutlass
  1616, -- Deathweaver
  1622, -- abyssal scimitar
  1624, -- Soulwaste
  1626, -- bloodkrys
  1647, -- vorpal katana
  1651, -- arlysian longsword
  1653, -- arlysian dagger
  1654, -- ethereal sabre
  1693, -- ancient sword
  1739, -- jeweled adamantite ninjato
  1740, -- adamantite longsword
  1803, -- adamantite scimitar
  1854, -- adamantite ninjato
  1904, -- starsteel shortsword
}
for _, n in ipairs(M.BLADES) do
  sm.define.item{ change = n, tags = { 'blade' } }
end

-- ---------------------------------------------------------------- the new swords

M.SHORTSWORD = 67
M.LONGSWORD = 64
M.BROADSWORD = 65

-- Each is built from a stock sword (`like`), which gives every field not set here. The
-- tanto has the sacrificial dagger's numbers but is built from the shortsword: a definition
-- can change an item's abilities but not take them away, and the sacrificial dagger's class
-- list, evil flag and one-time spell are what the tanto drops.
M.SWORDS = {
  { id = 'tanto', like = M.SHORTSWORD, name = 'tanto', mindmg = 2, maxdmg = 8, speed = 1000,
    strreq = 30, accuracy = 4, weight = 40, cost = 10, bs = { 0, 0, 0 },
    desc = 'A short, single-edged knife with a plain wooden hilt wrapped in dark cord. The '
      .. 'blade is no longer than a hand, and wickedly keen.' },
  { id = 'kodachi', like = M.SHORTSWORD, name = 'kodachi', mindmg = 3, maxdmg = 11,
    speed = 1000, strreq = 30, accuracy = 0, weight = 65, cost = 18, bs = { -5, -2, -4 },
    desc = 'A short, gently curved sword, its blade shorter than a forearm. The hilt is '
      .. 'bound in braided silk over pale rayskin, and a small round guard of blackened '
      .. 'iron sits above it.' },
  { id = 'chokuto', like = M.LONGSWORD, name = 'chokuto', mindmg = 5, maxdmg = 13,
    speed = 1350, strreq = 45, accuracy = 0, weight = 90, cost = 84, bs = { -10, -4, -8 },
    desc = 'A straight, single-edged sword of an older style, its blade marked along the '
      .. 'edge with a cloudy temper line. The pommel is a plain ring of bronze.' },
  { id = 'tachi', like = M.BROADSWORD, name = 'tachi', mindmg = 5, maxdmg = 15, speed = 1450,
    strreq = 50, accuracy = 0, weight = 100, cost = 195, bs = { -15, -4, -10 },
    desc = 'A long, deeply curved sword meant to be worn edge-down, hung from a lacquered '
      .. 'scabbard by two cords. The steel shows a wandering grain like wood.' },
}

-- a description's lines of up to 70 characters, broken at the spaces
local function lines(text)
  local out, line = {}, ''
  for word in text:gmatch('%S+') do
    if #line > 0 and #line + 1 + #word > 70 then
      out[#out + 1] = line
      line = word
    else
      line = #line > 0 and (line .. ' ' .. word) or word
    end
  end
  out[#out + 1] = line
  return out
end
M.lines = lines

for _, s in ipairs(M.SWORDS) do
  sm.define.item{
    id = s.id, like = s.like, name = s.name, desc = lines(s.desc),
    weapon_type = 'OneHandSharp', mindmg = s.mindmg, maxdmg = s.maxdmg, speed = s.speed,
    strreq = s.strreq, accuracy = s.accuracy, weight = s.weight,
    cost = s.cost, currency = 'Gold', classes = {},
    abilities = {
      { name = 'BackstabAv', value = s.bs[1] },
      { name = 'BackstabMin', value = s.bs[2] },
      { name = 'BackstabMax', value = s.bs[3] },
    },
    tags = { 'blade' },
  }
end

-- ---------------------------------------------------------------- Kurogane's Forge

-- Helfgrim's Blades: room 1/355, the Sword Shop (5), its one exit east to 1/221
M.HELFGRIM_ROOM = { map = 1, room = 355 }
M.HELFGRIM_SHOP = 5

sm.define.shop{
  id = 'kurogane', like = M.HELFGRIM_SHOP, name = "Kurogane's Forge",
  items = {
    sm.id.item('tanto'), sm.id.item('kodachi'), sm.id.item('chokuto'), sm.id.item('tachi'),
  },
}

sm.define.room{
  id = 'back_room', map = 1, name = "Helfgrim's Blades, Back Room",
  desc = 'Helfgrim has given this back room to a smith from a land far across the sea. '
    .. 'Paper screens in pale wooden frames stand against the stone walls, and straw '
    .. 'mats cover the floor. A charcoal forge glows in one corner beside a water trough '
    .. 'and a row of whetstones. On a low black-lacquered stand, curved blades rest in '
    .. 'their scabbards, edges up. The smith, a lean, quiet man, kneels over a '
    .. 'half-polished blade and pays you no mind. The doorway east leads back into the '
    .. 'shop.',
  room_type = 'Shop', shopnum = sm.id.shop('kurogane'),
  exits = { east = M.HELFGRIM_ROOM },
}
sm.define.room{ change = M.HELFGRIM_ROOM, exits = { west = 'back_room' } }

return M
