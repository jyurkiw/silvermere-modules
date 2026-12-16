-- commons.powers: the spellbook listed as the stock SPELLS and POWERS lists it, under a
-- pack's own name for it, over silvermere's read-only p:book().
--
--   local powers = sm.require('packs.commons.commons').powers
--   sm.command{ word = 'jutsu', min = 3, run = function(p) powers.show(p, 'jutsu') end }
--
-- show(p, what) sends the stock list: "You have the following jutsu:", the Level, cost and
-- name columns (the Kai column for a Kai class, the Mana column for any other) and a row a
-- power, or "You have no jutsu." `what` left out is "powers" for a Kai class and "spells"
-- for any other, so `powers.show(p)` is the stock list itself. It doesn't refuse the wrong
-- class, as the stock commands do: the pack's command decides who may use it.
--
-- lines(p, what) gives the same lines, for a pack that adds to them before sending.

local M = {}

local ESC = '\27['
local CLRLINE = ESC .. '79D' .. ESC .. 'K'
local WHITE = ESC .. '1;37m'
local MAGENTA = ESC .. '0;35m'
local CYAN = ESC .. '36m'

-- %-W.Ws and %W.Ws: cut to w characters, padded on the right or the left
local function left(s, w)
  s = s:sub(1, w)
  return s .. string.rep(' ', w - #s)
end
local function right(s, w)
  s = s:sub(1, w)
  return string.rep(' ', w - #s) .. s
end

local usage = "commons.powers.show(p, the list's name: 1-20 letters or spaces, or nil)"

local function what_arg(what, level)
  if what == nil then return nil end
  if type(what) ~= 'string' or #what == 0 or #what > 20 or what:find('[%c\127]') then
    error(usage, level)
  end
  return what
end

local function list(p, what)
  local rows, kai = p:book()
  what = what or (kai and 'powers' or 'spells')
  if #rows == 0 then return { 'You have no ' .. what .. '.' } end
  local out = {
    CLRLINE .. WHITE .. 'You have the following ' .. what .. ':',
    MAGENTA .. 'Level ' .. (kai and 'Kai ' or 'Mana') .. ' Short Spell Name',
  }
  for i, r in ipairs(rows) do
    -- the stock columns line leaves the rows cyan
    local line = ('%3d   %-4d %s  %s'):format(r.level, r.cost, right(r.short, 4), left(r.name, 30))
    if i == 1 then line = CYAN .. line end
    out[#out + 1] = line
  end
  out[#out + 1] = ''
  return out
end

-- The list's lines, for `p:tell` each.
function M.lines(p, what)
  if type(p) ~= 'table' then error(usage, 2) end
  return list(p, what_arg(what, 3))
end

-- Sends the list to the player.
function M.show(p, what)
  if type(p) ~= 'table' then error(usage, 2) end
  for _, line in ipairs(list(p, what_arg(what, 3))) do p:tell(line) end
end

return M
