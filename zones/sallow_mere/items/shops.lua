-- What the mere sells: the landing's salvage and healing, the Stilts' boatyard, and the High Shop, on a roof. All but the healers are made
-- like Fourways' dear shops, three times the price.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local gear = sm.require('packs.sallow_mere.items.gear')

-- the stock shops these are made like: the city's temple, and one that adds 200% to a price
local TEMPLE, DEAR_SHOP = 4, 69

local function shop(id, name, like, stock)
    local items = {}
    for i, s in ipairs(stock) do
        items[i] = { item = s[1], stock = s[2], restock = 180, by = math.max(1, s[2] // 5), chance = 50 }
    end
    sm.define.shop{ id = id, name = name, like = like, items = items }
    return sm.id.shop(id)
end

return {
    HEALER = shop('leech_house', 'Hester Rudd', TEMPLE, {}),
    -- iron ration, waterskin, torch, lantern, rope and grapple, minor healing potion, cure poison potion
    SALVAGE = shop('the_salvage', 'The Salvage', DEAR_SHOP,
        { { 282, 20 }, { 283, 10 }, { 175, 20 }, { 176, 5 }, { 191, 5 }, { 223, 10 }, { 269, 10 }, { gear.OILED_HOOD, 2 }, { gear.OILED_ROBE, 2 },
          { gear.HEDGING_AXE, 2 }, { gear.WITHY_STAFF, 2 } }),
    BOATYARD = shop('the_boatyard', 'Withy\'s Yard', DEAR_SHOP, { { gear.EEL_GLAIVE, 2 }, { gear.GUTTING_KNIFE, 2 }, { gear.STILT_MALLET, 2 },
        { gear.EELSKIN_JACK, 2 }, { gear.EELSKIN_BOOTS, 2 }, { gear.WASHED_HAUBERK, 2 }, { gear.PUNT_BOARD, 2 } }),
    HIGH_SHOP = shop('the_high_shop', 'The High Shop', DEAR_SHOP, { { gear.STEEPLE_BLADE, 2 }, { gear.RIDGE_MACE, 2 }, { gear.TWO_HAND_OAR, 2 },
        { gear.GUTTER_MAIL, 2 }, { gear.GUTTER_COIF, 2 }, { gear.ATTIC_GOWN, 2 }, { gear.ATTIC_HOSE, 2 }, { gear.ATTIC_GLOVES, 2 }, { 223, 10 },
        { 269, 10 } }),
}
