-- The ghost of a little girl, Olgam's daughter, where the farm's path comes to the corn maze. She gives
-- the quest for her family's bones (farm/girl.lua; design/ghost_quest.md). Nobody can fight her.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local monsters = sm.require('packs.commons.commons').at_least(2).monsters

return monsters.build_monster {
    pack = 'old_trade_road',
    id = 'ghostly_girl', name = 'ghostly girl',
    desc = [[A girl of eight or nine in a nightgown, with straw in her hair and no shoes. You can see the corn
        through her. She's humming, and she keeps looking back toward the farmhouse.]],
    gender = 'she', alignment = 'lawful good',
    level = 1, exp = 0, maxhp = 1000, hpregen = 1000, energy = 1000,
    ac = 0, dr = 0, magicres = 150, bsdefense = 100,
    -- genindex 0: only farm/girl.lua makes her
    montype = 'NPC', genindex = 0, followpct = 0,
    attacks = {
        { name = 'touch', verb = 'touches', miss_verb = 'reaches for',
          pct = 100, accuracy = 1, min = 0, max = 1, energy = 1000 },
    },
    arrive = 'From %s, %s comes walking, and the grass doesn\'t bend.',
    death = 'The ghostly girl isn\'t there any more.',
    greeting = 'The girl stops humming. "You can see me? The goblins took me out of my bed. They carried me into '
        .. 'the corn, all the way to the middle, and down a hole. I don\'t remember after that." She looks at her '
        .. 'feet. "Now I just walk about. I don\'t mind being dead so much, but I want to be next to my family. '
        .. 'Will you HELP me?"',
    answers = {
        { 'HELP', 'The girl takes hold of your sleeve, or tries to.', clause = 'old_trade_road_girl_help' },
        { 'YES', 'The girl takes hold of your sleeve, or tries to.', clause = 'old_trade_road_girl_help' },
        { 'FAMILY', 'The girl counts on her fingers.', clause = 'old_trade_road_girl_help' },
        { 'BONES', 'The girl holds out her hands.', clause = 'old_trade_road_girl_bones' },
        { 'REMAINS', 'The girl holds out her hands.', clause = 'old_trade_road_girl_bones' },
        { 'GOBLIN', '"They smell," she says. "They sing, too. It\'s not a nice song."' },
        { 'BULL', '"That\'s Papa\'s young bull, in the corn. He isn\'t bad. He\'s drunk, and he\'s got a knife in '
            .. 'his butt." She giggles.' },
        { 'CORN', '"It didn\'t use to be like that. It goes bad from the middle."' },
    },
}
