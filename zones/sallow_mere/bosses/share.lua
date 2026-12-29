-- What a quest wants off a boss, for a party: the boss drops one, for whoever's quickest, and everybody else of the killer's party who is in the
-- room, has the quest and hasn't got one finds theirs on it too.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local book = sm.require('packs.sallow_mere.story.book')

local WANTED = {
    [sm.id.monster('the_lamplighter')] = { quest = 'stilts', item = sm.id.item('lamp_wick') },
    [sm.id.monster('the_dowager')] = { quest = 'pike', item = sm.id.item('silver_bridle') },
    [sm.id.monster('moll_dravitt')] = { quest = 'moll', item = sm.id.item('bell_clapper') },
    [sm.id.monster('sallow_mere_monsters:dravitts_boatswain')] = { quest = 'kegs', item = sm.id.item('sallow_mere_monsters:kegs_ledger') },
    [sm.id.monster('the_bellman')] = { quest = 'town', item = sm.id.item('moot_key') },
    [sm.id.monster('abbot_sewell')] = { quest = 'abbot', item = sm.id.item('sluice_key') },
}

sm.on('monster_loot', function(m, killer)
    local w = WANTED[m.number]
    if not w or not killer then return end
    for _, p in ipairs(killer:group()) do
        if p.name ~= killer.name and p.map == killer.map and p.room == killer.room and book.story:state(p, w.quest) == 'active'
            and book.has(p, w.item) == 0 and p:give(w.item) then
            p:tell('You find ' .. sm.item(w.item).name .. ' there as well.', 'green')
        end
    end
end)
