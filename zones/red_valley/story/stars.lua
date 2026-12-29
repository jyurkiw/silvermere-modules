-- Pell's three stars, and the training to level 11 that he gives for them (design/quests.md).
--
-- Aldous Pell belongs to old_trade_road, and so does his hall: the trainer is put on it by a change to the room, and what he says of the stars is an
-- ASK of this pack's own, in that room, which leaves every other question to him.
--
-- The star in the church is a puzzle. One of the four constellations has a star too many, and which it is goes by the character's name, so it's no use asking a friend.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local realm = sm.require('packs.realm.realm')
local story = sm.require('packs.red_valley.story.main').story
local words = sm.require('packs.red_valley.story.words')
local M = {}      -- by name, what a person's JSON file has them say (answers.lua)

local STARS = { sm.id.item('star_nest'), sm.id.item('star_ceiling'), sm.id.item('star_cradle') }
local MARK = 'red_valley:stars'

-- ---------------------------------------------------------------- Pell

local HILL = sm.id.map('old_trade_road:old_trade_road')
local HALL = sm.id.room('old_trade_road:fourways_tower_hall', HILL)
local PELL = sm.id.monster('old_trade_road:fourways_wizard')

story:quest{
    key = 'stars', name = 'Three Silver Stars', short = 'Pell\'s stars', level = 10,
    description = 'Aldous Pell lost three stars off his dressing gown in the Red Valley, the night the hill came down. He\'ll train anybody who brings back all three to level 11, whatever they are. He thinks '
        .. 'that a bird had one. He was in Redford church, after that, and he gave one to a child.',
    deeds = {}, bring = { { item = STARS[1] }, { item = STARS[2] }, { item = STARS[3] } },
}

local function missing(p)
    local n = 0
    for _, s in ipairs(STARS) do if not words.carries(p, s) then n = n + 1 end end
    return n
end

local function stars(p)
    local state = story:state(p, 'stars')
    if state == 'complete' then
        p:tell('Pell looks down at his front. All three are on, not very straight, in the wrong colour thread. "I did it myself," he says.')
        if p.level == 10 then p:tell('"Well? You came to be taught. TRAIN, then, before I remember what I charge."') end
        return
    end
    if state == nil then
        if p.level < 10 then return p:tell('"Buttons do perfectly well," says Pell, and looks at how tall you are, and changes the subject.') end
        p:tell('Pell puts his hand over the buttons.')
        p:tell('"There were three," he says. "I was in the Red Valley, on a job. I left in a hurry. I went down to the... I ran down through the orchards, and a bird had one. A big one! I\'d only stopped to breathe. '
            .. 'Then I was in the church, under all that paint, on my hands and knees."')
        p:tell('"And there was a baby," says Pell. "They\'d got it out in a drawer. It wouldn\'t stop crying, so I gave it something to look at."')
        p:tell('He clears his throat. "I can\'t do a TENTH level student without them. It\'s a matter of dignity. Bring me all three, and I\'ll take you to your eleventh myself, and I don\'t care who said that you couldn\'t."')
        story:start(p, 'stars')
        return
    end
    local n = missing(p)
    if n > 0 then
        return p:tell(n == 3 and '"A bird," says Pell. "A church. A baby. It\'ll have grown, I suppose."' or n == 2 and '"That\'s one," says Pell. He doesn\'t take it. "Keep it safe. I\'d only sit and look at it."'
            or '"Two!" says Pell. "Bring me the last, and I\'ll do them all at once. I\'ve bought thread."')
    end
    for _, s in ipairs(STARS) do p:take(s, 1) end
    p:tell('Pell lines the three of them up on the arm of his chair. He doesn\'t say anything clever.')
    p:tell('"It took me two days to find anybody," he says. "She\'d told me that it was empty. I\'d have asked, you know, if I\'d been the sort of man who asks." He finds the end of the thread, and misses the needle. "Was it all '
        .. 'right? The baby?"')
    p:tell('You tell him that she mends roofs.')
    p:tell('"Roofs," says Pell. "Good. Good." He blows his nose. "Now, then. Your eleventh. You can TRAIN here, whatever they told you elsewhere."')
    story.quests.finish(p, 'stars')
    p:tell('Quest complete: Three Silver Stars', 'yellow')
    realm.mark(p, MARK)
