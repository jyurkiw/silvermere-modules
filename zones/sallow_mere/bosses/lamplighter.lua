-- The Lamplighter lights lamps round himself (design/monsters.md): each one alight, up to four, gives him back hit points every round. Anybody can DOUSE
-- one, and he lights another after a while.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local fight = sm.require('packs.sallow_mere.bosses.fight')
local kinds = sm.require('packs.sallow_mere.monsters.west')
sm.require('packs.sallow_mere.areas.b_reeds')

local HEALS, MOST, LIGHTS = 14, 4, 3      -- hit points a round for each lamp; lamps; rounds between two of them
local COUNT = { 'one lamp', 'two lamps', 'three lamps', 'four lamps' }

local fighting = fight.on{ boss = kinds.LAMPLIGHTER, room = 'last_lamp', round = function(f)
    f.lamps = f.lamps or 0
    if f:every(LIGHTS, 2) and f.lamps < MOST then
        f.lamps = f.lamps + 1
        f:tell(('The Lamplighter reaches up with his pole, and there\'s another lamp. There are %s alight round him now.'):format(COUNT[f.lamps]):gsub('are one', 'is one'), 'yellow')
    end
    if f.lamps > 0 and f.m.hp < f.m.maxhp then
        f.m:heal(HEALS * f.lamps)
        if f:every(4) then f:tell('He steps back into the light, and the holes you\'ve made in him close up, yellow.') end
    end
end }

fight.word(fighting, { words = { 'douse', 'extinguish' }, things = { lamp = true, lamps = true, light = true, douse = true, [''] = true }, run = function(f, p)
    if (f.lamps or 0) == 0 then p:tell('There isn\'t one lit. He\'s reaching up.') return end
    f.lamps = f.lamps - 1
    p:tell('You get your hand round the flame, and shut it. It hurts less than you\'d think. It was hardly there.', 'green')
    p:say_room(p.name .. ' puts out one of the lamps.')
end })

return { fighting = fighting }
