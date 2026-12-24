-- What the city's areas are drawn with (design/map.md): shorthands for a named room, a lair, a shopkeeper; and the ways
-- from one area to the next, all in one place, so each has its way back.
--
--   legend = {
--     [','] = { name = 'A Lane', texts = {...}, spawn = c.hunt(4000, 4002) },
--     [';'] = { like = ',', spawn = c.lair(4000, 4002, 3) },
--     Z = c.named('gatehouse', 'The Gatehouse', '...', { who = 'quill' }),
--   },
--   links = c.links('gate'),

local sm = sm or require('tools.mock_sm.mock_sm')
local rb = sm.require('packs.commons.commons').at_least(2).rooms

sm.require('packs.royal_city.items.shops')

local M = { zone = sm.require('packs.royal_city.zone') }

M.HUNTED = 'Group13'      -- what the realm's own monsters are (design/realm/building.md)
M.PEOPLE = 'NPC'
local NPC = rb.GROUPS.NPC

-- A lair of the kinds whose genindex is `lo` to `hi`, `n` of them, back `delay` minutes after a kill.
function M.lair(lo, hi, n, delay)
    return rb.lair{ group = M.HUNTED, minlevel = lo, maxlevel = hi, maxmonsters = n or 3, regendelay = delay or 4 }
end

-- A street or a passage they're met in, and wander through.
function M.hunt(lo, hi, n)
    return rb.spawn_group{ group = M.HUNTED, minlevel = lo, maxlevel = hi, maxmonsters = n or 2, regendelay = 3 }
end

-- One monster with a room of its own: a boss, an elite.
function M.den(kind, delay)
    return rb.lair{ group = M.HUNTED, genmonster = sm.id.monster(kind), maxmonsters = 1, regendelay = delay or 5 }
end

-- Townspeople of no particular name (monsters/folk.lua) in the streets and houses that are quiet.
M.FOLK = rb.spawn_group{ group = M.PEOPLE, minlevel = 4990, maxlevel = 4993, maxmonsters = 1, regendelay = 6 }
M.HOUSEHOLD = rb.lair{ group = M.PEOPLE, minlevel = 4992, maxlevel = 4995, maxmonsters = 1, regendelay = 10 }

-- Where somebody with a name lives.
function M.home(who)
    return rb.lair{ group = M.PEOPLE, genmonster = sm.id.monster(who), maxmonsters = 1, regendelay = 10 }
end

--- A room with a name of its own. `more.who` lives there, `more.shop` is what's sold; the rest are the room's fields.
function M.named(id, name, desc, more)
    local spec = { id = id, name = name, desc = desc }
    for k, v in pairs(more or {}) do spec[k] = v end
    local who, shop = spec.who, spec.shop
    spec.who, spec.shop = nil, nil
    if shop or spec.trainer then
        if shop then spec.room_type, spec.shopnum = 'Shop', sm.id.shop(shop) end
        if who then
            spec.mongroup, spec.genmonster, spec.maxmonsters, spec.regendelay = NPC, sm.id.monster(who), 1, 10
        end
    elseif who then
        spec.spawn = M.home(who)
    end
    return spec
end

-- READ something in one room: `what` is the word after it. Any other word goes on to items/reading.lua.
function M.reads(what, lines)
    return { read = { ways = { [what] = { you = lines, room = '%s stops to read.' } } } }
end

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

-- { area, room, direction, area, room, exit on the near side }: a room is its name or its x,y
local JOINS = {
    { 'gate_ward', { 14, 14 }, rb.N, 'market', { 14, 15 } },
    { 'gate_ward', { 20, 14 }, rb.N, 'market', { 20, 15 } },
    { 'gate_ward', 'wall_stair', rb.U, 'wall_walk', 'wall_stairhead' },
    { 'gate_ward', { 20, 12 }, rb.U, 'wall_walk', 'wall_ladder' },
    { 'market', { 14, 30 }, rb.N, 'crafts', { 14, 31 } },
    { 'market', { 24, 30 }, rb.N, 'crafts', { 24, 31 } },
    { 'market', { 27, 22 }, rb.E, 'docks', { 28, 22 } },
    { 'market', { 27, 17 }, rb.E, 'docks', { 28, 17 } },
    { 'market', { 27, 27 }, rb.E, 'docks', { 28, 27 } },
    { 'market', 'dry_fountain', rb.D, 'sewers', 'under_the_fountain' },
    { 'crafts', { 30, 31 }, rb.E, 'warrens', { 31, 31 } },
    { 'crafts', { 30, 37 }, rb.E, 'warrens', { 31, 37 } },
    { 'crafts', { 20, 43 }, rb.N, 'scholars', { 20, 44 } },
    { 'crafts', { 26, 43 }, rb.N, 'scholars', { 26, 44 } },
    { 'docks', { 31, 30 }, rb.N, 'warrens', { 31, 31 } },
    { 'docks', { 39, 30 }, rb.N, 'warrens', { 39, 31 } },
    { 'docks', { 45, 27 }, rb.E, 'temple', { 46, 27 } },
    { 'docks', { 40, 27 }, rb.D, 'sewers', 'outfall' },
    { 'warrens', { 46, 34 }, rb.E, 'temple', { 47, 34 } },
    { 'warrens', { 46, 38 }, rb.E, 'temple', { 47, 38 } },
    { 'warrens', { 36, 46 }, rb.N, 'scholars', { 36, 47 } },
    { 'warrens', 'lamp_well', rb.D, 'sewers', 'foot_of_the_well' },
    { 'warrens', 'rookery_stair', rb.U, 'rookery', 'rookery_foot' },
    { 'warrens', { 44, 36 }, rb.U, 'rookery', 'rookery_ladder' },
    { 'warrens', { 42, 41 }, rb.U, 'rookery', 'rookery_washing' },
    { 'temple', { 55, 42 }, rb.NW, 'heights', { 54, 43 } },
    { 'temple', 'crypt_stair', rb.D, 'catacombs', 'crypt_foot' },
    { 'temple', 'open_grave', rb.D, 'catacombs', { 50, 29 } },
    { 'temple', 'bell_tower', rb.U, 'bell_tower', 'ringing_loft' },
    { 'scholars', { 40, 52 }, rb.E, 'heights', { 41, 52 } },
    { 'scholars', { 40, 55 }, rb.E, 'heights', { 41, 55 } },
    { 'scholars', 'observatory', rb.U, 'observatory', 'observatory_stair' },
    { 'heights', { 62, 52 }, rb.E, 'palace', 'palace_gate' },
    { 'palace', 'council_chamber', rb.D, 'cellars', 'council_stair' },
    { 'palace', 'butlers_pantry', rb.D, 'cellars', { 68, 47 } },
    { 'palace', 'great_stair', rb.U, 'apartments', 'royal_landing' },
}

-- the areas drawn so far (TEMPORARY)
local BUILT = { gate_ward = true, wall_walk = true, market = true, docks = true, crafts = true, warrens = true, rookery = true, temple = true, bell_tower = true, catacombs = true, sewers = true, scholars = true, observatory = true }

--- An area's ways out to the others, for its `links`.
function M.links(area)
    local out = {}
    for _, j in ipairs(JOINS) do if BUILT[j[1]] and BUILT[j[4]] then
        local from, to = j[2], j[5]
        if type(from) == 'table' then from = M.cell(j[1], from[1], from[2]) end
        if type(to) == 'table' then to = M.cell(j[4], to[1], to[2]) end
        if j[1] == area then out[#out + 1] = { from, j[3], to } end
        if j[4] == area then out[#out + 1] = { to, rb.BACK[j[3]], from } end
    end end
    return out
end

return M
