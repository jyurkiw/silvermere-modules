-- What the toad has swallowed (design/farm.md): six fine weapons, magical, one of which the monstrous cane toad
-- leaves behind (farm/toad_rider.lua). Each is a plain stock weapon made better.
--
-- Returns the items' numbers, in a list.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
-- the stock weapon, its name, its damage, its backstab penalty and a word on it
local WEAPONS = {
    { id = 'etched_broadsword', like = 65, name = 'fine etched broadsword', min = 4, max = 15, backstab = -15,
      desc = { 'A double-edged broadsword of high steel. Something has eaten',
               'at the blade and left it covered in fine, curling lines that',
               'shine a faint green in the dark.' } },
    { id = 'etched_longsword', like = 64, name = 'fine etched longsword', min = 4, max = 14, backstab = -10,
      desc = { 'A slender longsword of high steel. Something has eaten at the',
               'blade and left it covered in fine, curling lines that shine',
               'a faint green in the dark.' } },
    { id = 'etched_mace', like = 87, name = 'fine etched mace', min = 4, max = 14, backstab = -10,
      desc = { 'A steel mace, well balanced. Its head is pitted all over as',
               'if by acid, and a faint green light sits in the pits.' } },
    { id = 'etched_battle_hammer', like = 103, name = 'fine etched battle-hammer', min = 7, max = 24,
      desc = { 'A great two-handed hammer. Its head is pitted all over as if',
               'by acid, and a faint green light sits in the pits.' } },
    { id = 'etched_battle_axe', like = 71, name = 'fine etched battle axe', min = 5, max = 17, backstab = -20,
      desc = { 'A double-bladed axe for one strong hand. Both its blades are',
               'covered in fine, curling lines, as if by acid, that shine a',
               'faint green in the dark.' } },
    { id = 'etched_handaxe', like = 75, name = 'fine etched handaxe', min = 2, max = 12, backstab = -5,
      desc = { 'A light, quick axe with a new edge on an old blade. The steel',
               'is covered in fine, curling lines that shine a faint green',
               'in the dark.' } },
}

local M = {}
for i, w in ipairs(WEAPONS) do
    local abilities = { { name = 'Magical', value = 1 }, { name = 'Quality', value = 1 } }
    if w.backstab then abilities[3] = { name = 'BackstabAv', value = w.backstab } end
    sm.define.item {
        id = w.id, like = w.like, name = w.name, desc = w.desc,
        mindmg = w.min, maxdmg = w.max, cost = 300, currency = 'Gold', abilities = abilities,
    }
    M[i] = sm.id.item(w.id)
end
return M
