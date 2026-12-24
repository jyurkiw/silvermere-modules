-- The bread riot (design/events.md, section 1), in the Market. The council's hired men start one, so that the council has a reason to shut
-- the Bread Hall and keep the bread. Three agitators, each on a barrel in a different place, with their own rioters.
--
--   crowd   they shout, for 20 minutes. Put all three agitators down and it's over: everyone goes home, and the loaves come out
--   looted  too late. The doors go in, and the Bread Hall and the Ration Office are shut for an hour
--
-- What it pays for: fighting them. Anybody who killed one shares in the end of it.

local sm = sm or require('tools.mock_sm.mock_sm')
local events = sm.require('packs.events.events')
local zone = sm.require('packs.royal_city.zone')
sm.require('packs.royal_city.areas.market')
sm.require('packs.royal_city.monsters.called')
local city = sm.require('packs.royal_city.city')
local pay = sm.require('packs.royal_city.events.pay')

local M = { ID = 'highcrown_riot', LASTS = 40, SHUT = 120, EXP = 40000 }   -- long ticks of 30 seconds

sm.define.item{ id = 'thursday_loaf', like = 282, name = 'hot loaf',
    desc = { 'A round brown loaf, still too hot to hold for long. There\'s a lion', 'pressed in the top. It isn\'t Thursday.' } }

local AGITATOR, RIOTER = sm.id.monster('agitator'), sm.id.monster('hired_rioter')
local function at(id) return { map = zone.map, room = zone:room(id) } end
-- where they stand, and what's heard of each
M.PLACES = {
    { at = at('puppet_theatre'), heard = 'Somebody\'s shouting, over by the Puppet Theatre: "Who\'s got the flour?"' },
    { at = at('dry_fountain'), heard = 'Somebody\'s shouting, over by the Dry Fountain: "Whose bread is it?"' },
    { at = at(city.cell('market', 20, 17)), heard = 'Somebody\'s shouting, in the lanes to the south of the square: "Break the doors!"' },
}
M.SHUT_ROOMS = { zone:room('bread_hall'), zone:room('ration_office') }

local MARKET = {}
for id in pairs(zone.where) do
    if id:find('^market_%d') then MARKET[#MARKET + 1] = zone:room(id) end
end

local function market_hears(text)
    for _, room in ipairs(MARKET) do
        if #sm.room.players(zone.map, room) > 0 then sm.room.tell(zone.map, room, text, 'yellow') end
    end
end

local function agitators(ev)
    local out = {}
    for _, band in ipairs(ev:bands('crowd')) do
        for _, m in ipairs(band:monsters()) do
            if m.number == AGITATOR then out[#out + 1] = band.data.place; break end
        end
    end
    return out
end

local function send_home(ev) for _, band in ipairs(ev:bands()) do band:dismiss() end end

events.define{
    id = M.ID, name = 'The bread riot in Highcrown', limit = M.LASTS + M.SHUT + 10, monsters = 12,
    when = { first = { 60, 240 }, every = { 240, 540 }, players = 1 },
    first = 'crowd',
    sides = { rioters = { kinds = { AGITATOR, RIOTER }, players = true } },
    bands = { crowd = { pace = 30 } },
    stages = {
        crowd = {
            enter = function(ev)
                for i, p in ipairs(M.PLACES) do ev:band('crowd', { AGITATOR, RIOTER, RIOTER, RIOTER }, { place = i }, p.at) end
                market_hears('A shutter goes down, and then all the shutters go down. "THERE\'S BREAD IN THERE!" somebody yells, from the top of a barrel.')
            end,
            tick = function(ev)
                local left = agitators(ev)
                if #left == 0 then return ev:finish('won') end
                if ev.stage_ticks >= M.LASTS then return ev:go('looted') end
                if ev.stage_ticks % 3 == 0 then market_hears(M.PLACES[left[math.random(#left)]].heard) end
            end,
        },
        looted = {
            enter = function(ev)
                send_home(ev)
                market_hears('Wood breaks, across the square. By the time that the watch has strolled over, the Bread Hall is empty, and a cart is going very quickly uphill.')
            end,
            tick = function(ev) if ev.stage_ticks >= M.SHUT then ev:finish('lost') end end,
        },
    },
    finish = function(ev, how)
        send_home(ev)
        if how == 'won' then
            market_hears('It goes quiet. Somebody gets the last barrel, and turns it the right way up. Then the doors of the Bread Hall open, and there\'s a smell.')
            pay(ev, M.EXP, 'A baker comes out and puts a hot loaf in your hands. "Is it Thursday?" you say. "It is now," he says.', { sm.id.item('thursday_loaf') })
        elseif how == 'lost' then
            market_hears('A clerk takes down the board from the door of the Bread Hall, and puts up another one just like it.')
        end
    end,
}

sm.room.on('before_enter', { map = zone.map, rooms = M.SHUT_ROOMS }, function(ctx)
    local ev = events.running(M.ID)
    if not ctx.forced and ev and ev.stage == 'looted' then
        return 'Boards have been nailed across the door. CLOSED BY THE COUNCIL, FOR YOUR SAFETY, it says. There\'s crumbs on the step.'
    end
end)

return M
