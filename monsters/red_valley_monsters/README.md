# red_valley_monsters

The ordinary monsters of [the Red Valley](../../zones/red_valley), 36 of them for levels 10 to 16: gnawers, claymen, the manor's dead and the barrows'. What they drop (26 items) and cast (5 spells) is here too, so another pack can use them without the zone. Its bosses, the people who can be asked things, and whoever only comes with an event are still in the zone.

Installed alone it puts nothing in the world: a pack that has rooms does.

## Using them

Add the pack to your `depends`:

```toml
  { name = "red_valley_monsters", source = "jyurkiw/silvermere-modules:monsters/red_valley_monsters" },
```

and name one in full, in JSON or in Lua:

```json
"monsters": ["red_valley_monsters:barrow_hound"]
```

```lua
sm.id.monster('red_valley_monsters:barrow_hound')
```

A room that picks by group and `genindex` finds the ones of that group with nothing more to say. One whose `genindex` is 0 or missing has to be named.

## Who's here

| Folder | Monsters: group, `genindex` |
|---|---|
| `monsters/barrows/` | `cairn_crow` (Group13, 1060), `barrow_hound` (Group13, 1061), `barrow_wight` (Group13, 1062), `red_thane` (Group13, 1063), `bone_singer` (Group13, 1064), `red_champion` (Group13, 1068) |
| `monsters/diggings/` | `prop_gnawer` (Group13, 1000), `slip_hound` (Group13, 1001), `mudcreeper` (Group13, 1002), `claim_jumper` (Group13, 1003), `old_gnawer` (Group13, 1008) |
| `monsters/manor/` | `topiary_hound` (Group13, 1040), `garden_statue` (Group13, 1041), `white_peacock` (Group13, 1042), `topiary_bull` (Group13, 1048), `empty_footman` (Group13, 1050), `grey_maid` (Group13, 1051), `hall_mastiff` (Group13, 1052), `painted_aunt` (Group13, 1053), `under_butler` (Group13, 1058) |
| `monsters/orchards/` | `mob_of_jackdaws` (Group13, 1020), `cider_wasps` (Group13, 1021), `orchard_boar` (Group13, 1022), `wild_picker` (Group13, 1023), `strangling_vine` (Group13, 1024), `old_tusker` (Group13, 1028) |
| `monsters/pits/` | `clayman` (Group13, 1030), `wet_slip` (Group13, 1031), `kiln_imp` (Group13, 1032), `drowned_pitman` (Group13, 1033), `fired_clayman` (Group13, 1038) |
| `monsters/redford/` | `buried_villager` (Group13, 1010), `thatch_earwig` (Group13, 1011), `slump` (Group13, 1012), `chimney_thief` (Group13, 1013), `buried_sexton` (Group13, 1018) |

One clayman in four leaves a wet slip behind when it's broken, wherever it is: `monsters/clay.lua`.

The zone's tests run them: `cargo test --test packs red_valley`. That the pack loads without the zone is `cargo test --test packs monster_packs`.
