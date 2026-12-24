-- Vail Manor, levels 13 to 16: the gardens, which have been left to themselves, and the house, which hasn't been told.
--
-- Returns { TOPIARY, STATUE, PEACOCK, FOOTMAN, MAID, MASTIFF, PORTRAIT, HEDGE_BULL, UNDERBUTLER, HOUSEKEEPER }.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local common = sm.require('packs.red_valley.monsters.common')
local beast, GARDENS, HOUSE = common.beast, common.BAND.GARDENS, common.BAND.HOUSE

local M = {}

M.TOPIARY = beast {
    id = 'topiary_hound', name = 'topiary hound', genindex = GARDENS,
    desc = [[It was clipped out of yew to look like a hound. That was a good many summers back. It's shaggy now, and it has filled out,
        and there's a wren's nest in one ear.]],
    exp = 720, maxhp = 160, ac = 36, dr = 4, magicres = 48, charmlvl = 999,
    attacks = {
        { name = 'bite', verb = 'closes its twigs on', miss_verb = 'snaps its twigs at', pct = 75, accuracy = 76, min = 9,
          max = 25, energy = 500 },
        { name = 'leap', verb = 'jumps up and scratches', miss_verb = 'jumps up at', pct = 25, accuracy = 70, min = 11,
          max = 28, energy = 500 },
    },
    arrive = '%s rustles in from %s.', death = 'The topiary hound comes apart into clippings.',
    names = { before = { 'shaggy', 'lopsided' }, keep = true },
}

M.STATUE = beast {
    id = 'garden_statue', name = 'garden nymph', genindex = GARDENS + 1, gender = 'she', followpct = 0,
    desc = [[A marble girl with a jug. The moss has done nothing for her temper. There's a clean patch on the plinth behind her
        in the shape of two feet.]],
    exp = 860, maxhp = 178, ac = 46, dr = 7, magicres = 45, charmlvl = 999,
    attacks = {
        { name = 'jug', verb = 'swings a stone jug into', miss_verb = 'swings a stone jug at', pct = 100, accuracy = 74,
          min = 14, max = 38, energy = 666 },
    },
    arrive = '%s steps down from a plinth to %s.', death = 'The garden nymph loses her head, and then the rest of herself.',
    names = { before = { 'mossy', 'chipped' }, keep = true },
}

local SCREAM = common.spell('peacock_scream', 'scream', 'rvps', nil, 8, 22,
    '%s lets out a %s that goes through you for %d damage!', '%s lets out a %s at %s for %s damage!')

M.PEACOCK = beast {
    id = 'white_peacock', name = 'white peacock', genindex = GARDENS + 2,
    desc = [[There used to be twelve, and a boy to look after them. They looked after the boy, in the end. The eyes on its tail follow
        you about, and one of them blinks.]],
    exp = 740, maxhp = 138, ac = 42, dr = 1, magicres = 52,
    attacks = {
        { name = 'spur', verb = 'kicks a spur into', miss_verb = 'kicks out at', pct = 100, accuracy = 76, min = 8,
          max = 22, energy = 500 },
    },
    spells = { { spell = SCREAM, pct = 40 } },
    arrive = '%s stalks in from %s.', death = 'The white peacock folds its tail, all at once, like a fan.',
    names = { keep = true },
}

