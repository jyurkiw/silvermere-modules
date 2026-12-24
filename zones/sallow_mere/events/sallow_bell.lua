-- The moot bell rings (design/events.md, 2), with nothing in it, and some of the people of Sallow get up and go to the ferry. They come by the white
-- stones, each with a penny. The lights come for them. Whoever's at the landing when enough of them have got there sees Nan let down the rope.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local events = sm.require('packs.events.events')
local zone = sm.require('packs.sallow_mere.zone')
local kinds = sm.require('packs.sallow_mere.monsters.events')
local things = sm.require('packs.sallow_mere.items.things')
sm.require('packs.sallow_mere.areas.a_landing')
sm.require('packs.sallow_mere.areas.b_reeds')

local MAP = zone.map
local LOTS, EACH, ENOUGH = 3, 3, 5       -- parties of them, how many in each, and how many have to get there
local PAYS, PENNIES = 70, 3

local function room(id) return { map = MAP, room = zone:room(id) } end
local P, L = kinds.PASSENGER, kinds.PALE_LANTERN

local function done(ev)
    if ev.data.sent < LOTS or #ev:bands('passengers') > 0 then return end
    ev:finish(ev.data.over >= ENOUGH and 'won' or 'lost')
end

local function lanterns(from, to)
    return { route = { room(from), room(to) }, pace = 15,
        arrive = 'White lights come bobbing out of %s. "This way," says one of them.', leave = 'The white lights go off to %s, holding themselves up high.' }
end

events.define{
    id = 'sallow_bell', name = 'The moot bell ringing',
    when = { every = { 180, 330 }, first = { 60, 150 }, players = 1 },
    limit = 90, monsters = 20, first = 'walking',
    stages = { walking = {
        enter = function(ev)
            ev.data.sent, ev.data.over = 0, 0
            ev:say({ map = MAP }, 'A great bell begins to ring, out over the mere, where the town was. It rings twelve.', 'cyan')
        end,
        tick = function(ev)
            if ev.data.sent < LOTS and ev.stage_ticks >= 1 + ev.data.sent * 6 then
                ev.data.sent = ev.data.sent + 1
                local lot = {}
                for i = 1, EACH do lot[i] = P end
                ev:band('passengers', lot)
                ev:band(ev.data.sent % 2 == 1 and 'south_lights' or 'north_lights', { L, L })
                if ev.data.sent == 1 then
                    ev:say({ map = MAP }, 'People are coming along the track through the reeds, in their good coats, carrying things. They\'re going to the ferry.', 'cyan')
                end
                return
            end
            done(ev)
        end,
    } },
    sides = { passengers = { kinds = { P } }, lights = { kinds = { L }, players = true } },
    bands = {
        passengers = {
            route = { room('low_road_head'), room('reed_gate'), room('landing') }, pace = 12,
            arrive = 'Some people come from %s, stepping where the stones are. None of them has a shadow.', leave = 'They go on to %s, holding their pennies out in front of them.',
            arrived = function(ev, band)
                local n = #band:monsters()
                ev.data.over = ev.data.over + n
                ev:say(room('landing'), 'They stand at the top of the steps, and put their pennies down on the winch, one by one. Nan looks at each of them, and says a name. Then there\'s only the pennies.', 'cyan')
                band:dismiss()
            end,
        },
        south_lights = lanterns('last_lamp', 'reed_gate'),
        north_lights = lanterns('singing_pool', 'reed_gate'),
    },
    finish = function(ev, how)
        if how ~= 'won' then
            ev:say({ map = MAP }, 'The bell stops. There are a good many lights out in the reeds tonight, all going away.', 'yellow')
            return
        end
        ev:say({ map = MAP }, 'The bell stops, and for a minute there isn\'t another sound on the whole of the mere. Then a small bell answers it, from the river.', 'green')
        for _, r in ipairs(ev:ranks()) do
            local p = r.player
            if p and p.map == MAP then
                p:give{ gold = PAYS }
                for _ = 1, PENNIES do p:give(things.GRAVE_PENNY) end
                p:tell(('There\'s %d gold in your pocket that wasn\'t there, and it\'s wet, and %d pennies, for the ferry.'):format(PAYS, PENNIES), 'yellow')
            end
        end
    end,
}

sm.on('monster_loot', function(m, killer)
    if m.map ~= MAP or m.number ~= L then return end
    local ev = events.running('sallow_bell')
    if not ev or not killer then return end
    for _, p in ipairs(killer:group()) do if p.map == m.map and p.room == m.room then ev:credit(p, 2) end end
end)

return true
