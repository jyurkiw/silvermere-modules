-- The rides move (design/events.md, 1): for about an hour the seven rides out of the fingerpost have all gone round together, one, two or three
-- places, so that whoever leaves by one goes down another. The way back in is the way it always was. It's put right by whoever finds the
-- Waywarden, who walks the rides while it lasts, and stops him.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local events = sm.require('packs.events.events')
local dbg = sm.require('packs.debugger.debugger')
local zone = sm.require('packs.west_wood.zone')
local WAYWARDEN = sm.require('packs.west_wood.monsters.events').WAYWARDEN
sm.require('packs.west_wood.areas.rides')

local MAP, HUB = zone.map, zone:room('seven_rides')

-- the eight ways out of the fingerpost (the King's Ride has two), round by the right from the north. East is the way home, and moves like the rest
local ARMS = { 'north', 'northeast', 'east', 'southeast', 'south', 'southwest', 'northwest', 'west' }
local PLACE = {}
for i, dir in ipairs(ARMS) do PLACE[dir] = i end

local M = { ARMS = ARMS }

--- Which way somebody goes who leaves by `dir`.
function M.goes(dir, turn) return ARMS[(PLACE[dir] - 1 + turn) % #ARMS + 1] end

local HOW_FAR = {
    'The fingerpost\'s where it was. But the grass in the clearing lies over in a ring, all one way, by the breadth of one ride.',
    'The fingerpost\'s where it was. But the grass in the clearing lies over in a ring, all one way, by the breadth of two rides.',
    'The fingerpost\'s where it was. But the grass in the clearing lies over in a ring, all one way, by the breadth of three rides.',
}

local through = false
for _, dir in ipairs(ARMS) do
    sm.exit.on('before_pass', { map = MAP, room = HUB, dir = dir }, function(_, who)
        local ev = events.running('rides_move')
        if through or not ev or not who or who.class == nil then return end
        local to = M.goes(dir, ev.data.turn)
        dbg.log('west_wood', 'rides', 'info', '%s left by the %s, and went %s', who.name, dir, to)
        through = true
        local ok, why = pcall(who.walk, who, to)
        through = false
        if not ok then error(why, 0) end
        return false
    end)
end

sm.room.on('after_enter', { map = MAP, rooms = { HUB }, who = 'player' }, function(_, p)
    local ev = events.running('rides_move')
    if ev then p:tell(HOW_FAR[ev.data.turn], 'cyan') end
end)

local function room(id) return { map = MAP, room = zone:room(id) } end
local ROUND = { 'seven_rides', 'gallows_oak', 'seven_rides', 'blind_end', 'seven_rides', 'sows_wallow', 'seven_rides', 'ladies_seat', 'seven_rides',
    'kings_milestone', 'seven_rides' }
local route = {}
for i, id in ipairs(ROUND) do route[i] = room(id) end

events.define{
    id = 'rides_move', name = 'The rides moving',
    when = { every = { 150, 270 }, first = { 40, 100 }, players = 1 },
    limit = 120, monsters = 1, first = 'moving',
    stages = { moving = {
        enter = function(ev)
            ev.data.turn = math.random(3)
            ev:say({ map = MAP }, 'All through the wood there\'s a long creak, like a gate as wide as the sky.', 'yellow')
            ev:band('waywarden', { WAYWARDEN })
        end,
        tick = function(ev)
            if ev.stage_ticks % 30 == 0 then ev:say({ map = MAP }, 'Somewhere off among the rides, somebody is knocking in a post.', 'yellow') end
        end,
    } },
    bands = { waywarden = {
        route = route, pace = 21,
        arrive = 'Somebody very tall comes out of %s with a hedge under each arm.', leave = 'The tall shape goes off to %s, moving things as it goes.',
        arrived = function(ev, band) if band then band.at, band.come = 1, nil end end,
        gone = function(ev) ev:finish('won') end,
    } },
    finish = function(ev, how)
        if how == 'won' then
            ev:say({ map = MAP }, 'There\'s a crash among the rides, and then a creak, and everything swings back to where it was.', 'green')
        else
            ev:say({ map = MAP }, 'The wood creaks again, longer. The rides are where they were, or near enough.', 'yellow')
        end
    end,
}

return M
