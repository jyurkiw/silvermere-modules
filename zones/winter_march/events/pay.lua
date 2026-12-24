-- What an event pays: the same to everybody who did something in it and is still about. A kill of one of its monsters is something, for all of the
-- killer's party who are there.
--
--   local pay = sm.require('packs.winter_march.events.pay')
--   pay.kinds('march_ranks', { 'marching_man' })       whose deaths count
--   pay.everybody(ev, exp, line)

local sm = sm or require('tools.mock_sm.mock_sm')
local events = sm.require('packs.events.events')

local M, OF = {}, {}

function M.kinds(event, ids) for _, id in ipairs(ids) do OF[sm.id.monster(id)] = event end end

sm.on('monster_loot', function(m, killer)
    local ev = killer and OF[m.number] and events.running(OF[m.number])
    if not ev then return end
    for _, p in ipairs(killer:group()) do if p.map == m.map and p.room == m.room then ev:credit(p, 1) end end
end)

function M.everybody(ev, exp, line)
    for _, r in ipairs(ev:ranks()) do
        local p = r.player
        if p then
            p:tell(line, 'green')
            if not p:add_exp(exp) then p:tell('You\'d have learned something from it, if you hadn\'t been so in need of training.', 'yellow') end
        end
    end
end

return M
