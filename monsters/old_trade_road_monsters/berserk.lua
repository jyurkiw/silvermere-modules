-- The orc berserker's rage (zones/old_trade_road/design/goatpath.md, section 4). At the end of a round he fought in, one time
-- in ten, he tears at himself for a quarter of his full hit points. For the next round his blows cost
-- two thirds of the energy, so he has three of them for his usual two. With no more hit points than
-- that left he doesn't do it, so it never kills him.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')

local M = {}

M.BERSERKER = sm.require('packs.old_trade_road_monsters.monsters.tribe_fighters').ORC_BERSERKER
-- the chance, in percent: read each round, so a test can set it
M.PCT = 10

-- by monster id: who has struck a blow this round, and who rages until the round's end
local fought, raging = {}, {}

sm.on('fighter', function(attacker, _, a)
    if attacker.number ~= M.BERSERKER then return end
    fought[attacker.id] = true
    if raging[attacker.id] then a.energy = a.energy * 2 // 3 end
end)

sm.on('round_tick', function()
    local list = fought
    fought, raging = {}, {}
    for id in pairs(list) do
        local m = sm.monster(id)
        if m and m.number == M.BERSERKER and math.random(100) <= M.PCT then
            local cost = m.maxhp // 4
            if m.hp > cost then
                sm.room.tell(m.map, m.room,
                    ('The %s howls and tears at his own flesh!'):format(m.name), 'red')
                m:damage(cost)
                raging[id] = true
            end
        end
    end
end)

return M
