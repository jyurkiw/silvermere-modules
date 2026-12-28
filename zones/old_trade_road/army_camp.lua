-- The royal army's camp (design/army_camp.md): fourteen rooms straight north of the road's last bend, behind the
-- gate at room 28 (areas/army_camp.json). A place to talk, shop and train: only its own people are made in it. What
-- they sell is in army_services.lua.
--
-- Returns { OUTLAW, ready() }: ready is for once the rooms are defined. OUTLAW is for Fourways too, which has the same
-- rules (fourways/town.lua).

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')

local M = {}

M.OUTLAW = 40   -- evil points: from here the game's guards attack too

-- The sentries let everybody in but an outlaw. The army's own soldiers go in and out as they please.
local function past_the_sentries(_, who)
    if who and who.class ~= nil and who.evil >= M.OUTLAW then return 'Not with that face, you don\'t.' end
end

function M.ready()
    local map = sm.id.map('old_trade_road')
    sm.exit.on('before_pass', { map = map, room = sm.id.room('trade_road_28', map), dir = 'north' }, past_the_sentries)
end

return M
