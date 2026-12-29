-- The Grey Dam fights for her whelps, and heals while she has one (design/monsters.md): three to begin with, and two more out of the straw
-- when she's half dead.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local fight = sm.require('packs.west_wood.bosses.fight')
sm.require('packs.west_wood.areas.wolf')

local HEALS = 28      -- hit points a round for each whelp

fight.on{ boss = sm.id.monster('grey_dam'), room = 'dams_den', round = function(f)
    if f:once('whelps') then
        local n = 3 - f:count(sm.id.monster('dam_whelp'))
        if n > 0 then f:call(sm.id.monster('dam_whelp'), n) end
        f:tell('Three half-grown whelps come out from behind the Grey Dam, and stand where she stands.', 'yellow')
        return
    end
    if f:below(0.5) and f:once('more') then
        f:call(sm.id.monster('dam_whelp'), 2)
        f:tell('The Grey Dam makes a small noise, not at you. The straw heaves, and two more whelps come out of it.', 'yellow')
    end
    local n = f:count(sm.id.monster('dam_whelp'))
    if n > 0 and f.m.hp < f.m.maxhp then
        f.m:heal(HEALS * n)
        if f:every(3) then f:tell('The Grey Dam looks round at her whelps, and gets up again as if nothing had touched her.') end
    end
end }

return true
