-- What a player can do with a thing that's in a room's description, or in their pack: SET LEWIS, TIE LINE, READ BOOK.
--
--   words.on{ word = 'knock', room = 'north_door', what = { 'door', 'hatch' }, run = function(p) end }
--   words.on{ word = 'read', item = 'bread_book', what = { 'book' }, run = function(p) end }
--
-- `room` is one of the zone's, and `item` something they must carry: either, or both. `bare = true` takes the word by itself as well. A line
-- that isn't for any of these is the game's, as it was, and so is one whose `run` returns false.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local zone = sm.require('packs.high_fells.zone')

local M = {}
local said = {}   -- [word] = { what.. }

function M.carries(p, item)
    if type(item) == 'string' then item = sm.id.item(item) end
    for _, i in ipairs(p:carries()) do if i == item then return true end end
    return false
end

local function fits(entry, p, words)
    if entry.room and (p.map ~= zone.map or p.room ~= entry.room) then return false end
    if entry.item and not M.carries(p, entry.item) then return false end
    if entry.bare and #words == 0 then return true end
    for _, w in ipairs(words) do
        local plain = w:lower():gsub('[^%w]', '')
        for _, k in ipairs(entry.what or {}) do if plain == k then return true end end
    end
    return false
end

function M.on(o)
    o.room, o.item = o.room and zone:room(o.room), o.item and sm.id.item(o.item)
    if not said[o.word] then
        said[o.word] = {}
        sm.command{ word = o.word, run = function(p, words)
            for _, entry in ipairs(said[o.word]) do
                if fits(entry, p, words) and entry.run(p, words) ~= false then return end
            end
            return false
        end }
    end
    table.insert(said[o.word], o)
end

--- Something to be had in a room, once each: `get` and `take`, while `may(p)` says so. It isn't there for anybody else.
function M.find(o)
    local item = sm.id.item(o.item)
    for _, word in ipairs{ 'get', 'take' } do
        M.on{ word = word, room = o.room, what = o.what, run = function(p)
            if M.carries(p, item) then return p:tell('You have it already.') end
            if not o.may(p) then return p:tell(o.no) end
            p:tell(o.line)
            p:give(item)
        end }
    end
end

return M
