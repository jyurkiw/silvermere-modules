-- The Long Light comes round (design/monsters.md). The abbot has turned it in on himself, and on whoever's with him. The wheels tick faster, and a round
-- later it's there. SHUT your EYES, as the monks do in every painting in the place. He's healed by it, unless there was somebody with him who couldn't see him.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local fight = sm.require('packs.sallow_mere.bosses.fight')
local kinds = sm.require('packs.sallow_mere.monsters.east')
sm.require('packs.sallow_mere.areas.g_abbey')

local EVERY, LOW, HIGH, HEALS = 6, 80, 125, 90

local fighting = fight.on{ boss = kinds.ABBOT, room = 'the_long_light', round = function(f)
    if f.coming then
        f.coming = false
        f:tell('The Long Light goes across the room like a hand across a slate.', 'yellow')
        local looked = 0
        for _, p in ipairs(f.players) do
            if f.shut[p.name] then
                p:tell('It goes over you, red through your eyelids, and by. You\'ve still got all your edges.', 'green')
            else
                looked = looked + 1
                p:tell('You see it. You see everything, and then it\'s white, and there isn\'t so much of you as there was.', 'red')
                p:damage(math.random(LOW, HIGH))
            end
        end
        if looked > 0 then
            f.m:heal(HEALS * looked)
            f:tell('Abbot Sewell holds out his hands to it. "There," he says. "They saw. I\'m as clean as anybody."', 'yellow')
        else
            f:tell('Abbot Sewell looks round at all the shut eyes. "Won\'t anybody look?" he says.', 'green')
        end
    elseif f:every(EVERY, 3) then
        f.coming, f.shut = true, {}
        f:tell('The brass wheels tick faster under the floor. The white edge of the light starts to come round the wall.', 'yellow')
    end
end }

local EYES = { eyes = true, eye = true }
fight.word(fighting, { words = { 'shut', 'close', 'cover' }, things = EYES, run = function(f, p)
    if not f.coming then p:tell('You shut your eyes. It\'s warm, and somebody hits you with a crook. You open them.') return end
    f.shut[p.name] = true
    p:tell('You shut your eyes, and put your hand over them.')
    p:say_room(p.name .. ' puts a hand over both eyes.')
end })

return { fighting = fighting }
