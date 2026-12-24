-- Supper at the manor (design/events.md). Some nights a bell rings that nobody rings, and seven of Redford's dead come up out of the ground in clean collars and
-- walk to the supper they missed: over the ford, along the lantern path, through the vines and up the long walk. There are pickers in the trees who
-- haven't eaten for twenty-two years, and the guests are carrying pies.
--
-- With enough of them at the door, somebody opens it. Without, somebody waits up.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local events = sm.require('packs.events.events')
local zone = sm.require('packs.red_valley.zone')
local guests = sm.require('packs.red_valley.monsters.guests')
local dbg = sm.require('packs.debugger.debugger')

local MAP = zone.map
local function at(id) return { map = MAP, room = zone:room(id) } end

local M = {
    GUESTS = 7, SEATED = 4,       -- who sets out, and how many have to get there
    PICKERS = 3,                  -- at each of these places
    EXP = 2500, GOLD = 25,        -- the most, for everybody who has put a picker down
}

-- where the pickers wait, and how many rooms before it something can be seen of them
local WAITING = {}
for _, id in ipairs{ 'apples_5_10', 'supper_bench', 'vines_walk', 'vines_3_1', 'the_long_walk' } do WAITING[zone:room(id)] = true end

-- those who hear the bell
local HEARS = { 'redford_sign', 'belfry', 'redford_maypole', 'wrens_roof', 'redford_ford', 'orchard_ford', 'cider_yard', 'cider_house', 'supper_bench', 'vines_walk', 'the_long_walk', 'manor_gate',
    'the_lodge', 'front_steps', 'hale_attic' }
local function heard(ev, text)
    for _, id in ipairs(HEARS) do ev:say(at(id), text, 'yellow') end
end

local function walking(ev)
    local band = ev:bands('guests')[1]
    return band, band and #band:monsters() or 0
end

events.define{
    id = 'supper', name = 'Supper at the manor',
    when = { every = { sm.settings().supper_minutes_min or 150, sm.settings().supper_minutes_max or 300 }, players = 1 },
    limit = 60, monsters = 25, first = 'bell',
    sides = {
        guests = { kinds = { guests.GUEST } },
        pickers = { kinds = { guests.HUNGRY }, players = true },
    },
    bands = {
        guests = {
            route = { at('redford_ford'), at('supper_bench'), at('vines_walk'), at('the_long_walk'), at('manor_gate'), at('front_steps') },
            pace = 15,
            arrive = 'Seven o\'clock people come in from %s, in clean collars, carrying dishes.', leave = 'The guests go on to %s. One of them wipes his feet.',
            step = function(ev, band)
                local _, room = band:where()
                ev.data.met = ev.data.met or {}
                local key = tostring(room)
                if WAITING[room] and not ev.data.met[key] then
                    ev.data.met[key] = true
                    local list = {}
                    for i = 1, M.PICKERS do list[i] = guests.HUNGRY end
                    ev:band('pickers', list, nil, { map = MAP, room = room })
                    ev:say({ map = MAP, room = room }, 'There\'s a smell of pie, and the trees are full of elbows.', 'red')
                end
                if room == zone:room('front_steps') then ev:go('door') end
            end,
        },
        pickers = { pace = 30 },
    },
    stages = {
        bell = { enter = function(ev)
            heard(ev, 'A handbell rings, a long way off to the southeast. It\'s the sort that\'s rung for supper.')
            ev:say(at('redford_ford'), 'Hands come up through the clay, one of them with a pie dish.', 'yellow')
        end, ticks = 2, next = 'walk' },
        walk = { enter = function(ev)
            local list = {}
            for i = 1, M.GUESTS do list[i] = guests.GUEST end
            if not ev:band('guests', list) then ev:finish('stopped') end
        end, tick = function(ev)
            local _, n = walking(ev)
            if n == 0 then ev:finish('lost') end
        end },
        door = { tick = function(ev)
            local _, n = walking(ev)
            ev.data.came = n
            ev:finish(n >= M.SEATED and 'won' or 'lost')
        end },
    },
    finish = function(ev, how)
        dbg.log('red_valley', 'supper', 'info', '%s: %d came', how, ev.data.came or 0)
        if how == 'won' then
            ev:say(at('front_steps'), 'The black door opens, and there\'s light, and a great noise of forks. "You\'re late," says somebody, "you\'re LATE, come IN." They wipe their feet, and go in one at a time, and the door '
                .. 'shuts.', 'green')
            heard(ev, 'The supper bell rings once more, and stops. For a while there isn\'t a sound from under Redford.')
            for _, r in ipairs(ev:ranks()) do
                if r.player then
                    r.player:tell('There\'s a warm slice of pie in your pocket, in a napkin, and some money wrapped up with it. You\'d have sworn that nobody saw you.', 'yellow')
                    r.player:give{ gold = M.GOLD }
                    r.player:add_exp(math.min(M.EXP, 600 + 200 * r.points))
                end
            end
        elseif how ~= 'stopped' then
            heard(ev, 'The supper bell rings, and rings, and then somebody puts it down.')
        end
    end,
}

-- a picker's worth a point to everybody of the killer's who's there
sm.on('monster_loot', function(m, killer)
    if m.number ~= guests.HUNGRY or not killer or killer.class == nil then return end
    local ev = events.running('supper')
    if not ev then return end
    for _, p in ipairs(killer:group()) do
        if p.map == m.map and p.room == m.room then ev:credit(p, 1) end
    end
end)

return M
