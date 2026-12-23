-- The tribes' fighters on the goatpath (design/goatpath.md, section 4), for characters above level 10:
-- the goblin warrior is on a par with the black house's dark cultist, the orc warrior and the orc
-- berserker with its dark clerics and paladins. The berserker's rage is berserk.lua's.
--
-- Returns { GOBLIN_WARRIOR, ORC_WARRIOR, ORC_BERSERKER }.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local monsters = sm.require('packs.commons.commons').at_least(1).monsters

local M = {}

-- What they all have in common. Lair: they stay where they're put, unless they're following someone.
local function fighter(t)
    t.pack = 'old_trade_road'
    t.level, t.energy, t.montype, t.genindex = 1, 1000, 'Lair', 0
    t.alignment, t.bsdefense, t.followpct = 'chaotic evil', 0, 50
    return monsters.build_monster(t)
end

M.GOBLIN_WARRIOR = fighter {
    id = 'goblin_warrior', name = 'goblin warrior',
    desc = [[Bigger than a goblin has any right to be, in a jerkin sewn with iron rings. Its two knives have
        been sharpened so often that there's not much left of them but the edge.]],
    gender = 'it', exp = 50, maxhp = 60, hpregen = 6,
    ac = 20, dr = 1, magicres = 40, charmlvl = 10, charmres = 60,
    attacks = {
        { name = 'knives', verb = 'slashes', miss_verb = 'slashes at',
          pct = 80, accuracy = 55, min = 2, max = 10, energy = 500 },
        { name = 'leap', verb = 'leaps on', miss_verb = 'leaps at',
          pct = 20, accuracy = 50, min = 3, max = 14, energy = 500 },
    },
    cash = { silver = 10 },
    arrive = '%s lopes in from %s.',
    death = 'The goblin warrior spits at you, misses, and dies.',
    names = { before = { 'scarred', 'snarling', 'wiry' }, keep = true },
}

M.ORC_WARRIOR = fighter {
    id = 'orc_warrior', name = 'orc warrior',
    desc = [[A thick-necked orc in a mail coat, with a black horse on his shield and a heavy, single-edged
        sword. He stands as if somebody had once taught him how.]],
    gender = 'he', exp = 155, maxhp = 85, hpregen = 8,
    ac = 30, dr = 2, magicres = 45, charmlvl = 13, charmres = 65,
    attacks = {
        { name = 'sword', verb = 'hacks', miss_verb = 'hacks at',
          pct = 80, accuracy = 72, min = 3, max = 15, energy = 750 },
        { name = 'cleave', verb = 'brings a heavy sword down on', miss_verb = 'swings a heavy sword at',
          pct = 20, accuracy = 68, min = 5, max = 20, energy = 1000 },
    },
    cash = { silver = 25, gold = 3 },
    arrive = '%s marches in from %s.',
    death = 'The orc warrior goes down on his shield, and doesn\'t get up.',
    names = { before = { 'grim', 'broad', 'one-eyed' }, keep = true },
}

M.ORC_BERSERKER = fighter {
    id = 'orc_berserker', name = 'orc berserker',
    desc = [[A huge orc, bare to the waist, with an axe in each hand. Old bites run up both of his forearms.
        The tooth marks are his own.]],
    gender = 'he', exp = 160, maxhp = 90, hpregen = 9,
    ac = 30, dr = 3, magicres = 45, charmlvl = 13, charmres = 65,
    attacks = {
        { name = 'axes', verb = 'chops', miss_verb = 'chops at',
          pct = 80, accuracy = 70, min = 2, max = 10, energy = 500 },
        { name = 'both', verb = 'buries both axes in', miss_verb = 'swings both axes at',
          pct = 20, accuracy = 65, min = 4, max = 14, energy = 500 },
    },
    cash = { silver = 25, gold = 3 },
    arrive = '%s stamps in from %s, breathing hard.',
    death = 'The orc berserker laughs, takes one more step, and falls on his face.',
    names = { before = { 'huge', 'foaming', 'scarred' }, keep = true },
}

return M
