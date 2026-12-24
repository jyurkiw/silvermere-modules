-- The hollows, for 17 to 19: what spins, what it has caught, and what comes to the lights.
--
-- genindex 2200 hollow spinner, 2201 silk-bound man, 2202 corpse moth.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local make = sm.require('packs.west_wood.monsters.make')
local spells = sm.require('packs.west_wood.spells')
local gear = sm.require('packs.west_wood.items.gear')
local things = sm.require('packs.west_wood.items.things')
local kind, blow = make.kind, make.blow

local M = {}

M.SPINNER = kind{
    id = 'hollow_spinner', name = 'hollow spinner', genindex = 2200,
    desc = [[A grey spider with a body like a bolster and legs that take their time. It has a thread out behind it, and
        keeps one foot on it, as you'd keep a hand on a purse.]],
    pays = 1250, maxhp = 200, ac = 46, dr = 2, magicres = 52,
    attacks = {
        { name = 'bite', verb = 'bites', miss_verb = 'strikes at', pct = 85, accuracy = 96, min = 22, max = 56, energy = 1000 },
        { name = 'fang', verb = 'sinks its fangs into', miss_verb = 'strikes at', pct = 15, accuracy = 96, min = 22, max = 56,
          energy = 1000, hitspell = spells.SPINNER_VENOM },
    },
    items = { { item = things.GREY_THREAD, pct = 35 }, { item = gear.SILK_GLOVES, pct = 4 } },
    death = 'The hollow spinner folds up its legs, neatly, one after another.',
    names = { before = { 'fat', 'pale', 'slow' }, keep = true },
}

M.SILK_BOUND = kind{
    id = 'silk_bound', name = 'silk-bound man', genindex = 2201, undead = true,
    desc = [[Somebody has been wound from head to foot in grey silk, a long time ago, and emptied. It's walking. There's a
        thread from the back of its neck, and it goes up into the trees.]],
    pays = 1450, maxhp = 260, ac = 40, dr = 4, magicres = 50, followpct = 10,
    attacks = { blow('arms', 'clubs', 'swings both arms at', 86, 28, 68, 1) },
    items = { { item = things.GREY_THREAD, pct = 35 }, { item = gear.SILK_SASH, pct = 4 }, { item = things.ARMY_TOKEN, pct = 12 } },
    cash = { silver = 60, gold = 8 },
    death = 'The thread goes slack. What was in the silk wouldn\'t fill a hat.',
    names = { before = { 'stumbling', 'tall', 'dusty' }, keep = true },
}

M.MOTH = kind{
    id = 'corpse_moth', name = 'corpse moth', genindex = 2202,
    desc = [[A moth the size of a barn owl, the colour of ash. There's a pattern on its wings that looks like a face. When the
        wings shut, so do the eyes.]],
    pays = 1200, maxhp = 150, ac = 52, dr = 1, magicres = 60, followpct = 15,
    attacks = { blow('wings', 'beats about', 'flutters at', 88, 8, 22) },
    spells = { { spell = spells.MARSH_LIGHT, pct = 45 } },
    items = { { item = gear.MOTH_SLIPPERS, pct = 4 }, { item = things.MOTH_DUST, pct = 25 } },
    death = 'The corpse moth comes apart in a puff of grey dust, and the dust hangs there.',
    names = { before = { 'pale', 'ragged', 'enormous' }, keep = true },
}

M.DAUGHTER = kind{
    id = 'thrums_daughter', name = 'weaving spinner', gender = 'she',
    desc = [[She's the size of a calf, black, and she's working. The pattern goes on between her front feet the whole time she's
        looking at you. It has people in it.]],
    pays = 2700, maxhp = 340, ac = 50, dr = 3, magicres = 55, charmlvl = 27,
    attacks = {
        { name = 'bite', verb = 'bites', miss_verb = 'strikes at', pct = 80, accuracy = 98, min = 16, max = 42, energy = 500 },
        { name = 'fang', verb = 'sinks her fangs into', miss_verb = 'strikes at', pct = 20, accuracy = 98, min = 16, max = 42,
          energy = 500, hitspell = spells.SPINNER_VENOM },
    },
    items = { { item = things.GREY_THREAD, pct = 100 }, { item = gear.SILK_ROBES, pct = 8 }, { item = gear.SILK_GLOVES, pct = 8 } },
    death = 'The weaving spinner dies with the row unfinished.',
}

M.THRUM = make.boss{
    id = 'thrum', name = 'the Thrum', gender = 'she',
    desc = [[The hum in the walls is her. She fills the middle of the web, grey and soft, as big as a cottage, with a great
        many hands. Every thread in the hollows comes in here, and she has hold of all of them.]],
    pays = 34000, maxhp = 1100, ac = 48, dr = 4, magicres = 58,
    attacks = {
        { name = 'bite', verb = 'bites', miss_verb = 'strikes at', pct = 80, accuracy = 100, min = 16, max = 38, energy = 500 },
        { name = 'fang', verb = 'sinks her fangs into', miss_verb = 'strikes at', pct = 20, accuracy = 100, min = 16, max = 38,
          energy = 500, hitspell = spells.SPINNER_VENOM },
    },
    items = { { item = things.THRUM_SHUTTLE, pct = 100 }, { item = gear.THRUM_ROBES, pct = 35 }, { item = gear.THRUM_CORD, pct = 35 } },
    cash = { gold = 80 },
    death = 'The hum stops. All over the hollows, things that were standing up fall down.',
}

return M
