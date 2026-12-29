-- What the water does to the zone's ways (tide.lua): which are only there at low water or at high, which rooms are the streets that go under, the
-- posts with nicks that tell the time by it, and the wheel at the Town Hatch. And the two doors that want a key.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local zone = sm.require('packs.sallow_mere.zone')
local tide = sm.require('packs.sallow_mere.tide')

local COVERED = 'It\'s under two fathoms of brown water, going by quite fast. There\'s a gull sitting on it.'
local AGROUND = 'The punt\'s sitting on the mud, with a crab in it. There\'s nothing here to float her.'

-- the reeds and the Holms
tide.only('low', 'low_road_head', 'east', COVERED)
tide.only('low', 'holm_hard', 'southeast', 'The stones go down into the water, one, two, and then it\'s only water. The islands are a good deal smaller than they were.')
tide.only('high', 'holm_hard', 'east', AGROUND)

-- the Stilts
tide.only('high', 'east_mooring', 'southeast', AGROUND)

-- the bar over to the Crab Holm is only there at low water; the long way is by the Thorn Holm
tide.only('low', 'holms_10_1', 'east', 'There was a bar of sand here, all the way over. There\'s a very smooth place in the water instead, going by quite quickly.')
tide.only('high', 'holms_16_0', 'northeast', AGROUND)

-- the roofs: three stairs down to the streets, and the stages where the punts land
local FULL = 'The stair goes down four steps, and then it\'s water, right up, with a chair in it.'
for _, id in ipairs{ 'school_loft', 'eels_attic', 'tanners_loft' } do tide.only('low', id, 'down', FULL) end
tide.only('high', 'school_stage', 'west', AGROUND)
tide.only('high', 'abbey_stage', 'north', AGROUND)
tide.only('high', 'east_stage', 'east', AGROUND)
tide.only('high', 'south_stage', 'south', AGROUND)

-- the iron door in the moot hall's floor
sm.exit.on('before_pass', { map = zone.map, room = zone:room('moot_door'), dir = 'down' }, function(_, who)
    if who.number then return end
    for _, i in ipairs(who:carries()) do if i == sm.id.item('moot_key') then return end end
    return 'It\'s iron, and it\'s locked. There\'s a keyhole as long as your thumb, with a rust mark round it the shape of a belt buckle.'
end)

-- the abbey
tide.only('low', 'causeway_foot', 'down', 'The street\'s gone. There\'s a gate-top, with a cormorant on it, and then there\'s just water, all the way to the roofs.')
tide.only('low', 'causeway_foot', 'northeast', 'The stones go in under the water a yard from your feet. It\'s over the rail. It\'s just about where they\'d have stood.')

-- the sluice house is locked, and the abbot has the key
sm.exit.on('before_pass', { map = zone.map, room = zone:room('sluice_door'), dir = 'east' }, function(_, who)
    if who.number then return end
    for _, i in ipairs(who:carries()) do if i == sm.id.item('sluice_key') then return end end
    return 'It doesn\'t move, and it isn\'t rust: it\'s locked. You\'d want something the shape of a crank to turn that.'
end)

tide.only('low', 'west_gate', 'down', 'The hill goes down into brown water, and there\'s a lamp-post, up to its neck. The roofs are a long swim off, and something else is swimming.')
tide.only('low', 'sluice_bank', 'down', 'The stair\'s under water from the third step, and it\'s all going past at the speed of a horse.')

-- the streets go under at high water, and whoever's in one comes up by the nearest of the chimneys: down the three stairs before any other
local chimneys = { 'school_loft', 'eels_attic', 'tanners_loft' }
for _, id in ipairs(zone:tagged('chimney')) do chimneys[#chimneys + 1] = id end
tide.streets(zone:tagged('street'), chimneys)

-- the nick posts
local POSTS = {}
for _, id in ipairs{ 'landing', 'the_hearthstone', 'nick_roof' } do POSTS[zone:room(id)] = true end
for _, word in ipairs{ 'read', 'look' } do
    sm.command{ word = word, min = word == 'look' and 1 or 4, run = function(p, words)
        if p.map ~= zone.map or not POSTS[p.room] then return false end
        local what = (words[#words] or ''):lower()
        if what ~= 'post' and what ~= 'nicks' then return false end
        tide.post(p)
    end }
end

local HATCH = zone:room('town_hatch')
sm.command{ word = 'turn', min = 4, run = function(p, words)
    if p.map ~= zone.map or p.room ~= HATCH or (words[#words] or ''):lower() ~= 'wheel' then return false end
    if tide.let_down(p) then
        sm.room.tell(p.map, p.room, 'The wheel fights, and gives, and spins. Under the whole town something the size of a barn door goes up in its grooves.', 'green')
    else
        p:tell('You heave on it. It\'s open as far as it\'ll go already.')
    end
end }
