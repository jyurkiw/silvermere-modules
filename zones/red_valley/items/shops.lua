-- The valley's shops: the camp's store and its healer, and the smith in Redford's hayloft. All of them buy, as any shop does.
--
-- Returns { STORE, HEALER, SMITHY }, the shops' numbers for the rooms.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')

-- the stock shops these are made like: the city's temple and its armour shop, which adds 100% to a price
local TEMPLE, CITY_SHOP = 4, 6

local function shelves(numbers, stock, restock, by)
    local out = {}
    for i, n in ipairs(numbers) do out[i] = { item = n, stock = stock, restock = restock, by = by } end
    return out
end

local function shop(id, name, like, ...)
    local items = {}
    for _, list in ipairs{ ... } do table.move(list, 1, #list, #items + 1, items) end
    sm.define.shop{ id = id, name = name, like = like, items = items }
    return sm.id.shop(id)
end

return {
    -- torch, lantern, iron ration, waterskin, crowbar, rope and grapple, minor healing potion, cure poison potion; pickaxe
    STORE = shop('camp_store', 'Dolan\'s Counter', CITY_SHOP,
        shelves({ 175, 176, 282, 283, 570, 191, 223, 269 }, 20, 120, 5), shelves({ 936 }, 3, 240, 1)),
    HEALER = shop('camp_healer', 'Ansa Reed\'s Tent', TEMPLE),
    -- longsword, broadsword, battle axe, mace, warhammer, greatsword; chainmail hauberk and leggings, chain coif and gauntlets,
    -- chainmail boots, curved heater
    SMITHY = shop('redford_smithy', 'The Hayloft Forge', CITY_SHOP,
        shelves({ 64, 65, 71, 87, 91, 78 }, 3, 180, 1), shelves({ 14, 24, 34, 42, 50, 61 }, 2, 240, 1)),
}
