# winter_march_monsters

The ordinary monsters of [the Winter March](../../zones/winter_march), 44 of them for levels 40 to 50: the nameless army, hill folk, ice things and the hollow court. What they drop (66 items) and cast (8 spells) is here too, so another pack can use them without the zone. Its bosses, the people who can be asked things, and whoever only comes with an event are still in the zone.

Installed alone it puts nothing in the world: a pack that has rooms does.

## Using them

Add the pack to your `depends`:

```toml
  { name = "winter_march_monsters", source = "jyurkiw/silvermere-modules:monsters/winter_march_monsters" },
```

and name one in full, in JSON or in Lua:

```json
"monsters": ["winter_march_monsters:cold_lady"]
```

```lua
sm.id.monster('winter_march_monsters:cold_lady')
```

A room that picks by group and `genindex` finds the ones of that group with nothing more to say. One whose `genindex` is 0 or missing has to be named.

## Who's here

| Folder | Monsters: group, `genindex` |
|---|---|
| `monsters/country/` | `hollow_coat` (Group13, 6070), `frost_bailiff` (Group13, 6071), `white_stag` (Group13, 6072), `snow_bride` (Group13, 6073), `laid_guest` (Group13, 6074), `hollow_knight` (Group13, 6075), `crownsman` (Group13, 6080), `rime_herald` (Group13, 6081), `cold_lady` (Group13, 6082), `empty_champion` (Group13, 6083) |
| `monsters/drift/` | `snow_tick` (Group13, 6000), `pass_lynx` (Group13, 6001), `harness_mule` (Group13, 6002), `snowed_carter` (Group13, 6003), `hospice_hound` (Group13, 6004) |
| `monsters/field/` | `nameless_pike` (Group13, 6010), `nameless_bow` (Group13, 6011), `badge_crow` (Group13, 6012), `lost_drummer` (Group13, 6013), `troop_horse` (Group13, 6014), `nameless_serjeant` (Group13, 6015) |
| `monsters/hall/` | `marshals_own` (Group13, 6060), `horse_lancer` (Group13, 6061), `staff_clerk` (Group13, 6062), `black_charger` (Group13, 6063), `colour_serjeant` (Group13, 6064) |
| `monsters/halls/` | `hill_reaver` (Group13, 6030), `hill_bowwoman` (Group13, 6031), `hearth_wight` (Group13, 6032), `soot_wolf` (Group13, 6033), `ash_wife` (Group13, 6034), `hall_warden` (Group13, 6035) |
| `monsters/ice/` | `glass_pike` (Group13, 6040), `ice_lodger` (Group13, 6041), `hoar_spider` (Group13, 6042), `cold_drake` (Group13, 6043), `frozen_pontooneer` (Group13, 6044), `old_guard` (Group13, 6045) |
| `monsters/walls/` | `wall_pikeman` (Group13, 6050), `wall_bow` (Group13, 6051), `sapper` (Group13, 6052), `rime_climber` (Group13, 6053), `trench_wight` (Group13, 6054), `wall_serjeant` (Group13, 6055) |

The zone's tests run them: `cargo test --test packs winter_march`. That the pack loads without the zone is `cargo test --test packs monster_packs`.
