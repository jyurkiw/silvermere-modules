-- The fells' quests, all in one place to be told of: `story` is realm.story's, for the files of this folder.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local realm = sm.require('packs.realm.realm')
local zone = sm.require('packs.high_fells.zone')
local words = sm.require('packs.high_fells.story.words')
sm.require('packs.high_fells.items.shops')

local M = { story = realm.story('high_fells'), zone = zone, SERIES = 'The Bridge' }

--- An objective: `n` of the kinds, by their ids.
function M.kill(id, n, text, ...)
    local kinds = {}
    for i, kind in ipairs{ ... } do kinds[i] = sm.id.monster(kind) end
    return { id = id, kind = 'kill', count = n, monsters = kinds, text = text }
end

--- A place to have seen.
function M.see(id, room, text) return { id = id, room = zone:room(room), text = text } end

--- A thing to bring.
function M.item(id, n, text, take) return { item = sm.id.item(id), count = n or 1, text = text, take = take } end

function M.items(...)
    local out = {}
    for i, id in ipairs{ ... } do out[i] = sm.id.item(id) end
    return out
end

--- What somebody says while they wait; and a thing of the quest's that's been lost is lent again.
function M.lent(id, says, again)
    return function(p)
        for _, line in ipairs(type(says) == 'table' and says or { says }) do p:tell(line) end
        if not words.carries(p, id) then
            p:tell(again)
            p:give(sm.id.item(id))
        end
    end
end

--- Whether one of a kind stands in a room.
function M.stands(kind, room)
    local number = sm.id.monster(kind)
    for _, m in ipairs(sm.room.monsters(zone.map, zone:room(room))) do if m.number == number and m.hp > 0 then return true end end
    return false
end

return M
