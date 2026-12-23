-- Silvermere in a raid (design/raid.md, section 4): who holds the city while it's on, how it's taken and freed,
-- and the real guards coming back. raid.lua has the event, and calls these from its stages.
--
-- The game's own guards, sheriff and mayor make way for the raid's (city_monsters.lua). `before_spawn` keeps the
-- game from making more of them until it's over.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local events = sm.require('packs.events.events')
local people = sm.require('packs.old_trade_road.raid.city_monsters')

local M = {}

M.WATCH = 3             -- watchmen in a group
M.WATCH_EVERY = 6       -- long ticks: 3 minutes
M.WATCH_MOST = 12       -- watchmen out at once
-- Long ticks until a fallen post is filled again: 7 and a half minutes. With nobody helping, 88 cities of 120 fell
-- (tests/raid_city.rs, raids_nobody_stops); at 10 about 1 in 4 did, and at 18 about 9 in 10.
M.POST_BACK = 15
M.HUNTERS = 4           -- real guards in a band, once the raid is broken
M.HUNTS = 3             -- such bands at once

local CITY = 1
local GATE, BANK, SHERIFF_ST = 47, 297, 102
local MAP = sm.id.map('old_trade_road')
local function road(name) return { map = MAP, room = sm.id.room(name, MAP) } end
local function city(room) return { map = CITY, room = room } end

-- By Crown Street, Bridge Street and Silver Street, then through the inn on the corner. raid.lua ends the raiders'
-- route with it.
M.ROUTE = { city(GATE), city(184), city(103), city(225), city(BANK) }

-- where the game posts guards along that way, and how many
local POSTS = { [245] = 1, [218] = 1, [184] = 2, [103] = 2, [104] = 1, [105] = 1, [106] = 1, [253] = 1, [254] = 1 }

-- Bridge Street with both its corners. A taken city is free once nobody holds these or the bank.
local BRIDGE_ST = { 184, 186, 187, 188, 189, 190, 103 }

-- the game's own: guardsman, elite guardsman, sheriff and mayor, and the rooms the last two come from
local GUARDS, SHERIFF, MAYOR = { [14] = true, [757] = true }, 40, 784
local MAYORS_ROOMS = { BANK, 101, 224 }

-- the rooms that hold a taken city
M.HOLD = { BANK, table.unpack(BRIDGE_ST) }

local raider = {}   -- [kind] = true, from raid.lua

-- ---------------------------------------------------------------- whose monsters the city gets

-- the raid, while the city's own guards are away: until it's broken
local function away()
    local ev = events.running('raid')
    return ev and ev.stage ~= 'hunt' and ev or nil
end

sm.room.on('before_spawn', { map = CITY }, function(ctx)
    local ev = GUARDS[ctx.monster] and away()
    if ev then
        local room = ctx.room.room
        -- a taken city gets no guards, and on the raiders' way `fill_posts` sees to them
        if ev.stage == 'taken' or POSTS[room] or room == BANK then
            ctx.refuse = true
        else
            ctx.monster = people.CITY_GUARD
            -- to send them home by, when it's over
            ev.data.lent = ev.data.lent or {}
            for _, r in ipairs(ev.data.lent) do if r == room then return end end
            table.insert(ev.data.lent, room)
        end
    elseif (ctx.monster == SHERIFF or ctx.monster == MAYOR) and away() then
        ctx.refuse = true
    end
end)

local function send_off(rooms, is)
    for _, room in ipairs(rooms) do
        for _, m in ipairs(sm.room.monsters(CITY, room)) do
            if is(m.number) then m:despawn('the raid') end
        end
    end
end

