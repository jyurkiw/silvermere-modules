-- Captain Janus: commands the hidden warmage camp (design/warmage_camp.md), in its command
-- tent. Friendly: Lawful Good and not a Guard, so he never starts a fight, and attacking him
-- costs evil points. Well above the road (level 10), so a low-level evil character can't farm
-- him. He answers ENEMIES, HORSE and DANGER, and pays a bounty on black horse emblems
-- (janus_emblems.lua): EMBLEMS takes it, TURN IN EMBLEMS in his tent hands them in. He wants
-- the orc war-shaman's head too (janus_head.lua): SHAMAN, then TURN IN HEAD.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local monsters = sm.require('packs.commons.commons').at_least(1).monsters

return monsters.build_monster {
    pack = 'old_trade_road',
    id = 'captain_janus', name = 'Captain Janus',
    desc = [[A lean, grey-eyed officer in a battered royal army breastplate, a longsword at his
        hip and ink on his fingers.]],
    gender = 'he', alignment = 'lawful good',
    -- a fight for a level 10 player, like the stock guard captain's, and as much experience
    level = 10, exp = 700, maxhp = 180, hpregen = 8, energy = 1000,
    ac = 40, dr = 6, magicres = 80, bsdefense = 50,
    -- a field officer's purse, and a small chance at the stock fine broadsword (#295), as the
    -- guard captain has
    cash = { silver = 10, gold = 5 },
    items = { { item = 295, pct = 1 } },
    -- an NPC of genindex 0: no stock room's band reaches him; the command tent spawns him
    montype = 'NPC', genindex = 0, followpct = 0,
    attacks = {
        { name = 'slash', verb = 'slashes', miss_verb = 'slashes at',
          pct = 100, accuracy = 80, min = 8, max = 24, energy = 750 },
    },
    -- no name list, so the game gives the direction first, then his name
    arrive = 'From %s, %s strides in, a sheaf of dispatches under his arm.',
    death = 'Captain Janus falls across the map, his last order unspoken.',
    greeting = 'Captain Janus looks up from the map and nods curtly. "Citizen. If you found us, '
        .. 'the wards need work. Ask what you came to ask. ENEMIES, if you\'ve any sense."',
    answers = {
        { 'ENEMIES', '"Orcs and goblins. Several tribes, united. They\'ve taken up arms against '
            .. 'the capital and its outlying cities, under a banner with a black HORSE."' },
        { 'HORSE', '"We don\'t know what the black horse signifies," Janus says flatly. "We do '
            .. 'know we\'ve met far greater DANGER out here than we were sent to expect. Every one of them '
            .. 'wears the horse on an EMBLEM."' },
        { 'DANGER', 'Janus\'s jaw tightens. "An orc leader. Rides a manticore. And his SHAMAN." He shakes his '
            .. 'head. "Don\'t ask me how. Manticores eat anyone brave enough to try to ride them."' },
        { 'SHAMAN', 'Janus puts a finger on the map, up the road.',
          clause = 'old_trade_road_janus_head' },
        { 'BANNER', '"It stands at the top of the old goatpath, and the one who carries it stands beside it. Bring me '
            .. 'that, and the raids stop for a while. I\'d not forget it. TURN IN BANNER here, if you ever can."' },
        { 'HORNS', '"One horn, they\'re boasting. Three, they\'re coming. Get off the road."' },
        { 'HORN', '"One horn, they\'re boasting. Three, they\'re coming. Get off the road."' },
        -- the emblem bounty (janus_emblems.lua): the clause says the lines
        { 'EMBLEMS', 'Janus taps a pile of iron discs on the corner of the map.',
          clause = 'old_trade_road_janus_emblems' },
        { 'EMBLEM', 'Janus taps a pile of iron discs on the corner of the map.',
          clause = 'old_trade_road_janus_emblems' },
    },
}
