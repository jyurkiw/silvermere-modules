# sallow_mere_monsters

The ordinary monsters of [the Sallow Mere](../../zones/sallow_mere), 33 of them for levels 20 to 28: eels, wet traders and the drowned. What they drop (59 items) and cast (6 spells) is here too, so another pack can use them without the zone. Its bosses, the people who can be asked things, and whoever only comes with an event are still in the zone.

Installed alone it puts nothing in the world: a pack that has rooms does.

## Using them

Add the pack to your `depends`:

```toml
  { name = "sallow_mere_monsters", source = "jyurkiw/silvermere-modules:monsters/sallow_mere_monsters" },
```

and name one in full, in JSON or in Lua:

```json
"monsters": ["sallow_mere_monsters:choir_shade"]
```

```lua
sm.id.monster('sallow_mere_monsters:choir_shade')
```

A room that picks by group and `genindex` finds the ones of that group with nothing more to say. One whose `genindex` is 0 or missing has to be named.

## Who's here

| Folder | Monsters: group, `genindex` |
|---|---|
| `monsters/abbey/` | `tallow_brother` (Group13, 3600), `choir_shade` (Group13, 3601), `stone_saint` (Group13, 3602), `the_cellarer` (Lair, 0) |
| `monsters/holms/` | `wet_trader` (Group13, 3300), `holm_archer` (Group13, 3301), `holm_crab` (Group13, 3302), `dravitts_boatswain` (Lair, 0) |
| `monsters/landing/` | `ditch_eel` (Group13, 3000), `bog_bullock` (Group13, 3001), `mudlark` (Group13, 3002), `bell_bullock` (Lair, 0) |
| `monsters/reeds/` | `lantern_man` (Group13, 3100), `butterbump` (Group13, 3101), `eft_spearman` (Group13, 3102), `eft_netter` (Group13, 3103), `eft_caller` (Lair, 0) |
| `monsters/roofs/` | `slate_thief` (Group13, 3400), `mob_of_gulls` (Group13, 3401), `drowned_slater` (Group13, 3402), `lead_foreman` (Lair, 0) |
| `monsters/stilts/` | `mud_wels` (Group13, 3200), `elver_knot` (Group13, 3201), `eft_raider` (Group13, 3202) |
| `monsters/streets/` | `drowned_townsman` (Group13, 3500), `drowned_goodwife` (Group13, 3501), `street_conger` (Group13, 3502), `drowned_watchman` (Group13, 3503), `drowned_alderman` (Lair, 0) |
| `monsters/works/` | `wheel_bound` (Group13, 3700), `weed_hag` (Group13, 3701), `blind_crab` (Group13, 3702), `gate_warden` (Lair, 0) |

`spells.lua` has what their lingering spells are worth to a lair that pays by the damage.

The zone's tests run them: `cargo test --test packs sallow_mere`. That the pack loads without the zone is `cargo test --test packs monster_packs`.
