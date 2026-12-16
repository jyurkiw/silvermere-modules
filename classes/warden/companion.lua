-- The Warden's companion at rest: while the Warden rests, its pet beside it heals faster, on
-- the same tick the Warden heals (every 21 seconds), by rest_multiplier times its own
-- 30-second rate, as a resting player heals three times theirs. pack.toml's [settings].

local pets = sm.require('packs.pets.pets')
local warden = sm.require('packs.warden.warden')

local M = {}

local S = sm.settings()

M.REST_MULTIPLIER = S.rest_multiplier or 3
if math.type(M.REST_MULTIPLIER) ~= 'integer' or M.REST_MULTIPLIER < 0 then
  error('warden: settings.rest_multiplier must be a whole number, 0 or more', 0)
end

sm.on('rested', function(p)
  if not warden.is_warden(p) then return end
  local m = pets.pet_of(p)
  if m == nil or m.room ~= p.room or m.map ~= p.map then return end
  if m.hp < m.maxhp then m:heal(m.hpregen * M.REST_MULTIPLIER) end
end)

return M
