# silvermere-modules

[silvermere](https://github.com/jnfisher/silvermere) is a MajorMUD server. Its Lua fork, [silvermere-lua](https://github.com/jyurkiw/silvermere-lua), loads Lua 5.4 scripts that add classes, items, shops, spells and text to the world. The scripts also hook into the game: commands, combat, casting, equipment, loot and pets.

[silvermere-modules](https://github.com/jyurkiw/silvermere-modules) is a collection of those scripts, grouped into **packs**:

| Pack | What it adds |
|---|---|
| `war-mage` | The War Mage, a Battle-Mage who drives a spell through the weapon in hand (Spellstrike). |
| `armsman` | The Armsman: five tactics and five maneuvers. |
| `armsman-weapons` | Throwing weapons, the shops that sell them, and three named weapons. |
| `pets` | A monster of your own that follows you and fights beside you. |
| `warden` | The Warden, a fighter who tames beasts and fights beside them. |
| `warlock_weapon_enchants` | Six self buffs on the Warlock's weapon that feed the Warlock's attack spells. |
| `invisibility` | Invisibility (Mages) and Mercy (Priests): monsters look past the caster. |

This site has two parts:

- **Documentation:** what a pack is, the Lua environment scripts run in, every hook, how packs are tested, and `smt`, the tool for looking at and changing a world's database. The full reference for the scripting API is silvermere-lua's [scripting.md](https://github.com/jyurkiw/silvermere-lua/blob/scripts/cast-rolled/docs/scripting.md). These pages summarize it and link to it.
- **Tutorials:** how each pack here was built, step by step, as a guide to writing your own. They are added as packs are built, so they cover what exists and nothing planned.

> **Which silvermere-lua?** The packs use scripting features from silvermere-lua's open pull requests #2–#24 (owned monsters, pack settings, spell definitions, and more). Until those are merged into its `main`, the packs and these pages follow its `scripts/cast-rolled` branch.
