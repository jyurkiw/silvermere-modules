# The Sallow Mere: its map

North is up. A line is a way between two rooms, and each letter is a kind of room, listed under its map; `X` is two ways crossing. The maps are the ones in `areas/`: if a room moves
there, move it here. Ways between two of the maps are in the list under each, by room id: `reeds_9_4` is the tenth letter along on the fifth row of The Reeds.

## Nan's Landing and the hay doles

```text
                  1-d-1   P   1
                  |    \  |  /
              d-1-d   d d-1-1
             /    |   |  \
        d-1 d-d   1-d-1   d
        |   |  \  |    \  |
    H I d-d-1   d-d-1   d-d-1
    | | |       |       |
F-L-B-C-3-c-c-3-c-c-c-3-c-c-c-E
    | | |   |       |       |
    T K e e-e-2   2-e   2-2-e
        |      \ /     /  |
        e-2     e-2   e-e 2-e
                  |  /  |   |
              m-e-Q-e   2   e
                     \ /   /
                      2-e-2
                        |
                        R-O
```

`1` A Trampled Dole, a lair; `d` The North Doles; `P` The North Hatch; `H` The Leech House; `I` The Salvage; `F` On the Sunk Ferry; `L` Nan's Landing; `B` The Landing Green; `C` The Head of the Causey; `3` A Gap in the Causey, a lair; `c` The Causey; `E` The Gate in the Reeds; `T` The Dry Boots; `K` The Ferry House; `e` The South Doles; `2` A Digging in the Mud, a lair; `m` The Mudlarks' Barge, a lair; `Q` The Middle Hatch; `R` The South Hatch; `O` The Bullocks' Island, an elite and company.

Leads on: `reed_gate` east to `reeds_0_7`.

## The Reeds

```text
  r-1   S
 /   \ /
r     p-3
|     |  \
r-1   p   3-p
   \ /   /  |
    p   p   3-D
    |   |  /
r-r-1   1-p       s
|    \ /   \      |
1     r     1-r   t
|     |     |     |
s-s   t-s-t-s-s   s-s
|  \ /  |      \ /  |\
s   s   l-2-l   t   J s-t-t-s-t-s-t-E
|      /  |      \   /      |   |
r-1   2   l-l     r-1     r-r   r
   \ /       \   /  |     |  \ /
    r         2-p   3-p   1   1
   / \       /  |      \  |   |
  r   l-l-l-l   3       p-p   1
   \    |        \     /   \  |
    1   2-2       p-G-p     r-r
     \ /   \      |   |     |
      r     l-2   3   p-3   1-r
      |        \ /       \     \
      r-1       l         p     r-K
         \     / \       /     /
          r   2   2     3     1
          |    \ /       \   /
          1-r   l         C-p
             \ /|
              r 2-l-Z
```

`r` The Reeds; `1` A Butterbump's Stand, a lair; `S` An Old Eft's Pool; `p` The Eft Pools; `3` An Eft Hall, a lair; `D` The Singing Pool, an elite and company; `s` The White-Stone Track; `t` Where the Stones Have Been Moved, a lair; `l` Among the Lights; `2` A Ring of Lights, a lair; `J` Jory's Hide; `E` The End of the Reeds; `G` The Leech Pool; `K` The Hard; `C` The Callers' Steps, an elite and company; `Z` The Last Lamp in Sallow, **a boss**.

Leads on: `reeds_0_7` west to `reed_gate`; `reeds_9_4` north to `stilt_stair`; `low_road_head` east to `low_road_0_0`; `holm_hard` southeast to `causeway_0_0`; `holm_hard` east to `holm_water_0_0`.

## The causeway to the Holms, at low water

```text
c
 \
  w
   \
    c
```

`c` The Holm Causeway; `w` A Wreck on the Causeway.

Leads on: `causeway_0_0` northwest to `holm_hard`; `causeway_2_2` southeast to `near_holm`.

## The Holms by punt, at high water

```text
o-o
   \
    o
     \
      o
```

`o` On the Open Mere.

Leads on: `holm_water_0_0` west to `holm_hard`; `holm_water_3_2` southeast to `holm_beach`.

## The Stilts to the roofs, by punt

```text
o-o-o
     \
      o-o-o
           \
            o
```

`o` On the Open Mere.

Leads on: `north_water_0_0` northwest to `east_mooring`; `north_water_6_2` east to `school_stage`.

## The Low Road to the town, at low water

```text
a-a-L-a-g
```

`a` The Low Road; `L` The Last Lime, a lair; `g` The West Gate of Sallow.

