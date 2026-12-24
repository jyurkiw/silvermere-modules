-- The end of the wood's story: what's said to Mother Alder when she can hear (design/story.md). There are three answers, each player gives their
-- own, and each has its own mark and its own thing to carry away. All of them get the sprig, and `west_wood:alder`.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local realm = sm.require('packs.realm.realm')
local dbg = sm.require('packs.debugger.debugger')
local zone = sm.require('packs.west_wood.zone')
local book = sm.require('packs.west_wood.story.book')
local make = sm.require('packs.west_wood.monsters.make')
local ALDER = sm.require('packs.west_wood.monsters.heart').ALDER
local gear = sm.require('packs.west_wood.items.gear')
local things = sm.require('packs.west_wood.items.things')
sm.require('packs.west_wood.story.ring')
local story = book.story

local M = {}

local STAYS = 600       -- seconds she's there to be spoken to

-- she's written here, for only this file brings her
M.WOMAN = make.person{
    id = 'alder_woman', name = 'an old woman', gender = 'she', maxhp = 400,
    desc = [[A broad old woman sits on the floor against the wall with her hands open in her lap. She's got leaves in her hair, and she's in
        the wall still, at one wrist. She's got no voice. She's looking at each of you as if you might be somebody.]],
    death = 'The old woman says, "Oh, well," and is a drift of leaves.',
    greeting = '"Is it morning?" says the old woman. "I was asking. I\'ve got to go on asking, he said, until he sent WORD. Is that you? Are you the BOY?"',
    answers = {
        { 'BOY', 'She looks past you, at the stair.', clause = 'west_wood_alder_boy' },
        { 'WORD', '"Is there one?" says the old woman. "It could be any word. If somebody told me it was ENOUGH I\'d know that one. Or there\'s a root at my '
            .. 'wrist, here, that I could never reach. You could CUT it." She thinks. "Nobody\'s ever asked me what I WANT."' },
        { 'SEAL', '"Hesper\'s," she says. "We drank the good wine. She said, how will we know when to stop? I said they\'d tell us."' },
        { 'ENOUGH', 'The old woman holds quite still.', clause = 'west_wood_alder_quiet' },
        { 'CUT', 'The old woman holds out her wrist.', clause = 'west_wood_alder_cut' },
        { 'WANT', 'The old woman opens her mouth, and nothing comes out, and she starts to laugh.', clause = 'west_wood_alder_asks' },
    },
}

local ENDS = {
    quiet = { item = gear.QUIET_MANTLE, lines = {
        'You tell her that it\'s enough. You tell her that it\'s done, and that it was well done, and thank you.',
        '"Oh," says Mother Alder. "Thank you." She shuts her eyes. All the way out, in every direction, for twelve miles, the leaves stop moving.',
        'It\'s only quiet. After a while a bird tries it. She\'s asleep, and dead leaves have come down over you both like a coat.' } },
    cut = { item = gear.HEARTS_BLOOD, lines = {
        'You cut it. It\'s no thicker than a finger. It bleeds red, like all of them, and it takes three strokes, for you can\'t see very well.',
        '"There," says Mother Alder. She turns her hand over, and looks at both sides of it. "There. It was only the one," she says. She isn\'t asking anybody.',
        'There are a great many more roots in the wood than hers. But that was the one that was holding on. The wood\'s hard and red in your hand, with an edge.' } },
    asks = { item = gear.ASKERS_BRANCH, lines = {
        'You ask her what she wants. It takes her a long time. "I\'d like to see it safe," she says. "I\'m not sorry I did it. I\'d like a turn off, and then a turn on."',
        '"And I\'d like there to be a way through. I could ask for that. It\'d be a change to ask it to OPEN." She sits up. She says something, and you can\'t hear the words.',
        'Far down on the king\'s road, one tree takes a step to the left. She breaks a green branch and holds it out to you. "So that it knows you," she says.' } },
}

--- What the end gives besides experience, by the answer the player gave.
function M.given(p)
    local how = sm.saved(p).alder or 'quiet'
    realm.mark(p, 'west_wood:alder_' .. how)
    p:give(ENDS[how].item)
    p:give(things.ALDER_SPRIG)
end

local function she_hears(p)
    if story:state(p, 'alder') == 'complete' then
        p:tell('"You\'ve told me," she says, and pats your hand. "I\'m only a bit slow. There\'s a lot of me to tell."')
        return false
    end
    if story:state(p, 'alder') ~= 'active' or not story.quests.done(p, 'alder') then
        p:tell('She doesn\'t seem to see you. She\'s looking for whoever it was that she could hear.')
        return false
    end
    if story:did(p, 'alder', 'answered') then
        p:tell('She nods. She heard you.')
        return false
    end
    return true
end

for how, e in pairs(ENDS) do
    sm.clause('west_wood_alder_' .. how, function(p)
        if not she_hears(p) then return end
        for _, line in ipairs(e.lines) do p:tell(line, 'green') end
        sm.saved(p).alder = how
        dbg.log('west_wood', 'alder', 'info', '%s answered: %s', p.name, how)
        local q = story.by_key.alder
        story:deed(p, 'alder', 'answered')
        if not p:add_exp(q.pay.exp) then
            p:tell('Train first, and then see Sister Elder.', 'yellow')
            return
        end
        story.quests.finish(p, 'alder')
        p:tell('Quest complete: ' .. q.name, 'yellow')
        realm.mark(p, 'west_wood:alder')
        if p:give{ gold = q.pay.gold } then p:tell('There are coins in the hollow by her knee, pushed into the wood for luck by three hundred years of people. She gives you what will fit in your hands.') end
        M.given(p)
    end)
end

sm.clause('west_wood_alder_boy', function(p)
    if story:state(p, 'tokens') == 'complete' then
        p:tell('You tell her where he was, and what he had with him. "Under the road?" says the old woman. "All that time? Oh, the poor boy. He\'d lost his hat."')
        p:tell('She doesn\'t say anything for a bit. "So it wasn\'t that he forgot me," she says.')
    else
        p:tell('"He went to ask," she says. "He\'ll be along."')
    end
end)

sm.on('monster_loot', function(m)
    if m.number ~= ALDER or m.map ~= zone.map then return end
    local woman = sm.room.spawn(m.map, m.room, { monster = M.WOMAN, no_delay = true, crowd = true })
    if not woman then return end
    M.woman, M.goes = woman.id, sm.now() + STAYS
    sm.room.tell(m.map, m.room, 'The boughs open like hands. An old woman comes forward out of the wall, as far as one wrist, and sits down on the floor.', 'green')
    sm.room.tell(m.map, m.room, '"I can hear you," she says. "I couldn\'t hear you before."', 'green')
end)

sm.on('medium_tick', function()
    if not M.woman or sm.now() < M.goes then return end
    local w = sm.monster(M.woman)
    M.woman = nil
    if w and w.number == M.WOMAN then
        sm.room.tell(w.map, w.room, 'The old woman leans back, and the wall takes her in, a little at a time. Presently somebody begins to ask.', 'yellow')
        w:despawn('back in the tree')
    end
end)

return M
