# A class: the War Mage

The War Mage is a Battle-Mage who holds a weapon and drives a spell through it, instead of keeping a hand free to throw it. This tutorial builds the `war_mage` pack: a new class, a help topic, a gear rule, and **Spellstrike**, a change to the auto-combat round.

You'll use:

- `sm.define.class` and `sm.define.help`
- the `can_use` hook: what a class may wear
- the `cast` hook: changing a cast inside the combat round
- `sm.session`, `round_tick` and `fighter`: state that lasts one round
- `sm.command`: watching a command without taking it over

The whole pack is one file, [`classes/war_mage/war_mage.lua`](https://github.com/jyurkiw/silvermere-modules/blob/main/classes/war_mage/war_mage.lua), about 140 lines.

## 1. The manifest

```toml
name = "war_mage"
version = "0.1.0"
description = "The War Mage: a Battle-Mage who casts through the weapon in hand (Spellstrike)"
requires = ">=1"
depends = [
  { name = "help_format", source = "jyurkiw/silvermere-modules:tools/help_format" },
]
```

`help_format` is a small library pack that lays out a help topic the way the stock ones look ([below](#the-help-topic)). Its entry gives the pack's `source`, where it is in this repository (`tools/help_format`). The War Mage is in `classes/`, and the installer only looks for a plain-named dependency in the same folder, so a pack in another folder needs its `source`.

## 2. The class

```lua
sm.define.class{
  id = 'war_mage', number = 16, name = 'War Mage',
  hp = '5-9', exp = 220, magic = 'Mage-1', fighting = 4,
  weapons = 'All', armour = 'Chainmail',
  abilities = { { name = 'Bash', value = 0 } },
  titles = {
    { from = 1, title = 'Apprentice Recruit' },
    { from = 5, title = 'Arcane Brigadier' },
    -- ... one title every five levels up to 70
  },
}
```

- `id` names the class for scripts. `number = 16` pins its number. Characters store their class as a number, so it must never move. Without `number`, the first free one from 16 is taken and kept in `ids.lock`.
- `hp`, `exp` (the experience percentage), `magic` (school and level), `fighting`, `weapons` and `armour` are the class record's fields, as a stock class has them.

### The help topic

`help warlocks` shows the stock class topic: a 77-column box drawn in blue double lines, with the name and its experience percentage on the top row, then the description, the stats, and the abilities, each ruled off. A new class's topic should look the same. It's a JSON record, `help/war_mage.json`:

```json
{
  "id": "war_mage",
  "words": "War Mages",
  "about": { "class": "war_mage" },
  "page": {
    "title": "War Mages",
    "text": [
      "The King's Battle-Mage corps has two halves. ...",
      "Spellstrike: wielding a weapon, cast a single-target attack spell ..."
    ],
    "abilities": "Spellstrike."
  }
}
```

- `words` is what a player types after HELP. The start of it is enough, so `help war mage` finds it too.
- `about` names the class the page is for. The experience and the stats on the page (HP/Level, Magic, Combat, Weapons, Armour) are read from that class's own record, so they can't fall behind it.
- `title` is the name on the top row. Without it, the page has the class's name, which is singular.
- `text` is a list of paragraphs. Each is wrapped to fit the box, with a blank row between them.
- `abilities` is the last line. Without it, the page lists the abilities in the class's record.
- `stats`, which the War Mage doesn't need, is a list of `{ "label": ..., "value": ... }` that puts your words in place of a stat's, or adds one. The Warden's says `Leather; chain from level 10; scale from level 20` for its armour, which its record can't. A row too long for the box goes on over the next one.

`help_format` draws the page, which is why the pack depends on it (0.2.0 or later). The colours, the cleared screen and the line ends are the stock topics', so the topic sits among them unnoticed. A race's page is made the same way, with `"about": { "race": ... }`, and gets the stock races' box.

A topic that has to break the layout has a `text` in place of the `page`, and draws itself. One that Lua has to work out uses `sm.define.help`, with `help_format`'s `class_help`, or `H.box`, `H.paragraphs`, `H.pairs` and `H.wrap` for a box of its own.

## 3. A gear rule: no shield

The class's armour field caps the armour type. The War Mage's design also bans shields, which a class field can't say. A `can_use` hook can:

```lua
local function is_war_mage(p)
  return p.class == sm.id.class('war_mage')
end

sm.on('can_use', function(p, item, how)
  if how == 'wear' and is_war_mage(p) and sm.item(item).worn == 'OffHand' then
    return false
  end
end)
```

Returning `false` refuses with the game's own line. Returning a string would refuse with that line instead. Returning nothing leaves the decision to the game.

`sm.id.class('war_mage')` is called inside the hook rather than once at the top of the file. Either works, since a name always gives the same number.

## 4. Spellstrike: changing the round

Spellstrike means a War Mage's auto-combat attack spell at a monster goes first, in place of the round's first blow. It costs about one blow's energy, and the round's blows follow.

The `cast` hook fires before a player's cast is rolled. It gets a table `c` to change:

```lua
sm.on('cast', function(p, m, spell, c)
  if not c.auto or c.at ~= 'monster' or not is_war_mage(p) or p.weapon == 0 then return end
  local s = sm.spell(spell)
  if not M.is_spellstrike_spell(s) then return end

  local to_cast = M.split_bonus(p.spellcast + s.diff, c.fast_bonus)
  local weapon = sm.item(p.weapon).name or 'weapon'
  p:tell('You channel ' .. s.name .. ' through your ' .. weapon .. '!')
  p:say_room(p.name .. ' channels ' .. s.name .. ' through ' .. p.his .. ' ' .. weapon .. '!')

  c.chance_add = c.chance_add + to_cast
  c.energy = M.cast_cost(c.blow_energy, true)
  c.energy_if_failed = M.cast_cost(c.blow_energy, false)
  c.then_melee = true
  sm.session(p).crit_cut = to_cast
end)
```

- **Only some casts count.** Return early for hand casts (`c.auto`), casts at anything but a monster (`c.at`), other classes, and an empty hand. `M.is_spellstrike_spell` keeps it to single-target attack spells that damage.
- **The price.** `c.blow_energy` is what the player's next weapon blow would cost. The cast costs 90% of it, or 30% when it fails. `M.cast_cost` does the arithmetic.
- **`c.then_melee = true`** makes the round go on with weapon blows on the energy left.
- **The speed bonus.** A fast weapon adds to the critical chance (`c.fast_bonus`). Spellstrike moves that bonus to the cast chance first, up to the 98% cap (`M.split_bonus`), and the blows keep the rest.

Keep the numbers in plain functions on the pack's table, `M`. They're easy to read, and the tests can call them directly:

```lua
M.SUCCESS_OFF = 10
M.FAIL_OFF = 70
M.CAST_CAP = 98

function M.cast_cost(blow, success)
  local off = success and M.SUCCESS_OFF or M.FAIL_OFF
  return blow * (100 - off) // 100
end
```

## 5. State that lasts one round

The bonus the cast took must not also go on the round's blows. The cast hook leaves a note in `sm.session(p)`, a plain table for the login. The `fighter` hook reads it on each blow, and `round_tick` clears it at the end of the round:

```lua
sm.on('fighter', function(att, def, a, d, mv)
  local cut = att.class ~= nil and sm.session(att).crit_cut
  if cut then a.crit = math.max(0, a.crit - cut) end
end)

sm.on('round_tick', function()
  for _, p in ipairs(sm.players()) do
    if is_war_mage(p) then sm.session(p).crit_cut = nil end
  end
end)
```

`att.class ~= nil` is how the hook tells a player from a monster, since a monster has no class.

## 6. Out of mana

Without enough mana, the cast hook switches the fight to melee and remembers it:

```lua
local st = sm.session(p)
if st.melee_only then return false end
if p.mana < s.mana then
  p:tell('You do not have enough mana to cast that spell.')
  st.melee_only = true
  return false
end
```

Returning `false` from `cast` in auto-combat turns the round into a melee round.

The switch lasts until the player types `cast` again. A command can watch for that without taking it over: `allow` runs first and clears the note, then returns `false`, so the stock `cast` command runs as usual.

```lua
sm.command{
  word = 'cast', min = 1,
  allow = function(p)
    if is_war_mage(p) then sm.session(p).melee_only = nil end
    return false
  end,
  run = function() return false end,
}
```

## 7. Testing it

The pack's tests are in [`classes/war_mage/tests/`](https://github.com/jyurkiw/silvermere-modules/tree/main/classes/war_mage/tests):

- **`definitions.rs`** loads the script in a bare Lua VM (no world) to check the class record and to call `M.cast_cost` and `M.split_bonus` against the design's worked example.
- **`engine.rs`** runs the script in the engine's casting fixture. A War Mage with a dagger fights a monster, and the tests read the round. They cover:
  - the spell first, then the blows on the energy left;
  - an unarmed War Mage and other classes casting as stock;
  - the switch to melee when out of mana, until `cast` is typed;
  - the shield refused.

See [Testing a pack](../docs/testing.md) for how these worlds are built.
