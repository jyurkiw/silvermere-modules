-- The Diggings, levels 10 to 11: what lives in the slide, and what has come to rob it.
--
-- Returns { GNAWER, HOUND, MUDCREEPER, JUMPER, OLD_GNAWER, MOULD }.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local common = sm.require('packs.red_valley.monsters.common')
local beast, BAND = common.beast, common.BAND.DIGGINGS

local M = {}

M.GNAWER = beast {
    id = 'prop_gnawer', name = 'prop gnawer', genindex = BAND,
    desc = [[A rat as long as your arm, with orange teeth and sawdust in its whiskers. It isn't hungry. Its teeth
        grow, and pit props are the right hardness.]],
    exp = 250, maxhp = 88, ac = 34, dr = 4, magicres = 40,
    attacks = {
        { name = 'gnaw', verb = 'gnaws', miss_verb = 'snaps at', pct = 75, accuracy = 95, min = 6, max = 19, energy = 1000 },
        { name = 'run', verb = 'runs up and bites', miss_verb = 'jumps at', pct = 25, accuracy = 95, min = 8, max = 25,
          energy = 1000 },
    },
    arrive = '%s scuttles in from %s.', death = 'The prop gnawer rolls over, and its teeth go on for a moment.',
    names = { before = { 'fat', 'one-eared', 'grey' }, keep = true },
}

M.HOUND = beast {
    id = 'slip_hound', name = 'slip hound', genindex = BAND + 1,
    desc = [[A lean red dog. It might be a yellow dog under the clay. There's a collar on it, grown into the neck, and it
        has been its own master for a good many generations.]],
    exp = 310, maxhp = 92, ac = 34, dr = 4, magicres = 40, followpct = 70,
    attacks = {
        { name = 'bite', verb = 'bites', miss_verb = 'snaps at', pct = 80, accuracy = 94, min = 6, max = 25, energy = 1000 },
        { name = 'drag', verb = 'gets a grip on and shakes', miss_verb = 'leaps at', pct = 20,
          accuracy = 94, min = 13, max = 32, energy = 1000 },
    },
    arrive = '%s comes slithering down from %s.', death = 'The slip hound lies down in the clay, and is hard to see.',
    names = { before = { 'lean', 'limping', 'grizzled' }, keep = true },
}

M.MUDCREEPER = beast {
    id = 'mudcreeper', name = 'mudcreeper', genindex = BAND + 2,
    desc = [[It has forty legs or so, and a flat brown shell as long as a door. It came for the oxen that were under here.
        That was a long time ago, and it has got used to eating well.]],
    exp = 370, maxhp = 112, ac = 38, dr = 3, magicres = 45,
    attacks = {
        { name = 'pincer', verb = 'pinches', miss_verb = 'clicks its pincers at', pct = 70, accuracy = 86, min = 9,
          max = 25, energy = 1000 },
        { name = 'legs', verb = 'walks all over', miss_verb = 'rears up at', pct = 30, accuracy = 86, min = 5, max = 31,
          energy = 1000 },
    },
    arrive = '%s pours out of a crack to %s.', death = 'The mudcreeper curls up as tight as a cartwheel.',
    names = { before = { 'long', 'pale', 'dripping' }, keep = true },
}

M.JUMPER = beast {
    id = 'claim_jumper', name = 'claim jumper', genindex = BAND + 3, gender = 'he', charmlvl = 13,
    desc = [[A man with a sack, a short pick and a muffler up to his eyes. There are twelve wagons under this hill, and it's
        his view that they belong to whoever is holding them.]],
    exp = 410, maxhp = 108, ac = 38, dr = 3, magicres = 45, cash = { silver = 30, gold = 3 },
    attacks = {
        { name = 'pick', verb = 'swings a pick into', miss_verb = 'swings a pick at', pct = 70, accuracy = 90, min = 10,
          max = 27, energy = 1000 },
        { name = 'boot', verb = 'puts a boot into', miss_verb = 'kicks out at', pct = 30, accuracy = 90, min = 6, max = 19,
          energy = 1000 },
    },
    items = { { item = sm.id.item('setters_pick'), pct = 5 }, { item = sm.id.item('diggers_helm'), pct = 6 },
        { item = sm.id.item('wagon_silver'), pct = 10 } },
    arrive = '%s ducks in from %s.', death = 'The claim jumper drops his sack. It has a kettle in it.',
    names = { before = { 'muffled', 'broad', 'coughing' }, keep = true },
}

M.OLD_GNAWER = beast {
    id = 'old_gnawer', name = 'toothless gnawer', genindex = BAND + 8,
    desc = [[An old rat the size of a sow, grey to the tail. Her teeth went years ago. The others chew her food for
        her, and she sits on what drops.]],
    exp = 680, maxhp = 165, ac = 36, dr = 3, magicres = 45, followpct = 0,
    attacks = {
        { name = 'crush', verb = 'sits on', miss_verb = 'tries to sit on', pct = 40, accuracy = 88, min = 13, max = 34,
          energy = 1000 },
        { name = 'claw', verb = 'rakes', miss_verb = 'claws at', pct = 60, accuracy = 88, min = 9, max = 23, energy = 1000 },
    },
    items = { { item = sm.id.item('wagon_silver'), pct = 50 } },
    arrive = '%s waddles in from %s.', death = 'The toothless gnawer subsides. There were things under her.',
    names = { keep = true },
}

-- The boss of the buried road, for two of level 11
M.MOULD = common.boss {
    id = 'grandfather_mould', name = 'Grandfather Mould', gender = 'he',
    desc = [[A mole, and he fills the road from kerb to kerb. He has no eyes and doesn't miss them. His hands are pink, and
        each finger ends in a spade. The hill has been his for years, and he can feel you standing on it.]],
    exp = 5200, maxhp = 470, hpregen = 20, ac = 38, dr = 4, magicres = 50,
    attacks = {
        { name = 'spade', verb = 'digs a pink hand into', miss_verb = 'shovels a pink hand at', pct = 70, accuracy = 76,
          min = 5, max = 14, energy = 400 },
        { name = 'press', verb = 'leans on', miss_verb = 'leans over', pct = 30, accuracy = 72, min = 6, max = 18,
          energy = 500 },
    },
    cash = { silver = 60, gold = 40 },
    items = { { item = sm.id.item('moleskin_gloves'), pct = 35 }, { item = sm.id.item('moleskin_cloak'), pct = 35 },
        { item = sm.id.item('wagon_silver'), pct = 100 } },
    arrive = 'From %s, %s comes up through the floor.',
    death = 'Grandfather Mould turns over, and a yard of roof comes down on him as if somebody had tucked him in.',
}

return M
