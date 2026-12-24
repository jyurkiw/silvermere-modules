-- What an event pays: the same to everybody who did something in it (ev:credit), who's still about. A kill of one of an event's
-- monsters is something, for all the killer's group.

local sm = sm or require('tools.mock_sm.mock_sm')
local events = sm.require('packs.events.events')
sm.require('packs.royal_city.monsters.called')

local OF = { [sm.id.monster('agitator')] = 'highcrown_riot', [sm.id.monster('hired_rioter')] = 'highcrown_riot',
    [sm.id.monster('called_dead')] = 'highcrown_bells', [sm.id.monster('called_serjeant')] = 'highcrown_bells' }

sm.on('monster_loot', function(monster, killer)
    local ev = OF[monster.number] and events.running(OF[monster.number])
    if not ev or not killer then return end
    for _, p in ipairs(killer:group()) do
        if p.map == killer.map and p.room == killer.room then ev:credit(p, 1) end
    end
end)

return function(ev, exp, line, items)
    for _, r in ipairs(ev:ranks()) do
        local p = r.player
        if p then
            p:tell(line, 'green')
            p:add_exp(exp)
            for _, i in ipairs(items or {}) do p:give(i) end
        end
    end
end
