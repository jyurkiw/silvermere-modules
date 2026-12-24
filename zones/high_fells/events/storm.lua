-- The storm (design/events.md, 2). Somebody up at the stones sings one in. While it's on, the chair won't run, and anybody out on the high ground is
-- picked out now and then: their hair stands up, and half a minute later the lightning comes down where they were. It stops when the
-- singer does, or by itself in the end.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local events = sm.require('packs.events.events')
local zone = sm.require('packs.high_fells.zone')
local pay = sm.require('packs.high_fells.events.pay')
for _, a in ipairs{ 'a_shelf', 'c_farside', 'd_heather', 'f_circles', 'h_cliffs' } do sm.require('packs.high_fells.areas.' .. a) end

local MAP = zone.map
local SINGER = sm.id.monster('storm_singer')
local EXP, GOLD, STRIKE = 120000, 60, { 90, 150 }
local STANDS = { 'orms_stone', 'the_wives', 'singers_stone' }

-- the high ground, by the areas' names: every room of it that has no name of its own
local high
local function exposed(room)
    if not high then
        high = {}
        for id in pairs(zone.where) do
            for _, area in ipairs{ 'circles_', 'ledges_', 'eyries_', 'perch_' } do
                if id:sub(1, #area) == area and id ~= 'perch_ladder' then high[zone:room(id)] = true end
            end
        end
    end
    return high[room]
end

events.define{
    id = 'storm', name = 'The storm',
    when = { every = { sm.settings().storm_minutes_min or 150, sm.settings().storm_minutes_max or 300 }, first = { 60, 180 }, players = 1 },
    limit = 60, first = 'wind', not_with = { 'flight' },
    stages = {
        wind = { enter = function(ev)
            ev:say({ map = MAP }, 'You feel it first in your teeth: one low note, going on and on. Far off over the moor the clouds have started to go round.', 'yellow')
        end, ticks = 2, next = 'storm' },
        storm = { enter = function(ev)
            local id = STANDS[math.random(#STANDS)]
            ev.data.at = id
            sm.room.spawn(MAP, zone:room(id), { monster = SINGER, no_delay = true, crowd = true })
            ev:say({ map = MAP }, 'The storm comes down on the fells all together, like a tray being dropped.', 'red')
            ev:say({ map = MAP, room = zone:room(id) }, 'An old giantess is standing here with her arms up, singing. It\'s HER.', 'red')
        end, tick = function(ev)
            -- who was picked out last time, and hasn't moved
            for name, room in pairs(ev.data.marked or {}) do
                for _, p in ipairs(sm.room.players(MAP, room)) do
                    if p.name == name and p.hp > 0 then
                        local dealt = p:damage{ amount = math.random(STRIKE[1], STRIKE[2]), element = 'lightning' }
                        p:tell(('The lightning comes down exactly where you\'re standing, for %d damage!'):format(dealt), 'red')
                    end
                end
            end
            ev.data.marked = {}
            local out = {}
            for _, p in ipairs(sm.players()) do if p.map == MAP and p.hp > 0 and exposed(p.room) then out[#out + 1] = p end end
            for i = 1, math.min(2, #out) do
                local p = table.remove(out, math.random(#out))
                ev.data.marked[p.name] = p.room
                p:tell('Every hair on you stands up, and there\'s a taste of pennies. The rock you\'re standing on has begun to fizz.', 'yellow')
                if i == 2 then break end
            end
            if ev.stage_ticks % 6 == 0 then
                ev:say({ map = MAP }, 'Thunder goes round the fells, and comes back to see if it left anything.')
            end
            local there = false
            for _, m in ipairs(sm.room.monsters(MAP, zone:room(ev.data.at))) do there = there or m.number == SINGER and m.hp > 0 end
            if not there then ev:finish('won') end
        end },
    },
    finish = function(ev, how)
        if ev.data.at then
            for _, m in ipairs(sm.room.monsters(MAP, zone:room(ev.data.at))) do if m.number == SINGER then m:despawn('she has sung herself out') end end
        end
        if how == 'won' then
            ev:say({ map = MAP }, 'The note stops. The clouds go on for a bit by themselves, and lose the thread, and drift off. It\'s going to be a nice evening.', 'green')
            pay(ev, EXP, GOLD, 'In the wet grass where she stood there\'s a scatter of old gold, fused in a lump. It breaks up into about your share.')
        elseif how ~= 'stopped' then
            ev:say({ map = MAP }, 'The storm\'s sung itself hoarse. It goes off over the gorge, grumbling, and the chair stops going round.', 'yellow')
        end
    end,
}