Leads on: `low_road_0_0` west to `low_road_head`; `west_gate` down to `streets_0_8`.

## The Stilts

```text
                1-2
               /   \
          2-2-w     w
         /  |       |
        U   w   w-2-w
        |   |  /     \
    w-2-w   2-w   V   Y
   /     \  |     |  /
  W       2-w     w-2
  |       |      /
  b-b   h-b-H   2
  |  \    |     |
  k   b-b-O-b-b-N
  |  /    |   |
  b-b     P   g
  |
  A
```

`1` Perrin's Third Trap, a lair; `2` A Wels Hole, a lair; `w` Among the Posts; `U` Perrin's Second Trap; `V` Perrin's Fourth Trap; `Y` Perrin's Fifth Trap; `W` Perrin's First Trap; `b` The Boards; `h` The Net Loft; `H` The Eel House; `k` The Smoke Racks; `O` The Hearthstone; `N` The East Mooring; `P` Withy's Yard; `g` Gammer Hasp's House; `A` The Stair up to the Stilts.

Leads on: `stilt_stair` south to `reeds_9_4`; `east_mooring` southeast to `north_water_0_0`; `stilts_6_4` down to `under_2_0`.

## Under the Stilts

```text
u-1-u
|    \
1     u
 \   /
  B-1
```

`u` Under the Boards; `1` A Hole Under the Boards, a lair; `B` The Dowager's Hall, **a boss**.

Leads on: `under_2_0` up to `stilts_6_4`.

## The Holms

```text
  B-1           t-2         3-c-3
 /   \         /   \       /     \
N-h   h-1   s-2-M   t-s-s-c       c-W
  |  /   \ /  |     |     |       |
  1-h-1   s   2-t-t-t     c-3-c-3-c
  |   |    \      |         |   |
  1   h-s-s-s     d         c   c-L
   \    |         |         |   |
    F   s         s-s-s-s   3   3
     \ /         /      |   |  /
      s-4-n     4-E     s   c-c
        |  \   /        |   |
        n-4 n-n-n       s   3-s-s-A
        |     |  \      |
        4-n-4-n   4-e   s-s
         \   /    |        \
          n-K     4         y-5
                           /   \
                          5-y-y-y-5
                          |   |   |
                          5   H   y
                          |   |    \
                          y-y-y-y   Q
                           \  |    /
                            5-O-y-5
```

`B` The Punt Beach; `1` A Rockery, Perhaps, a lair; `t` The Tea Holm; `2` A Landing Party, a lair; `3` Grassy Stones, a lair; `c` The Crab Holm; `N` The Near Holm; `h` The Near Holm; `s` The Shallows; `M` The Tally Shed, an elite and company; `W` Crab Point, a lair; `d` The Tea Quay, a lair; `L` A Light on the Crab Holm, a lair; `F` A Light on the Near Holm, a lair; `4` A Hide in the Thorns, a lair; `n` The Thorn Holm; `E` The Bottle Store, a lair; `A` Agnes's Rock; `e` A Hollow Under the Thorns; `K` The Drowned Cowshed, a lair; `y` Dravitt's Holm; `5` A Watch-Fire, a lair; `H` Dravitt's Gate, a lair; `Q` A Light on Dravitt's Holm, a lair; `O` Dravitt's Hall, an elite and company.

Leads on: `near_holm` northwest to `causeway_2_2`; `holm_beach` northwest to `holm_water_3_2`; `holms_16_0` northeast to `south_water_0_3`; `dravitts_hall` up to `molls_room`; `dravitts_hall` down to `cellar_2_2`.

## Upstairs at Dravitt's

```text
m
```

`m` The Quarterdeck, **a boss**.

Leads on: `molls_room` down to `dravitts_hall`.

## The smugglers' cellar

```text
P-k-C
|   |
6   6
|   |
k-6-k
```

`P` The Tea Cellar; `k` Dravitt's Cellars; `C` The Boat Cellar, a lair; `6` Among the Casks, a lair.

Leads on: `cellar_2_2` up to `dravitts_hall`.

## The Holms to the roofs, by punt

```text
      o
     /
    o
   /
  o
 /
o
```

`o` On the Open Mere.

Leads on: `south_water_0_3` southwest to `holms_16_0`; `south_water_3_0` north to `south_stage`.

## The Roofs of Sallow

