# high_fells_monsters

The ordinary monsters of [the High Fells](../../zones/high_fells), 38 of them for levels 33 to 42: trolls, giants, ghosts, dwarves and the king's own. What they drop (60 items) and cast (8 spells) is here too, so another pack can use them without the zone. Its bosses, the people who can be asked things, and whoever only comes with an event are still in the zone.

Installed alone it puts nothing in the world: a pack that has rooms does.

## Using them

Add the pack to your `depends`:

```toml
  { name = "high_fells_monsters", source = "jyurkiw/silvermere-modules:monsters/high_fells_monsters" },
```

and name one in full, in JSON or in Lua:

```json
"monsters": ["high_fells_monsters:lintel"]
```

```lua
sm.id.monster('high_fells_monsters:lintel')
```

A room that picks by group and `genindex` finds the ones of that group with nothing more to say. One whose `genindex` is 0 or missing has to be named.

## Who's here

| Folder | Monsters: group, `genindex` |
|---|---|
| `monsters/circles/` | `walking_stone` (Group13, 5300), `peat_man` (Group13, 5301), `stone_singer` (Group13, 5302), `lintel` (Group13, 5309) |
| `monsters/cliffs/` | `wild_griffon` (Group13, 5400), `egg_thief` (Group13, 5401), `storm_crows` (Group13, 5402), `griffon_cock` (Group13, 5409) |
| `monsters/gorge/` | `gorge_troll` (Group13, 5000), `cliff_hag` (Group13, 5001), `ice_adder` (Group13, 5002), `troll_dam` (Group13, 5009) |
| `monsters/hall/` | `kings_man` (Group13, 5700), `hall_mammoth` (Group13, 5701), `giant_skald` (Group13, 5702), `spear_wife` (Group13, 5703), `kings_champion` (Group13, 5709), `scalded_thing` (Group13, 5790) |
| `monsters/heather/` | `fell_wolf` (Group13, 5100), `heath_drake` (Group13, 5101), `ash_herd` (Group13, 5102), `wolf_dam` (Group13, 5109) |
| `monsters/hold/` | `hall_looter` (Group13, 5500), `broken_sleeper` (Group13, 5501), `door_dog` (Group13, 5502), `hearth_ghast` (Group13, 5503), `stone_thane` (Group13, 5509) |
| `monsters/mines/` | `blind_crawler` (Group13, 5600), `deep_troll` (Group13, 5601), `iron_eater` (Group13, 5602), `snuffer` (Group13, 5603), `gallery_worm` (Group13, 5609) |
| `monsters/steadings/` | `byreman` (Group13, 5200), `byre_hound` (Group13, 5201), `fell_bull` (Group13, 5202), `dairymaid` (Group13, 5203), `penned_thing` (Group13, 5205), `drove_master` (Group13, 5209) |

The zone's tests run them: `cargo test --test packs high_fells`. That the pack loads without the zone is `cargo test --test packs monster_packs`.
