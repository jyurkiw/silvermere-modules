-- The lifting (design/events.md, 1). Giants come down by night for Colm Garrick's cattle, by two ways at once: a captain and three along the drove
-- road and in by the west hurdle, and three more over the top and down the thirty-foot street. One who gets to the pens takes three
-- beasts and goes. They leave off when they're all down or gone. If four of the seven get what they came for, it's lost.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local events = sm.require('packs.events.events')
local zone = sm.require('packs.high_fells.zone')
local pay = sm.require('packs.high_fells.events.pay')
for _, a in ipairs{ 'c_farside', 'd_heather', 'e_steadings' } do sm.require('packs.high_fells.areas.' .. a) end

local MAP = zone.map
local function at(id) return { map = MAP, room = zone:room(id) } end
local REIVER, CAPTAIN = sm.id.monster('giant_reiver'), sm.id.monster('reiver_captain')
local EXP, GOLD, LOST = 120000, 60, 4

local HEARS = { 'far_stump', 'masons_door', 'tollhouse', 'far_cross', 'stotes_cart', 'wennas_porch', 'small_graves', 'far_street', 'bunk_carts', 'the_pens', 'far_yard', 'west_hurdle', 'north_hurdle', 'heather_gate',
    'heather_low_gate' }
local function heard(ev, text, colour) for _, id in ipairs(HEARS) do ev:say(at(id), text, colour or 'yellow') end end

local COWS = { 'Primrose', 'Daisy', 'Duchess', 'Marigold', 'the other Daisy', 'Clementine', 'Old Bess' }

local function band(route, arrive, leave) return { route = route, pace = 21, arrive = arrive, leave = leave } end

events.define{
    id = 'lifting', name = 'The lifting',
    when = { every = { sm.settings().lifting_minutes_min or 120, sm.settings().lifting_minutes_max or 240 }, first = { 40, 120 }, players = 1 },
    limit = 60, monsters = 8, first = 'dogs',
    bands = {
        drove = band({ at('drove_foot'), at('heather_low_gate'), at('west_hurdle'), at('the_pens') },
            'Giants come in from %s on tiptoe, one behind another, going "Shh."', 'The giants tiptoe off to %s. The ground shakes.'),
        top = band({ at('heather_top'), at('heather_gate'), at('north_hurdle'), at('far_street'), at('masons_door'), at('west_hurdle'), at('the_pens') },
            'Three giants come in from %s, bent double, holding their boots.', 'The giants creep off to %s.'),
    },
    stages = {
        dogs = { enter = function(ev)
            ev.data.took = 0
            heard(ev, 'In the pens the cows have all stood up. Colm Garrick puts his head out. "Listen," he says. Out on the hill there\'s a very loud noise of somebody being quiet.')
        end, ticks = 3, next = 'raid' },
        raid = { enter = function(ev)
            ev:band('drove', { CAPTAIN, REIVER, REIVER, REIVER })
            ev:band('top', { REIVER, REIVER, REIVER })
        end, tick = function(ev)
            for _, b in ipairs(ev:bands()) do
                local _, room = b:where()
                if room == zone:room('the_pens') then
                    -- one a turn has his arms full, unless they've all been stopped
                    local who = b:monsters()[1]
                    if who then
                        ev.data.took = ev.data.took + 1
                        ev:say(at('the_pens'), ('A giant steps over the wall with a cow under each arm and one round his neck. "%s!" shouts Colm.'):format(COWS[ev.data.took]), 'red')
                        who:despawn('over the wall with three cows')
                    end
                end
            end
            local n = 0
            for _, b in ipairs(ev:bands()) do n = n + #b:monsters() end
            if n == 0 then ev:finish(ev.data.took < LOST and 'won' or 'lost') end
        end },
    },
    finish = function(ev, how)
        if how == 'won' then
            heard(ev, ev.data.took == 0 and 'It goes quiet, and this time it\'s quiet. In the pens somebody\'s reading out a list of names, and they\'re all answering.'
                or 'It goes quiet. In the pens somebody\'s reading out a list of names, and leaving a gap, now and then.', 'green')
            pay(ev, EXP, GOLD, 'Colm Garrick shakes your hand, and goes on shaking it. It turns out there\'s money in it. "That\'s from Primrose," he says.')
        elseif how ~= 'stopped' then
            heard(ev, 'A long way up the drove road there\'s mooing, and big voices laughing. By and by somebody starts hammering new boards on to the wall of the pens.', 'red')
        end
    end,
}
