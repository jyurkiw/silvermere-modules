-- Wyrmtongue (design/enchants.md): the warlock's weapon builds heat with every blow, and
-- the heat makes the next dragonfire cheaper; with enough of it, dragonfire sweeps the
-- room.
--
--   * level 28, 32 mana, 5 minutes; the scroll is 25 platinum at the aged titan
--   * every landed blow adds a stack of heat, up to 20. A stack lasts 12 rounds, each new
--     one setting that back; when it runs out one stack falls off and the 12 start again
--   * dragonfire costs 2% less a stack (its mana given back after the cast)
--   * at 10 stacks a dragonfire also sweeps every other monster in the room with its roll
--   * a dragonfire uses up 10-15 stacks

local E = sm.require('packs.warlock_weapon_enchants.enchants')

local M = {}

local S = E.settings('wyrmtongue', { 'max_stacks', 'stack_rounds', 'discount_pct', 'sweep_at',
  'consume_min', 'consume_max' })
if S.consume_min > S.consume_max then
  error('warlock_weapon_enchants: settings.wyrmtongue.consume_min is above consume_max', 0)
end
if S.max_stacks < 1 or S.stack_rounds < 1 then
  error('warlock_weapon_enchants: settings.wyrmtongue.max_stacks and stack_rounds must be '
    .. '1 or more', 0)
end

M.ID = 'wyrmtongue'

E.define{
  id = M.ID, name = 'wyrmtongue', short = 'wtng', level = 28, mana = 32, rounds = 100,
  desc = { 'Your weapon builds heat with every blow,', 'feeding your dragonfire.' },
  -- the caster's lines name the weapon, so the script says them (below)
  cast_texts = { '', '%s casts %s upon you!', '%s casts %s on %s!' },
  on = '',
  off = 'The heat fades from your weapon.',
  cost = 25, currency = 'Platinum', shops = { E.AGED_TITAN },
}

--- The name of the player's weapon, or "weapon" with none in hand.
local function weapon(p)
  local n = p.weapon
  local name = n and n ~= 0 and sm.item(n).name
  return name or 'weapon'
end

--- The player's heat: { stacks, left (rounds until one falls off) }.
local function heat(p)
  local st = sm.session(p)
  st.wyrmtongue = st.wyrmtongue or { stacks = 0, left = 0 }
  return st.wyrmtongue
end
M.heat = heat

local function mid(m) return rawget(m, 'id') end

sm.on('struck', function(p, m, b)
  if not E.on(p, M.ID) then return end
  local h = heat(p)
  local before = h.stacks
  h.stacks = math.min(h.stacks + 1, S.max_stacks)
  h.left = S.stack_rounds
  if before < S.sweep_at and h.stacks >= S.sweep_at then
    p:tell('Your ' .. weapon(p) .. ' begins to glow with a powerful heat!')
  end
end)

-- each combat round: a stack falls off when its time runs out; the spell ending takes all
sm.on('round_tick', function()
  for _, p in ipairs(sm.players()) do
    local h = sm.session(p).wyrmtongue
    if h and h.stacks > 0 then
      if not E.on(p, M.ID) then
        h.stacks, h.left = 0, 0
      else
        h.left = h.left - 1
        if h.left <= 0 then
          h.stacks = h.stacks - 1
          h.left = h.stacks > 0 and S.stack_rounds or 0
        end
      end
    end
  end
end)

-- the monsters in the player's room a sweep hits: not the target, not anyone's own
local function swept(p, t)
  local skip = t and mid(t)
  local out = {}
  for _, m in ipairs(p:monsters_here()) do
    if mid(m) ~= skip and m:owner() == nil then out[#out + 1] = m end
  end
  return out
end

sm.on('cast_done', function(p, t, spell, r)
  if spell == sm.id.spell(M.ID) and r.outcome == 'success' then
    p:tell('You cast Wyrmtongue on your ' .. weapon(p) .. '.')
    p:tell('It glows with an inner heat.')
    return
  end
  if spell ~= E.DRAGONFIRE then return end
  local h = sm.session(p).wyrmtongue
  if h == nil or h.stacks == 0 then return end
  local stacks = h.stacks
  local off = math.floor(sm.spell(E.DRAGONFIRE).mana * S.discount_pct * stacks / 100 + 0.5)
  if r.outcome ~= 'success' then
    -- half the mana was spent, so half the saving comes back; the heat stays
    p:add_mana(off // 2)
    return
  end
  p:add_mana(off)
  h.stacks = math.max(stacks - math.random(S.consume_min, S.consume_max), 0)
  h.left = h.stacks > 0 and h.left or 0
  if stacks < S.sweep_at or r.rolled <= 0 then return end
  local caught = swept(p, t)
  if #caught == 0 then return end
  p:tell('You sweep the room with Dragonfire for ' .. r.rolled .. ' damage!')
  for _, m in ipairs(caught) do
    m:damage{ amount = r.rolled, element = 'fire', by = p }
  end
end)

return M
