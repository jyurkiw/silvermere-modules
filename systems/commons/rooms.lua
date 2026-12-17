-- commons.rooms: a zone's rooms built from a list of directions, each joined to the next both
-- ways, with descriptions written from a shared base.
--
--   local rooms = sm.require('packs.commons.commons').rooms
--
--   rooms.build_rooms_from_path { pack = 'old_trade_road',
--     path = { rooms.W, rooms.W, rooms.NW }, origin = M.GATE,
--     map = M.MAP, path_id_base = 'trade_road_%d', path_map_name = 'The Old Trade Road',
--     path_addendum_list = { [2] = 'Flies swarm ...' }, room_blueprints = { ... } }
--   rooms.build_room_desc(opts)          -- one room's description, with its exits sentence
--   rooms.room_blueprint_factory(base)   -- a fresh opts table for build_room_desc
--
-- Everything here runs at load, as sm.define does. README.md beside this file has each
-- function's fields.
--
-- `pack` is the calling pack's name, and required. The server names a record by the pack of
-- the file that calls sm.define, which here is commons, so the builders write each name in
-- full (`old_trade_road:trade_road_1`) to make the rooms the calling pack's own.

local M = {}

-- `name` in `pack`'s namespace; a name that already has one is left as it is.
local function qualify(pack, name)
  if type(name) ~= 'string' or name:find(':', 1, true) then return name end
  return pack .. ':' .. name
end

M.N = 'north'
M.NE = 'northeast'
M.E = 'east'
M.SE = 'southeast'
M.S = 'south'
M.SW = 'southwest'
M.W = 'west'
M.NW = 'northwest'
M.U = 'up'
M.D = 'down'

-- The opposite of each direction: the way back out of a room entered going `dir`.
M.BACK = {
  [M.N] = M.S, [M.S] = M.N, [M.E] = M.W, [M.W] = M.E,
  [M.NE] = M.SW, [M.SW] = M.NE, [M.NW] = M.SE, [M.SE] = M.NW,
  [M.U] = M.D, [M.D] = M.U,
}

-- A room's description: `room_desc`, then `adder_detail` when given, then a sentence naming
-- the exits in `directions_out`, in that order.
function M.build_room_desc(opts)
  local adder_detail = opts.adder_detail and (' ' .. opts.adder_detail) or ''
  local dirs = opts.directions_out
  -- no obvious exits: no exits sentence
  if #dirs == 0 then return opts.room_desc .. adder_detail end

  local verb = opts.verb_list[1]
  local exits
  if #dirs == 1 then
    exits = dirs[1]
  else
    -- three or more exits: the crossroads verb
    if #dirs > 2 then verb = opts.verb_list[2] end
    exits = dirs[1]
    -- the middle exits, then the last with its 'and'
    for i = 2, #dirs - 1 do
      exits = exits .. opts.room_exit_addt:format(dirs[i])
    end
    exits = exits .. opts.room_exit_addt_final:format(dirs[#dirs])
  end
  return opts.room_desc .. adder_detail .. opts.room_exit_desc:format(verb, exits)
end

-- A fresh opts table for build_room_desc with base's description fields. Set
-- `directions_out` (and `adder_detail`, which may stay nil) for each room.
function M.room_blueprint_factory(base)
  return {
    directions_out = nil,
    room_desc = base.room_desc,
    verb_list = base.verb_list,
    room_exit_desc = base.room_exit_desc,
    room_exit_addt = base.room_exit_addt,
    room_exit_addt_final = base.room_exit_addt_final,
    adder_detail = nil,
  }
end

-- Defines one room a step of `opts.path`, each joined to the one before (the first to
-- `opts.origin`) and the one after.
function M.build_rooms_from_path(opts)
  local pack = opts.pack
  if type(pack) ~= 'string' or pack == '' then
    error("commons.rooms.build_rooms_from_path: pack is the calling pack's name, so the "
      .. 'rooms are its own', 2)
  end
  local path = opts.path
  local addenda = opts.path_addendum_list or {}
  for i = 1, #path do
    local back = M.BACK[path[i]]
    local exits = {
      [back] = qualify(pack, i == 1 and opts.origin or opts.path_id_base:format(i - 1)),
    }
    -- the description names the way back first, then the way on
    local directions_out = { back }
    local on = path[i + 1]
    if on then
      exits[on] = qualify(pack, opts.path_id_base:format(i + 1))
      directions_out[2] = on
    end

    local blueprint = M.room_blueprint_factory(opts.room_blueprints)
    blueprint.directions_out = directions_out
    blueprint.adder_detail = addenda[i]

    sm.define.room {
      id = qualify(pack, opts.path_id_base:format(i)),
      map = opts.map,
      name = opts.path_map_name,
      desc = M.build_room_desc(blueprint),
      exits = exits,
    }
  end
end

return M
