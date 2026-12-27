-- What the royal army's camp does for a visitor (design/army_camp.md, sections 2 and 4): the quartermaster's shop,
-- the smith's, the surgeon's care and the master-at-arms' training. All of it is the city's own kind, so BUY, SELL,
-- LIST and TRAIN work as they do there; the camp only saves the walk.
--
-- The two shops go by the camp's supplies (supplies.lua). At 0 and 1 the quartermaster keeps back all but food and
-- light, and the forge is cold. At 4 and 5 the smith sells her best. The surgeon and the yard never depend on them.
--
-- Returns { STORE, SMITHY, INFIRMARY, YARD }, the shops' numbers for army_camp.lua's rooms, and ready() for once
-- those are defined.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local supplies = sm.require('packs.old_trade_road.supplies')

local M = {}

M.SHORT, M.PLENTY = 1, 4   -- supplies at this or below, and at this or above

-- what they sell is in shops/camp/, and who may train in trainers/army_camp_yard.json
M.STORE = sm.id.shop('army_camp_store')
M.SMITHY = sm.id.shop('army_camp_forge')
M.INFIRMARY = sm.id.shop('army_camp_surgery')
M.YARD = sm.id.trainer('army_camp_yard')

-- ---------------------------------------------------------------- what's kept back

-- what the quartermaster always sells: torch, lantern, iron ration, waterskin
M.PLAIN = { 175, 176, 282, 283 }
-- what the smith sells only with plenty: full plate, both halves; a fine chainmail hauberk
M.FINEST = { 19, 28, 846 }

local plain, finest = {}, {}
for _, n in ipairs(M.PLAIN) do plain[n] = true end
for _, n in ipairs(M.FINEST) do finest[n] = true end

local COLD = '"Look at it," says the smith. The forge is cold, and there\'s nothing on the wall but hooks. "No IRON. '
    .. 'When a wagon gets through."'

sm.on('can_buy', function(_, item, number)
    if number == M.STORE then
        if not plain[item] and supplies.level() <= M.SHORT then
            return '"That\'s for the bridge," says the quartermaster. "Ask me again when a wagon\'s been."'
        end
    elseif number == M.SMITHY then
        if supplies.level() <= M.SHORT then return COLD end
        if finest[item] and supplies.level() < M.PLENTY then
            return '"I could make you that," says the smith, "if I\'d the IRON."'
        end
    end
end)

local SMITHY_MAP, SMITHY_ROOM

-- a shop with nothing to sell lists nothing at all, so a cold forge has a line of its own
sm.command {
    word = 'list', min = 1,
    allow = function(p) return p.map == SMITHY_MAP and p.room == SMITHY_ROOM end,
    run = function(p, words)
        if #words > 0 or supplies.level() > M.SHORT then return false end
        p:tell(COLD)
    end,
}

function M.ready()
    SMITHY_MAP = sm.id.map('old_trade_road')
    SMITHY_ROOM = sm.id.room('army_camp_smithy', SMITHY_MAP)
end

return M
