-- The green night (design/events.md, 3): the wood comes for the burners' hearths, by three ways at once, to put them out. Two are stacks and
-- the third's the cook fire, in the middle of the camp. While one is lit the camp's safe. If all three go out, it isn't: nobody's Protected
-- there, and bramble comes in, until somebody has lit two of them again. LIGHT the HEARTH does it, once there's nothing in the room to stop you.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local events = sm.require('packs.events.events')
local zone = sm.require('packs.west_wood.zone')
local kinds = sm.require('packs.west_wood.monsters.events')
sm.require('packs.west_wood.areas.camp')

local MAP = zone.map
local CREEPER, BEADLE = kinds.CREEPER, kinds.GREEN_MAN
local HEARTHS = { hearth_1 = 'the Widow', hearth_2 = 'Long Tom', cook_fire = 'the cook fire' }
local CAMP = { 'camp', 'tally_hut', 'healers_tent', 'long_turf', 'cook_fire', 'toolmaker', 'camp_edge' }
local PUTS_OUT = 4      -- long ticks they need at a hearth
local PAYS = 50         -- gold for whoever was in it, when it's won

local M = {}

local function room(id) return { map = MAP, room = zone:room(id) } end
local function protect(ids, on) for _, id in ipairs(ids) do sm.room.set_protected(MAP, zone:room(id), on) end end
local function out(ev) local n = 0 for _ in pairs(ev.data.out) do n = n + 1 end return n end

local function creepers_at(id)
    local n = 0
    for _, m in ipairs(sm.room.monsters(MAP, zone:room(id))) do if m.number == CREEPER or m.number == BEADLE then n = n + 1 end end
    return n
end

-- each hearth they're at burns lower; the last to go out leaves the camp cold
local function smother(ev)
    for id, name in pairs(HEARTHS) do
        if not ev.data.out[id] and creepers_at(id) > 0 then
            local low = (ev.data.low[id] or 0) + 1
            ev.data.low[id] = low
            if low >= PUTS_OUT then
                ev.data.out[id] = true
                ev:say({ map = MAP }, ('The smoke over %s stops.'):format(name), 'red')
            else
                ev:say(room(id), 'They heap wet leaves on it. It hisses, and goes low.', 'yellow')
            end
        end
    end
    if out(ev) == 3 then ev:go('cold') end
end

local WAYS = { 'west', 'north', 'south' }
local ROUTES = {
    west = { room('camp_edge'), room('cook_fire') },
    north = { room('old_harry'), room('hearth_2') },
    south = { room('last_cut'), room('hearth_1') },
}

local function band(way)
    return { route = ROUTES[way], pace = 24,
        arrive = 'Bramble comes pouring in from %s, close to the ground, holding up wet leaves.', leave = 'The bramble goes on to %s.' }
end

events.define{
    id = 'green_night', name = 'The green night',
    when = { every = { 200, 360 }, first = { 80, 180 }, players = 1 },
    limit = 240, monsters = 12, first = 'creeping',
    stages = {
        creeping = {
            enter = function(ev)
                ev.data.out, ev.data.low, ev.data.sent = {}, {}, 0
                protect({ 'cook_fire' }, false)
                ev:say({ map = MAP }, 'The leaves have all turned over. Over towards the burners\' camp somebody is beating a pan.', 'yellow')
            end,
            tick = function(ev)
                -- three waves, the third with the Beadle in it
                if ev.data.sent < 3 and ev.stage_ticks >= 4 + ev.data.sent * 8 then
                    ev.data.sent = ev.data.sent + 1
                    for _, way in ipairs(WAYS) do
                        ev:band(way, ev.data.sent == 3 and way == 'south' and { BEADLE, CREEPER } or { CREEPER, CREEPER })
                    end
                    return
                end
                smother(ev)
                if ev.data.sent == 3 and #ev:bands() == 0 and ev.stage == 'creeping' and out(ev) < 3 then ev:finish('won') end
            end,
        },
        cold = {
            enter = function(ev)
                protect(CAMP, false)
                ev:say({ map = MAP }, 'There isn\'t a thread of smoke over the burners\' camp. All round the clearing, the trees take one step in.', 'red')
            end,
            tick = function(ev)
                if ev.stage_ticks >= 120 then return ev:finish('lost') end
                if ev.stage_ticks % 6 == 0 then
                    local id = CAMP[math.random(#CAMP)]
                    if creepers_at(id) < 2 then
                        sm.room.spawn(MAP, zone:room(id), { monster = CREEPER, no_delay = true, crowd = true })
                        ev:say(room(id), 'A bramble comes in under the wall.', 'yellow')
                    end
                end
            end,
        },
    },
    bands = { west = band('west'), north = band('north'), south = band('south') },
    resume = function(ev) protect(ev.stage == 'cold' and CAMP or { 'cook_fire' }, false) end,
    finish = function(ev, how)
        protect(CAMP, nil)
        for _, id in ipairs(CAMP) do
            for _, m in ipairs(sm.room.monsters(MAP, zone:room(id))) do if m.number == CREEPER then m:despawn('the hearths are lit') end end
        end
        if how ~= 'won' then
            ev:say({ map = MAP }, 'A thread of white smoke goes up from the burners\' camp. Hob Tarrant has done it by himself.', 'yellow')
            return
        end
        ev:say({ map = MAP }, 'Smoke stands up straight over the burners\' camp, and the leaves turn back the right way.', 'green')
        for _, r in ipairs(ev:ranks()) do
            local p = r.player
            if p and p.map == MAP then
                p:give{ gold = PAYS }
                p:tell(('Hob sends round his hat. Your share is %d gold crowns, two of them still warm.'):format(PAYS), 'yellow')
            end
        end
    end,
}

sm.on('monster_loot', function(m, killer)
    if m.map ~= MAP or m.number ~= CREEPER and m.number ~= BEADLE then return end
    local ev = events.running('green_night')
    if not ev or not killer then return end
    for _, p in ipairs(killer:group()) do
        if p.map == m.map and p.room == m.room then ev:credit(p, m.number == BEADLE and 4 or 1) end
    end
end)

local FIRES = { hearth = true, fire = true, stack = true, widow = true, tom = true, long = true }
for _, word in ipairs{ 'light', 'relight' } do
    sm.command{ word = word, min = #word, run = function(p, words)
        if p.map ~= MAP then return false end
        local here
        for id in pairs(HEARTHS) do if p.room == zone:room(id) then here = id end end
        local hot = false
        for _, w in ipairs(words) do hot = hot or FIRES[w:lower()] == true end
        if not here or not hot then return false end
        local ev = events.running('green_night')
        if not ev or not ev.data.out[here] then p:tell('It\'s lit. Leave it be, or Hob\'ll have something to say.') return end
        if creepers_at(here) > 0 then p:tell('You\'d never keep a flame in, with that leaning over you.') return end
        ev.data.out[here], ev.data.low[here] = nil, nil
        ev:credit(p, 3)
        p:tell('You scrape out the wet leaves, and blow, and go on blowing. It catches. You\'re black to the elbows, and very pleased.', 'green')
        p:say_room(p.name .. ' gets the fire going again.')
        ev:say({ map = MAP }, ('There\'s smoke again over %s.'):format(HEARTHS[here]), 'green')
        if ev.stage == 'cold' and out(ev) <= 1 then ev:finish('won') end
    end }
end

return M
