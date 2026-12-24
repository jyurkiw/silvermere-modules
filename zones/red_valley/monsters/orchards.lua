-- The Wild Orchards, levels 11 to 13: what eats the fruit, what eats those, and what the vines have been up to.
--
-- Returns { JACKDAWS, WASPS, BOAR, PICKER, STRANGLER, TUSKER, QUEEN, OLD_JACK, DUCHESS }. A jackdaw that hurts somebody may take
-- a gold crown (hoard.lua).

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local common = sm.require('packs.red_valley.monsters.common')
local beast, BAND = common.beast, common.BAND.ORCHARDS

local M = {}

M.JACKDAWS = beast {
    id = 'mob_of_jackdaws', name = 'mob of jackdaws', genindex = BAND,
    desc = [[Thirty or forty birds with pale eyes, who do everything together. They look at your face, and then at your buckles,
        and then at your purse.]],
    exp = 340, maxhp = 88, ac = 39, dr = 1, magicres = 40, charmlvl = 999,
    attacks = {
        { name = 'peck', verb = 'pecks', miss_verb = 'flaps round', pct = 100, accuracy = 92, min = 11, max = 30,
          energy = 1000 },
    },
    arrive = '%s comes over the trees from %s.', death = 'The jackdaws have had enough, and there are feathers everywhere.',
    names = { before = { 'loud', 'ragged' }, keep = true },
}

