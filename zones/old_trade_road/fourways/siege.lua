-- The siege of Fourways (design/trade_town.md, section 2, "The siege"): on every one of the seven roads, a war band
-- of gnolls, hobgoblins and orcs keeps to the far end of the last four rooms before the gate, and a royal army
-- patrol of four walks those rooms from the gate and back. They fight wherever they meet. It's how the place is,
-- not an event.
--
--   * Only near players: in the gate, on those four rooms, or on the two past them. With nobody there for 15
--     seconds, both sides are gone.
--   * At most CAP of them are out, over all seven roads. A road with players out on it comes before one with
--     players only in its gate, which gives up its own if it must.
--   * The bands keep out of the two rooms next to the gate, and a band that's been killed isn't made up for three
--     minutes. So the way in and out is never shut for good.
--   * Neither side goes into the post: the script never walks them there, and the gates' rooms refuse them anyway.
--   * The soldiers turn on outlaws, as the guards do.
--
-- Returns { SIDES, CAP, APPROACHES, ready(), enlist(side, kinds) }: SIDES is { horde = { kinds }, army = { kinds } },
-- who is at war round the post, and enlist adds kinds that something else sends there: they're fought, but the siege
-- never puts them out. APPROACHES is, once ready() has run, { [i] = { name, gate, rooms, past } } by room number, rooms[1]
-- next to the gate.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local camp = sm.require('packs.old_trade_road.army_camp')
local fighters = sm.require('packs.old_trade_road_monsters.monsters.tribe_fighters')
local northern = sm.require('packs.old_trade_road.monsters.northern')
local ROADS = sm.require('packs.old_trade_road.fourways.roads_out').ROADS
local SOLDIER = sm.require('packs.old_trade_road.monsters.fourways_soldiers').PATROL

local M = {}

M.SIDES = {
    horde = { fighters.ORC_WARRIOR, fighters.ORC_BERSERKER, northern.GNOLL_SCOUT, northern.GNOLL_AXEMAN,
        northern.HOBGOBLIN },
    army = { SOLDIER },
}
M.CAP = 24                  -- of both sides, over all the roads
M.PATROL = 4
M.BAND_MIN, M.BAND_MAX = 3, 5
M.DEPTH = 4                 -- rooms of each road that they fight over
M.PAST = 2                  -- rooms beyond those from which a player is still near
M.APPROACHES = {}

-- in medium ticks of 3 seconds
local LINGER = 5            -- with nobody near before they're gone
local PACE = 4              -- a patrol's room
local REST = 10             -- a patrol at the gate end, before it sets out again
local BAND_PACE, BAND_STEP_PCT = 5, 30
-- in seconds
local BAND_AGAIN, PATROL_AGAIN = 3 * 60, 2 * 60

-- the band's kinds, by weight
local BAND = {
    { fighters.ORC_WARRIOR, 4 }, { fighters.ORC_BERSERKER, 2 }, { northern.GNOLL_SCOUT, 3 },
    { northern.GNOLL_AXEMAN, 3 }, { northern.HOBGOBLIN, 1 },
}

local MAP
local side_of = {}          -- [kind] = 'horde' or 'army'
for side, kinds in pairs(M.SIDES) do
    for _, kind in ipairs(kinds) do side_of[kind] = side end
end
local begun = false

function M.enlist(side, kinds)
    for _, kind in ipairs(kinds) do side_of[kind] = side end
end

