-- The shops: Gully's stores and Corm's needle on the shelf, and on the far side Wenna, and Jess Stote's cart. They're made like the stock
-- game's, so LIST, BUY and SELL work as they do there.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
sm.require('packs.high_fells.items.gear')
sm.require('packs.high_fells.items.things')

local TEMPLE, CITY_SHOP, DEAR_SHOP = 4, 6, 69

local function shop(id, name, like, own, stock)
    local items = {}
    for _, id_ in ipairs(own or {}) do items[#items + 1] = { item = sm.id.item(id_), stock = 2, restock = 240, by = 1, chance = 50 } end
    for _, n in ipairs(stock or {}) do items[#items + 1] = { item = n, stock = 10, restock = 180, by = 2, chance = 60 } end
    sm.define.shop{ id = id, name = name, like = like, items = items }
end

-- iron ration, waterskin, torch, lantern, rope and grapple, crowbar, minor healing and cure poison potions
shop('shelf_stores', 'Gully\'s Stores', CITY_SHOP, nil, { 282, 283, 175, 176, 191, 570, 223, 269 })
shop('corms_barrel', 'Corm Haddow\'s Barrel', TEMPLE)
shop('wennas_porch', 'Sister Wenna\'s Porch', TEMPLE)
shop('stotes_cart', 'Jess Stote\'s Cart', DEAR_SHOP, { 'fell_hammer', 'fell_axe', 'fell_dirk', 'fell_hauberk', 'fell_leggings', 'fell_coif', 'drover_jack', 'drover_boots' },
    { 282, 283, 175, 176, 223 })
