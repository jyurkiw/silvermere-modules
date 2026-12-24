-- The fall in the cutting (design/events.md). The hill groans, half a minute later the roof comes down between the Wet Place and the Long Props, and
-- nobody goes through there until it's been dug out. The camp digs, slowly. Anybody can DIG, from either side, and things come out of what they move.
--
-- The rope up the side cut goes over the top, as ever.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local events = sm.require('packs.events.events')
local zone = sm.require('packs.red_valley.zone')
local digs = sm.require('packs.red_valley.monsters.diggings')
local dbg = sm.require('packs.debugger.debugger')

local MAP = zone.map
local WEST, EAST = zone:room('the_wet_place'), zone:room('the_long_props')
local HEARS = {}
for _, id in ipairs{ 'tunnel_mouth', 'tunnel_2', 'tunnel_3', 'side_cut', 'tunnel_6', 'tunnel_7', 'daylight', 'camp_middle', 'camp_ladder_foot', 'working_1', 'props_store' } do
    HEARS[#HEARS + 1] = zone:room(id)
end

local M = {
    EARTH = 60,        -- barrows of it. The camp shifts one a long tick, and a digger one a shovelful
    WAIT = 6,          -- seconds between two shovelfuls
    GOLD = 12, EXP = 900,   -- for half of it dug, the most one digger is paid for
    NEEDS = 8,         -- barrows of your own before Corrie notices
}

local function both(ev, text, colour)
    for _, r in ipairs{ WEST, EAST } do ev:say({ map = MAP, room = r }, text, colour) end
end
local function about(ev, text)
    for _, r in ipairs(HEARS) do ev:say({ map = MAP, room = r }, text, 'yellow') end
end

local function falls(ev)
    ev.data.left = M.EARTH
    for _, r in ipairs{ WEST, EAST } do
        for _, p in ipairs(sm.room.players(MAP, r)) do
            p:tell('The roof comes in. Something the size of a door hits you across the back, and there\'s a long red roar with no air in it.', 'red')
            p:damage{ amount = math.random(20, 40) }
        end
    end
    both(ev, 'When you can see again, the way on isn\'t there. There\'s a wall of earth and broken axles, and somebody\'s shovel sticking out of it.', 'yellow')
    about(ev, 'There\'s a thud that you feel in your feet, and then a wind full of dust. A bell rings in the camp.')
end

-- something that was in there and didn't care for it
local function comes_out(room)
    if #sm.room.monsters(MAP, room) >= 3 then return end
    local kind = math.random(3) == 1 and digs.MUDCREEPER or digs.GNAWER
    if sm.room.spawn(MAP, room, { monster = kind, no_delay = true, crowd = true }) then
        sm.room.tell(MAP, room, 'The earth bulges, and something that was in it isn\'t.', 'red')
    end
end

local function shift(ev, n)
    ev.data.left = ev.data.left - n
    if ev.data.left <= 0 then return ev:finish(#ev:ranks() > 0 and 'won' or 'lost') end
    if not ev.data.half and ev.data.left <= M.EARTH // 2 then
        ev.data.half = true
        both(ev, 'You can hear shovels, from the other side.', 'yellow')
    end
end

events.define{
    id = 'fall', name = 'The fall in the cutting',
    when = { every = { sm.settings().slide_minutes_min or 100, sm.settings().slide_minutes_max or 200 }, players = 1 },
    limit = 80, first = 'groans',
    stages = {
        groans = { enter = function(ev)
            both(ev, 'The hill groans, long and low, like a big dog dreaming. A trickle of dust starts, and doesn\'t stop.', 'yellow')
            about(ev, 'Somewhere over your head, the hill groans.')
        end, ticks = 1, next = 'shut' },
        shut = { enter = falls, tick = function(ev)
            for _, r in ipairs{ WEST, EAST } do
                if #sm.room.players(MAP, r) > 0 and math.random(3) == 1 then comes_out(r) end
            end
            shift(ev, 1)
        end },
    },
    finish = function(ev, how)
        if ev.stage ~= 'shut' then return end
        both(ev, 'The last of it slides away, and there\'s a lantern on the far side, and a red face behind it, grinning.', 'green')
        about(ev, 'Somebody cheers, a long way in. The dust begins to settle.')
        dbg.log('red_valley', 'fall', 'info', 'cleared: %s, %d dug', how, #ev:ranks())
        for _, r in ipairs(ev:ranks()) do
            local p = r.player
            if p and r.points >= M.NEEDS then
                local share = math.min(r.points, M.EARTH // 2)
                p:tell(('A boy comes round with a hat of money from Corrie. You get %d gold for your digging.'):format(M.GOLD * share // (M.EARTH // 2) + 3), 'yellow')
                p:give{ gold = M.GOLD * share // (M.EARTH // 2) + 3 }
                p:add_exp(M.EXP * share // (M.EARTH // 2))
            end
        end
    end,
}

local function shut(ctx, who)
    local ev = events.running('fall')
    if not ev or ev.stage ~= 'shut' then return end
    return who and who.class ~= nil and 'There\'s a hill in the way. It could be dug, or there\'s the rope.' or false
end
sm.exit.on('before_pass', { map = MAP, room = WEST, dir = 'southeast' }, shut)
sm.exit.on('before_pass', { map = MAP, room = EAST, dir = 'northwest' }, shut)

local dug = {}   -- [player's id] = when they may again
sm.command{ word = 'dig', run = function(p)
    if p.map ~= MAP or (p.room ~= WEST and p.room ~= EAST) then return false end
    local ev = events.running('fall')
    if not ev or ev.stage ~= 'shut' then return p:tell('There\'s nothing down that wants digging out. The props would rather you didn\'t.') end
    if (dug[p.id] or 0) > sm.now() then return p:tell('You\'re still getting your breath.') end
    dug[p.id] = sm.now() + M.WAIT
    p:tell('You fill a barrow. It\'s dry as biscuit, all the way through.')
    p:say_room(('%s digs.'):format(p.name))
    ev:credit(p, 1)
    if math.random(8) == 1 then comes_out(p.room) end
    shift(ev, 1)
end }

return M
