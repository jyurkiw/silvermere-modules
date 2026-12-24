-- The Relief's shop and its infirmary (design/items.md). There isn't a road, so what Jonas Breck has is what he brought, and mended, and what comes in from the field.

local sm = sm or require('tools.mock_sm.mock_sm')
sm.require('packs.winter_march.items.gear')
sm.require('packs.winter_march.items.things')

local TEMPLE, DEAR_SHOP = 4, 69   -- the stock shops these are made like

local items = { { item = sm.id.item('faggot'), stock = 12, restock = 60, by = 4, chance = 80 }, { item = sm.id.item('army_loaf'), stock = 6, restock = 120, by = 2, chance = 60 } }
for _, id in ipairs{ 'army_pike', 'horn_bow', 'lynx_boots', 'wolf_cloak' } do items[#items + 1] = { item = sm.id.item(id), stock = 1, restock = 480, by = 1, chance = 40 } end
-- iron ration, waterskin, torch, lantern, rope and grapple, crowbar, minor healing and cure poison potions
for _, n in ipairs{ 282, 283, 175, 176, 191, 570, 223, 269 } do items[#items + 1] = { item = n, stock = 10, restock = 180, by = 2, chance = 60 } end

sm.define.shop{ id = 'breck_shop', name = 'Breck, Boots and Sundries', like = DEAR_SHOP, items = items }
sm.define.shop{ id = 'avice_healer', name = 'The Infirmary', like = TEMPLE, items = {} }
