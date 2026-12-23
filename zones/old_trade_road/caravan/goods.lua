-- What a caravan's merchants bring to sell (design/trade_town.md, section 5): the three shelves, what each thing on
-- them costs, and the draw.
--
-- Every one is the game's own, not limited, and sold by a shop or dropped by a monster somewhere. No quest gives or
-- asks for any of them, no key door wants one, none is cursed, and none is gone after the nightly cleanup. The prices
-- are this pack's, by level and strength: the game's own are no guide.
--
-- Returns { SHELVES, EACH, price(item), is_good(item), draw(merchants) }.

local M = {}

M.EACH = 5   -- things a merchant brings

-- price in platinum, and what it's for: w a weapon, a armour, c something a caster would want
M.SHELVES = {
    { name = 'good', pct = 60, goods = {   -- levels 15 to 25
        [47] = { 14, 'a' },      -- ironwood shield
        [169] = { 10, 'ac' },    -- silver bracers
        [205] = { 28, 'w' },     -- moonblade
        [443] = { 8, 'a' },      -- black plate leggings
        [453] = { 18, 'w' },     -- warpblade
        [462] = { 12, 'w' },     -- heavy black rod
        [559] = { 5, 'w' },      -- poisoned shuriken
        [596] = { 8, 'w' },      -- two-headed morningstar
        [610] = { 9, 'w' },      -- silvery longbow
        [686] = { 14, 'w' },     -- ebony kris
        [711] = { 6, 'w' },      -- wavy-bladed dagger
        [712] = { 6, 'wc' },     -- shillelagh
        [722] = { 12, 'w' },     -- unicorn horn
        [727] = { 18, 'a' },     -- witchwood breastplate
        [728] = { 28, 'a' },     -- silverwood plate corselet
        [743] = { 20, 'a' },     -- spiked plate corselet
        [752] = { 16, 'ac' },    -- black silk robes
        [753] = { 8, 'ac' },     -- black silk pants
        [754] = { 7, 'ac' },     -- black silk slippers
        [755] = { 7, 'ac' },     -- black silk gloves
        [926] = { 6, 'w' },      -- fine throwing knife
        [932] = { 16, 'w' },     -- spectral sword
        [1169] = { 10, 'w' },    -- two-headed pike
        [1196] = { 20, 'a' },    -- chameleon leggings
        [1222] = { 14, 'a' },    -- thief's pouch
        [1228] = { 24, 'ac' },   -- dark hood
        [1229] = { 26, 'w' },    -- runed longbow
        [1251] = { 12, 'a' },    -- kote
        [1255] = { 16, 'w' },    -- twin shortswords
        [1257] = { 11, 'w' },    -- bloodstained broadsword
        [1293] = { 15, 'w' },    -- heavy spear
        [1327] = { 14, 'w' },    -- blackened dirk
        [1328] = { 15, 'w' },    -- sai
        [1329] = { 6, 'a' },     -- blackened wrist guard
        [1361] = { 18, 'w' },    -- platinum greatsword
        [1364] = { 22, 'a' },    -- midnight sash
        [1440] = { 22, 'w' },    -- rusty scythe
        [1467] = { 7, 'w' },     -- throwing hammers
        [1710] = { 7, 'w' },     -- serrated dwarven axe
        [1838] = { 15, 'a' },    -- demonhide sandals
        [1841] = { 6, 'a' },     -- black plate boots
        [1842] = { 7, 'a' },     -- black plate gauntlets
        [1852] = { 10, 'a' },    -- wyvernhide gauntlets
        [1853] = { 10, 'a' },    -- wyvernhide boots
        [1854] = { 28, 'w' },    -- adamantite ninjato
        [1856] = { 15, 'a' },    -- adamantite ring
        [1875] = { 11, 'a' },    -- wyvernhide helm
        [1883] = { 12, 'a' },    -- ogre-skin baldric
        [1970] = { 9, 'ac' },    -- silver gloves
        [1997] = { 14, 'ac' },   -- runed wrist guard
        [1999] = { 8, 'ac' },    -- red paisley bandanna
        [2002] = { 20, 'ac' },   -- mirrored choli
        [2003] = { 10, 'ac' },   -- blue pantaloons
        [2008] = { 8, 'ac' },    -- black silk skirt
    } },
    { name = 'better', pct = 33, goods = {   -- levels 30 to 40
        [830] = { 120, 'ac' },   -- silversilk trousers
        [925] = { 50, 'a' },     -- swamp boots
        [1195] = { 70, 'a' },    -- black leather leggings
        [1202] = { 150, 'w' },   -- bloodstained chakram
        [1206] = { 140, 'ac' },  -- fur-lined pouch
        [1221] = { 90, 'a' },    -- shadow bracelet
        [1223] = { 70, 'a' },    -- witchwood bracelet
        [1224] = { 80, 'a' },    -- mithril bracelets
        [1252] = { 80, 'w' },    -- manriki-gusari
        [1254] = { 80, 'w' },    -- tonfa
        [1443] = { 80, 'w' },    -- withered walking stick
        [1640] = { 200, 'ac' },  -- crimson blood robes
        [1813] = { 110, 'a' },   -- crowned spider skull
        [1814] = { 90, 'a' },    -- horned spider skull
        [1836] = { 100, 'ac' },  -- silversilk gloves
        [1837] = { 100, 'ac' },  -- silversilk slippers
        [1843] = { 120, 'a' },   -- black dragon tabi
        [1844] = { 80, 'a' },    -- mithril plate gauntlets
        [1857] = { 90, 'a' },    -- adamantite chainmail leggings
        [1858] = { 70, 'a' },    -- adamantite chain gauntlets
        [1859] = { 75, 'a' },    -- adamantite chainmail coif
        [1860] = { 130, 'a' },   -- adamantite scalemail tunic
        [1861] = { 95, 'a' },    -- adamantite scalemail leggings
        [1862] = { 80, 'a' },    -- adamantite scale gauntlets
        [1863] = { 80, 'a' },    -- adamantite enforced boots
        [1961] = { 130, 'a' },   -- black dragon hood
        [1996] = { 60, 'a' },    -- adamantite wrist guard
        [1998] = { 75, 'a' },    -- mithril chainmail boots
        [2001] = { 70, 'a' },    -- brass zills
        [2007] = { 110, 'ac' },  -- astral skirt
        [2009] = { 70, 'ac' },   -- prismatic skirt
        [2033] = { 200, 'ac' },  -- ruby hairpin
    } },
    { name = 'best', pct = 7, goods = {   -- level 45 and up
        [1654] = { 400, 'w' },   -- ethereal sabre
        [1679] = { 350, 'a' },   -- platinum plate gauntlets
        [1820] = { 400, 'ac' },  -- lunar chainmail hauberk
        [1821] = { 280, 'ac' },  -- lunar chainmail leggings
        [1822] = { 260, 'ac' },  -- lunar chainmail coif
        [1823] = { 220, 'a' },   -- lunar chain gauntlets
        [1881] = { 220, 'ac' },  -- lunar chainmail boots
        [1959] = { 200, 'a' },   -- dusty tricorne
    } },
}

