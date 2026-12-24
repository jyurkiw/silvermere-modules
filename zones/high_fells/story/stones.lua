-- The five stones that Dagna hasn't got. SET LEWIS in the hole in one, when nobody's standing over it, and it's as good as fetched: what
-- fetches it is each quest's own business.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local book = sm.require('packs.high_fells.story.book')
local words = sm.require('packs.high_fells.story.words')
local story = book.story

-- the room, its quest, the boss, where the boss stands, what they do about it, what happens
local STONES = {
    { 'ninth_stone', 'count', 'under_toll', 'ninth_stone', 'He\'s sitting on it.',
        'The wedges drop into the hole and lock. You find the winch rope in the water, where Dagna\'s dangled it, and hook on, and give it three tugs. NINE goes up out of the pool, streaming, and turns once in the sun. It\'s been down there for '
            .. 'twenty-two years, and it goes up like a lark.' },
    { 'fourteenth_stone', 'press', 'mother_thrum', 'the_dairy', 'Next door, somebody\'s stopped stirring. You wait. You hear her put the ladle down. You\'d better see to her first.',
        'The wedges drop into the hole and lock. A large hand comes in at the window, feels about, pats you on the head, and hooks one finger through the ring. FOURTEEN goes out by the window. The press comes up a foot, and sighs, and something '
            .. 'in the dairy goes blop.' },
    { 'thirteenth_ring', 'thirteen', 'the_thirteenth', 'thirteenth_ring', 'You\'d have to turn your back on it.',
        'The wedges drop into the hole and lock. You stand there, wondering who\'s going to lift it. Then the ground gives a small, courteous heave, as when somebody big shifts in a chair, and TWENTY-THREE\'s lying on the heather, right way up, on '
            .. 'the side of the ring that Odd lives.' },
    { 'thirtieth_stone', 'keepers', nil, nil, nil,
        'The wedges drop into the hole and lock. You whistle, as you were shown, and there\'s a wind, and four of the sworn ones come down on it. They look at the hen, and she looks at them. She moves over by about a foot. THIRTY goes off across the '
            .. 'sky on four ropes, with somebody shouting "Left! LEFT, Boswell!"' },
    { 'skarns_throne', 'king', 'king_skarn', 'skarns_throne', 'His feet are on it.',
        'The wedges drop into the hole and lock. There\'s a cough from the door. It\'s Odd, with his beehive in his hands. He\'s never been in here by the front. He gets TWENTY-ONE up on his shoulder, and stops, and goes over to the old chair, and '
            .. 'turns it round to face the room.' },
}

for _, s in ipairs(STONES) do
    local room, quest, boss, where, over, done = table.unpack(s, 1, 6)
    words.on{ word = 'set', room = room, item = 'lewis', what = { 'lewis', 'wedges', 'iron' }, run = function(p)
        if story:state(p, quest) ~= 'active' then
            return p:tell(story:state(p, quest) == 'complete' and 'The stone that was here has gone home.' or 'It fits. It holds, too. But there\'s nobody yet who\'d fetch it, and you take it out again.')
        end
        if story:did(p, quest, 'stone') then return p:tell('That one\'s done.') end
        if boss and book.stands(boss, where) then return p:tell(over) end
        p:say_room(p.name .. ' sets a lewis in the white stone.')
        p:tell(done, 'green')
        story:deed(p, quest, 'stone')
    end }
end

return STONES
