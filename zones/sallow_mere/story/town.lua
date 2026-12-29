-- The quests of the Holms, the roofs and the streets (design/quests.md): the town and its register, and what the Ensign, Agnes, Pip and Mistress Crane
-- want.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local book = sm.require('packs.sallow_mere.story.book')
local zone = sm.require('packs.sallow_mere.zone')
sm.require('packs.sallow_mere.areas.f_streets')
sm.require('packs.sallow_mere.story.west')
local story = book.story
local M = {}      -- by name, what a person's JSON file has them say (answers.lua)

local SERIES = 'The Sallow Mere'

story:quest{
    key = 'town', name = 'All\'s Well', short = 'All\'s well', series = SERIES, step = 6, level = 24, after = { 'moll' },
    description = 'The Bellman of Sallow still goes his rounds under the water. He has the key to the moot hall\'s strongroom, and Pip wants to know why nobody was woken.',
    not_yet = '"You\'d be frightened," says Pip. "I am."',
    ask = {
        '"She held me up," says Pip. "Out of the skylight. That\'s all I\'ve got. I\'d like to know why nobody TOLD them. There\'s a man whose job it was. He\'s down there',
        'now, going round the square, saying that all\'s well. The BELLMAN. He\'s got a key on his belt, and there\'s an iron door in the moot hall, and that\'s where they wrote',
        'things down. When he stops and asks you, there\'s a right answer. You just LOOK at the CLOCK, and SAY it. If you don\'t, he tolls you."' },
    waiting = '"Down the stairs, when it\'s out," says Pip. "In the square. What\'s the hour? he says. And you SAY it. It\'s always the same one."',
    objectives = { { id = 'bellman', kind = 'kill', count = 1, monsters = { sm.id.monster('the_bellman') }, text = 'The Bellman silenced' },
        { id = 'watch', kind = 'kill', count = 8, monsters = { sm.id.monster('sallow_mere_monsters:drowned_watchman') }, text = 'Drowned watchmen relieved' } },
    bring = { { item = sm.id.item('moot_key'), text = 'the moot hall key', take = false } },
    done = {
        '"Paid?" says Pip. "He was PAID? To wait till somebody told him?" He looks down the chimney, for a good while.',
        '"They\'d have been in their nightshirts," he says. "They ARE in their nightshirts. I thought it was just what they wore."' },
    pay = { exp = 150000, gold = 220 },
}

story:quest{
    key = 'book', name = 'The Register', short = 'The register', series = SERIES, step = 7, level = 25, after = { 'town' },
    description = 'The town\'s register is in the strongroom under the moot hall. Pip can\'t read. There\'s one man left at Saint Orrin\'s who can, and doesn\'t eat candles.',
    ask = {
        '"Keep the key," says Pip. "Go and use it. There\'s a clerk down there with a book. He won\'t hurt you, but he won\'t look at you either. TAKE the BOOK. I can\'t read, I\'d only',
        'hold it. There\'s an old monk at the abbey, up north, who waves to me. OSWIN. He\'s in the little room by the big door. He was the only one that waved.',
        'Read it to him. And if my mother\'s in it, would you tell me what she was called?"' },
    waiting = '"The iron door in the moot hall," says somebody, "and down, and west, and right to the end. The BOOK. Then Brother Oswin, at the abbey\'s door."',
    places = { { id = 'room', room = zone:room('the_strongroom'), text = 'The strongroom found' } },
    bring = { { item = sm.id.item('register'), text = 'the register of Sallow', take = false } },
    done = {
        'Brother Oswin reads the last page with his finger under it. When he gets to the abbot he reads that line twice.',
        '"Three hundred crowns," he says. "For beds. He told us that nobody\'d asked. I stood here. I said, Father, they\'re knocking, and he said, it\'s the wind, Oswin." He',
        'gives you back the book. "It was a lot of wind. No, you keep it. There\'s somebody who\'ll want it read to him, and it isn\'t me."' },
    pay = { exp = 160000, gold = 220 },
}

