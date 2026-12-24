-- The bell tower over the great temple (design/sub_zones.md, section 6), where the bells can be rung down (events/bells.lua).

local sm = sm or require('tools.mock_sm.mock_sm')
local c = sm.require('packs.royal_city.city')
sm.require('packs.royal_city.monsters.temple')
local N = c.named

c.zone:area{
    id = 'bell_tower', at = { 61, 36 }, z = 1,
    rows = {
        'R-B',
        '|  ',
        'C  ',
    },
    legend = {
        R = N('ringing_loft', 'The Ringing Loft', [[The six ropes pass through the floor here on their way up. Boards on the wall give the names of ringers, back to the first. A big book lies open on a stand, with a leather
              strap, and a stub of pencil on a string.]], { commands = c.reads('book', {
                  'The ringing book. The last page has a single entry, in a hand that gets worse as it goes on:',
                  '"Eve of the march. HOME, called, from dusk, for the Marshal\'s men. The Council bids us stop at dawn. Six ringers, all night. We have not RUNG DOWN. I say here,',
                  'because it ought to be written, that it is not right to leave them called. The dead hear it as well as the quick. If any ringer comes after:',
                  'one long pull on the tenor, for each road. Then stand. That\'s DOWN."',
                  'Somebody has added, in pencil: "How many roads are there?"' }) }),
        B = N('belfry', 'The Belfry', [[The bells hang in a frame of oak, six of them, green and huge. Their names are on them. The tenor is called Homecoming. She's the biggest, and she's swaying a very little, and the wind's in the other
              quarter.]]),
        C = N('gargoyle_ledge', 'The Leads', [[You're out on the roof of the temple, among the pinnacles. All along the gutter are blocks where the gargoyles sat. Most of them are bare. There's a good deal of the city below, and it's all looking
              away.]], { spawn = c.lair(4503, 4503, 3) }),
    },
    links = c.links('bell_tower'),
}
