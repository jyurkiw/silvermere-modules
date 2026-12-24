-- What only the wood's events bring (events/*.lua): the thing that turns the rides, and what comes for the hearths. The wolf moon's are with
-- the other wolves.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local make = sm.require('packs.west_wood.monsters.make')
local gear = sm.require('packs.west_wood.items.gear')
local things = sm.require('packs.west_wood.items.things')
local kind, blow = make.kind, make.blow

local M = {}

M.WAYWARDEN = kind{
    id = 'waywarden', name = 'the Waywarden', gender = 'he', charmlvl = 999, charmres = 100, maxalive = 1,
    desc = [[Something like a man made of signposts, twelve feet high, walking down the ride with a hedge under each arm. He sets one
        down across a gap, stands back, and moves it a foot to the left.]],
    pays = 9000, maxhp = 700, ac = 46, dr = 5, magicres = 52, followpct = 0,
    attacks = { blow('post', 'swings a post into', 'swings a post at', 92, 16, 40) },
    items = { { item = gear.KERN_BOOTS, pct = 30 }, { item = gear.THORN_BRACERS, pct = 30 }, { item = things.HAWTHORN_SPRAY, pct = 100 } },
    cash = { gold = 40 },
    death = 'The Waywarden falls down in all seven directions.',
}

M.CREEPER = kind{
    id = 'night_bramble', name = 'night bramble',
    desc = [[It comes over the ground like something poured. There's a wet leaf at the end of every stem, and it's holding each of them out
        towards the fire.]],
    pays = 750, maxhp = 140, ac = 36, dr = 2, magicres = 48, followpct = 0,
    attacks = { blow('stems', 'whips', 'whips at', 82, 9, 25) },
    death = 'The night bramble catches, and goes up like paper.',
}

M.GREEN_MAN = kind{
    id = 'green_beadle', name = 'the Green Beadle', gender = 'he', charmlvl = 999, charmres = 100, maxalive = 1,
    desc = [[A hedge, walking, clipped to the shape of a stout man in a hat, as somebody in a manor garden once clipped it for a joke. He's
        carrying a bucket.]],
    pays = 7000, maxhp = 620, ac = 46, dr = 5, magicres = 52, followpct = 0,
    attacks = { blow('bucket', 'brings the bucket down on', 'swings the bucket at', 90, 14, 36) },
    items = { { item = gear.BURNERS_JERKIN, pct = 25 }, { item = gear.KERN_HOOD, pct = 25 } },
    cash = { gold = 30 },
    death = 'The Green Beadle tips over, and he\'s a hedge, and there\'s the bucket.',
}

return M
