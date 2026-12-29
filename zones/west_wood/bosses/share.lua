-- What a quest wants off a boss, for a party: the boss drops one, for whoever's quickest, and everybody else of the killer's party who is in the
-- room, has the quest and hasn't got one finds theirs on it too. So a party of four needn't wait three hours for the other three.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local story = sm.require('packs.west_wood.story.book').story
local kind = sm.id.monster

local WANTED = {
    [kind('gib_rooker')] = { quest = 'rooker', item = sm.id.item('verderers_map') },
    [kind('old_sow')] = { quest = 'sow', item = sm.id.item('sow_tusk') },
    [kind('grey_dam')] = { quest = 'wolves', item = sm.id.item('dam_collar') },
    [kind('thrum')] = { quest = 'thrum', item = sm.id.item('thrum_shuttle') },
    [kind('reeve')] = { quest = 'reeve', item = sm.id.item('reeves_book') },
    [kind('bootlace_king')] = { quest = 'roots', item = sm.id.item('heartrot') },
    [kind('father_yew')] = { quest = 'ring', item = sm.id.item('yew_cup') },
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
