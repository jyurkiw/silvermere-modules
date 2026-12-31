-- The stock HELP layout, for packs to give their topics the look of the stock ones.
--
--   local H = sm.require('packs.help_format.help_format')
--   sm.define.help{ words = 'Armsmen', text = H.class_help{
--     name = 'Armsmen', exp = 130,
--     text = { 'Armsmen are the front-line fighters of any party ...' },
--     stats = { { 'HP/Level', '6-10' }, { 'Magic', 'None' }, { 'Combat', 'Good' },
--               { 'Weapons', 'Any' }, { 'Armour', 'Any' } },
--     abilities = 'Tactics, Maneuvers. (HELP TACTICS, HELP MANEUVERS)',
--   } }
--
-- A class topic is the stock one's box: 77 columns of blue double lines, the name in bright
-- yellow with the experience at the right, the description, the stats, and the abilities,
-- each section ruled off. Text is wrapped to fit, the stats row included.
--
-- A race's or class's page can also be data, help/<id>.json with a `page`: the server calls
-- M.page with it and the record it's about, and the numbers come from there.
--
-- Nothing obliges a pack to use it: a topic that has to break the layout writes its own
-- text, with M.box, M.wrap and the widths here to stay close to it.

local M = {}

-- the box is WIDTH columns: a border, a space, INNER columns of text, the border
M.WIDTH = 77
M.INNER = 74
-- text keeps the last inner column clear, as the stock topics do
M.TEXT = M.INNER - 1

local ESC = '\27['
M.BORDER = ESC .. '0;34m'   -- blue
M.PLAIN = ESC .. '0m'       -- the stock text colour
M.BOLD = ESC .. '0;1m'      -- values: white
M.TITLE = ESC .. '0;1;33m'  -- the name: bright yellow

-- a topic starts with a cleared screen, as the stock ones do
local CLEAR = ESC .. '0m\r\n' .. ESC .. '40m' .. ESC .. '2J'
local NL = '\r\n'

local function rule(left, right)
  return left .. string.rep('═', M.WIDTH - 2) .. right
end

local function width(s) return utf8.len(s) or #s end