M.pip = story:giver{ quests = { 'town' }, ends = { 'moll' }, starts = { 'book' }, idle = book.news{
    { 'winter_march:answer', '"Gull says that you went to the top of the world," says Pip. "Does it move? No? Not even there?"' },
    { 'sallow_mere:sluice', '"I went down," says Pip. "I put my foot on it. It\'s HARD. And then I couldn\'t think of anything else to do, so I came back up. I\'ll try again tomorrow."' },
    { '"They walk about just the same," says Pip. "But he doesn\'t tell them it\'s all right any more. I think that it\'s better."' },
} }

book.act{ words = { { 'take', 3 }, { 'get', 1 } }, things = { book = true, register = true }, rooms = { 'the_strongroom' }, run = function(p)
    if book.has(p, sm.id.item('register')) > 0 then p:tell('You\'ve got it. He\'s still got his finger out, on the place where the line was.') return end
    if story:state(p, 'book') == nil then
        p:tell('You put your hand out for it. Clerk Pyle looks at you, and at the door, and shakes his head. He\'d want to know who sent you.')
        return
    end
    p:give(sm.id.item('register'))
    p:tell('Clerk Pyle lifts his finger off the line. He blots it. He turns the book round on the desk so that it faces you, and for the first time in twenty-two years he puts down his pen.', 'green')
    p:say_room(p.name .. ' takes the register from the desk, and the clerk lets it go.')
end }

-- ---------------------------------------------------------------- the Ensign's sums

story:quest{
    key = 'kegs', name = 'Eleven Thousand Arrows', short = 'The arrows', level = 23,
    description = 'Ensign Hallow is counting the arrows that Dravitt sells to both sides. He needs her boatswain\'s tally, and fewer people carrying them.',
    not_yet = '"I\'d not feel right, sending you," says the Ensign. "There\'s a form."',
    ask = {
        '"Eleven thousand and some," says the Ensign. "Bought for the royal army, lost on the road, and sold. A third to us. Two thirds, sir, or madam, to the ORCS. They\'ve got',
        'better arrows than I had. I\'ve nearly the whole of it, out of what they say in front of me. I want her boatswain\'s TALLY. He keeps it on him. If you could also see to it',
        'that a dozen or so of these TRADERS weren\'t able to lift anything, it\'d be the first good night that the camp\'s had this year."' },
    waiting = '"The boatswain\'s TALLY," says the Ensign, "and a dozen of the traders. I\'ll carry on here. I\'m up to October."',
    objectives = { { id = 'traders', kind = 'kill', count = 12, monsters = { sm.id.monster('sallow_mere_monsters:wet_trader') }, text = 'Wet traders stopped' } },
    bring = { { item = sm.id.item('sallow_mere_monsters:kegs_ledger'), text = 'the boatswain\'s tally' } },
    done = {
        'The Ensign runs the string through his fingers with his lips moving. "It balances," he says. "To the arrow. She\'s scrupulous, you know."',
        'He puts his foot against the tea chest, and pulls, and the staple comes out of the wood like a tooth. He\'s been able to do that for a month.',
        '"There," he says. "Now I\'m finished. Would you take this? I shan\'t be properly dressed without it, but then, look at me."' },
    pay = { exp = 90000, gold = 200, items = { sm.id.item('ensigns_gorget') } },
}
M.ensign = story:giver{ quests = { 'kegs' }, idle = '"I\'m only waiting for the tide," says the Ensign, "and for somebody to tell me it\'s Thursday. I go on a Thursday."' }

-- ---------------------------------------------------------------- Agnes's one light

