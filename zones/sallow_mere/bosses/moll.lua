-- Moll Dravitt throws lamp oil, and then a light (design/monsters.md). Whoever's burning burns until they ROLL, or somebody else DOUSEs them. At two
-- thirds and at one third she whistles, and two of her people come up the stair.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local fight = sm.require('packs.sallow_mere.bosses.fight')
sm.require('packs.sallow_mere.areas.d_holms')

local EVERY, BURNS, LASTS = 5, 30, 6

local fighting = fight.on{ boss = sm.id.monster('moll_dravitt'), room = 'molls_room', round = function(f)
    f.alight = f.alight or {}
    for _, p in ipairs(f.players) do
        local left = f.alight[p.name]
        if left then
            p:tell('You\'re burning.', 'red')
            p:damage{ amount = BURNS, element = 'fire' }
            f.alight[p.name] = left > 1 and left - 1 or nil
        end
    end
    for _, at in ipairs{ 0.66, 0.33 } do
        if f:below(at) and f:once(at) then
            f:tell('Moll Dravitt puts two fingers in her mouth, and whistles. There are boots on the red carpet.', 'yellow')
            f:call(sm.id.monster('sallow_mere_monsters:wet_trader'), 1)
            f:call(sm.id.monster('sallow_mere_monsters:holm_archer'), 1)
            return
        end
    end
    if f:every(EVERY, 3) then
        local p = f:one()
        f.alight[p.name] = LASTS
        p:tell('Moll Dravitt kicks a barrel over at your feet. "Sorry, love," she says, and drops the lamp. You\'re alight!', 'red')
        sm.room.tell(f.m.map, f.m.room, ('Moll Dravitt kicks over a barrel, and drops a lamp in it. %s is on fire!'):format(p.name), 'yellow', { except = p })
    end
end }

fight.word(fighting, { words = { 'roll' }, run = function(f, p)
    if not (f.alight or {})[p.name] then p:tell('You roll across the sand and get up again. It\'s a way to get about.') return end
    f.alight[p.name] = nil
    p:tell('You go down on the sanded floor, and roll, and roll, and it\'s out.', 'green')
    p:say_room(p.name .. ' rolls on the floor till the fire\'s out.')
end })
fight.word(fighting, { words = { 'douse' }, run = function(f, p, thing)
    for _, o in ipairs(f.players) do
        if (f.alight or {})[o.name] and (thing == '' or thing == 'douse' or o.name:lower():find(thing, 1, true) == 1) then
            f.alight[o.name] = nil
            o:tell(('%s throws a coat over you, and sits on it. You\'re out.'):format(p.name), 'green')
            p:tell(('You throw a coat over %s, and sit on it.'):format(o.name), 'green')
            return
        end
    end
    p:tell('Nobody\'s alight. It\'s early yet.')
end })

return { fighting = fighting }
