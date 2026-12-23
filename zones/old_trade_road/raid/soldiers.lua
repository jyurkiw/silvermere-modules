-- The camp's soldiers in the raid (design/raid.md, section 5): once the captain has the sheriff's message, eight
-- march from her tent to the north end of the bridge, and are made up to eight again every 5 minutes. They fight
-- there until they die. None of them heals by himself, but players can heal them.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local people = sm.require('packs.old_trade_road.raid.city_monsters')
local TENT = sm.require('packs.old_trade_road.raid.message').TENT

local M = {}

M.MOST = 8       -- of them alive at once
M.EVERY = 10     -- long ticks from one lot to the next: 5 minutes

local MAP = TENT.map
local function road(name) return { map = MAP, room = sm.id.room(name, MAP) } end

M.BAND = {
    pace = 15,
    route = { TENT, road('trade_road_28'), road('western_bridge_north') },
    arrive = 'Soldiers of the royal army march in from %s.', leave = 'The soldiers march off to %s.',
}

-- every long tick, while the raiders are coming. ev.data.asked is when the message got there (message.lua)
function M.tick(ev)
    if not ev.data.asked or ev.ticks < (ev.data.soldiers or ev.data.asked) then return end
    ev.data.soldiers = ev.ticks + M.EVERY
    local have = 0
    for _, band in ipairs(ev:bands('soldiers')) do have = have + #band:monsters() end
    local kinds = {}
    for i = 1, M.MOST - have do kinds[i] = people.SOLDIER end
    if #kinds == 0 then return end
    ev:band('soldiers', kinds)
    ev:say(TENT, 'Boots go by outside, heading for the gate.')
end

return M
