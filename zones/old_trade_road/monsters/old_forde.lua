-- Old Forde: a scruffy old warlock at the hidden warmage camp's edge (design/warmage_camp.md,
-- "Old Forde"). Friendly: Lawful Good and not a Guard, as the camp's other NPCs are, so he
-- never starts a fight and attacking him costs evil points.
--
-- For now he gives the quest tracker's test quests (forde_test_quest.lua): TEST (or QUEST)
-- takes the first, DOGS hands it in; GOBLIN then takes the follow-up and hands it in. His shop and the silver athame wait on his own pack (the
-- design's section 5, engine work E1 to E3).

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local monsters = sm.require('packs.commons.commons').at_least(2).monsters

return monsters.build_monster {
    pack = 'old_trade_road',
    id = 'old_forde', name = 'Old Forde',
    desc = [[A scruffy old warlock in a threadbare robe, its hem singed in a dozen places. His
        beard is stained with pipe smoke, and his eyes are still sharp.]],
    gender = 'he', alignment = 'lawful good',
    -- the camp's level 10 fight, between the priest and Janus
    level = 10, exp = 500, maxhp = 150, hpregen = 8, energy = 1000,
    ac = 30, dr = 4, magicres = 120, bsdefense = 40,
    -- an old man's retirement fund; the silver athame joins it with his own pack
    cash = { silver = 8, gold = 4 },
    -- an NPC of genindex 0: no stock room's band reaches him; the camp spawns him
    montype = 'NPC', genindex = 0, followpct = 0,
    attacks = {
        { name = 'staff', verb = 'cracks', miss_verb = 'swings his staff at',
          pct = 100, accuracy = 70, min = 6, max = 20, energy = 1000 },
    },
    -- no name list, so the game gives the direction first, then his name
    arrive = 'From %s, %s hobbles in and settles onto an upturned crate.',
    death = 'Old Forde topples off his crate, and the wards around the camp flicker.',
    greeting = 'Old Forde squints up at you from an upturned crate. "Felt my wards on the way in, '
        .. 'did you? Put \'em up myself. Best ENCHANTER around, I am, whatever they tell you. '
        .. 'Got a TEST for you, too, if you\'ve a minute."',
    answers = {
        { 'ENCHANTER', '"Helped my old master invent most of the weapon enchantment SPELLS the '
            .. 'battle mage corps uses," Forde says, puffing up a little. "Not that anyone '
            .. 'remembers."' },
        { 'SPELLS', 'Forde rubs a thumb against two fingers. "Might be willing to part with a few '
            .. 'of \'em, if you\'re willing to help fund an old man\'s retirement."' },
        -- the test quest: the clauses say the lines, by the player's progress
        { 'TEST', 'Old Forde leans forward on his crate.', clause = 'old_trade_road_forde_test' },
        { 'QUEST', 'Old Forde leans forward on his crate.', clause = 'old_trade_road_forde_test' },
        { 'DOGS', 'Old Forde looks you up and down.', clause = 'old_trade_road_forde_dogs' },
        -- the follow-up, once the test quest is done
        { 'GOBLIN', 'Old Forde scratches his beard.', clause = 'old_trade_road_forde_goblin' },
    },
}
