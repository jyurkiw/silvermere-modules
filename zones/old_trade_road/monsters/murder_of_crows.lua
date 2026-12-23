-- Murder of crows (design/corn_maze.md, section 10): the corn maze's bigger cousin of the farm's murder of
-- ravens, fighting as it does and blinding as it does. It lives all over the maze, and the scarecrows call
-- it down (monsters/scarecrow.lua).

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local monsters = sm.require('packs.commons.commons').at_least(1).monsters
local BLIND = sm.require('packs.old_trade_road.farm.afflictions').BLIND
local GROUP = sm.require('packs.old_trade_road.monsters.maze_goblins').GROUP

return monsters.build_monster {
    pack = 'old_trade_road',
    id = 'murder_of_crows', name = 'murder of crows',
    desc = [[Hundreds of crows, fat on something other than corn, turning over the stalks like smoke. The
        noise is enough to make you duck, and then they all go quiet at once.]],
    gender = 'it', alignment = 'chaotic evil',
    level = 1, exp = 425, maxhp = 180, hpregen = 8, energy = 1000,
    ac = 8, dr = 0, magicres = 50, bsdefense = 0,
    montype = GROUP, genindex = 1, followpct = 40, charmlvl = 20, charmres = 70,
    attacks = {
        -- 3 attacks a round, 3, and then 4, as the ravens
        { name = 'peck', verb = 'pecks', miss_verb = 'swirls around',
          pct = 60, accuracy = 140, min = 3, max = 8, energy = 300, hitspell = BLIND },
        { name = 'claw', verb = 'claws', miss_verb = 'flaps at',
          pct = 40, accuracy = 140, min = 3, max = 8, energy = 300, hitspell = BLIND },
    },
    arrive = '%s comes down out of the sky from %s, screaming.',
    death = 'The crows go up all together with one last scream, and leave a black rain of feathers.',
    names = { before = { 'screaming', 'wheeling', 'blood-beaked' }, keep = true },
}
