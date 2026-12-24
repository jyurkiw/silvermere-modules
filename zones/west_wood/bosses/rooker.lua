-- Gib Rooker has a horn, and blows it twice: at two thirds of his hit points and at one third (design/monsters.md).

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local fight = sm.require('packs.west_wood.bosses.fight')
local kinds = sm.require('packs.west_wood.monsters.rides')
local ROOKER = sm.require('packs.west_wood.monsters.rooker')
sm.require('packs.west_wood.areas.rides')

fight.on{ boss = ROOKER, room = 'rookers_chair', round = function(f)
    for i, share in ipairs{ 0.66, 0.33 } do
        if f:below(share) and f:once(i) then
            f:tell('Gib Rooker gets his horn to his mouth. It makes a noise like a cow in a well, and boots come running up the lane.', 'yellow')
            f:call(kinds.WOODKERN, 1)
            f:call(kinds.KERN_ARCHER, 1)
            return
        end
    end
end }

return true
