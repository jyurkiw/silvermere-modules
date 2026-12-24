-- What a quest wants off a boss, for a party: the boss drops one, for whoever's quickest, and everybody else of the killer's party who is in the
-- room, has the quest and hasn't got one finds theirs on it too. So a party of four needn't wait three hours for the other three.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local story = sm.require('packs.west_wood.story.book').story
local things = sm.require('packs.west_wood.items.things')
local kinds = function(file) return sm.require('packs.west_wood.monsters.' .. file) end

local WANTED = {
    [kinds('rooker')] = { quest = 'rooker', item = things.VERDERERS_MAP },
    [kinds('rides').OLD_SOW] = { quest = 'sow', item = things.SOW_TUSK },
    [kinds('wolves').GREY_DAM] = { quest = 'wolves', item = things.DAM_COLLAR },
    [kinds('hollows').THRUM] = { quest = 'thrum', item = things.THRUM_SHUTTLE },
    [kinds('hollinby').REEVE] = { quest = 'reeve', item = things.REEVES_BOOK },
    [kinds('roots').LACE_KING] = { quest = 'roots', item = things.HEARTROT },
    [kinds('ring').FATHER_YEW] = { quest = 'ring', item = things.YEW_CUP },
}

local function carries(p, item)
    for _, i in ipairs(p:carries()) do if i == item then return true end end
    return false
end

sm.on('monster_loot', function(m, killer)
    local w = WANTED[m.number]
    if not w or not killer then return end
    for _, p in ipairs(killer:group()) do
        if p.name ~= killer.name and p.map == killer.map and p.room == killer.room and story:state(p, w.quest) == 'active'
            and not carries(p, w.item) and p:give(w.item) then
            p:tell('You find ' .. sm.item(w.item).name .. ' on it as well.', 'green')
        end
    end
end)
