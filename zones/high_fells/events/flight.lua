-- The flight (design/events.md, 3). The birds stop. A minute later something goes over, along one of the two lines on the heather, and whoever is on
-- that line and standing up is burned. It lights the heather, and small fires get up out of it on legs, and go down the hill to the hurdles.
--
-- Nobody says what goes over. If she was killed a little while ago, nothing does.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local events = sm.require('packs.events.events')
local zone = sm.require('packs.high_fells.zone')
local pay = sm.require('packs.high_fells.events.pay')
local heather = sm.require('packs.high_fells.areas.d_heather')
sm.require('packs.high_fells.areas.c_farside')
sm.require('packs.high_fells.areas.g_tarn')

local MAP = zone.map
local function at(id) return { map = MAP, room = zone:room(id) } end
local THING, SCATHE = sm.id.monster('cinder_thing'), sm.id.monster('scathe')
local EXP, GOLD, BURNS, GRIEF = 100000, 50, 320, 3 * 60 * 60

-- the long line's the seventh row of the drawing, and the other goes across it from corner to corner
local LINES = { long = {}, slant = {} }
for _, letter in ipairs{ 'b', 'B' } do
    for _, id in ipairs(heather.by[letter]) do
        local v = zone.where[id][2]
        LINES[v == 13 and 'long' or 'slant'][#LINES[v == 13 and 'long' or 'slant'] + 1] = id
    end
end
for _, line in pairs(LINES) do line[#line + 1] = 'ashmanes_ring' end

local low = {}   -- who's lying down: [player's id] = true, for the one pass

local function outdoors(ev, text, colour)
    for id, where in pairs(zone.where) do
        if where[3] >= 0 and not id:find('hold') and not id:find('hall') then ev:say(at(id), text, colour) end
    end
end

events.define{
    id = 'flight', name = 'The flight',
    when = { every = { sm.settings().flight_minutes_min or 200, sm.settings().flight_minutes_max or 420 }, first = { 90, 240 }, players = 1 },
    limit = 44, monsters = 12, first = 'quiet', not_with = { 'storm' },
    stages = {
        quiet = { enter = function(ev)
            local died = sm.saved_world().scathe_dead
            if died and sm.now() < died + GRIEF then return ev:finish('stopped') end
            ev.data.line = math.random(2) == 1 and 'long' or 'slant'
            low = {}
            outdoors(ev, 'The birds stop. All of them do, all over the hill, in the middle of a word.', 'yellow')
            for _, id in ipairs(LINES[ev.data.line]) do ev:say(at(id), 'The ash at your feet starts to run along the ground, all one way, as if something had breathed in.', 'red') end
        end, ticks = 2, next = 'over' },
        over = { enter = function(ev)
            outdoors(ev, 'Something goes over. You don\'t look up. It\'s red, on the inside of your eyelids, and it takes a long time to go by.', 'red')
            for _, id in ipairs(LINES[ev.data.line]) do
                for _, p in ipairs(sm.room.players(MAP, zone:room(id))) do
                    if p.hp > 0 then
                        if low[p.id] then p:tell('You lie with your face in the ash. The back of your coat goes stiff. Then it\'s gone by, and you\'re still thinking about a teaspoon.', 'green')
                        else p:tell(('It goes along the line, from one end to the other, and you\'re standing on it, for %d damage!'):format(p:damage{ amount = BURNS, element = 'fire' }), 'red') end
                    end
                end
            end
            low = {}
        end, ticks = 1, next = 'fires' },
        fires = { enter = function(ev)
            local line = LINES[ev.data.line]
            ev:say({ map = MAP }, 'There\'s a line of smoke right across the heather, as straight as a ruler. Bits of it have got up, and they\'re coming down the hill.', 'yellow')
            for i = 1, 3 do
                local b = ev:band('fires', { THING, THING, THING }, nil, at(line[1 + (i * 5) % #line]))
                if b then b:go_to(MAP, zone:room('north_hurdle')) end
            end
            ev.data.lit = 0
        end, tick = function(ev)
            local n = 0
            for _, b in ipairs(ev:bands()) do
                local _, room = b:where()
                if b:at_end() and room == zone:room('north_hurdle') then
                    for _, m in ipairs(b:monsters()) do m:despawn('into the hurdle'); ev.data.lit = ev.data.lit + 1 end
                    ev:say(at('north_hurdle'), 'The small fires jump up on the hurdle, all in a row, like hens, and it goes up with a roar.', 'red')
                else
                    n = n + #b:monsters()
                end
            end
            if n == 0 then ev:finish(ev.data.lit < 4 and 'won' or 'lost') end
        end },
    },
    bands = { fires = { pace = 36, arrive = 'Small fires come skipping in from %s, on legs.', leave = 'The small fires skip off to %s, leaving others.' } },
    finish = function(ev, how)
        if how == 'won' then
            ev:say({ map = MAP }, 'The last of the fires is trodden out. Somewhere high up a lark tries a note, and then the rest of it.', 'green')
            pay(ev, EXP, GOLD, 'Sister Wenna goes round with a jar and a hat. The jar\'s for your hands. The hat\'s got money in it, for you.')
        elseif how ~= 'stopped' then
            ev:say({ map = MAP }, 'There\'s a glow down at the hurdles, and people running with buckets. They\'ve got good at it. They\'ll have it out by morning.', 'yellow')
        end
    end,
}

local burning = {}
for _, line in pairs(LINES) do for _, id in ipairs(line) do burning[zone:room(id)] = true end end
for _, word in ipairs{ 'lie', 'duck', 'drop' } do
    sm.command{ word = word, min = #word, run = function(p)
        local ev = events.running('flight')
        if not ev or p.map ~= MAP or not burning[p.room] or ev.stage ~= 'quiet' then return false end
        low[p.id] = true
        p:tell('You lie down flat in the ash, and shut your eyes, and think about a teaspoon.')
    end }
end

sm.on('monster_loot', function(m) if m.number == SCATHE then sm.saved_world().scathe_dead = sm.now() end end)
