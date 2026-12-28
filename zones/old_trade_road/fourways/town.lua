-- Fourways, the trade post at the end of the road (design/trade_town.md, section 3): one long street of 9 rooms from
-- gate to gate, a short lane north and south from its middle, and 12 buildings, six a side.
--
--                                 north_gate
--   stables chandler tower_hall   north_lane   inn       bank       healer
--   street_w3   _w2     _w1       crossroads   street_e1    _e2       _e3
--   tannery smithy  general_store south_lane   guildhall wagon_yard guard_house
--                                 south_gate
--
-- west_gate and east_gate are at the street's ends, and the wizard's tower goes up from tower_hall. Every name starts
-- with fourways_. The rooms are areas/fourways.json.
--
-- Only its own people are made in it. Nothing follows anybody in: the gates are rooms of the type Guard, and the
-- game keeps every other type out of those. Outlaws are turned away as at the royal army's camp, on all seven ways
-- in: the old trade road's, and those of the six roads out (roads_out.lua).
--
-- Returns { ready() }, for once the rooms are defined.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local camp = sm.require('packs.old_trade_road.army_camp')
local roads_out = sm.require('packs.old_trade_road.fourways.roads_out')

local M = {}

local function at_the_gate(_, who)
    if who and who.class ~= nil and who.evil >= camp.OUTLAW then
        return '"We\'ve enough of your sort outside," says the guard on the gate.'
    end
end

-- sets the guards on the way `dir` out of the road's room `room`, into a gate
local function watch(room, dir)
    local map = sm.id.map('old_trade_road')
    sm.exit.on('before_pass', { map = map, room = sm.id.room(room, map), dir = dir }, at_the_gate)
end

function M.ready()
    watch('north_road_60', 'north')
    for _, r in ipairs(roads_out.ROADS) do watch(r.id:format(1), r.into) end
end

return M