local FALSE = { 'false_light_near', 'false_light_crab', 'false_light_south' }
story:quest{
    key = 'lights', name = 'One Good Light', short = 'One good light', level = 24,
    description = 'There are three lanterns on the Holms that aren\'t harbours. Agnes, who keeps the one that is, wants them doused.',
    not_yet = '"You\'ve hardly any light in you yourself," says Agnes. "Come by when you\'ve more."',
    ask = {
        '"There\'s four," says Agnes. "That\'s the trouble. One of them\'s mine. The others are HERS, and they say, come in, come in, and there\'s only rock. You can\'t have',
        'four. How\'s a person to know? There\'s one on the near island, one with the crabs, and a big one, south, by her house. DOUSE them. All three. Then there\'ll be one."' },
    waiting = '"I can still see more than one," says Agnes. "DOUSE the LIGHT. Near island, crab island, and her own."',
    deeds = { { id = FALSE[1], text = 'The light on the Near Holm doused' }, { id = FALSE[2], text = 'The light on the Crab Holm doused' }, { id = FALSE[3], text = 'The light on Dravitt\'s Holm doused' } },
    done = {
        'Agnes stands on her rock, and turns all the way round, slowly, with her hand up to her eyes. It\'s dark everywhere, but here.',
        '"One," she says. "Oh, that\'s right. That\'s how you do it." She sits down next to the eleven stones. "I was ASLEEP," she tells them, and it\'s just a thing that happened.',
        'By and by she gets up, and trims it. "You have the other lamp," she says. "I only need the one."' },
    pay = { exp = 85000, gold = 80, items = { sm.id.item('agnes_lamp') } },
}
M.agnes = story:giver{ quests = { 'lights' }, idle = book.news{
    { 'sallow_mere:sluice', '"There were two boats, last night," says Agnes. "They both came in here. That\'s two. That\'s thirteen, if you count from the other side."' },
    { '"That\'s one," says Agnes. She holds it up, and swings it three times.' },
} }

book.act{ words = { { 'douse', 3 }, { 'extinguish', 3 } }, bare = true, things = { light = true, lantern = true, lamp = true }, rooms = FALSE, run = function(p, _, room)
    if not book.alone(p) then return end
    if story:state(p, 'lights') ~= 'active' then p:tell('You put it out. It\'s somebody\'s job to light it again, and they\'ll be along.') return end
    p:tell('You open the glass, and pinch it out. For a moment there\'s a green one on your eye instead, and then that goes too.')
    p:say_room(p.name .. ' puts out the lantern.')
    story:deed(p, 'lights', room)
end }

-- ---------------------------------------------------------------- Pip's mother

story:quest{
    key = 'mother', name = 'The Blue Door', short = 'The blue door', level = 25, after = { 'town' },
    description = 'Pip Highwater was born on the ridge of the moot hall. His mother put him out through a skylight, and there was a blue door. He\'d like something of hers.',
    ask = {
        '"I know one thing about her," says Pip. "The slater who pulled me out told me, and he died when I was six. She was standing on a chair, on a table. She\'d painted the',
        'front door BLUE, that week. He\'d joked her about it. She said, here, take him, and he took me, and he turned round to put me down so that he\'d have both hands.',
        'And he turned back. There must be a blue door down there. Is there anything in it that\'s SMALL?"' },
    waiting = '"A blue door," says Pip. "It\'ll be off Abbey Street. The slater came from that side. Only something small."',
    places = { { id = 'door', room = zone:room('the_blue_door'), text = 'The blue door found' } },
    bring = { { item = sm.id.item('blue_ribbon'), text = 'something of hers' } },
    done = {
        'You tell him about the drip in the paint. You tell him the chair\'s still on the table. In the register, you say, there\'s a Rose Wharton, Abbey Lane, one expected.',
        '"Rose," says Pip. He tries it, up and down. He ties the ribbon round his wrist, and then he looks at it as if it might say something.',
        '"She painted it for me," he says. "I was the visitor."' },
    pay = { exp = 90000, gold = 60, items = { sm.id.item('pips_boathook') } },
}
M.pip_mother = story:giver{ quests = { 'mother' }, idle = function(p)
    p:tell(story:state(p, 'mother') == 'complete' and '"Rose Wharton\'s boy," says Pip. "That\'s who I am. I looked it up. I mean, you did."'
        or '"I had one," says Pip. "Everybody\'s got to have had one. I don\'t know you well enough yet."')
end }

