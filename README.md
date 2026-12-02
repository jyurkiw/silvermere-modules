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

These packs need silvermere-lua's `main`, which has the `cast` and `swing` hooks they use. Their tests move here with a test crate; until then they live in silvermere-lua's history (`lua/12-war-mage`, `lua/13-armsman`, `lua/16-swing-cast-hooks`).

## Layout

Each pack is a folder with a `pack.toml`:

```toml
name = "armsman"
version = "0.1.0"
description = "The Armsman: tactics and maneuvers"
requires = ">=1"               # the silvermere script API version
depends = ["armsman-weapons"]  # other packs it needs
```