```text
                        c-2-H
                        |    \
      2       2-p-p-1   r-r   2-2
     /        |      \  |     |
    X-1       c-r     F-2     c-r-1
   /   \        |       |     |    \
S-p     p-p-r-1-r-p-p-r-2-p-p-1     r
 \          |       |       |      /
  2-c-2     r-2   2-M-P     r-r-2-r
 /     \    |     |   |     |      \
r-1     r-2-r-2-c-r   1     1-G     r-1
  |       |       |    \    |         |
  r-r-T   E-r     2-p-p-r-p-p-c-N-r-p-1-K
  |       |  \    |     |         |
  1       1   1-r-2-c   1-1       2
   \     /      |       |  \      |
    1-p-p       p       r   1-p-p-2
                |      /    |
            1-r-r-2-r-1     R-r
                    |          \
                    c           2-Q
```

`c` A Chimney Stack; `2` A Gulls' Roost, a lair; `H` The Vicar's Balcony; `p` On the Planks; `1` A Stripped Roof, a lair; `r` The Ridges; `X` The School Loft; `F` The Corn Exchange, an elite and company; `S` The School Roof; `M` The Roof of the Moot Hall, **a boss**; `P` Pip's Loft; `G` The High Shop; `T` The Town Hatch; `E` The Attic of the Three Eels; `N` The Post by the Chandler's; `K` The Last Roof in Sallow; `R` The Loft in Tanner's Row; `Q` The Malthouse Roof.

Leads on: `school_stage` west to `north_water_6_2`; `abbey_stage` north to `abbey_water_0_2`; `east_stage` east to `mill_race`; `south_stage` south to `south_water_3_0`; `school_loft` down to `the_school`; `eels_attic` down to `the_three_eels`; `tanners_loft` down to `tanners_shop`.

## The Streets of Sallow, under them

```text
                            B
                            |
                        a   a-2
                        |   |
    l-1-l-1         l-1-3-a-a-a-3
    |     |         |       |    \
  1-l     l-1       l       2     1
    |     |         |       |     |
    l O   l-D     4-q-4-q   a-V   l-A
    |/    |       |   |     |     |
    l-1-l-l-l     4-J-q-q-l-3     1
        |    \   /|   |     |    /
        l     l-l q   M     3   l
        |     |   |         |   |
        1   3-l   5         a   1
        |     |   |         |   |
g-h-5-h-h-5-E-h-h-h-5-h-5-h-5-h-h-h-5-Z
    |         |     |       |   |
    t-t-6     l     1-l-l   l   k-7
       \      |         |   |    \
        t-t-6-l         1   l     k
        |     |         |   |    /
        6-t   t-6-6-t-t-t-6-t-R-7
```

`B` The Abbey Gate, a lair; `a` Abbey Street; `2` The Almshouse Yard, a lair; `l` The Lanes; `1` A Yard Full of People, a lair; `3` A Crowd in Abbey Street, a lair; `O` The School; `D` Hasp's Bakery, a lair; `4` The Watch-House Steps, a lair; `q` The Moot Square; `V` The House with the Blue Door; `A` Alderman Munt's Garden, an elite and company; `J` Under the Clock, **a boss**; `M` The Moot Hall; `5` The High Street, by a Grating, a lair; `g` The Foot of Ferry Hill; `h` The High Street; `E` The Three Eels, a lair; `Z` The East Gate; `t` Tanner's Row; `6` A Tan-Yard, a lair; `k` The Old Quay; `7` Among the Eel Boats, a lair; `R` The Tanner's Shop.

Leads on: `streets_0_8` up to `west_gate`; `the_school` up to `school_loft`; `the_three_eels` up to `eels_attic`; `tanners_shop` up to `tanners_loft`; `abbey_gate` up to `causeway_foot`; `east_gate` east to `race_road_0_0`; `moot_door` down to `moot_stair`.

## Under the moot hall

```text
m-v
| |
v-s
|
P
```

`m` The Lock-Up, an elite and company; `v` The Vaults, a lair; `s` Under the Moot Hall; `P` The Strongroom.

Leads on: `moot_stair` up to `moot_door`.

## The Race Road

```text
d-d-e-u
```

`d` The Race Road; `e` A Bend in the Race Road, a lair; `u` Below the Bank.

Leads on: `race_road_0_0` west to `east_gate`; `race_foot` up to `sluice_bank`.

## The way to Saint Orrin's, at low water

```text
    c
   /
  c
 /
f
```

`c` The Abbey Causeway, a lair; `f` The Foot of the Abbey Causeway.

Leads on: `causeway_foot` down to `abbey_gate`; `abbey_causeway_2_0` northeast to `abbey_steps`.

## The same, by punt

```text
    o
   /
  o
 /
o
```

`o` On the Open Mere.

