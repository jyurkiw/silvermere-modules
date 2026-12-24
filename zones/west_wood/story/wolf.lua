-- Maud Verrill's quests (design/quests.md): the Grey Dam, which is the main story's, the deer pale, and those who went down with the road.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local book = sm.require('packs.west_wood.story.book')
local wolves = sm.require('packs.west_wood.monsters.wolves')
local roots = sm.require('packs.west_wood.monsters.roots')
local things = sm.require('packs.west_wood.items.things')
local gear = sm.require('packs.west_wood.items.gear')
local zone = sm.require('packs.west_wood.zone')
sm.require('packs.west_wood.areas.wolf')
sm.require('packs.west_wood.areas.roots')
sm.require('packs.west_wood.story.camp')
local story = book.story

local SERIES = 'The Shut Wood'

story:quest{
    key = 'wolves', name = 'The Grey Dam', short = 'The Grey Dam', series = SERIES, step = 4, level = 17, after = { 'rooker' },
    description = 'The Grey Dam leads the wolves of the heath. Maud Verrill wants her dead, and what she wears at her neck.',
    ask = {
        'Maud turns to the front of the ledger. "Here. The Grey DAM. She was full grown when I was given this coat. I\'ve let her alone for fifty',
        'years, because she kept the others to the heath. She doesn\'t now. She\'s been driven. They all are, it\'s closing on them too. She\'s in',
        'the crags, northwest, over the heath, under the hill." She shuts the book. "There\'s something she wears round her neck. I\'ve seen it',
        'through a glass. I\'d like to know that I\'m wrong about it. She won\'t be alone, and she\'ll not go down while she\'s young to feed."' },
    waiting = '"Over the heath and up the crags," says Maud. "See to the whelps before the dam. I don\'t like it either."',
    objectives = { { id = 'dam', kind = 'kill', count = 1, monsters = { wolves.GREY_DAM }, text = 'The Grey Dam dead' } },
    bring = { { item = things.DAM_COLLAR, text = 'what she wore' } },
    done = {
        'Maud holds the mitten flat in her hand. "The winter before, there was a cottar\'s child lost on the heath," she says. "Three weeks we looked.',
        'And this has been let out, look, and mended. Twice. For a bigger hand." She writes it in the ledger, and it takes her two tries.',
        '"Kept the others off, all these years. And nobody ever thought to ask why she would."',
        'When she looks up she\'s the verderer again. "SOUTH of the fingerpost," she says, "there\'s a weaver called TIB REEL. She went to',
        'Hollinby every Tuesday. If anybody\'s got a way in, it\'s her."' },
    pay = { exp = 55000, gold = 120 },
}

story:quest{
    key = 'pale', name = 'The Deer Pale', short = 'The pale', level = 17,
    description = 'Maud Verrill has pegs cut, and three gaps in the king\'s deer fence that she can\'t get to.',
    not_yet = '"Bring me what\'s mine, and then we\'ll see," says Maud. "There\'s a clean patch on my wall the size of a map."',
    after = { 'rooker' },
    ask = {
        '"There are three breaks in the PALE that I can\'t mend by myself," says Maud, "for they don\'t let me kneel down. I\'ve cut the pegs. One\'s at',
        'the head of Ladies\' Ride, one\'s west of that, and one\'s where the fence ends, by a hedge that I never planted. MEND the PALE for me, and',
        'knock on the post when you\'re done, for luck. It won\'t keep anything out. It\'ll tell them that there\'s somebody here."' },
    waiting = '"Three breaks," says Maud. "Along the pale, going west. You\'ll have to clear them before you can kneel."',
    deeds = { { id = 'pale_break_1', text = 'The break by Ladies\' Ride mended' }, { id = 'pale_break_2', text = 'The second break mended' },
        { id = 'pale_break_3', text = 'The pale\'s end mended' } },
    done = {
        '"I heard you knock," says Maud. She goes to the door, and stands looking at the end of the fence, quite straight.',
        '"There," she says. "That\'s the king\'s pale. Anybody could see that." She gives you a pair of boots that somebody else has grown out of.' },
    pay = { exp = 25000, gold = 60, items = { gear.VERDERERS_BOOTS } },
}

