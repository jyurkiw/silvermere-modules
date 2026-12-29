# royal_city_monsters

The ordinary monsters of [Highcrown](../../zones/royal_city), 58 of them for levels 26 to 34: gangs, guards, conjured things and the restless dead. What they drop (47 items) and cast (6 spells) is here too, so another pack can use them without the zone. Its bosses, the people who can be asked things, and whoever only comes with an event are still in the zone.

Installed alone it puts nothing in the world: a pack that has rooms does.

## Using them

Add the pack to your `depends`:

```toml
  { name = "royal_city_monsters", source = "jyurkiw/silvermere-modules:monsters/royal_city_monsters" },
```

and name one in full, in JSON or in Lua:

```json
"monsters": ["royal_city_monsters:cellar_guard"]
```

```lua
sm.id.monster('royal_city_monsters:cellar_guard')
```

A room that picks by group and `genindex` finds the ones of that group with nothing more to say. One whose `genindex` is 0 or missing has to be named.

## Who's here

| Folder | Monsters: group, `genindex` |
|---|---|
| `monsters/below/` | `suet_ghast` (Group13, 4900), `pale_crocodile` (Group13, 4901), `tunneller` (Group13, 4902), `drain_warden` (Group13, 4903), `cellar_guard` (Group13, 4950), `sealed_dead` (Group13, 4951), `hand_clerk` (Group13, 4952) |
| `monsters/crafts/` | `press_ganger` (Group13, 4200), `clay_journeyman` (Group13, 4201), `slag_hound` (Group13, 4202), `furnace_imp` (Group13, 4203), `press_master` (Group13, 4204) |
| `monsters/docks/` | `night_lighterman` (Group13, 4300), `drowned_man` (Group13, 4301), `quay_reaver` (Group13, 4302), `chain_eel` (Group13, 4303), `bargemaster` (Group13, 4304) |
| `monsters/gate/` | `tollman` (Group13, 4000), `ward_mastiff` (Group13, 4001), `wall_deserter` (Group13, 4002), `toll_sergeant` (Group13, 4003), `turned_sentry` (Group13, 4010), `gibbet_kite` (Group13, 4011), `wall_captain` (Group13, 4012) |
| `monsters/heights/` | `masked_footman` (Group13, 4700), `hired_duellist` (Group13, 4701), `hunting_cat` (Group13, 4702), `topiary_beast` (Group13, 4703), `house_champion` (Group13, 4704) |
| `monsters/market/` | `cutpurse` (Group13, 4100), `measure_man` (Group13, 4101), `bread_runner` (Group13, 4102), `granary_rats` (Group13, 4103), `granary_bailiff` (Group13, 4104) |
| `monsters/palace/` | `council_halberdier` (Group13, 4800), `silent_page` (Group13, 4801), `portrait_shade` (Group13, 4802), `court_conjuror` (Group13, 4803), `black_rod` (Group13, 4804) |
| `monsters/scholars/` | `ink_familiar` (Group13, 4600), `failed_student` (Group13, 4601), `empty_armour` (Group13, 4602), `bound_librarian` (Group13, 4603), `page_wight` (Group13, 4604) |
| `monsters/temple/` | `grave_robber` (Group13, 4500), `hollow_mourner` (Group13, 4501), `false_penitent` (Group13, 4502), `temple_gargoyle` (Group13, 4503), `almoners_bailiff` (Group13, 4504), `restless_conscript` (Group13, 4510), `ossuary_crawler` (Group13, 4511), `pall_wraith` (Group13, 4512), `bell_knight` (Group13, 4514) |
| `monsters/warrens/` | `crow_boy` (Group13, 4400), `knife_sister` (Group13, 4401), `bone_picker` (Group13, 4402), `gin_bruiser` (Group13, 4403), `crow_lieutenant` (Group13, 4404) |

The zone's tests run them: `cargo test --test packs royal_city`. That the pack loads without the zone is `cargo test --test packs monster_packs`.
