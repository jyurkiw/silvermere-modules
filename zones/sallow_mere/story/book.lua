-- What the mere's stories share: the one realm.story, and commands that work in some of its rooms.
--
-- Returns { story, here(p, id), act{ words, things, rooms, run }, news{ ... }, alone(p), has(p, item) }.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local realm = sm.require('packs.realm.realm')
local zone = sm.require('packs.sallow_mere.zone')

local M = { story = realm.story('sallow_mere') }

--- Whether the player is in the zone's room `id`.
function M.here(p, id) return p.map == zone.map and p.room == zone:room(id) end

local LITTLE = { the = true, a = true, an = true, to = true, of = true, off = true, some = true, this = true, that = true, up = true }

--- A command of a few rooms: act{ words = { { 'take', 3 } }, things = { leech = true }, rooms = { 'leech_pool' }, run = fn(p, thing, room) }.
--- Anywhere else, or of anything else, the word is the game's own. `run` may return false to pass it on too.
function M.act(o)
    local in_room
    for _, w in ipairs(o.words) do
        sm.command{ word = w[1], min = w[2], run = function(p, words)
            if p.map ~= zone.map then return false end
            if not in_room then
                in_room = {}
                for _, id in ipairs(o.rooms) do in_room[zone:room(id)] = id end
            end
            local room = in_room[p.room]
            if not room then return false end
            local thing
            for _, x in ipairs(words) do
                x = x:lower():gsub('%p', '')
                if not LITTLE[x] then thing = x break end
            end
            if not (thing and o.things[thing]) and not (thing == nil and o.bare) then return false end
            return o.run(p, thing, room)
        end }
    end
end

--- What somebody says when they've nothing to ask: the first of { mark, text } the player has the mark of, else the last text.
function M.news(list)
    return function(p)
        for _, n in ipairs(list) do
            if not n[2] then return n[1] end
            if realm.has(p, n[1]) then return n[2] end
        end
    end
end

--- Whether the player has the room to themselves, for work with the hands. Says so if not.
function M.alone(p)
    if #sm.room.monsters(p.map, p.room) == 0 then return true end
    p:tell('Not with company.')
    return false
end

--- How many of an item the player carries.
function M.has(p, item)
    local n = 0
    for _, i in ipairs(p:carries()) do if i == item then n = n + 1 end end
    return n
end

return M
