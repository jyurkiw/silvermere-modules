-- The raid on Silvermere (design/raid.md), a world event on the events library: war-horns in the north, and
-- the tribes come down the goatpath and over the Western Bridge.
--
-- A band of six comes every 2 minutes, for the sheriff and the mayor in the bank. Its stages:
--   march   the city stands. For 2 hours, or until the warchief dies
--   taken   the sheriff and the mayor are dead, until nobody holds the bank or Bridge Street
--   hunt    it's broken: the real guards go after the raiders left in the city
--
-- The sheriff's message goes to the royal army's camp meanwhile, and when it gets there the camp sends soldiers to
-- the bridge.
--
-- It comes 3 to 12 hours after the server starts, and then 7 to 21 hours after the last one began. Each time the
-- orc war-shaman in the pit is killed, the next is an hour sooner. A sysop has it now with #debug spawn event raid,
-- or #debug spawn event raid taken, and sees when it's due with #debug event schedule.
--
--   boss.lua, boss_monsters.lua   the warchief and the runts he calls
--   garrison.lua                  the way to him: the rooms held, and the bands that chase
--   city.lua, city_monsters.lua   Silvermere's side: who holds the city, taken and freed
--   message.lua                   the runner and his letter
--   soldiers.lua                  what the camp sends
--   counter_attack.lua            the royal army takes the city back
--   clues.lua                     what everyone hears

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local spawns = sm.require('packs.commons.commons').at_least(1).spawns
local events = sm.require('packs.events.events')

local boss = sm.require('packs.old_trade_road.raid.boss')
local garrison = sm.require('packs.old_trade_road.raid.garrison')
local city = sm.require('packs.old_trade_road.raid.city')
local message = sm.require('packs.old_trade_road.raid.message')
local soldiers = sm.require('packs.old_trade_road.raid.soldiers')
local army_back = sm.require('packs.old_trade_road.raid.counter_attack')
local clues = sm.require('packs.old_trade_road.raid.clues')
local dbg = sm.require('packs.debugger.debugger')
local goatpath = sm.require('packs.old_trade_road.goatpath')
local fighters = sm.require('packs.old_trade_road_monsters.monsters.tribe_fighters')
local casters = sm.require('packs.old_trade_road_monsters.monsters.tribe_casters')
local MERCENARY = sm.id.monster('old_trade_road_monsters:half_orc_mercenary')
local function army(name) return sm.id.monster('old_trade_road_monsters:royal_army_' .. name) end

local WAR_SHAMAN = sm.id.monster('orc_war_shaman')

local M = {}

M.FIRST = { 3 * 60, 12 * 60 }    -- minutes from the server's start to the first raid
M.EVERY = { 7 * 60, 21 * 60 }    -- and from one raid's beginning to the next
M.SHAMAN = 60           -- minutes sooner for each war-shaman killed
M.HOURS_2 = 240         -- long ticks the warchief stays
M.LONGEST = 720         -- long ticks, 6 hours: the most a raid lasts, a taken city that nobody frees too
M.GROUP = 6             -- raiders in a band
M.GROUP_EVERY = 4       -- long ticks: 2 minutes
M.MOST = 48             -- raiders alive at once, the chasing bands' too
M.DRUMS = 6             -- long ticks they beat for

local MAP = sm.id.map('old_trade_road')
local function at(name) return { map = MAP, room = sm.id.room(name, MAP) } end
local BANNER = at('raiders_banner')

local RAIDERS = {
    { fighters.GOBLIN_WARRIOR, weight = 5 }, { MERCENARY, weight = 4 }, { fighters.ORC_WARRIOR, weight = 3 },
    fighters.ORC_BERSERKER, casters.GOBLIN_SHAMAN, casters.ORC_MAGE, casters.ORC_PRIEST,
}

local function draw(n)
    local out = {}
    for i = 1, n do out[i] = spawns.pick(RAIDERS) end
    return out
end

local function room_for(ev, n)
    for _, type_name in ipairs{ 'raiders', 'chasers' } do
        for _, band in ipairs(ev:bands(type_name)) do n = n + #band:monsters() end
    end
    return n <= M.MOST
end

local function send_group(ev)
    -- on a server whose monster list is too short, one at a time
    if ev.small and #ev:bands('raiders') > 0 then return end
    if not room_for(ev, M.GROUP) then return end
    local band = ev:band('raiders', draw(M.GROUP))
    if band then clues.ahead(ev, band, true) end
end

local function release(ev, type_name, map)
    for _, band in ipairs(ev:bands(type_name)) do
        if not map or band:where() == map then band:release() end
    end
end

-- The warchief is dead or has left. No more raiders come, and those on the goatpath and the road stay where they
-- are, and wake when a player comes near.
local function chief_gone(ev)
    for _, band in ipairs(ev:bands('boss')) do band:dismiss() end
    release(ev, 'raiders', MAP)
    release(ev, 'chasers')
end

local function raiders_come(ev)
    if ev.stage_ticks % M.GROUP_EVERY == 0 or ev.small then send_group(ev) end
    garrison.tick(ev, function(n) return room_for(ev, n) end)
    soldiers.tick(ev)
end

-- what the raid begins with, whichever stage it's started in
local function begin(ev)
    -- the Banner's own lair makes way for the warchief, unless somebody is fighting it
    if #sm.room.players(BANNER.map, BANNER.room) == 0 then
        for _, m in ipairs(sm.room.monsters(BANNER.map, BANNER.room)) do m:despawn('the raid begins') end
    end
    garrison.begin(ev)
    clues.horns(ev)
    ev:band('boss', { boss.WARCHIEF }, nil, BANNER)
    city.begin(ev)
    message.begin(ev)
    send_group(ev)
end

