---
name: silvermere-class-pack
description: Build a Silvermere class as a Lua pack in silvermere-modules — pack.toml, sm.define.class, its HELP topic through help_format, gear rules with can_use, class commands and powers, settings — from its design doc. Use when implementing or changing a class pack (war_mage, armsman, warden, kensei, sohei, ...), adding a class command or power, or changing what a class may wield or wear.
---

# Building a class pack

Read first: the class's `design/*.md`, `book/src/tutorials/war-mage.md` (a whole class in
one file) and `book/src/tutorials/warden.md` (settings, another pack, gear by level). For
combat rules see `silvermere-combat-scripting`; for tests `silvermere-pack-testing`.

## The files

```text
classes/<pack>/      # underscores in the name: war_mage, smoke_binder
├── pack.toml        # name = the folder, version, description, requires = ">=1", depends, [settings]
├── <pack>.lua       # every *.lua loads, in path order; return the pack's table M
├── design/          # the design docs (not loaded)
└── tests/           # Rust tests (not loaded), listed in tests/packs.rs
```

Every class depends on `help_format` (its help box); add `pets` and so on as needed. Give each
dependency its `source`: the installer looks only beside the pack (in `classes/`) for a plain
name, and the libraries are in other folders:

```toml
depends = [
  { name = "help_format", source = "jyurkiw/silvermere-modules:tools/help_format" },
]
```

## Steps

1. **The class record.** `sm.define.class{ id, number, name, hp, exp, magic, fighting,
   weapons, armour, abilities, titles }`. Pin `number` (War Mage is 16): characters store
   classes by number, so it must never move. Check which numbers the other packs pinned.
2. **The help topic.** `help/<id>.json` with `words`, `"about": { "class": "<id>" }` and a
   `page` (`title`, `text` paragraphs, `abilities`). `help_format` lays it out, and takes the
   numbers from the class record: use `stats` only for what the record can't say (the Warden's
   armour by level). Add the class's other words (`Armsmen Armsman`). Other topics of the
   class (a list of its powers) are help records with a `text` and the same `about`; only one
   that quotes a setting needs `sm.define.help` in Lua.
3. **Gear rules** the record can't say, in `can_use(p, item, how)`: return `false` for the
   stock refusal, a string for your own line, nothing to leave it to the game. Typical: no
   shield (`sm.item(item).worn == 'OffHand'`), weapon types only (`sm.item(item).weapon_type`), armour by level,
   a named exception by item number. Use the item's tags (`it:has_tag('thrown')`) for
   anything another pack defines.
4. **Settings** for every number a sysop might tune: cooldowns, costs, chances, lines the
   player is told. Read them once at load with `sm.settings()`, and `error('pack: settings.x
   must be ...', 0)` on a bad value so it fails at start, not mid-fight.
5. **Commands.** `sm.command{ word, min, allow, run }`; `allow = is_<class>` keeps it to
   the class. `run` returns `true` when it handled the line, `false` to let the stock command
   have it. Make one function that builds a family of commands (the Armsman's `maneuver()`),
   not five copies.
   - **An alias** of a stock command (`jutsu`/`jut` for `powers`): a command can only answer
     or pass. If the alias must run the stock command and the API has no way to, that's an
     engine hook (`silvermere-engine-hook`).
   - **Watching a stock command** without taking it over: do the work in `allow`, return
     `false` (War Mage clearing `melee_only` on `cast`).
6. **Resources and state.**
   - `sm.session(p)`: this login only (cooldowns, a stance's round state).
   - `sm.saved(p)`: kept across logoffs (a chosen tactic). A read is a copy: assign it back or
     use `s:update(key, fn)`.
   - Reset what must reset in `login`, `equip_changed` (gear no longer fits) and
     `round_tick` (one-round state).
7. **Tell the player** every outcome, including refusals with how long to wait, and the
   room (`p:say_room`) for visible actions. Keep the lines in settings when the user may want
   to reword them.

## Patterns from the packs

- **Class check:** `local function is_x(p) return p.class == sm.id.class('x') end`. In
  combat hooks `att.class ~= nil` tells a player from a monster.
- **Keep numbers in plain functions on `M`** (`M.cast_cost`, `M.take_charge`) so tests can call
  them without a world.
- **Tables as data:** the tactics and maneuvers are tables of numbers and lines that the
  hooks read, not branches per name.
- **Using another pack:** `sm.require('packs.<pack>.<file>')` returns that file's table.

## Done means

- The class loads in a test world, and its help topic, gear rules and every command are tested
  (see `silvermere-pack-testing`).
- A README row, and a tutorial in `book/` if it shows something new (see `silvermere-pack-pr`).
- The design doc is updated where the build changed a decision.
