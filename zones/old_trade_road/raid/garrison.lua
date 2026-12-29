-- The way to the warchief (design/raid.md, section 2): eight in each of the three rooms between the crossing
-- and the Banner, and a chasing band that comes for anyone in the camp every 2 to 3 minutes, so nobody rests. Nobody gets past a
-- room that hasn't been cleared: only the way back is open.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local spawns = sm.require('packs.commons.commons').at_least(1).spawns
local events = sm.require('packs.events.events')

local fighters = sm.require('packs.old_trade_road_monsters.monsters.tribe_fighters')
local casters = sm.require('packs.old_trade_road_monsters.monsters.tribe_casters')
local MERCENARY = sm.id.monster('old_trade_road_monsters:half_orc_mercenary')

local M = {}

M.EACH = 8                        -- in a garrison's room
M.CHASERS = 4
M.CHASE_MIN, M.CHASE_MAX = 4, 6   -- long ticks from one chasing band to the next: 2 to 3 minutes

local MAP = sm.id.map('old_trade_road')
local function room(name) return sm.id.room(name, MAP) end

local HELD = { 'raiders_camp_1', 'raiders_camp_2', 'raiders_camp_3' }
-- the ways on from each, shut to players until its eight are dead
local ONWARD = {
    raiders_camp_1 = { 'northeast' }, raiders_camp_2 = { 'north' }, raiders_camp_3 = { 'north', 'west', 'east' },
}
local TENTS = { 'raiders_tents', 'raiders_cook_fires' }
local CAMP = { 'raiders_banner', 'raiders_tents', 'raiders_cook_fires' }   -- and those held
table.move(HELD, 1, #HELD, #CAMP + 1, CAMP)

-- more warriors and berserkers than casters
local KINDS = {
    { fighters.GOBLIN_WARRIOR, weight = 4 }, { fighters.ORC_WARRIOR, weight = 3 }, { MERCENARY, weight = 3 },
    { fighters.ORC_BERSERKER, weight = 2 }, casters.GOBLIN_SHAMAN, casters.ORC_MAGE, casters.ORC_PRIEST,
}

function M.draw(n)
    local out = {}
    for i = 1, n do out[i] = spawns.pick(KINDS) end
    return out
end

-- ---------------------------------------------------------------- the garrison

-- [name of the room] = { [monster id] = kind }, those alive. ev.data.garrison has 'out' for a room whose
-- eight have turned out, and 'clear' once they're all dead: it stays clear for the rest of the raid.
local alive = {}

local function turn_out(name)
    local ev = events.running('raid')
    if not ev or ev.data.garrison[name] then return end
    ev.data.garrison[name] = 'out'
    alive[name] = {}
    for _, kind in ipairs(M.draw(M.EACH)) do
        local m = sm.room.spawn(MAP, room(name), { monster = kind, no_delay = true, crowd = true })
        if m then alive[name][m.id] = kind end
    end
end

for _, name in ipairs(HELD) do
    sm.room.on('after_enter', { map = MAP, rooms = { room(name) }, who = 'player' }, function() turn_out(name) end)
end

sm.on('monster_loot', function(m)
    local ev = events.running('raid')
    if not ev then return end
    for name, ids in pairs(alive) do
        if ids[m.id] == m.number then
            ids[m.id] = nil
            if not next(ids) then ev.data.garrison[name] = 'clear' end
        end
    end
end)

-- Whether any of a room's eight still live. One that's gone some other way than by dying (a sysop's doing, or
-- somebody's pet now) doesn't count, or the way on might never open.
local function standing(name)
    for id, kind in pairs(alive[name] or {}) do
        local m = sm.monster(id)
        if m and m.number == kind and not m:owner() then return true end
        alive[name][id] = nil
    end
    return false
end

-- Those who ran after somebody and stayed where they stopped come back to their room, if no player is with them.
local function call_back(name)
    local strays = {}
    for id, kind in pairs(alive[name]) do
        local m = sm.monster(id)
        if m and (m.map ~= MAP or m.room ~= room(name)) and #sm.room.players(m.map, m.room) == 0 then
            strays[#strays + 1] = { m = m, kind = kind }
        end
    end
    for _, s in ipairs(strays) do
        local back = sm.room.spawn(MAP, room(name), { monster = s.kind, no_delay = true, crowd = true })
        if back then
            alive[name][s.m.id], alive[name][back.id] = nil, s.kind
            s.m:despawn()
        end
    end
end

-- A player on the way out of a held room by any way but back. nil lets them go.
local function hold(name, who)
    if who.class == nil then return end
    local ev = events.running('raid')
    if not ev or ev.data.garrison[name] == 'clear' then return end
    -- somebody who was in the room before the raid, or before a restart
    turn_out(name)
    if not standing(name) then
        ev.data.garrison[name] = 'clear'
        return
    end
    call_back(name)
    return 'They close up in front of you. Nobody goes any further while one of them is standing.'
end

for name, dirs in pairs(ONWARD) do
    for _, dir in ipairs(dirs) do
        sm.exit.on('before_pass', { map = MAP, room = room(name), dir = dir }, function(_, who) return hold(name, who) end)
    end
end

function M.begin(ev)
    ev.data.garrison = {}
    alive = {}
end

-- The server keeps no monsters of these rooms over a restart: a room that wasn't clear turns out again.
function M.resume(ev)
    for name, how in pairs(ev.data.garrison) do
        if how == 'out' then ev.data.garrison[name] = nil end
    end
end

-- ---------------------------------------------------------------- the chasing bands

-- a player in the raiders' camp, picked at random, or nil
local function intruder()
    local all = {}
    for _, name in ipairs(CAMP) do
        for _, p in ipairs(sm.room.players(MAP, room(name))) do
            if p.hp > 0 then all[#all + 1] = p end
        end
    end
    return #all > 0 and all[math.random(#all)] or nil
end

-- After somebody, or home when there's nobody left to go after.
local function hunt(band)
    local map, at = band:where()
    for _, p in ipairs(sm.room.players(map, at)) do
        if p.hp > 0 then return end
    end
    local p = intruder()
    if p then
        band:go_to(MAP, p.room)
    elseif at == room(band.data.home) then
        band:dismiss()
    else
        band:go_to(MAP, room(band.data.home))
    end
end

-- the band's definition, for raid.lua
M.BAND = {
    pace = 15,
    arrive = 'Orcs and goblins come pounding in from %s!', leave = 'The orcs and goblins run off to %s.',
    arrived = function(_, band) hunt(band) end,
}

-- every long tick. `room_for(n)` is whether the raid may have n more out
function M.tick(ev, room_for)
    for _, band in ipairs(ev:bands('chasers')) do
        if band:at_end() then hunt(band) end
    end
    local p = intruder()
    if not p then return end
    ev.data.chase = (ev.data.chase or math.random(M.CHASE_MIN, M.CHASE_MAX)) - 1
    if ev.data.chase > 0 or not room_for(M.CHASERS) then return end
    ev.data.chase = nil
    local home = TENTS[math.random(#TENTS)]
    local band = ev:band('chasers', M.draw(M.CHASERS), { home = home }, { map = MAP, room = room(home) })
    if band then hunt(band) end
end

return M