local march = { enter = begin }

function march.tick(ev)
    if ev.stage_ticks <= M.DRUMS then clues.drums(ev) end
    if ev.ticks >= M.HOURS_2 then
        ev.data.how = 'time'
        return ev:go('hunt')
    end
    raiders_come(ev)
    city.tick(ev)
end

local taken = {}

function taken.enter(ev)
    if not ev.data.garrison then
        -- a sysop began the raid here: the bank has fallen, and six hold it
        begin(ev)
        for _, band in ipairs(ev:bands('chiefs')) do band:dismiss() end
        ev:band('raiders', draw(M.GROUP), { holds = true }, { map = 1, room = 297 })
    end
    city.fall(ev)
end

function taken.tick(ev)
    if city.taken_tick(ev) then
        ev.data.how = 'lost'
        return ev:go('hunt')
    end
    if ev.ticks < M.HOURS_2 then
        raiders_come(ev)
    elseif not ev.data.left then
        ev.data.left = true
        chief_gone(ev)
        city.last_of_them(ev)
    end
    city.let_go(ev)
    army_back.tick(ev)
end

local hunt = {}

function hunt.enter(ev)
    chief_gone(ev)
    goatpath.trample()
    if ev.data.how == 'won' then clues.broken_horn(ev) end
    if not city.hunt(ev) then ev:finish(ev.data.how or 'won') end
end

function hunt.tick(ev)
    if not city.hunt_tick(ev) then ev:finish(ev.data.how or 'won') end
end

sm.on('monster_loot', function(m)
    local ev = events.running('raid')
    if ev and m.number == boss.WARCHIEF then ev.data.killed = true end
end)

-- The tribes want blood for him.
sm.on('monster_loot', function(m, killer)
    if m.number == WAR_SHAMAN and killer and killer.class ~= nil then events.hasten('raid', M.SHAMAN) end
end)

-- A sysop who stops it takes everybody away. Otherwise raiders still about stay, and wake for players.
local function finish(ev, how)
    if ev.stage ~= 'hunt' then city.restore(ev) end
    city.shut_bank()
    message.over()
    if how == 'stopped' then return end
    release(ev, 'raiders')
    release(ev, 'chasers')
end

-- the warchief is dead, or gone some other way
local function boss_gone(ev)
    if not ev.data.killed then return ev:finish('stopped') end
    ev.data.how = 'won'
    ev:go('hunt')
end

clues.ready(goatpath.ROOMS)

local RAIDER_KINDS = {
    fighters.GOBLIN_WARRIOR, fighters.ORC_WARRIOR, fighters.ORC_BERSERKER, casters.GOBLIN_SHAMAN,
    casters.ORC_MAGE, casters.ORC_PRIEST, MERCENARY, boss.WARCHIEF, boss.RUNT,
}
city.set_raiders(RAIDER_KINDS)
M.RAIDER_KINDS = RAIDER_KINDS   -- they go for the supply wagon too, if they meet it

local crown = { army('soldier'), army('archer'), army('witchunter'), sm.id.monster('royal_army_engineer') }
table.move(city.KINDS, 1, #city.KINDS, #crown + 1, crown)

local route = { at('raiders_camp_3'), at('trade_road_36'), at('goatpath_9'), at('goatpath_18'), at('trade_road_17') }
table.move(city.ROUTE, 1, #city.ROUTE, #route + 1, route)

events.define{
    id = 'raid', name = 'The raid on Silvermere',
    when = { first = M.FIRST, every = M.EVERY, from = 'start' },
    limit = M.LONGEST,
    monsters = 90,
    first = 'march',
    stages = { march = march, taken = taken, hunt = hunt },
    sides = {
        raiders = { players = true, kinds = RAIDER_KINDS },
        crown = { kinds = crown, first = { message.RUNNER } },
    },
    bands = {
        raiders = {
            pace = 15,
            route = route,
            arrive = 'A band of orcs and goblins comes in from %s!',
            leave = 'The orcs and goblins go off to %s.',
            step = function(ev, band)
                clues.ahead(ev, band)
                city.step(ev, band)
            end,
        },
        chasers = garrison.BAND,
        boss = { pace = 15, gone = boss_gone },
        post = city.BANDS.post,
        chiefs = city.BANDS.chiefs,
        watch = city.BANDS.watch,
        hunters = city.BANDS.hunters,
        runner = message.BAND,
        soldiers = soldiers.BAND,
        army = army_back.BAND,
    },
    resume = function(ev)
        garrison.resume(ev)
        city.resume(ev)
        message.resume(ev)
    end,
    finish = finish,
}

-- ---------------------------------------------------------------- for testing it

-- a raid that's going on, or nil once the sysop has been told there's none
local function going_on(p)
    local ev = events.running('raid')
    if not ev then p:tell('There\'s no raid. #debug spawn event raid begins one.') end
    return ev
end

dbg.command('events', {
    words = 'raid message', help = 'the captain has the sheriff\'s message: soldiers in half a minute',
    run = function(p)
        local ev = going_on(p)
        if not ev then return end
        if ev.stage ~= 'march' then return p:tell('She only sends soldiers until the city falls.') end
        if ev.data.asked then return p:tell('She has it already.') end
        message.delivered(ev, 'debug')
        p:tell('The captain has the message.')
    end,
})

dbg.command('events', {
    words = 'raid army', help = 'the royal army marches on a taken city now, not after an hour',
    run = function(p)
        local ev = going_on(p)
        if not ev then return end
        if ev.stage ~= 'taken' then
            return p:tell('The city hasn\'t fallen. #debug spawn event raid taken begins with a fallen one.')
        end
        army_back.now(ev)
        p:tell('The royal army marches within half a minute.')
    end,
})

return M