end

local function hill(p)
    if realm.has(p, 'red_valley:vail') then
        p:tell('"You\'ve seen her," says Pell. He turns his cup round. "Did she say why? No. She\'d given her word. I suppose I\'m glad that one of us was any good at it."')
    else
        p:tell('"Rain, I believe," says Pell. He has gone rather red. "They get it very badly, down there. I may have passed through."')
    end
end

local SAYS = { { 'STAR', stars }, { 'BUTTON', stars }, { 'TEACH', function(p)
    -- the rest is for his own answer: he does teach, upstairs
    if p.level ~= 10 then return false end
    stars(p)
end }, { 'HILL', hill }, { 'VALLEY', hill }, { 'LANDSLIDE', hill }, { 'ANSWER', function(p)
    if not realm.has(p, 'winter_march:answer') then return false end
    p:tell('"Then that\'s what it was for," says Pell. He sits down, quite carefully. "I\'ve wondered. One would rather that it was for something. It doesn\'t make it any..." He looks at his buttons. "Thank you. Do shut the '
        .. 'door."')
end } }

sm.command{ word = 'ask', run = function(p, said, rest)
    if p.map ~= HILL or p.room ~= HALL or #said < 2 then return false end
    local who = said[1]:lower()
    if #who < 3 or not (('aldous'):find(who, 1, true) == 1 or ('pell'):find(who, 1, true) == 1 or who == 'wizard') then return false end
    local here = false
    for _, m in ipairs(sm.room.monsters(p.map, p.room)) do here = here or m.number == PELL end
    if not here then return false end
    local about = rest:upper()
    for _, s in ipairs(SAYS) do if about:find(s[1], 1, true) then return s[2](p) end end
    return false
end }

-- the line that trainers/pells_hall.json refuses them with, until they've the mark
function M.pell_refuses(p)
    if not realm.has(p, MARK) then return '"I\'m not dressed for it," says Pell, with his hand over his buttons.' end
end
sm.define.room{ change = { map = HILL, room = HALL }, trainer = sm.id.trainer('pells_hall') }

-- ---------------------------------------------------------------- the star in the ceiling

local SKY = {
    { word = 'plough', n = 7, as = 'It stands on its handle over the altar.' },
    { word = 'goose', n = 11, as = 'It\'s flying, with its neck out, from one side of the vault to the other.' },
    { word = 'lantern', n = 5, as = 'It hangs over the pulpit.' },
    { word = 'cup', n = 6, as = 'It has been tipped up, on its side, to pour.' },
}
local NUMBERS = { 'one', 'two', 'three', 'four', 'five', 'six', 'seven', 'eight', 'nine', 'ten', 'eleven', 'twelve' }

local function odd_one(p)
    local n = 0
    for _, b in ipairs{ p.name:upper():byte(1, -1) } do n = (n * 31 + b) % 9973 end
    return n % #SKY + 1
end

local function has_star(p) return words.carries(p, STARS[2]) or story:state(p, 'stars') == 'complete' end

for i, c in ipairs(SKY) do
    words.on{ word = 'count', room = 'chancel', what = { c.word }, run = function(p)
        local n = c.n + ((i == odd_one(p) and not has_star(p)) and 1 or 0)
        p:tell(('You lie back on the clay and count the %s. %s You make it %s.'):format(c.word:gsub('^%l', string.upper), c.as, NUMBERS[n]))
    end }
    for _, word in ipairs{ 'prise', 'pry', 'touch' } do
        words.on{ word = word, room = 'chancel', what = { c.word }, run = function(p)
            if has_star(p) then return p:tell('It\'s paint, all of it. You\'ve had the one that wasn\'t.') end
            if i == odd_one(p) then
                p:tell(('You go over the %s star by star. They\'re paint, and paint, and paint, and one of them\'s cold, and has an edge. It comes away in your fingers with a bit of blue thread on it.')
                    :format(c.word:gsub('^%l', string.upper)))
                p:say_room(('%s takes a star down out of the ceiling.'):format(p.name))
                p:give(STARS[2])
                return
            end
            p:tell('You pick at a star, and it\'s paint, and it comes off, and so does a good deal of the ceiling.')
            p:damage{ amount = math.random(12, 24) }
            if sm.room.spawn(p.map, p.room, { monster = sm.id.monster('red_valley_monsters:buried_villager'), no_delay = true, crowd = true }) then
                sm.room.tell(p.map, p.room, 'The noise gets somebody up from their knees.', 'red')
            end
        end }
    end
