-- The Warrens' quests (design/quests.md): Mother Rook's seal and her score with the hangman, the doctor's, and the letter that
-- was for this city all along.

local sm = sm or require('tools.mock_sm.mock_sm')
local realm = sm.require('packs.realm.realm')
local book = sm.require('packs.royal_city.story.book')
local story, kill, see, item = book.story, book.kill, book.see, book.item
local M = {}      -- by name, what a person's JSON file has them say (answers.lua)

story:quest{
    key = 'seal_war', name = 'Who Pays the Crows', short = 'Who pays the Crows', series = 'The Seals of Highcrown', step = 7, level = 29,
    after = { 'seal_dck', 'seal_crf' },
    description = 'The watch is paid to stay out of the Warrens. Mother Rook wants to know who pays the Crows to be in them, and thinks it\'s written '
        .. 'down.',
    not_yet = '"Docks and Crafts, before me," says Mother Rook. "I\'m last on any list. I like to see who else has had the nerve."',
    ask = {
        '"I\'ll put my name to a thing that says it plain," says Mother Rook. "They tell the king it\'s us. Thieves by nature. So he keeps his watch on the big '
            .. 'streets, and we\'re let rot."',
        '"But the Crows get money. Not from us. We haven\'t any. Those lieutenants have a book. Clear me a few alleys, and bring me the book, and I\'ll show you '
            .. 'whose hand\'s in it."',
    },
    waiting = '"The one with the cane has the book," says Mother Rook. "You\'ll find him in one of the roosts, or up on the roofs."',
    objectives = { kill('crows', 16, 'Crows brought down', 'royal_city_monsters:crow_boy', 'royal_city_monsters:knife_sister', 'royal_city_monsters:crow_lieutenant') },
    places = { see('roof', 'rookery_foot', 'The top of the Rookery stair') },
    bring = { item('royal_city_monsters:crow_ledger', 1, 'the Crows\' ledger') },
    done = {
        'She holds the book at arm\'s length and turns it the right way up. "A shut hand," she says. "That\'s the council\'s. For keeping it bad."',
        '"Well, I\'m not surprised. I\'d only hoped to be." She takes the seal out of the tea caddy, spits on it, and thumps it down.',
        '"There\'s one left, if you\'ve done the scholars and the holy ones. Isaura Penhallow, up on the Heights. She\'ll seal it to spite them. I used to do her '
            .. 'laundry."',
    },
    pay = { exp = 320000, gold = 120, items = { sm.id.item('seal_warrens') } }, mark = 'crows',
}
M.mother_rook = story:giver{ quests = { 'seal_war' }, idle = '"Have you eaten?" says Mother Rook.' }

story:quest{
    key = 'halter', name = 'The Long Drop', short = 'The long drop', level = 30, after = { 'seal_war' },
    description = 'Jack Halter was the hangman, and is king of the Crows. Mother Rook would like it to be somebody else\'s turn.',
    not_yet = '"First find me who pays them," says Mother Rook. "I\'ll not have you hanged for half a reason."',
    ask = '"Thirteen steps, he has, in the yard at the end of Lamp Court. He\'ll put his rope on whoever he likes the look of, and haul. You can\'t do a thing while '
        .. 'you\'re on it. Your friends can. They\'ve to cut at him till he lets go. So have some friends."',
    waiting = '"He waters those geraniums at the same time every day," says Mother Rook.',
    objectives = { kill('halter', 1, 'Jack Halter', 'jack_halter') },
    done = 'Mother Rook says nothing. She puts the babies down, one at a time, and goes and stands at the door for a while with her back to you. "He was a good '
        .. 'climber, my Tom," she says.',
    pay = { exp = 210000, gold = 200 }, mark = 'halter',
}
M.mother_halter = story:giver{ quests = { 'halter' }, idle = '"There\'s washing on that scaffold, now," says Mother Rook. "It gets the sun."' }

story:quest{
    key = 'physic', name = 'A Pin for Each Cough', short = 'A pin for each cough', level = 29,
    description = 'Doctor Fen thinks that the cough in the Warrens comes up out of the wells, with the bone-pickers.',
    ask = '"I want to look inside one," says Doctor Fen. "Several. There\'s a gland behind the jaw. I know how that sounds. If I\'m right then it isn\'t a curse, or '
        .. 'poor morals. It\'s only the water, and one can boil water."',
    waiting = '"They like the alleys near the wells," says Doctor Fen. "They bite. Do wash."',
    objectives = { kill('pickers', 12, 'Bone-pickers put down', 'royal_city_monsters:bone_picker') },
    bring = { item('royal_city_monsters:marrow_gland', 4, 'a bone-picker\'s gland') },
    done = 'He holds one up to the skylight. "Oh, you beauty," says Doctor Fen. He goes to the door and shouts, "BOIL IT!" at the whole of the Warrens. After a bit '
        .. 'somebody shouts back, "BOIL WHAT?"',
    pay = { exp = 120000, gold = 30 },
}
M.fen = story:giver{ quests = { 'physic' }, idle = '"Eleven pins out this week," says Doctor Fen. "I\'ve had to buy a box to keep them in."' }

-- Her letter is one of Quill's round (gate.lua): the quest is hers once she's been given it.
local LETTER = sm.id.item('letter_royal_city')

story:quest{
    key = 'tansy', name = 'Leave the Lamp', short = 'Leave the lamp', level = 26,
    after = { function(p) return realm.has(p, 'royal_city:post') end },
    not_yet = '"There\'s been no post," says Tansy. "There wouldn\'t be. It\'d be at the gate, wouldn\'t it? With old Quill."',
    description = 'Col Barrow wrote to Tansy Rook on the night the army marched. The mouth of the drain he used to come in by is under the well in Lamp '
        .. 'Court.',
    ask = {
        'She reads it standing up. Then she reads it again, and laughs, and has to sit down. "He heard them do it," she says. "Pulling the handle off. He thought it was '
            .. 'funny."',
        '"He says the wash-house drain. It comes out under the well. Nobody\'s cleared it for years. Would you go down, and see if a man could still get '
            .. 'through? I know. I only want to know if it\'s open."',
    },
    waiting = '"Under the well," says Tansy. "Only see if it\'s clear."',
    places = { see('drain', 'foot_of_the_well', 'The drain under the well') },
    done = '"It\'s clear?" says Tansy. "Then that\'s all right. Then he can come if he likes." She turns up the lamp. "That\'s all I ever wanted. I didn\'t want it to be '
        .. '\'cause of the drain."',
    pay = { exp = 90000, gold = 5 },
}
M.tansy = story:giver{ quests = { 'tansy' }, idle = '"He\'ll be late," says Tansy Rook. She sounds quite comfortable about it.' }

sm.room.on('after_enter', { map = book.zone.map, rooms = { book.zone:room('tansys_room') }, who = 'player' }, function(_, p)
    if realm.has(p, 'royal_city:post') then return end
    for _, i in ipairs(p:carries()) do
        if i == LETTER then
            p:take(LETTER, 1)
            p:tell('Tansy Rook looks at the letter in your hand, and sees the bird on it, and takes it from you without a word.', 'yellow')
            realm.mark(p, 'royal_city:post')
            story:start(p, 'tansy')
            return
        end
    end
end)

return M
