# The Shut Wood

A zone for levels 15 to 22, on the west road out of Fourways. The road ends at trees that have closed over it. A sled's tracks go in under them, and a burnt board leans by the road and says how to ask.

Twenty-two winters ago the wood came down over twelve miles of road in one night, and over the village of Hollinby, which was on it and asleep. It has come forward forty yards a year since. The charcoal burners at the edge of it
think that it was for the deer. Everybody further in knows a bit more, and most of them have some of it wrong.

607 rooms in eight parts, ten quests of the main story, seven others and a letter, seven bosses and Mother Alder at the end, who gets a different answer from everybody, and three world events.

```sh
silvermere scripts install jyurkiw/silvermere-modules:zones/west_wood
```

It starts with **Hob Tarrant,** at the charcoal burners' camp just inside, which is also the one place in the wood with a healer and somewhere to sell. ASK HOB WORK.

| | |
|---|---|
| [design/story.md](design/story.md) | what happened, who knows what, the three endings, and the hand-overs with the other zones |
| [design/sub_zones.md](design/sub_zones.md) | the eight parts, the way in, the safe places, and the short cuts |
| [design/map.md](design/map.md) | every map |
| [design/quests.md](design/quests.md) | the main story's ten, seven others, and a letter |
| [design/monsters.md](design/monsters.md) | what lives here, what the bosses do, and what was measured |
| [design/items.md](design/items.md) | 63 things to wear or wield, and the rest |
| [design/events.md](design/events.md) | the rides moving, the wolf moon, and the green night |
| [debug.md](debug.md) | the debugger's feeds and commands |

These give everything away. Whoever wants to play it shouldn't read them.

## Where things are

| | |
|---|---|
| `zone.lua`, `kit.lua` | the zone, how a room is filled, and the things in it to read or handle |
| `areas/` | the rooms, drawn, a file to a part |
| `monsters/` | the bosses, the people, and who only comes with an event: a JSON file each. |
| [`west_wood_monsters`](../../monsters/west_wood_monsters) | a pack of its own: the zone's ordinary monsters, with what they drop and cast, for other zones to use too |
| `items/`, `spells/`, `shops/` | what's worn, what's carried, the monsters' spells, the shops: a JSON file each. `spells.lua` is what the lingering ones are worth to a lair. |
| `story/` | the quests, a file to each place they're given; `heart.lua` is the ending |
| `answers.lua` | what a person's JSON file `run`s when they're asked, and which file of `story/` has it |
| `bosses/` | what each boss does; `fight.lua` is what they share, and `share.lua` gives a whole party what a quest wants |
| `events/` | the three events |
| `debug.lua` | the zone's feeds for the debugger |
| `tests/` | run with `cargo test --test packs west_wood` |

Needs `commons`, `debugger`, `events`, `old_trade_road`, `quest_tracker` and `realm`. No other zone of the realm is needed: where one is missing, the people here only say less.