end
words.on{ word = 'count', room = 'chancel', what = { 'stars', 'sky', 'them', 'ceiling' }, run = function(p)
    p:tell('You get as far as twenty, and a drip goes in your eye. You\'d do better to take them one at a time: the Plough, the Goose, the Lantern or the Cup.')
end }

words.on{ word = 'read', room = 'vestry', what = { 'book', 'parish', 'paint' }, run = function(p)
    p:tell('It\'s the parish accounts. It\'s open at "To the painting of the chancel, with the winter sky, as follows."')
    p:tell('"To the Goose, eleven stars, silver leaf. To the Cup, six. To the Plough, seven of the large. To the Lantern, five. To blue, nine pots. To the boy, for falling off, twopence."')
end }
words.on{ word = 'read', room = 'vestry', what = { 'register' }, run = function(p)
    p:tell('Pym, Pym, Hale, Thatcher, Pym. It\'d want somebody who knew them.')
end }

-- ---------------------------------------------------------------- the star on a string

story:quest{
    key = 'cradle', name = 'Wren\'s String', short = 'Wren\'s string', level = 10,
    description = 'Wren Dabney has had a silver star on a string since before she had a name. She\'d swap it for something of her father\'s. He was a carter, and he was on the road the night the hill came down.',
    not_yet = '"It\'s mine," says Wren. "Off you go."',
    ask = { '"I\'ve had it always," says Wren. "I\'m told a fat man gave it to me. I cut my teeth on it, look. I\'m not selling it."',
        'She drives in a peg. "I\'d swap, though. I\'ve got that, and I\'ve got a drawer. I\'ve nothing of my father\'s. He was JON Dabney, he had a yellow wagon. He cut a notch on a STICK for every trip, and he told my mother '
            .. 'that when he got to fifty he\'d stop at home."',
        '"They say that you can get down to the road now. I\'ve been to the top of the shaft twice. I\'d want to know, and I don\'t want to look."' },
    waiting = '"A yellow wagon," says Wren. "He kept his tally on a stick." She doesn\'t look at the hill.',
    bring = { { item = sm.id.item('tally_stick'), text = 'her father\'s tally stick' } },
    done = { 'Wren counts the notches with her thumb. "Forty-one," she says. She gets to the end, and stops. "That\'s a wren. There, where the next one goes. He\'s cut a WREN."',
        '"Nobody told me that he\'d chosen it," she says. "Brother Marl said that he got it off a biscuit tin."',
        'She pulls the string off over her head, and puts it in your hand without looking at it.' },
    pay = { items = { STARS[3] } },
}
words.find{ room = 'dabneys_wagon', what = { 'stick', 'tally' }, item = 'tally_stick',
    may = function(p) return story:state(p, 'cradle') == 'active' end,
    line = 'You take down the tally stick. It\'s only a hazel stick. You find that you\'ve said thank you.',
    no = 'It\'s a hazel stick with notches in. It was somebody\'s, and it means nothing to you.' }

M.wren = story:giver{ quests = { 'cradle' }, idle = function(p)
    if not words.carries(p, STARS[3]) and story:state(p, 'stars') ~= 'complete' then
        p:tell('"You dropped this," says Wren. "Down my chimney. Is that what you do with things?"')
        p:give(STARS[3])
        return
    end
    p:tell('Wren has the tally stick through her belt. "I\'m thinking of starting one," she says.')
end }

return M
