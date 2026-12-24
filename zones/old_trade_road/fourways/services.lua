-- What the post does for a visitor besides the tower (design/trade_town.md, section 3): a counting house, a healer and
-- four shops of plain goods. All of it is the city's own kind, so LIST, BUY, SELL, DEPOSIT and WITHDRAW work as they
-- do there. The shops add twice what Silvermere's do, on account of the siege, all but the smithy: hers are the
-- city's prices. The inn has no beds to let.
--
-- The smithy's weapons are stocked as any shop's are. Her armour is made a piece at a time: a shelf starts empty,
-- holds one, and every four hours has one chance in ten of getting it (`start`, which also keeps what's on it over a
-- restart).
--
-- Returns { BANK, HEALER, STORE, SMITHY, CHANDLERY, TANNERY }, the shops' numbers for town.lua's rooms.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')

-- the stock shops these are made like: the city's bank and temple, and one that adds 200% to a price
local CITY_BANK, TEMPLE, DEAR_SHOP = 8, 4, 69
-- and the city's armour shop, which adds what its weapon shops do
local CITY_SHOP = 6

-- dagger, shortsword, rapier, sabre, longsword, broadsword, greatsword, battle axe, mace, warhammer
local BLADES = { 68, 67, 633, 514, 64, 65, 78, 71, 87, 91 }
-- chainmail tunic and leggings; light plate corselet and leggings; full plate corselet and leggings, visored
-- greathelm, plate gauntlets and boots
local ARMOUR = { 14, 24, 18, 27, 19, 28, 37, 44, 51 }

local function smithy()
    local items = {}
    for _, n in ipairs(BLADES) do
        items[#items + 1] = { item = n, stock = 5, restock = 180, by = 1, chance = 50 }
    end
    for _, n in ipairs(ARMOUR) do
        items[#items + 1] = { item = n, stock = 1, start = 0, restock = 240, by = 1, chance = 10 }
    end
    sm.define.shop{ id = 'fourways_smithy', name = 'Fourways Smithy', like = CITY_SHOP, items = items }
    return sm.id.shop('fourways_smithy')
end

local function shop(id, name, like, numbers, stock)
    local items = {}
    for i, n in ipairs(numbers or {}) do
        items[i] = { item = n, stock = stock, restock = 180, by = math.max(1, stock // 5), chance = 50 }
    end
    sm.define.shop{ id = id, name = name, like = like, items = items }
    return sm.id.shop(id)
end

return {
    BANK = shop('fourways_bank', 'Fourways Counting House', CITY_BANK),
    HEALER = shop('fourways_healer', 'Fourways Healer', TEMPLE),
    -- iron ration, waterskin, crowbar, torch
    STORE = shop('fourways_general_store', 'Fourways General Store', DEAR_SHOP, { 282, 283, 570, 175 }, 20),
    SMITHY = smithy(),
    -- rope and grapple, lantern, torch, skullcap, hard leather helm
    CHANDLERY = shop('fourways_chandlery', 'The Chandlery', DEAR_SHOP, { 191, 176, 175, 30, 33 }, 10),
    -- rigid leather tunic and pants, leather belt and gloves, hard leather gauntlets, hardened leather boots
    TANNERY = shop('fourways_tannery', 'The Tannery', DEAR_SHOP, { 12, 23, 281, 40, 41, 49 }, 5),
}
