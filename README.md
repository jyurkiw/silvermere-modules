# silvermere-modules

Lua script packs for [silvermere](https://github.com/jnfisher/silvermere), the MajorMUD server: new classes, items and the rules that go with them. They need silvermere's Lua scripting, from [jyurkiw/silvermere-lua](https://github.com/jyurkiw/silvermere-lua): its `main` or later, which has the `cast` and `swing` hooks the packs use.

| Pack | What it adds |
|---|---|
| [war-mage](war-mage) | The War Mage: a Battle-Mage who drives a spell through the weapon in hand (Spellstrike). No shield. Needs `help-format`. |
| [armsman](armsman) | The Armsman: five tactics and five maneuvers (strike, kick, stomp, throw, sweep). Needs `armsman-weapons` and `help-format`. |
| [armsman-weapons](armsman-weapons) | Throwing weapons and the shops that sell them, the Black Steel Chakram, Mjolnir and the Incineration Gavel, and the stock weapons tagged for throwing. |
| [pets](pets) | Pets: a monster of your own that follows you and fights beside you, kept across logoffs, with a bonus when it's weaker than you. Other packs give the pets (the Warden tames them). Needs silvermere-lua's owned monsters and pack settings (its PRs #2-#13, not yet on `main`). |
| [warden](warden) | The Warden: a fighter who tames the beasts around it (`tame`) and fights beside them. Two-handed and ranged weapons; armour from leather up to scale as it levels. Needs `pets` and `help-format`, and silvermere-lua's PRs #2-#16. |
| [warlock_weapon_enchants](warlock_weapon_enchants) | Warlock weapon enchants: self buffs on the Warlock's weapon that add to each blow or build stacks with them, and feed the Warlock's attack spells. Flametongue (frost jet), Shock Strike (lightning bolt), Shining Strike (sunbolt), Athame (eldritch bolt), Accretion Blade (meteor swarm) and Wyrmtongue (dragonfire). Needs silvermere-lua's PRs #2-#24. |
| [sohei](sohei) | The Sohei (Warrior Monk): a Kai fighter in scale who swings a two-handed staff or club for heavy crits, with thirteen forms (the Ways of the Bull, the Meteor, the Hungry Ghost, the Typhoon ...), the Jade Ring Armoury above Colin's Maces and a Traveling Wagon near the Blue Tower. Needs `commons` and `help-format`. |
| [kensei](kensei) | The Kensei (Sword Saint): a duelist with one blade (one-handed blades and the Newhaven club, leather armour) who spends Kai on fifteen jutsu, listed by `jutsu`; the Mongoose jutsu dart into the next room to strike and back (`mongoose <direction> [foe]`). Four new swords sold in Kurogane's Forge, west of Helfgrim's Blades. Needs `commons` and `help-format`, and silvermere-lua's PR #61. |
| [help-format](help-format) | A library for other packs: `class_help` lays out a class's HELP topic in the stock box (name and EXP, description, stats, abilities), and its parts build other boxes. |
| [commons](commons) | A library for other packs: the shared helpers over silvermere's hooks and calls (`sm.require('packs.commons.commons')`, `depends = ["commons"]`). `commons.combat` has lucky crits and sure blows, on the roll hooks; `commons.walk` has walks with `'random'`, `on_done` and the hand-over from a blow, and `way_back`; `commons.powers` lists the spellbook as the stock list does, under a pack's name for it. Installed alone it changes nothing. |
| [invisibility](invisibility) | Invisibility (Mages) and Mercy (Priests): free level 14 self spells that make monsters half as likely to pick the caster, so they go for someone else in the room. Needs silvermere-lua's PRs #2-#24. |
| [newhaven-arena](newhaven-arena) | The Newhaven arena rebuilt from room hooks: the level caps (3 and 1) and the spawns while players outnumber the monsters, with no Arena room type. Needs silvermere-lua's PRs #31-#32. |
| [debugger](debugger) | Debug feeds: packs register feeds and log to them through `sm.require('packs.debugger.debugger')`; operators subscribe per character. Needs silvermere-lua's PRs #64-#67. |
| [sysop-tools](sysop-tools) | Commands for operators (the sysop or a game operator): `#room` shows the map and room number you stand in. Needs silvermere-lua's PR #38. |
| [old-trade-road](old-trade-road) | A new zone west of the city, started: room 1/47 becomes the Western Gate, and the Old Trade Road begins on a new map (18). Needs silvermere-lua's new rooms and maps. |
| [rng_guard](rng_guard) | RNG_guard: every pack's scripts draw from a random stream of their own, so mods never take the numbers the stock game would have used, and a seeded server (`game.rng_seed`) gives the stock game the same numbers with mods or without. Install it to turn it on, remove it to turn it off; its `seed` setting makes the scripts' stream repeat. Needs silvermere-lua's `silvermere_rng_guard` (the server's `rng_guard` feature, on by default). |

Each pack's design notes are in its `design/` folder.

**Documentation and tutorials:** <https://jyurkiw.github.io/silvermere-modules/> (built from `book/`). They cover the packs, the Lua environment, every hook, how packs are tested, and how each pack here was built.

## Installing

Once silvermere can install packs (see silvermere-lua's `design/script-packs.md`):

```bash
silvermere scripts install jyurkiw/silvermere-modules:armsman
silvermere scripts install jyurkiw/silvermere-modules:war-mage
```

Until then, copy a pack's `.lua` files into the server's `scripts/` folder, set `scripts.enabled = true` in `silvermere.toml`, and run `silvermere scripts check`.

## Testing

Each pack keeps its tests in its own `tests/` folder. They run against silvermere-lua's engine and the fixture worlds its own tests use (`silvermere-testkit::fixtures`), as one test binary listed in `tests/packs.rs`:

```bash
cargo test
```

`Cargo.toml` pins silvermere-lua's crates to its `main` branch, and `Cargo.lock` to a commit; `cargo update` moves to the branch's newest. To test against a local checkout of silvermere-lua instead, add this to `.cargo/config.toml` (not committed):

```toml
[patch."https://github.com/jyurkiw/silvermere-lua"]
silvermere-engine = { path = "../silvermere-lua/crates/silvermere-engine" }
silvermere-rules = { path = "../silvermere-lua/crates/silvermere-rules" }
silvermere-script = { path = "../silvermere-lua/crates/silvermere-script" }
silvermere-testkit = { path = "../silvermere-lua/crates/silvermere-testkit" }
silvermere-types = { path = "../silvermere-lua/crates/silvermere-types" }
```

A new test file goes in the list in `tests/packs.rs`. The tests need no stock game files: the fixtures are records built in code.

## Layout

Each pack is a folder with a `pack.toml`:

```toml
name = "armsman"
version = "0.1.0"
description = "The Armsman: tactics and maneuvers"
requires = ">=1"               # the silvermere script API version
depends = ["armsman-weapons"]  # other packs it needs
```