-- The real ones leave the raiders' way, and the bank is open to a fight. Again after a restart, when the server
-- has filled its rooms and protected the bank as ever.
local function clear_the_way()
    local rooms = { SHERIFF_ST, table.unpack(MAYORS_ROOMS) }
    for room in pairs(POSTS) do rooms[#rooms + 1] = room end
    send_off(rooms, function(kind) return GUARDS[kind] or kind == SHERIFF or kind == MAYOR end)
    sm.room.set_protected(CITY, BANK, false)
end

-- The city as it was. More than once does no harm: the game makes no second sheriff or mayor.
local function restore(ev)
    for _, type_name in ipairs{ 'post', 'chiefs', 'watch', 'runner', 'soldiers', 'army' } do
        for _, band in ipairs(ev:bands(type_name)) do band:dismiss() end
    end
    send_off(ev.data.lent or {}, function(kind) return kind == people.CITY_GUARD end)
    ev.data.lent = nil
    sm.room.spawn(CITY, SHERIFF_ST, { monster = SHERIFF })
    sm.room.spawn(CITY, BANK, { monster = MAYOR })
end

-- The bank's own protection. While there are raiders in it, it stays open to a fight.
function M.shut_bank() sm.room.set_protected(CITY, BANK, nil) end

-- ---------------------------------------------------------------- the raiders in the city

-- [room] = how many raiders are in it, pinned or not, along their way; and how many in all
local on_the_way
local function raiders()
    -- worked out the first time: the city's rooms aren't there yet while the packs load
    if not on_the_way then
        on_the_way = {}
        for _, r in ipairs(events.path(M.ROUTE)) do on_the_way[#on_the_way + 1] = r.room end
    end
    local out, all = {}, 0
    for _, room in ipairs(on_the_way) do
        for _, m in ipairs(sm.room.monsters(CITY, room)) do
            if raider[m.number] then out[room], all = (out[room] or 0) + 1, all + 1 end
        end
    end
    return out, all
end
M.raiders = raiders

local function held()
    local at = raiders()
    if at[BANK] then return true end
    for _, room in ipairs(BRIDGE_ST) do if at[room] then return true end end
    return false
end

-- A room holds 15 monsters, and one packed with raiders lets nobody in to fight them. So once they've nobody left
-- to go for, there's one band of them to a room: the others go on to an empty one, Bridge Street first.
local function spread(ev)
    local at = raiders()
    local empty, taken = {}, {}
    for _, list in ipairs{ BRIDGE_ST, on_the_way } do
        for _, room in ipairs(list) do
            if not at[room] and not taken[room] then
                taken[room] = true
                empty[#empty + 1] = room
            end
        end
    end
    local first = {}
    for _, band in ipairs(ev:bands('raiders')) do
        local map, room = band:where()
        if map == CITY and band:at_end() then
            if not first[room] then
                first[room] = true
            elseif empty[1] then
                band:go_to(CITY, table.remove(empty, 1))
            end
        end
    end
end

-- ---------------------------------------------------------------- while it stands

local function fill_posts(ev)
    local filled, due = {}, ev.data.posts
    for _, band in ipairs(ev:bands('post')) do
        local _, room = band:where()
        filled[room] = true
    end
    local at = raiders()
    for room, n in pairs(POSTS) do
        local key = 'r' .. room
        if filled[room] then
            due[key] = nil
        elseif not at[room] then
            due[key] = due[key] or ev.ticks + M.POST_BACK
            if ev.ticks >= due[key] then
                local kinds = {}
                for i = 1, n do kinds[i] = people.CITY_GUARD end
                if ev:band('post', kinds, nil, city(room)) then due[key] = nil end
            end
        end
    end
end

local function send_watch(ev)
    local out = 0
    for _, band in ipairs(ev:bands('watch')) do out = out + #band:monsters() end
    if out + M.WATCH > M.WATCH_MOST then return end
    ev:band('watch', { people.WATCHMAN, people.WATCHMAN, people.WATCHMAN })
end

-- the raid begins
function M.begin(ev)
    clear_the_way()
    ev.data.posts = {}
    for room in pairs(POSTS) do ev.data.posts['r' .. room] = ev.ticks end
    fill_posts(ev)
    ev:band('chiefs', { people.SHERIFF, people.MAYOR }, nil, city(BANK))
    send_watch(ev)
end

-- every long tick of the march
function M.tick(ev)
    fill_posts(ev)
    if ev.stage_ticks % M.WATCH_EVERY == 0 then send_watch(ev) end
end

-- a band of raiders has taken a step
function M.step(ev, band)
    local map, room = band:where()
    if map ~= CITY then return end
    if not ev.data.bells then
        ev.data.bells = true
        ev:say({ map = CITY }, 'Bells begin to ring along the west wall.', 'yellow')
    end
    -- those who come after the city has fallen stop on Bridge Street
    if ev.stage == 'taken' and not band.data.holds and room == GATE then
        band.data.holds = true
        band:go_to(CITY, BRIDGE_ST[math.random(#BRIDGE_ST)])
    end
end

-- ---------------------------------------------------------------- taken

function M.fall(ev)
    ev:say({ map = MAP }, 'The bells stop.', 'yellow')
    ev:say({ map = CITY }, 'The bells stop.', 'yellow')
end

-- every long tick of a taken city: whether it's free again
function M.taken_tick(ev)
    spread(ev)
    return not held()
end

-- No more raiders are coming: from here those in the city keep their places among the monsters that act until a
-- third of them are left.
function M.last_of_them(ev)
    local _, all = raiders()
    ev.data.last = all
end

function M.let_go(ev)
    if not ev.data.last then return end
    local _, all = raiders()
    if 3 * all > ev.data.last then return end
    ev.data.last = nil
    for _, band in ipairs(ev:bands('raiders')) do
        if band:where() == CITY then band:release() end
    end
end

-- ---------------------------------------------------------------- the raid is broken

-- Where each band of a type goes next: the raiders with the fewest others after them, of those in `rooms`.
-- Returns whether there are any.
function M.hunt_down(ev, type_name, rooms)
    local at = raiders()
    local left = false
    for _, room in ipairs(rooms or on_the_way) do left = left or at[room] ~= nil end
    if not left then return false end
    local after, bands = {}, ev:bands(type_name)
    for _, band in ipairs(bands) do
        if band.data.after then after[band.data.after] = (after[band.data.after] or 0) + 1 end
    end
    for _, band in ipairs(bands) do
        -- on its way somewhere, it's left alone until there's nobody there any more
        local after_whom = band.data.after
        if band:at_end() or after_whom and not at[after_whom] then
            local _, here = band:where()
            local best
            for _, room in ipairs(rooms or on_the_way) do
                if at[room] and (not best or (after[room] or 0) < (after[best] or 0)) then best = room end
            end
            if best ~= here and band:go_to(CITY, best) then
                after[best] = (after[best] or 0) + 1
                band.data.after = best
            end
        end
    end
    return true
end

local function send_hunters(ev)
    if not raiders()[BANK] then M.shut_bank() end
    return M.hunt_down(ev, 'hunters')
end

-- The real guards are back. Returns whether there's anybody for them to hunt.
function M.hunt(ev)
    restore(ev)
    for _, band in ipairs(ev:bands('raiders')) do
        local map, room = band:where()
        -- they've heard the horn, and stand where they are
        if map == CITY then band:go_to(CITY, room) end
    end
    spread(ev)
    return M.hunt_tick(ev)
end

function M.hunt_tick(ev)
    if #ev:bands('hunters') < M.HUNTS then
        local kinds = {}
        for i = 1, M.HUNTERS do kinds[i] = people.GUARDSMAN end
        local _, all = raiders()
        if all > 0 then ev:band('hunters', kinds, {}, city(SHERIFF_ST)) end
    end
    return send_hunters(ev)
end

-- ---------------------------------------------------------------- for raid.lua

M.KINDS = { people.CITY_GUARD, people.WATCHMAN, people.SHERIFF, people.MAYOR, people.GUARDSMAN, people.RUNNER,
    people.BODYGUARD, people.SOLDIER, people.VETERAN, people.OFFICER }

M.BANDS = {
    post = { pace = 15 },
    chiefs = { pace = 15, gone = function(ev) if ev.stage == 'march' then ev:go('taken') end end },
    watch = {
        pace = 15, route = { city(SHERIFF_ST), M.ROUTE[2], M.ROUTE[1], road('western_bridge_south') },
        arrive = 'Watchmen with pikes and lanterns come in from %s.', leave = 'The watchmen go off to %s.',
        -- Six go on to the middle of the bridge, and the others stay at this end: a room holds 15 monsters, and
        -- a full one would keep the raiders out.
        arrived = function(_, band)
            local middle, there = road('western_bridge'), 0
            for _, m in ipairs(sm.room.monsters(middle.map, middle.room)) do
                if m.number == people.WATCHMAN then there = there + 1 end
            end
            if select(2, band:where()) ~= middle.room and there + M.WATCH <= 2 * M.WATCH then
                band:go_to(middle.map, middle.room)
            end
        end,
    },
    hunters = {
        pace = 6,
        arrive = 'Guardsmen of Silvermere come running in from %s!', leave = 'The guardsmen run off to %s.',
    },
}

function M.set_raiders(kinds) for _, kind in ipairs(kinds) do raider[kind] = true end end

-- after a restart
function M.resume(ev)
    if ev.stage ~= 'hunt' then return clear_the_way() end
    if raiders()[BANK] then sm.room.set_protected(CITY, BANK, false) end
end

M.restore = restore

return M
