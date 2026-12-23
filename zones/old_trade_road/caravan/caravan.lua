-- The trade caravan (design/trade_town.md, section 4): an event on the events library. Three wagons, or four, go from
-- the yard at Fourways down the road, over the bridge and through the Western Gate to the park round the Fountain in
-- Silvermere, each with its merchants and guards, a room behind the one ahead.
--
--   loading   10 minutes: the wagons stand in the yard, which is protected
--   road      a room every half minute, and longer for every fight. Several times on the way, packs come out at it
--   park      an hour: each wagon that got there stands in a Park room of its own
--
-- With no wagon left it's lost. #debug spawn event trade_caravan starts one.
--
-- For what's still to be built, each function here does what's done until then, and can be replaced:
--
--   M.loaded(ev, wagon)   a wagon is about to leave the yard: `wagon` is its entry in ev.data.wagons
--   M.opened(ev)          the caravan is in the park, and nobody else is coming
--   M.closed(ev)          the hour is over. Now: the event ends
--
-- ev.data.wagons has an entry for each wagon that set out: { n, merchants = how many it set out with }. In the park,
-- ev.data.park is what got there: { { n, map, room, merchants = { kinds } }, ... }, and a wagon's merchants may all be
-- dead. ev.data.all_wagons is true if it set out with four and all of them did, and ev.data.all_merchants if all eight
-- merchants did as well.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local events = sm.require('packs.events.events')
local dbg = sm.require('packs.debugger.debugger')
local ambush = sm.require('packs.old_trade_road.ambush')
local people = sm.require('packs.old_trade_road.caravan.caravan_monsters')
local sides = sm.require('packs.old_trade_road.caravan.sides')
local fighters = sm.require('packs.old_trade_road.monsters.tribe_fighters')
local casters = sm.require('packs.old_trade_road.monsters.tribe_casters')
local MERCENARY = sm.require('packs.old_trade_road.monsters.half_orc_mercenary')
sm.require('packs.old_trade_road.caravan.spill')

local M = {}

M.FOUR_PCT = 30       -- how often there are four wagons
M.LOADING = 20        -- long ticks, of half a minute
M.OPEN = 120
M.STANDS = 20         -- how long winners stand about where they won
-- how many times packs come out at a caravan of three or four, and how many of them at each wagon
M.PLAN = {
    [3] = { times = { 4, 7 }, pack = { 3, 5 } },
    [4] = { times = { 6, 8 }, pack = { 6, 8 } },
}
local APART = 5       -- the fewest rooms between two of those places

local MAP, CITY = sm.id.map('old_trade_road'), 1
local function road(name) return { map = MAP, room = sm.id.room(name, MAP) } end
local function city(n) return { map = CITY, room = n } end

local YARD, STREET = road('fourways_wagon_yard'), road('fourways_street_e2')
local BRIDGE = road('trade_road_46')
local FOUNTAIN = city(140)
local PARK = { city(131), city(136), city(120), city(133) }   -- the first wagon's, the second's and so on

-- where packs come out at the first wagon: past the siege round the post, with room for those behind it, and not under
-- the city's gate
local FROM, TO = road('north_road_52'), road('trade_road_3')

local function same(a, b) return a.map == b.map and a.room == b.room end

-- ---------------------------------------------------------------- who

local MERCHANT = {}
for _, kind in ipairs(people.MERCHANTS) do MERCHANT[kind] = true end

local OURS = { [people.WAGON] = true, [people.GUARD] = true }
for kind in pairs(MERCHANT) do OURS[kind] = true end

