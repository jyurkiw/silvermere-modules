# silvermere-modules

Lua script packs for [silvermere](https://github.com/jnfisher/silvermere), the MajorMUD server: new classes, items and the rules that go with them. They need silvermere's Lua scripting, from [jyurkiw/silvermere-lua](https://github.com/jyurkiw/silvermere-lua).

| Pack | What it adds |
|---|---|
| [war-mage](war-mage) | The War Mage: a Battle-Mage who drives a spell through the weapon in hand (Spellstrike). No shield. |
| [armsman](armsman) | The Armsman: five tactics and five maneuvers (strike, kick, stomp, throw, sweep). Needs `armsman-weapons`. |
| [armsman-weapons](armsman-weapons) | Throwing weapons and the shops that sell them, the Black Steel Chakram, Mjolnir and the Incineration Gavel, and the stock weapons tagged for throwing. |

Each pack's design notes are in its `design/` folder.

## Installing

Once silvermere can install packs (see silvermere-lua's `design/script-packs.md`):

```bash
silvermere scripts install jyurkiw/silvermere-modules:armsman
silvermere scripts install jyurkiw/silvermere-modules:war-mage
```

Until then, copy a pack's `.lua` files into the server's `scripts/` folder, set `scripts.enabled = true` in `silvermere.toml`, and run `silvermere scripts check`.

## Status

These packs need silvermere-lua's `main`, which has the `cast` and `swing` hooks they use. Each pack's `tests/` folder holds its tests, written against silvermere-lua's own test fixtures (the combat and casting worlds). They don't build here yet: that needs a test crate that depends on silvermere-lua, with those fixtures shared.

## Layout

Each pack is a folder with a `pack.toml`:

```toml
name = "armsman"
version = "0.1.0"
description = "The Armsman: tactics and maneuvers"
requires = ">=1"               # the silvermere script API version
depends = ["armsman-weapons"]  # other packs it needs
```
