-- What an event pays: the same to everybody who did something in it (ev:credit) and is still about. A kill of one of an event's monsters is
-- something, for all the killer's group that's there.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local events = sm.require('packs.events.events')
sm.require('packs.high_fells.monsters.comers')

local OF = {}
for kind, id in pairs{ giant_reiver = 'lifting', reiver_captain = 'lifting', storm_singer = 'storm', cinder_thing = 'flight' } do OF[sm.id.monster(kind)] = id end

sm.on('monster_loot', function(monster, killer)
    local ev = OF[monster.number] and events.running(OF[monster.number])
    if not ev or not killer or killer.class == nil then return end
    for _, p in ipairs(killer:group()) do
        if p.map == monster.map and p.room == monster.room then ev:credit(p, 1) end
    end
end)

return function(ev, exp, gold, line)
    for _, r in ipairs(ev:ranks()) do
        local p = r.player
        if p then
            p:tell(line, 'green')
            p:add_exp(exp)
            p:give{ gold = gold }
        end
    end
end
