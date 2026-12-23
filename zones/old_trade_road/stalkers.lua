-- The goblin stalkers of the old goatpath (design/goatpath.md, section 4). Two or three of them are always
-- out, pinned, so they roam with nobody near.
--
--   * Every medium tick, one with nobody to fight takes a step 35% of the time, without a word.
--   * They keep to the goatpath's rooms, and cross the road at trade_road_36 without stopping.
--   * Its first blow after it has come into a room is a backstab, for one and a half times the damage.
--     Hit or miss, the blows after it are ordinary.
--   * When a death leaves fewer than two, another comes at once, away from any player. The third is back
--     5 minutes after the last death.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')

local M = {}

M.STALKER = sm.require('packs.old_trade_road.monsters.goblin_stalker')
M.FEWEST, M.MOST = 2, 3
M.THIRD_AFTER = 5 * 60    -- seconds
M.STEP_PCT = 35
local HOLD = 2            -- medium ticks it stands its ground after a blow
local MAP = sm.id.map('old_trade_road')
local WALK = { any_area = true, quiet = true }

local rooms = {}          -- the room numbers they start in
local theirs = {}         -- [room number] = true: where they may walk, the crossing too
local crossing            -- the road's room 36
local look = true         -- look for them: a restart leaves them where they were
local third_at = 0        -- when the third may come

-- by id: { hold = ticks it still stands, unseen = its next blow is a backstab, from = the room before }
local out = {}

local function met(m)
    out[m.id] = { hold = 0, unseen = true }
    m:pin()
end

local function find()
    look = false
    for room in pairs(theirs) do
        for _, m in ipairs(sm.room.monsters(MAP, room)) do
            if m.number == M.STALKER and not out[m.id] then met(m) end
        end
    end
end

-- The ways a stalker may go from a room: { { direction, room }, ... }.
local function ways(room)
    local exits, list = sm.room.exits(MAP, room), {}
    for _, dir in ipairs(sm.room.directions) do
        local e = exits[dir]
        if e and e.map == MAP and e.kind == 'normal' and theirs[e.room] then
            list[#list + 1] = { dir, e.room }
        end
    end
    return list
end

local function watched(room)
    if #sm.room.players(MAP, room) > 0 then return true end
    for _, way in ipairs(ways(room)) do
        if #sm.room.players(MAP, way[2]) > 0 then return true end
    end
    return false
end

-- One more, in a room with no player in it or beside it. With players all along the path, none.
local function another()
    local from = math.random(#rooms)
    for i = 0, #rooms - 1 do
        local room = rooms[(from + i - 1) % #rooms + 1]
        if not watched(room) then
            local m = sm.room.spawn(MAP, room, { monster = M.STALKER, no_delay = true, crowd = true })
            if m then met(m) end
            return m ~= nil
        end
    end
    return false
end

local function step(m, now)
    local list = ways(m.room)
    if m.room == crossing and #list > 1 then
        -- over the road, not back the way it came
        for i, way in ipairs(list) do
            if way[2] == now.from then table.remove(list, i) break end
        end
    elseif math.random(100) > M.STEP_PCT then
        return
    end
    if #list == 0 then return end
    local before = m.room
    if m:walk(list[math.random(#list)][1], WALK) then
        now.from, now.unseen = before, true
    end
end

sm.on('medium_tick', function()
    if #rooms == 0 then return end
    if look then find() end
    local alive = 0
    for id, now in pairs(out) do
        local m = sm.monster(id)
        if m == nil or m.number ~= M.STALKER or m.hp <= 0 then
            out[id] = nil
        elseif #sm.room.players(m.map, m.room) > 0 then
            -- it has found somebody
            alive = alive + 1
        elseif now.hold > 0 then
            now.hold = now.hold - 1
            alive = alive + 1
        elseif m.map ~= MAP or not theirs[m.room] then
            -- it ran after someone, off the path, and lost them: it's as good as home
            out[id] = nil
            m:despawn('off the goatpath, with nobody to follow')
        else
            alive = alive + 1
            step(m, now)
        end
    end
    while alive < M.FEWEST or (alive < M.MOST and sm.now() >= third_at) do
        if not another() then break end
        alive = alive + 1
    end
end)

sm.on('monster_loot', function(m)
    if m.number ~= M.STALKER then return end
    out[m.id] = nil
    third_at = sm.now() + M.THIRD_AFTER
end)

-- ---------------------------------------------------------------- the backstab

-- by id: the blow being struck is the backstab
local stabbing = {}

sm.on('hit_roll', function(attacker, defender)
    if defender.number == M.STALKER and out[defender.id] then out[defender.id].hold = HOLD end
    if attacker.number ~= M.STALKER then return end
    local now = out[attacker.id]
    stabbing[attacker.id] = now and now.unseen or nil
    if now then now.unseen, now.hold = false, HOLD end
end)

sm.on('damage_roll', function(attacker, defender, r)
    if attacker.number ~= M.STALKER or not stabbing[attacker.id] then return end
    stabbing[attacker.id] = nil
    r.damage = r.damage * 3 // 2
    -- a player: a monster has a number
    if defender.number == nil then
        defender:tell(('The %s steps out from behind you!'):format(attacker.name), 'red')
    end
end)

-- The rooms have their numbers: `ids` are the goatpath's, by name. They come on the next medium tick.
function M.ready(ids)
    for i, id in ipairs(ids) do
        rooms[i] = sm.id.room(id, MAP)
        theirs[rooms[i]] = true
    end
    crossing = sm.id.room('trade_road_36', MAP)
    theirs[crossing] = true
end

return M
