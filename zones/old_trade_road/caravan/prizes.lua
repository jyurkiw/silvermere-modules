-- The one thing a caravan may have that no shop does (design/trade_town.md, section 5, "The prize"). Each is like a
-- limited item that a boss drops, with its numbers a few points lower, and a name of its own. They aren't limited:
-- they're rare because of what it takes to see one.
--
-- What the first one can do is a few points lower too, and what can't be lowered is left off. What's bad about the
-- first one stays as it was, except a curse: a merchant doesn't sell what can't be put down.
--
-- Returns { LIST = item numbers, price(item) }.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')

local M = { LIST = {} }

local price = {}

local function a(name, value) return { name = name, value = value } end

-- `platinum` is the merchant's price
local function prize(t)
    local id, cost = t.id, t.platinum
    t.id, t.platinum, t.limit = 'prize_' .. id, nil, 0
    t.cost, t.currency = cost, 'Platinum'
    sm.define.item(t)
    local n = sm.id.item(t.id)
    M.LIST[#M.LIST + 1], price[n] = n, cost
end

-- ---------------------------------------------------------------- weapons

-- after Dusk (the Darken Beast Lord)
prize {
    id = 'nightfall', like = 685, platinum = 2500, name = 'Nightfall',
    desc = {
        'A long spear with a head of dark glass. The air round it is',
        'a little dimmer than it should be, like the last of an',
        'evening, and there is one very small star in the blade. It',
        'moves when you do.',
    },
    mindmg = 26, maxdmg = 70, speed = 3550, accuracy = 13, ac = 17,
    abilities = { a('Magical', 4), a('UserLight', -25), a('AutoUse', 90) },
}

-- after the nightblack scythe (the death minion), on the stock rusty scythe
prize {
    id = 'ashen_scythe', like = 1440, platinum = 2000, name = 'ashen scythe',
    desc = {
        'It has been through a fire, haft and all, and it came out',
        'grey. The blade leaves a smear of ash on whatever touches',
        'it. Your hand aches a little where it holds the thing, and',
        'aches rather more when you let go.',
    },
    mindmg = 18, maxdmg = 76, speed = 3750, accuracy = 0, strreq = 100, weight = 300,
    abilities = { a('Magical', 4), a('AutoUse', 90), a('OneTimeCast', 985), a('Evil', 200), a('HealRate', -100),
        a('MinLevel', 60) },
}

-- after the Sword of Ozrinom (Ozrinom the Vampire Lord), on the stock longsword, as the next one is
prize {
    id = 'exiles_longsword', like = 64, platinum = 1800, name = 'exile\'s longsword',
    desc = {
        'A plain, beautiful longsword. There was a coat of arms on',
        'the pommel, and somebody has filed it off and then gone on',
        'filing. It is warm, as if it had just been put down, and it',
        'makes you feel cold.',
    },
    mindmg = 13, maxdmg = 37, speed = 2050, accuracy = 8, strreq = 95, weight = 90,
    abilities = { a('Magical', 4), a('AutoUse', 90), a('OneTimeCast', 894), a('Evil', 210), a('HealRate', -200),
        a('BackstabAv', 0), a('MinLevel', 60) },
}

-- after the hellblade (Devil Fiend Malivek)
prize {
    id = 'cinderblade', like = 64, platinum = 1700, name = 'cinderblade',
    desc = {
        'The edge of this sword glows like the last coal in a grate,',
        'and brightens when you breathe on it. It has burned through',
        'four scabbards. The merchant has kept a list.',
    },
    mindmg = 16, maxdmg = 37, speed = 2250, accuracy = 0, strreq = 90, weight = 125,
    abilities = { a('Magical', 4), a('AutoUse', 22), a('OneTimeCast', 408), a('Critical', 4), a('Evil', 250),
        a('HealRate', -25), a('BackstabAv', 0), a('MinLevel', 50) },
}

-- after the dragonfang ninjato (the Shadow Master)
prize {
    id = 'wyrmtooth_blade', like = 1495, platinum = 1400, name = 'wyrmtooth blade',
    desc = {
        'A short, slightly curved blade cut from one long tooth. The',
        'grain runs through it in four colours. The root was left on',
        'for a hilt, and somebody has bound it in black cord.',
    },
    mindmg = 11, maxdmg = 32, speed = 2050, accuracy = 8,
    abilities = { a('Magical', 4), a('AutoUse', 22), a('BackstabAv', 12), a('BackstabMax', 21), a('Critical', 4) },
}

-- after the mithril executioner's axe (the Bloody Executioner)
prize {
    id = 'headsmans_axe', like = 1484, platinum = 1500, name = 'headsman\'s axe',
    desc = {
        'A huge axe with one straight edge, and no point on it',
        'anywhere, because it was never meant for a fight. Rows of',
        'small, neat notches run down the haft on both sides.',
    },
    mindmg = 17, maxdmg = 68, speed = 4050, accuracy = 0,
    abilities = { a('Quality', 8), a('AutoUse', 22), a('HitMagical', 1) },
}

-- after the brimstone hammer (the Dreadlord of Blood)
prize {
    id = 'emberfall_hammer', like = 1455, platinum = 1500, name = 'emberfall hammer',
    desc = {
        'A lump of black rock on an iron handle. It smells of struck',
        'matches. Sparks fall off it when it is swung, and they go',
        'on falling for a while after it has stopped.',
    },
    mindmg = 12, maxdmg = 40, speed = 2550, accuracy = 8,
    abilities = { a('Magical', 4), a('Quality', 3), a('AutoUse', 22) },
}

-- ---------------------------------------------------------------- armour

-- after the stormmetal corselet (the storm giant commander)
prize {
    id = 'thunderhead_corselet', like = 1835, platinum = 2200, name = 'thunderhead corselet',
    desc = {
        'Great plates of a blue-black metal, cut down from something',
        'a good deal larger. They mutter against each other when you',
        'move. The hair on your arms stands up.',
    },
    ac = 365, dr = 152,
    abilities = { a('ResistLightning', 26) },
}

-- after the shadowy corselet (Lord Feyr)
prize {
    id = 'duskmail_corselet', like = 1808, platinum = 1800, name = 'duskmail corselet',
    desc = {
        'A corselet of plate so black that it has no edges, only a',
        'shape. There was something painted on the breast, in white,',
        'and it has been scrubbed at.',
    },
    ac = 325, dr = 142,
}

-- after the star helm (the Dreadlord of Blood)
prize {
    id = 'stargazers_helm', like = 1526, platinum = 1200, name = 'stargazer\'s helm',
    desc = {
        'A closed helm of pale steel. A sheet of it covers the whole',
        'face, without a slit or a hole. From the inside you can see',
        'perfectly well, and it is always a clear night.',
    },
    ac = 113, dr = 46,
    abilities = { a('Perception', 17), a('Damage', 0) },
}

-- after the scarlet doublet (Ozrinom the Vampire Lord)
prize {
    id = 'claret_doublet', like = 1458, platinum = 2400, name = 'claret doublet',
    desc = {
        'A gentleman\'s doublet the colour of good wine, and a great',
        'deal heavier than it looks. It is made of links, each one',
        'no bigger than a grain of sand. It fits. It would fit',
        'anybody.',
    },
    ac = 275, dr = 42,
    abilities = { a('AlterHp', 90), a('ManaRate', 17), a('Damage', 2) },
}

-- after the black dragon robes (the Shadow Master)
prize {
    id = 'ravensilk_robes', like = 1676, platinum = 1000, name = 'ravensilk robes',
    desc = {
        'Black silk robes, with a sheen of blue and green in the',
        'folds. They make no noise at all, even when you shake them.',
        'A single feather is stitched inside the collar.',
    },
    ac = 140,
    abilities = { a('Dodge', 13), a('Stealth', 13), a('BackstabMin', 21), a('Damage', 1) },
}

function M.price(item) return price[item] end

return M