book.act{ words = { { 'mend', 3 }, { 'repair', 3 } }, things = { pale = true, fence = true, gap = true, ['break'] = true },
    rooms = { 'pale_break_1', 'pale_break_2', 'pale_break_3' }, run = function(p, _, room)
        if story:state(p, 'pale') ~= 'active' then p:tell('You\'d want pegs.') return end
        if story:did(p, 'pale', room) then p:tell('It\'s mended. You give it a push, and it pushes back.') return end
        if #sm.room.monsters(p.map, p.room) > 0 then p:tell('You\'d have to kneel down, and there\'s something here that would like that.') return end
        p:tell('You stand the pales up in the old holes, drive the pegs, and knock on the post. A long way off, something stops howling to listen.')
        p:say_room(p.name .. ' stands the fence up again, and knocks on the post.')
        story:deed(p, 'pale', room)
    end }

-- ---------------------------------------------------------------- those who went down with the road

story:quest{
    key = 'tokens', name = 'Who Went Down', short = 'Who went down', level = 19, after = { 'roots' },
    description = 'The west road went down with people on it. Maud wants their tokens, and to know what became of the king\'s courier.',
    ask = {
        'Maud opens the thin book. "This is the road book. Who came in by the gate, and who went out. On the last night there were eleven wagons',
        'that never went out, and a platoon under a corporal, sent back for boots. And the king\'s courier. He\'d been up to the druids that',
        'day, and he was coming HOME." She waits a moment. "You\'ve been under there. Bring me what the soldiers have round their necks. And',
        'that boy had a BAG. He came in here to get warm, and he wouldn\'t put it down. Look past where the water goes."' },
    waiting = '"The soldiers\' tokens," says Maud, "and the courier\'s bag. Look where the water goes, and then past that. One of them will have picked it up."',
    bring = { { item = things.ARMY_TOKEN, count = 6, text = 'soldiers\' tokens' }, { item = things.DISPATCH_BAG, text = 'the courier\'s bag' } },
    done = {
        'Maud writes the names in, one under another. Then she cuts the oilskin, and it\'s one line, in a small firm hand. She reads it out.',
        '"To Aldric. It\'s begun. You haven\'t told me what the WORD is, and I can\'t stop without it. Send this boy back. A.A."',
        'She reads it again, to herself. "So he never got it," she says. "And she\'s been waiting for the answer. All this time I thought that',
        'they\'d done it to us, and it was just that a boy was drowned."' },
    pay = { exp = 40000, gold = 150 },
    on_finish = function(p) sm.saved(p).question = true end,
}

-- the courier's bag: with one of the drowned drovers of the sump, for somebody who's looking for it
local SUMP = { 'the_dry_end' }
for x = 0, 4 do SUMP[#SUMP + 1] = ('sump_%d_0'):format(x); SUMP[#SUMP + 1] = ('sump_%d_1'):format(x) end
local in_sump
sm.on('monster_loot', function(m, killer)
    if m.number ~= roots.DROVER or m.map ~= zone.map or not killer then return end
    if not in_sump then
        in_sump = {}
        for _, id in ipairs(SUMP) do if zone.where[id] then in_sump[zone:room(id)] = true end end
    end
    if not in_sump[m.room] then return end
    for _, p in ipairs(killer:group()) do
        if p.map == m.map and p.room == m.room and story:state(p, 'tokens') == 'active' then
            local has = false
            for _, i in ipairs(p:carries()) do has = has or i == things.DISPATCH_BAG end
            if not has and math.random(100) <= 40 then
                p:give(things.DISPATCH_BAG)
                p:tell('He\'s been holding something against his chest, out of the wet. You take a courier\'s bag out of his arms.')
                return
            end
        end
    end
end)

story:giver{ clause = 'west_wood_maud', quests = { 'wolves', 'pale', 'tokens' }, idle = book.news{
    { 'winter_march:answer', '"Four thousand and one, then, in the road book," says Maud. "Gone out by the north. I\'ll put it in ink."' },
    { 'west_wood:alder', '"It\'s stopped at the ditch," says Maud. "Where I\'d have told it to stop, if it had asked." She pours you the first cup.' },
    { '"I\'ve my rounds," says Maud. "If it\'s the WOLVES or the PALE, I\'ll tell you when I\'ve something. Did you shut the gate?"' },
} }
-- the map is Hob's errand, and hers to be glad of
story:giver{ clause = 'west_wood_maud_map', ends = { 'rooker' }, idle = function(p)
    if story:state(p, 'rooker') == 'complete' then return '"It\'s on the wall," says Maud. "I look at it instead of the window."' end
    return '"It hung there," says Maud, looking at the pale patch. "One of Rooker\'s boys had it while I was out with the hounds. When I had hounds."'
end }

return true
