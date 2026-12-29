-- The main story (design/quests.md): ten quests, from a man who's worried about his props to a wall with one name too many on it.
--
-- Returns the zone's realm.story, which the other files here add to.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local realm = sm.require('packs.realm.realm')
local zone = sm.require('packs.red_valley.zone')
local words = sm.require('packs.red_valley.story.words')
local M = {}      -- by name, what a person's JSON file has them say (answers.lua)

local story = realm.story('red_valley')
local SERIES = 'The Red Valley'

local function item(id) return sm.id.item(id) end
local function room(id) return zone:room(id) end
-- a key that's been lost is lent again
local function lent(id, says, again)
    return function(p)
        p:tell(says)
        if not words.carries(p, item(id)) then
            p:tell(again)
            p:give(item(id))
        end
    end
end

-- ---------------------------------------------------------------- Tam Corrie

story:quest{
    key = 'props', name = 'What Eats the Props', short = 'The props', series = SERIES, step = 1, level = 10,
    description = 'Tam Corrie\'s tunnel is held up with wagon axles, and something is eating them. He wants six of the gnawers killed, and somebody to go '
        .. 'down the shaft in the lower working and say what\'s there.',
    not_yet = '"Come back when you\'re bigger than a prop," says Corrie.',
    ask = { '"Something\'s eating my props," says Corrie. "Not worm. Worm doesn\'t leave tooth marks as wide as my hand."',
        '"Kill me half a dozen. And there\'s a shaft at the bottom of the lower working, southwest from the Wet Place. We broke through into something and the lads won\'t go back. '
            .. 'Go down the ladder, and tell me what you\'re standing on."' },
    waiting = '"Half a dozen of the brutes," says Corrie, "and what\'s at the foot of the shaft."',
    objectives = { { id = 'gnawers', kind = 'kill', count = 6, monsters = { sm.id.monster('red_valley_monsters:prop_gnawer'), sm.id.monster('red_valley_monsters:old_gnawer') }, text = 'Prop gnawers killed' } },
    places = { { id = 'shaft', room = room('road_shaft'), text = 'The foot of the shaft' } },
    done = { '"Cobbles?" says Corrie. He sits down on a barrow. "With a gutter?"',
        '"That\'s the road. That\'s the old road, down there. We\'ve been digging twenty-two years to get past it, and it\'s been under us the whole way."' },
    pay = { exp = 2500, gold = 15, items = { item('red_valley_monsters:diggers_helm') } },
}

story:quest{
    key = 'wagon', name = 'Twelve Wagons', short = 'The wagons', series = SERIES, step = 2, level = 10, after = { 'props' },
    description = 'Twelve wagons were on the road when the hill came down. Corrie wants to know whose they were, and would like the bag out of one with a name on it.',
    ask = { '"There were twelve wagons on it," says Corrie. "They set off up from Redford that evening, all in a line. My brother had the first."',
        '"One of them\'ll have papers. A carter keeps his papers in a bag, on a peg, by his head. Bring me it. Don\'t bring me anything else." He looks at the hill. "I\'ll fetch him '
            .. 'myself."' },
    waiting = '"A carter\'s bag, off its peg. Somewhere along that road," says Corrie.',
    bring = { { item = item('carters_bag'), text = 'a carter\'s bag' } },
    done = { 'Corrie wipes his hands and unfolds the paper. He reads it with his finger. Then he reads the top line again.',
        '"This is dated the day before," he says. "It says the valley road\'s to be shut. It\'s an order. It\'s got a king on it." He folds it up very small. "You can\'t order rain."',
        '"Take the south gate to Redford, and up into the belfry. BROTHER MARL keeps the books. You show him the date, and ask him about his LIST."' },
    pay = { exp = 3500, gold = 20, items = { item('corries_hammer') } },
}

words.find{ room = 'dabneys_wagon', what = { 'bag', 'satchel' }, item = 'carters_bag',
    may = function(p) return story:state(p, 'wagon') == 'active' end,
    line = 'You lift the bag off its peg, past the carter\'s shoulder. It\'s stiff, and it comes away with the shape of the peg in it. There\'s a paper inside.',
    no = 'You\'ve a hand on the strap. He looks as if he\'d mind, and you\'ve nobody to take it to.' }