M.WASPS = beast {
    id = 'cider_wasps', name = 'cloud of cider wasps', genindex = BAND + 1,
    desc = [[Wasps as long as a finger, a whole basketful, that have never drunk anything but fallen apples. They don't fly
        straight. It doesn't make them any easier to hit.]],
    exp = 390, maxhp = 84, ac = 43, dr = 1, magicres = 42, charmlvl = 999,
    attacks = {
        { name = 'sting', verb = 'stings', miss_verb = 'buzzes past', pct = 100, accuracy = 92, min = 11, max = 33,
          energy = 1000 },
    },
    arrive = '%s reels in from %s.', death = 'The wasps drop out of the air like thrown gravel.',
    names = { before = { 'drunken', 'droning' }, keep = true },
}

M.BOAR = beast {
    id = 'orchard_boar', name = 'orchard boar', genindex = BAND + 2,
    desc = [[His grandfather was a pig, and lived in a sty, and had a name. This one has red bristles, yellow tusks and a
        belly full of windfalls, and he has never been told no.]],
    exp = 480, maxhp = 128, ac = 37, dr = 4, magicres = 44,
    attacks = {
        { name = 'gore', verb = 'gores', miss_verb = 'hooks a tusk at', pct = 70, accuracy = 88, min = 10, max = 29,
          energy = 1000 },
        { name = 'charge', verb = 'knocks the legs from under', miss_verb = 'charges past', pct = 30, accuracy = 88,
          min = 14, max = 37, energy = 1000 },
    },
    items = { { item = sm.id.item('boar_hide_tunic'), pct = 4 }, { item = sm.id.item('boar_hide_leggings'), pct = 4 } },
    arrive = '%s trots in from %s.', death = 'The orchard boar goes down on his knees, and then his side.',
    names = { before = { 'red', 'scarred', 'heavy' }, keep = true },
}

M.PICKER = beast {
    id = 'wild_picker', name = 'wild picker', genindex = BAND + 3, gender = 'he', charmlvl = 13,
    desc = [[A man with a ladder on his back and a billhook in his hand. The pickers came every autumn, for a penny a basket.
        These are the ones who were up the trees that night. They're still picking. Nobody has paid them.]],
    exp = 520, maxhp = 122, ac = 41, dr = 3, magicres = 45, cash = { copper = 60, silver = 20 },
    attacks = {
        { name = 'hook', verb = 'runs a billhook into', miss_verb = 'swings a billhook at', pct = 70, accuracy = 90,
          min = 10, max = 29, energy = 1000 },
        { name = 'ladder', verb = 'swings the ladder round into', miss_verb = 'swings the ladder over', pct = 30,
          accuracy = 90, min = 10, max = 32, energy = 1000 },
    },
    items = { { item = sm.id.item('orchard_billhook'), pct = 5 }, { item = sm.id.item('pickers_gloves'), pct = 5 },
        { item = sm.id.item('supper_card'), pct = 35 } },
    arrive = '%s climbs down out of a tree to %s.', death = 'The wild picker drops, and an apple rolls out of his hand.',
    names = { before = { 'bearded', 'barefoot', 'muttering' }, keep = true },
}

M.STRANGLER = beast {
    id = 'strangling_vine', name = 'strangling vine', genindex = BAND + 4, followpct = 0,
    desc = [[It's a vine, as thick as a wrist, with small black grapes. It has come down off its wires. There are bones in it at
        about the height where it'd keep something it was saving.]],
    exp = 560, maxhp = 148, ac = 33, dr = 4, magicres = 48, charmlvl = 999,
    attacks = {
        { name = 'lash', verb = 'lashes', miss_verb = 'lashes at', pct = 60, accuracy = 90, min = 11, max = 30,
          energy = 1000 },
        { name = 'squeeze', verb = 'winds round and squeezes', miss_verb = 'gropes for', pct = 40, accuracy = 90, min = 12,
          max = 32, energy = 1000 },
    },
    items = { { item = sm.id.item('vine_staff'), pct = 5 }, { item = sm.id.item('supper_card'), pct = 20 } },
    arrive = '%s comes creeping along the ground from %s.', death = 'The strangling vine lets go of everything it had.',
    names = { before = { 'black', 'creaking' }, keep = true },
}

M.TUSKER = beast {
    id = 'old_tusker', name = 'old tusker', genindex = BAND + 8,
    desc = [[A boar as high as your chest. Both his tusks go right round and point at himself, and he takes that out on other
        people. Half an arrow sticks out of his shoulder, with moss on it.]],
    exp = 980, maxhp = 190, ac = 34, dr = 3, magicres = 48,
    attacks = {
        { name = 'gore', verb = 'gores', miss_verb = 'swings his head at', pct = 65, accuracy = 88, min = 7, max = 22,
          energy = 500 },
        { name = 'trample', verb = 'tramples', miss_verb = 'thunders past', pct = 35, accuracy = 82, min = 9, max = 27,
          energy = 500 },
    },
    items = { { item = sm.id.item('boar_hide_tunic'), pct = 15 }, { item = sm.id.item('boar_hide_leggings'), pct = 15 } },
    arrive = '%s shoulders in from %s.', death = 'The old tusker leans on a tree, and the tree goes first.',
    names = { keep = true },
}

-- Hanna's quest: alone, for a careful level 12
M.QUEEN = beast {
    id = 'wasp_queen', name = 'queen of the wasp tree', gender = 'she', montype = 'Lair', followpct = 0, charmlvl = 999,
    desc = [[She's as long as your leg, and too full of eggs to fly. She doesn't need to. Everything in the tree comes when she
        hums, and she has started to hum.]],
    exp = 1700, maxhp = 235, ac = 45, dr = 3, magicres = 50,
    attacks = {
        { name = 'sting', verb = 'drives her sting into', miss_verb = 'stabs her sting at', pct = 45, accuracy = 88,
          min = 8, max = 23, energy = 500 },
        { name = 'workers', verb = 'sends a cloud of workers over', miss_verb = 'sends her workers at', pct = 55,
          accuracy = 90, min = 5, max = 13, energy = 330 },
    },
    items = { { item = sm.id.item('amber_drop'), pct = 25 } },
    arrive = 'From %s, %s crawls out of the wood.', death = 'The queen stops humming. All through the orchard, so does everything else.',
}

-- One of Pell's stars (design/quests.md): alone, for a warrior or a mage of level 10 who's in good order
M.OLD_JACK = beast {
    id = 'old_jack', name = 'Old Jack', gender = 'he', montype = 'Lair', followpct = 0, charmlvl = 999,
    desc = [[A jackdaw the size of a pony, with one white eye and one gold one. The gold one is a coin. He's sitting on spoons,
        buckles, a spur, somebody's teeth and a thing that twinkles, and he shifts so that you can't see it.]],
    exp = 420, maxhp = 135, ac = 33, dr = 2, magicres = 40,
    attacks = {
        { name = 'beak', verb = 'jabs a beak like a pick into', miss_verb = 'jabs a beak at', pct = 55, accuracy = 86, min = 11,
          max = 29, energy = 1000 },
        { name = 'wing', verb = 'buffets', miss_verb = 'beats his wings at', pct = 45, accuracy = 86, min = 7, max = 22,
          energy = 1000 },
    },
    items = { { item = sm.id.item('star_nest'), pct = 100 } },
    arrive = 'From %s, %s drops out of the sky, and the whole tree bends.',
    death = 'Old Jack says a word, quite clearly, and falls out of the tree.',
}

-- The boss of the orchards, for two or three of level 12 or 13. She charges (tells.lua: CLIMB)
M.DUCHESS = common.boss {
    id = 'duchess', name = 'Duchess', gender = 'she',
    desc = [[She won the ribbon at Redford fair as a piglet, and she's still wearing it. She's as big as a hay wain. Every boar in
        the orchards is a son of hers, or a grandson, or both.]],
    exp = 11000, maxhp = 720, hpregen = 25, ac = 42, dr = 5, magicres = 52,
    attacks = {
        { name = 'bite', verb = 'takes a bite out of', miss_verb = 'snaps at', pct = 60, accuracy = 82, min = 5, max = 13,
          energy = 400 },
        { name = 'roll', verb = 'rolls on', miss_verb = 'rolls towards', pct = 40, accuracy = 76, min = 5, max = 14,
          energy = 500 },
    },
    items = { { item = sm.id.item('duchess_ribbon'), pct = 40 }, { item = sm.id.item('boar_hide_tunic'), pct = 40 } },
    arrive = 'From %s, %s gets up. It takes a while.',
    death = 'The Duchess sits down, and then lies down, and a whole row of trees shakes and lets go of its apples.',
}

return M
