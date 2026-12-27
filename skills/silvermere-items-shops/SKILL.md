---
name: silvermere-items-shops
description: Add or change Silvermere items and shops in a Lua pack — sm.define.item copied from a stock item (like), tags and changes on stock items (change), limited items, shop stock, treasure-chest text blocks and lua clauses. Use when a pack needs new weapons, armour, scrolls or other items, needs them sold somewhere, or changes what a chest or text block gives.
---

# Items and shops

A pack that is mainly items and the shops that sell them goes in `items/`
(`items/armsman_weapons`). Items a class or an ability needs can stay in that pack, as the
Kensei's swords do.

Read first: `book/src/tutorials/armsman-weapons.md` (the whole pattern) and
`book/src/tutorials/weapon-enchants.md` (a spell's scroll and where it's sold). The fields
each definition takes are in silvermere-lua's `docs/scripting.md#definitions`.

## A new item

```lua
sm.define.item{
  id = 'kodachi', like = SHORTSWORD, name = 'kodachi',
  mindmg = 4, maxdmg = 11, speed = 1200, cost = 90, currency = 'Gold',
  abilities = { { name = 'BackstabMin', value = -3 }, { name = 'MinLevel', value = 5 } },
  tags = { 'japanese' },
  desc = { 'A short, slightly curved blade ...' },   -- up to 6 lines, written new
}
```

- `like = n` copies stock item `n` (type, verbs, everything not given). Find it with
  `sm.stock.item('short sword')` or by number. Prefer `like` over spelling out every field.
- `abilities` by name: `MinLevel`, `Magical`, `BackstabMin`, `BackstabMax`, `Critical`, ...
- `cost` is in `currency` (`Copper` ... `Runic`); the database stores copper.
- `classes` limits who may use it (as stock Ninja-only items are).
- `limit = n`: only n copies in the world. `p:give` returns `'none'` when none is free.
- `tags` are labels for scripts (`sm.item(n):has_tag('thrown')`). Use a tag, not a list of
  item numbers, when another pack must recognise the items.
- **As JSON:** the same fields in `items/<id>.json`, one file an item, read by the server
  directly and before the pack's Lua (`armsman_weapons/items/`). A pack's own shops and trainers may be JSON too (`shops/<id>.json`,
  `trainers/<id>.json`: `zones/old_trade_road/shops/`), and Lua gets their numbers with
  `sm.id.item`, `sm.id.shop` and `sm.id.trainer`. Changes to stock items and shops stay in Lua.

## Changing a stock item

`sm.define.item{ change = 926, tags = { 'thrown' } }` changes only the fields given. Use it
for tags and small number changes; never restate the stock record.

## Shops

```lua
sm.define.shop{ change = 5, items = { sm.id.item('kodachi'), sm.id.item('tanto') } }
```

- `change` adds to a stock shop's free slots. Find the shop number and its current stock with
  `smt item search <item>` or the read-only DB (`shops`, `shop_items`).
- **A new shop in a new room:** define the shop, then the room with the shop on it
  (`silvermere-rooms-zones`). Check the field names in `docs/scripting.md` first.
- A shop has a fixed number of slots; a test should check the new items are actually
  listed.

## Treasure and text blocks

- A chest runs a text block: lines `roll:clause:clause`, the first line whose number is at least
  the 1-100 roll.
- `sm.define.text{ replace = 9467, text = ... }` swaps the whole block, so the stock lines are
  written out again around the new band. That's code-like data, not prose.
- `lua name` in a line calls `sm.clause('name', function(p) ... end)`; return `false` to stop
  the line. Use it for "the limited item, or the old prize if none is free".

## Balance

- Compare new gear with the stock items it sits beside (damage per energy, accuracy, crit,
  backstab, level, price) and with the named item that must stay best. Show the numbers in
  the design doc (`silvermere-class-design` has the query).
- Class-limited items: the item's `classes` field (stock keeps these in `item_classes`).
  A rule by level or by the player's state is a `can_use` hook instead.

## Tests

Load the pack's definitions and check each item's fields, abilities and tags, and each shop's
new stock (`items/armsman_weapons/tests/definitions.rs`). Test worlds need stand-ins for every stock
record the pack copies or changes: `like = 75` needs an item 75 in the fixture.
