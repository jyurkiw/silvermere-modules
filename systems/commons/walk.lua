-- commons.walk: walks for packs, over silvermere's m:walk, p:walk and sm.room.exits.
--
--   local walk = sm.require('packs.commons.commons').walk
--
--   walk.monster(m, 'random', { forced = true, quiet = true, on_done = function(ok, why) end })
--   walk.player(p, 'north', { on_done = function(ok, why) end })
--   walk.way_back(from, to)          -- the direction out of `to` that leads to `from`, or nil
--   walk.shuffled_exits(map, room)   -- the room's exits, in a random order
--
-- A walk answers `true` and the way it went, or `false` and why not, as the engine's walks
-- do, and gives the same to `on_done` when there is one. Asked for in a blow's hooks, where
-- the engine's walks can't run, it is handed to `sm.after_blow`: it answers nil at once and
-- is made once the blow is over, its answer going to `on_done`. (So a `blow` hook can throw
-- the foe out of the room after the hit lands.)
--
-- `'random'` tries every exit of the room the monster is in when the walk is made, in an
-- order from `math.random`: the game's stream, or the scripts' own with the rng_guard pack.

local M = {}

local function done_arg(opts, usage)
  if opts ~= nil and type(opts) ~= 'table' then error(usage, 3) end
  local f = opts and opts.on_done
  if f ~= nil and type(f) ~= 'function' then error(usage, 3) end
  return f
end

-- now, or, in a blow's hooks, once the blow is over
local function made(go, on_done)
  if sm.tier() == 'blow' then
    sm.after_blow(function()
      local ok, why = go()
      if on_done then on_done(ok, why) end
    end)
    return nil
  end
  local ok, why = go()
  if on_done then on_done(ok, why) end
  return ok, why
end

-- The directions of the room's exits, in a random order.
function M.shuffled_exits(map, room)
  local exits = sm.room.exits(map, room)
  local dirs = {}
  for _, d in ipairs(sm.room.directions) do
    if exits[d] then dirs[#dirs + 1] = d end
  end
  for i = #dirs, 2, -1 do
    local j = math.random(1, i)
    dirs[i], dirs[j] = dirs[j], dirs[i]
  end
  return dirs
end

local monster_usage = "commons.walk.monster(m, direction or 'random' or { direction, ... }, "
  .. "{ forced, quiet, followers, on_done } or nil)"

-- `m:walk` with 'random' and on_done, and made after the blow in a blow's hooks.
function M.monster(m, dir, opts)
  if type(m) ~= 'table' then error(monster_usage, 2) end
  if type(dir) ~= 'string' and type(dir) ~= 'table' then error(monster_usage, 2) end
  local on_done = done_arg(opts, monster_usage)
  local walk_opts = nil
  if opts then
    walk_opts = { forced = opts.forced, quiet = opts.quiet, followers = opts.followers }
    if walk_opts.followers ~= nil and type(walk_opts.followers) ~= 'boolean' then
      error(monster_usage, 2)
    end
  end
  return made(function()
    local dirs = dir
    if dir == 'random' then
      local map, room = m.map, m.room
      -- gone: let the engine say so
      if map == nil then dirs = 'north' else dirs = M.shuffled_exits(map, room) end
      if #dirs == 0 then return false, 'no_exit' end
    end
    return m:walk(dirs, walk_opts)
  end, on_done)
end

local player_usage = 'commons.walk.player(p, direction, { on_done = function(ok, why) end } or nil)'

-- `p:walk` with on_done, and made after the blow in a blow's hooks.
function M.player(p, dir, opts)
  if type(p) ~= 'table' or type(dir) ~= 'string' then error(player_usage, 2) end
  local on_done = done_arg(opts, player_usage)
  return made(function() return p:walk(dir) end, on_done)
end

-- The direction out of `to` that leads back to `from` (each { map = n, room = n }), or nil:
-- exits needn't go both ways.
function M.way_back(from, to)
  local usage = 'commons.walk.way_back({ map = n, room = n }, { map = n, room = n })'
  if type(from) ~= 'table' or type(to) ~= 'table' then error(usage, 2) end
  if math.type(to.map) ~= 'integer' or math.type(to.room) ~= 'integer' then error(usage, 2) end
  local exits = sm.room.exits(to.map, to.room)
  for _, dir in ipairs(sm.room.directions) do
    local e = exits[dir]
    if e and e.map == from.map and e.room == from.room then return dir end
  end
  return nil
end

return M
