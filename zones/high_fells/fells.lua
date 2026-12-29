-- What the areas are drawn with: ways to fill a room, and every way from one area to the next, in one place so that each has its way back.
--
--   c.hunt(first, last, n)     kinds by their genindex, met now and then and wandering, n at most (2)
--   c.lair(first, last, n)     a lair: from 1 to n of them (2) for one character, there when they walk in, and more for a party
--   c.den(kind, minutes)       a boss's room
--   c.home(who)                somebody who lives there
--   c.named(id, name, desc, more)   a room of its own; more.who lives there, more.shop is what's sold, more.reads = { what, lines }
--                              is something to READ there, and the rest are the room's fields
--   c.links(area)              the ways out of an area, for its `links`

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local rb = sm.require('packs.commons.commons').at_least(2).rooms

local words = sm.require('packs.high_fells.story.words')
sm.require('packs.high_fells.items.shops')

local M = { zone = sm.require('packs.high_fells.zone'), rb = rb }
local HUNTED, NPC = 'Group13', rb.GROUPS.NPC

function M.hunt(first, last, n)
    return rb.spawn_group{ group = HUNTED, minlevel = first, maxlevel = last or first, maxmonsters = n or 1, regendelay = 3 }
end

function M.lair(first, last, n, minutes)
    return rb.lair{ type = 'budget', group = HUNTED, band = { group = HUNTED, minlevel = first, maxlevel = last or first }, most = n or 2, cooldown = minutes or 4 }
end

function M.den(kind, minutes)
    return rb.lair{ group = 'Lair', genmonster = sm.id.monster(kind), maxmonsters = 1, regendelay = minutes or 5 }
end

function M.home(who, n)
    return rb.lair{ group = 'NPC', genmonster = sm.id.monster(who), maxmonsters = n or 1, regendelay = 10 }
end

-- nobody's made here and nothing wanders in
M.NOTHING = rb.spawn_group{ group = 'Lair', minlevel = 0, maxlevel = 0 }

function M.named(id, name, desc, more)
    local spec = { id = id, name = name, desc = desc }
    for k, v in pairs(more or {}) do spec[k] = v end
    local who, shop = spec.who, spec.shop
    if spec.reads then
        local what, lines = spec.reads[1], spec.reads[2]
        words.on{ word = 'read', room = id, what = { what }, run = function(p)
            p:say_room(p.name .. ' stops to read.')
            for _, line in ipairs(lines) do p:tell(line) end
        end }
    end
    spec.who, spec.shop, spec.reads = nil, nil, nil
    if shop then
        spec.room_type, spec.shopnum = 'Shop', sm.id.shop(shop)
        if who then spec.mongroup, spec.genmonster, spec.maxmonsters, spec.regendelay = NPC, sm.id.monster(who), 1, 10 end
    elseif who then
        spec.spawn = M.home(who)
    elseif not spec.spawn then
        spec.spawn = M.NOTHING
    end
    return spec
end

-- ---------------------------------------------------------------- from one area to the next

local function by_words(words, you, leave, arrive) return rb.command_exit{ words = words, you = you, leave = leave, arrive = arrive } end

local CHAIR_DOWN = by_words({ 'sit chair', 'take chair', 'sit down' },
    'You sit in the chair, and the hook takes your weight. The edge goes up past you, and then a great deal of wall, with ferns on it. Your feet find a rock.',
    '%s sits in the chair, and goes down out of sight a jerk at a time.', '%s comes down out of the air in a chair.')
local CHAIR_UP = by_words({ 'sit chair', 'ring bell', 'take chair' },
    'You ring, and hold on. A long way up, somebody starts to turn a handle. The river gets smaller between your boots.',
    '%s goes up into the air in a chair.', '%s comes up over the edge in a chair.')
local GOAT_DOWN = by_words({ 'climb down', 'follow goat', 'climb path' },
    'You go down where the goat goes, on the outsides of your feet, with your face to the rock. It takes longer than the chair, and nobody winds you.',
    '%s climbs over the edge, where the goat goes.', '%s comes down the rock on hands and toes.')
