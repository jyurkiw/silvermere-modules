-- The Sohei's weapons and the two shops that sell them (design/sohei.md, "The Jade Ring
-- Armoury" and "The Traveling Wagon"). Every weapon is two-handed blunt, with no class list
-- and no backstab, a copy of the stock quarterstaff.
--
--   * the Jade Ring Armoury: a new room up from Colin's Maces (1/354), 100% markup, five
--     weapons just above Colin's own two-handers
--   * the Traveling Wagon: a new room north of the Darkwood clearing (1/2326), on the way
--     to the Blue Tower, at the Tower's 275%: eight weapons from level 10 to 30

local M = {}

M.QUARTERSTAFF = 100   -- item: the stock quarterstaff every weapon here copies
M.COLINS_SHOP = 18     -- shop: Blunt Weapons (Colin's Maces), 100% markup
M.JORAH_2H = 168       -- shop: Jorah's 2H, the Blue Tower's, 275% markup
M.COLINS = { map = 1, room = 354 }     -- Colin's Maces
M.CLEARING = { map = 1, room = 2326 }  -- Darkwood Forest, Small Clearing

-- a description as item lines: at most 60 characters, at most 6 lines
local function lines(text)
  local out, line = {}, ''
  for word in text:gmatch('%S+') do
    if line == '' then
      line = word
    elseif #line + 1 + #word <= 60 then
      line = line .. ' ' .. word
    else
      out[#out + 1] = line
      line = word
    end
  end
  if line ~= '' then out[#out + 1] = line end
  if #out > 6 then error('sohei: a weapon description is more than 6 lines', 2) end
  return out
end

local function weapon(w)
  local abilities = {}
  if w.level then abilities[#abilities + 1] = { name = 'MinLevel', value = w.level } end
  if w.magical then abilities[#abilities + 1] = { name = 'Magical', value = w.magical } end
  if w.quality then abilities[#abilities + 1] = { name = 'Quality', value = w.quality } end
  if w.hits_magical then
    abilities[#abilities + 1] = { name = 'HitMagical', value = w.hits_magical }
  end
  sm.define.item{
    id = w.id, like = M.QUARTERSTAFF, name = w.name, desc = lines(w.desc),
    weapon_type = 'TwoHandBlunt', mindmg = w.dmg[1], maxdmg = w.dmg[2], speed = w.speed,
    strreq = w.str, accuracy = w.acc, weight = w.wt, cost = w.gold, currency = 'Gold',
    abilities = abilities,
  }
  return sm.id.item(w.id)
end

-- the Jade Ring Armoury's five
M.JADE = {
  { id = 'wolf_teeth_club', name = 'wolf-teeth club', dmg = { 6, 21 }, speed = 2100,
    str = 70, acc = -1, wt = 220, gold = 15,
    desc = 'A long, heavy club whose head swells into a thick barrel of hardwood, studded '
      .. 'all over with iron spikes like a wolf\'s teeth. Its old name, langyabang, is '
      .. 'burned into the haft.' },
  { id = 'metal_staff', name = 'metal staff', dmg = { 8, 26 }, speed = 2600, str = 85,
    acc = -3, wt = 280, gold = 25,
    desc = 'A long, six-sided staff of solid iron, thickening toward the striking end and '
      .. 'set with rows of rounded iron studs. It is heavy enough to break a shield, or the '
      .. 'arm beneath it. The merchant calls it a tiebang, an iron rod.' },
  { id = 'three_piece_staff', name = 'three-piece staff', dmg = { 3, 14 }, speed = 1350,
    str = 40, acc = 2, wt = 120, gold = 20,
    desc = 'Three short rods of hard red wood joined end to end by iron rings and links of '
      .. 'chain. In skilled hands the sanjiegun whirls, folds and strikes from angles no '
      .. 'simple staff can reach.' },
  { id = 'meteor_hammer', name = 'meteor hammer', dmg = { 5, 18 }, speed = 1800, str = 55,
    acc = 3, wt = 120, gold = 30,
    desc = 'A pair of iron weights, each the size of a fist, joined by a long braided cord. '
      .. 'Swung in wide circles, they strike with the force of a falling star, which is '
      .. 'what its old name, liuxing chui, means.' },
  { id = 'three_ringed_staff', name = 'three-ringed staff', dmg = { 4, 15 }, speed = 1500,
    str = 45, acc = 3, wt = 130, gold = 40,
    desc = 'A tall monk\'s staff of black wood, its head a loop of bronze from which three '
      .. 'iron rings hang, chiming softly with each step. The xizhang was meant to warn '
      .. 'small creatures of a monk\'s coming; its weight serves for larger ones.' },
}

-- the Traveling Wagon's eight. Weights aren't in the design: each takes its Jade Ring
-- cousin's, or the quarterstaff's line's
M.WAGON = {
  { id = 'four_ringed_staff', name = 'four-ringed staff', level = 10, dmg = { 5, 18 },
    speed = 1550, str = 50, acc = 4, quality = 1, wt = 130, gold = 600,
    desc = 'A staff of polished ironwood topped with a bronze loop that holds four iron '
      .. 'rings. They ring like temple bells when it strikes.' },
  { id = 'iron_fanged_club', name = 'iron-fanged wolf-teeth club', level = 12,
    dmg = { 8, 26 }, speed = 2200, str = 75, acc = 0, quality = 1, wt = 220, gold = 800,
    desc = 'A wolf-teeth club of seasoned ironwood, its spikes forged long and hooked like '
      .. 'fangs. Old blood has darkened the grain between them.' },
  { id = 'six_ringed_staff', name = 'six-ringed staff', level = 15, dmg = { 7, 22 },
    speed = 1700, str = 55, acc = 5, magical = 1, quality = 2, wt = 130, gold = 1500,
    desc = 'A tall staff shod in bronze at both ends, its head a double loop strung with '
      .. 'six rings that hum faintly with a power of their own.' },
  { id = 'dragon_knot_staff', name = 'dragon-knot three-piece staff', level = 15,
    dmg = { 6, 21 }, speed = 1600, str = 50, acc = 5, magical = 1, quality = 2, wt = 120,
    gold = 1600,
    desc = 'Three rods of black lacquered wood, each carved with a coiling dragon, joined '
      .. 'by links of bright steel. The dragons seem to chase one another when it spins.' },
  { id = 'black_iron_war_staff', name = 'black iron war-staff', level = 18,
    dmg = { 12, 36 }, speed = 2800, str = 90, acc = -2, magical = 1, quality = 2, wt = 280,
    gold = 1800,
    desc = 'A massive six-sided tiebang of black iron, every face set with pyramid studs. '
      .. 'Faint characters are etched along its length, too worn to read.' },
  { id = 'nine_ringed_staff', name = 'nine-ringed staff', level = 20, dmg = { 9, 28 },
    speed = 2000, str = 60, acc = 6, magical = 2, quality = 3, hits_magical = 2, wt = 130,
    gold = 4000,
    desc = 'A staff of pale metal-bound wood whose crown is a lotus of bronze holding nine '
      .. 'rings. Their chime lingers long after the blow has landed.' },
  { id = 'star_metal_hammer', name = 'star-metal meteor hammer', level = 25,
    dmg = { 10, 29 }, speed = 2200, str = 60, acc = 6, magical = 3, quality = 3, wt = 120,
    gold = 5000,
    desc = 'Two weights of dark, faintly glittering metal, said to be forged from a fallen '
      .. 'star, joined by a cord of braided silver wire.' },
  { id = 'twelve_ringed_staff', name = 'twelve-ringed staff', level = 30, dmg = { 11, 34 },
    speed = 2400, str = 65, acc = 8, magical = 3, quality = 4, hits_magical = 3, wt = 130,
    gold = 7500,
    desc = 'An abbot\'s staff, tall as a man and banded in gold, its head a great ring of '
      .. 'bronze from which twelve smaller rings hang. When it moves, the air itself seems '
      .. 'to ring.' },
}

local jade, wagon = {}, {}
for _, w in ipairs(M.JADE) do jade[#jade + 1] = weapon(w) end
for _, w in ipairs(M.WAGON) do wagon[#wagon + 1] = weapon(w) end

sm.define.shop{ id = 'jade_ring', like = M.COLINS_SHOP, name = 'The Jade Ring Armoury',
  items = jade }
sm.define.shop{ id = 'wagon', like = M.JORAH_2H, name = 'The Traveling Wagon', items = wagon }

-- the rooms: descriptions cut to the 7 lines a room shows
sm.define.room{
  id = 'jade_ring', map = M.COLINS.map, name = 'Colin\'s Maces, Upper Floor',
  desc = 'A steep stair opens into a long room under the eaves, lit by red paper lanterns. '
    .. 'Two crimson pillars hold up the roof beam, and between them a bronze incense '
    .. 'burner shaped like a crouching lion sends up a thin grey thread of smoke. Racks of '
    .. 'dark wood hold iron-shod staves, chained rods and studded clubs beneath a silk '
    .. 'banner of flowing black characters. An old merchant in a quilted blue coat works '
    .. 'the beads of a counting frame behind the counter. The stair leads back down.',
  room_type = 'Shop', shopnum = sm.id.shop('jade_ring'),
  exits = { down = M.COLINS },
}
sm.define.room{ change = M.COLINS, exits = { up = 'jade_ring' } }

sm.define.room{
  id = 'wagon', map = M.CLEARING.map, name = 'Darkwood Forest, Traveling Wagon',
  desc = 'A brightly painted wagon stands at the edge of the trees, its tall red wheels '
    .. 'sunk in the soft earth while two shaggy ponies graze nearby. Bells and strings of '
    .. 'brass coins hang from its eaves, and its side is let down on chains to make a '
    .. 'counter. Behind it, racks of staves, hammers and clubs gleam in the dim light, many '
    .. 'hung with rings of iron and bronze. A weathered merchant in a wide straw hat leans '
    .. 'on the counter, smoking a slender pipe. The clearing lies back to the south.',
  room_type = 'Shop', shopnum = sm.id.shop('wagon'),
  exits = { south = M.CLEARING },
}
sm.define.room{ change = M.CLEARING, exits = { north = 'wagon' } }

return M
