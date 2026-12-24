-- Sister Elder's quests (design/quests.md): those who ask, the end of the main story, and thanks that are owed to some trees.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local realm = sm.require('packs.realm.realm')
local book = sm.require('packs.west_wood.story.book')
local kinds = sm.require('packs.west_wood.monsters.ring')
local heart = sm.require('packs.west_wood.monsters.heart')
local things = sm.require('packs.west_wood.items.things')
local gear = sm.require('packs.west_wood.items.gear')
sm.require('packs.west_wood.areas.ring')
sm.require('packs.west_wood.story.hollinby')
local story = book.story

local SERIES = 'The Shut Wood'

story:quest{
    key = 'ring', name = 'Those Who Ask', short = 'Those who ask', series = SERIES, step = 9, level = 20, after = { 'roots' },
    description = 'Father Yew does the listening for the druids of the ring, and tells them to go on. Sister Elder wants him stopped.',
    not_yet = '"I\'ll tell you what I tell the rest of them," says Sister Elder. "Go home. Unless you\'ve come with something from the roots?"',
    ask = {
        'You tell her about the white stuff. She puts the knife down. "Orme said that?" she says. "Then it\'s years, and not many. I SAID so. I stood in',
        'the ring and said that a thing you\'ve got to ask for every minute isn\'t given. And YEW said, hush, I can hear them." She\'s crying, and it',
        'isn\'t the onion now. "She\'d stop for the ring, if the ring would. And they stop for him, and he won\'t. He\'s in the YEWS, northwest.',
        'He takes it out of the others when he\'s tired. They kneel down to it. Get them up, or see to them first. There\'s a cup of hers there. I',
        'want that back."' },
    waiting = '"In the yews, north and west of the stones," says Sister Elder. "Mind the ones on their knees. He drinks them, more or less. And fetch me that cup."',
    objectives = { { id = 'yew', kind = 'kill', count = 1, monsters = { kinds.FATHER_YEW }, text = 'Father Yew silenced' },
        { id = 'askers', kind = 'kill', count = 8, monsters = { kinds.ASKER }, text = 'Askers stopped' } },
    bring = { { item = things.YEW_CUP, text = 'the cup from the ledge' } },
    done = function(p)
        p:tell('Sister Elder turns the cup up, and rubs the wax with her thumb. "Pear tree and a gate," she says. "That\'s Hesper VAIL. They sat up with it."')
        if realm.has(p, 'red_valley:vail') then
            p:tell('"I know the seal," you say, and tell her where Dame Vail is now. She hears it out. "Then she knew when to stop," says Sister Elder.')
        end
        return { '"Did he say anything? \'There.\' That\'d be right. He\'d have been listening for it to go quiet. I wonder whether it had."',
            'Outside, the mutter has changed. It takes you a moment. There\'s only one voice in it.' }
    end,
    pay = { exp = 120000, gold = 200 },
}

story:quest{
    key = 'alder', name = 'What Word', short = 'What word', series = SERIES, step = 10, level = 21, after = { 'ring' },
    description = 'Mother Alder is in the tree at the middle of the wood, and hasn\'t stopped asking for twenty-two years. Somebody has to say something to her.',
    not_yet = '"Not yet," says Sister Elder, looking at your feet. "She\'d have you rooted before you\'d said good evening. Get a bit older."',
    ask = {
        '"That\'s her," says Sister Elder. "By herself. South, over the water, up the inside of the tree. She won\'t hear you to begin with. She\'s got twelve',
        'miles of wood in her ears, and it thinks that you\'re an axe. You\'ll have to fight your way to where she can. Take everybody you know." She\'s',
        'wrapping an onion in a cloth, and unwrapping it. "And when she does, it\'s for you to say. I\'ve thought of telling her that it\'s ENOUGH. I\'ve',
        'thought of taking her the bill-hook, and that would be a kindness as well. She might want neither. You could ASK her. It\'d make a change for',
        'somebody to ask HER." She gives you the onion. "If she wants you to stay with her, say NO. Say it out loud."' },
    waiting = '"South, over the water," says Sister Elder. "I\'d come. I would. But I know what I\'d do if she asked me."',
    objectives = { { id = 'alder', kind = 'kill', count = 1, monsters = { heart.ALDER }, text = 'Mother Alder brought to where she can hear' } },
    deeds = { { id = 'answered', text = 'Mother Alder given her answer' } },
    -- it's paid where it ends, in the tree (story/heart.lua). This is for whoever had to go away and train first
    done = '"I heard it," says Sister Elder. "The whole wood did. Sit down. You look like I feel."',
    pay = { exp = 280000, gold = 400 }, mark = 'alder',
    on_finish = function(p) sm.require('packs.west_wood.story.heart').given(p) end,
}