--- `text` broken into lines of at most `max` columns, at spaces; a word longer than a
--- line is cut. Each element of the result is a plain string.
function M.wrap(text, max)
  max = max or M.TEXT
  local lines, line = {}, ''
  for word in text:gmatch('%S+') do
    while width(word) > max do
      if line ~= '' then lines[#lines + 1] = line; line = '' end
      lines[#lines + 1] = word:sub(1, max)
      word = word:sub(max + 1)
    end
    if line == '' then
      line = word
    elseif width(line) + 1 + width(word) <= max then
      line = line .. ' ' .. word
    else
      lines[#lines + 1] = line
      line = word
    end
  end
  if line ~= '' or #lines == 0 then lines[#lines + 1] = line end
  return lines
end

--- One row of the box: `row` is a list of { colour, text } pieces, at most INNER columns.
local function boxed(row)
  local out, used = { '║ ' }, 0
  for _, piece in ipairs(row) do
    out[#out + 1] = piece[1] .. piece[2]
    used = used + width(piece[2])
  end
  if used > M.INNER then
    error('help_format: a row is ' .. used .. ' columns, past ' .. M.INNER, 2)
  end
  out[#out + 1] = string.rep(' ', M.INNER - used) .. M.BORDER .. '║'
  return table.concat(out)
end

--- A box of sections, ruled off from each other. Each section is a list of rows, and each
--- row a list of { colour, text } pieces (M.PLAIN, M.BOLD, M.TITLE, or any ANSI code).
function M.box(sections)
  local out = { CLEAR .. M.BORDER .. rule('╔', '╗') }
  for i, rows in ipairs(sections) do
    if i > 1 then out[#out + 1] = rule('╠', '╣') end
    for _, row in ipairs(rows) do out[#out + 1] = boxed(row) end
  end
  out[#out + 1] = rule('╚', '╝')
  return table.concat(out, NL) .. NL
end

--- Rows of plain text: each paragraph wrapped, a blank row between paragraphs.
function M.paragraphs(list)
  local rows = {}
  for i, para in ipairs(list) do
    if i > 1 then rows[#rows + 1] = {} end
    for _, line in ipairs(M.wrap(para)) do rows[#rows + 1] = { { M.PLAIN, line } } end
  end
  return rows
end

--- Rows of `Label: value` pairs, label plain and value bold, two spaces between pairs,
--- wrapped to TEXT columns (a long value goes on over the next row).
function M.pairs(list)
  -- words, each with its colour and the gap before it
  local words = {}
  for i, pair in ipairs(list) do
    words[#words + 1] = { M.PLAIN, pair[1] .. ':', i > 1 and 2 or 0 }
    for w in tostring(pair[2]):gmatch('%S+') do words[#words + 1] = { M.BOLD, w, 1 } end
  end
  local rows, row, used = {}, {}, 0
  for _, w in ipairs(words) do
    local colour, text, gap = w[1], w[2], w[3]
    if used > 0 and used + gap + width(text) > M.TEXT then
      rows[#rows + 1] = row
      row, used, gap = {}, 0, 0
    end
    row[#row + 1] = { colour, string.rep(' ', gap) .. text }
    used = used + gap + width(text)
  end
  if #row > 0 then rows[#rows + 1] = row end
  return rows
end

--- A class topic in the stock layout. `name` (shown in capitals), `exp` (the experience
--- percentage), `text` (a list of paragraphs), `stats` (a list of { label, value }, the
--- stock five being HP/Level, Magic, Combat, Weapons and Armour) and `abilities` (the text
--- after "Abilities:").
function M.class_help(t)
  local name = assert(t.name, 'help_format: class_help needs a name'):upper()
  local exp = 'EXP: '
  local pct = tostring(assert(t.exp, 'help_format: class_help needs exp')) .. '%'
  local gap = M.TEXT - width(name) - width(exp) - width(pct)
  if gap < 1 then error('help_format: the name is too long for the title row', 2) end
  local title = {
    { M.TITLE, name }, { M.BOLD, string.rep(' ', gap) .. exp }, { M.PLAIN, pct },
  }
  local abilities = M.pairs({ { 'Abilities', t.abilities or 'None.' } })
  return M.box({
    { title },
    M.paragraphs(t.text or {}),
    M.pairs(t.stats or {}),
    abilities,
  })
end

-- ---------------------------------------------------------------- pages from JSON

local COMBAT = { 'Poor', 'Fair', 'Average', 'Good', 'Excellent' }
local WEAPONS = {
  OneHandBlunt = '1-H blunt', TwoHandBlunt = '2-H blunt', OneHandSharp = '1-H sharp',
  TwoHandSharp = '2-H sharp', AnyOneHand = '1-H', AnyTwoHand = '2-H', AnySharp = 'Sharp',
  AnyBlunt = 'Blunt', All = 'Any', Limited = 'Limited',
}
local ARMOUR = {
  Natural = 'None', Robes = 'Robes', Padded = 'Padded', SoftLeather = 'Leather',
  SoftStuddedLeather = 'Leather', RigidLeather = 'Leather', StuddedRigidLeather = 'Leather',
  Chainmail = 'Chain', Scalemail = 'Scale', Platemail = 'Any',
}

-- the stock pages' words for an ability: with its number (%+d), or alone. One that isn't here
-- goes by its own name.
local ABILITY = {
  Encumbrance = 'Encumbrance%+d%%', MagicResist = 'MagicRes%+d', ColdDefence = 'ColdRes%+d',
  UserLight = 'Night Vision', AvThird = 'Accuracy Bonus', HotDefence = 'FireRes%+d', ResistStone = 'StoneRes%+d', ResistLightning = 'ShockRes%+d',
  ResistWater = 'WaterRes%+d', Critical = 'Critical Hits%+d', Dodge = 'Dodge%+d',
  DamageResist = 'Toughness%+d', Picklocks = 'Picklocks%+d',
  Tracking = 'Tracking%+d', Perception = 'Perception%+d', Mana = 'Mana%+d',
  RaceStealth = 'Racial Stealth', ClassStealth = 'Stealth', PoisonImmune = 'Resist Poisons',
  SeeHidden = 'See Hidden', AntiMagic = 'Anti-Magic', FindTraps = 'Find Traps%+d',
  DisarmTraps = 'Disarm Traps%+d', HealRate = 'Healing%+d', ManaRate = 'Mana Rate%+d',
  Punch = 'Punch', Kick = 'Kick', Jumpkick = 'Jumpkick', HitMagical = 'Magical Blows',
}

--- An ability of a record's as the stock pages say it: `Encumbrance+10%`, `Racial Stealth`.
--- One without a number is its word alone.
function M.ability(a)
  local known = ABILITY[a.name]
  local n = math.tointeger(a.value)
  -- as stock's pages have it: 200 sees in the dark, and 20 is Toughness+2
  if a.name == 'UserLight' and n and n >= 200 then return 'Dark Vision' end
  if a.name == 'DamageResist' and n then n = n // 10 end
  if not n or n == 0 then
    return ((known or a.name):gsub('%%.*$', ''))
  end
  if not known then return string.format('%s%+d', a.name, n) end
  return known:find('%', 1, true) and string.format(known, n) or known
end

-- a race's box is a column wider than a class's, as the stock ones are: the text runs over the
-- top, then goes on beside the two tables
local RACE_WIDTH, STAT, ABIL, SIDE = 78, 18, 17, 39
local STATS = { 'strength', 'agility', 'health', 'intellect', 'willpower', 'charm' }
local LOW, HIGH = ESC .. '0;31m', ESC .. '0;32m'

--- Paragraphs filled into lines, the first `over` at most `wide` columns and the rest `narrow`,
--- with an empty line between paragraphs.
local function flow(list, over, wide, narrow)
  local lines, line = {}, ''
  local function most() return #lines < over and wide or narrow end
  local function done() lines[#lines + 1] = line; line = '' end
  for i, para in ipairs(list) do
    if i > 1 then done() end
    for word in para:gmatch('%S+') do
      if line ~= '' and width(line) + 1 + width(word) > most() then done() end
      -- a word longer than a line is cut
      while line == '' and width(word) > most() do
        local n = most()
        line, word = word:sub(1, n), word:sub(n + 1)
        done()
      end
      line = line == '' and word or line .. ' ' .. word
    end
    if line ~= '' then done() end
  end
  return lines
end

local function cell(pieces, columns)
  local out, used = {}, 0
  for _, piece in ipairs(pieces) do
    out[#out + 1] = piece[1] .. piece[2]
    used = used + width(piece[2])
  end
  if used > columns then
    error('help_format: `' .. pieces[#pieces][2] .. '` is too long for its column', 0)
  end
  return table.concat(out) .. string.rep(' ', columns - used) .. M.BORDER
end

--- A race's page in the stock layout. `name`, `exp`, `text` (paragraphs), `stats` (a table of
--- ranges by name, `strength = '40-100'`) and `abilities` (a list of lines).
function M.race_help(t)
  local abilities = #t.abilities > 0 and t.abilities or { 'None.' }
  local rows = math.max(#STATS, #abilities)
  -- the text beside the tables, from the rule above them to their last row
  local beside = rows + 3
  local over, lines = 0, nil
  repeat
    over = over + 1
    lines = flow(t.text, over, RACE_WIDTH - 4, SIDE - 2)
  until #lines <= over + beside

  local name, exp = t.name:upper(), '+' .. t.exp .. '%'
  local gap = RACE_WIDTH - 4 - width(name) - width('EXP: ') - width(exp)
  if gap < 1 then error('help_format: the name is too long for the title row', 0) end
  local out = {
    CLEAR .. M.BORDER .. '╔' .. string.rep('═', RACE_WIDTH - 2) .. '╗',
    '║ ' .. cell({ { M.TITLE, name }, { M.BOLD, string.rep(' ', gap) .. 'EXP: ' },
      { M.PLAIN, exp } }, RACE_WIDTH - 3) .. '║',
    '╠' .. string.rep('═', RACE_WIDTH - 2) .. '╣',
  }
  for i = 1, over do
    out[#out + 1] = '║ ' .. cell({ { M.PLAIN, lines[i] or '' } }, RACE_WIDTH - 3) .. '║'
  end
  local at = over
  local function side(left)
    at = at + 1
    out[#out + 1] = left .. ' ' .. cell({ { M.PLAIN, lines[at] or '' } }, SIDE - 1) .. '║'
  end
  local across = STAT + 1 + ABIL
  side('╠' .. string.rep('═', across) .. '╗')
  side('║ ' .. cell({ { M.BOLD, 'Statistics' .. string.rep(' ', STAT - 9) .. 'Abilities' } },
    across - 1) .. '║')
  side('╠' .. string.rep('═', STAT) .. '╦' .. string.rep('═', ABIL) .. '╣')
  for i = 1, rows do
    local stat, pieces = STATS[i], { { M.PLAIN, '' } }
    if stat then
      local low, high = t.stats[stat]:match('^%s*(%d+)%s*%-%s*(%d+)%s*$')
      pieces = {
        { M.PLAIN, string.format('%-10s', stat:sub(1, 1):upper() .. stat:sub(2)) },
        { LOW, low or '?' }, { M.PLAIN, '-' }, { HIGH, high or '?' },
      }
    end
    side('║ ' .. cell(pieces, STAT - 1) .. '║ '
      .. cell({ { M.PLAIN, abilities[i] or '' } }, ABIL - 1) .. '║')
  end
  out[#out + 1] = '╚' .. string.rep('═', STAT) .. '╩' .. string.rep('═', ABIL) .. '╩'
    .. string.rep('═', SIDE) .. '╝'
  return table.concat(out, NL) .. NL
end

--- The page of a help topic in JSON. `kind` is 'race' or 'class' and `record` its record, as its
--- file has it; `title`, `text`, `stats` ({ label, value } to say in place of the record's, or
--- after them) and `abilities` (a list of lines) are the page's own.
function M.page(p)
  local r = p.record
  local abilities = p.abilities
  if not abilities then
    abilities = {}
    for _, a in ipairs(r.abilities or {}) do
      -- every class bashes, and the stock pages don't say so
      if p.kind == 'race' or a.name ~= 'Bash' then abilities[#abilities + 1] = M.ability(a) end
    end
    if p.kind == 'race' and (r.hpbonus or 0) ~= 0 then
      abilities[#abilities + 1] = string.format('HP/Level%+d', r.hpbonus)
    end
  end
  local name = p.title or r.name
  if p.kind == 'race' then
    if p.stats and #p.stats > 0 then
      error('help_format: `stats` are for a class: a race shows its own six', 0)
    end
    return M.race_help{ name = name, exp = r.exp, text = p.text, stats = r, abilities = abilities }
  end
  local magic = r.magic:lower() == 'none' and 'None' or (r.magic:gsub('^Kai%-%d+$', 'Kai'))
  local stats = {
    { 'HP/Level', r.hp }, { 'Magic', magic }, { 'Combat', COMBAT[r.fighting] or r.fighting },
    { 'Weapons', WEAPONS[r.weapons] or r.weapons }, { 'Armour', ARMOUR[r.armour] or r.armour },
  }
  for _, own in ipairs(p.stats or {}) do
    local found
    for _, s in ipairs(stats) do
      if s[1]:lower() == own.label:lower() then s[2], found = own.value, true end
    end
    if not found then stats[#stats + 1] = { own.label, own.value } end
  end
  local said = p.abilities and table.concat(abilities, ' ')
    or (#abilities > 0 and table.concat(abilities, ', ') .. '.' or nil)
  return M.class_help{ name = name, exp = r.exp, text = p.text, stats = stats, abilities = said }
end

return M
