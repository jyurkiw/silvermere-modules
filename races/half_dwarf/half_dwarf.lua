-- The Half-dwarves: a people of the far north, descended from Humans and Dwarves
-- (design/half_dwarf.md). The race and its help page are data, in races/ and help/. Here is what
-- makes it count as a Dwarf where the game's own text scripts ask for a race.

local commons = sm.require('packs.commons.commons')

-- a Half-dwarf Mystic may learn the fighting forms, as a Dwarf may
commons.races.counts_as(sm.id.race('half_dwarf'), sm.stock.race('dwarf'))