Leads on: `abbey_water_0_2` south to `abbey_stage`; `abbey_water_2_0` northeast to `water_stair`.

## Saint Orrin's on the Rock

```text
      g-1       k-r-2-L
      |  \      |   |
    1-g   c-c-3-c-3-h-h
      |   |   |   |    \
      1   3   f   c     4
      |   |   |   |     |
      g-g-c-f-W-f-3   h-S
      |   |   |   |
      1   3   f   c-T
          |   |   |
          c-c-3-3-c
          |   |   |
          5   n   5   Q
          |   |   |   |
O-d-5-5-n-5-n-5-n-5-n-A
  |
  s
   \
    w
```

`g` The Monks' Graves; `1` Among the Angels, a lair; `k` The Kitchen, a lair; `r` The Refectory; `2` The High Table, a lair; `L` The Stores, an elite and company; `c` The Cloister; `3` A Procession, a lair; `h` The Abbot's Lodging; `f` The Cloister Garden; `4` The Chapter House, a lair; `W` The Abbot's Well; `S` The Scriptorium; `T` The Foot of the Light; `5` A Side Chapel, a lair; `n` The Nave; `Q` The Choir Stalls, a lair; `O` The Porter's Cell; `d` Behind the Door; `A` The High Altar, a lair; `s` The Shut Door; `w` The Water Stair.

Leads on: `abbey_steps` southwest to `abbey_causeway_2_0`; `water_stair` southwest to `abbey_water_2_0`; `high_altar` down to `crypt_3_2`; `tower_foot` up to `dorter_3_0`.

## The crypt

```text
6-b-b
|   |
b   6-b
      |
  R-6-b
```

`6` The Candle Cellar, a lair; `b` The Crypt; `R` The Saint's Own Tomb, a lair.

Leads on: `crypt_3_2` up to `high_altar`.

## The dorter

```text
d-7-d-t
```

`d` The Dorter; `7` The Night Stair, a lair; `t` On the Light Stair.

Leads on: `dorter_3_0` down to `tower_foot`; `dorter_3_0` up to `light_clockwork`.

## Under the light

```text
v
```

`v` Under the Long Light, a lair.

Leads on: `light_clockwork` down to `dorter_3_0`; `light_clockwork` up to `the_long_light`.

## The Long Light

```text
A
```

`A` The Long Light, **a boss**.

Leads on: `the_long_light` down to `light_clockwork`.

## The mill race, by punt

```text
o
```

`o` On the Mill Race.

Leads on: `mill_race` west to `east_stage`; `mill_race` east to `sluice_bank`.

## The Sluices

```text
    b-1     X
   /        |
  1   H-2-H-H   b-1
  |   |   |     |
B-b-D-H-H-H-2   b
  |   | |   |   |
  1   C-S   H   1
   \           /
    b-1-Y-b-1-b
```

`b` Along the Bank; `1` A Slip in the Bank, a lair; `X` Gate One, a lair; `H` The Sluice House; `2` A Shaft Room, a lair; `B` The Sluice Bank; `D` At the Sluice-House Door; `C` Cogg's Shop; `S` The Head of the Stair; `Y` Gate Two, a lair.

Leads on: `sluice_bank` west to `mill_race`; `sluice_bank` down to `race_foot`; `works_stair` down to `gears_1_4`.

## The gear floor

```text
    3-g-R
   /    |
  g   P-g-g-U
  |   |   |
  g-g-g-3 g-4
  |     |   |
  3     N-g-g
  |     |   |
g-g-g-3-g   4
  |
  3-4-E
```

`3` Between Two Wheels, a lair; `g` The Gear Floor; `R` Gate Three, a lair; `P` The Upper Pin Loft, an elite and company; `U` The Pit Ladder; `4` A Flooded Bay, a lair; `N` The Chain Room, a lair; `E` The Lower Pin Bay, an elite and company.

Leads on: `gears_1_4` up to `works_stair`; `pit_ladder` down to `pits_6_0`.

## The wheel pits

```text
  7     5-5-p
  |     |   |
  a-a   6-p-p
  |         |
  7-7-a-V-p-5
  |         |
  a         5
  |
w-W-e
```

`7` A Capstan, a lair; `5` A Tail Race, a lair; `p` The Wheel Pits; `a` The Old Works; `6` A Wheel-Slot, a lair; `V` The Undershot's Pit, **a boss**; `w` The West Windlass; `W` Under the Sluice House, **a boss**; `e` The East Windlass.

Leads on: `pits_6_0` up to `pit_ladder`.