book.act{ words = { { 'take', 3 }, { 'get', 1 }, { 'untie', 3 } }, things = { ribbon = true, blue = true, bow = true }, rooms = { 'the_blue_door' }, run = function(p)
    if book.has(p, sm.id.item('blue_ribbon')) > 0 then p:tell('You\'ve got it.') return end
    if story:state(p, 'mother') ~= 'active' then p:tell('It\'s for somebody. It\'s been tied by a person who was thinking about them.') return end
    if not book.alone(p) then return end
    p:give(sm.id.item('blue_ribbon'))
    p:tell('It\'s a proper bow, and it comes undone with one pull, as it was meant to.')
    p:say_room(p.name .. ' unties a blue ribbon from the cradle.')
end }

-- ---------------------------------------------------------------- the roll

local ROLL = { 'Ann Hasp.', 'Peg Munt.', 'Little Tom Pyle.', 'Davy Gadd. Davy? He\'s here, miss.', 'Eighteen names, and after each a small voice says something, and a coat\'s gone from its peg.' }
story:quest{
    key = 'roll', name = 'Eighteen Small Coats', short = 'Eighteen coats', level = 25,
    description = 'Mistress Crane can\'t let her class go home till the roll\'s been called, and five of them are missing their slates. The drowned of the town have them.',
    not_yet = '"I\'m afraid that you\'re not quite up to this form," says Mistress Crane.',
    ask = {
        '"There are eighteen," says Mistress Crane. "I had them by the hand. When it got to the stairs there were some that let go, and I\'ve thirteen who answer. If a child\'s',
        'not at school then his parents have him. That\'s where I should look. They\'ll have picked up the SLATE. They won\'t want to give it to you, and who could blame them?',
        'I need FIVE. And then I can CALL the ROLL. No. I can\'t. Every time I get to the end of it I start to," and she looks at her cuffs. "Would you CALL it?"' },
    waiting = '"Five slates," says Mistress Crane, "and then, if you\'d be so kind, CALL the ROLL. Clearly. They\'re at the back."',
    bring = { { item = sm.id.item('sallow_mere_monsters:slate'), count = 5, text = 'children\'s slates' } },
    deeds = { { id = 'called', text = 'The roll called' } },
    done = {
        'There are eighteen empty pegs. The door\'s open, on to the lane, and there\'s a bit of sun in it, that you\'d swear wasn\'t there. You can hear them, going off up the hill.',
        '"No running," says Mistress Crane. She takes the pins out of her hair, one by one, and lays them in the tray for the chalk. "You\'ve a good voice," she says. "You may be',
        'monitor." When you look up from what she\'s put in your hand she\'s wiping the board. She stops at the cart. She leaves that.' },
    pay = { exp = 125000, gold = 80, items = { sm.id.item('school_slate') } },
    again = { exp = 6000, gold = 40, done = '"Another?" says Mistress Crane. "I wondered whose that peg was."' },
}
M.crane = story:giver{ quests = { 'roll' }, idle = '"School\'s over," says Mistress Crane. "I\'m only tidying up. But if there should be any more slates, I\'d like to have them all."' }

book.act{ words = { { 'call', 3 }, { 'read', 4 } }, things = { roll = true, names = true, register = true }, rooms = { 'the_school' }, run = function(p, thing)
    if thing == 'register' then return false end
    if story:state(p, 'roll') ~= 'active' then p:tell('"In a moment," says Mistress Crane. "We\'re not all here."') return end
    if book.has(p, sm.id.item('sallow_mere_monsters:slate')) < 5 then p:tell('You begin. "Here, miss." "Here, miss." Then there\'s one that doesn\'t say anything, and Mistress Crane puts her hand on your arm. You haven\'t got all the slates.') return end
    if story:did(p, 'roll', 'called') then p:tell('You\'ve called it. They\'ve gone.') return end
    for _, line in ipairs(ROLL) do p:tell(line, 'cyan') end
    p:say_room(p.name .. ' calls a list of children\'s names, and they\'re answered.')
    story:deed(p, 'roll', 'called')
end }

return M
