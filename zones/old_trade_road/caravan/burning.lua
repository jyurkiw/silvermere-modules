-- A wagon that burns where it was killed (design/trade_town.md, section 4), for 30 minutes, and then falls in on itself.
-- Everyone in the room takes 1 to 3 fire damage a round, players and monsters, less what they resist. Two wagons in
-- a room burn twice. With nobody in the game it hurts nobody.
--
-- It isn't a monster or an item: nobody can attack it, target it or put it out. Where they burn is in the pack's
-- sm.saved_world, by the clock, so a restart doesn't put one out early.
--
-- Returns { light(map, room), here(map, room) }: here is how many burn in a room.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
-- first: this folder comes before the road's own file, and what was there already keeps its numbers
sm.require('packs.old_trade_road.old_trade_road')

local M = {}

M.BURNS = 30 * 60      -- seconds
M.LEAST, M.MOST = 1, 3

local MAP, CITY = sm.id.map('old_trade_road'), 1

local fires   -- { { map, room, out = when }, ... }, read when it's first wanted

local function burning()
    fires = fires or sm.saved_world().burning_wagons or {}
    return fires
end

local function keep() sm.saved_world().burning_wagons = #fires > 0 and fires or nil end

function M.light(map, room)
    table.insert(burning(), { map = map, room = room, out = sm.now() + M.BURNS })
    keep()
end

function M.here(map, room)
    local n = 0
    for _, f in ipairs(burning()) do
        if f.map == map and f.room == room then n = n + 1 end
    end
    return n
end

sm.room.on('after_enter', { maps = { MAP, CITY }, who = 'player' }, function(ctx, p)
    local n = M.here(ctx.room.map, ctx.room.room)
    if n == 1 then
        p:tell('A trade wagon burns in the road, canvas and all. You can feel it from here.', 'red')
    elseif n > 1 then
        p:tell(('%d trade wagons burn in the road, hub to hub. You can feel it from here.'):format(n), 'red')
    end
end)

local function scorch(f)
    for _, p in ipairs(sm.room.players(f.map, f.room)) do
        for _, pet in ipairs(p:pets()) do
            if pet.map == f.map and pet.room == f.room then
                pet:damage { amount = math.random(M.LEAST, M.MOST), element = 'fire' }
            end
        end
        local dealt = p:damage { amount = math.random(M.LEAST, M.MOST), element = 'fire' }
        if dealt > 0 then p:tell(('The burning wagon scorches you for %d damage!'):format(dealt), 'red') end
    end
    for _, m in ipairs(sm.room.monsters(f.map, f.room)) do
        m:damage { amount = math.random(M.LEAST, M.MOST), element = 'fire' }
    end
end

sm.on('round_tick', function()
    if #burning() == 0 or #sm.players() == 0 then return end
    -- a copy: a wagon the fire kills lights another
    for _, f in ipairs { table.unpack(burning()) } do scorch(f) end
end)

sm.on('long_tick', function()
    if #burning() == 0 then return end
    local left = {}
    for _, f in ipairs(fires) do
        if sm.now() < f.out then
            left[#left + 1] = f
        else
            sm.room.tell(f.map, f.room, 'The wagon falls in on itself in a great heap of sparks, and that\'s the end of it.')
        end
    end
    if #left < #fires then
        fires = left
        keep()
    end
end)

return M
