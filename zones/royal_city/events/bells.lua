-- The night the bells ring (design/events.md, section 2). Twenty-two years ago the ringers were stopped half way: they'd rung HOME, for
-- the marshal's men, and never rung it down. Now and then the bells go on with it by themselves, and those who were turned out of their
-- graves for that army take it as meant for them. They walk from the Temple down to the gate, to be let in or let out; nobody knows which.
--
--   home   a file of them sets out every 2 minutes, eight in all. Kill them all, or ring the bells DOWN, and it's over
--   gate   three files have got to the gate. They stand in the Search Yard for 20 minutes, waiting
--
-- Ringing down (the ringing book in the loft says how): PULL TENOR six times, each a long one, then STAND. A pull while the bell's still
-- swinging takes the ringer off the floor. The dead come up to see who's stopping it.

local sm = sm or require('tools.mock_sm.mock_sm')
local events = sm.require('packs.events.events')
local dbg = sm.require('packs.debugger.debugger')
local zone = sm.require('packs.royal_city.zone')
for _, area in ipairs{ 'temple', 'docks', 'market', 'gate_ward', 'bell_tower' } do sm.require('packs.royal_city.areas.' .. area) end
sm.require('packs.royal_city.monsters.called')
local city = sm.require('packs.royal_city.city')
local pay = sm.require('packs.royal_city.events.pay')

local M = { ID = 'highcrown_bells', FILES = 8, EVERY = 4, LOST_AT = 3, WAIT = 40, EXP = 80000, ROADS = 6 }
M.LONG = 4      -- seconds before the tenor's still enough to pull again

local SOLDIER, SERJEANT = sm.id.monster('called_dead'), sm.id.monster('called_serjeant')
local function at(id) return { map = zone.map, room = zone:room(id) } end

-- by the lanes, where they can be met: nobody may fight on the main streets
M.ROUTE = { at('open_grave'), at(city.cell('docks', 31, 27)), at(city.cell('docks', 28, 18)), at(city.cell('market', 20, 17)), at(city.cell('gate_ward', 20, 10)), at(city.cell('gate_ward', 14, 6)),
    at('wicket_yard') }
M.LOFT = zone:room('ringing_loft')


local function arrived(ev)
    local n = 0
    for _, band in ipairs(ev:bands('file')) do if band.data.there then n = n + 1 end end
    return n
end

local function stood(ev) return ev.data.sent >= M.FILES and #ev:bands('file') == 0 end

events.define{
    id = M.ID, name = 'The bells of Highcrown', limit = 160, monsters = 34,
    when = { first = { 120, 480 }, every = { 480, 960 }, players = 1 },
    first = 'home', not_with = { 'highcrown_riot' },
    sides = { called = { kinds = { SOLDIER, SERJEANT }, players = true } },
    bands = { file = {
        route = M.ROUTE, pace = 15,
        arrive = 'A file of soldiers marches in from %s, in step, with no sound at all.', leave = 'The file marches off to %s.',
        arrived = function(ev, band)
            band.data.there = true
            if ev.stage == 'home' and arrived(ev) >= M.LOST_AT then ev:go('gate') end
        end,
    } },
    stages = {
        home = {
            enter = function(ev)
                ev.data.sent = 0
                ev:say({ map = zone.map }, 'All the bells of the great temple begin to ring together, over the whole city. It\'s HOME that they\'re ringing. Nobody has gone up the tower.', 'yellow')
            end,
            tick = function(ev)
                if ev.data.sent < M.FILES and ev.stage_ticks % M.EVERY == 1 then
                    ev.data.sent = ev.data.sent + 1
                    ev:band('file', { SERJEANT, SOLDIER, SOLDIER, SOLDIER }, {})
                elseif stood(ev) then return ev:finish('won') end
                if ev.stage_ticks % 10 == 0 then
                    ev:say({ map = zone.map }, 'The bells go on. Between two strokes there\'s a sound of boots, a good many, coming down from the Temple by the back lanes.', 'yellow')
                end
            end,
        },
        gate = {
            enter = function(ev)
                ev:say({ map = zone.map }, 'The bells stop, all but the biggest. Down in the Gate Ward, somebody has started knocking on the inside of the gate.', 'yellow')
            end,
            tick = function(ev)
                if #ev:bands('file') == 0 then return ev:finish('won') end
                if ev.stage_ticks >= M.WAIT then ev:finish('lost') end
            end,
        },
    },
    finish = function(ev, how)
        for _, band in ipairs(ev:bands()) do band:dismiss() end
        if how == 'won' then
            ev:say({ map = zone.map }, ev.data.down and 'The great bell comes down through its notes, lower and lower, and stands. All over the city, something lies down.'
                or 'The bells stop, one after another. It\'s so quiet that you can hear people breathing behind the shutters.', 'green')
            pay(ev, M.EXP, 'A window goes up, and an old man in a nightcap looks down at you. "My father was a ringer," he says. "Thank you. Good night."')
        elseif how == 'lost' then
            ev:say({ map = zone.map }, 'Down at the gate, the knocking stops. Nobody opened. There\'s a sound like a great many people turning round.', 'yellow')
        end
    end,
}

