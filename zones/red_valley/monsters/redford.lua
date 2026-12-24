-- Redford, levels 10 to 12: the neighbours who got up again, and what has moved in with them.
--
-- Returns { BURIED, EARWIG, SLUMP, LOOTER, SEXTON, REEVE }.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local common = sm.require('packs.red_valley.monsters.common')
local beast, BAND = common.beast, common.BAND.REDFORD

local M = {}

M.BURIED = beast {
    id = 'buried_villager', name = 'buried villager', genindex = BAND, undead = true,
    desc = [[Somebody in a nightshirt, red from head to foot, with clay where the eyes were. It's looking for something
        under the furniture. It'll look under you, if you're in the way.]],
    exp = 330, maxhp = 108, ac = 31, dr = 2, magicres = 42, charmlvl = 999,
    attacks = {
        { name = 'fists', verb = 'beats on', miss_verb = 'beats at', pct = 70, accuracy = 88, min = 8, max = 23,
          energy = 1000 },
        { name = 'hold', verb = 'takes hold of', miss_verb = 'reaches for', pct = 30, accuracy = 88, min = 11, max = 28,
          energy = 1000 },
    },
    items = { { item = sm.id.item('clay_ring'), pct = 6 } },
    arrive = '%s feels its way in from %s.', death = 'The buried villager lies down where it is, and pulls the clay up.',
    names = { before = { 'small', 'stooping', 'barefoot' }, keep = true },
}

M.EARWIG = beast {
    id = 'thatch_earwig', name = 'thatch earwig', genindex = BAND + 1,
    desc = [[It's as long as a bench and has lived on old thatch and swallows. The pincers at the back are for show. The
        ones at the front aren't.]],
    exp = 330, maxhp = 96, ac = 36, dr = 3, magicres = 40,
    attacks = {
        { name = 'nip', verb = 'nips', miss_verb = 'nips at', pct = 65, accuracy = 90, min = 6, max = 23, energy = 1000 },
        { name = 'tail', verb = 'whips its tail round and clips', miss_verb = 'whips its tail at', pct = 35,
          accuracy = 90, min = 10, max = 28, energy = 1000 },
    },
    arrive = '%s drops off a rafter to %s.', death = 'The thatch earwig folds up, one leg at a time.',
    names = { before = { 'glossy', 'dusty', 'large' }, keep = true },
}

M.SLUMP = beast {
    id = 'slump', name = 'slump', genindex = BAND + 2,
    desc = [[A heap of red clay in the shape of what it last fell on, which was a sideboard. It moves by falling over, and it's
        very good at it.]],
    exp = 390, maxhp = 128, ac = 30, dr = 4, magicres = 45, charmlvl = 999,
    attacks = {
        { name = 'fall', verb = 'falls on', miss_verb = 'falls just short of', pct = 100, accuracy = 74, min = 10,
          max = 27, energy = 1000 },
    },
    arrive = '%s slides in from %s.', death = 'The slump goes flat, and leaves a clean teaspoon on top.',
    names = { before = { 'wet', 'square', 'sagging' }, keep = true },
}

M.LOOTER = beast {
    id = 'chimney_thief', name = 'chimney thief', genindex = BAND + 3, gender = 'she', charmlvl = 13,
    desc = [[A thin woman, black with soot over the red. There are thirty chimneys sticking out of the mud here, and under
        each is a house with its spoons still in the drawer.]],
    exp = 450, maxhp = 112, ac = 40, dr = 2, magicres = 45, cash = { silver = 40, gold = 3 },
    attacks = {
        { name = 'knife', verb = 'slips a knife into', miss_verb = 'feints at', pct = 75, accuracy = 92, min = 10,
          max = 28, energy = 1000 },
        { name = 'soot', verb = 'throws soot in the face of', miss_verb = 'throws soot at', pct = 25, accuracy = 92,
          min = 5, max = 17, energy = 1000 },
    },
    items = { { item = sm.id.item('sweeps_knife'), pct = 5 }, { item = sm.id.item('wagon_silver'), pct = 8 } },
    arrive = '%s slides down a rope from %s.', death = 'The chimney thief falls with a noise of cutlery.',
    names = { before = { 'thin', 'sooty', 'quick' }, keep = true },
}

M.SEXTON = beast {
    id = 'buried_sexton', name = 'buried sexton', genindex = BAND + 8, undead = true, gender = 'he',
    desc = [[He has his spade over his shoulder. He dug every grave in Redford for thirty years, and he has never seen such
        shoddy work as this. He'd like to start again from the beginning.]],
    exp = 750, maxhp = 175, ac = 38, dr = 3, magicres = 48, charmlvl = 999, followpct = 20,
    attacks = {
        { name = 'spade', verb = 'brings a spade down on', miss_verb = 'swings a spade at', pct = 70, accuracy = 86,
          min = 12, max = 32, energy = 1000 },
        { name = 'dig', verb = 'shovels wet clay over', miss_verb = 'shovels clay at', pct = 30, accuracy = 80, min = 7,
          max = 20, energy = 1000 },
    },
    items = { { item = sm.id.item('sextons_spade'), pct = 12 }, { item = sm.id.item('clay_ring'), pct = 15 } },
    arrive = '%s comes in from %s with his spade on his shoulder.', death = 'The buried sexton measures his length, exactly.',
    names = { keep = true },
}

-- The boss of the village under the clay, for two of level 12. He's owed (tells.lua: PAY)
M.REEVE = common.boss {
    id = 'reeve', name = 'Reeve of Redford', gender = 'he', undead = true, alignment = 'lawful evil',
    desc = [[He sits behind a table with a slate and a box, in a good coat full of clay. It's quarter day. It has been quarter
        day for twenty-two years, and hardly anybody has been in.]],
    exp = 6800, maxhp = 560, hpregen = 20, ac = 40, dr = 3, magicres = 52,
    attacks = {
        { name = 'staff', verb = 'lays a staff of office across', miss_verb = 'swings a staff of office at', pct = 75,
          accuracy = 80, min = 4, max = 14, energy = 400 },
        { name = 'box', verb = 'slams the box shut on', miss_verb = 'snaps the box at', pct = 25, accuracy = 74, min = 6,
          max = 15, energy = 400 },
    },
    cash = { silver = 90, gold = 50 },
    items = { { item = sm.id.item('reeves_maul'), pct = 35 }, { item = sm.id.item('reeves_coat'), pct = 35 } },
    arrive = 'From %s, %s comes in and sits down.',
    death = 'The Reeve rules a line under the last name, and lays his head on the table.',
}

return M
