-- The Red Barrows, levels 14 to 16: the old lords of the valley, what serves them, and Harl.
--
-- Returns { CROW, HOUND, WIGHT, THANE, SINGER, CHAMPION, HARL }.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local common = sm.require('packs.red_valley.monsters.common')
local beast, BAND = common.beast, common.BAND.BARROWS

local M = {}

M.CROW = beast {
    id = 'cairn_crow', name = 'cairn crow', genindex = BAND,
    desc = [[A crow with a bald red face, as big as a goose. It's holding something shiny down with one foot, and it doesn't mean to
        share.]],
    exp = 640, maxhp = 140, ac = 45, dr = 1, magicres = 48,
    attacks = {
        { name = 'beak', verb = 'opens a cut on', miss_verb = 'stabs at', pct = 100, accuracy = 88, min = 19, max = 51,
          energy = 1000 },
    },
    arrive = '%s flaps heavily in from %s.', death = 'The cairn crow says nothing for once.',
    names = { before = { 'bald', 'fat' }, keep = true },
}

M.HOUND = beast {
    id = 'barrow_hound', name = 'barrow hound', genindex = BAND + 1, undead = true, followpct = 70,
    desc = [[It was killed to lie at somebody's feet. There's still some hide on it, and a red gold ring through what's left of an
        ear. It has stopped lying down.]],
    exp = 940, maxhp = 170, ac = 45, dr = 3, magicres = 50, charmlvl = 999,
    attacks = {
        { name = 'bite', verb = 'worries', miss_verb = 'snaps at', pct = 80, accuracy = 90, min = 10, max = 28, energy = 500 },
        { name = 'throat', verb = 'goes for the throat of', miss_verb = 'springs at', pct = 20, accuracy = 86, min = 14, max = 38,
          energy = 500 },
    },
    arrive = '%s comes clicking in from %s.', death = 'The barrow hound falls into its separate bones.',
    names = { before = { 'gaunt', 'silent' }, keep = true },
}

