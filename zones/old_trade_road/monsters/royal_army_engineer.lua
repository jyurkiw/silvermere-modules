-- Royal Army Engineer: studying the Western Bridge's repairs, with the squad of soldiers and
-- archers guarding it. A stock Guard, Lawful Good, like them: it leaves anyone who isn't an
-- outlaw alone, and fights back when attacked. It's no soldier: an orc rogue's numbers, and
-- a dagger. The bridge always keeps one (the lair's `always`).

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local monsters = sm.require('packs.commons.commons').at_least(1).monsters

return monsters.build_monster {
    pack = 'old_trade_road',
    id = 'royal_army_engineer', name = 'royal army engineer',
    desc = [[A royal army engineer in a stained work apron, a ledger of measurements tucked
        under one arm and a dagger at the belt.]],
    gender = 'he', alignment = 'lawful good',
    level = 1, exp = 22, maxhp = 30, hpregen = 1, energy = 1000,
    ac = 10, dr = 1, magicres = 40, bsdefense = 0,
    -- a Guard of genindex 0: no stock Guard room's band reaches it
    montype = 'Guard', genindex = 0, followpct = 0,
    attacks = {
        { name = 'stab', verb = 'stabs', miss_verb = 'jabs a dagger at',
          pct = 50, accuracy = 20, min = 2, max = 11, energy = 1000 },
        { name = 'mallet', verb = 'clouts', miss_verb = 'swings a mallet at',
          pct = 50, accuracy = 20, min = 2, max = 11, energy = 1000 },
    },
    arrive = '%s hurries in from %s, ledger in hand.',
    death = 'The royal army engineer slumps against the railing, his ledger spilling into the river.',
    names = { before = { 'harried', 'squinting', 'tired' }, keep = true },
    greeting = 'The engineer looks up from his ledger. "Rotten through, half these planks. Mind your step."',
    answers = {
        { 'BRIDGE', 'The engineer sighs. "Three weeks to shore it up, if the timber comes. Six if it doesn\'t."' },
        { 'REPAIRS', 'The engineer taps his ledger. "Pilings first, then the deck. Nobody crosses with a cart till then."' },
        -- Old Forde's quest: bridge_fight.lua and forde_quest.lua
        { 'DANGER', 'The engineer glances up the road to the north.', clause = 'old_trade_road_engineer_danger' },
        { 'COMMAND', 'The engineer wipes his hands on his apron.', clause = 'old_trade_road_engineer_command' },
    },
}
