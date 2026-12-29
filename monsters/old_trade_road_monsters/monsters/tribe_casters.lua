-- The tribes' casters on the goatpath (zones/old_trade_road/design/goatpath.md, section 4), for characters above level 10 and
-- on a par with the black house's dark priest: the goblin shaman, the orc mage, and the orc priest, whose
-- spit leaves a larva behind (larva.lua). Each casts a spell of its own after its blows, and falls quickly.
-- The game has monsters cast at players only, so against another monster (a city guard, say) this file does it.
-- The three are JSON files in monsters/tribes/, and their spells in spells/tribes/.
--
-- Returns { GOBLIN_SHAMAN, ORC_MAGE, ORC_PRIEST }.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')

local M = {}

local HEX, FIRE_BOLT = sm.id.spell('goblin_hex'), sm.id.spell('orc_fire_bolt')
local DARK_PRAYER = sm.id.spell('orc_dark_prayer')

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
