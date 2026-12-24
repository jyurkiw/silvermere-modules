-- What the burners' camp sells: the tally hut's plain goods, Mother Pym's healing, and Jem Adze's tools. The hut and the tools are
-- made like Fourways' dear shops (three times the price); Jem's are the best a stranger will find for a level or two.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local gear = sm.require('packs.west_wood.items.gear')

-- the stock shops these are made like: the city's temple, one that adds 200% to a price, and the city's armour shop
local TEMPLE, DEAR_SHOP, CITY_SHOP = 4, 69, 6

local function shop(id, name, like, stock)
    local items = {}
    for i, s in ipairs(stock) do
        items[i] = { item = s[1], stock = s[2], restock = 180, by = math.max(1, s[2] // 5), chance = 50 }
    end
    sm.define.shop{ id = id, name = name, like = like, items = items }
    return sm.id.shop(id)
end

return {
    HEALER = shop('camp_healer', 'Mother Pym', TEMPLE, {}),
    -- iron ration, waterskin, torch, lantern, rope and grapple, minor healing potion, cure poison potion
    TALLY = shop('tally_hut', 'The Tally Hut', DEAR_SHOP,
        { { 282, 20 }, { 283, 10 }, { 175, 20 }, { 176, 5 }, { 191, 5 }, { 223, 10 }, { 269, 10 }, { gear.SMOCK, 2 }, { gear.BURNERS_HOOD, 2 } }),
    TOOLS = shop('camp_tools', 'Adze\'s Tools', CITY_SHOP, { { gear.BURNERS_AXE, 2 }, { gear.SLASHING_HOOK, 2 }, { gear.STAKE_MALLET, 2 },
        { gear.SPAR_KNIFE, 2 }, { gear.ASH_POLE, 2 }, { gear.BURNERS_JERKIN, 2 } }),
}