story:giver{ clause = 'west_wood_elder', quests = { 'ring', 'alder' }, idle = book.news{
    { 'winter_march:answer', '"Four thousand of them," says Sister Elder, "and all it wanted was somebody to go and SAY so. I\'m going to be sick, or have some soup."' },
    { 'west_wood:alder_cut', '"Red all the way through," says Sister Elder, looking at your hand. "She always was." She gives you the bigger bowl.' },
    { 'west_wood:alder_quiet', '"Listen," says Sister Elder. You listen. "That\'s it," she says. "That\'s what it used to sound like."' },
    { 'west_wood:alder_asks', '"So you asked her," says Sister Elder. "And she said that she\'d like to go on a bit. That\'s Alder. But there\'s a gap in it now, did you hear? She stops to listen."' },
    { '"There\'s soup," says Sister Elder.' },
} }

-- ---------------------------------------------------------------- nobody asked the trees

local TREES = {
    old_harry = 'You take your hat off to Old Harry, and say thank you. Every rod in him stands quite still. A leaf comes down, and it\'s a clean one.',
    gallows_oak = 'You say thank you. It\'s hard to say what for. The long bough creaks, and the rope drops off it, and lies there.',
    fallen_beech = 'You say thank you to the beech, for the steps. Something shifts under you. She\'s been lying on that arm for years.',
    kings_oak = 'You say thank you, and work the nail out while you\'re there. The order comes down in one wet piece. The oak seems to shake its shoulders.',
}
story:quest{
    key = 'trees', name = 'Nobody Thanked the Trees', short = 'Thanking the trees', level = 20, after = { 'roots' },
    description = 'You ask a wood for something, and when it is done you thank it. Nobody has. Sister Elder knows four that are owed it.',
    not_yet = '"They hold the roof up," says Sister Elder, "and nobody says a word to them." She won\'t say more. She\'s waiting to see what you are.',
    ask = {
        '"It\'s manners," says Sister Elder. "You ask, and it\'s done, and you say THANK YOU. All this was asked for, and never a word since! No wonder',
        'they\'ve got strange. There are four old ones that I\'d start with. The KING\'S OAK, up north of the stones. The one that they hanged people',
        'from, he never liked it. The BEECH that lay down over the king\'s road, so that folk could still get by. And there\'s a great ash, right',
        'over by the burners, that\'s given them poles for eight hundred years. Go up to them, and THANK them. Out loud. Mean it."' },
    waiting = '"An oak with a king\'s nail in it, an oak with a rope on it, a beech that lay down, and the burners\' ash," says Sister Elder. "Have you nothing in your mouth?"',
    deeds = { { id = 'old_harry', text = 'The burners\' ash thanked' }, { id = 'gallows_oak', text = 'The hanging oak thanked' },
        { id = 'fallen_beech', text = 'The beech thanked' }, { id = 'kings_oak', text = 'The King\'s Oak thanked' } },
    done = {
        '"I could tell," says Sister Elder. "The roof\'s been in a good mood." She feels about in the thatch, over the door, and pulls a root,',
        'and it comes away in her fingers as a ring. "From them," she says. "I only live here."' },
    pay = { exp = 45000, gold = 100, items = { gear.LISTENERS_RING } },
}
story:giver{ clause = 'west_wood_elder_trees', quests = { 'trees' }, idle = '"They\'re all right," says Sister Elder, looking up. "You were very nice about it."' }

local rooms = {}
for id in pairs(TREES) do rooms[#rooms + 1] = id end
table.sort(rooms)
book.act{ words = { { 'thank', 4 } }, things = { you = true, oak = true, beech = true, ash = true, tree = true, harry = true, old = true, it = true, him = true, her = true, king = true },
    bare = true, rooms = rooms, run = function(p, _, room)
        p:say_room(p.name .. ' says thank you to a tree.')
        if story:state(p, 'trees') ~= 'active' or story:did(p, 'trees', room) then
            p:tell('You say thank you. It\'s never wasted.')
            return
        end
        p:tell(TREES[room], 'green')
        story:deed(p, 'trees', room)
    end }

return true