M.corrie = story:giver{ quests = { 'props', 'wagon' },
    idle = '"The hill\'s quiet," says Corrie. "I don\'t like it when it\'s quiet. Go and see BROTHER MARL, he\'s in the belfry."' }

-- ---------------------------------------------------------------- Brother Marl

story:quest{
    key = 'names', name = 'The Parish Register', short = 'The register', series = SERIES, step = 3, level = 10, after = { 'wagon' },
    description = 'Brother Marl is making a list of the people Redford lost, out of his head. The register would have them all, and it\'s in the vestry of his church, four fathoms down.',
    not_yet = '"I\'m making a list of who we lost," says Marl. "From memory. I keep getting to the Pyms and having to start again."',
    ask = { 'Marl holds the date up to the window, and then to the other window.',
        '"The day before! But then they\'d have..." He puts it down. "One doesn\'t like to finish that. One would want to be sure how many. It\'s all in the register, everybody who was here. '
            .. 'It\'s down in the vestry."',
        '"You go by the stair. If they\'re kneeling, go round. If they turn, I shouldn\'t reason with them."' },
    waiting = '"The register," says Marl. "It\'s a tall book. In the vestry, beyond the chancel. I\'d go myself, only they will ask me things."',
    bring = { { item = item('parish_register'), text = 'the parish register' } },
    done = { 'Marl runs his pen down the last page. It takes him a good while. You hear him say "Oh dear" to the Pyms.',
        '"Two hundred and three in the parish," he says, "and a hundred and forty of us came out of it. Sixty-three. And I\'ll tell you a thing I never thought was odd. The hundred and forty were '
            .. 'all in one place. We\'d been asked to SUPPER."' },
    pay = { exp = 5000, gold = 25, items = { item('hymn_beads') } },
}

words.find{ room = 'vestry', what = { 'register' }, item = 'parish_register',
    may = function(p) return story:state(p, 'names') == 'active' end,
    line = 'You take the register from under the candlestick. A surplice at the end of the row leans out to see who it is.',
    no = 'It\'s somebody\'s register, and it\'s dry where it is. You\'d want a curate\'s word for it.' }

story:quest{
    key = 'supper', name = 'Supper at the Manor', short = 'The supper', series = SERIES, step = 4, level = 11, after = { 'names' },
    description = 'Dame Vail asked the whole village to supper on the night that the hill fell. Marl wants one of the cards. The pickers in the orchards and the vines had them, and never '
        .. 'came in. Hanna Quince, at the cider house, was the one who baked.',
    not_yet = '"I want to think about that supper," says Marl. "Come back when you\'ve a little more on you. It\'s the orchards next, and they\'re not what they were."',
    ask = { '"There was a card," says Marl. "One to every house. Everybody\'s used them since for lighting the stove. I\'d like to see what it said."',
        '"The pickers had them too, out in the orchards. The ones who didn\'t come in. I expect they\'re still picking. Try among them, or in the vines. And then show it to HANNA QUINCE, at the cider '
            .. 'house. She baked for it, and she\'s never said one word to me about it that she\'d say in church."' },
    waiting = '"A card, with a gilt edge. The pickers had them. Then Hanna Quince, at the cider house," says Marl.',
    bring = { { item = item('red_valley_monsters:supper_card'), text = 'a card for the supper' } },
    done = { 'Hanna reads the card at arm\'s length, and then she turns it round and reads you.',
        '"Forty pies, I did," she says. "Forty! With no notice. She stood in this door in her good boots, and she said, all of them, Hanna, all of them, and the dogs. She\'d been crying. I '
            .. 'thought, well, that\'s it, she\'s going the way of her aunt."',
        '"I was cross. I told the Hales she was off her head, and not to put themselves out." She turns the card over. There\'s nothing on the back. "I told everyone in Church Lane."' },
    pay = { exp = 8000, gold = 40, items = { item('red_valley_monsters:pickers_gloves') } },
}