local function merchants_of(band)
    local out = {}
    for _, m in ipairs(band:monsters()) do
        if MERCHANT[m.number] then out[#out + 1] = m.number end
    end
    return out
end

local function has_wagon(band)
    for _, m in ipairs(band:monsters()) do
        if m.number == people.WAGON then return true end
    end
    return false
end

-- its bands that still have a wagon, the foremost first
local function wagons(ev)
    local out = {}
    for _, band in ipairs(ev:bands('wagon')) do
        if has_wagon(band) then out[#out + 1] = band end
    end
    return out
end

local function between(range) return math.random(range[1], range[2]) end

-- A player's attack on any of them: every guard and merchant in the room goes for the player. Before the event is
-- defined, whose own hook may put a guard in front.
sm.on('before_attack', function(p, m)
    if not OURS[m.number] then return end
    for _, other in ipairs(sm.room.monsters(m.map, m.room)) do
        if other.number == people.GUARD or MERCHANT[other.number] then other:anger(p) end
    end
end)

-- ---------------------------------------------------------------- the winners

-- Those that are left when a fight is won stay for a while, and go when nobody's looking.
local standing = {}

local function let_go(band)
    for _, m in ipairs(band:monsters()) do
        standing[#standing + 1] = { id = m.id, kind = m.number, ticks = M.STANDS }
    end
    ambush.release(band)
end

sm.on('long_tick', function()
    if #standing == 0 or #sm.players() == 0 then return end
    local left = {}
    for _, x in ipairs(standing) do
        local m = sm.monster(x.id)
        if m and m.number == x.kind then
            x.ticks = x.ticks - 1
            if x.ticks <= 0 and #sm.room.players(m.map, m.room) == 0 then
                m:despawn()
            else
                left[#left + 1] = x
            end
        end
    end
    standing = left
end)

-- ---------------------------------------------------------------- loading

function M.loaded(_, _) end

local function lines(rooms, text)
    for _, r in ipairs(rooms) do sm.room.tell(r.map, r.room, text, 'yellow') end
end

local TOWN = {}
for i, name in ipairs { 'west_gate', 'street_w3', 'street_w2', 'street_w1', 'crossroads', 'street_e1', 'street_e2',
                        'street_e3', 'east_gate', 'north_lane', 'south_lane', 'north_gate', 'south_gate', 'inn' } do
    TOWN[i] = road('fourways_' .. name)
end

local HORNS = {
    [3] = 'A horn sounds, somewhere up on the hills.',
    [4] = 'A horn sounds, somewhere up on the hills. One answers it from the north, and one from the east, and it goes '
        .. 'on until it has been all the way round.',
}

-- the wagons and the merchants, in the yard. The guards join them in the street: a room holds 15
local function load_up(ev)
    local n = not ev.small and math.random(100) <= M.FOUR_PCT and 4 or 3
    local list, datas = {}, {}
    ev.data.wagons = {}
    for i = 1, n do
        local kinds, merchants = { people.WAGON }, n == 4 and 2 or math.random(1, 2)
        for _ = 1, merchants do kinds[#kinds + 1] = people.MERCHANTS[math.random(#people.MERCHANTS)] end
        list[i], datas[i] = kinds, { wagon = i, guards = math.random(2, 3) }
        ev.data.wagons[i] = { n = i, merchants = merchants }
    end
    for _, band in ipairs(ev:line('wagon', list, datas)) do band:hold() end
    sm.room.set_protected(YARD.map, YARD.room, true)
    dbg.log('events', ev.id, 'info', '%d wagons load', n)
end

local loading = {}

function loading.enter(ev)
    load_up(ev)
    lines(TOWN, 'A bell goes in the wagon yard. "Ten minutes!" somebody shouts. "Ten minutes, or walk!"')
    lines({ BRIDGE }, 'Somebody has hung a lantern with a gilded wheel on it from the rail of the bridge. It\'s lit.')
    lines({ FOUNTAIN, table.unpack(PARK) },
        'A boy chalks a row of squares on the paving stones, each the size of a wagon. He doesn\'t press hard.')
end

function loading.tick(ev)
    if ev.stage_ticks == M.LOADING // 2 then ev:say({ map = MAP }, HORNS[#ev.data.wagons], 'yellow') end
    -- nobody sets out in a raid
    if ev.stage_ticks >= M.LOADING and not events.running('raid') then ev:go('road') end
end

-- ---------------------------------------------------------------- the road

local function any(list) return list[math.random(#list)] end

local GOBLIN, ORC, BERSERKER = fighters.GOBLIN_WARRIOR, fighters.ORC_WARRIOR, fighters.ORC_BERSERKER
-- a kind is as likely as it's often in the list
local HORDE = {
    line = 'The heather gets up, on both sides of the road at once. It has teeth.',
    people.SCOUT, people.SCOUT, people.SCOUT, people.SCOUT, people.AXEMAN, people.AXEMAN, people.AXEMAN,
    people.HOBGOBLIN, ORC, ORC, ORC, ORC, BERSERKER, BERSERKER,
}
local TRIBES = {
    line = 'Somebody whistles, twice, and they come over the bank with their spears down.',
    GOBLIN, GOBLIN, GOBLIN, GOBLIN, MERCENARY, MERCENARY, MERCENARY, ORC, ORC, ORC, BERSERKER,
    casters.GOBLIN_SHAMAN, casters.ORC_MAGE, casters.ORC_PRIEST,
}

local function step_of(band, room)
    for i, r in ipairs(band.path) do
        if same(r, room) then return i end
    end
end

-- Steps of the way for packs to come out at, soonest first.
local function draw_places(ev, band)
    local first, last, places = step_of(band, FROM), step_of(band, TO), {}
    local plan = M.PLAN[#ev.data.wagons]
    local wanted = ev.small and plan.times[1] or between(plan.times)
    for _ = 1, 500 do
        if #places == wanted then break end
        local at, free = math.random(first, last), true
        for _, other in ipairs(places) do free = free and math.abs(at - other) >= APART end
        if free then places[#places + 1] = at end
    end
    table.sort(places)
    return places
end

-- A pack comes out at each wagon, in the room it's in. They pay more than the road's own (ambush.lua).
local function come_out(ev, front)
    local who = front.at < step_of(front, BRIDGE) and HORDE or TRIBES
    local size = M.PLAN[#ev.data.wagons].pack
    for _, band in ipairs(wagons(ev)) do
        local map, room = band:where()
        if map == MAP then
            local list = {}
            for i = 1, ev.small and size[1] or between(size) do list[i] = any(who) end
            sm.room.tell(map, room, who.line, 'yellow')
            local pack = ambush.band(ev, 'pack', list, nil, { map = map, room = room })
            dbg.log('events', ev.id, 'info', 'pack of %d comes out at wagon %d, at %d/%d',
                pack and #pack:monsters() or 0, band.data.wagon, map, room)
        end
    end
end

local function step(ev, band)
    if band.data.guards and same(STREET, band.path[band.at]) then
        local list = {}
        for i = 1, band.data.guards do list[i] = people.GUARD end
        band.data.guards = nil
        band:join(list)
    end
    local places, front = ev.data.places, wagons(ev)[1]
    if front == band and places and places[1] and band.line and band.at >= places[1] then
        table.remove(places, 1)
        come_out(ev, band)
    end
end

-- At the fountain, and then in its own room.
local function arrived(_, band)
    if not band.data.turned then
        band.data.turned = true
        local to = PARK[band.data.wagon]
        if band:go_to(to.map, to.room) then return end
    end
    band.data.parked = true
end

-- Done with the packs that have nobody left to fight
local function let_winners_go(ev)
    for _, pack in ipairs(ev:bands('pack')) do
        local map, room = pack:where()
        local over = true
        for _, m in ipairs(sm.room.monsters(map, room)) do over = over and not OURS[m.number] end
        if over then let_go(pack) end
    end
end

local on_the_road = {}

function on_the_road.enter(ev)
    if not ev.data.wagons then load_up(ev) end   -- a sysop began it here
    local bands = ev:bands('wagon')
    for _, band in ipairs(bands) do
        M.loaded(ev, ev.data.wagons[band.data.wagon])
        band:hold(false)
    end
    ev.data.places = bands[1] and draw_places(ev, bands[1]) or {}
end

function on_the_road.tick(ev)
    let_winners_go(ev)
    local yard, parked = false, true
    for _, band in ipairs(ev:bands('wagon')) do
        yard = yard or same(YARD, band.path[band.at])
        parked = parked and band.data.parked
    end
    if not yard then sm.room.set_protected(YARD.map, YARD.room, nil) end
    if #wagons(ev) == 0 then return ev:finish('lost') end
    if parked then ev:go('park') end
end

-- ---------------------------------------------------------------- the park

function M.opened(_) end
function M.closed(ev) ev:finish('won') end

local park = {}

function park.enter(ev)
    if not ev.data.wagons then return ev:finish('stopped') end
    local list, merchants = {}, 0
    for _, band in ipairs(wagons(ev)) do
        local map, room = band:where()
        local there = merchants_of(band)
        list[#list + 1] = { n = band.data.wagon, map = map, room = room, merchants = there }
        merchants = merchants + #there
    end
    ev.data.park = list
    ev.data.all_wagons = #list == 4
    ev.data.all_merchants = #list == 4 and merchants == 8
    dbg.log('events', ev.id, 'info', '%d of %d wagons are in the park, with %d merchants', #list, #ev.data.wagons,
        merchants)
    lines(PARK, 'Somebody kicks a wedge under a wheel, and lets go of the breath they\'ve held since the bridge.')
    M.opened(ev)
end

function park.tick(ev)
    let_winners_go(ev)
    if #wagons(ev) == 0 then return ev:finish('lost') end
    if ev.stage_ticks >= M.OPEN then M.closed(ev) end
end

-- ---------------------------------------------------------------- the end

local function finish(ev, how)
    sm.room.set_protected(YARD.map, YARD.room, nil)
    if how == 'stopped' then return end
    if how == 'lost' then
        lines({ YARD, STREET }, 'Two mules come in by themselves, with cut traces. The yardmaster looks at them, and then '
            .. 'goes and chalks a stroke on the gatepost, in the longer column.')
    elseif how == 'won' then
        lines(PARK, 'The merchants shut everything up, rope it down, and are gone round the corner before anybody asks.')
    end
    for _, band in ipairs(ev:bands()) do
        -- what's left of the caravan goes home by itself, but not out from under anybody's nose
        if band.type == 'pack' or how == 'lost' and band:where() == MAP then let_go(band) end
    end
end

events.define {
    id = 'trade_caravan', name = 'The trade caravan',
    when = { every = { 13 * 60, 21 * 60 }, from = 'start', players = 1 },
    not_during = { 'raid' },
    limit = 1200,
    monsters = 60,
    first = 'loading',
    stages = { loading = loading, road = on_the_road, park = park },
    sides = sides,
    bands = {
        wagon = {
            pace = 30,
            route = { YARD, road('fourways_south_gate'), road('north_road_30'), BRIDGE, road('trade_road_17'),
                      road('trade_road_1'), city(47), city(58), city(229), FOUNTAIN },
            arrive = 'A trade wagon creaks in from %s, with its people walking beside it.',
            leave = 'The trade wagon creaks off to %s.',
            step = step,
            arrived = arrived,
        },
        pack = { pace = 15 },
    },
    resume = function(ev)
        if ev.stage ~= 'park' then sm.room.set_protected(YARD.map, YARD.room, true) end
    end,
    finish = finish,
}

-- ---------------------------------------------------------------- for testing it

local function going_on(p)
    local ev = events.running('trade_caravan')
    if not ev then p:tell('There\'s no caravan. #debug spawn event trade_caravan begins one.') end
    return ev
end

dbg.command('events', {
    words = 'caravan leave', help = 'the caravan has finished loading',
    run = function(p)
        local ev = going_on(p)
        if not ev then return end
        if ev.stage ~= 'loading' then return p:tell('It has left.') end
        ev:go('road')
        p:tell('The caravan leaves.')
    end,
})

dbg.command('events', {
    words = 'caravan ambush', help = 'packs come out at the caravan at its next step on the road',
    run = function(p)
        local ev = going_on(p)
        if not ev then return end
        if ev.stage ~= 'road' then return p:tell('It isn\'t on the road.') end
        table.insert(ev.data.places, 1, 1)
        p:tell('They come out at its next step.')
    end,
})

return M
