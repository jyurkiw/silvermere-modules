-- The tribes' casters on the goatpath (design/goatpath.md, section 4), for characters above level 10 and
-- on a par with the black house's dark priest: the goblin shaman, the orc mage, and the orc priest, whose
-- spit leaves a larva behind (larva.lua). Each casts a spell of its own after its blows, and falls quickly.
-- The game has monsters cast at players only,
-- so against another monster (a city guard, say) this file does it. The three are JSON files in monsters/tribes/.
--
-- Returns { GOBLIN_SHAMAN, ORC_MAGE, ORC_PRIEST }.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')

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

M.GOBLIN_SHAMAN = sm.id.monster('goblin_shaman')
M.ORC_MAGE = sm.id.monster('orc_mage')
M.ORC_PRIEST = sm.id.monster('orc_priest')

-- [kind] = { spell, percent of its rounds }, as in `spells` in their files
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