M.marl = story:giver{ quests = { 'names' }, starts = { 'supper' },
    idle = '"I\'ve a list," says Marl, "and nobody to read it to that isn\'t on it."' }

-- ---------------------------------------------------------------- Hanna Quince, and Ned Garrow

story:quest{
    key = 'drain', name = 'A Drain', short = 'The drain', series = SERIES, step = 5, level = 12, after = { 'supper' },
    description = 'Hanna sold beer to twelve men who were digging a drain at the clay pits that autumn, in the driest year anybody remembers. She wants it looked at, all the way to its end, and '
        .. 'the foreman\'s pit-book. Ned Garrow, the potter, had the contract.',
    not_yet = '"There\'s something else," says Hanna, "but it isn\'t for you yet. It\'s wet down there."',
    ask = { '"I\'ll tell you what else," says Hanna. "Ned Garrow\'s pits. He\'d twelve men on that autumn, digging a drain. They drank here. They\'d money like water, and there WASN\'T any water. '
            .. 'It hadn\'t rained since hay harvest. What do you drain a dry pit for?"',
        '"Go and look. All the way to the end of it, mind, and see where it comes out. The foreman kept a book. Then go and stand in front of Ned with it."' },
    waiting = '"See where that drain comes out," says Hanna, "and find the foreman\'s book. Then NED GARROW."',
    places = { { id = 'end', room = room('drains_end'), text = 'The end of the drain' } },
    bring = { { item = item('pit_book'), text = 'the pit-book' } },
    done = { 'Ned looks at the book for some time without opening it.',
        '"It was a drain," he says. "She told me that it was a drain. She paid ten times what a drain costs, and I said, that\'s handsome, and I never..." The jug goes round, and goes wrong. "It goes '
            .. 'uphill. I\'m a potter. I know which way water goes."',
        '"There was a stout man in a dressing gown came to look at it. He went down with some candles. He said that it was a lovely bit of work."' },
    pay = { exp = 12000, gold = 60, items = { item('red_valley_monsters:pitmans_boots') } },
}

words.find{ room = 'pitmens_bothy', what = { 'book', 'pit-book', 'pitbook' }, item = 'pit_book',
    may = function(p) return story:state(p, 'drain') == 'active' end,
    line = 'You untie the pit-book. The pencil goes on swinging on its string.',
    no = 'It\'s yards and hours, and it\'s none of your business.' }

M.quince = story:giver{ ends = { 'supper' }, starts = { 'drain' },
    idle = '"I tell them all it was good pie," says Hanna. "It was, too."' }

story:quest{
    key = 'gate', name = 'Her Ladyship\'s Gate', short = 'The gate', series = SERIES, step = 6, level = 13, after = { 'drain' },
    description = 'If anybody knows what the drain was for it\'s Dame Vail, and she hasn\'t been seen in twenty-two years. Her steward keeps the lodge at Vail Manor. The gardens don\'t care for '
        .. 'visitors, and could do with thinning.',
    not_yet = '"I\'d say more," says Ned, "to somebody I thought would live to be told it."',
    ask = { '"You want to ask HER," says Ned. "I\'ve wanted to for twenty-two years. She\'s up at the house. There\'s a light."',
        '"CORBET LISLE keeps the gate. He\'ll tell you that she isn\'t receiving. Do something about those gardens first, eight or so of whatever\'s walking about in them, and he might look up '
            .. 'from his book."' },
    waiting = '"Eight of what\'s in those gardens," says Ned, "and then you go and be polite to CORBET LISLE."',
    objectives = { { id = 'garden', kind = 'kill', count = 8, monsters = { sm.id.monster('red_valley_monsters:topiary_hound'), sm.id.monster('red_valley_monsters:garden_statue'), sm.id.monster('red_valley_monsters:white_peacock'), sm.id.monster('red_valley_monsters:topiary_bull') }, text = 'Garden things put down' } },
    places = { { id = 'gate', room = room('manor_gate'), text = 'The gate of Vail Manor' } },
    done = { 'The old man looks past you at the garden, where it\'s quiet. He dips his pen. He writes your name in the visitors\' book, under the last one, and blots it.',
        '"The gentleman before you came from the king," he says. "He had been riding for five days. He wouldn\'t sit down. Her ladyship read what he\'d brought, standing up, and sent for her '
            .. 'boots."' },
    pay = { exp = 14000, gold = 80, items = { item('red_valley_monsters:holly_shield') } },
}

