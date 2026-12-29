-- The Temple Quarter's quests (design/quests.md): the sexton's seal, her Almoner, and the verger's roof.

local sm = sm or require('tools.mock_sm.mock_sm')
local book = sm.require('packs.royal_city.story.book')
local story, kill, see, item = book.story, book.kill, book.see, book.item
local M = {}      -- by name, what a person's JSON file has them say (answers.lua)

story:quest{
    key = 'seal_tmp', name = 'The Weight of a Coffin', short = 'The weight of a coffin', series = 'The Seals of Highcrown', step = 5, level = 28,
    after = { 'seal_dck' },
    description = 'Sister Ebba buried four thousand of the Marshal\'s men, in a week, and none of the boxes weighed what it should have. She wants the name '
        .. 'plates, and somebody to look underneath.',
    not_yet = '"I asked the Harbour Reeve what a coffin weighs," says Sister Ebba. "She wouldn\'t say. If she\'s ready to, I\'m ready to seal."',
    ask = {
        '"There\'s no plague," says Sister Ebba. "There never was. There\'s a field of turnips with four thousand names on. And whoever was in the ground before that, they had up, and '
            .. 'tipped them down below, and filed the names off, so that they\'d not be missed."',
        '"I want three of those tin plates, off the boxes. The robbers have them. And I want you to go down, to the clerk\'s alcove in the catacombs, and read me what it says in the '
            .. 'register. I can\'t get past them. They used to know me."',
    },
    waiting = '"The field for the plates," says Sister Ebba. "The stair behind the temple for the rest. Take a light."',
    objectives = { kill('robbers', 10, 'Grave robbers stopped', 'royal_city_monsters:grave_robber'), kill('restless', 8, 'Restless dead laid down', 'royal_city_monsters:restless_conscript') },
    places = { see('register', 'plague_pit', 'The clerk\'s register') },
    bring = { item('royal_city_monsters:coffin_plate', 3, 'a coffin plate') },
    done = {
        '"Four thousand of these are turnips," says Sister Ebba. She says it several times. "Somebody knew. Somebody sat down there and wrote it, and he was frightened, and he wrote '
            .. 'it anyway." She wipes her nose on her sleeve, and leaves some earth there.',
        '"Here\'s the Temple\'s seal. The Almoner thinks it\'s lost. Take it to Piers Lorimer at the Archive. The army marched past his window. If anybody put down why, it was the '
            .. 'scholars."',
    },
    pay = { exp = 260000, gold = 110, items = { sm.id.item('seal_temple') } }, mark = 'turnips',
}
M.ebba = story:giver{ quests = { 'seal_tmp' }, idle = '"I\'m putting them back," says Sister Ebba. "One at a time. I\'ve done nine."' }

story:quest{
    key = 'almoner', name = 'A Little Previous', short = 'A little previous', level = 29, after = { 'seal_tmp' },
    description = 'Almoner Crewe draws the pay of four thousand men he says are dead. Sister Ebba wants him stopped.',
    not_yet = '"The plates first," says Sister Ebba. "I\'ll not go for a man in holy orders on a feeling."',
    ask = '"He\'ll be in the chapter house," says Sister Ebba. "He prays for himself, out loud, and it works. I\'ve seen him cut, and close up. You\'ll have to spoil his prayers. '
        .. 'Hit him, while he\'s at it. Hard. As a novice I used to cough."',
    waiting = '"I can hear him counting," says Sister Ebba.',
    objectives = { kill('crewe', 1, 'Almoner Crewe', 'almoner_crewe') },
    done = '"I\'ll dig him a proper one," says Sister Ebba. She paces it out. She makes it quite wide. "I\'ll do it at the right depth, and I\'ll put him in the box. That\'s the '
        .. 'difference between us."',
    pay = { exp = 200000, gold = 200 }, mark = 'almoner',
}
M.ebba_almoner = story:giver{ quests = { 'almoner' }, idle = '"He\'s on the end of the row," says Sister Ebba. "Nobody\'s nicked the plate."' }

story:quest{
    key = 'candle', name = 'Down off the Roof', short = 'Down off the roof', level = 28,
    description = 'The temple\'s gargoyles have come down off the roof, and the verger can\'t light his candles for them.',
    ask = '"They\'ve gone to the bad," whispers Luke Amory. "They looked at it for too long. I can\'t get up a ladder without one looking back. Would you send some of them back to '
        .. 'being stone? And look out on the leads, and tell me how many are left."',
    waiting = '"Up past the bells, for the leads," says the verger. "And mind the cloister."',
    objectives = { kill('gargoyles', 12, 'Gargoyles turned to stone', 'royal_city_monsters:temple_gargoyle') },
    places = { see('leads', 'gargoyle_ledge', 'The leads') },
    done = 'The verger lights a candle, looks up, and waits. Nothing drops on him. "Oh," he says. He goes off down the nave, lighting them, faster and faster.',
    pay = { exp = 120000, gold = 60 },
}
M.luke = story:giver{ quests = { 'candle' }, idle = '"It rained on Friday," says the verger, "and it all went down the walls. I didn\'t like to complain."' }

return M
