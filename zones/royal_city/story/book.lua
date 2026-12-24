-- The city's quests, all in one place to be told of: `story` is realm.story's, for the files of this folder.

local sm = sm or require('tools.mock_sm.mock_sm')
local realm = sm.require('packs.realm.realm')
local zone = sm.require('packs.royal_city.zone')

local M = { story = realm.story('royal_city'), zone = zone }

function M.kinds(...)
    local out = {}
    for i, id in ipairs{ ... } do out[i] = sm.id.monster(id) end
    return out
end

--- An objective: `n` of the kinds.
function M.kill(id, n, text, ...)
    return { id = id, kind = 'kill', count = n, monsters = M.kinds(...), text = text }
end

--- A place to have seen.
function M.see(id, room, text) return { id = id, room = zone:room(room), text = text } end

--- A thing to bring.
function M.item(id, n, text, take) return { item = sm.id.item(id), count = n or 1, text = text, take = take } end

return M
