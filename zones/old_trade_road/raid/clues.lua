-- What the raid sounds like (design/raid.md, section 7). Nothing says that there's a raid: players learn
-- what the horns mean, by asking about HORNS or the hard way.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')

local M = {}

local MAP, CITY = sm.id.map('old_trade_road'), 1
local function room(name) return sm.id.room(name, MAP) end

local function everyone(ev, line)
    ev:say({ map = MAP }, line, 'yellow')
    ev:say({ map = CITY }, line, 'yellow')
end

local HORNS = 'Far to the north, a war-horn sounds. Another answers it, and another.'
function M.horns(ev) everyone(ev, HORNS) end

-- the same with no raid: somebody has blown the tribes' war-horn (spoils.lua)
function M.sound_horns()
    for _, p in ipairs(sm.players()) do
        if p.map == MAP or p.map == CITY then p:tell(HORNS, 'yellow') end
    end
end

function M.broken_horn(ev)
    everyone(ev, 'A war-horn sounds, breaks off, and is not answered.')
end

-- the road by the orc hole, for the first minutes
function M.drums(ev)
    for n = 25, 46 do
        ev:say({ map = MAP, room = room('trade_road_' .. n) },
            'Drums are beating, somewhere behind the orc hole.')
    end
end

local quarry = {}     -- [room number] = true: the goatpath's rooms, where stones can be loosened
local by_river = {}   -- the bridge and the rooms beside it
local REEDS           -- the last room of the goatpath

-- A band has taken a step, or set off: whoever is `n` rooms ahead of it on the goatpath hears it coming.
function M.ahead(ev, band, all)
    local rooms = band:ahead(3)
    for i, r in ipairs(rooms) do
        if (all or i == 3) and r.map == MAP and quarry[r.room] then
            ev:say(r, 'Loose stones clatter down the rocks.')
        end
    end
    local map, at = band:where()
    if map == MAP and at == REEDS then
        for _, n in ipairs(by_river) do
            ev:say({ map = MAP, room = n }, 'The birds go up out of the reeds, all at once.')
        end
    end
end

-- the rooms have their numbers: `ids` are the goatpath's, by name
function M.ready(ids)
    for _, id in ipairs(ids) do quarry[room(id)] = true end
    REEDS = room('goatpath_18')
    for i, id in ipairs{ 'trade_road_13', 'western_bridge_south', 'western_bridge', 'western_bridge_north',
                         'trade_road_17', 'trade_road_18' } do
        by_river[i] = room(id)
    end
end

return M
