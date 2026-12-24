-- The Black-Back goes up (design/monsters.md), till she's a speck, and a round later comes down with her wings shut. The moot bell's as big as a hut, and
-- its mouth's open: whoever has got under it only hears her.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local fight = sm.require('packs.sallow_mere.bosses.fight')
local kinds = sm.require('packs.sallow_mere.monsters.town')
sm.require('packs.sallow_mere.areas.e_roofs')

local EVERY, LOW, HIGH = 6, 65, 100

local fighting = fight.on{ boss = kinds.BLACKBACK, room = 'moot_roof', round = function(f)
    if f.up then
        f.up = false
        f:tell('There\'s a whistle, going down the scale, and then the whole roof jumps.', 'yellow')
        for _, p in ipairs(f.players) do
            if f.under[p.name] then
                p:tell('The bell says one enormous word, with you in its mouth. When you can see again, you\'re all there.', 'green')
            else
                p:tell('She hits you with everything she has, from a very long way up.', 'red')
                p:damage{ amount = math.random(LOW, HIGH) }
            end
        end
    elseif f:every(EVERY, 4) then
        f.up, f.under = true, {}
        f:tell('The Black-Back lets go of the roof, and goes up, and up, till she\'s a speck. The speck stops.', 'yellow')
    end
end }

fight.word(fighting, { words = { 'get', 'hide', 'crawl', 'duck', 'stand', 'climb' }, things = { bell = true, under = true, underneath = true, inside = true }, run = function(f, p)
    if not f.up then p:tell('You put your head in under the bell. It\'s black in there, and there isn\'t room to swing anything. You come out again.') return end
    f.under[p.name] = true
    p:tell('You dive in under the lip of the bell, and pull your feet in after you.')
    p:say_room(p.name .. ' dives in under the bell.')
end })

return { fighting = fighting }