local GOAT_UP = by_words({ 'climb up', 'follow goat', 'climb path' },
    'You go up where the goat goes. The droppings are the best guide to where there\'s a foothold.',
    '%s climbs up the rock, where the goat goes.', '%s climbs up over the edge, and disappoints a goat.')
local CHAIN = by_words({ 'pull chain', 'pull ring', 'haul chain' },
    'You haul. High in the wall a counterweight comes off its ledge, and an iron ladder walks down the rock to meet you, a rung at a time. You climb, and it goes up again behind you.',
    '%s hauls on the chain, and climbs a ladder that wasn\'t there.', '%s climbs up on to the ledge.')

-- (the bridge is a plain way at both ends, and story/crossing.lua says who may set foot on it)
-- { area, room, the way, area, room, how it's gone when that isn't plain, and how it's come back }
local JOINS = {
    { 'shelf', 'winch', rb.D, 'gorge', 'chair_foot', CHAIR_DOWN, CHAIR_UP },
    { 'shelf', 'goat_ledge', rb.D, 'gorge', 'goat_foot', GOAT_DOWN, GOAT_UP },
    { 'gorge', 'undercut_mouth', rb.D, 'undercut', 'undercut_foot' },
    { 'gorge', 'far_wall', rb.U, 'ladder_low', 'staples_low', CHAIN },
    { 'ladder_low', 'staples_low', rb.U, 'ladder_high', 'staples_high' },
    { 'ladder_high', 'staples_high', rb.U, 'farside', 'masons_door' },
    { 'bridge', 'bridge_4', rb.NW, 'farside', 'far_stump' },
    { 'farside', 'north_hurdle', rb.NW, 'heather', 'heather_gate' },
    { 'farside', 'west_hurdle', rb.NW, 'heather', 'heather_low_gate' },
    { 'heather', 'drove_gate', rb.W, 'steadings', 'drove_foot' },
    { 'heather', 'heather_top', rb.N, 'circles', 'moor_foot' },
    { 'circles', 'moor_edge', rb.W, 'scree', 'scree_east' },
    { 'circles', 'moor_north', rb.N, 'tarn', 'warm_beck' },
    { 'steadings', 'top_pasture', rb.N, 'scree', 'scree_gap' },
    { 'scree', 'scaffold_foot', rb.U, 'ledges', 'scaffold_top' },
    { 'scree', 'bone_fall', rb.U, 'ledges', 'bone_ledge' },
    { 'ledges', 'west_crack', rb.U, 'eyries', 'west_eyrie' },
    { 'ledges', 'east_crack', rb.U, 'eyries', 'east_eyrie' },
    { 'eyries', 'hook_ledge', rb.U, 'perch', 'perch_ladder' },
    { 'eyries', 'wind_door', rb.U, 'perch', 'wind_stair' },
    { 'scree', 'old_paving', rb.W, 'upper_hold', 'forecourt_east' },
    { 'upper_hold', 'low_stair', rb.D, 'lower_hold', 'low_stair_foot' },
    { 'lower_hold', 'mine_head', rb.D, 'workings', 'mine_bottom' },
    { 'workings', 'deep_shaft', rb.D, 'deep', 'deep_foot' },
    { 'deep', 'road_south', rb.N, 'dwarf_road', 'dwarf_road_1' },
    { 'deep', 'last_gate', rb.N, 'kings_stair', 'behind_the_gate' },
    { 'kings_stair', 'behind_the_gate', rb.U, 'kings_hall', 'stair_head' },
}

function M.links(area)
    local out = {}
    for _, j in ipairs(JOINS) do
        if j[1] == area then out[#out + 1] = { j[2], j[3], j[5], exit = j[6] } end
        if j[4] == area then out[#out + 1] = { j[5], rb.BACK[j[3]], j[2], exit = j[7] } end
    end
    return out
end

return M
