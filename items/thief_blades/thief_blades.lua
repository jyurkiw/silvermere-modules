-- Knives, daggers and stilettos only a Thief can use. They're as poor in a plain fight as the
-- stock ones, but a backstab counts them as weapons of four times their damage, and their
-- points find the gaps in armour: every blow ignores some of the target's damage resistance.
--
-- The plain ones are in the General Store. The fine, fine silvery and glowing ones come out of
-- the kobold king's wooden box and the alder chest.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')

local M = {}

M.THIEF = 8
M.GENERAL_STORE = 3

-- a backstab reckons with this many times the blade's own damage
M.TIMES = 4
-- the engine already doubles a weapon's damage in a backstab and adds BackstabMin and
-- BackstabMax to it, before the level's percent: 2 x damage + 6 x damage = 2 x (4 x damage)
local EXTRA = 2 * (M.TIMES - 1)

-- each blade: the stock one it's like, its damage and speed, and the DR it ignores
M.BLADES = {
  { kind = 'knife', like = 69, mindmg = 2, maxdmg = 5, speed = 1000, accuracy = 0, weight = 40,
    pierce = 1, about = 'broad, curved knife' },
  { kind = 'dagger', like = 68, mindmg = 1, maxdmg = 5, speed = 900, accuracy = 0, weight = 35,
    pierce = 2, about = 'narrow, double-edged dagger' },
  { kind = 'stiletto', like = 70, mindmg = 1, maxdmg = 4, speed = 800, accuracy = 3, weight = 8,
    pierce = 4, about = 'needle-thin stiletto' },
}

-- each make: what it adds to the blade, as the stock broadsword's makes do
M.MAKES = {
  { id = 'black', name = 'black', min = 0, max = 0, cost = 15,
    about = 'Its blade has been blackened with soot and oil, so that no light gives it away.' },
  { id = 'fine', name = 'fine', min = 0, max = 1, cost = 250, quality = 1,
    about = 'It is made of high steel, and balanced to be driven in with one quiet thrust.' },
  { id = 'fine_silvery', name = 'fine silvery', min = 0, max = 3, faster = 50, accuracy = 5,
    stab = 5, cost = 500, quality = 2, magical = true,
    about = 'The silvery metal is strong and very light, and it makes no sound at all when drawn.' },
  { id = 'glowing', name = 'glowing', min = 1, max = 2, accuracy = 3, cost = 400, quality = 2,
    magical = true,
    about = 'A soft glow runs along the blade, and goes out the moment it is raised to strike.' },
}

-- a description's lines of up to 70 characters, broken at the spaces
local function lines(text)
  local out, line = {}, ''
  for word in text:gmatch('%S+') do
    if #line > 0 and #line + 1 + #word > 70 then
      out[#out + 1] = line
      line = word
    else
      line = #line > 0 and (line .. ' ' .. word) or word
    end
  end
  out[#out + 1] = line
  return out
end

-- item number -> the DR its blows ignore
M.pierce = {}

for _, make in ipairs(M.MAKES) do
  for _, b in ipairs(M.BLADES) do
    local id = make.id .. '_' .. b.kind
    local mindmg, maxdmg = b.mindmg + make.min, b.maxdmg + make.max
    -- the stock blades' own backstab accuracy is 10
    local abilities = {
      { name = 'BackstabAv', value = 10 + (make.stab or 0) },
      { name = 'BackstabMin', value = EXTRA * mindmg },
      { name = 'BackstabMax', value = EXTRA * maxdmg },
    }
    if make.quality then abilities[#abilities + 1] = { name = 'Quality', value = make.quality } end
    if make.magical then
      abilities[#abilities + 1] = { name = 'Magical', value = 1 }
      abilities[#abilities + 1] = { name = 'MinLevel', value = 10 }
    end
    sm.define.item{
      id = id, like = b.like, name = make.name .. ' ' .. b.kind,
      desc = lines('This is a ' .. b.about .. ', of a kind that only a thief is taught to use. '
        .. make.about .. ' It would be a poor choice for a fair fight.'),
      weapon_type = 'OneHandSharp', mindmg = mindmg, maxdmg = maxdmg,
      speed = b.speed - (make.faster or 0), accuracy = b.accuracy + (make.accuracy or 0),
      weight = b.weight, cost = make.cost, currency = 'Gold', classes = { M.THIEF },
      abilities = abilities,
    }
    M.pierce[sm.id.item(id)] = b.pierce
  end
end

-- `dr` is in tenths of a point here
sm.on('fighter', function(attacker, _, _, d, _)
  local n = attacker.weapon and M.pierce[attacker.weapon]
  if n and d.dr > 0 then d.dr = math.max(0, d.dr - 10 * n) end
end)

-- ---------------------------------------------------------------- where they come from

local plain = {}
for _, b in ipairs(M.BLADES) do
  plain[#plain + 1] = { item = sm.id.item('black_' .. b.kind), stock = 10, restock = 240 }
end
sm.define.shop{ change = M.GENERAL_STORE, items = plain }

-- which blade, when a box holds one: a fine one half of the time, then glowing, then silvery
local rows, top = {}, 0
for _, make in ipairs({ { 'fine', 17 }, { 'glowing', 10 }, { 'fine_silvery', 7 } }) do
  for _, b in ipairs(M.BLADES) do
    top = math.min(100, top + make[2])
    rows[#rows + 1] = ('%d:message 1434:giveitem %d'):format(top, sm.id.item(make[1] .. '_' .. b.kind))
  end
end
sm.define.text{ id = 'blades', text = table.concat(rows, '\n') .. '\n' }

-- The boxes' stock lists of gear (874 and 2922) are other chests' too, so they stay as they
-- are. These two boxes ask first whether a piece of gear is a thief's blade, and go to the
-- stock list if it isn't.
M.BOX_CHANCE, M.CHEST_CHANCE = 12, 10
local function gear(id, chance, stock)
  sm.define.text{ id = id, text = ('%d:random %d\n100:random %d\n')
    :format(chance, sm.id.text('blades'), stock) }
  return sm.id.text(id)
end

-- the wooden box: two stones and a piece of gear
sm.define.text{ replace = 868, text = ('message 1421:message 1422:random 871:random 871:random %d\n')
  :format(gear('box_gear', M.BOX_CHANCE, 874)) }

-- the alder chest: 3 to 5 pieces, or 5 and two gems
local g = 'random ' .. gear('chest_gear', M.CHEST_CHANCE, 2922)
sm.define.text{ replace = 2921, text = table.concat({
  '25:' .. table.concat({ g, g, g }, ':'),
  '50:' .. table.concat({ g, g, g, g }, ':'),
  '75:' .. table.concat({ g, g, g, g, g }, ':'),
  '100:' .. table.concat({ g, g, g, 'random 895', 'random 895', g, g }, ':'),
}, '\n') .. '\n' }

return M
