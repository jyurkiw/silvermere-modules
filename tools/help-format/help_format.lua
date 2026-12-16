-- The stock HELP layout, for packs to give their topics the look of the stock ones.
--
--   local H = sm.require('packs.help-format.help_format')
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
    error('help-format: a row is ' .. used .. ' columns, past ' .. M.INNER, 2)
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
  local name = assert(t.name, 'help-format: class_help needs a name'):upper()
  local exp = 'EXP: '
  local pct = tostring(assert(t.exp, 'help-format: class_help needs exp')) .. '%'
  local gap = M.TEXT - width(name) - width(exp) - width(pct)
  if gap < 1 then error('help-format: the name is too long for the title row', 2) end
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

return M
