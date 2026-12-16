# Items, shops and a treasure chest: armsman_weapons

`armsman_weapons` adds items and puts them in the world: throwing weapons in the shops, three named weapons, and a rare drop from the stock treasure chests. It has no hooks of its own beyond two text clauses. It's mostly definitions.

You'll use:

- `sm.define.item`: new items copied from stock ones, and tags on stock items
- `sm.define.shop`: selling them
- `sm.define.text`: changing a stock text block (a treasure chest's table)
- `sm.clause`: Lua called from a text block
- `p:give` and limited items

The script is [`items/armsman_weapons/armsman_weapons.lua`](https://github.com/jyurkiw/silvermere-modules/blob/main/items/armsman_weapons/armsman_weapons.lua).

## 1. A new item from a stock one

The throwing axe, written out as one plain call:

```lua
sm.define.item{
  id = 'throwing_axe', like = 75, name = 'throwing axe',
  weapon_type = 'OneHandSharp', mindmg = 2, maxdmg = 10, speed = 1050,
  strreq = 40, weight = 75,
  abilities = { { name = 'BackstabMin', value = -15 } },
  tags = { 'thrown' },
  desc = { 'A light axe with a curved haft, balanced to spin true.' },
}
```

- `like = 75` starts the new item as a copy of stock item 75, a hatchet. It gets everything the fields here don't set: its type, hit verbs and the rest.
- `abilities` is the item's ability list, by name. `MinLevel` sets the level needed, `Magical` makes it magical, and `BackstabMin` changes backstab damage.
- `tags` are labels for scripts. The Armsman's THROW looks for `thrown`.

There are a dozen throwing weapons, so the pack wraps the definition in a function that turns its short fields into the item's fields and abilities:

```lua
local DAGGER, MACE, HATCHET = 68, 87, 75

local function throwing(t)
  t.tags = t.tags or {}
  t.tags[#t.tags + 1] = 'thrown'
  local abilities = t.abilities or {}
  if t.level then abilities[#abilities + 1] = { name = 'MinLevel', value = t.level } end
  if t.bs_min then abilities[#abilities + 1] = { name = 'BackstabMin', value = t.bs_min } end
  if t.bs_max then abilities[#abilities + 1] = { name = 'BackstabMax', value = t.bs_max } end
  if t.magical then abilities[#abilities + 1] = { name = 'Magical', value = t.magical } end
  sm.define.item{
    id = t.id, like = t.like, name = t.name, desc = t.desc,
    weapon_type = t.type, mindmg = t.min, maxdmg = t.max, speed = t.speed,
    strreq = t.str, accuracy = t.acc, weight = t.enc, limit = t.limit,
    abilities = abilities, tags = t.tags,
  }
end

throwing{ id = 'glowing_throwing_dagger', name = 'glowing throwing dagger', like = DAGGER,
  type = 'OneHandSharp', min = 3, max = 9, speed = 900, str = 10, acc = 5, enc = 40,
  level = 10, magical = 1, bs_min = -10, desc = { 'A throwing dagger whose blade gives off a faint light.' } }
```

## 2. Limited items

Mjolnir and the Incineration Gavel are limited: only so many copies may exist in the world at once.

```lua
throwing{ id = 'mjolnir', name = 'Mjolnir', like = MACE, type = 'OneHandBlunt',
  min = 12, max = 28, speed = 2400, str = 80, level = 50, limit = 1,
  magical = 5, tags = { 'mjolnir' }, desc = { '...' } }
```

`limit = 1` means one copy. The game tracks who holds it. A give with no copy free gets nothing.

## 3. Tagging stock items

Some stock weapons are already made for throwing. `change` edits a record that's in the world. Only the fields given change, so this adds the tag and nothing else:

```lua
for _, n in ipairs({ 926, 1467, 1202, 1203, 1204, 798, 1586, 1190, 1191, 1082, 1252 }) do
  sm.define.item{ change = n, tags = { 'thrown' } }
end
```

## 4. Shops

`sm.define.shop{ change = n, items = {...} }` adds items to a stock shop's free slots. The shop keeps its own stock.

```lua
local function sell(shop, ids)
  local items = {}
  for i, id in ipairs(ids) do items[i] = sm.id.item(id) end
  sm.define.shop{ change = shop, items = items }
end

sell(5, { 'throwing_dagger' })        -- Helfgrim's Blades
sell(10, { 'throwing_axe' })          -- Thuluk's Marvelous Axes
sell(167, { 'glowing_throwing_dagger', 'glowing_throwing_axe', 'mithril_throwing_spike' })
```

`sm.id.item('throwing_dagger')` gives the number the pack's item was given.

To find a shop's number, and what it sells already, use `smt`: `smt item search dagger` lists every shop selling a dagger and where it stands. See [smt](../docs/smt.md).

## 5. A treasure chest

Stock treasure chests hand out their loot through **text blocks**, small scripts of numbered lines. A chest rolls 1–100 and runs the first line whose number is at least the roll:

```text
40:message 1434:giveitem 1503
50:message 1429:giveitem 1658
```

To put the Gavel in a chest at 1%, the pack replaces block 9467 with the same lines plus one new band. That band hands off to Lua:

```lua
sm.define.text{ replace = 9467, text = table.concat({
  '10:message 1434:giveitem 1436',
  -- ...
  '40:message 1434:giveitem 1503',
  '41:message 1434:lua gavel_or_potion',     -- the new band: a roll of 41
  '50:message 1429:giveitem 1658',
  -- ...
}, '\n') .. '\n' }
```

`replace` swaps the block's whole text, so the stock lines are written out again around the new one.

## 6. Lua from a text block

`lua gavel_or_potion` calls the clause of that name:

```lua
sm.clause('gavel_or_potion', function(p)
  if p:give(sm.id.item('incineration_gavel')) == 'none' then
    p:give(1658)
  end
end)
```

`p:give` returns `'pack'`, `'floor'` (the pack was full), or `'none'` for a limited item with no copy free. When both Gavels are out in the world, the band gives the yellow potion it replaced instead.

## 7. Testing it

[`items/armsman_weapons/tests/definitions.rs`](https://github.com/jyurkiw/silvermere-modules/blob/main/items/armsman_weapons/tests/definitions.rs) loads the script and checks what it defines:

- each item's fields, abilities and tags;
- the shops' new stock;
- the replaced text blocks, line by line against the stock ones.
