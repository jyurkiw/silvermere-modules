-- The old goatpath (design/goatpath.md): the orcs' and goblins' way around the army's camp, from the
-- crossing on the road (trade_road_36) down to the river at the Western Bridge (trade_road_17). For
-- characters above level 10.
--
--   * goatpath_1 to _18: the main path, with one monster in every second or third room
--   * eight dead ends off it, each a den of 2 to 4
--   * the river end is hidden from the bridge, and found with SEARCH: always after a raid has been through, and
--     by whoever has done the captain's quest (goatpath_quest.lua). The way out is never hidden
--
-- Its rooms and dens are areas/goatpath.json. The goblin stalkers that roam them are stalkers.lua's.
--
-- Returns { ROOMS, calm(), found(ctx, p), trample(), trampled(), ready() }: ROOMS are the rooms' names. calm and found
-- are for the JSON.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')

local events = sm.require('packs.events.events')
local quest = sm.require('packs.old_trade_road.goatpath_quest')

local M = {}

M.ROOMS = {}
for i = 1, 18 do M.ROOMS[i] = 'goatpath_' .. i end
for _, id in ipairs {
    'raiders_camp_1', 'raiders_camp_2', 'raiders_camp_3', 'raiders_banner', 'raiders_tents', 'raiders_cook_fires',
    'weeping_cave_1', 'weeping_cave_2', 'weeping_cave', 'overlook_track_1', 'goatpath_overlook',
    'goat_fold_1', 'goat_fold_2', 'goatherds_hut', 'goat_pen', 'reeds_1', 'reeds_2', 'sunken_barge',
} do M.ROOMS[#M.ROOMS + 1] = id end

-- no raid is going on (raid/raid.lua)
function M.calm() return events.running('raid') == nil end

-- For an hour after a raid anyone can see where it came out, and SEARCH always finds the way in.
function M.trample() sm.saved_world().goatpath_trampled = sm.now() + 60 * 60 end

function M.trampled() return sm.now() < (sm.saved_world().goatpath_trampled or 0) end

-- the rooms have their numbers
function M.ready()
    quest.ready()
    local map = sm.id.map('old_trade_road')
    sm.room.on('after_enter', { map = map, rooms = { sm.id.room('trade_road_17', map) }, who = 'player' },
        function(_, p)
            if M.trampled() then p:tell('The reeds on the west side have been trampled flat, by a lot of feet.') end
        end)
end

-- SEARCH WEST from the bridge: nobody there is told of it, and only these always find it
function M.found(_, p)
    if M.trampled() or p and p.class ~= nil and quest.knows(p) then return true end
end

return M
