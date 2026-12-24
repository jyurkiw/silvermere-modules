-- The Bootlace King shakes himself (design/monsters.md). The caps tremble first, and then the dust comes down, and it's poison to anybody who
-- didn't HOLD their BREATH. A dead soldier outside has written it on the floor.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local fight = sm.require('packs.west_wood.bosses.fight')
local kinds = sm.require('packs.west_wood.monsters.roots')
sm.require('packs.west_wood.areas.roots')

local EVERY, LOW, HIGH = 6, 45, 75

local fighting = fight.on{ boss = kinds.LACE_KING, room = 'kings_hall', round = function(f)
    if f.shaking then
        f.shaking = false
        f:tell('The Bootlace King shakes. The dust comes down off every tier at once, yellow and slow, till you can\'t see your hands.', 'yellow')
        for _, p in ipairs(f.players) do
            if f.held[p.name] then
                p:tell('You hold your breath till your ears ring, and it settles on you, and does nothing.', 'green')
            else
                p:tell('You breathe it in. It\'s sweet. Something in your chest begins to put out threads.', 'red')
                p:damage{ amount = math.random(LOW, HIGH), element = 'poison' }
            end
        end
    elseif f:every(EVERY, 4) then
        f.shaking, f.held = true, {}
        f:tell('All up the hall, from the top tier down, the caps begin to tremble.', 'yellow')
    end
end }

sm.command{ word = 'hold', min = 4, run = function(p, words)
    if (words[#words] or ''):lower() ~= 'breath' then return false end
    local f = fighting()
    if f and f.shaking and p.map == f.m.map and p.room == f.m.room then
        f.held[p.name] = true
        p:tell('You fill your chest, and shut your mouth.')
        p:say_room(p.name .. ' takes a breath, and holds it.')
    else
        p:tell('You hold your breath for a bit. Then you let it go.')
    end
end }

return { fighting = fighting }
