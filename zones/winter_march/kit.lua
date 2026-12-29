-- What the zone's files share: words a player can use on what's in a room or in their pack, and who's in a room.

local sm = sm or require('tools.mock_sm.mock_sm')
local zone = sm.require('packs.winter_march.zone')

local M = { zone = zone }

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
        if sm.monster_kind(m.number).montype ~= 'Npc' then out[#out + 1] = m end
    end
    return out
end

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