-- ---------------------------------------------------------------- ringing down

local peal = { pulls = 0, last = 0 }

local function ringing(p)
    if p.map ~= zone.map or p.room ~= M.LOFT then return end
    return true, events.running(M.ID)
end

local function pull(p, words)
    local there, ev = ringing(p)
    local what = words[#words] and words[#words]:lower()
    if not there or not (what == 'tenor' or what == 'rope' or what == 'homecoming') then return false end
    if not ev then
        p:tell('You pull. The rope gives a hand\'s breadth, and then gently takes it back. She isn\'t ringing. There\'s nothing to ring down.')
        return
    end
    if what == 'rope' then p:tell('There are six ropes. The boards call the biggest the tenor.') return end
    local now = sm.now()
    if now - peal.last < M.LONG then
        peal.pulls, peal.last = 0, now
        p:tell('You pull while she\'s still swinging. The rope takes you up to the ceiling, and lets go. That\'s the peal spoiled.', 'red')
        p:say_room(('The rope takes %s up to the ceiling, and lets go.'):format(p.name))
        p:damage(45)
        return
    end
    peal.pulls, peal.last = peal.pulls + 1, now
    p:tell('One long pull. Overhead, the great bell turns right over, and speaks, a little lower than before.', 'yellow')
    p:say_room(('%s gives the tenor one long pull.'):format(p.name), 'yellow')
    dbg.log('royal_city', 'bells', 'info', 'pull %d, by %s', peal.pulls, p.name)
    if peal.pulls % 3 == 1 and #sm.room.monsters(zone.map, M.LOFT) < 4 then
        sm.room.tell(zone.map, M.LOFT, 'Feet come up the tower stair, in step.', 'yellow')
        for _ = 1, 2 do
            local m = sm.room.spawn(zone.map, M.LOFT, { monster = SOLDIER, no_delay = true, crowd = true })
            if m then m:anger(p) end
        end
    end
end
for _, word in ipairs{ 'pull', 'ring' } do sm.command{ word = word, min = 4, run = pull } end

sm.command{ word = 'stand', min = 5, run = function(p)
    local there, ev = ringing(p)
    if not there or not ev then return false end
    local n = peal.pulls
    peal.pulls = 0
    if n ~= M.ROADS then
        p:tell('You set the bell to stand, mouth up. She balances there for a breath, and falls off it again, and rings on.')
        return
    end
    p:say_room(('%s sets the great bell to stand.'):format(p.name))
    for _, q in ipairs(p:group()) do if q.map == p.map and q.room == p.room then ev:credit(q, 5) end end
    if #ev:ranks() == 0 then ev:credit(p, 5) end
    ev.data.down = true
    -- what came up the stair goes back down it
    for _, m in ipairs(sm.room.monsters(zone.map, M.LOFT)) do if m.number == SOLDIER then m:despawn('rung down') end end
    ev:finish('won')
end }

return M
