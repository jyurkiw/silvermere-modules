-- The Newhaven arena (design/newhaven-arena.md): the stock Arena room type rebuilt from room
-- hooks, so no room in the game needs that type.
--
--   * rooms 2150 and 2155 on map 1 become Normal rooms that spawn nothing of their own
--   * a player above the room's level cap (3 and 1, the stock rooms' maxlevel) can't walk
--     in; one who arrives another way (a teleport, a summons) is sent back where they came
--     from
--   * each combat round, a room with more players than wild monsters spawns one from the
--     arena's group, levels 1 to the cap, 90 times in 100, with no regeneration delay

local M = {}

local S = sm.settings() or {}
if math.type(S.chance) ~= 'integer' or S.chance < 0 or S.chance > 100 then
  error('newhaven-arena: settings.chance must be a whole number from 0 to 100', 0)
end
if math.type(S.group) ~= 'integer' or S.group < 0 then
  error('newhaven-arena: settings.group must be a whole number, 0 or more', 0)
end
M.CHANCE = S.chance
M.GROUP = S.group

M.MAP = 1
-- room number: level cap
M.CAPS = { [2150] = 3, [2155] = 1 }
M.ROOMS = {}
for room in pairs(M.CAPS) do M.ROOMS[#M.ROOMS + 1] = room end
table.sort(M.ROOMS)

M.TOO_HIGH = 'You have progressed too far for this room.'
M.SENT_BACK = 'You have progressed too far for the arena, and find yourself back where you were.'

-- Normal rooms: the stock spawn pass makes nothing in a room with no level band, so the
-- spawns below are the only ones
for _, room in ipairs(M.ROOMS) do
  sm.define.room{ change = { map = M.MAP, room = room }, room_type = 'Normal',
                  minlevel = 0, maxlevel = 0 }
end

--- The level cap of the room `key` (`{ map, room }`), or nil when it isn't an arena room.
function M.cap(key)
  return key and key.map == M.MAP and M.CAPS[key.room] or nil
end

--- Whether the player may be in the room `key`.
function M.allowed(p, key)
  local cap = M.cap(key)
  return cap == nil or p.level <= cap
end

local arena = { map = M.MAP, rooms = M.ROOMS, who = 'player' }

sm.room.on('before_enter', arena, function(ctx, p)
  if ctx.forced then return end
  if not M.allowed(p, ctx.room) then return M.TOO_HIGH end
end)

-- a teleport or a summons can't be refused: send them back, if they may be there
sm.room.on('after_enter', arena, function(ctx, p)
  if not ctx.forced or M.allowed(p, ctx.room) then return end
  local from = ctx.from
  if from and M.allowed(p, from) and sm.room.move(from.map, from.room, p) then
    p:tell(M.SENT_BACK)
  end
end)

sm.room.on('tick', arena, function(ctx)
  local map, room = ctx.room.map, ctx.room.room
  if #sm.room.players(map, room) <= #sm.room.monsters(map, room) then return end
  if math.random(100) > M.CHANCE then return end
  sm.room.spawn(map, room, { group = M.GROUP, minlevel = 1, maxlevel = M.cap(ctx.room),
                             no_delay = true })
end)

return M
