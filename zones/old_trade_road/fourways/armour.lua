-- Drake-scale (design/trade_town.md, section 3, "What it sells"): plain scale's step at level 20. Armour type, and
-- what it takes from stealth and dodging, are plain scale's own, by `like`.
--
-- Returns the items' numbers, in a list.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')

local LEVEL = 20

-- price in gold before markup: the leggings and gauntlets cost what plain scale's do against its tunic
local PIECES = {
    { id = 'tunic', like = 15, ac = 225, dr = 68, weight = 700, cost = 2000,
        desc = { 'A coat of overlapping green-brown scales, each the size',
            'of a child\'s palm, sewn to soft leather.' } },
    { id = 'leggings', like = 25, ac = 82, dr = 11, weight = 220, cost = 640,
        desc = { 'Leather leggings shingled with small drake scales. They',
            'click a little when you walk.' } },
    { id = 'gauntlets', like = 43, ac = 68, dr = 7, weight = 220, cost = 320,
        desc = { 'Gloves backed with the smallest scales of a drake. The',
            'palms are bare leather, for the grip.' } },
}

local M = {}
for i, a in ipairs(PIECES) do
    local id = 'drake_scale_' .. a.id
    sm.define.item {
        id = id, like = a.like, name = 'drake-scale ' .. a.id, desc = a.desc,
        ac = a.ac, dr = a.dr, weight = a.weight, cost = a.cost, currency = 'Gold',
        abilities = { { name = 'MinLevel', value = LEVEL } },
    }
    M[i] = sm.id.item(id)
end
return M