M.garrow = story:giver{ ends = { 'drain' }, starts = { 'gate' },
    idle = '"I\'ve thrown that jug every day since," says Ned. "I can\'t get the handle to go on."' }

-- ---------------------------------------------------------------- Corbet Lisle

story:quest{
    key = 'order', name = 'The King\'s Order', short = 'The order', series = SERIES, step = 7, level = 14, after = { 'gate' },
    description = 'Corbet Lisle has never read the king\'s order. It\'s in the drawer of the desk in the Dame\'s study, upstairs in the house. He has lent you the key to the front door.',
    not_yet = '"There is an errand," says Lisle. "I couldn\'t in conscience give it to anybody under fourteen. I mean in standing. I couldn\'t say why."',
    ask = { '"She never told me what was in it," says Lisle. "I asked, and she said, plague, Corbet, behind the pass, and we aren\'t to talk of it. So I have not talked of it."',
        '"I\'d like to know. I find that I would like to know very much. It will be in the DRAWER of her desk. The study is upstairs, at the back." He takes a key from around his neck. "I oil it every '
            .. 'Sunday. Please wipe your feet. Mrs HARBOTTLE notices."' },
    on_start = function(p) p:give(item('house_key')) end,
    waiting = lent('house_key', '"The drawer of the desk, in the study," says Lisle. "Upstairs, at the back."', '"You have mislaid the key. I had it copied."'),
    bring = { { item = item('kings_order'), text = 'the king\'s order' } },
    done = { 'Lisle puts his spectacles on. He reads it standing up.',
        '"It isn\'t plague," he says. After a time he says, "I dressed her for the road that night, and held the lamp. I said, will your ladyship be long? She said that she would only be as long as it '
            .. 'took." He folds the order along the old folds. "The seal\'s genuine. The hand\'s the king\'s own. He blots."',
        '"She isn\'t in the house. You\'ll have seen that. I\'ve told people for twenty-two years that she isn\'t receiving, and it has been perfectly true."' },
    pay = { exp = 20000, gold = 120, items = { item('red_valley_monsters:livery_coat') } },
}

for _, word in ipairs{ 'open', 'search' } do
    words.on{ word = word, room = 'the_study', what = { 'drawer', 'desk' }, run = function(p)
        if words.carries(p, item('kings_order')) then return p:tell('There\'s nothing else in the drawer but a pencil and some string.') end
        if story:state(p, 'order') ~= 'active' then
            return p:tell('It\'s locked, or it\'s stuck, or it\'s private. You find that you\'ve taken your hand away.')
        end
        p:tell('The drawer sticks, and then it doesn\'t. There\'s a pencil in it, a ball of string, and one sheet of paper folded small.')
        p:say_room(('%s opens the drawer of the desk.'):format(p.name))
        p:give(item('kings_order'))
    end }
end

story:quest{
    key = 'lamps', name = 'Four Lamps', short = 'The lamps', series = SERIES, step = 8, level = 15, after = { 'order' },
    description = 'The Dame went up the barrow hill in the spring after the slide, with four lamps to see her way home by, and never came back. Lisle wants them lit again: on the Lady Stone, the Old '
        .. 'Man, the Drowned Cairn and the Hanging Thorn.',
    not_yet = '"I shall want something else done," says Lisle, "on the hill. Not yet, I think. It would be on my conscience, and there isn\'t room."',
    ask = { '"In the spring she went up to the barrows," says Lisle. "She had a mason with her, and he came down and she didn\'t. She\'d put four lamps out, so that she could see her way '
            .. 'home."',
        '"I used to go up and light them. I can\'t manage the hill now. They\'re on the Lady Stone and the Old Man, and the cairn in the water, and the thorn tree. Would you LIGHT them? I don\'t suppose that '
            .. 'she\'s coming. I\'d like it to be possible."' },
    waiting = '"Four of them," says Lisle. "The Lady Stone, the Old Man, the cairn in the water, and the thorn."',
    deeds = { { id = 'lamp_east', text = 'The lamp on the Lady Stone' }, { id = 'lamp_west', text = 'The Old Man\'s lamp' },
        { id = 'lamp_far', text = 'The lamp on the cairn' }, { id = 'lamp_south', text = 'The lamp in the thorn' } },
    done = { 'Lisle has moved his chair to the other window. There are four sparks on the hill.',
        '"One of them went out just now," he says, "and then it was lit again. That wasn\'t you. You were on my step."' },
    pay = { exp = 24000, gold = 150 },
}

