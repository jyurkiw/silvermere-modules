-- A storm out of the north (design/events.md, 2): the wind drops, and two minutes later it's there. While it blows the cold comes for people who are moving as well
-- (cold.lua), and four riders go over the open country with it.

local sm = sm or require('tools.mock_sm.mock_sm')
local events = sm.require('packs.events.events')
local kit = sm.require('packs.winter_march.kit')
local cold = sm.require('packs.winter_march.cold')
local pay = sm.require('packs.winter_march.events.pay')
local words = sm.require('packs.winter_march.story.words')
for _, a in ipairs{ 'c_field', 'd_halls', 'f_walls', 'h_country' } do sm.require('packs.winter_march.areas.' .. a) end

local ID, MAP = 'march_storm', kit.zone.map
local LULL, BLOWS, DRIFTED, EXP = 4, 28, 1800, 450000    -- long ticks; long ticks; seconds; experience
local RIDER = sm.id.monster('storm_rider')
pay.kinds(ID, { 'storm_rider' })

-- where each of them rides, round and round
local ROUNDS = {
    { 'field_edge', 'the_colours', 'letter_tree', 'second_pit', 'surgeons_tents' },
    { 'field_head', 'drum_hill', 'third_line', 'burned_road' },
    { 'wall_road', 'third_pit', 'trench_chapel', 'wall_gate' },
    { 'country_edge', 'fourth_pit', 'river_crossing', 'lych_gate', 'stags_glade' },
}
local function on(ev, band)
    band.data.next = band.data.next % #ROUNDS[band.data.round] + 1
    band:go_to(MAP, kit.zone:room(ROUNDS[band.data.round][band.data.next]))
end

events.define{
    id = ID, name = 'A storm out of the north',
    when = { every = { 180, 360 }, first = { 40, 160 }, players = 1 },
    limit = LULL + BLOWS + 4, monsters = 4, first = 'lull', not_with = { 'march_ranks' },
    stages = {
        lull = {
            enter = function(ev) ev:say({ map = MAP }, 'The wind drops. The snow that was falling just stays where it is, for a moment, in the air. North of you the sky has got a lid on it.', 'yellow') end,
            tick = function(ev) if ev.stage_ticks >= LULL then ev:go('storm') end end,
        },
        storm = {
            enter = function(ev)
                cold.storm(true)
                ev:say({ map = MAP }, 'It comes down off the hill like a wall falling over. You can\'t see your hand. There are horses in it.', 'red')
                for i, round in ipairs(ROUNDS) do
                    local band = ev:band('rider', { RIDER }, { round = i, next = 1 }, { map = MAP, room = kit.zone:room(round[1]) })
                    if band then on(ev, band) end
                end
            end,
            tick = function(ev)
                if #ev:bands() == 0 then return ev:finish('won') end
                if ev.stage_ticks >= BLOWS then ev:finish('lost') end
            end,
            leave = function() cold.storm(false) end,
        },
    },
    bands = { rider = { pace = 9, arrive = 'The snow stands up on its hind legs, and comes at you from %s.', leave = 'It goes on to %s, screaming.', arrived = on } },
    resume = function(ev) cold.storm(ev.stage == 'storm') end,
    finish = function(ev, how)
        cold.storm(false)
        if how == 'won' then
            ev:say({ map = MAP }, 'It stops, as if somebody had shut a door. There\'s a star out, and then there are all of them.', 'green')
            pay.everybody(ev, EXP, 'You\'re still here. You check: ten fingers. You\'ve seen what does the riding, and it isn\'t so big, off a horse.')
        else
            words.drift(DRIFTED)
            ev:say({ map = MAP }, 'It blows itself out by and by. Everything\'s a different shape. There isn\'t a fire-pit to be seen between here and the hill.', 'yellow')
        end
    end,
}

return true
