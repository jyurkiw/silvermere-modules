# west_wood_monsters

The ordinary monsters of [the Shut Wood](../../zones/west_wood), 31 of them for levels 15 to 22: kern, wolves, spinners and what the wood has grown into. What they drop (47 items) and cast (7 spells) is here too, so another pack can use them without the zone. Its bosses, the people who can be asked things, and whoever only comes with an event are still in the zone.

Installed alone it puts nothing in the world: a pack that has rooms does.

## Using them

Add the pack to your `depends`:

```toml
  { name = "west_wood_monsters", source = "jyurkiw/silvermere-modules:monsters/west_wood_monsters" },
```

and name one in full, in JSON or in Lua:

```json
"monsters": ["west_wood_monsters:alder_ward"]
```

```lua
sm.id.monster('west_wood_monsters:alder_ward')
```

A room that picks by group and `genindex` finds the ones of that group with nothing more to say. One whose `genindex` is 0 or missing has to be named.

## Who's here

| Folder | Monsters: group, `genindex` |
|---|---|
| `monsters/heart/` | `alder_ward` (Group13, 2600), `carr_wife` (Group13, 2601), `heron_man` (Group13, 2602), `eldest_asker` (Lair, 0) |
| `monsters/hollinby/` | `rooted_neighbour` (Group13, 2300), `ivied_goodwife` (Group13, 2301), `hollin_hound` (Group13, 2302), `churchwarden` (Lair, 0) |
| `monsters/hollows/` | `hollow_spinner` (Group13, 2200), `silk_bound` (Group13, 2201), `corpse_moth` (Group13, 2202), `thrums_daughter` (Lair, 0) |
| `monsters/rides/` | `thornling` (Group13, 2000), `hedge_boar` (Group13, 2001), `bramble_sprite` (Group13, 2002), `woodkern` (Group13, 2010), `kern_archer` (Group13, 2011), `kern_sergeant` (Lair, 0) |
| `monsters/ring/` | `asker` (Group13, 2500), `hawthorn_stag` (Group13, 2501), `mistletoe_sprite` (Group13, 2502), `walking_oak` (Lair, 0) |
| `monsters/roots/` | `bootlace` (Group13, 2400), `cap_man` (Group13, 2401), `blind_lamprey` (Group13, 2402), `drowned_drover` (Group13, 2403), `cap_elder` (Lair, 0) |
| `monsters/wolves/` | `grey_wolf` (Group13, 2100), `heath_cat` (Group13, 2101), `wolf_wife` (Group13, 2102), `pack_leader` (Lair, 0) |

`spells.lua` has what their lingering spells are worth to a lair that pays by the damage.

The zone's tests run them: `cargo test --test packs west_wood`. That the pack loads without the zone is `cargo test --test packs monster_packs`.