local GOOD = M.SHELVES[1].goods

local price = {}
for _, shelf in ipairs(M.SHELVES) do
    -- in order, for the draw: pairs has none
    shelf.list = {}
    for n, what in pairs(shelf.goods) do
        price[n] = what[1]
        shelf.list[#shelf.list + 1] = n
    end
    table.sort(shelf.list)
end

function M.price(item) return price[item] end
function M.is_good(item) return GOOD[item] ~= nil end

local function pick_shelf()
    local roll = math.random(100)
    for _, shelf in ipairs(M.SHELVES) do
        roll = roll - shelf.pct
        if roll <= 0 then return shelf end
    end
end

-- One more thing for a wagon that has `aboard`, of the kind asked for, or of any. Every shelf has more of each kind
-- than a wagon can hold, but for the weapons on the Best: it's the Good shelf then.
local function one_more(aboard, kind)
    for _, shelf in ipairs { pick_shelf(), M.SHELVES[1] } do
        local left = {}
        for _, n in ipairs(shelf.list) do
            if not aboard[n] and (not kind or shelf.goods[n][2]:find(kind, 1, true)) then left[#left + 1] = n end
        end
        if #left > 0 then return left[math.random(#left)] end
    end
end

-- What a wagon with so many merchants has on board, one of each: a list of item numbers, the first merchant's first.
-- Those always have a weapon, a piece of armour and something for a caster among them.
function M.draw(merchants)
    local out, aboard = {}, {}
    for i = 1, merchants * M.EACH do
        local n = one_more(aboard, ({ 'w', 'a', 'c' })[i])
        out[i], aboard[n] = n, true
    end
    return out
end

return M
