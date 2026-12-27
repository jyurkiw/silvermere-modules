-- The silvered weapons Aldous Pell sells (design/trade_town.md, section 3, "What it sells") do 2 more damage to
-- the undead: every item tagged 'silvered' does. They're JSON files in items/tower/, with the rest of what's his.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')

local SILVER = 2
sm.on('damage_roll', function(attacker, defender, r)
    -- a player's blow: only they have a weapon's number
    if not defender.undead or (attacker.weapon or 0) == 0 then return end
    if sm.item(attacker.weapon):has_tag('silvered') then r.damage = r.damage + SILVER end
end)
