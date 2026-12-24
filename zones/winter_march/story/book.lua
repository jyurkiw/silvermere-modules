-- The march's book of quests (design/quests.md), and the short ways the other files of story/ write them down.

local sm = sm or require('tools.mock_sm.mock_sm')
local realm = sm.require('packs.realm.realm')
local kit = sm.require('packs.winter_march.kit')
sm.require('packs.winter_march.items.things')
sm.require('packs.winter_march.items.gear')

local M = { kit = kit, realm = realm, story = realm.story('winter_march') }

--- An objective: so many of these kinds.
function M.kill(id, count, text, ...)
    local monsters = {}
    for i, k in ipairs{ ... } do monsters[i] = sm.id.monster(k) end
    return { id = id, kind = 'kill', count = count, monsters = monsters, text = text }
end

--- A thing that must be brought. It's kept by whoever brought it when `take` is false.
function M.item(id, count, text, take) return { item = sm.id.item(id), count = count, text = text, take = take } end

--- Whether they have so many of an item.
function M.holds(p, id, count)
    local item, n = sm.id.item(id), 0
    for _, i in ipairs(p:carries()) do if i == item then n = n + 1 end end
    return n >= (count or 1)
end

function M.on(p, key) return M.story:state(p, key) == 'active' end
function M.over(p, key) return M.story:state(p, key) == 'complete' end

-- Two quests can be ready in more than one way: { [key] = fn(p) that's true when it is }.
M.either = {}
local story = M.story
local ready = story.ready
function story:ready(p, key)
    local also = M.either[key]
    if also and self:state(p, key) == 'active' and also(p) then return true end
    return ready(self, p, key)
end

return M