local provoked = {}         -- [soldier's id] = the name of the player who struck at him

-- ---------------------------------------------------------------- who is where

local function players(room) return sm.room.players(MAP, room) end

local function somebody(rooms)
    for _, room in ipairs(rooms) do
        if #players(room) > 0 then return true end
    end
    return false
end

local function outlaws(list)
    local out = {}
    for _, p in ipairs(list) do
        if p.evil >= camp.OUTLAW then out[#out + 1] = p end
    end
    return out
end

local function by_side(room)
    local out = { horde = {}, army = {} }
    for _, m in ipairs(sm.room.monsters(MAP, room)) do
        local side = side_of[m.number]
        if side then table.insert(out[side], m) end
    end
    return out
end

-- a group's monsters that are alive, forgetting the others
local function living(group)
    local out, left = {}, {}
    for _, x in ipairs(group.members) do
        local m = sm.monster(x.id)
        if m and m.number == x.kind and m.hp > 0 then
            out[#out + 1], left[#left + 1] = m, x
        else
            provoked[x.id] = nil
        end
    end
    group.members = left
    return out
end

local function index_of(a, m)
    if m.map ~= MAP then return nil end
    for i, room in ipairs(a.rooms) do
        if m.room == room then return i end
    end
end

-- ---------------------------------------------------------------- putting them out, and taking them away

local function add(a, group, kind, i)
    local m = sm.room.spawn(MAP, a.rooms[i], { monster = kind, no_delay = true, crowd = true })
    if not m then return false end
    m:pin()
    group.members[#group.members + 1] = { id = m.id, kind = kind }
    return true
end

local function tell(room, text)
    if #players(room) > 0 then sm.room.tell(MAP, room, text) end
end

local function draw()
    local total = 0
    for _, k in ipairs(BAND) do total = total + k[2] end
    local n = math.random(total)
    for _, k in ipairs(BAND) do
        n = n - k[2]
        if n <= 0 then return k[1] end
    end
end

-- everything of an approach goes, but for one that has a player with it
local function take_away(a)
    for _, group in ipairs({ a.patrol, a.band }) do
        local left = {}
        for _, m in ipairs(living(group)) do
            if #sm.room.players(m.map, m.room) > 0 then
                left[#left + 1] = { id = m.id, kind = m.number }
            else
                provoked[m.id] = nil
                m:despawn('nobody near the siege')
            end
        end
        group.members = left
        group.was = #left > 0
    end
end

-- Makes a group that's gone again, once its wait is over and there's room under the cap.
local function fill_band(a, free, now)
    local band = a.band
    if #band.members > 0 or now < band.after or free < M.BAND_MIN then return end
    local n = math.min(free, math.random(M.BAND_MIN, M.BAND_MAX))
    band.at = math.random(M.DEPTH - 1, M.DEPTH)
    band.wait = BAND_PACE
    for _ = 1, n do add(a, band, draw(), band.at) end
    band.was = #band.members > 0
    if band.was then tell(a.rooms[band.at], 'Something comes up out of the ground beside the road.') end
end

local function count()
    local n = 0
    for _, a in ipairs(M.APPROACHES) do n = n + #a.patrol.members + #a.band.members end
    return n
end

-- Room under the cap for a road with players out on it: the roads with players only in their gates give up theirs.
local function make_room(wanted)
    for _, a in ipairs(M.APPROACHES) do
        if M.CAP - count() >= wanted then return end
        if not a.out_there then take_away(a) end
    end
end

local function fill_patrol(a, free, now)
    local patrol = a.patrol
    if #patrol.members > 0 or now < patrol.after or free < M.PATROL then return end
    patrol.at, patrol.going, patrol.wait = 1, 1, PACE
    for _ = 1, M.PATROL do add(a, patrol, SOLDIER, 1) end
    patrol.was = #patrol.members > 0
    if patrol.was then
        tell(a.gate, 'A patrol files out, and the gate bangs shut behind it.')
        tell(a.rooms[1], 'A patrol comes out of the gate, hitching up its belts.')
    end
end

-- ---------------------------------------------------------------- walking

-- each member of a group a room nearer to `group.at`; those there already stay
local function close_up(a, group, list)
    local moved = {}
    for _, m in ipairs(list) do
        local i = index_of(a, m)
        if i and i ~= group.at then
            local to = i < group.at and i + 1 or i - 1
            m:stop()
            if m:walk(a.way[i][to], { any_area = true, quiet = true }) then moved[i] = to end
        end
    end
    for i, to in pairs(moved) do
        tell(a.rooms[i], group.leaves)
        tell(a.rooms[to], group.comes)
    end
end

-- One that has gone after somebody, off the four rooms, goes once it has nobody with it.
local function strays(a, group)
    local left = {}
    for _, m in ipairs(living(group)) do
        if index_of(a, m) or #sm.room.players(m.map, m.room) > 0 then
            left[#left + 1] = { id = m.id, kind = m.number }
        else
            m:despawn('off its road, with nobody to follow')
        end
    end
    group.members = left
    return living(group)
end

local function march(a)
    local patrol = a.patrol
    local list = strays(a, patrol)
    if #list == 0 then return end
    for _, m in ipairs(list) do
        local i = index_of(a, m)
        if i and (#by_side(m.room).horde > 0 or #outlaws(players(m.room)) > 0) then
            patrol.at = i   -- it stands and fights, and the rest come to him
            close_up(a, patrol, list)
            return
        end
    end
    patrol.wait = patrol.wait - 1
    if patrol.wait > 0 then return end
    patrol.wait = PACE
    if patrol.at >= M.DEPTH then patrol.going = -1 end
    if patrol.at <= 1 then patrol.going = 1 end
    patrol.at = math.max(1, math.min(M.DEPTH, patrol.at + patrol.going))
    close_up(a, patrol, list)
    -- back at the gate: it waits there a while
    if patrol.at == 1 then patrol.wait = REST end
end

-- in a fight with anybody, a trade caravan's people among them (caravan/sides.lua)
local function busy(m)
    local foe = m:target()
    return foe ~= nil and foe.map == m.map and foe.room == m.room
end

local function prowl(a)
    local band = a.band
    local list = strays(a, band)
    if #list == 0 then return end
    for _, m in ipairs(list) do
        if #players(m.room) > 0 or #by_side(m.room).army > 0 or busy(m) then return end
    end
    band.wait = band.wait - 1
    if band.wait <= 0 then
        band.wait = BAND_PACE
        if math.random(100) <= BAND_STEP_PCT then
            band.at = band.at == M.DEPTH and M.DEPTH - 1 or M.DEPTH
        end
    end
    close_up(a, band, list)
end

-- ---------------------------------------------------------------- the ticks

-- The first tick: the way from each room to the next is read, now there are rooms, and whatever an earlier run of
-- the scripts left standing goes.
local function begin()
    begun = true
    for _, a in ipairs(M.APPROACHES) do
        for i, room in ipairs(a.rooms) do
            a.way[i] = {}
            local exits = sm.room.exits(MAP, room)
            for _, dir in ipairs(sm.room.directions) do
                local e = exits[dir]
                for _, j in ipairs({ i - 1, i + 1 }) do
                    if e and e.map == MAP and e.room == a.rooms[j] then a.way[i][j] = dir end
                end
            end
            for _, m in ipairs(sm.room.monsters(MAP, room)) do
                if side_of[m.number] then m:despawn('left over from before') end
            end
        end
    end
end

sm.on('medium_tick', function()
    if not MAP then return end
    if not begun then begin() end
    local now = sm.now()
    local near = {}
    for _, a in ipairs(M.APPROACHES) do
        -- a group that was there and isn't has been killed
        for _, group in ipairs({ a.patrol, a.band }) do
            if #living(group) == 0 and group.was then
                group.was, group.after = false, now + group.again
            end
        end
        a.out_there = somebody(a.rooms) or somebody(a.past)
        if a.out_there or #players(a.gate) > 0 then
            a.quiet = 0
            -- those with players out on the road first
            table.insert(near, a.out_there and 1 or #near + 1, a)
        else
            a.quiet = a.quiet + 1
            if a.quiet >= LINGER then take_away(a) end
        end
    end
    for _, a in ipairs(near) do
        if a.out_there then
            local wanted = 0
            if #a.band.members == 0 and now >= a.band.after then wanted = M.BAND_MAX end
            if #a.patrol.members == 0 and now >= a.patrol.after then wanted = wanted + M.PATROL end
            if wanted > 0 then make_room(wanted) end
        end
        fill_band(a, M.CAP - count(), now)
        fill_patrol(a, M.CAP - count(), now)
        march(a)
        prowl(a)
    end
end)

local AT_WAR = { wild = true, unseen = true }

-- Whom each one fights next round in a room. A soldier keeps to the enemy he has, but turns on an outlaw, and on
-- whoever struck him. The horde draws again each round when there are players, from them and the soldiers alike.
local function take_sides(room)
    local sides = by_side(room)
    local here = players(room)
    local wanted = outlaws(here)
    for _, m in ipairs(sides.army) do
        local struck = false
        for _, p in ipairs(here) do
            if p.name == provoked[m.id] then struck = true end
        end
        if #wanted > 0 then
            m:stop()
            m:anger(wanted[math.random(#wanted)])
        elseif struck then
            m:stop()   -- the game has him fight back
        elseif #sides.horde > 0 and not m:target() then
            m:attack(sides.horde[math.random(#sides.horde)], AT_WAR)
        end
    end
    local foes = sides.army
    if #foes == 0 then return end
    for _, m in ipairs(sides.horde) do
        if #here > 0 and math.random(#foes + #here) > #foes then
            m:stop()
        elseif #here > 0 or not m:target() then
            m:attack(foes[math.random(#foes)], AT_WAR)
        end
    end
end

sm.on('round_tick', function()
    for _, a in ipairs(M.APPROACHES) do
        if #a.patrol.members + #a.band.members > 0 then
            for _, room in ipairs(a.rooms) do take_sides(room) end
        end
    end
end)

sm.on('hit_roll', function(attacker, defender)
    -- a player: a monster has a number
    if attacker.number == nil and defender.number == SOLDIER then provoked[defender.id] = attacker.name end
end)

-- ---------------------------------------------------------------- the roads

-- once the rooms are defined
function M.ready()
    MAP = sm.id.map('old_trade_road')
    local function room(name) return sm.id.room(name, MAP) end
    local function approach(name, gate, id)
        local a = { name = name, gate = room(gate), rooms = {}, past = {}, way = {}, quiet = 0,
            patrol = { members = {}, after = 0, again = PATROL_AGAIN, leaves = 'The patrol moves off.',
                comes = 'A royal army patrol tramps up.' },
            band = { members = {}, after = 0, again = BAND_AGAIN, leaves = 'The war band shifts its ground.',
                comes = 'A war band slouches up, in no hurry.' } }
        for i = 1, M.DEPTH + M.PAST do
            table.insert(i <= M.DEPTH and a.rooms or a.past, room(id(i)))
        end
        M.APPROACHES[#M.APPROACHES + 1] = a
    end
    approach('south', 'fourways_south_gate', function(i) return 'north_road_' .. 61 - i end)
    for _, r in ipairs(ROADS) do
        approach(r.id:match('^(.-)_road'), r.gate, function(i) return r.id:format(i) end)
    end
    for _, a in ipairs(M.APPROACHES) do
        for i, from in ipairs(a.rooms) do
            -- for tools that draw the world
            if sm.define.lair then
                local kinds = i >= M.DEPTH - 1 and { SOLDIER, table.unpack(M.SIDES.horde) } or { SOLDIER }
                sm.define.lair{ map = MAP, room = from, monsters = kinds, max = M.PATROL + M.BAND_MAX }
            end
        end
    end
end

return M
