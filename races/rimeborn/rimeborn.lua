-- The Rimeborn: a people of the far north, descended from Humans and Dwarves
-- (design/rimeborn.md). The race itself is data, in races/rimeborn.json. Here are its help page,
-- and what makes it count as a Dwarf where the game's own text scripts ask for a race.

local H = sm.require('packs.help_format.help_format')
local commons = sm.require('packs.commons.commons')

-- a Rimeborn Mystic may learn the fighting forms, as a Dwarf may
commons.races.counts_as(sm.id.race('rimeborn'), sm.stock.race('dwarf'))

-- the numbers are races/rimeborn.json's, which Lua can't read: the tests hold the two together
local NAME, LABEL, VALUE = 'RIMEBORN', 'EXP: ', '+20%'
sm.define.help{
  words = 'Rimeborn',
  text = H.box{
    { {
      { H.TITLE, NAME },
      { H.BOLD, string.rep(' ', H.TEXT - #NAME - #LABEL - #VALUE) .. LABEL },
      { H.PLAIN, VALUE },
    } },
    H.paragraphs{
      'Long ago, Human sealers and Dwarven miners wintered together on the northern ice, '
        .. 'because neither could live through it alone. Their descendants are the Rimeborn, '
        .. 'a people of their own for more generations than they can count.',
      'They stand between their two parents in height and are broader than either. Families '
        .. 'share great holds cut half into rock and half into ice. The door of a hold is '
        .. 'never barred in winter, and they think poorly of southerners who bar theirs.',
      'Rimeborn are as strong as Humans and as hardy as Dwarves, and carry heavy packs '
        .. 'without complaint. Cold hardly troubles them, but fire does. They have neither '
        .. 'the Dwarves\' sight in the dark nor their resistance to magic. They make good '
        .. 'Warriors, Clerics and Priests.',
    },
    H.pairs{
      { 'Strength', '40-100' }, { 'Agility', '30-90' }, { 'Health', '50-120' },
      { 'Intellect', '30-90' }, { 'Willpower', '50-120' }, { 'Charm', '40-100' },
    },
    H.pairs{ { 'Abilities', 'Encumbrance+10%, ColdRes+10, FireRes-10.' } },
  },
}
