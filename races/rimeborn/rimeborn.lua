-- The Rimeborn: a people of the far north, descended from Humans and Dwarves
-- (design/rimeborn.md). The race and its help page are data, in races/ and help/. Here is what
-- makes it count as a Dwarf where the game's own text scripts ask for a race.

local commons = sm.require('packs.commons.commons')

-- a Rimeborn Mystic may learn the fighting forms, as a Dwarf may
commons.races.counts_as(sm.id.race('rimeborn'), sm.stock.race('dwarf'))
