# old_trade_road_monsters

The ordinary monsters of [the Old Trade Road](../../zones/old_trade_road), 31 of them: toads, goblins, orcs, the farm's vermin, soldiers and the corn maze's. What they drop (0 items) and cast (11 spells) is here too, so another pack can use them without the zone. Its bosses, the people who can be asked things, and whoever only comes with an event are still in the zone.

Installed alone it puts nothing in the world: a pack that has rooms does.

## Using them

Add the pack to your `depends`:

```toml
  { name = "old_trade_road_monsters", source = "jyurkiw/silvermere-modules:monsters/old_trade_road_monsters" },
```

and name one in full, in JSON or in Lua:

```json
"monsters": ["old_trade_road_monsters:camp_sentry"]
```

```lua
sm.id.monster('old_trade_road_monsters:camp_sentry')
```

A room that picks by group and `genindex` finds the ones of that group with nothing more to say. One whose `genindex` is 0 or missing has to be named.

## Who's here

| Folder | Monsters: group, `genindex` |
|---|---|
| `monsters/camp/` | `camp_sentry` (Guard, 0) |
| `monsters/farm/` | `animated_blood` (Lair, 0), `goblin_huntsman` (Lair, 0), `goblin_rustler` (Lair, 0), `greater_animated_blood` (Quest, 0), `murder_of_ravens` (Lair, 0), `plague_of_rats` (Lair, 0), `skeletal_horse` (Lair, 0) |
| `monsters/fourways/` | `fourways_guard` (Guard, 0) |
| `monsters/maze/` | `maze_goblin_huntsman` (Group30, 1), `maze_goblin_rustler` (Group30, 1), `murder_of_crows` (Group30, 1), `scarecrow` (Group30, 1), `goblin_warlock` (Group30, 0), `maze_goblin_tribesman` (Group30, 0) |
| `monsters/road/` | `giant_cane_toad` (Wanderer, 4), `goblin_tribesman` (Wanderer, 4), `carniverous_giant_cicada` (Living, 5), `giant_poison_toad` (Wanderer, 0), `goblin_hexer` (Wanderer, 0), `royal_army_archer` (Guard, 0), `royal_army_soldier` (Guard, 0), `royal_army_witchunter` (Guard, 0) |
| `monsters/tribes/` | `goblin_shaman` (Lair, 0), `goblin_stalker` (Lair, 0), `goblin_warrior` (Lair, 0), `half_orc_mercenary` (Lair, 0), `orc_berserker` (Lair, 0), `orc_mage` (Lair, 0), `orc_priest` (Lair, 0), `orc_warrior` (Lair, 0) |

## The scripts

Some do more than hit, wherever they are:

| File | Does |
|---|---|
| `toad_venom.lua` | the poison toad's bite |
| `farm/afflictions.lua`, `farm/reel.lua` | the ravens' and crows' blinding, the rat plague, the horse's stunning kick |
| `farm/bloods.lua` | the last animated blood of a room may merge them into a greater one |
| `berserk.lua` | the orc berserker's rage |
| `larva.lua` | the orc priest's strange larva |
| `monsters/scarecrow.lua` | the scarecrow's call and its critical hits |
| `monsters/tribe_casters.lua` | the tribes' casters cast at monsters too |

The feud with the bulls, the scarecrows' and stalkers' walks and the bridge's fight need their own rooms, so they're still the zone's.

The zone's tests run them: `cargo test --test packs old_trade_road`. That the pack loads without the zone is `cargo test --test packs monster_packs`.
