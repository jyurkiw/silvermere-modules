# The Sallow Mere

A zone for levels 20 to 28, on the east road out of Fourways. The road goes down stone steps into a brown river, and a thick rope goes with it. There's a bell, a bench and a table of fares. There is no ferry.

Twenty-two winters ago Wat Sallow, ferryman and mayor, sank his boat and opened the sluices, because the king had asked him to. The town was to have been moved first. It wasn't. Since then the mere breathes, some
twenty-five minutes low and twelve high, and while it's low you can walk about in the streets of Sallow.

746 rooms in eight parts, twenty-one quests, seven bosses with rules of their own and Wat Sallow at the end, and three world events.

| | |
|---|---|
| [design/story.md](design/story.md) | what happened, who knows what, and the hand-overs with the other zones |
| [design/sub_zones.md](design/sub_zones.md) | the eight parts, the way in, and the water |
| [design/map.md](design/map.md) | every map |
| [design/quests.md](design/quests.md) | the main story's ten, eleven others, and a letter |
| [design/monsters.md](design/monsters.md) | what lives here, what the bosses do, and what was measured |
| [design/items.md](design/items.md) | 98 things to wear or wield, and the rest |
| [design/events.md](design/events.md) | the mere coming over, the bell, and the wet run |
| [debug.md](debug.md) | the debugger's feeds and commands |

## Where things are

| | |
|---|---|
| `zone.lua`, `tide.lua`, `waters.lua` | the zone, the clock of the water, and what hangs on it: ways, streets, posts |
| `areas/` | the rooms, drawn as text in JSON, a folder to a part |
| `monsters/` | the bosses, the people, and who only comes with an event: a JSON file each. |
| [`sallow_mere_monsters`](../../monsters/sallow_mere_monsters) | a pack of its own: the zone's ordinary monsters, with what they drop and cast, for other zones to use too |
| `items/`, `spells/`, `shops/` | what's worn, what's carried, the monsters' spells, the shops: a JSON file each. `items/read.lua` is what READ shows. |
| `story/` | the quests, what's done for them in the rooms, and what a person's `run` calls when they're asked |
| `answers.lua` | what a person's JSON file `run`s when they're asked, and which file of `story/` has it |
| `bosses/` | what each boss does; `fight.lua` is what they share |
| `events/` | the three events |
| `tests/` | run with `cargo test --test packs sallow_mere` |

Needs `commons`, `debugger`, `events`, `old_trade_road`, `quest_tracker` and `realm`. No other zone of the realm is needed, and none has to be there: a letter, a line or a mark of theirs that's missing is only not mentioned.