-- something always comes to see who has lit it
for _, id in ipairs{ 'lamp_east', 'lamp_west', 'lamp_far', 'lamp_south' } do
    words.on{ word = 'light', room = id, what = { 'lamp' }, run = function(p)
        if story:state(p, 'lamps') ~= 'active' or story:did(p, 'lamps', id) then
            return p:tell(story:did(p, 'lamps', id) and 'It\'s burning well enough.' or 'The wick\'s damp. It isn\'t yours to light.')
        end
        p:tell('The wick spits, and catches. It\'s a very small light for so much hill.')
        p:say_room(('%s lights the lamp.'):format(p.name))
        story:deed(p, 'lamps', id)
        if sm.room.spawn(p.map, p.room, { monster = sm.id.monster('red_valley_monsters:barrow_wight'), no_delay = true, crowd = true }) then
            sm.room.tell(p.map, p.room, 'The turf at the edge of the light sits up.', 'red')
        end
    end }
end

story:quest{
    key = 'wall', name = 'The Door in the Red Barrow', short = 'The door', series = SERIES, step = 9, level = 15, after = { 'lamps' },
    description = 'Somebody is alive, or something like it, at the bottom of the red barrow. The Dame\'s seal opens the last door there. Harl, the first lord of the valley, sits in front of it.',
    ask = { 'Lisle unlocks his desk, and takes out something wrapped in a clean handkerchief. It\'s an iron seal.',
        '"There was a door made. New oak. She had me order the iron for it. She sealed it, from the inside, so she must have meant that somebody with this could open it." He holds it out. "I\'ve had this in '
            .. 'my desk for twenty-two years. I ought to have asked what for."',
        '"There\'s someone sitting in front of that door. She used to say that every family has one. I should take friends."' },
    on_start = function(p) p:give(item('seal_iron')) end,
    waiting = lent('seal_iron', '"The big barrow," says Lisle. "The door behind his chair. Tell her that I kept the book up."', '"You\'ve lost her ladyship\'s seal. There were two. There are not three."'),
    objectives = { { id = 'harl', kind = 'kill', count = 1, monsters = { sm.id.monster('harl') }, text = 'Harl put down' } },
    deeds = { { id = 'wall', text = 'The Dame\'s wall' } },
    done = { '"You\'ve read it," says the Dame. "Then somebody has. Sixty-three. I put it down in the order that they\'d have come in to supper."',
        '"I sent them a card, and I didn\'t say why. I\'d given my word. I thought, I\'ve only to ask, they always come. And I\'d have had to say one thing, one, to one of them, and it\'d have been '
            .. 'all round the village in ten minutes, and they\'d all have been in my house."',
        '"He gets up, you know. You\'ve put him down, and he\'ll be up by morning. That\'s why I\'m sitting here."' },
    pay = { exp = 30000, gold = 200, items = { item('housekeepers_keys') } },
}

M.lisle = story:giver{ ends = { 'gate' }, quests = { 'order', 'lamps' }, starts = { 'wall' },
    idle = function(p)
        if story:state(p, 'child') == 'complete' then
            p:tell('Lisle has turned to a new page in the visitors\' book. It says MISS W. DABNEY, REDFORD, and the ink\'s hardly dry.')
        elseif story:state(p, 'wall') == 'complete' then
            p:tell('"You\'ve spoken with her?" says Lisle. He stands up. It takes him some time. "Was she warm enough?"')
        else
            p:tell('"Her ladyship isn\'t receiving," says Lisle.')
        end
    end }

