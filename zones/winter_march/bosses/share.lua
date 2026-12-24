-- What a quest wants off a boss. Everybody of the killer's party who's in the room, is on the quest and hasn't got one finds one, so a party of four needn't
-- wait three hours for the other three.

local sm = sm or require('tools.mock_sm.mock_sm')
local kit = sm.require('packs.winter_march.kit')
local book = sm.require('packs.winter_march.story.book')
sm.require('packs.winter_march.story.main')
sm.require('packs.winter_march.story.sides')

local WANTED = {
    [sm.id.monster('paymaster')] = { quest = 'arrears', item = 'pay_key', line = 'There\'s a key round his neck. You take it.' },
    [sm.id.monster('adjutant')] = { quest = 'daybook', item = 'day_book', line = 'The book\'s fallen open on the floor. You pick it up, and shut it on your finger.' },
    [sm.id.monster('hollow_king')] = { quest = 'here', item = 'hollow_crown', line = 'The crown has rolled up against your foot. You pick it up. It\'s as light as a ring of paper.' },
}

sm.on('monster_loot', function(m, killer)
    local w = WANTED[m.number]
    if not w or not killer then return end
    for _, p in ipairs(killer:group()) do
        if p.map == m.map and p.room == m.room and book.on(p, w.quest) and not book.holds(p, w.item) then
            p:tell(w.line, 'yellow')
            p:give(sm.id.item(w.item))
        end
    end
end)

-- if it's lost, or there was no room to carry it: the crown's still by the chair, for whoever has put him down
kit.on{ words = { 'get', 'take' }, room = 'the_seat', what = { 'crown' }, run = function(p)
    if not (book.on(p, 'here') or book.on(p, 'sent')) or book.holds(p, 'hollow_crown') or #kit.wild_here(p) > 0 then return false end
    if book.on(p, 'here') and not sm.saved(p).crowned then return false end
    p:tell('It\'s lying by the three stones, where it stopped. You pick it up.', 'yellow')
    p:give(sm.id.item('hollow_crown'))
end }
sm.on('monster_loot', function(m, killer)
    if m.number ~= sm.id.monster('hollow_king') or not killer then return end
    for _, p in ipairs(killer:group()) do if p.map == m.map and p.room == m.room then sm.saved(p).crowned = true end end
end)

return true
