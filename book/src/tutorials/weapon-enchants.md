# Spells with scripted effects: the warlock weapon enchants

The `warlock_weapon_enchants` pack adds six self-buff spells for the Warlock class. Each one makes the Warlock's weapon blows do extra elemental damage, and leaves a short-lived effect (a **proc**) that one of the Warlock's attack spells uses up. This tutorial shows how to define a spell whose work is all in scripts, how to share code across many scripts in one pack, and how to link melee and casting.

You'll use:

- `sm.define.spell`, `sm.define.message`, and a scroll sold in shops
- `p:has_spell`: whether a spell is on a player
- the `struck` hook: after a player's blow lands
- the `cast` and `cast_done` hooks: before and after a spell
- `m:damage{ element = ... }` and `p:add_mana`
- settings for several scripts in one pack

The pack has a shared script, [`enchants.lua`](https://github.com/jyurkiw/silvermere-modules/blob/main/abilities/spells/warlock_weapon_enchants/enchants.lua), and one script per enchant: Flametongue, Shock Strike, Shining Strike, Athame, Accretion Blade and Wyrmtongue.

## 1. A spell that holds a slot

The engine already knows how to cast a self buff, show it in the spell list, and wear it off with a message. The enchant copies a stock buff (blur) for all of that. It zeroes the effect, and the scripts do the real work:

```lua
function M.define(e)
  local lines = e.id .. '_lines'
  sm.define.message{ id = lines, texts = { e.off, '', e.on } }
  sm.define.spell{
    id = e.id, like = M.BLUR, name = e.name, short = e.short, desc = e.desc,
    level = e.level, mana = e.mana, duration = e.rounds, magery = 'Mage', magelvl = 2,
    -- blur's dodge, of nothing, only holds the slot
    minval = 0, maxval = 0,
    abilities = { { name = 'Dodge' }, { name = 'DescMsg', value = sm.id.message(lines) } },
  }
  -- ...
end
```

- `sm.define.message` makes a message record. `DescMsg` points the spell at it: line 1 is told when the spell wears off, and line 3 when it starts.
- `minval = 0, maxval = 0` keeps blur's Dodge ability on the spell but makes it do nothing.

## 2. Its scroll, and where it's sold

```lua
  local scroll = e.id .. '_scroll'
  sm.define.item{
    id = scroll, like = M.BLUR_SCROLL, name = 'scroll of ' .. e.name,
    cost = e.cost, currency = e.currency, classes = { M.WARLOCK },
    abilities = { { name = 'LinkSpell', value = sm.id.spell(e.id) } },
  }
  for _, shop in ipairs(e.shops) do
    sm.define.shop{ change = shop, items = { sm.id.item(scroll) } }
  end
```

`LinkSpell` is what makes reading the scroll teach the spell. `classes` limits who can use it.

## 3. One shared script

Every enchant needs `define`, a check for whether it's on, settings, and procs, so `enchants.lua` has them all and each enchant requires it:

```lua
local E = sm.require('packs.warlock_weapon_enchants.enchants')

function M.on(p, id) return p:has_spell(sm.id.spell(id)) ~= nil end
```

Each enchant's numbers are a table in `pack.toml`, checked by a shared function:

```toml
[settings.flametongue]
proc_pct = 25
proc_rounds = 2
bonus_pct = 20
```

```lua
function M.settings(name, keys)
  local s = (sm.settings() or {})[name] or {}
  for _, k in ipairs(keys) do
    local v = s[k]
    if math.type(v) ~= 'integer' or v < 0 then
      error('warlock_weapon_enchants: settings.' .. name .. '.' .. k
        .. ' must be a whole number, 0 or more', 0)
    end
  end
  return s
end

-- in flametongue.lua
local S = E.settings('flametongue', { 'proc_pct', 'proc_rounds', 'bonus_pct' })
```

## 4. Procs counted in rounds

A proc is a name and the combat rounds it has left, kept in `sm.session(p)`. One `round_tick` hook in `enchants.lua` counts them all down:

```lua
function M.proc(p, name, rounds)        -- give it, or set it back to `rounds`
  local list = procs(p)
  local fresh = list[name] == nil
  list[name] = rounds
  return fresh
end

function M.consume(p, name)             -- use it up: true when the player had it
  local list = procs(p)
  if list[name] == nil then return false end
  list[name] = nil
  return true
end
```

`E.proc_kind(name, off, ran_out)` registers the line told when a proc runs out unused, and optionally something that happens then. Athame's anomaly gives mana back when it settles:

```lua
E.proc_kind(M.ANOMALY, 'The anomaly settles on your skin. You feel energized!', function(p)
  p:add_mana(math.random(S.mana_min, S.mana_max))
end)
```

## 5. Flametongue: damage on each blow

The `struck` hook fires after a player's blow lands and leaves the monster alive:

```lua
sm.on('struck', function(p, m, b)
  if not E.on(p, M.ID) then return end
  local lo, hi = M.burn_range(p.level)
  local name = m.name
  local dealt, killed = m:damage{ amount = math.random(lo, hi), element = 'fire', by = p }
  p:tell('Your strike burns ' .. name .. ' for ' .. dealt .. '!')
  if killed then return end
  if math.random(1, 100) <= S.proc_pct and E.proc(p, M.HEAT, S.proc_rounds) then
    p:tell('The air around you heats up.')
  end
end)
```

- `m:damage{ amount, element, by }` deals damage through the monster's resistances. It returns what was dealt, and whether that killed it. `by = p` credits the kill to the player.
- `m.name` is read before the damage. A monster that dies is gone, along with its name.

## 6. Feeding a spell

The proc makes the Warlock's next frost jet hit harder. `cast_done` runs after the cast, with its result in `r`:

```lua
sm.on('cast_done', function(p, t, spell, r)
  if spell ~= E.FROST_JET or r.outcome ~= 'success' then return end
  if not E.consume(p, M.HEAT) or r.killed or t == nil or r.damage <= 0 then return end
  local extra = math.max(1, (r.damage * S.bonus_pct + 50) // 100)
  local name = t.name
  local dealt = t:damage{ amount = extra, by = p }
  p:tell(name .. "'s heated body is cracked by cold for " .. dealt .. '!')
end)
```

Shock Strike uses the `cast` hook too, which runs *before* the cast is rolled. Ionized air makes the next lightning bolt easier to cast, and `cast_done` then gives mana back:

```lua
sm.on('cast', function(p, t, spell, c)
  if spell == E.LIGHTNING_BOLT and E.has_proc(p, M.IONIZED) then
    c.chance_add = c.chance_add + S.chance_add
  end
end)
```

## 7. The other enchants

Each adds one idea to the same shape:

- **Shining Strike**: glaring blows stack a penalty on the monster's hit chance through `fighter`. A sunbolt at a glared monster confuses it.
- **Athame**: a surge of a random element. An eldritch bolt leaves an anomaly that explodes on the next bolt, or settles and gives mana back (`ran_out`).
- **Accretion Blade**: stacks of debris that activate at a threshold and strike after the round (`swing`, `round_tick`). Meteor swarm uses them up.
- **Wyrmtongue**: up to 20 stacks of heat that cut dragonfire's mana. Ten or more make it sweep the room. It has its own cast lines (`cast_texts`).

## 8. Testing it

There's one test file per enchant in [`abilities/spells/warlock_weapon_enchants/tests/`](https://github.com/jyurkiw/silvermere-modules/tree/main/abilities/spells/warlock_weapon_enchants/tests), sharing a world from `world.rs`. Each casts the enchant on a Warlock, fights a monster, and checks:

- the damage on each blow;
- the proc starting, running out, and being used up by its spell;
- the spell, its scroll and its shops.
