-- What a quest wants off a boss, for a party: the boss drops one, for whoever's quickest, and everybody else of the killer's party who is in the
-- room, has the quest and hasn't got one finds theirs on it too.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local book = sm.require('packs.sallow_mere.story.book')
local things = sm.require('packs.sallow_mere.items.things')
local west, town, east = sm.require('packs.sallow_mere.monsters.west'), sm.require('packs.sallow_mere.monsters.town'), sm.require('packs.sallow_mere.monsters.east')

local WANTED = {
    [west.LAMPLIGHTER] = { quest = 'stilts', item = things.LAMP_WICK },
    [west.DOWAGER] = { quest = 'pike', item = things.SILVER_BRIDLE },
    [town.MOLL] = { quest = 'moll', item = things.BELL_CLAPPER },
    [town.BOATSWAIN] = { quest = 'kegs', item = things.KEGS_LEDGER },
    [town.BELLMAN] = { quest = 'town', item = things.MOOT_KEY },
    [east.ABBOT] = { quest = 'abbot', item = things.SLUICE_KEY },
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
