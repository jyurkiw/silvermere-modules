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

-- the city's own shops, which these are made like: how each deals and what it adds to a price
local GENERAL_STORE, TEMPLE, ARMOUR_SHOP = 3, 4, 6

-- Shelves of { item = n, stock, restock, by, chance }: at most `stock`, and every `restock` minutes `chance` percent
-- for `by` more. The items are the game's own, by number.
local function shelves(numbers, how)
    local out = {}
    for i, n in ipairs(numbers) do
        out[i] = { item = n, stock = how.stock, restock = how.restock, by = how.by, chance = how.chance }
    end
    return out
end

M.PLAIN = { 175, 176, 282, 283 }              -- torch, lantern, iron ration, waterskin
M.GOODS = { 191, 570, 68, 64, 71, 87, 85, 100 }  -- rope and grapple, crowbar, dagger, longsword, battle axe, mace,
                                              -- long-spear, quarterstaff
M.ARMOUR = { 14, 24, 15, 25 }                 -- chainmail and scalemail, tunics and leggings
M.PLATE = { 37, 44, 51, 18, 27 }              -- visored greathelm, plate gauntlets and boots; light plate, both halves
M.FINEST = { 19, 28, 846 }                    -- full plate, both halves; a fine chainmail hauberk

local function shop(id, name, like, ...)
    local items = {}
    for _, list in ipairs{ ... } do table.move(list, 1, #list, #items + 1, items) end
    sm.define.shop{ id = id, name = name, like = like, items = items }
    return sm.id.shop(id)
end

M.STORE = shop('army_camp_store', 'Army Quartermaster', GENERAL_STORE,
    shelves(M.PLAIN, { stock = 60, restock = 120, by = 10 }), shelves(M.GOODS, { stock = 10, restock = 120, by = 2 }))
M.SMITHY = shop('army_camp_forge', 'Army Smithy', ARMOUR_SHOP,
    shelves(M.ARMOUR, { stock = 10, restock = 180, by = 1, chance = 35 }),
    shelves(M.PLATE, { stock = 3, restock = 240, by = 1, chance = 10 }),
    shelves(M.FINEST, { stock = 1, restock = 720, by = 1, chance = 20 }))
M.INFIRMARY = shop('army_camp_surgery', 'Army Infirmary', TEMPLE)

-- Every class, from 12 to 20, for what the game's own trainer of those levels asks. Level 11 is each class's own
-- to earn.
M.YARD = sm.define.trainer{ id = 'army_camp_yard', name = 'Army Training Yard',
    minlevel = 12, maxlevel = 20, markup = 2500 }

-- ---------------------------------------------------------------- what's kept back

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
