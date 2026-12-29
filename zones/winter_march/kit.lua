-- What the zone's files share: how a room is filled, a room with a name of its own, areas out of doors in the cold, and words a player can
-- use on what's in a room or in their pack.

local sm = sm or require('tools.mock_sm.mock_sm')
local rb = sm.require('packs.commons.commons').at_least(2).rooms
local zone = sm.require('packs.winter_march.zone')
local cold = sm.require('packs.winter_march.cold')

local M = { rb = rb, zone = zone, SAFE = { 'Protected' } }

local HUNTED, PEOPLE = 'Group13', 'NPC'

-- ---------------------------------------------------------------- who's in a room

--- Some of the band `lo` to `hi` of genindex (monsters/*.lua) now and then, `n` of them at most.
function M.wild(lo, hi, n)
    return rb.spawn_group{ group = HUNTED, minlevel = lo, maxlevel = hi, maxmonsters = n or 1, regendelay = 4 }
end

--- A lair of 1 to `n` for one character, and more for a party.
function M.lair(lo, hi, n, delay)
    return rb.lair{ type = 'budget', group = HUNTED, band = { group = HUNTED, minlevel = lo, maxlevel = hi }, most = n or 2, cooldown = delay or 4 }
end

--- A lair that always has `always` in it, with one to `n` - 1 of `with`, and more of those for a party.
function M.elite(always, with, n)
    local ids = {}
    for i, w in ipairs(with) do ids[i] = sm.id.monster(w) end
    return rb.lair{ type = 'budget', group = HUNTED, monsters = ids, always = { sm.id.monster(always) }, min = 2, most = n, cooldown = 8 }
end

--- A boss, alone. The hours before it's back are its own `regenhrs`; the den only looks every ten minutes.
function M.boss(kind)
    return rb.lair{ type = 'den', group = 'Lair', monsters = { sm.id.monster(kind) }, count = 1, delay = 10 }
end

--- Somebody who's always there, in a shop too; back ten minutes after anybody kills them.
function M.person(kind)
    kind = sm.id.monster(kind)
    return rb.lair{ type = 'arena-spawn', group = PEOPLE, always = { kind }, monsters = { kind }, min = 1, max = 1, per_round = 1, regendelay = 10 }
end

--- Nobody comes here by themselves.
M.NOBODY = rb.spawn_group{ group = 'Lair', minlevel = 0, maxlevel = 0 }

-- ---------------------------------------------------------------- rooms

--- A room with a name of its own. `more.who` lives there; the rest are the room's fields.
function M.named(id, name, desc, more)
    local spec = { id = id, name = name, desc = desc }
    for k, v in pairs(more or {}) do spec[k] = v end
    if spec.who then spec.spawn, spec.who = M.person(spec.who), nil end
    if spec.shop then spec.room_type, spec.shopnum, spec.shop = 'Shop', sm.id.shop(spec.shop), nil end
    return spec
end

--- Commands for READ and LOOK at things that are part of a room: { board = '...' or { lines } }.
function M.reads(things)
    local ways = {}
    for word, lines in pairs(things) do ways[word] = { you = lines, room = '%s stops to look.' } end
    return { read = { min = 4, ways = ways }, look = { min = 1, ways = ways } }
end

-- a letter of the legend with all it's like
local function whole(legend, c)
    local k = legend[c]
    if not k or not k.like then return k end
    local out = {}
    for f, v in pairs(whole(legend, k.like)) do out[f] = v end
    for f, v in pairs(k) do if f ~= 'like' then out[f] = v end end
    return out
end

--- zone:area, with two fields more. `cold = true` on the area or on a letter is out of doors (cold.lua); `cold = false` is under a roof, or by a fire.
--- `spawn` on the area is for every letter without one.
function M.area(o)
    local legend, chill, spawn = {}, {}, o.spawn
    for c in pairs(o.legend) do
        local k = {}
        for f, v in pairs(whole(o.legend, c)) do k[f] = v end
        local is = k.cold
        if is == nil then is = o.cold end
        if is then chill[#chill + 1] = c end
        k.cold = nil
        k.spawn = k.spawn or spawn
        legend[c] = k
    end
    local opts = {}
    for k, v in pairs(o) do opts[k] = v end
    opts.legend, opts.cold, opts.spawn = legend, nil, nil
    local area = zone:area(opts)
    for _, c in ipairs(chill) do cold.outside(area.by[c] or {}) end
    return area
end

-- ---------------------------------------------------------------- words

function M.carries(p, item)
    for _, i in ipairs(p:carries()) do if i == item then return true end end
    return false
end

--- The first thing they carry with a tag, or nil.
function M.tagged(p, tag)
    for _, i in ipairs(p:carries()) do if sm.item(i):has_tag(tag) then return i end end
end

local said = {}   -- [word] = { what.. }

local function fits(entry, p, words)
    if entry.rooms and (p.map ~= zone.map or not entry.rooms[p.room]) then return false end
    if entry.item and not M.carries(p, entry.item) then return false end
    if not entry.what then return true end
    for _, w in ipairs(words) do
        w = w:lower():gsub('[^%w]', '')
        for _, k in ipairs(entry.what) do if w == k then return true end end
    end
    return false
end

--- What a word does with something in a room, or in the pack:
---   kit.on{ words = { 'take', 'get' }, room = 'lead_wagon' or rooms = {...}, item = 'x', what = { 'waybill' }, run = function(p, words) end }
--- `room` is one of the zone's, `item` something they must carry, and `what` a word they must have said after it. A line that isn't for any of these is
--- the game's, as it was. `run` may return false for that too.
function M.on(o)
    local e = { what = o.what, run = o.run, item = o.item and sm.id.item(o.item) }
    local rooms = o.rooms or (o.room and { o.room })
    if rooms then
        e.rooms = {}
        for _, r in ipairs(rooms) do e.rooms[zone:room(r)] = r end
    end
    for _, word in ipairs(o.words) do
        if not said[word] then
            said[word] = {}
            sm.command{ word = word, min = #word, run = function(p, words)
                for _, entry in ipairs(said[word]) do
                    if fits(entry, p, words) and entry.run(p, words, entry.rooms and entry.rooms[p.room]) ~= false then return end
                end
                return false
            end }
        end
        table.insert(said[word], e)
    end
end

--- Something to be had in a room, while `may(p)` says so. It isn't there for anybody else.
---   kit.find{ room = 'lead_wagon', what = { 'waybill' }, item = 'waybill', may = fn, line = ..., no = ... }
function M.find(o)
    local item = sm.id.item(o.item)
    M.on{ words = o.words or { 'get', 'take' }, room = o.room, what = o.what, run = function(p)
        if M.carries(p, item) then return p:tell('You have it already.') end
        if not o.may(p) then return p:tell(o.no) end
        if #M.wild_here(p) > 0 and not o.quiet then return p:tell('Not with that in the room.') end
        p:tell(o.line, 'yellow')
        p:give(item)
        if o.after then o.after(p) end
    end }
end

--- The wild monsters in the player's room that would mind: everybody but the people.
function M.wild_here(p)
    local out = {}
    for _, m in ipairs(sm.room.monsters(p.map, p.room)) do
        if not M.friends[m.number] then out[#out + 1] = m end
    end
    return out
end
M.friends = {}   -- [a person's number] = true, from monsters/make.lua

--- The player's party in the room with them, themselves included.
function M.party(p)
    local out = {}
    for _, q in ipairs(p:group()) do if q.map == p.map and q.room == p.room then out[#out + 1] = q end end
    if #out == 0 then out[1] = p end
    return out
end

function M.tell(p, lines, colour)
    if type(lines) == 'string' then lines = { lines } end
    for _, l in ipairs(lines) do p:tell(l, colour) end
end

return M
