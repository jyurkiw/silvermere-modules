# Changing who monsters pick: Invisibility and Mercy

The `invisibility` pack adds two spells with the same effect: Invisibility for Mages and Mercy for Priests. Under either one, monsters are half as likely to pick the caster when someone else is there to take the hits. It's the smallest pack here, at about 70 lines, which makes it a good first spell to read.

You'll use:

- `sm.define.spell` copying a stock self buff, for two classes
- a free scroll in two shops
- the `monster_choice` hook
- a setting with a range check

The script is [`abilities/spells/invisibility/invisibility.lua`](https://github.com/jyurkiw/silvermere-modules/blob/main/abilities/spells/invisibility/invisibility.lua).

## 1. The setting

```toml
[settings]
# points taken off each monster's roll to attack a player under either spell. A monster
# attacks a player it sees on a roll under 50 (less 5 for each monster already on them),
# so 25 halves it. Alone, the caster is still the monster's only choice.
draw = 25
```

```lua
local S = (sm.settings() or {})
if math.type(S.draw) ~= 'integer' or S.draw < 0 or S.draw > 1000 then
  error('invisibility: settings.draw must be a whole number from 0 to 1000', 0)
end
```

## 2. Two spells from one function

The spells are the same apart from their names, class and shop, so one local function defines each one, along with its scroll and shop:

```lua
local function define(s)
  local lines = s.id .. '_lines'
  sm.define.message{ id = lines, texts = { s.off, '', s.on } }
  sm.define.spell{
    id = s.id, like = M.BLUR, name = s.name, short = s.short, desc = s.desc,
    level = 14, mana = 8, duration = 60, magery = s.magery, magelvl = 3,
    minval = 0, maxval = 0,
    abilities = { { name = 'Dodge' }, { name = 'DescMsg', value = sm.id.message(lines) } },
  }
  local scroll = s.id .. '_scroll'
  sm.define.item{
    id = scroll, like = M.BLUR_SCROLL, name = 'scroll of ' .. s.name, cost = 0,
    currency = 'Gold', abilities = { { name = 'LinkSpell', value = sm.id.spell(s.id) } },
  }
  sm.define.shop{ change = s.shop, items = { sm.id.item(scroll) } }
end

define{
  id = 'invisibility', name = 'invisibility', short = 'invi', magery = 'Mage', shop = M.JORAH_MAGE,
  desc = { 'You fade from view, and monsters look past', 'you to your companions.' },
  on = 'You fade from view.', off = 'You fade back into view.',
}

define{
  id = 'mercy', name = 'mercy', short = 'mrcy', magery = 'Priest', shop = M.JORAH_PRIEST,
  desc = { 'Your god shields you, and monsters turn', 'to your companions instead.' },
  on = 'You are granted divine mercy.', off = 'The divine mercy leaves you.',
}
```

- `magery` and `magelvl` decide who can cast the spell: the Mage or the Priest school, at magic level 3.
- The spell copies blur, a stock self buff, with its effect zeroed, as [the weapon enchants](weapon-enchants.md#1-a-spell-that-holds-a-slot) explain.

- The shops are Jorah's two in the Blue Tower. A shop has 20 slots, and Silvermere's own spell shops (9 and 32) are full of the game's own scrolls. Adding an item to a full shop stops the server's start, so check that the shop has a free slot first.

## 3. The effect

```lua
local INVISIBILITY, MERCY = sm.id.spell('invisibility'), sm.id.spell('mercy')

function M.unseen(p)
  return p:has_spell(INVISIBILITY) ~= nil or p:has_spell(MERCY) ~= nil
end

sm.on('monster_choice', function(m, p)
  if M.unseen(p) then return -S.draw end
  return 0
end)
```

A monster picks its target by walking the players it sees, rolling for each one: under 50 (less 5 for each monster already on them) and it attacks. `monster_choice` adds its return value to that 50, so −25 halves the caster's chance.

When no roll succeeds, the monster attacks the last player it saw. That's why a caster who is alone is still attacked: the spell sends monsters to someone else, but only when there's someone else to send them to.

## 4. Testing it

[`abilities/spells/invisibility/tests/spells.rs`](https://github.com/jyurkiw/silvermere-modules/blob/main/abilities/spells/invisibility/tests/spells.rs) checks:

- the spells, their scrolls and shops, and that only Mages and Priests can cast them;
- casting them and wearing off with their own lines;
- the roll for the caster halved, and the setting changing how much, or refused when out of range;
- over many fights, a monster's first pick going to the other player more often;
- a caster alone still attacked.
