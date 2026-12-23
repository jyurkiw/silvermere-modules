-- The counter-attack (design/raid.md, section 4): an hour after the city fell, if nobody has freed it, the royal
-- army marches from its camp to take it back. A group of eight and an officer every 10 minutes, to the bank first
-- and then wherever the city is still held, until it's free. It comes whether or not the message ever got through.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local people = sm.require('packs.old_trade_road.raid.city_monsters')
local city = sm.require('packs.old_trade_road.raid.city')
local TENT = sm.require('packs.old_trade_road.raid.message').TENT

local M = {}

M.AFTER = 120    -- long ticks the city has been taken: an hour
M.EVERY = 20     -- long ticks from one group to the next: 10 minutes
M.MOST = 3       -- groups out at once

local MAP = TENT.map
local function road(name) return { map = MAP, room = sm.id.room(name, MAP) } end

local route = { TENT, road('trade_road_28'), road('trade_road_17') }
table.move(city.ROUTE, 1, #city.ROUTE, #route + 1, route)

M.BAND = {
    pace = 15, route = route,
    arrive = 'The royal army marches in from %s, shields up!', leave = 'The royal army marches off to %s.',
}

local GROUP = { people.OFFICER }
for i = 2, 9 do GROUP[i] = people.VETERAN end

-- the sysop's #debug raid army: it marches on the next long tick, and no hour goes by first
function M.now(ev) ev.data.army_from = ev.stage_ticks + 1 end

-- every long tick of a taken city
function M.tick(ev)
    local since = ev.stage_ticks - (ev.data.army_from or M.AFTER)
    if since < 0 then return end
    -- those who have come to the bank go on to wherever else it's held
    city.hunt_down(ev, 'army', city.HOLD)
    if since % M.EVERY > 0 or #ev:bands('army') >= M.MOST then return end
    if not ev:band('army', GROUP) then return end
    if since == 0 then
        ev:say({ map = MAP }, 'A trumpet sounds, clear and long. It isn\'t a war-horn.', 'yellow')
    end
    ev:say(TENT, '"Shields up," says the captain. "We\'re taking it back."')
end

return M
