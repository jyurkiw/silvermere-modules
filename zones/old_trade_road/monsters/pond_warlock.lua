-- The boss of the pond (design/farm.md): a goblin warlock on a giant cane toad. The two of them are one
-- monster, WARLOCK, until it's beaten. Then the toad throws him, and there are two: TOAD, which is what's left
-- to kill, and THROWN, who has about a round to live. How that goes is farm/toad_rider.lua.
--
-- Returns { WARLOCK, TOAD, THROWN, BOLT }.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local monsters = sm.require('packs.commons.commons').at_least(1).monsters
local TOAD_VENOM = sm.require('packs.old_trade_road.toad_venom').VENOM

local M = {}

-- Two bites a round, ridden or not. A bite may carry the toad venom (toad_venom.lua).
local function bites()
    return {
        { name = 'bite', verb = 'bites', miss_verb = 'snaps at',
          pct = 100, accuracy = 55, min = 4, max = 12, energy = 500, hitspell = TOAD_VENOM },
    }
end

-- Plain damage, and a lot of it for somebody of level 8. Most of the time it fizzles (farm/toad_rider.lua).
sm.define.spell {
    id = 'pond_lightning_bolt', like = 30, name = 'lightning bolt', short = 'plbt',
    magic = 'Mon-0', element = 'lightning', minval = 25, maxval = 45, mana = 0,
    abilities = { { name = 'DamageNoArmour', value = 0 } },
}
M.BOLT = sm.id.spell('pond_lightning_bolt')

M.WARLOCK = monsters.build_monster {
    pack = 'old_trade_road',
    id = 'pond_warlock', name = 'goblin bog warlock',
    desc = [[A goblin in a robe three sizes too big for it, up on a cane toad the size of a hay cart. It
        steers with its knees and waves its staff with both hands. The toad looks as if it has had enough.]],
    gender = 'it', alignment = 'chaotic evil',
    -- what it's worth is the toad's to give
    level = 1, exp = 0, maxhp = 100, hpregen = 5, energy = 1000,
    ac = 22, dr = 1, magicres = 50, bsdefense = 0,
    montype = 'Lair', genindex = 0, followpct = 0, charmlvl = 999, charmres = 100,
    attacks = bites(),
    -- tried after the bites, and it costs them nothing, as a war mage's spellstrike
    spells = { { spell = M.BOLT, pct = 45 } },
    arrive = '%s hops in from %s with a goblin on its back!',
    death = 'The goblin bog warlock yanks on the reins once too often. The toad stops, and bucks.',
    greeting = 'The goblin bog warlock shouts, "Bow to me, or be struck down! Struck down in a moment!"',
}

M.TOAD = monsters.build_monster {
    pack = 'old_trade_road',
    id = 'pond_toad', name = 'monstrous cane toad',
    desc = [[A cane toad the size of a hay cart, with a broken saddle hanging under its belly. Now and
        then something inside it kicks.]],
    gender = 'it', alignment = 'chaotic evil',
    level = 1, exp = 1500, maxhp = 60, hpregen = 3, energy = 1000,
    ac = 20, dr = 1, magicres = 40, bsdefense = 0,
    montype = 'Lair', genindex = 0, followpct = 0, charmlvl = 999, charmres = 100,
    attacks = bites(),
    -- the goblin's purse; his weapon is farm/toad_rider.lua's to give
    cash = { gold = 60, silver = 50 },
    arrive = '%s hops in from %s.',
    death = 'The monstrous cane toad rolls over and lets out one long, terrible belch.',
}

M.THROWN = monsters.build_monster {
    pack = 'old_trade_road',
    id = 'thrown_warlock', name = 'thrown goblin warlock',
    desc = [[The goblin, without the toad. It's sitting in the mud with its hat over its eyes, feeling
        about for its staff.]],
    gender = 'it', alignment = 'neutral',
    -- enough that a spell meant for the toad doesn't spoil the toad's dinner
    level = 1, exp = 0, maxhp = 150, hpregen = 0, energy = 1000,
    ac = 0, dr = 0, magicres = 50, bsdefense = 0,
    montype = 'Lair', genindex = 0, followpct = 0, charmlvl = 999, charmres = 100,
    death = 'The toad\'s tongue shoots out. The goblin goes in hat first, whole, with a very short scream.',
}

return M
