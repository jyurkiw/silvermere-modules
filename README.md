# silvermere-modules

Lua script packs for [silvermere](https://github.com/jnfisher/silvermere), the MajorMUD server: new classes, abilities, items, zones and the rules that go with them. They need silvermere's Lua scripting, from [jyurkiw/silvermere-lua](https://github.com/jyurkiw/silvermere-lua): its `main` or later, which has the `cast` and `swing` hooks the packs use.

**Documentation and tutorials:** <https://jyurkiw.github.io/silvermere-modules/> (built from `book/`). They cover the packs, the Lua environment, every hook, every function a pack can call, how packs are tested, and how each pack here was built.

What's built and what's planned: [ROADMAP.md](ROADMAP.md).

## Layout

Every pack lives in one of nine folders, by what it's mainly *for*:

| Folder | A pack goes here when it's mainly... |
|---|---|
| [`abilities`](abilities) | new spells, powers or other abilities for existing classes (`abilities/spells/...`) |
| [`classes`](classes) | a new class |
| [`items`](items) | items, and the shops that sell them |
| [`monsters`](monsters) | new monsters |
| [`quests`](quests) | quests |
| [`races`](races) | a new race |
| [`systems`](systems) | a game-wide rule, or a library other packs build on |
| [`tools`](tools) | something for operators or pack authors, not players |
| [`zones`](zones) | rooms and maps: a new area, or changes to an existing one |

A pack is a self-contained whole, so it often holds more than its folder's kind:
- **The Armsman** is in `classes`, though it also defines its tactics and maneuvers (abilities). Its throwing weapons and their shops are a pack of their own in `items`.
- **Warlock weapon enchants** is in `abilities`, because it exists for its new Warlock spells, though it also adds shops to sell them.

Put a pack where someone would look for its main thing. Use underscores in pack names (`war_mage`, not `war-mage`): the folder's name is the pack's name.

`skills/` holds agent skills for working here, `book/` the documentation, `reference/` the full function reference both the book's pages and the agents' files are written from ([how](reference/README.md)), `tests/` the test binary every pack's tests run in, and `tools/zonemap.py` draws a zone before you write it.

## The packs

Each pack's design notes are in its `design/` folder. A pack lists the packs it needs as `depends` in its `pack.toml`, and `scripts install` brings them along.

### Abilities

| Pack | What it adds |
|---|---|
| [warlock_weapon_enchants](abilities/spells/warlock_weapon_enchants) | Warlock weapon enchants: self buffs on the Warlock's weapon that add to each blow or build stacks with them, and feed the Warlock's attack spells. Flametongue (frost jet), Shock Strike (lightning bolt), Shining Strike (sunbolt), Athame (eldritch bolt), Accretion Blade (meteor swarm) and Wyrmtongue (dragonfire). Needs silvermere-lua's PRs #2-#24. |
| [invisibility](abilities/spells/invisibility) | Invisibility (Mages) and Mercy (Priests): free level 14 self spells that make monsters half as likely to pick the caster, so they go for someone else in the room. Needs silvermere-lua's PRs #2-#24. |
| [default_meditate](abilities/default_meditate) | Resting gives casters mana as well as hit points: on top of the usual tick every 30 seconds, a smaller one every 21 seconds while they rest, half the usual tick unless `rest_pct` says otherwise. Every stock casting class and the War Mage; Kai classes rest as before. |

### Classes

| Pack | What it adds |
|---|---|
| [armsman](classes/armsman) | The Armsman: five tactics and five maneuvers (strike, kick, stomp, throw, sweep). Needs `armsman_weapons` and `help_format`. |
| [kensei](classes/kensei) | The Kensei (Sword Saint): a duelist with one blade (one-handed blades and the Newhaven club, leather armour) who spends Kai on fifteen jutsu, listed by `jutsu`; the Mongoose jutsu dart into the next room to strike and back (`mongoose <direction> [foe]`). Four new swords sold in Kurogane's Forge, west of Helfgrim's Blades. Needs `commons` and `help_format`, and silvermere-lua's PR #61. |
| [sohei](classes/sohei) | The Sohei (Warrior Monk): a Kai fighter in scale who swings a two-handed staff or club for heavy crits, with thirteen forms (the Ways of the Bull, the Meteor, the Hungry Ghost, the Typhoon ...), the Jade Ring Armoury above Colin's Maces and a Traveling Wagon near the Blue Tower. Needs `commons` and `help_format`. |
| [war_mage](classes/war_mage) | The War Mage: a Battle-Mage who drives a spell through the weapon in hand (Spellstrike). No shield. Needs `help_format`. |
| [warden](classes/warden) | The Warden: a fighter who tames the beasts around it (`tame`) and fights beside them. Two-handed and ranged weapons; armour from leather up to scale as it levels. Needs `pets` and `help_format`, and silvermere-lua's PRs #2-#16. |

Designs only, not packs yet (no `pack.toml`): [necromancer](classes/necromancer), [smoke_binder](classes/smoke_binder) and [warlord](classes/warlord).

### Items

| Pack | What it adds |
|---|---|
| [armsman_weapons](items/armsman_weapons) | Throwing weapons and the shops that sell them, the Black Steel Chakram, Mjolnir and the Incineration Gavel, and the stock weapons tagged for throwing. |

### Races

| Pack | What it adds |
|---|---|
| [half_dwarf](races/half_dwarf) | The Half-dwarves: a people of the far north, stronger than Humans and as hardy as Dwarves. Carries 10% more, resists cold, suffers from fire; +20% experience. Needs `commons` and `help_format`. |

### Monsters and quests

None yet.

### Systems

| Pack | What it adds |
|---|---|
| [commons](systems/commons) | A library for other packs: the shared helpers over silvermere's hooks and calls (`sm.require('packs.commons.commons')`). `commons.combat` has lucky crits and sure blows, on the roll hooks; `commons.walk` has walks with `'random'`, `on_done` and the hand-over from a blow, and `way_back`; `commons.powers` lists the spellbook as the stock list does, under a pack's name for it; `commons.spawns` gives a room its own list of monsters, spawned each round while a player is there; `commons.rooms` lays out a zone's rooms as a graph of paths, branches, loops, single rooms, grids and polygons, `commons.monsters` builds a monster and its messages in one call, and `commons.races` has a pack's race count as a stock one in the game's text scripts ([README](systems/commons/README.md)). Installed alone it changes nothing. |
| [events](systems/events) | World events: things that happen on their own, in stages, over the game's long tick (30 seconds), for other packs to define. They start by the clock or by chance once players are on, go on after a restart, and always end. An event can send out bands of monsters that walk a route over several maps, and set kinds at war with each other, whose fights go on with nobody there. `SYS EVENTS` shows and runs them, and `#debug spawn event` tries one out. Needs `debugger`, and silvermere-lua's pull requests #143 to #150. |
| [pets](systems/pets) | Pets: a monster of your own that follows you and fights beside you, kept across logoffs, with a bonus when it's weaker than you. Other packs give the pets (the Warden tames them). Needs silvermere-lua's owned monsters and pack settings (its PRs #2-#13). |
| [quest_tracker](systems/quest_tracker) | Quests for quest packs: a pack defines its quests and kill objectives, the tracker counts kills for the players a quest credits and tells them their progress (`Orcs slain at the orc hole: 4/10`), and the pack starts, checks and finishes them and gives the rewards ([tutorial](book/src/tutorials/quests.md)). Keeps everything in its own pack tables, so it needs `[scripts.tables]` on PostgreSQL, and silvermere-lua's pack tables (its PRs #98-#112). |
| [realm](systems/realm) | What the zones past Fourways share: a zone drawn as text on one grid none of them can leave or overlap on, and a story told in quests with a person who gives and pays them. Installed alone it changes nothing. The zones' plan is [design/realm](design/realm). With commons and quest_tracker. |
| [renew_buffs](systems/renew_buffs) | Every buff can be cast again before it runs out. The stock game renews most, but the ones that raise a stat or maximum hit points (song of might) fail while they're still on and take the mana anyway; with this their time starts over, and the stat stays what one cast gives. Needs silvermere-lua's `c.renew` on the `cast` hook. |
| [rng_guard](systems/rng_guard) | RNG_guard: every pack's scripts draw from a random stream of their own, so mods never take the numbers the stock game would have used, and a seeded server (`game.rng_seed`) gives the stock game the same numbers with mods or without. Install it to turn it on, remove it to turn it off; its `seed` setting makes the scripts' stream repeat. Needs silvermere-lua's `silvermere_rng_guard` (the server's `rng_guard` feature, on by default). |

### Monsters

A zone's ordinary monsters, with what they drop and cast, in a pack of their own so that any zone can use them. A zone's bosses, its people and who comes with its events stay with it. Installed alone they put nothing in the world, and a zone's install brings its own.

| Pack | What it adds |
|---|---|
| [high_fells_monsters](monsters/high_fells_monsters) | The 38 ordinary monsters of the High Fells, levels 33 to 42. |
| [old_trade_road_monsters](monsters/old_trade_road_monsters) | The 31 ordinary monsters of the Old Trade Road. |
| [red_valley_monsters](monsters/red_valley_monsters) | The 36 ordinary monsters of the Red Valley, levels 10 to 16. Needs `commons`. |
| [royal_city_monsters](monsters/royal_city_monsters) | The 58 ordinary monsters of Highcrown, levels 26 to 34. |
| [sallow_mere_monsters](monsters/sallow_mere_monsters) | The 33 ordinary monsters of the Sallow Mere, levels 20 to 28. Needs `commons`. |
| [west_wood_monsters](monsters/west_wood_monsters) | The 31 ordinary monsters of the Shut Wood, levels 15 to 22. Needs `commons`. |
| [winter_march_monsters](monsters/winter_march_monsters) | The 44 ordinary monsters of the Winter March, levels 40 to 50. |

### Tools

| Pack | What it adds |
|---|---|
| [debugger](tools/debugger) | Debug feeds: packs register feeds and log to them through `sm.require('packs.debugger.debugger')`; operators subscribe per character. Needs silvermere-lua's PRs #64-#67. |
| [feedback](tools/feedback) | `#feedback <text>` for operators: notes what they typed, with the time, their character's name and the room they stand in, in the pack's own table. `#debug feedback` shows it, newest first ([README](tools/feedback/README.md)). Needs `debugger`, and pack tables on PostgreSQL. |
| [help_format](tools/help_format) | A library for other packs: it lays out the page a pack's `help/<id>.json` gives a race or a class in the stock box, with the numbers from the record itself. `class_help` does it from Lua, and its parts build other boxes. |
| [room_command](tools/room_command) | Commands for operators (the sysop or a game operator): `#room` shows the map and room number you stand in. Needs silvermere-lua's PR #38. |

[`tools/zonemap.py`](tools/zonemap.py) isn't a pack: it lays a zone's rooms out on a grid and draws them, so two rooms never land on one spot (`python tools/zonemap.py`).

[`tools/move_monster_ids.py`](tools/move_monster_ids.py) isn't one either. A server that had a zone before its monsters were a pack of their own (zones before 0.3.0, `old_trade_road` before 0.42.0) runs it once on its `ids.lock`, stopped and before updating, so characters keep what those monsters dropped.

### Zones

| Pack | What it adds |
|---|---|
| [high_fells](zones/high_fells) | The High Fells, past the gorge at the end of the old_trade_road's northwest road: levels 33 to 42, 717 rooms. There's no bridge, and the people who kept the stones, the giants who've got some of them and the dwarves who haven't answered since each know a piece of why. Twenty-four quests, nine bosses, three events. |
| [newhaven_arena](zones/newhaven_arena) | The Newhaven arena rebuilt from room hooks: the level caps (3 and 1) and the spawns while players outnumber the monsters, with no Arena room type. Needs silvermere-lua's PRs #31-#32. |
| [old_trade_road](zones/old_trade_road) | A new zone west of the city, started: room 1/47 becomes the Western Gate, and the Old Trade Road begins on a new map (18), its rooms in JSON (`areas/`), all but the corn maze's. Off it, the hidden warmage camp: Old Forde sends you to see the engineer on the Western Bridge is all right (ASK FORDE ERRAND), which ends in a fight with orcs, a report to the commander and a knighting ([design](zones/old_trade_road/design/forde_quest.md)), and Captain Janus pays a standing bounty on the black horse emblems the orc hole's monsters drop (ASK JANUS EMBLEMS, TURN IN EMBLEMS). In the ruined farmstead's fenced field the Old Bull wanders about running down goblin camps, tribesmen, huntsmen and rustlers ([design](zones/old_trade_road/design/bull_yard.md)). The undead keep the farmhouse's bedrooms, the barn has a hay loft to jump out of, and a goblin warlock on a giant cane toad holds the middle of the pond, a boss for about level 8 ([design](zones/old_trade_road/design/farm.md)). GO HOLE from the orc hole leads down to the shadowy shrine and the orc war-shaman, a boss for 4 to 5 characters of about level 12 whose chain lightning leaps from player to player ([tutorial](book/src/tutorials/war-shaman.md)); Janus pays for his head (TURN IN HEAD). Past the orc hole the road goes on 13 rooms to a gorge, crossed on the way by the old goatpath: 36 rooms of orcs and goblins for characters above level 10. The merchants' new bridge goes over the gorge, and 60 more rooms of road, harder the further you go, lead to Fourways, a trade post under siege, with a wizard's tower that sells better weapons and trains levels 15 to 30, and six more roads out of it that all stop short ([design](zones/old_trade_road/design/trade_town.md)). Every 13 to 21 hours a merchants' caravan sets out from there for the park in Silvermere, and with no help about two in three are lost on the way (`#debug spawn event trade_caravan` starts one). A wagon that gets there is a shop for an hour, with one each of 5 or 10 things. The royal army's camp of 14 rooms stands north of room 28 ([design](zones/old_trade_road/design/army_camp.md)). The raid on Silvermere, a world event, comes down it, for the sheriff and the mayor in the bank. It starts only when a sysop asks, with `#debug spawn event raid` ([design](zones/old_trade_road/design/raid.md)). East of the farm is the corn maze, grown again every 6 server starts (`maze_rebuild_starts`) or when a sysop asks for it with SYS OTR REBUILD CORN-MAZE. A drunken Bull staggers about in it, leaving hidden paths behind him; the athame he drops opens the heart, where a goblin war-shaman keeps a chest ([tutorial](book/src/tutorials/corn-maze.md), [design](zones/old_trade_road/design/corn_maze.md)). At its near corner the ghost of a little girl asks for her family's bones, five steps through the whole farm (GREET GIRL, ASK GIRL HELP); the last needs rotten corn cut with a sickle, and the Bull follows the tracks of whoever carries it ([design](zones/old_trade_road/design/ghost_quest.md)). It's kept in the pack's own tables, so installing or updating the pack needs `--admin-url` (or `--print-sql`) the first time. Needs `commons`, `events` and `quest_tracker`, pack tables on PostgreSQL, and silvermere-lua's new rooms and maps, `medium_tick`, wild monsters' fights, scripts on exits and stores read at load. |
| [red_valley](zones/red_valley) | The Red Valley, levels 10 to 16, off the end of Fourways' southeast road: 592 rooms in six sub-zones behind a landslide, from the diggers' camp and a village buried to its eaves to a manor that's still being run with nobody alive in it. A story of ten quests that starts at Tam Corrie (ASK CORRIE WORK), and the level 11 training: Aldous Pell trains anybody who brings him his three silver stars (ASK PELL STARS). Two world events, a tunnel that falls in and a supper for the dead. Needs `commons`, `events`, `old_trade_road`, `quest_tracker` and `realm` ([README](zones/red_valley/README.md)). |
| [royal_city](zones/royal_city) | Highcrown, the royal capital, past the gate at the end of the old_trade_road's northeast road: levels 26 to 34, 1,874 rooms inside its walls and 369 under them. The city has been shut for twenty-two years, and its king has been told a story. Ten wards from the Gate to the palace, eleven steps of the main story and twenty-two quests besides, twelve bosses with tricks of their own, a trainer for any class from 26 to 50, and two world events, the bread riot and the night the bells ring ([design](zones/royal_city/design/story.md)). With the `winter_march` pack, the king has a last errand. Needs `commons`, `events`, `old_trade_road`, `quest_tracker` and `realm`. |
| [sallow_mere](zones/sallow_mere) | **The Sallow Mere,** 746 rooms for levels 20 to 28, on the east road out of Fourways. The road goes down into a river, and there is no ferry. Eight parts: a landing, reeds with lights in them, a village on posts, smugglers' islands, and a town that went under in one night, with its roofs, its abbey and its sluices. The water goes out and comes back, and while it's out the streets can be walked. Twenty-one quests, seven bosses with rules of their own and Wat Sallow at the end, and three world events. Needs `commons`, `debugger`, `events`, `old_trade_road`, `quest_tracker` and `realm`. |
| [west_wood](zones/west_wood) | **The Shut Wood,** 607 rooms for levels 15 to 22, on the west road out of Fourways. The road ends at trees that have closed over it, and there's a way of asking them. Eight parts, from the charcoal burners' camp to the tree at the middle, with a village that the wood grew up through in one night. Seventeen quests, seven bosses with rules of their own and Mother Alder, whose end each player decides, and three world events. Needs `commons`, `debugger`, `events`, `old_trade_road`, `quest_tracker` and `realm`. |
| [winter_march](zones/winter_march) | The north road out of Fourways, levels 40 to 50, and the last of the realm's zones: a pass full of snow that's somebody, four thousand men who are waiting to be relieved, and the Hollow King. 1,037 rooms in nine parts, twenty-nine quests, eight bosses and three world events. Standing still in the cold hurts. Needs `commons`, `debugger`, `events`, `old_trade_road`, `quest_tracker` and `realm`; the other zones are noticed when they're there. |

## Installing

Install a pack by its folder in this repository. Its dependencies come with it. Restart the server to load it.

Abilities:

```bash
silvermere scripts install jyurkiw/silvermere-modules:abilities/default_meditate
silvermere scripts install jyurkiw/silvermere-modules:abilities/spells/invisibility
silvermere scripts install jyurkiw/silvermere-modules:abilities/spells/warlock_weapon_enchants
```

Classes:

```bash
silvermere scripts install jyurkiw/silvermere-modules:classes/armsman    # with armsman_weapons, help_format
silvermere scripts install jyurkiw/silvermere-modules:classes/kensei     # with commons, help_format
silvermere scripts install jyurkiw/silvermere-modules:classes/sohei      # with commons, help_format
silvermere scripts install jyurkiw/silvermere-modules:classes/war_mage   # with help_format
silvermere scripts install jyurkiw/silvermere-modules:classes/warden     # with pets, help_format
```

Items:

```bash
silvermere scripts install jyurkiw/silvermere-modules:items/armsman_weapons
```

Races:

```bash
silvermere scripts install jyurkiw/silvermere-modules:races/half_dwarf   # with commons, help_format
```

Systems:

```bash
silvermere scripts install jyurkiw/silvermere-modules:systems/commons
silvermere scripts install jyurkiw/silvermere-modules:systems/events   # with debugger
silvermere scripts install jyurkiw/silvermere-modules:systems/pets
silvermere scripts install jyurkiw/silvermere-modules:systems/quest_tracker   # pack tables on PostgreSQL
silvermere scripts install jyurkiw/silvermere-modules:systems/realm   # with commons, quest_tracker
silvermere scripts install jyurkiw/silvermere-modules:systems/rng_guard
```

Monsters, for a pack of your own (a zone brings what it needs):

```bash
silvermere scripts install jyurkiw/silvermere-modules:monsters/high_fells_monsters
silvermere scripts install jyurkiw/silvermere-modules:monsters/old_trade_road_monsters
silvermere scripts install jyurkiw/silvermere-modules:monsters/red_valley_monsters   # with commons
silvermere scripts install jyurkiw/silvermere-modules:monsters/royal_city_monsters
silvermere scripts install jyurkiw/silvermere-modules:monsters/sallow_mere_monsters   # with commons
silvermere scripts install jyurkiw/silvermere-modules:monsters/west_wood_monsters   # with commons
silvermere scripts install jyurkiw/silvermere-modules:monsters/winter_march_monsters
```

Tools:

```bash
silvermere scripts install jyurkiw/silvermere-modules:tools/debugger
silvermere scripts install jyurkiw/silvermere-modules:tools/feedback   # with debugger; pack tables on PostgreSQL
silvermere scripts install jyurkiw/silvermere-modules:tools/help_format
silvermere scripts install jyurkiw/silvermere-modules:tools/room_command
```

Zones:

```bash
silvermere scripts install jyurkiw/silvermere-modules:zones/high_fells   # with old_trade_road, realm and what they need
silvermere scripts install jyurkiw/silvermere-modules:zones/newhaven_arena
silvermere scripts install jyurkiw/silvermere-modules:zones/old_trade_road   # with commons, events, quest_tracker
silvermere scripts install jyurkiw/silvermere-modules:zones/red_valley   # with commons, events, old_trade_road, quest_tracker, realm
silvermere scripts install jyurkiw/silvermere-modules:zones/royal_city   # with old_trade_road, realm and what they need
silvermere scripts install jyurkiw/silvermere-modules:zones/sallow_mere   # with commons, debugger, events, old_trade_road, quest_tracker, realm
silvermere scripts install jyurkiw/silvermere-modules:zones/west_wood   # with commons, debugger, events, old_trade_road, quest_tracker, realm
silvermere scripts install jyurkiw/silvermere-modules:zones/winter_march   # with commons, debugger, events, old_trade_road, quest_tracker, realm
```

Add `@<tag or branch>` to install a particular version: `jyurkiw/silvermere-modules:classes/armsman@main`. Scripts are off until `scripts.enabled = true` in `silvermere.toml`. `silvermere scripts list`, `update <pack>` and `remove <pack>` manage what's installed, and `silvermere scripts check` checks a server's scripts without starting it.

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

A new test file goes in the list in `tests/packs.rs`, with its path from the repository's top (`#[path = "../classes/armsman/tests/engine.rs"]`). The tests need no stock game files: the fixtures are records built in code.

[tools/balance](tools/balance) is a crate of its own, outside these tests and CI. It fights a zone's monsters against warriors, mages and parties in the real engine, over your own
stock database.

## A pack's manifest

Each pack is a folder with a `pack.toml`. Its `name` is the folder's name:

```toml
name = "armsman"
version = "0.1.0"
description = "The Armsman: tactics and maneuvers"
requires = ">=1"               # the silvermere script API version
depends = [                    # other packs it needs, each with where to get it
  { name = "armsman_weapons", source = "jyurkiw/silvermere-modules:items/armsman_weapons" },
  { name = "help_format", source = "jyurkiw/silvermere-modules:tools/help_format" },
]
origin = "github.com/jyurkiw/silvermere-modules"   # the repository that publishes it
```

**Every pack names its `origin`**, this repository, as `host/path`. A pack published somewhere else names its own home.

**Server versions:** silvermere refuses a `pack.toml` field it doesn't know, so these packs need a silvermere newer than 1.2.0, the first to read `origin`. 1.2.0 and earlier stop with `unknown field origin`. The book's [Packs](book/src/docs/packs.md#which-servers-can-run-these-packs) page keeps the list of which field needs which server.

**Give every dependency its `source`.** The installer looks for a dependency beside the pack first, in the same folder (`classes/`), and then at its `source`. A pack that needs another in a different folder has to name where that one is. A plain name (`depends = ["help_format"]`) only finds a pack in the same folder.
