-- Aldous Pell's tower, the four floors over his hall (design/trade_town.md, section 3): three shops that fill the
-- Blue Tower's gaps and, at the top, a trainer for any class from level 15 to 30.
--
-- Returns { add(road) }, which adds the four rooms to the road's graph, after the post's.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local rb = sm.require('packs.commons.commons').at_least(2).rooms
local weapons = sm.require('packs.old_trade_road.fourways.weapons')
local armour = sm.require('packs.old_trade_road.fourways.armour')

-- one of the Blue Tower's shops, which these are made like: it adds 275% to a price
local BLUE_TOWER = 167

local function shop(id, name, ...)
    local items = {}
    for _, list in ipairs{ ... } do
        for _, n in ipairs(list) do
            items[#items + 1] = { item = n, stock = 5, restock = 180, by = 1, chance = 50 }
        end
    end
    sm.define.shop{ id = id, name = name, like = BLUE_TOWER, items = items }
    return sm.id.shop(id)
end

local LIGHT = shop('fourways_tower_light', 'Pell\'s Light Blades', weapons.LIGHT)
local HEAVY = shop('fourways_tower_heavy', 'Pell\'s Heavy Arms', weapons.HEAVY)
local BOWS = shop('fourways_tower_bows', 'Pell\'s Bows and Armour', weapons.BOWS, armour)
local TRAINER = sm.define.trainer{ id = 'fourways_tower_trainer', name = 'Aldous Pell\'s Study',
    minlevel = 15, maxlevel = 30, markup = 5000 }

local M = {}

function M.add(road)
    local below = 'fourways_tower_hall'
    local function floor(id, name, desc, more)
        more.id, more.name, more.desc = 'fourways_tower_' .. id, name, desc
        rb.side_room(road, below, rb.U, more)
        below = more.id
    end
    floor('second', 'Pell\'s Tower, Second Floor',
        [[Blades hang in rings round the wall, the small ones low and the long ones high. Each has a paper tag. Every
          tag has "as recommended by" on it, and a gap. The stair goes up and down.]],
        { room_type = 'Shop', shopnum = LIGHT })
    floor('third', 'Pell\'s Tower, Third Floor',
        [[The heavy things are up here, which can't have been anybody's first choice. The floorboards sag in the
          middle, under an anvil that holds nothing up. The stair goes up and down.]],
        { room_type = 'Shop', shopnum = HEAVY })
    floor('fourth', 'Pell\'s Tower, Fourth Floor',
        [[Bows lean in an umbrella stand. A suit of green scales hangs from a hat rack, facing the window, where it
          can see the siege. The stair goes up and down.]],
        { room_type = 'Shop', shopnum = BOWS })
    floor('top', 'The Top of the Tower',
        [[There's a chalk circle, a desk, and a chair for the pupil that's much lower than the other one. Scorch
          marks go right up into the rafters. The stair goes down.]],
        { trainer = TRAINER })
end

return M
