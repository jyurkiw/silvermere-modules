-- The warchief's one trick (design/raid.md, section 2): every fifth round of his fight he calls a runt.
-- He never leaves the Banner; raid.lua puts him there.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')

local M = sm.require('packs.old_trade_road.raid.boss_monsters')

M.CALL_EVERY = 5      -- rounds
M.RUNTS = 4           -- and no more than this many about him at once

-- by monster id: whether a blow was struck by him or at him this round, and the rounds he has fought
local fought, rounds = {}, {}

sm.on('hit_roll', function(attacker, defender)
    if attacker.number == M.WARCHIEF then fought[attacker.id] = true end
    if defender.number == M.WARCHIEF then fought[defender.id] = true end
end)

sm.on('round_tick', function()
    local list = fought
    fought = {}
    for id in pairs(list) do
        local m = sm.monster(id)
        if m and m.number == M.WARCHIEF and m.hp > 0 then
            rounds[id] = (rounds[id] or 0) + 1
            if rounds[id] % M.CALL_EVERY == 0 then
                local runts = 0
                for _, other in ipairs(sm.room.monsters(m.map, m.room)) do
                    if other.number == M.RUNT then runts = runts + 1 end
                end
                if runts < M.RUNTS then
                    sm.room.tell(m.map, m.room, 'The orc warchief bellows, and a runt comes running!', 'yellow')
                    sm.room.spawn(m.map, m.room, { monster = M.RUNT, no_delay = true, crowd = true })
                end
            end
        end
    end
end)

sm.on('monster_loot', function(m)
    if m.number == M.WARCHIEF then rounds[m.id] = nil end
end)

return M
