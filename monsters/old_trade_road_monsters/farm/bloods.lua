-- The children's room's bloods at work (zones/old_trade_road/design/farm.md): as the last one in the room dies, one time in ten,
-- it casts merge blood, and a greater animated blood gets up. That one goes for somebody at once and follows
-- them anywhere on the farm or the road, and after 6 rounds it falls apart, and nobody is paid for it.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local B = sm.require('packs.old_trade_road_monsters.monsters.animated_bloods')

local MERGE_PCT = 10
local ROUNDS = 6

-- [id] = rounds it has left, besides the one it came in
local greater = {}

local function pick(list) return list[math.random(#list)] end

sm.on('monster_cast', function(m, _, spell, c)
    if spell ~= B.MERGE or c.kind ~= 'death' then return end
    for _, other in ipairs(sm.room.monsters(m.map, m.room)) do
        if other.number == B.BLOOD and other.id ~= m.id and other.hp > 0 then return false end
    end
    if math.random(100) > MERGE_PCT then return false end
end)

sm.on('monster_cast_done', function(m, _, spell)
    if spell ~= B.MERGE then return end
    for _, g in ipairs(sm.room.monsters(m.map, m.room)) do
        if g.number == B.GREATER and not greater[g.id] then
            greater[g.id] = ROUNDS + 1
            local here = sm.room.players(m.map, m.room)
            if #here > 0 then g:anger(pick(here)) end
        end
    end
end)

-- one that was there before a restart, or that a sysop made
sm.on('hit_roll', function(attacker, defender)
    for _, m in ipairs({ attacker, defender }) do
        if m.number == B.GREATER and not greater[m.id] then greater[m.id] = ROUNDS + 1 end
    end
end)

sm.on('monster_loot', function(m)
    if m.number == B.GREATER then greater[m.id] = nil end
end)

sm.on('round_tick', function()
    local still = {}
    for id, left in pairs(greater) do
        local g = sm.monster(id)
        -- its id may be another's by now
        if g and g.number == B.GREATER then
            if left > 1 then
                still[id] = left - 1
            else
                sm.room.tell(g.map, g.room,
                    'The greater animated blood sags, and pours away between the cracks in the ground.', 'red')
                g:despawn('it held together for 6 rounds')
            end
        end
    end
    greater = still
end)
