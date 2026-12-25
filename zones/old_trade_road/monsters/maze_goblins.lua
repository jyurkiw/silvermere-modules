-- The corn maze's goblins (design/corn_maze.md, section 10), for characters of level 10 to 12. The
-- tribesman, huntsman and rustler have the farm's names and are monsters of their own: the farm's
-- keep their strength and their coins. The warlock is only here.
--
-- They're a monster group of their own, which no stock monster or room uses, so none of them
-- turns up anywhere else and none wanders out onto the farm. The huntsman and the rustler spawn
-- all over the maze (genindex 1); the tribesman and the warlock only in the camps.
--
-- Returns { TRIBESMAN, HUNTSMAN, RUSTLER, WARLOCK, GROUP }.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local monsters = sm.require('packs.commons.commons').at_least(1).monsters

local M = { GROUP = 'Group30' }

-- up to 2 gold each, in place of the farm's copper and silver
local COINS = { gold = 2 }

-- the farm's tribesman, but for his coins, and he hits as hard as the maze needs
M.TRIBESMAN = monsters.build_monster {
    pack = 'old_trade_road',
    id = 'maze_goblin_tribesman', name = 'goblin tribesman',
    desc = [[A wiry goblin in patchwork hide armor, armed with a crude spear.]],
    gender = 'it', alignment = 'chaotic evil',
    level = 3, exp = 28, maxhp = 45, hpregen = 3, energy = 1000,
    ac = 22, dr = 1, bsdefense = 0,
    montype = M.GROUP, followpct = 40,
    attacks = {
        { name = 'stab', verb = 'stabs', miss_verb = 'lunges at',
          pct = 80, accuracy = 75, min = 4, max = 13, energy = 350 },
        { name = 'throw', verb = 'throws offal at',
          pct = 20, accuracy = 54, min = 1, max = 7, energy = 200 },
    },
    cash = COINS,
    arrive = '%s arrives from %s.',
    death = 'The goblin tribesman collapses into a heap and expires!',
    names = { before = { 'small', 'cowardly', 'greasy' }, keep = true },
    greeting = 'The goblin tribesman grins at you and says, "I\'ll take your coin, and your life!"',
}

M.HUNTSMAN = monsters.build_monster {
    pack = 'old_trade_road',
    id = 'maze_goblin_huntsman', name = 'goblin huntsman',
    desc = [[A lean old goblin with a boar spear, its face and arms striped with mud and corn silk. It has
        the scars of a good many hunts, and has walked away from all of them.]],
    gender = 'it', alignment = 'chaotic evil',
    level = 6, exp = 28, maxhp = 65, hpregen = 5, energy = 1000,
    ac = 32, dr = 1, bsdefense = 0,
    montype = M.GROUP, genindex = 1, followpct = 60,
    attacks = {
        { name = 'spear', verb = 'spears', miss_verb = 'jabs a boar spear at',
          pct = 75, accuracy = 95, min = 6, max = 18, energy = 500 },
        { name = 'javelin', verb = 'hurls a javelin into', miss_verb = 'hurls a javelin at',
          pct = 25, accuracy = 90, min = 8, max = 16, energy = 450 },
    },
    cash = COINS,
    arrive = '%s slips out of the corn from %s.',
    death = 'The goblin huntsman drops its spear and goes down among the broken stalks!',
    names = { before = { 'lean', 'scarred', 'mud-striped' }, keep = true },
    greeting = 'The goblin huntsman lays a finger on its lips and listens to the corn.',
}

M.RUSTLER = monsters.build_monster {
    pack = 'old_trade_road',
    id = 'maze_goblin_rustler', name = 'goblin rustler',
    desc = [[A great slab of a goblin in a coat of raw bull hide, a skinning knife in one fist and a cattle
        goad in the other. Its nose has been broken so often it points at its ear.]],
    gender = 'it', alignment = 'chaotic evil',
    level = 9, exp = 28, maxhp = 90, hpregen = 6, energy = 1000,
    ac = 40, dr = 3, bsdefense = 0,
    montype = M.GROUP, genindex = 1, followpct = 60,
    attacks = {
        { name = 'knife', verb = 'slashes', miss_verb = 'slashes at',
          pct = 70, accuracy = 105, min = 8, max = 23, energy = 450 },
        { name = 'goad', verb = 'jabs a cattle goad into', miss_verb = 'jabs a cattle goad at',
          pct = 30, accuracy = 100, min = 10, max = 28, energy = 600 },
    },
    cash = COINS,
    arrive = '%s shoulders through the corn from %s.',
    death = 'The goblin rustler topples over backwards and takes a row of corn with it!',
    names = { before = { 'thickset', 'bloody', 'broken-nosed' }, keep = true },
    greeting = 'The goblin rustler growls, "Seen a bull? Big one? Smells of beer?"',
}

-- The mage's stock lightning bolt at about level 10. A monster's listed spell is cast at one player
-- at level 0, which would make the stock one much weaker, so this is a copy with the damage in it:
-- 16 to 32, changed by the target's magic resistance (DamageArmour) as the stock one is.
local MAGIC_MISSILE = 1
sm.define.spell {
    id = 'warlock_lightning_bolt', like = MAGIC_MISSILE, name = 'lightning bolt', short = 'wlbt',
    magic = 'Mon-0', element = 'lightning', minval = 16, maxval = 32, mana = 0,
    abilities = { { name = 'DamageArmour', value = 0 } },
}

M.WARLOCK = monsters.build_monster {
    pack = 'old_trade_road',
    id = 'goblin_warlock', name = 'goblin warlock',
    desc = [[A stooped goblin in a mantle of crow feathers, blue sparks jumping between its long
        fingernails. It keeps the others between itself and you.]],
    gender = 'it', alignment = 'chaotic evil',
    level = 7, exp = 28, maxhp = 60, hpregen = 4, energy = 1000,
    ac = 20, dr = 1, magicres = 60, bsdefense = 0,
    montype = M.GROUP, followpct = 60,
    attacks = {
        { name = 'staff', verb = 'cracks', miss_verb = 'swings a staff at',
          pct = 100, accuracy = 84, min = 4, max = 15, energy = 1000 },
    },
    spells = { { spell = sm.id.spell('warlock_lightning_bolt'), pct = 17 } },
    -- the tribesmen step in for it: attack it, or cast at it, with one in the room, and he takes
    -- it. The game's own rule, the one that has bandits guard their warlocks
    abilities = { { name = 'Guarded', value = M.TRIBESMAN } },
    cash = COINS,
    arrive = '%s creeps in from %s, crackling.',
    death = 'The goblin warlock shrieks, and the sparks run up its arms and go out.',
    names = { before = { 'stooped', 'crackling', 'feathered' }, keep = true },
    greeting = 'The goblin warlock clicks its nails together. A spark jumps. "Closer," it says.',
}

return M
