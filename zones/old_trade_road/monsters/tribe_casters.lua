-- The tribes' casters on the goatpath (design/goatpath.md, section 4), for characters above level 10 and
-- on a par with the black house's dark priest: the goblin shaman, the orc mage, and the orc priest, whose
-- spit leaves a larva behind (larva.lua). Each casts a spell of its own after its blows, and falls quickly.
-- The game has monsters cast at players only, so against another monster (a city guard, say) this file does it.
--
-- Returns { GOBLIN_SHAMAN, ORC_MAGE, ORC_PRIEST }.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local monsters = sm.require('packs.commons.commons').at_least(1).monsters
local LARVA = sm.require('packs.old_trade_road.larva').LARVA

local M = {}

-- A damage spell at one player, like magic missile (stock 1), in the Monster school: no player can learn
-- it. A monster casts it at level 0, so its damage is as written here. `at_you` and `at_other` are what
-- the player and the room see.
local function spell(id, name, short, element, min, max, at_you, at_other)
    sm.define.message { id = id .. '_cast', texts = { 'You cast %s at %s for %d damage!', at_you, at_other } }
    sm.define.spell {
        id = id, like = 1, name = name, short = short, magic = 'Mon-0', element = element,
        msgnum = sm.id.message(id .. '_cast'), minval = min, maxval = max, mana = 0,
        abilities = { { name = 'DamageNoArmour', value = 0 } },
    }
    return sm.id.spell(id)
end

local HEX = spell('goblin_hex', 'hex', 'ghex', nil, 4, 14,
    '%s spits a %s at you for %d damage!', '%s spits a %s at %s for %s damage!')
local FIRE_BOLT = spell('orc_fire_bolt', 'fire bolt', 'ofbl', 'hot', 6, 18,
    '%s throws a %s at you for %d damage!', '%s throws a %s at %s for %s damage!')
local DARK_PRAYER = spell('orc_dark_prayer', 'dark prayer', 'odpr', nil, 4, 14,
    '%s gurgles a %s at you for %d damage!', '%s gurgles a %s at %s for %s damage!')

-- What they all have in common. Lair: they stay where they're put, unless they're following someone.
local function caster(t)
    t.pack = 'old_trade_road'
    t.level, t.energy, t.montype, t.genindex = 1, 1000, 'Lair', 0
    t.alignment, t.bsdefense, t.followpct = 'chaotic evil', 0, 50
    t.exp, t.magicres, t.charmlvl, t.charmres = 150, 45, 10, 70
    t.cash = { silver = 25, gold = 3 }
    return monsters.build_monster(t)
end

M.GOBLIN_SHAMAN = caster {
    id = 'goblin_shaman', name = 'goblin shaman',
    desc = [[An old goblin under a goat's skull, hung with teeth and little bells that don't ring. It talks the
        whole time, and not to you.]],
    gender = 'it', maxhp = 70, hpregen = 7, ac = 15, dr = 1,
    attacks = {
        { name = 'stick', verb = 'raps', miss_verb = 'shakes a stick at',
          pct = 100, accuracy = 40, min = 2, max = 8, energy = 1000 },
    },
    spells = { { spell = HEX, pct = 45 } },
    arrive = '%s jangles in from %s.',
    death = 'The goblin shaman\'s bells ring, once, and it dies.',
    names = { before = { 'old', 'muttering', 'crooked' }, keep = true },
}

M.ORC_MAGE = caster {
    id = 'orc_mage', name = 'orc mage',
    desc = [[A lean orc in a scorched robe that was cut for a human. His fingertips are burnt black, and he
        looks pleased about it.]],
    gender = 'he', maxhp = 65, hpregen = 6, ac = 10, dr = 0,
    attacks = {
        { name = 'staff', verb = 'jabs', miss_verb = 'jabs a staff at',
          pct = 100, accuracy = 35, min = 2, max = 7, energy = 1000 },
    },
    spells = { { spell = FIRE_BOLT, pct = 50 } },
    arrive = '%s walks in from %s, trailing smoke.',
    death = 'The orc mage goes out like a lamp.',
    names = { before = { 'lean', 'scorched', 'smirking' }, keep = true },
}

M.ORC_PRIEST = caster {
    id = 'orc_priest', name = 'orc priest',
    desc = [[This gaunt orc was a priest of something else once. Its skin has gone grey and wet, and shapes
        like tentacles coil slowly underneath, as though they were looking for a way out. It smiles at
        you, and something behind its teeth moves.]],
    gender = 'it', maxhp = 75, hpregen = 8, ac = 10, dr = 1,
    attacks = {
        { name = 'claws', verb = 'claws', miss_verb = 'claws at',
          pct = 95, accuracy = 40, min = 3, max = 12, energy = 1000 },
        { name = 'spit', verb = 'spits a strange larva at', pct = 5, accuracy = 80, min = 3, max = 6,
          energy = 1000, hitspell = LARVA },
    },
    spells = { { spell = DARK_PRAYER, pct = 40 } },
    arrive = '%s drifts in from %s, dripping.',
    death = 'The orc priest splits along an old seam, and what was inside dies a moment later.',
    names = { before = { 'gaunt', 'grey', 'smiling' }, keep = true },
}

-- [kind] = { spell, percent of its rounds }, as in `spells` above
local AT_MONSTERS = {
    [M.GOBLIN_SHAMAN] = { HEX, 45 }, [M.ORC_MAGE] = { FIRE_BOLT, 50 }, [M.ORC_PRIEST] = { DARK_PRAYER, 40 },
}

-- Each of them strikes one blow a round, so this is once a round. A player has a class, a monster doesn't.
sm.on('hit_roll', function(attacker, defender)
    if attacker.class ~= nil or defender.class ~= nil then return end
    local own = AT_MONSTERS[attacker.number]
    if not own or math.random(100) > own[2] then return end
    -- no spell can be cast inside a blow
    sm.after_blow(function() attacker:cast(own[1], defender, 0) end)
end)

return M
