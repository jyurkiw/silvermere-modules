# Tactics and maneuvers: the Armsman

The Armsman is a front-line fighter with no magic. It fights by **tactic**, a stance kept with the character, and by **maneuver**, a move on a cooldown counted in combat rounds. This tutorial builds the `armsman` pack, which is the biggest single script here, so it shows most of the combat hooks working together.

You'll use:

- `sm.saved`: a choice kept across logoffs
- `sm.command`: new commands, made by a small factory
- `sm.session` and `round_tick`: cooldowns counted in rounds
- `fighter`, `blow` and `monster_choice`: changing blows and who monsters pick
- `equip_changed` and `login`: keeping state in step with the character
- `p:extra_blow`, `p:counter`, and the `swing` and `counter` hooks: blows outside the round

The script is [`classes/armsman/armsman.lua`](https://github.com/jyurkiw/silvermere-modules/blob/main/classes/armsman/armsman.lua). It depends on the `armsman_weapons` pack for the weapons its THROW uses (the [next tutorial](armsman-weapons.md)):

```toml
name = "armsman"
version = "0.1.0"
description = "The Armsman: tactics and maneuvers"
requires = ">=1"
depends = [
  { name = "armsman_weapons", source = "jyurkiw/silvermere-modules:items/armsman_weapons" },
  { name = "help_format", source = "jyurkiw/silvermere-modules:tools/help_format" },
]
```

The class and its help topics are defined as in [the War Mage tutorial](war-mage.md): `sm.define.class` with `number = 21`, `help/armsman.json` for "Armsmen" (a `page`, laid out by `help_format`), `help/tactics.json` for "Tactics", and `sm.define.help` for "Maneuvers", whose text says the cooldowns the settings give.

## 1. Tactics as data

Each tactic is a row in a table: its name, the level it opens at, and its shield rule.

```lua
M.TACTICS = {
  { name = 'Balanced', level = 1 },
  { name = 'Aggressive', level = 1 },
  { name = 'Defensive', level = 1, shield = 'need' },
  { name = 'Precise', level = 5, shield = 'forbid' },
  -- ... Threatening, Counter Attack, Duck and Cover, Tranquil, Destroyer, Aegis
}

function M.tactic(p) return sm.saved(p).tactic or 'Balanced' end
```

The chosen tactic lives in `sm.saved(p).tactic`. It's kept with the character across logoffs. Saved keys are shared by every pack, so pick names that won't clash with another pack's.

## 2. The TACTICS command

```lua
sm.command{
  word = 'tactics', min = 3,
  allow = is_armsman,
  run = function(p, words, rest)
    local now = M.tactic(p)
    if rest == '' then
      for _, line in ipairs(M.tactics_list(p)) do p:tell(line) end
      return true
    end
    local t = M.find_tactic(rest)
    if t == nil then p:tell('There is no such tactic.') return true end
    if p.level < t.level then p:tell('You have not learned that tactic.') return true end
    -- ... the change wait, a recovering maneuver, the shield rule ...
    sm.saved(p).tactic = t.name
    state(p).tactic_wait = M.CHANGE_ROUNDS
    apply_mods(p)
    p:tell('You take up ' .. t.name .. ' Tactics.')
    p:say_room(p.name .. ' shifts into a ' .. t.name:lower() .. ' stance.')
    return true
  end,
}
```

- A command matches when what's typed starts the word and is at least `min` letters long. `word = 'tactics', min = 3` takes `tac`, `tact`, `tactic` and `tactics`.
- Alone, it lists the tactics the Armsman knows (`M.tactics_list`), marks the one in use, and says when the tactic can change. With a name, it takes that tactic.
- `allow = is_armsman` keeps the word to Armsmen. For anyone else, the line goes on to the stock commands.
- `rest` is everything after the command word.
- `apply_mods` sets the standing numbers a tactic carries. Duck and Cover raises the player's resistance to spell damage with `p:set_mod('resist', 10 + p.level)`.

MANEUVERS (`man`) is made the same way, with `word = 'maneuvers', min = 3`. It lists each maneuver the Armsman knows, whether it's ready (or how many rounds until it is), and its cooldown.

## 3. Keeping the tactic legal

Some tactics need a shield, and some forbid one. When the player's gear changes, `equip_changed` checks the rule again. At login, the standing numbers are set again, because `set_mod` values don't outlast the session:

```lua
sm.on('equip_changed', function(p)
  if not is_armsman(p) then return end
  local t = BY_NAME[M.tactic(p)]
  if t and shield_problem(t, p) then
    sm.saved(p).tactic = 'Balanced'
    apply_mods(p)
    p:tell('Your gear no longer suits ' .. t.name .. ' Tactics; you fall back to Balanced.')
  end
end)

sm.on('login', function(p)
  if is_armsman(p) then apply_mods(p) end
end)
```

## 4. Tactics in the fight

The `fighter` hook runs for every blow, with `a` (the attacker's numbers) and `d` (the defender's). The Armsman changes them on both sides: its own blows, and blows against it.

```lua
sm.on('fighter', function(att, def, a, d, mv)
  if is_armsman(att) then own_blow(att, a, d) end
  if is_armsman(def) then against(def, a, d) end
end)

local function own_blow(p, a, d)
  local t = M.tactic(p)
  if t == 'Aggressive' then
    speed(a, 20)              -- a.energy = a.energy * 100 // 120: quicker swings
    a.crit = a.crit + 5
  elseif t == 'Precise' then
    a.hit_pct = a.hit_pct + 50
    a.mindmg = a.mindmg * 120 // 100
    a.maxdmg = a.maxdmg * 90 // 100
  end
  -- ...
end
```

Threatening makes monsters pick the Armsman more often. The `monster_choice` hook adds to the monster's roll to attack a player, and a player with a positive draw is rolled before the others. A fixed draw can't give the Armsman less than half the attacks, though, since a first roll already succeeds half the time. So the hook draws for certain on some choices and leaves the rest to the game's even odds. With `n` players in the room, a certain draw on a fraction `r` of the choices gives the Armsman `r + (1 - r)/n` of the attacks, and `r = 0.25·n/(n - 1)` makes that an even share plus 25 points: 75% beside one other player, 45% in a room of five.

```lua
local CERTAIN = 1000

function M.threatened(p)
  local n = #sm.room.players(p.map, p.room)
  if n < 2 then return false end
  return math.random() * 100 * (n - 1) < THREATEN_SHARE * n
end

sm.on('monster_choice', function(m, p)
  if not is_armsman(p) then return 0 end
  local draw = 0
  if M.tactic(p) == 'Threatening' and M.threatened(p) then draw = CERTAIN end
  if state(p).stomp then draw = draw + STOMP_DRAW end
  return draw
end)
```

## 5. Maneuvers on a cooldown

Each maneuver is a command with a cooldown counted in combat rounds. The cooldowns live in `sm.session(p)`, since they don't need to outlast the login. A `round_tick` hook counts them down:

```lua
local function state(p)
  local st = sm.session(p)
  st.cd = st.cd or {}          -- maneuver -> { rounds left for charge 1, charge 2 }
  st.tactic_wait = st.tactic_wait or 0
  return st
end

sm.on('round_tick', function()
  for _, p in ipairs(sm.players()) do
    if is_armsman(p) then tick(p) end    -- every cooldown down by one
  end
end)
```

Five commands with the same checks would repeat themselves, so one function makes them:

```lua
local function maneuver(word, fn)
  sm.command{
    word = word, min = #word,
    allow = is_armsman,
    run = function(p, words, rest)
      local m = M.MANEUVERS[word]
      if p.level < m.level then
        p:tell('You have not learned to ' .. word .. ' yet.')
        return true
      end
      local slot, left = M.take_charge(p, word)
      if not slot then
        p:tell('You can\'t ' .. word .. ' for ' .. left .. ' more rounds.')
        return true
      end
      local res = fn(p, rest)
      if res == false then state(p).cd[word][slot] = 0 end   -- nothing happened: refund
      return true
    end,
  }
end

maneuver('stomp', function(p)
  state(p).stomp = true
  p:tell('You stomp your foot and roar a challenge!')
  p:say_room(p.name .. ' stomps and roars a challenge!')
end)
```

A maneuver's function returns `false` when nothing happened (no foe to kick), and the charge comes back.

## 6. Trading a round for one blow

STRIKE gives up the next round's blows for one crushing blow. It needs to know how many blows the round would have had: as many as the round's energy pays for, at most six. The `fighter` hook, which runs before the round, sees what a blow costs (`a.energy`) and rolls (`a.mindmg`, `a.maxdmg`), and keeps them:

```lua
state(p).round = { energy = a.energy, mindmg = a.mindmg, maxdmg = a.maxdmg,
                   hit_pct = a.hit_pct }
```

The `swing` hook on blow 1 counts the blows from the player's energy and makes the strike:

- **Landing:** `p:extra_blow{ target = m, hit_pct = ..., damage_pct = -100 }` decides whether it lands, and deals no damage itself.
- **Damage:** a critical hit's roll, twice the blow's maximum to four times it. With a second blow it's rolled twice and the better kept. Each blow after the second adds an ordinary roll.
- **Dealing it:** `m:damage{ amount = ..., armour = true, by = p }` deals it through the monster's armour, as a weapon blow would. Returning `false` makes the strike the round.

```lua
local blows = M.round_blows(p.energy, r.energy)
st.strike = nil
local b = p:extra_blow{ target = m, hit_pct = r.hit_pct - 25 + p.level // 2,
                        damage_pct = -100 }
if b ~= nil and landed(b) then
  m:damage{ amount = M.strike_damage(r, blows), armour = true, by = p }
end
return false
```

## 7. Blows outside the round

- **THROW** throws a weapon from the pack at once: `p:extra_blow{ target = m, weapon = w, damage_pct = 100 }` makes one blow outside the round with that weapon, at double damage, and returns its `outcome` and `damage`. Take the monster's name before the blow: one that kills it leaves no monster to ask.
- **Counter Attack** strikes back when hit. In the `blow` hook, a hit on the Armsman may queue `def:counter{ target = att, hit_pct = -10, crit_add = def.level }`. It's made after the monster's attack ends, and the `counter` hook tells the player how it went.
- **SWEEP** replaces the next round with one blow at every foe in the room. The `swing` hook fires before each blow of the auto-combat round. On blow 1 it makes the sweep's blows and returns `false`, which ends the round there:

```lua
sm.on('swing', function(p, m, n)
  if n ~= 1 or not is_armsman(p) then return end
  local st = state(p)
  if not st.sweep then return end
  st.sweep = nil
  for _, foe_m in ipairs(p:monsters_here()) do
    if foe_m.name ~= nil then p:extra_blow{ target = foe_m } end
  end
  return false
end)
```

## 8. Finding a throwing weapon by tag

THROW picks the best weapon tagged `thrown` in the pack. The tags come from `armsman_weapons`:

```lua
function M.best_throw(p)
  local best, best_dmg
  for _, n in ipairs(p:carries()) do
    local it = sm.item(n)
    if n ~= p.weapon and it:has_tag('thrown') then
      local dmg = (it.mindmg or 0) + (it.maxdmg or 0)
      if best == nil or dmg > best_dmg then best, best_dmg = n, dmg end
    end
  end
  return best
end
```

Mjolnir and the Incineration Gavel carry their own tags. THROW gives them special effects: lightning through the room, or a burn that `round_tick` deals over five rounds with `m:damage{ element = 'fire' }`.

## 9. Testing it

[`classes/armsman/tests/engine.rs`](https://github.com/jyurkiw/silvermere-modules/blob/main/classes/armsman/tests/engine.rs) plays an Armsman in the combat fixture. It covers:

- choosing tactics, the change wait, and the shield rules;
- each tactic's numbers on the blows;
- the maneuvers' cooldowns and refunds;
- THROW's choice of weapon;
- a Sweep taking the round.