M.WIGHT = beast {
    id = 'barrow_wight', name = 'barrow wight', genindex = BAND + 2, undead = true,
    desc = [[A long grey shape in rotted wool, folded so as to fit under a low roof. Its hands are black to the wrist. It moves toward
        warm things, slowly, as you'd go to a fire.]],
    exp = 1080, maxhp = 200, ac = 45, dr = 3, magicres = 54, charmlvl = 999,
    attacks = {
        { name = 'hand', verb = 'lays a black hand on', miss_verb = 'stretches a black hand to', pct = 80, accuracy = 92,
          min = 10, max = 28, energy = 500 },
        { name = 'breath', verb = 'breathes on', miss_verb = 'bends over', pct = 20, accuracy = 88, min = 15, max = 33,
          energy = 500 },
    },
    items = { { item = sm.id.item('red_torc'), pct = 12 } },
    arrive = '%s unfolds itself in from %s.', death = 'The barrow wight sinks to the floor, and there\'s only wool.',
    names = { before = { 'tall', 'whispering' }, keep = true },
}

M.THANE = beast {
    id = 'red_thane', name = 'red thane', genindex = BAND + 3, undead = true, gender = 'he',
    desc = [[A broad dead man in a coat of red scales, with his beard in two plaits. The clay has kept him beautifully. He has his axe,
        his shield and his place by the door, and it's your turn.]],
    exp = 1180, maxhp = 215, ac = 49, dr = 4, magicres = 50, charmlvl = 999,
    attacks = {
        { name = 'axe', verb = 'hews', miss_verb = 'swings an axe at', pct = 75, accuracy = 94, min = 11, max = 31, energy = 500 },
        { name = 'shield', verb = 'rams a shield into', miss_verb = 'shoves a shield at', pct = 25, accuracy = 88, min = 9,
          max = 22, energy = 500 },
    },
    items = { { item = sm.id.item('red_torc'), pct = 14 }, { item = sm.id.item('thanes_axe'), pct = 3 },
        { item = sm.id.item('red_scale_leggings'), pct = 3 } },
    arrive = '%s marches in from %s.', death = 'The red thane goes down on one knee, and then on his face.',
    names = { before = { 'broad', 'grim' }, keep = true },
}

local KEEN = common.spell('bone_keening', 'verse', 'rvbk', 'cold', 14, 32,
    '%s sings a %s about you, and it costs you %d!', '%s sings a %s about %s, and it costs them %s!')

M.SINGER = beast {
    id = 'bone_singer', name = 'bone singer', genindex = BAND + 4, undead = true, gender = 'she',
    desc = [[An old woman with a harp strung with hair. She was put in to sing until he slept. She's got as far as the verse with everybody's
        names in it, and she's looking at you for yours.]],
    exp = 1020, maxhp = 160, ac = 39, dr = 1, magicres = 60, charmlvl = 999,
    attacks = {
        { name = 'nails', verb = 'plucks at', miss_verb = 'reaches her nails to', pct = 100, accuracy = 86, min = 8, max = 21,
          energy = 500 },
    },
    spells = { { spell = KEEN, pct = 50 } },
    items = { { item = sm.id.item('hair_strung_wand'), pct = 4 }, { item = sm.id.item('red_torc'), pct = 8 } },
    arrive = '%s comes in from %s in the middle of a line.', death = 'The bone singer\'s last string breaks.',
    names = { keep = true },
}

M.CHAMPION = beast {
    id = 'red_champion', name = 'lord\'s champion', genindex = BAND + 8, undead = true, gender = 'he',
    desc = [[He stands a head over the others, in a helmet with a boar on it, and he's leaning on a sword as long as a bed. There are eleven
        notches in the blade. He gives you the time to get ready.]],
    exp = 2250, maxhp = 290, ac = 46, dr = 4, magicres = 55, charmlvl = 999,
    attacks = {
        { name = 'sword', verb = 'cleaves', miss_verb = 'sweeps a long sword at', pct = 80, accuracy = 100, min = 13, max = 32,
          energy = 500 },
        { name = 'boar', verb = 'butts', miss_verb = 'lowers the boar at', pct = 20, accuracy = 92, min = 9, max = 21,
          energy = 500 },
    },
    items = { { item = sm.id.item('red_torc'), pct = 60 }, { item = sm.id.item('boar_crest_helm'), pct = 8 },
        { item = sm.id.item('red_scale_coat'), pct = 5 } },
    arrive = '%s steps out from %s.', death = 'The champion holds his sword up to you, hilt first, and falls.',
    names = { keep = true },
}

-- The boss of the zone: five or six of level 15 or 16. He blows his horn (tells.lua: KNEEL, and nobody much likes it)
M.HARL = common.boss {
    id = 'harl', name = 'Harl', gender = 'he', undead = true,
    desc = [[The first lord of the valley: a huge man, red as a brick, in a wolfskin and more gold than he can lift his head under. The chair
        is his, and the hill, and everything that has ever been buried in it. He looks at you as if you were late.]],
    exp = 62000, maxhp = 2100, hpregen = 50, ac = 52, dr = 7, magicres = 60, bsdefense = 60,
    attacks = {
        { name = 'sword', verb = 'brings the red sword down on', miss_verb = 'swings the red sword at', pct = 65, accuracy = 98,
          min = 13, max = 34, energy = 333 },
        { name = 'hand', verb = 'takes by the throat and shakes', miss_verb = 'reaches for the throat of', pct = 35, accuracy = 92,
          min = 12, max = 29, energy = 333 },
    },
    cash = { gold = 250, platinum = 2 },
    items = { { item = sm.id.item('red_sword'), pct = 30 }, { item = sm.id.item('harls_torc'), pct = 30 },
        { item = sm.id.item('red_scale_coat'), pct = 40 }, { item = sm.id.item('wolfskin'), pct = 30 },
        { item = sm.id.item('red_torc'), pct = 100 } },
    arrive = 'From %s, %s gets up out of his chair.',
    death = 'Harl sits down again. He looks at the hall, and the fire, and all of you. "Mine," he says, not very loudly, and he\'s earth.',
}

return M
