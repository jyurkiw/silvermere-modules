---
name: silvermere-class-design
description: Turn rough Silvermere class ideas into a design doc in silvermere-modules (`<pack>/design/<class>.md`), including new gear balanced against the stock items, shops and rooms, and the first powers. Use when the user describes a new class, a variant of an existing one (a cousin of the mystic, ninja, warrior, ...), new weapons or armour for it, or asks to "get class ideas down" — before any pack code is written.
---

# Designing a Silvermere class

A design doc comes before a pack. It records what the user asked for, the numbers that make
it work, and the open questions, so the pack can be built (see `silvermere-class-pack`)
without asking again.

## Where it goes

- A new pack folder under `classes/`, named for the class with underscores: `classes/kensei/design/kensei.md`,
  `classes/war_mage/design/war_mage.md`. No `pack.toml` or Lua until the build starts.
- Look at the docs beside it for the house style: `classes/armsman/design/Armsman.md` (the user's
  own first-draft style), `classes/warden/design/warden.md`, `classes/war_mage/design/war_mage.md`, and the
  newest ones, `classes/kensei/` and `classes/sohei/`.

## What a doc holds

1. **The pitch:** a paragraph of who the class is, and which stock classes it's a cousin of.
2. **The class record:** HP per level, experience %, magic (school and level, or none),
   combat (fighting 1-5), weapons, armour (and armour by level, if it steps up), abilities
   such as stealth, crit, dodge, backstab.
3. **Gear rules the record can't say:** weapon types only, no shield, armour by level,
   one named exception (an item number). These become `can_use` hooks.
4. **Commands and powers:** each power's level, cost (mana, Ki, ...), duration, effect and
   cooldown, in numbers. Aliases (`jutsu`/`jut` for `powers`) and what the stock command
   still does.
5. **Items:** each new item with the stock item it's `like`, and its stats, price and
   abilities, in a table.
6. **Shops and rooms:** the shop's room (map/room), its exits both ways, and a short
   description written fresh.
7. **Open questions:** anything the user didn't settle, as questions, not silent choices.

Keep the user's own wording for every rule they gave. Where you change one (a number that
breaks balance), say so in the doc and why.

## Balancing gear against stock

The user's specs are often "like X, +1 min, x3 price". Check them against the stock items
before writing them down:

```python
import sqlite3
db = sqlite3.connect('file:E:/Repos/silvermere-lua/data/silvermere.db?mode=ro', uri=True)
cols = 'number, name, mindmg, maxdmg, speed, accuracy, strreq, cost, wpntype, level'
for row in db.execute(f'select {cols} from items where name like ?', ('%sword%',)):
    print(row)
# abilities (BackstabMin, Critical, MinLevel, class limits): item_abilities, item_classes
# shops: shop_items joined to shops; rooms: rooms and room_exits by map and number
```

- **Compare on what matters to the class:** average damage, damage per energy
  (`(min+max)/2 / speed * 1000`), accuracy, crit, backstab (`BackstabMin`/`BackstabMax`)
  for stealth classes, the level needed, the price.
- **A named weapon must stay best in its slot** (the katana among swords, the ninjato for
  ninja backstabs). If a new item beats it, cut it down, and cascade the cut through the
  cheaper items so price still buys power. Show the comparison table in the doc.
- **Prices** are in copper in the database (`cost`); say what currency you write them in.
- `smt item search <name>` (see `book/src/docs/smt.md`) shows the same, with the shops.

## Rules

- **Write all descriptions new.** Never paste stock room, item or help text into the doc,
  even to describe a change. Name a stock room by its number and a few words of its name.
- **The database is read-only.** Open it with `?mode=ro`; never write to it or commit it.
- **Don't invent engine features.** If a power needs something the Lua API can't do
  (check silvermere-lua's `docs/scripting.md` and `book/src/docs/hooks.md`), write it down as
  an engine hook the build will need (see `silvermere-engine-hook`).
- Don't commit or push the doc unless the user asks.
