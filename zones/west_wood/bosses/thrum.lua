-- The Thrum winds somebody up in silk (design/monsters.md). They can't walk or strike, it draws tighter every round, and she feeds along the
-- thread. Somebody else can CUT them loose. By themselves they can STRUGGLE, which hurts, and doesn't always work.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local fight = sm.require('packs.west_wood.bosses.fight')
local kinds = sm.require('packs.west_wood.monsters.hollows')
local SILK = sm.require('packs.west_wood.spells').SILK_HOLD
sm.require('packs.west_wood.areas.hollows')

local EVERY, FEEDS, SLIPS = 6, 12, 40   -- rounds between two; damage a round; the chance in a hundred that a struggle works

local function loose(f, p)
    f.wound = nil
    if p:has_spell(SILK) then p:end_spell(SILK) end
end

local fighting = fight.on{ boss = kinds.THRUM, room = 'the_loom', round = function(f)
    if f.wound then
        local p
        for _, x in ipairs(f.players) do if x.name == f.wound then p = x end end
        if not p then f.wound = nil return end
        if not p:has_spell(SILK) then f.m:cast(SILK, p) end
        p:tell('The silk draws tighter. You can feel your own pulse in it, and so can she.', 'red')
        p:damage(FEEDS)
        f.m:heal(FEEDS)
    elseif f:every(EVERY, 3) then
        local p = f:one()
        f.m:cast(SILK, p)
        if not p:has_spell(SILK) then return end
        f.wound = p.name
        p:tell('Grey loops drop over your head, and go round, and round, and you\'re off your feet. You can STRUGGLE.', 'red')
        sm.room.tell(f.m.map, f.m.room, ('The Thrum winds %s in grey silk, turning them over like a bobbin. A blade might CUT it.'):format(p.name),
            'yellow', { except = p })
    end
end }

sm.command{ word = 'cut', min = 3, run = function(p, words)
    local f = fighting()
    if not (f and f.wound and p.map == f.m.map and p.room == f.m.room) then return false end
    if p.name == f.wound then p:tell('You can\'t get your arm to it. You can only STRUGGLE.') return end
    if p:has_spell(SILK) then return false end
    if (p.weapon or 0) == 0 then p:tell('You\'d want something in your hand to cut it with.') return end
    for _, x in ipairs(f.players) do
        if x.name == f.wound then
            loose(f, x)
            x:tell(p.name .. ' cuts you down, and the silk falls off you in rings.', 'green')
            sm.room.tell(p.map, p.room, ('%s cuts %s loose from the silk.'):format(p.name, x.name), nil, { except = { p, x } })
        end
    end
    p:tell('You get the edge under a loop and saw. It parts with a note like a harp string.', 'green')
end }

sm.command{ word = 'struggle', min = 5, run = function(p)
    local f = fighting()
    if not (f and f.wound == p.name) then return false end
    local now = sm.now()
    if f.tried and now < f.tried + 4 then p:tell('You\'ve no breath for it yet.') return end
    f.tried = now
    if math.random(100) <= SLIPS then
        loose(f, p)
        p:tell('Something gives, and it isn\'t you. You\'re out, and leave a good deal of skin behind.', 'green')
        p:say_room(p.name .. ' tears loose from the silk.')
    else
        p:tell('It only pulls tighter.', 'red')
    end
    p:damage(math.max(1, p.maxhp // 20))
end }

return { fighting = fighting }
