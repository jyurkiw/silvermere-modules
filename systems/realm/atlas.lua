-- realm.zone: a zone's rooms, drawn as text on the grid all the zones past Fourways share.
--
-- The grid's 0,0 is the crossroads of Fourways: x grows to the east and y to the north, one step a room, and up and
-- down change z. Every zone begins at the last room of one road out of Fourways, its own 0,0 here, and has the wedge
-- 22.5 degrees either side of the way the road goes. Everything is given in the zone's own steps from there.
--
--   local zone = realm.zone{ pack = 'red_valley', name = 'The Red Valley', road = 'southeast_road' }
--   zone:open_road{ name = 'Through the Landslide', desc = '...' }     -- the road's last room, and the way on
--   zone:area{
--     id = 'orchard', at = { 3, -2 }, z = 0,                           -- where the drawing's top left room is
--     rows = { '.-.-W',
--              '|   |',
--              '.-1 .' },
--     legend = {
--       ['.'] = { name = 'An Orchard', texts = { '...', '...' }, details = { '...' }, spawn = rb.spawn_group{...} },
--       ['1'] = { like = '.', spawn = rb.lair{...} },
--       W = { id = 'well', name = 'The Well', desc = '...' },
--     },
--     links = { { 'well', rb.D, 'cellar_1', exit = rb.door{} } },
--   }
--
-- README.md has the rules of a drawing.

local sm = sm or require('tools.mock_sm.mock_sm')
local rb = sm.require('packs.commons.commons').at_least(2).rooms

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
M.LONGEST = 415      -- a description of more letters than this may not fit its seven lines

M.zones = {}         -- by pack

local STEP = {
    [rb.N] = { 0, 1, 0 }, [rb.S] = { 0, -1, 0 }, [rb.E] = { 1, 0, 0 }, [rb.W] = { -1, 0, 0 },
    [rb.NE] = { 1, 1, 0 }, [rb.NW] = { -1, 1, 0 }, [rb.SE] = { 1, -1, 0 }, [rb.SW] = { -1, -1, 0 },
    [rb.U] = { 0, 0, 1 }, [rb.D] = { 0, 0, -1 },
}
M.STEP = STEP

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
        map = sm.id.map(opts.pack .. ':' .. opts.pack), at = {}, where = {}, count = 0,
    }, Zone)
    sm.define.map{ map = z.map, name = opts.name }
    M.zones[opts.pack] = z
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
--- step on along the road. The zone's first room is given `back` by its area.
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

local WAYS = { ['-'] = true, ['|'] = true, ['/'] = true, ['\\'] = true, X = true }

-- What a legend's kind says, with what it's like.
-- Whoever is always in a room (an 'arena-spawn' lair's `always`: a shop's keeper) is there as a player walks in, before
-- they're shown it. Commons brings them with the next combat round, and till then the shop looks shut.
local function keep(map, room, arena)
    sm.room.on('before_enter', { map = map, rooms = { room }, who = 'player' }, function()
        local here = {}
        for _, m in ipairs(sm.room.monsters(map, room)) do here[m.number] = true end
        for _, kind in ipairs(arena.always) do
            if not here[kind] then sm.room.spawn(map, room, { monster = kind, no_delay = not arena.delay }) end
        end
    end)
end

local function kind_of(area, legend, c)
    local k = legend[c] or fail('%s: the legend has no %q', area, c)
    if not k.like then return k end
    local out = {}
    for f, v in pairs(kind_of(area, legend, k.like)) do out[f] = v end
    for f, v in pairs(k) do if f ~= 'like' then out[f] = v end end
    return out
end

-- the least used of `list` that no neighbour has; `seed` settles which comes first
local function pick(list, used, near, seed)
    local best, score
    for i = 1, #list do
        local n = (i + seed) % #list + 1
        if not near[n] then
            local s = used[n] or 0
            if not score or s < score then best, score = n, s end
        end
    end
    best = best or seed % #list + 1
    used[best] = (used[best] or 0) + 1
    return best
end

