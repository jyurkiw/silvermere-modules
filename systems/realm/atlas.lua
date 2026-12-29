-- realm.zone: a zone past Fourways, and where its rooms are. The rooms themselves are the pack's `areas/*.json`.
--
-- Every zone begins at the last room of one road out of Fourways, its own 0,0 here: x grows to the east and y to the
-- north, one step a room, and up and down change z. It has the wedge 22.5 degrees either side of the way the road goes.
--
--   local zone = realm.zone{ pack = 'red_valley', name = 'The Red Valley', road = 'southeast_road' }
--   zone:open_road{ name = 'Through the Landslide', to = 'tunnel_mouth', desc = '...' }     -- the road's last room, and the way on
--   zone:room('well')        -- its number
--   zone.where.well          -- { x, y, z }
--   zone:tagged('street')    -- the names of the rooms with that tag, in the drawings' order
--
-- README.md has the rest.

local sm = sm or require('tools.mock_sm.mock_sm')
local rb = sm.require('packs.commons.commons').at_least(2).rooms
local areas = sm.require('packs.commons.areas')

local M = {}

-- The last room of each road out of Fourways, and the way it goes. The old trade road's own test holds these to it.
M.ROADS = {
    southeast_road = { x = 21, y = -16, dx = 1, dy = -1, dir = rb.SE },
    west_road = { x = -24, y = 1, dx = -1, dy = 0, dir = rb.W },
    east_road = { x = 24, y = 0, dx = 1, dy = 0, dir = rb.E },
    northeast_road = { x = 21, y = 17, dx = 1, dy = 1, dir = rb.NE },
    northwest_road = { x = -20, y = 17, dx = -1, dy = 1, dir = rb.NW },
    pass_road = { x = 0, y = 22, dx = 0, dy = 1, dir = rb.N },
}
M.TAN = 0.41421356   -- of 22.5 degrees
-- Where the crossroads of Fourways is in the world, as the areas' `at` has it.
M.CROSSROADS = { x = -3, y = 80 }

M.zones = {}         -- by pack

--- Whether a zone pack is installed: { name, road, ... } or nil. For play, when every pack has loaded.
function M.installed(pack) return M.zones[pack] end

local function fail(fmt, ...) error(('realm: ' .. fmt):format(...), 0) end

local Zone = {}
Zone.__index = Zone

function M.zone(opts)
    for _, k in ipairs{ 'pack', 'name', 'road' } do
        if type(opts[k]) ~= 'string' then fail('zone{ pack, name, road }: %s is missing', k) end
    end
    local road = M.ROADS[opts.road] or fail('there is no road %s', opts.road)
    if M.zones[opts.pack] then fail('%s is a zone already', opts.pack) end
    local z = setmetatable({
        pack = opts.pack, name = opts.name, road = opts.road, apex = road,
        map = sm.id.map(opts.pack .. ':' .. opts.pack), at = {}, where = {}, tags = {}, count = 0,
    }, Zone)
    sm.define.map{ map = z.map, name = opts.name }
    M.zones[opts.pack] = z
    for _, r in ipairs(sm.area_rooms(opts.pack)) do
        if r.map ~= opts.pack then fail('%s: its `map` is %s, and the zone has one map, %s', r.area, r.map, opts.pack) end
        if not r.at then fail('%s: it needs `at`, its place in the world', r.area) end
        z:claim(r.area, r.id, r.at[1] - M.CROSSROADS.x - road.x, r.at[2] - M.CROSSROADS.y - road.y, r.at[3])
        for _, tag in ipairs(r.tags) do
            z.tags[tag] = z.tags[tag] or {}
            table.insert(z.tags[tag], r.id)
        end
    end
    z:keep()
    return z
end

--- Whether x,y (from the end of the road) is in the zone's wedge.
function Zone:inside(x, y)
    local a = self.apex
    local n = a.dx * a.dx + a.dy * a.dy
    local along = (x * a.dx + y * a.dy) / n ^ 0.5
    local across = math.abs(x * a.dy - y * a.dx) / n ^ 0.5
    return along > 0 and across <= along * M.TAN + 1e-6
end

--- The number of one of the zone's rooms, for hooks and quests.
function Zone:room(id) return sm.id.room(self.pack .. ':' .. id, self.map) end

--- The names of the rooms with a tag, in the order they're drawn.
function Zone:tagged(tag) return self.tags[tag] or fail('%s: no room has the tag %s', self.pack, tag) end

-- keeps x,y,z for the room `id`
function Zone:claim(area, id, x, y, z)
    if not self:inside(x, y) then
        fail('%s: %s at %d,%d is outside the wedge of the %s', area, id, x, y, self.road)
    end
    local key = ('%d,%d,%d'):format(x, y, z)
    if self.at[key] then fail('%s: %s at %s is on top of %s', area, id, key, self.at[key]) end
    if self.where[id] then fail('%s: there is a room %s already', area, id) end
    self.at[key], self.where[id] = id, { x, y, z }
    self.count = self.count + 1
end

--- The road's last room, changed: `opts` is a change to it (name, desc, on, ...), and `to` the zone's first room, one
--- step on along the road. The way back is one of the `links` of that room's area.
function Zone:open_road(opts)
    local otr = sm.id.map('old_trade_road:old_trade_road')
    local last = sm.id.room('old_trade_road:' .. self.road .. '_20', otr)
    self.last = { map = otr, room = last }
    self.first = opts.to
    local change = { change = self.last, exits = { [self.apex.dir] = opts.via or self.pack .. ':' .. opts.to } }
    for k, v in pairs(opts) do
        if k ~= 'to' and k ~= 'via' then change[k] = v end
    end
    sm.define.room(change)
end

-- Whoever is always in a room (an `arena`'s `always`: a shop's keeper) is there as a player walks in, before they're
-- shown it. Commons brings them with the next combat round, and till then the shop looks shut.
function Zone:keep()
    for _, a in ipairs(areas.arenas(self.map)) do
        sm.room.on('before_enter', { map = a.map, rooms = { a.room }, who = 'player' }, function()
            local here = {}
            for _, m in ipairs(sm.room.monsters(a.map, a.room)) do here[m.number] = true end
            for _, kind in ipairs(a.always) do
                if not here[kind] then sm.room.spawn(a.map, a.room, { monster = kind, no_delay = not a.delay }) end
            end
        end)
    end
end

return M
