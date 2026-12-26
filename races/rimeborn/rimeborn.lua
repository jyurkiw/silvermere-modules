-- The Rimeborn: a people of the far north, descended from Humans and Dwarves
-- (design/rimeborn.md).
--
--   * a Human's strength and charm; a Dwarf's health, willpower, agility and intellect
--   * carries 10% more, half of what a Dwarf's back is good for
--   * cold resistance 10, fire resistance -10
--   * no night vision and no magic resistance: those stayed with the Dwarves
--   * +20% experience
--   * counts as a Dwarf where the game's own text scripts ask for a race

local H = sm.require('packs.help_format.help_format')
local commons = sm.require('packs.commons.commons')

local EXP = 20
local STATS = {
  { 'strength', '40-100' }, { 'agility', '30-90' }, { 'health', '50-120' },
  { 'intellect', '30-90' }, { 'willpower', '50-120' }, { 'charm', '40-100' },
}

local race = {
  id = 'rimeborn', name = 'Rimeborn', exp = EXP,
  abilities = {
    { name = 'Encumbrance', value = 10 },
    { name = 'ColdDefence', value = 10 },
    { name = 'HotDefence', value = -10 },
  },
}
local shown = {}
for _, s in ipairs(STATS) do
  race[s[1]] = s[2]
  shown[#shown + 1] = { s[1]:sub(1, 1):upper() .. s[1]:sub(2), s[2] }
end
sm.define.race(race)

-- a Rimeborn Mystic may learn the fighting forms, as a Dwarf may
commons.races.counts_as(sm.id.race('rimeborn'), sm.stock.race('dwarf'))

local NAME, LABEL, VALUE = 'RIMEBORN', 'EXP: ', '+' .. EXP .. '%'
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
    H.pairs(shown),
    H.pairs{ { 'Abilities', 'Encumbrance+10%, ColdRes+10, FireRes-10.' } },
  },
}