--- Draws an area and defines its rooms. Returns { id = its rooms' names by column,row, ids = the list of them, by
--- = the names of each letter's rooms }.
function Zone:area(o)
    local area = o.id
    local g = rb.graph()
    local cells, order, by = {}, {}, {}
    local wide = 0
    for _, r in ipairs(o.rows) do wide = math.max(wide, #r) end
    local function char(row, col)
        local r = o.rows[row]
        local c = r and r:sub(col, col) or ''
        return c == '' and ' ' or c
    end
    local specials = o.ways or {}
    -- the rooms
    for row = 1, #o.rows, 2 do
        for col = 1, wide, 2 do
            local c = char(row, col)
            if c ~= ' ' then
                if WAYS[c] and c ~= 'X' or specials[c] then
                    fail('%s: a way (%s) where a room goes, row %d, letter %d', area, c, row, col)
                end
                local k = kind_of(area, o.legend, c)
                local cx, cy = (col - 1) // 2, (row - 1) // 2
                local id = k.id or ('%s_%d_%d'):format(area, cx, cy)
                if k.id and by[c] then fail('%s: %s is drawn twice', area, k.id) end
                local x, y = o.at[1] + cx, o.at[2] - cy
                self:claim(area, id, x, y, o.z or 0)
                local cell = { id = id, kind = k, letter = c, x = x, y = y, cx = cx, cy = cy }
                cells[cx .. ',' .. cy] = cell
                order[#order + 1] = cell
                by[c] = by[c] or {}
                table.insert(by[c], id)
            end
        end
    end
    -- their descriptions: no two neighbours alike, and every text used before one is used again
    local texts_used, details_used, turn = {}, {}, {}
    for _, cell in ipairs(order) do
        local k = cell.kind
        local spec = { id = cell.id, name = k.name or fail('%s: %q has no name', area, cell.letter) }
        if k.desc then
            spec.desc = k.desc
        else
            local near, near_details = {}, {}
            for dx = -1, 1 do
                for dy = -1, 1 do
                    local n = cells[(cell.cx + dx) .. ',' .. (cell.cy + dy)]
                    if n and n.texts == k.texts and n.text then near[n.text] = true end
                    if n and n.details == k.details and n.detail then near_details[n.detail] = true end
                end
            end
            local seed = cell.cx * 7 + cell.cy * 13
            texts_used[k.texts] = texts_used[k.texts] or {}
            cell.texts, cell.text = k.texts, pick(k.texts, texts_used[k.texts], near, seed)
            local text = k.texts[cell.text]:gsub('%s+', ' ')
            if k.details then
                local n = (turn[k.details] or 0) + 1
                turn[k.details] = n
                -- two rooms in three have a detail, or as `detail_pct` has it
                if n * (k.detail_pct or 67) // 100 > (n - 1) * (k.detail_pct or 67) // 100 then
                    details_used[k.details] = details_used[k.details] or {}
                    cell.details = k.details
                    cell.detail = pick(k.details, details_used[k.details], near_details, seed)
                    local more = text .. ' ' .. k.details[cell.detail]:gsub('%s+', ' ')
                    if #more <= M.LONGEST then text = more else cell.detail = nil end
                end
            end
            spec.desc = text
        end
        for f, v in pairs(k) do
            if f ~= 'texts' and f ~= 'details' and f ~= 'detail_pct' and f ~= 'like' and spec[f] == nil then
                spec[f] = v
            end
        end
        rb.room(g, spec)
    end
    -- the ways between them
    local function join(ax, ay, dir, bx, by_, c)
        local a, b = cells[ax .. ',' .. ay], cells[bx .. ',' .. by_]
        if not (a and b) then
            fail('%s: the way %q at column %d, row %d leads to no room', area, c, ax, ay)
        end
        rb.link(g, a.id, dir, b.id, specials[c] and { exit = specials[c] } or nil)
    end
    for row = 1, #o.rows do
        for col = 1, wide do
            local even_row, even_col = row % 2 == 0, col % 2 == 0
            local c = (even_row or even_col) and char(row, col) or ' '
            if c ~= ' ' then
                local x, y = (col - 1) // 2, (row - 1) // 2
                if even_row and even_col then
                    if c ~= '\\' and c ~= '/' and c ~= 'X' then
                        fail('%s: %q between four rooms, row %d, letter %d', area, c, row, col)
                    end
                    if c ~= '/' then join(x, y, rb.SE, x + 1, y + 1, c) end
                    if c ~= '\\' then join(x + 1, y, rb.SW, x, y + 1, c) end
                elseif even_row then
                    if c ~= '|' and not specials[c] then
                        fail('%s: %q between north and south, row %d, letter %d', area, c, row, col)
                    end
                    join(x, y, rb.S, x, y + 1, c)
                else
                    if c ~= '-' and not specials[c] then
                        fail('%s: %q between west and east, row %d, letter %d', area, c, row, col)
                    end
                    join(x, y, rb.E, x + 1, y, c)
                end
            end
        end
    end
    -- and out of the drawing: to a room of another area, which has the same way in its own links
    local mine = {}
    for _, cell in ipairs(order) do mine[cell.id] = true end
    for _, l in ipairs(o.links or {}) do
        local from, dir, to = l[1], l[2], l[3]
        if not mine[from] then fail('%s: a link from %s, which is no room of the area', area, tostring(from)) end
        rb.link(g, from, dir, to, { exit = l.exit, one_way = l.one_way or not mine[to] and l.exit ~= nil or nil })
    end
    if self.first and mine[self.first] then
        rb.link(g, self.first, rb.BACK[self.apex.dir], self.last)
    end
    rb.define(g, { pack = self.pack, map = self.map })
    for _, cell in ipairs(order) do
        local arena = cell.kind.spawn and cell.kind.spawn.arena
        if arena and arena.always then keep(self.map, self:room(cell.id), arena) end
    end
    local out = { id = {}, ids = {}, by = by }
    for _, cell in ipairs(order) do
        out.id[cell.cx .. ',' .. cell.cy] = cell.id
        out.ids[#out.ids + 1] = cell.id
    end
    return out
end

return M
