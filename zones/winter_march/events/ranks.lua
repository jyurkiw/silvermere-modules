-- The night the ranks march (design/events.md, 1): five companies of those who've lost their names fall in by themselves, and march south down the Marshal's
-- road, to go home. They can't have that. There's one road out of here, and Ysolde Merrin is standing in it.
--
-- They can be fought. Or they can be stopped as Brannock Tew teaches it: by calling the company that's on its pennon, waiting a breath, and saying HALT.

local sm = sm or require('tools.mock_sm.mock_sm')
local events = sm.require('packs.events.events')
local kit = sm.require('packs.winter_march.kit')
local pay = sm.require('packs.winter_march.events.pay')
local way_in = sm.require('packs.winter_march.story.way_in')
sm.require('packs.winter_march.areas.c_field')
sm.require('packs.winter_march.monsters.h_country')

local ID, MAP = 'march_ranks', kit.zone.map
local COMPANIES, THROUGH, SHUT = 5, 3, 600       -- how many march; how many must get by to lose it; seconds the pass is shut then
local EVERY = 3                                  -- long ticks from one to the next
local SOON, LATE = 2, 7                          -- seconds after its number that a company will take the HALT
local NAMES = { 'first', 'second', 'third', 'fourth', 'fifth' }
local EXP = 500000

local MAN, SERJEANT = sm.id.monster('marching_man'), sm.id.monster('marching_serjeant')
pay.kinds(ID, { 'marching_man', 'marching_serjeant' })
local function room(id) return { map = MAP, room = kit.zone:room(id) } end

local function over(ev) return ev.data.sent == COMPANIES and #ev:bands() == 0 end

events.define{
    id = ID, name = 'The night the ranks march',
    when = { every = { 240, 480 }, first = { 60, 200 }, players = 1 },
    limit = 60, monsters = 20, first = 'falling_in',
    stages = {
        falling_in = {
            enter = function(ev)
                ev.data.sent, ev.data.through = 0, 0
                ev:say({ map = MAP }, 'Out on the field a drum has begun. It\'s all by itself, and then it isn\'t. Somebody shouts a word that you can\'t make out, and a great many feet answer it.', 'yellow')
            end,
            tick = function(ev)
                if ev.stage_ticks >= 2 then ev:go('marching') end
            end,
        },
        marching = {
            tick = function(ev)
                if ev.data.sent < COMPANIES and (ev.stage_ticks - 1) % EVERY == 0 then
                    ev.data.sent = ev.data.sent + 1
                    ev:band('company', { SERJEANT, MAN, MAN, MAN }, { number = ev.data.sent })
                elseif over(ev) then
                    ev:finish('won')
                end
            end,
        },
    },
    bands = { company = {
        route = { room('field_head'), room('field_edge') }, pace = 18,
        arrive = 'Boots, all together. A company comes on down the road from %s, with a pennon in front, and something on the PENNON under the ice.', leave = 'The company goes on to %s. They don\'t look at you. They\'re looking at home.',
        arrived = function(ev, band)
            ev.data.through = ev.data.through + 1
            band:dismiss()
            ev:say({ map = MAP }, 'All the snow in the pass gives a groan, like a door with somebody\'s shoulder to it.', 'red')
            if ev.data.through >= THROUGH then ev:finish('lost') end
        end,
    } },
    finish = function(ev, how)
        if how == 'won' then
            ev:say({ map = MAP }, 'The drum stops. In a while you hear a voice from the chapel, very hoarse, going back over the page.', 'green')
            pay.everybody(ev, EXP, 'You go back along the road. Somebody\'s hung a lantern on every post.')
        elseif how == 'lost' then
            way_in.shut(SHUT)
            ev:say({ map = MAP }, 'They\'ve got to the snow. They lean on it, with their faces against it, and they knock. The pass is shut, and it won\'t be opened to anyone till they\'ve been made to stop.', 'red')
        end
    end,
}

-- ---------------------------------------------------------------- the word of command

local function company_here(p)
    local ev = events.running(ID)
    if not ev or p.map ~= MAP then return end
    for _, b in ipairs(ev:bands('company')) do
        local map, r = b:where()
        if map == p.map and r == p.room then return ev, b end
    end
end

local function stumble(p, line)
    p:tell(line, 'red')
    p:damage{ amount = math.max(1, p.maxhp // 10), element = 'normal' }
end

for n, name in ipairs(NAMES) do
    sm.command{ word = name, min = #name, run = function(p, words)
        if (words[1] or ''):lower():sub(1, 4) ~= 'comp' then return false end
        local ev, band = company_here(p)
        if not ev then return false end
        p:say_room(('"%s COMPANY!" shouts %s.'):format(name:upper(), p.name))
        if band.data.number ~= n then return stumble(p, 'It isn\'t their number. They don\'t so much as turn their heads. They go over you.') end
        sm.session(p).called = { band = n, at = sm.now() }
        p:tell('Forty heads come up. The step falters. They\'re listening.', 'cyan')
    end }
end

sm.command{ word = 'halt', min = 4, run = function(p)
    local ev, band = company_here(p)
    if not ev then return false end
    local s = sm.session(p)
    local called = s.called
    s.called = nil
    p:say_room(('"HALT!" shouts %s.'):format(p.name))
    if not called or called.band ~= band.data.number then return stumble(p, 'Halt who? They haven\'t been spoken to. They keep on coming, and you\'re in the way.') end
    local waited = sm.now() - called.at
    if waited < SOON then return stumble(p, 'It\'s too quick. Half of them stop, and the other half don\'t, and it all comes down on top of you.') end
    if waited > LATE then return stumble(p, 'It\'s too late. They\'ve forgotten that anybody spoke.') end
    sm.room.tell(p.map, p.room, 'One, two. The whole company stops, on the same foot. It\'s so quiet that your ears ring. The serjeant turns about. He looks at the pennon, and rubs the ice off it with his sleeve, and reads what it says; and then he takes them back.', 'green')
    for _, q in ipairs(kit.party(p)) do ev:credit(q, 3) end
    band:dismiss()
    if over(ev) then ev:finish('won') end
end }

for _, word in ipairs{ 'look', 'read' } do
    sm.command{ word = word, min = word == 'look' and 1 or 4, run = function(p, words)
        local ask = false
        for _, w in ipairs(words) do ask = ask or w:lower():sub(1, 6) == 'pennon' end
        local ev, band = company_here(p)
        if not ask or not ev then return false end
        p:tell(('You can just make it out: %s COMPANY.'):format(NAMES[band.data.number]:upper()), 'yellow')
    end }
end

return true
