-- Where the jackdaws' gold goes. A mob of jackdaws that hurts somebody now and then takes a crown off them. Kill it, and it
-- drops what it has. Get away from it, or be killed, and it has gone to Old Jack, who sits on it until somebody comes for it.
--
-- The hoard is kept over a restart: sm.saved_world().hoard, in crowns.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local orchards = sm.require('packs.red_valley.monsters.orchards')

local TAKES = 12     -- in a hundred blows that hurt
local MOST = 500     -- crowns: he can't sit on more

local held = {}      -- [monster's id] = { crowns, map, room }

local function to_the_nest(n)
    local w = sm.saved_world()
    w.hoard = math.min(MOST, (w.hoard or 0) + n)
end

local function steal(m, p)
    if not p:take{ gold = 1 } then return end
    p:tell('One of the jackdaws has a gold crown of yours in its beak!', 'yellow')
    local h = held[m.id] or { crowns = 0 }
    h.crowns = h.crowns + 1
    held[m.id] = h
end

sm.on('blow', function(attacker, defender, b)
    if attacker.class ~= nil or defender.class == nil then return end
    if attacker.number ~= orchards.JACKDAWS or b.outcome ~= 'hit' or b.damage < 1 then return end
    if math.random(100) > TAKES then return end
    -- nothing is taken inside a blow
    sm.after_blow(function() steal(attacker, defender) end)
end)

sm.on('monster_loot', function(m)
    if m.number == orchards.JACKDAWS then
        local h = held[m.id]
        held[m.id] = nil
        if h then m:drop{ gold = h.crowns } end
    elseif m.number == orchards.OLD_JACK then
        local w = sm.saved_world()
        if (w.hoard or 0) > 0 then
            m:drop{ gold = w.hoard }
            w.hoard = nil
        end
    end
end)

-- those with nobody left to fight have flown home with it
sm.on('long_tick', function()
    for id, h in pairs(held) do
        local m = sm.monster(id)
        if not m or m.number ~= orchards.JACKDAWS or #sm.room.players(m.map, m.room) == 0 then
            held[id] = nil
            to_the_nest(h.crowns)
        end
    end
end)

return { MOST = MOST, add = to_the_nest }
