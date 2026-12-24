-- The Dowager comes up under the boards (design/monsters.md). First the water draws back from the posts, and a round later it all comes in again with
-- her in front of it. Whoever has HELD ON to a post is only wet.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local fight = sm.require('packs.sallow_mere.bosses.fight')
local kinds = sm.require('packs.sallow_mere.monsters.west')
sm.require('packs.sallow_mere.areas.c_stilts')

local EVERY, LOW, HIGH = 6, 60, 95

local fighting = fight.on{ boss = kinds.DOWAGER, room = 'dowagers_hall', round = function(f)
    if f.drawn then
        f.drawn = false
        f:tell('It all comes back at once, with the Dowager in front of it, and every board in the village jumps.', 'yellow')
        for _, p in ipairs(f.players) do
            if f.held[p.name] then
                p:tell('It goes over your head, and past, and you\'re still there, with both arms round a post.', 'green')
            else
                p:tell('It takes you off your feet, and the length of the hall, and there\'s a post at the end of it.', 'red')
                p:damage{ amount = math.random(LOW, HIGH), element = 'water' }
            end
        end
    elseif f:every(EVERY, 4) then
        f.drawn, f.held = true, {}
        f:tell('The water draws back from the posts, without a sound, till you can see the bottom. The Dowager isn\'t there.', 'yellow')
    end
end }

fight.word(fighting, { words = { 'hold' }, things = { on = true, post = true, posts = true, rope = true, ropes = true, tight = true, hold = true, [''] = true }, run = function(f, p)
    if not f.drawn then p:tell('You put your arm through one of the loops. It\'s a good rope. You can\'t fight like this, so you let go again.') return end
    f.held[p.name] = true
    p:tell('You get both arms through the rope, and your cheek against the oak.')
    p:say_room(p.name .. ' grabs hold of a post.')
end })

return { fighting = fighting }
