-- The Armsman's weapons (design/Armsman.md, "New Weapons"). The weapons themselves are data, a
-- JSON file each in items/. Here is what changes the game's own records: the shops that sell
-- them, the stock weapons made for throwing, and the chests the Incineration Gavel is in.
--
-- Every weapon is tagged 'thrown', which the Armsman's THROW looks for.

-- the shops (design/Armsman.md): each sells its weapons as well as its stock
local function sell(shop, ids)
  local items = {}
  for i, id in ipairs(ids) do items[i] = sm.id.item(id) end
  sm.define.shop{ change = shop, items = items }
end
sell(5, { 'throwing_dagger' })                                   -- Helfgrim's Blades
sell(18, { 'throwing_hammer' })                                  -- Colin's Maces
sell(10, { 'throwing_axe' })                                     -- Thuluk's Marvelous Axes
sell(167, { 'glowing_throwing_dagger', 'glowing_throwing_axe', 'mithril_throwing_spike' })
sell(72, { 'glowing_throwing_hammer' })                          -- Jorah's Tower, 1h Blunt
sell(100, { 'dwarven_throwing_axe' })                            -- Axe of Fury
sell(101, { 'mithril_throwing_hammer' })                         -- Drotha's Deadly Weaponry
sell(67, { 'black_steel_chakram' })                              -- the Slum Store
sell(81, { 'black_steel_chakram' })                              -- Rhudaur Missile Weapons

-- stock weapons that are already made for throwing, by name or by their description
for _, n in ipairs({ 926, 1467, 1202, 1203, 1204, 798, 1586, 1190, 1191, 1082, 1252 }) do
  sm.define.item{ change = n, tags = { 'thrown' } }
end

-- the Incineration Gavel in the high-level chests' two top weapon tables, at 1% each. The
-- stock tables stay as they are but for one band: a line that hands off to Lua.
sm.define.text{ replace = 9467, text = table.concat({
  '10:message 1434:giveitem 1436',
  '15:message 1434:giveitem 1448',
  '18:message 1434:giveitem 1475:failitem 1475:giveitem 1448',
  '25:message 1434:giveitem 873',
  '30:message 1434:giveitem 1514',
  '40:message 1434:giveitem 1503',
  '41:message 1434:lua gavel_or_potion',
  '50:message 1429:giveitem 1658',
  '60:message 1429:giveitem 1659',
  '70:message 1429:giveitem 1660',
  '80:message 1429:giveitem 1661',
  '85:message 1429:giveitem 1662',
  '90:message 1429:giveitem 1663',
  '100:message 1429:giveitem 1664',
}, '\n') .. '\n' }
sm.define.text{ replace = 9468, text = table.concat({
  '19:price 0',
  '20:message 1434:lua gavel_or_nothing',
  '30:message 1434:giveitem 1445',
  '40:message 1434:giveitem 1454',
  '50:message 1434:giveitem 1473',
  '55:message 1434:giveitem 1474',
  '60:message 1434:giveitem 1476',
  '65:message 1434:giveitem 1478',
  '70:message 1434:giveitem 1480',
  '80:message 1434:giveitem 1651',
  '90:message 1434:giveitem 1652',
  '100:message 1434:giveitem 1653',
}, '\n') .. '\n' }

-- once both Gavels exist, 9467's band gives the yellow potion it came from and 9468's nothing
sm.clause('gavel_or_potion', function(p)
  if p:give(sm.id.item('incineration_gavel')) == 'none' then
    p:give(1658)
  end
end)
sm.clause('gavel_or_nothing', function(p)
  p:give(sm.id.item('incineration_gavel'))
end)
