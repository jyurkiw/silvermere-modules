-- The city's shops (design/items.md): its own gear in the Market, the Crafts, the Warrens and the Scholars', and the
-- game's own goods beside it. They're made like the stock game's shops, so LIST, BUY, SELL, DEPOSIT and WITHDRAW work
-- as they do there. The gear adds twice its price: the city has no road for more iron to come by.

local sm = sm or require('tools.mock_sm.mock_sm')
sm.require('packs.royal_city.items.gear')

-- the stock shops these are made like
local CITY_BANK, TEMPLE, CITY_SHOP, DEAR_SHOP, GENERAL_STORE = 8, 4, 6, 69, 3

local function shop(id, name, like, own, stock)
    local items = {}
    for _, id_ in ipairs(own or {}) do
        items[#items + 1] = { item = sm.id.item(id_), stock = 2, restock = 240, by = 1, chance = 50 }
    end
    for _, n in ipairs(stock or {}) do items[#items + 1] = { item = n, stock = 10, restock = 180, by = 2, chance = 60 } end
    sm.define.shop{ id = id, name = name, like = like, items = items }
end

-- iron ration, waterskin, torch, lantern, rope and grapple, crowbar
local PLAIN = { 282, 283, 175, 176, 191, 570 }

shop('gate_healer', 'Tuttle\'s Chair', TEMPLE)
shop('pawnshop', 'Ezra Coin\'s', DEAR_SHOP, nil, { 175, 176, 191 })
shop('highcrown_bank', 'The King\'s Counters', CITY_BANK)
shop('cutler', 'Harl the Cutler', DEAR_SHOP, { 'highcrown_longsword', 'cutlers_poignard', 'royal_greatsword' })
shop('armourer', 'Vane and Daughter, Armourers', DEAR_SHOP, { 'watch_hauberk', 'watch_chausses', 'watch_coif', 'city_shield' })
-- minor healing and cure poison potions
shop('apothecary', 'The Apothecary', DEAR_SHOP, nil, { 223, 269 })
shop('mercer', 'The Mercer\'s', DEAR_SHOP, { 'scholars_hose', 'scholars_slippers', 'scholars_gloves' })
shop('cookshop', 'The Cookshop', DEAR_SHOP, nil, { 282, 283 })
shop('chandlery', 'Quayside Chandlery', DEAR_SHOP, { 'watch_longbow' }, PLAIN)
shop('white_forge', 'The White Forge', DEAR_SHOP, { 'court_plate', 'court_greaves', 'court_helm', 'court_gauntlets', 'court_sabatons' })
shop('hammer_shop', 'The Hammer Shop', DEAR_SHOP, { 'ward_hammer' }, { 570 })
shop('fence', 'Under the Stair', DEAR_SHOP, { 'quiet_jack', 'quiet_breeches' }, { 191, 570 })
shop('soup_kitchen', 'The Soup Kitchen', TEMPLE)
shop('hospice', 'The Hospice', TEMPLE)
shop('academy_store', 'The Academy Store', DEAR_SHOP, { 'scholars_staff', 'scholars_gown' })
-- scrolls of godheal, god's wrath and great healing rain; lightning bolt, shockshield, burning aura, acid jet
shop('scroll_shop', 'Used Scrolls', DEAR_SHOP, nil, { 197, 198, 199, 127, 298, 304, 305 })
shop('palace_buttery', 'The Buttery', GENERAL_STORE, nil, PLAIN)

--- Any class, from 26 to 50 (design/realm/README.md, "Training to 50").
sm.define.trainer{ id = 'royal_academy', name = 'The Royal Academy', minlevel = 26, maxlevel = 50, markup = 6000 }
