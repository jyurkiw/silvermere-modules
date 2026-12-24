-- The supply wagon (design/army_camp.md, section 5): an event on the events library. A wagon goes from the Western
-- Gate to the royal army's camp with a driver, two soldiers and an archer, and goblins wait for it at one or two
-- places on the way. It's for lower levels than the raid.
--
--   loading   2 minutes: they shout for it at both ends
--   road      a room every half minute, until it's in the wagon yard or on its side
--
-- In, the camp has one more of supplies; lost, one less (supplies.lua). Whoever kills somebody who has come for it
-- is credited, and their group with them. The driver pays them when an ambush is beaten, and the quartermaster twice
-- as much when the wagon is in. The goblins of an ambush leave more coins than the road's do (ambush.lua).
--
-- It has no clock yet: #debug spawn event supply_wagon starts one.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local events = sm.require('packs.events.events')
local ambush = sm.require('packs.old_trade_road.ambush')
local kinds = sm.require('packs.old_trade_road.wagon.wagon_monsters')
local supplies = sm.require('packs.old_trade_road.supplies')
local raid = sm.require('packs.old_trade_road.raid.raid')

local M = {}

M.LEAST, M.MOST = 3, 4     -- goblins in an ambush
M.GOLD, M.EXP = 1, 250     -- for an ambush beaten; twice that for a wagon that's in

local MAP = sm.id.map('old_trade_road')
local function road(name) return { map = MAP, room = sm.id.room(name, MAP) } end

local GATE = { map = 1, room = 47 }
local YARD = road('army_camp_wagon_yard')
local CAMP_GATE = road('army_camp_gate')

-- where they wait, and what's seen when they stop waiting
local PLACES = {
    bushes = { at = road('trade_road_4'), line = 'The dead bushes get up. They have spears.' },
    reeds = { at = road('trade_road_13'), line = 'The reeds lie down flat, and there are goblins standing in them.' },
    fork = { at = road('olgam_farmstead_fork'), line = 'Something whistles from the farm lane, and goblins come '
        .. 'over the fence.' },
}
local NAMES = { 'bushes', 'reeds', 'fork' }

local function pay(p, times, line)
    p:tell(line)
    p:give{ gold = M.GOLD * times }
    p:add_exp(M.EXP * times)
end

-- the wagon's band, or nil
local function convoy(ev) return ev:bands('wagon')[1] end

local function wagon_stands(band)
    for _, m in ipairs(band and band:monsters() or {}) do
        if m.number == kinds.WAGON then return true end
    end
    return false
end

local loading = {}

function loading.enter(ev)
    ev:say(GATE, 'A soldier on the gate cups his hands. "Wagon for the royal camp! Two minutes! Anybody with a '
        .. 'sword and nothing on?"', 'yellow')
    ev:say(CAMP_GATE, 'The sergeant rubs a line off her slate. "There\'s a wagon leaving the city. Or there will be. '
        .. 'If anybody wants to walk down and meet it, I won\'t stop them."', 'yellow')
end

local on_the_road = {}

function on_the_road.enter(ev)
    -- one or two of the places
    local places = { table.unpack(NAMES) }
    ev.data.waiting = {}
    for _ = 1, math.random(1, 2) do
        ev.data.waiting[table.remove(places, math.random(#places))] = true
    end
    ev:say(GATE, 'A supply wagon goes out under the gate, with soldiers walking beside it.')
    ev:band('wagon', { kinds.WAGON, kinds.DRIVER, kinds.ESCORT, kinds.ESCORT, kinds.ARCHER })
end

function on_the_road.tick(ev)
    if not wagon_stands(convoy(ev)) then ev:finish('lost') end
end

-- the wagon has come into a room: whoever is waiting there for it stops waiting
local function step(ev, band)
    if not wagon_stands(band) then return ev:finish('lost') end
    local _, room = band:where()
    for name in pairs(ev.data.waiting) do
        local place = PLACES[name]
        if room == place.at.room then
            ev.data.waiting[name] = nil
            local list = {}
            for i = 1, math.random(M.LEAST, M.MOST) do list[i] = kinds.AMBUSHER end
            ev:say(place.at, place.line, 'yellow')
            ambush.band(ev, 'ambush', list, nil, place.at)
            return
        end
    end
end

-- an ambush is dead: the driver pays those who had a hand in it, if there's still a wagon to pay them for
local function beaten(ev)
    if not wagon_stands(convoy(ev)) then return end
    local fought = ev.data.fought or {}
    ev.data.fought = nil
    for _, r in ipairs(ev:ranks()) do
        if r.player and fought[r.name] then
            pay(r.player, 1, 'Somebody from the wagon presses a coin on you. "For the bushes," they say.')
        end
    end
end

local function finish(ev, how)
    if how == 'won' then
        supplies.change(1)
        ev:say(YARD, 'The wagon rolls into the yard. The mules know where they are, and stop by themselves.')
        for _, r in ipairs(ev:ranks()) do
            if r.player then
                pay(r.player, 2, 'A clerk from the royal camp finds you, with a list. "The wagon\'s in. '
                    .. 'Quartermaster\'s compliments."')
            end
        end
    elseif how == 'lost' then
        supplies.change(-1)
        ev:say(CAMP_GATE, 'A mule comes in at the gate by itself, with a cut trace. The sergeant looks at it for a '
            .. 'while, and rubs out a line on her slate.')
    end
    -- the goblins that did it stay for whoever comes
    for _, band in ipairs(ev:bands('ambush')) do ambush.release(band) end
end

local ENEMIES = { kinds.AMBUSHER, table.unpack(raid.RAIDER_KINDS) }
local enemy = {}
for _, kind in ipairs(ENEMIES) do enemy[kind] = true end

events.define{
    id = 'supply_wagon', name = 'The supply wagon',
    limit = 120,
    monsters = 15,
    first = 'loading',
    stages = {
        loading = { enter = loading.enter, ticks = 4, next = 'road' },
        road = on_the_road,
    },
    sides = {
        goblins = { players = true, kinds = ENEMIES },
        army = { kinds = { kinds.WAGON, kinds.DRIVER, kinds.ESCORT, kinds.ARCHER } },
    },
    bands = {
        wagon = {
            pace = 30,
            route = { road('trade_road_1'), road('trade_road_28'), YARD },
            arrive = 'A supply wagon creaks in from %s, with soldiers walking beside it.',
            leave = 'The wagon creaks off to %s.',
            step = step,
            arrived = function(ev) ev:finish('won') end,
            gone = function(ev) ev:finish('lost') end,
        },
        ambush = { pace = 15, gone = beaten },
    },
    finish = finish,
}

-- Credit: a point for everybody in the group of whoever kills one of them where the wagon is
sm.on('monster_loot', function(m, killer)
    if not enemy[m.number] or not killer or killer.class == nil then return end
    local ev = events.running('supply_wagon')
    local band = ev and convoy(ev)
    if not band then return end
    local map, room = band:where()
    if m.map ~= map or m.room ~= room then return end
    ev.data.fought = ev.data.fought or {}
    for _, p in ipairs(killer:group()) do
        if p.map == map and p.room == room then
            ev:credit(p, 1)
            ev.data.fought[p.name] = true
        end
    end
end)

return M
