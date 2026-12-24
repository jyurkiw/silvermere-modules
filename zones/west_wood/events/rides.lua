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
local ARMS = { 'north', 'northeast', 'east', 'southeast', 'south', 'southwest', 'west', 'northwest' }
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

-- A walk can't be turned aside before it's made. So whoever goes down a ride that has moved has a moment to look at it (till the next medium
-- tick, three seconds at the most), and is walked back out of it and down the right one, with their party behind them. Somebody who has run on
-- by then has got away with it. `came` is who's in one: { [name] = the way they went }.
local came = {}

-- the first room of each, where they're drawn round the fingerpost (areas/rides.lua)
local ARM = { north = 'rides_9_7', northeast = 'rides_10_7', east = 'rides_10_8', southeast = 'rides_10_9', south = 'rides_9_9',
    southwest = 'rides_8_9', west = 'rides_8_8', northwest = 'rides_8_7' }
local AT = {}
for dir, id in pairs(ARM) do AT[dir] = zone:room(id) end

local put = {}      -- { [name] = the room this has just walked them into }: its hook runs when the tick is over
for dir, room in pairs(AT) do
    sm.room.on('after_enter', { map = MAP, rooms = { room }, who = 'player' }, function(ctx, p)
        if put[p.name] == room then put[p.name] = nil return end
        if not events.running('rides_move') then return end
        if ctx.from and ctx.from.map == MAP and ctx.from.room == HUB and ctx.how == 'walk' then came[p.name] = dir end
    end)
end

local late = {}     -- leaders who've waited a tick for the rest

local function way_back(room)
    for dir, e in pairs(sm.room.exits(MAP, room)) do if e.map == MAP and e.room == HUB then return dir end end
end

local function turn(p, dir, by)
    local to = M.goes(dir, by)
    for _, g in ipairs(p:group()) do g:tell('The ride swings round under you like a plank on a log.', 'yellow') put[g.name] = AT[to] end
    if p:walk(way_back(AT[dir])) and p:walk(to) then
        dbg.log('west_wood', 'rides', 'info', '%s left by the %s, and went %s', p.name, dir, to)
    end
end

sm.on('medium_tick', function()
    put = {}
    if not next(came) then return end
    local went, ev = came, events.running('rides_move')
    came = {}
    if not ev then return end
    local behind = {}
    -- leaders first, for they take the rest along
    local function each(leaders)
        for _, p in ipairs(sm.players()) do
            local dir = went[p.name]
            if dir and (p:group()[1].name == p.name) == leaders and p.map == MAP and p.room == AT[dir] then
                went[p.name] = nil
                -- those who follow are a moment behind
                for _, g in ipairs(leaders and p:group() or {}) do
                    if g.map == MAP and g.room == HUB and not late[p.name] then behind[p.name] = true end
                end
                if behind[p.name] then
                    came[p.name] = dir
                    goto next
                end
                for _, g in ipairs(p:group()) do if g.room == p.room and leaders then went[g.name] = nil end end
                turn(p, dir, ev.data.turn)
            end
            ::next::
        end
    end
    each(true)
    each(false)
    late = behind
end)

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
