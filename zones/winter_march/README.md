# The Winter March

A zone for levels 40 to 50, on the north road out of Fourways, and the last of the realm's. The road goes up to the pass, and stops at a wall of snow. The snow is somebody.

Twenty-two winters ago Marshal Ash took four thousand men north, and held the pass against the Hollow King, and wrote nineteen letters asking for bread, or men, or an answer. Nobody answered. They're up there still, in
their ranks. They'll stand till they're relieved.

1,037 rooms in nine parts, thirteen quests of the main story and sixteen others, seven bosses with rules of their own and the Hollow King at the end, and three world events.

| | |
|---|---|
| [design/story.md](design/story.md) | what happened, who knows what, the ending, and the hand-overs with the other zones |
| [design/sub_zones.md](design/sub_zones.md) | the nine parts, the way in, and the cold |
| [design/map.md](design/map.md) | every map |
| [design/quests.md](design/quests.md) | the quests, and how the odd ones are done |
| [design/monsters.md](design/monsters.md) | what lives here, what the bosses do, and what was measured |
| [design/items.md](design/items.md) | 95 things to wear or wield, and the rest |
| [design/events.md](design/events.md) | the ranks, the storm, and the Reckoning |
| [debug.md](debug.md) | the debugger's feeds and commands |

## Where things are

| | |
|---|---|
| `zone.lua`, `kit.lua`, `cold.lua` | the zone, how a room is filled, words for what's in a room, and the cold |
| `areas/` | the rooms, drawn, a file to a part |
| `monsters/` | the bosses, the people, and who only comes with an event: a JSON file each. |
| [`winter_march_monsters`](../../monsters/winter_march_monsters) | a pack of its own: the zone's ordinary monsters, with what they drop and cast, for other zones to use too |
| `items/`, `spells/`, `shops/`, `trainers/` | what's worn, what's carried, the monsters' spells, the shops, where to train: a JSON file each. `items/reading.lua` is what READ shows. |
| `story/` | the way in, the quests, and what's done for them in the rooms |
| `answers.lua` | what a person's JSON file `run`s when they're asked, and which file of `story/` has it |
| `bosses/` | what each boss does; `fight.lua` is what they share |
| `events/` | the three events |
| `tests/` | run with `cargo test --test packs winter_march` |

Needs `commons`, `debugger`, `events`, `old_trade_road`, `quest_tracker` and `realm`. No other zone of the realm is needed. With Highcrown the Marshal can have the king's own answer; without it the people at the top of the pass
write him one, and the story comes out whole.