M.FOOTMAN = beast {
    id = 'empty_footman', name = 'empty footman', genindex = HOUSE, gender = 'he',
    desc = [[A plum-coloured coat, white gloves and a powdered wig, all in the right places. There's nobody in them. He looks you up and
        down, and you're not on the list.]],
    exp = 880, maxhp = 172, ac = 42, dr = 3, magicres = 50, charmlvl = 999,
    attacks = {
        { name = 'glove', verb = 'boxes the ears of', miss_verb = 'aims a white glove at', pct = 65, accuracy = 80, min = 9,
          max = 26, energy = 450 },
        { name = 'tray', verb = 'brings a silver tray down on', miss_verb = 'swings a silver tray at', pct = 35, accuracy = 76,
          min = 11, max = 30, energy = 500 },
    },
    items = { { item = sm.id.item('livery_coat'), pct = 4 }, { item = sm.id.item('vail_spoon'), pct = 25 } },
    arrive = '%s enters from %s, and doesn\'t announce himself.', death = 'The coat falls down, and the gloves fold themselves on top of it.',
    names = { before = { 'tall', 'moth-eaten' }, keep = true },
}

local DUST = common.spell('maids_dust', 'whirl of dust', 'rvmd', nil, 9, 24,
    '%s shakes a %s over you for %d damage!', '%s shakes a %s over %s for %s damage!')

M.MAID = beast {
    id = 'grey_maid', name = 'grey maid', genindex = HOUSE + 1, gender = 'she', undead = true,
    desc = [[You can see the wallpaper through her. She's dusting, and wherever the cloth goes there's more dust than before. She'll be
        in trouble for it, and she knows whose boots those are.]],
    exp = 820, maxhp = 140, ac = 38, dr = 0, magicres = 55, charmlvl = 999,
    attacks = {
        { name = 'cold', verb = 'puts a cold hand through', miss_verb = 'reaches into', pct = 100, accuracy = 78, min = 7,
          max = 20, energy = 500 },
    },
    spells = { { spell = DUST, pct = 45 } },
    items = { { item = sm.id.item('vail_spoon'), pct = 20 } },
    arrive = '%s comes through the wall from %s.', death = 'The grey maid drops a curtsy, and goes on dropping.',
    names = { before = { 'weeping', 'silent' }, keep = true },
}

M.MASTIFF = beast {
    id = 'hall_mastiff', name = 'hall mastiff', genindex = HOUSE + 2, undead = true,
    desc = [[A dog like a bolster, brindled, with a brass collar that says BRUTUS. He was a good dog. He was told to stay, and he stayed,
        and nobody came back to tell him anything else.]],
    exp = 900, maxhp = 180, ac = 40, dr = 3, magicres = 48, charmlvl = 999, followpct = 60,
    attacks = {
        { name = 'bite', verb = 'sinks his teeth into', miss_verb = 'lunges at', pct = 75, accuracy = 80, min = 11, max = 29,
          energy = 500 },
        { name = 'weight', verb = 'puts both paws on and flattens', miss_verb = 'jumps up at', pct = 25, accuracy = 74, min = 10,
          max = 32, energy = 500 },
    },
    arrive = '%s pads in from %s.', death = 'The mastiff lies down with his chin on his paws, and looks at the door.',
    names = { keep = true },
}

local LOOK = common.spell('aunts_look', 'look', 'rval', nil, 12, 28,
    '%s gives you a %s that takes %d years off you, or feels like it!', '%s gives a %s to %s, for %s damage!')

M.PORTRAIT = beast {
    id = 'painted_aunt', name = 'painted aunt', genindex = HOUSE + 3, gender = 'she', followpct = 0,
    desc = [[She has come out of her frame as far as the waist, in oils, with a lace cap and a lapdog. The lapdog is worse. She never
        approved of anybody who came in at that door.]],
    exp = 960, maxhp = 150, ac = 36, dr = 2, magicres = 58, charmlvl = 999,
    attacks = {
        { name = 'fan', verb = 'raps', miss_verb = 'taps her fan at', pct = 60, accuracy = 76, min = 6, max = 18, energy = 500 },
        { name = 'lapdog', verb = 'sets the lapdog on', miss_verb = 'holds the lapdog out at', pct = 40, accuracy = 78,
          min = 9, max = 24, energy = 500 },
    },
    spells = { { spell = LOOK, pct = 45 } },
    arrive = '%s leans out of a frame to %s.', death = 'The painted aunt runs, from the top downwards.',
    names = { before = { 'great', 'deaf' }, keep = true },
}

M.HEDGE_BULL = beast {
    id = 'topiary_bull', name = 'topiary bull', genindex = GARDENS + 8,
    desc = [[A bull in box and holly, half as big again as a real one. He was the gardener's masterpiece. Nobody has dared to clip him
        since, and the holly is on the outside.]],
    exp = 1500, maxhp = 260, ac = 42, dr = 6, magicres = 50, charmlvl = 999,
    attacks = {
        { name = 'horns', verb = 'tosses', miss_verb = 'lowers his horns at', pct = 60, accuracy = 80, min = 14, max = 36,
          energy = 500 },
        { name = 'holly', verb = 'brushes past and tears', miss_verb = 'brushes past', pct = 40, accuracy = 82, min = 10,
          max = 26, energy = 400 },
    },
    items = { { item = sm.id.item('holly_shield'), pct = 10 } },
    arrive = '%s pushes through from %s.', death = 'The topiary bull topples, and is a pile of hedge.',
    names = { keep = true },
}

M.UNDERBUTLER = beast {
    id = 'under_butler', name = 'under-butler', genindex = HOUSE + 8, gender = 'he',
    desc = [[A black tailcoat with a napkin over one arm and a sword cane in the other. There's a chain round where his neck would be, with
        a key on it, and the key's for the wine.]],
    exp = 1750, maxhp = 270, ac = 48, dr = 4, magicres = 55, charmlvl = 999,
    attacks = {
        { name = 'cane', verb = 'runs a sword cane through', miss_verb = 'lunges a sword cane at', pct = 75, accuracy = 88,
          min = 13, max = 32, energy = 400 },
        { name = 'cork', verb = 'takes the cork out of a bottle at', miss_verb = 'aims a bottle at', pct = 25, accuracy = 80, min = 10,
          max = 26, energy = 400 },
    },
    items = { { item = sm.id.item('sword_cane'), pct = 10 }, { item = sm.id.item('vail_spoon'), pct = 60 } },
    arrive = '%s glides in from %s.', death = 'The under-butler bows, and doesn\'t come up again.',
    names = { keep = true },
}

-- The boss of the house, for three or four of level 15. She rings for help (tells.lua: CUT the bell rope)
M.HOUSEKEEPER = common.boss {
    id = 'housekeeper', name = 'Mrs Harbottle', gender = 'she', undead = true,
    desc = [[A tall woman in black bombazine, with a ring of forty keys. Supper was at seven. She had places laid for two hundred and three.
        A hundred and forty came, and she has been keeping the rest warm.]],
    exp = 24000, maxhp = 1250, hpregen = 35, ac = 50, dr = 5, magicres = 60,
    attacks = {
        { name = 'keys', verb = 'swings forty keys into', miss_verb = 'swings her keys at', pct = 65, accuracy = 92, min = 16,
          max = 40, energy = 400 },
        { name = 'ladle', verb = 'ladles something boiling over', miss_verb = 'flings a ladleful at', pct = 35, accuracy = 86,
          min = 14, max = 38, energy = 400 },
    },
    items = { { item = sm.id.item('housekeepers_keys'), pct = 35 }, { item = sm.id.item('bombazine_robe'), pct = 35 },
        { item = sm.id.item('vail_spoon'), pct = 100 } },
    arrive = 'From %s, %s comes in to see what the noise is.',
    death = 'Mrs Harbottle takes off her apron, folds it over the back of a chair, and is gone. The soup goes cold.',
}

return M
