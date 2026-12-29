-- The city's rooms that have no name of their own, by their place on the zone's grid (design/map.md).

local sm = sm or require('tools.mock_sm.mock_sm')

local M = { zone = sm.require('packs.royal_city.zone') }

-- Where each drawing's top left corner is: what a room with no name of its own is called goes by it.
M.CORNER = {
    gate_ward = { 1, 14 }, wall_walk = { 1, 14 }, market = { 10, 30 }, docks = { 28, 30 }, crafts = { 13, 43 },
    warrens = { 31, 46 }, rookery = { 37, 42 }, temple = { 46, 42 }, scholars = { 20, 60 }, heights = { 41, 62 },
    palace = { 63, 65 }, sewers = { 10, 44 }, catacombs = { 47, 41 }, cellars = { 66, 57 },
}

--- The name of the room of an area at x,y of the zone's.
function M.cell(area, x, y)
    local at = M.CORNER[area]
    return ('%s_%d_%d'):format(area, x - at[1], at[2] - y)
end

return M
