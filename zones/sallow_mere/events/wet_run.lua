-- The wet run (design/events.md, 3): Dravitt's people bring a cargo in, over the causeway and through the reeds to the road, two gangs of them, one
-- behind the other. Nobody's told, but three lights go out on the Holms. What they carry is worth stopping them for. If they get to the road, it's
-- gone.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local events = sm.require('packs.events.events')
local zone = sm.require('packs.sallow_mere.zone')
local kinds = sm.require('packs.sallow_mere.monsters.events')
sm.require('packs.sallow_mere.areas.a_landing')
sm.require('packs.sallow_mere.areas.d_holms')

local MAP = zone.map
local PAYS = 60

local function room(id) return { map = MAP, room = zone:room(id) } end
local C, R = kinds.COXSWAIN, kinds.RUNNER

events.define{
    id = 'wet_run', name = 'The wet run',
    when = { every = { 150, 300 }, first = { 50, 130 }, players = 1 },
    limit = 60, monsters = 6, first = 'running',
    stages = { running = {
        enter = function(ev)
            ev.data.through = 0
            ev:line('cargo', { { C, R, R }, { R, R } })
            ev:say({ map = MAP }, 'Out on the Holms three lights go out, one after another, and somebody whistles two notes.', 'yellow')
        end,
        tick = function(ev)
            if ev.stage_ticks == 12 then ev:say({ map = MAP }, 'A long line of feet is going through mud, somewhere southeast of the track, all in step.', 'yellow') end
            if #ev:bands('cargo') == 0 then ev:finish(ev.data.through == 0 and 'won' or 'lost') end
        end,
    } },
    sides = { crew = { kinds = { C, R }, players = true } },
    bands = { cargo = {
        route = { room('tea_quay'), room('near_holm'), room('holm_hard'), room('reed_gate'), room('causey_head') }, pace = 16,
        arrive = 'Men with kegs on poles come trotting in from %s.', leave = 'The kegs go off to %s, swinging.',
        arrived = function(ev, band)
            ev.data.through = ev.data.through + #band:monsters()
            ev:say(room('causey_head'), 'There\'s a cart waiting, with sacking on the wheels. The kegs go up, and the cart goes, and they all go with it.', 'yellow')
            band:dismiss()
        end,
    } },
    finish = function(ev, how)
        if how ~= 'won' then
            ev:say({ map = MAP }, 'A cock crows at the landing. Out on the Holms three lights come on again.', 'yellow')
            return
        end
        ev:say({ map = MAP }, 'Nobody comes to light the lanterns on the Holms. Somewhere on the south island, a great many plates are being thrown.', 'green')
        for _, r in ipairs(ev:ranks()) do
            local p = r.player
            if p and p.map == MAP then
                p:give{ gold = PAYS }
                p:tell(('One of the kegs has %d gold crowns in it, and no tea at all.'):format(PAYS), 'yellow')
            end
        end
    end,
}

sm.on('monster_loot', function(m, killer)
    if m.map ~= MAP or m.number ~= C and m.number ~= R then return end
    local ev = events.running('wet_run')
    if not ev or not killer then return end
    for _, p in ipairs(killer:group()) do if p.map == m.map and p.room == m.room then ev:credit(p, m.number == C and 4 or 2) end end
end)

return true