-- ---------------------------------------------------------------- Dame Vail, and the last name

local function wall(p)
    if story:state(p, 'child') == 'complete' then
        p:tell('The last line of all has been scratched out, with the same nail, a great many times over. Under it, in a very clear hand, there\'s a sum. It says 62.')
        return
    end
    p:tell('It begins with Hale, Walter, and it goes down the wall, by houses, along Church Lane and round the green. There are ages. There are five Pyms.')
    p:tell('The last line\'s down by the floor, where she must have had to lie on her side to do it. It says: Dabney\'s child, that had no name yet.')
    story:deed(p, 'wall', 'wall')
end
words.on{ word = 'read', room = 'dames_chamber', what = { 'wall', 'names', 'name' }, run = wall }

story:quest{
    key = 'child', name = 'Dabney\'s Child', short = 'The last name', series = SERIES, step = 10, level = 15, after = { 'wall' },
    description = 'The last line on the Dame\'s wall is a child that had no name yet. She has asked you to take the list to Redford, and have it read out, every one of them, to whoever\'s left.',
    ask = { '"Take it to them," says the Dame. There\'s a roll of paper on the shelf, black with charcoal. "I\'d like it read, by somebody who has the right to be angry."',
        '"The last one I never had a name for. She was three hours old. I\'d sent up a shawl. If there\'s a grave, put this on it." She turns the ring round and round, and it comes off. "No. When it\'s '
            .. 'been read. They may not want it from me."',
        'She doesn\'t give you the ring. She puts it into the roll, and ties it up.' },
    on_start = function(p) p:give(item('wall_rubbing')) end,
    waiting = lent('wall_rubbing', '"Redford," says the Dame. "Read it to somebody. Every name."', '"I had done two, in case," says the Dame.'),
    bring = { { item = item('wall_rubbing'), text = 'the names from the wall' } },
    done = { 'Wren takes the roll and reads it, sitting on the ridge, with her lips moving. She knows them all. She has been past their chimneys every day of her life.',
        'She gets to the end. She reads it again. She puts her thumb over it, and takes it off.',
        '"That\'s me," says Wren.',
        '"Dabney\'s child. That\'s ME. She\'s had me on there the whole..." She has begun to laugh, and it isn\'t altogether laughing. "She\'s been sat in the dark for twenty-two years, being sorry about '
            .. 'ME? I\'m up a LADDER!"',
        'A ring falls out of the paper. Wren picks it up out of the thatch, looks at the pear tree on it and the shut gate, and holds it out to you. "You have that. I\'d only lose it down a chimney. I\'m going '
            .. 'up there. I don\'t care who\'s sitting in front of the door. Somebody\'s got to tell her that she can\'t COUNT."' },
    pay = { exp = 90000, gold = 300, items = { item('vail_seal') } }, mark = 'vail',
}

M.vail = story:giver{ ends = { 'wall' }, starts = { 'child' },
    idle = function(p)
        if story:state(p, 'child') == 'complete' then
            p:tell('"She came," says the Dame. "She walked straight past him. She was so cross that I don\'t think he liked to say anything." She\'s still leaning on the door. "She has her father\'s chin. She\'s coming '
                .. 'again on Sunday, and she\'s bringing pie."')
        elseif story:state(p, 'wall') == 'active' then
            p:tell('"Read it first," says the Dame. "Then I\'ll know who I\'m talking to."')
        else
            p:tell('"You shouldn\'t be in here," says the Dame. "Nobody has a card."')
        end
    end }

M.wren_name = story:giver{ ends = { 'child' },
    idle = function(p)
        if story:state(p, 'child') == 'complete' then
            p:tell('"Sixty-two," says Wren. "She\'s done it again underneath, neat. I watched her."')
        else
            p:tell('"I know who\'s down there," says Wren. "I don\'t need it on a list. There\'s only my mother that I never met, and I\'ve got her nose."')
        end
    end }

M.story = story
return M
