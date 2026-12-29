-- Father Yew takes it out of the others (design/monsters.md): askers kneel by him, and when he's hurt he lays a hand on one, and stands up
-- straighter. Three are there to begin with, and two more come when he's half dead.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local fight = sm.require('packs.west_wood.bosses.fight')
sm.require('packs.west_wood.areas.ring')

local EVERY, DRINKS = 5, 240

fight.on{ boss = sm.id.monster('father_yew'), room = 'listening_yew', round = function(f)
    if f:once('kneel') then
        local n = 3 - f:count(sm.id.monster('west_wood_monsters:asker'))
        if n > 0 then f:call(sm.id.monster('west_wood_monsters:asker'), n) end
        f:tell('"Hush," says Father Yew, and the askers who were kneeling along the wall get up.', 'yellow')
        return
    end
    if f:below(0.5) and f:once('more') then
        f:call(sm.id.monster('west_wood_monsters:asker'), 2)
        f:tell('"They\'re only the other side," says Father Yew. "Can\'t you hear them?" Two more askers come in under the yew.', 'yellow')
    end
    if f:every(EVERY) and f:below(0.85) then
        local a = f:of(sm.id.monster('west_wood_monsters:asker'))[1]
        if a then
            a:despawn('father yew')
            f.m:heal(DRINKS)
            f:tell('Father Yew lays his hand on an asker\'s head, kindly. The asker kneels, and goes grey, and is a robe. The old man stands up straighter.', 'red')
        end
    end
end }

return true
