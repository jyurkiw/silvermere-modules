# The Winter March: its map

North is up. A line is a way between two rooms, and each letter is a kind of room, listed under its map; `X` is two ways crossing. The maps are the ones in `areas/`: if a room moves there, move it here. Ways between two of
the maps are under each, by room id.

The road comes in at the bottom of the first, from the old trade road's `pass_road`, at `drift_mouth` (`M`), and it doesn't let anybody by who hasn't been let. North of that nothing's shut.

## Ysolde's Drift

```text
      .-.-H-.-1
     /    |    \
  1-.   .-.     W
    |   |       |
    .-2-.   B-.-.
      |  \  |
    1-.   Y-.-2
    |    /     \
    .-.-.   1   .
       \|   |  /
      R-.-.-.-.
      |   |   |
      2   .   1
       \  |  /
        .-.-3
        |  /
        .-P-K
          |
          ,-L
          |
        N-,
          |
          ,
          |
          M
```

`,` A Way Through the Snow; `.` Ysolde's Drift; `1` Ysolde's Drift, a lair; `2` Ysolde's Drift, a lair; `3` Ysolde's Drift, a lair; `B` The Pilgrims, a lair; `H` The Top of the Drift; `K` The Cup; `L` The Bell Post; `M` Inside the Snow; `N` A Monk's Niche; `P` The Carters' Shaft; `R` The Breathing Hole, a lair; `W` A Window in the Snow; `Y` The Still Place

Leads on: `drift_head` north to `hospice_yard`; `shaft` down to `foot_of_shaft`.

## The buried road, under the drift

```text
    G
    |
  .-;-.
    |  \
  T-;   ,
    |   |
  .-;-.-,
  | |
  3 ;-,
    |
  .-;-3
    |
    F
    |
  .-;
    |
    E
```

`,` A Hound's Digging; `.` Beside the Wagons; `3` Beside the Wagons, a lair; `;` The Buried Road; `E` The Last Wagon, a lair; `F` The Foot of the Shaft; `G` The Face of the Digging, a boss; `T` The Tally Wagon

Leads on: `foot_of_shaft` up to `shaft`.

## The Relief

```text
              G
              |
    K   p-p-H-p-W
    |   |     |
    D-d-q     O
      |       |
  A-c-c-c-c-c-c-c-B
    |     |     |
  S-c     R-k   c-T
    |     |     |
  V-c     g     c-I
  | |     |     |
  C c-c-c-c-c-c-c-J
          |   |
      E-y-y-y-y-L
              |
              Y
```

`A` The Book of the Lost; `B` The Kennels; `C` The Chapel; `D` The Quiet End; `E` The Stable; `G` The North Gate; `H` The Bend in the Path; `I` The Infirmary; `J` The Sick Beds; `K` The North Window; `L` The Drill Barn; `O` The North Porch; `R` The Refectory; `S` The Warming Room; `T` The Foot of the Tower; `V` The Vestry; `W` The Wash-House; `Y` The Hospice in the Pass; `c` The Cloister; `d` The Dormitory Door; `g` The Garth; `k` The Larder; `p` The Swept Path; `q` The Long Dormitory; `y` The Lower Yard

Leads on: `hospice_yard` south to `drift_head`; `north_gate` north to `field_edge`; `tower_foot` up to `tower_top`.

## The tower of the Relief

```text
T
```

`T` The Horn Tower

Leads on: `tower_top` down to `tower_foot`.

## The Frozen Field

```text
                        Q
                        |
                        a
                        |
  2-Z-1                 a           i-.-3
    |                   |             |
    .           .-I-.   a             .         .-1-J
    |           |       |             |         |
    .           .       a             .         .
    |           |       |             |         |
5-r-r-r-r-r-6-r-r-r-r r-r-7-r-r-7-r-r-r-r-r 4-r-r
  |           |         |     |               |
  .           .         a     .               .
  |           |         |     |               |
D-3           .-3-.-.   g     1         .-P-.-.-2
  |           |         |     |               |
  .           .         a     .               .
  |           |         |     |               |
  r-5-r-4-r N-r-r-6-r-r-r-r r-7-r-r-r-r-6 r-r-4
      |           |     |           |       |
      .           .     a           .       2
      |           |     |           |       |
  H-.-1           .     a           2       .-h
      |           |     |           |       |
      .           .     a           .       .
      |           |     |           |       |
      r-r r-r-6-r-A-5-r-C-W-r-r-4-r-r-r-r-7-.
            |           |       |       |
            .           a       .       .
            |           |       |       |
        K-.-.           f   .-.-.       3-T
            |           |       |       |
            .           a       .       .
            |           |
          4-r-r-r r-r-r-r-r-r-r-r-r-r-5
              |         |           |
              .         a           .
              |         |           |
              .-S-.     a       B-.-.
              |         |
              1         E
```

`.` Behind the Lines; `1` Behind the Lines, a lair; `2` Behind the Lines, a lair; `3` Behind the Lines, a lair; `4` In the Ranks, a lair; `5` In the Ranks, a lair; `6` In the Ranks, a lair; `7` In the Ranks, a lair; `A` The Second Battalion's Colours; `B` The Baggage Lines; `C` The Colours; `D` Drum Hill, a lair; `E` The Edge of the Field; `H` The West Horse Lines; `I` The Engine Teams; `J` The Black Tarn; `K` The Field Kitchens; `N` The Third Line; `P` The Pay Table, a boss; `Q` The Head of the Field; `S` The Surgeons' Tents; `T` The Letter Tree; `W` The Front Rank, by the Colours; `Z` The Way to the Halls; `a` The Marshal's Road; `f` The First Fire-Pit; `g` The Second Fire-Pit; `h` The East Horse Lines; `i` The Remounts; `r` In the Ranks

Leads on: `field_edge` south to `north_gate`; `burned_road` north to `halls_road`; `field_head` north to `wall_road`; `tarn` down to `ice_stair`.

## The Burned Halls

```text
V s 9-s-U     3     3
| | |   |     |     |
s-s-O-s-s .-.-.   E .
| | | |     |  \  | |
8-s-s s 8   2   .-.-.
| |   | |         |  \
s-9-s-G-s         3   .
      |               |\
    2-.   R-7-q-6     B-.
      |   | | | |       |
      .   q-q-Y-q       .-1
      |\  |   | |       |
      T . 7-q 7 J       .
         \ /     \     / \
          .       .-.-.   3
          |       |        \
        2-.     1-.         .
          |       |         |
          .       .-.       3-L
           \     /   \      |
            .   .     .     .
             \ /            |
              .     4-w-w-4-.
              |         | |  \
            C-.     w-w-H-w   .
              |       | | |   |
              2   2 4-D w 5   .-1
               \  |   |       |
                .-.   .       .
                 \|   |       |
                  .-.-.     1-.
                       \    |/
                        .   .
                         \ /
                          .-1
                          |
                          .
                          |
                          A
```

`.` The Black Moor; `1` The Black Moor, a lair; `2` The Black Moor, a lair; `3` The Black Moor, a lair; `4` Wolf Hall, a lair; `5` Wolf Hall, a lair; `6` Hart Hall, a lair; `7` Hart Hall, a lair; `8` The Long Hall, a lair; `9` The Long Hall, a lair; `A` The Road to the Halls; `B` The Kings' Mound, a lair; `C` The Stone That Lies; `D` The Door of Wolf Hall, a lair; `E` The Well of the Long Hall; `G` The Door of the Long Hall, a lair; `H` The Hearth of Wolf Hall; `J` The Door of Hart Hall; `L` The Fold; `O` The Hearth of the Long Hall; `R` The Last Hearth; `T` The Watch Rock, a lair; `U` The Box Bed; `V` The Seat of the Long Hall, a boss; `Y` The Hearth of Hart Hall; `q` Hart Hall; `s` The Long Hall; `w` Wolf Hall

Leads on: `halls_road` south to `burned_road`.

## Under the Ice

```text
                1
                |
                M-.-.-.-.-.
               /           \
              . 3           . 1
             /   \           \|
            3     .   3       .
           /       \ /         \
          .         K           P
          |         |           |
          .         .           .
          |         |           |
          .         .           .
          |         |           |
          2         .           .
          |         |           |
          W-.-.-1-.-2           V
         /           \         /
        .             3-1   3 2
       /               \    |/
      .                 .   .
     /                   \ /
    H                     B
    |                     |
    1                     .
    |                     |
O   .         2           .
|\  |          \          |
1 . .           .         1
   \|          /          |\
    .-.-.-.-.-.           . 2
               \         /
                .       .
                 \     /
                  A   .
                   \ /
                    .
                    |
                    .
                    |
                    S-2
```

`.` Under the Ice; `1` Under the Ice, a lair; `2` Under the Ice, a lair; `3` Under the Ice, a lair; `A` Thwaite's Camp; `B` The Glass Bridge; `H` The Hung Garden; `K` The Barge, a lair; `M` The Drain; `O` The Old Post; `P` The Bridging Train; `S` The Philosopher's Stair; `V` The Lace Hall, a lair; `W` Under the Wall

Leads on: `ice_stair` up to `tarn`; `ice_shaft` down to `foot_of_drain`.

## The bottom of the lake

```text
    D
    |
    .     5
    |      \
    .-5     T
   /         \
  .           4
 /             \
4               5
|               |
.       4       .
|       |       |
C       L       .
|       |       |
.       ~       .
|       |       |
.   4   ~       .
 \ /    |      / \
  .     ~     .   .-4
   \    |    /
    .-~-.-~-.
    |   |
    5   .
    |   |
    .   6
    |   |
    .-N-.
```

`.` The Lower Galleries; `4` The Lower Galleries, a lair; `5` The Lower Galleries, a lair; `6` The Lower Galleries, a lair; `C` The Cloakroom; `D` The Foot of the Drain; `L` The Landlady's Parlour, a boss; `N` The Rent Table; `T` The Nursery, a lair; `~` The Street

Leads on: `foot_of_drain` up to `ice_shaft`.

## The Long Walls: the siege lines

```text
            H                         S
            |                        /
      L     a         t-t-t-K       t
      |     |         |            /
      t     a         4           5
      |     |         |           |
      t     a         t           t
      |     |         |           |
      t   t a t   5   t   4   5   t   4   5
     / \ / \|/ \ / \ / \ / \ / \ / \ / \ /
    5   4   a   t   t   t   t   t   t   t
            |
            a
            |
            a
            |
            G
            |
  M         a     I                 J               B
   \        |      \                |               |
    .       a-.-g   .               .               3
    |       |       |               |               |
    .       a       2               1               .
    |       |       |               |              /
  t . t   t a t   t . t   3   t   t . 2   t   t   t
 / \|/ \ / \|/ \ / \|/ \ / \ /|\ / \|/ \ / \ /|\ /
2   t   1   a   1   t   t   t t t   t   t   1 t t
    |       |       |         |         |     |
    t       a       t         t         t     t
    |       |       |         |         |     |
    2       a       t         1         2     t
    |       |       |         |         |     |
    t       f       t         t         t     t
    |       |       |         |         |     |
  t t t   t a t   t t t   2   t   3   t t 1   E
 / \|/ \ / \|/ \ / \|/ \ / \ / \ / \ / \|/ \ /
1   t   3   a   1   t   t   t   t   t   t   t
            |           |
            a           .
            |           |
      C     a-.-.-F     .-.-Y
      |     |
      .-.-.-a
            |
            A
```

`.` Behind the Wall; `1` The Trenches, a lair; `2` The Trenches, a lair; `3` The Trenches, a lair; `4` The Trenches, a lair; `5` The Trenches, a lair; `A` The Road to the Wall; `B` The Door in the Mountain; `C` The Cold Forge; `E` The Underground Chapel; `F` The Map Hut; `G` The North Gate of the Wall; `H` The Road to the Marshal's Hall; `I` The West Stair; `J` The East Stair; `K` The Parley Stone; `L` The Listening Post; `M` The Head of the Mine; `S` The Far Hole; `Y` Soup, 40 Yards; `a` The Wall Road; `f` The Third Fire-Pit; `g` The Guardroom; `t` The Trenches

Leads on: `wall_road` south to `field_head`; `west_stair` up to `west_stairhead`; `east_stair` up to `east_stairhead`; `mine_mouth` down to `mine_foot`; `hall_road` north to `hall_steps`.

## The wall, on top

```text
                              T
                              |
W-w-1-w-5-w-G-6-w-w-w-w-2-w-5-w-w-7-w-6-w-3-6-w-O-5-4-7-Z
                  |                 |
                  i                 j
```

`1` On the Wall, the First Brazier; `2` On the Wall, the Second Brazier; `3` On the Wall, the Third Brazier; `4` On the Wall, the Fourth Brazier; `5` On the Wall, a lair; `6` On the Wall, a lair; `7` On the Wall, a lair; `G` Over the Gate; `O` The Breach, a lair; `T` The Bastion; `W` The West End of the Wall; `Z` The East End of the Wall; `i` The Head of the West Stair; `j` The Head of the East Stair; `w` On the Wall

Leads on: `west_stairhead` down to `west_stair`; `east_stairhead` down to `east_stair`.

## The mine, under the wall

```text
    P-.-9-.   R
           \ /
M           .
|           |
.           .
|           |
8       K   8
 \      |  /
  .     . .
   \    |/
    .-9-.
    |
    .
    |
    8-.-Q
```

`.` The Mine; `8` The Mine, a lair; `9` The Mine, a lair; `K` The Sappers' Mess; `M` The Foot of the Shaft; `P` The Other Mine, a lair; `Q` Under the Wall, a boss; `R` Where They Stopped

Leads on: `mine_foot` up to `mine_mouth`.

## The Marshal's Hall

```text
              N
              |
s-s-1   p-p-p-p-p-p-p   2-s-s
| |     |     |     |     | |
s-S-s-s-p     A     p-s-s-K-s
|       |     |     |       |
3       p-p-p-J-p-p-p       4
|             |             |
s-s   g-g-g-g-g-g-g-g-g   s-s
  |   |       |       |   |
  s-s-g   5-g-C-g-6   g-s-s
      |       |       |
  T-g-g-g-g-g-g-g-g-g-g-g-U
      |       |       |
h-h   s   7   g   7   s   o-o
| |   |   |   |   |   |   | |
h-H-h-s-s-g-g-g-g-g-s-s-o-O-o
| |   |       |       |   | |
h-8   y-y-y-y-y-y-y-y-y   9-o
      |       |       |
      y-Q-y-y-y-y-y-R-y
              |
              E
```

`1` The Back Passages, a lair; `2` The Back Passages, a lair; `3` The Back Passages, a lair; `4` The Back Passages, a lair; `5` The Great Hall, a lair; `6` The Great Hall, a lair; `7` The Great Hall, a lair; `8` The Black Stables, a lair; `9` The Adjutant's Offices, a lair; `A` The Marshal's Room; `C` The High Table; `E` The Steps of the Hall; `H` The Farrier's Yard, a lair; `J` The Outer Office, a boss; `K` The Kitchens, a lair; `N` The North Door; `O` The Letter Books; `Q` The West Guardhouse, a lair; `R` The East Guardhouse, a lair; `S` The Officers' Mess; `T` The West Turret Stair; `U` The East Turret Stair; `g` The Great Hall; `h` The Black Stables; `o` The Adjutant's Offices; `p` The Private Passages; `s` The Back Passages; `y` The Forecourt

Leads on: `hall_steps` south to `hall_road`; `north_door` north to `country_edge`; `west_turret` up to `west_landing`; `east_turret` up to `east_landing`.

## The gallery over the hall

```text
    r-3-r-r-r-3-r-r
    |     |     |
  B-r     L     r-D
    |     |     |
T-r-r-3-r-r-r-3-r-r-r-r-U
    |     |     |
    C     P     V
```

`3` The Gallery, a lair; `B` The Banner Loft, a lair; `C` The Chaplain's Room; `D` The Treasury, a lair; `L` The Musicians' Gallery; `P` Four Thousand Tags; `T` The West Landing; `U` The East Landing; `V` The Trophies, a lair; `r` The Gallery

Leads on: `west_landing` down to `west_turret`; `east_landing` down to `east_turret`.

## The Hollow King's Country

```text
                          Y
                          |
                          a
                          |
                          8
                          |
        H-d-D             a-a-a
        |                 |    \
        d                 a     a
        |                 |      \
        L                 8       8-a-a
        |                /             \
        a-a-a-8-a-a-a   a               a
       /             \ /                 \
      a               a                   a
     /                |                    \
    a                 a                     K
   /                  |                      \
  M                   a                       a
  |                   |                        \
  a                   7                         a
  |                   |                          \
  7                   a                   i-i-i-i-i
  |                    \                 /         \
  a                     a               4           w w-w
  |                      \             /             \|
  B                       a           i     w-T       w
   \                      |          /     /   \      |
    a       i-i-3-i-4-i-i-F-i-i-3-i-i     w     w     5
     \     /              |               |           |
      a   i               a               6           w
       \ /                 \              |          /
        1                   a             w         w
        |                    \            |        /
  S-v-2-v                     f           5-w-5-w-6
  |     |                     |          /         \
  v     W                     a         w           w
  |     |                     |        /             \
G-v-2-1-v-v-a                 a       w-w             w
             \                |      /
              a               a-w-w-C
               \             /
                a           a
                 \         /
                  7-a-a-a-a
                          |
                          1
                          |
                          a
                          |
                          E
```

`1` A White Road, a lair; `2` Upper Hollin, a lair; `3` The Still River, a lair; `4` The Still River, a lair; `5` The White Wood, a lair; `6` The White Wood, a lair; `7` A White Road, a lair; `8` A White Road, a lair; `B` The Lych-Gate; `C` The Cottage at the End; `D` Dinner, a boss; `E` North of Everything; `F` The Ford; `G` Hollin Green, a lair; `H` The Entrance Hall, a lair; `K` The Last Farm; `L` The Lodge Gates, a lair; `M` The White Church, a lair; `S` The House with the Blue Door; `T` The Stag's Glade, a lair; `W` The Bailiff's House, a lair; `Y` The End of the Road; `a` A White Road; `d` The Long Drive; `f` The Fourth Fire-Pit; `i` The Still River; `v` Upper Hollin; `w` The White Wood

Leads on: `country_edge` south to `north_door`; `seat_road` north to `hill_foot`.

## The Seat

```text
        K
        |
  c-5-c-A-c-6-c
  |           |
  c   c-c-c   c
  |   |   |   |
  L   6   5   D
  |   |   |   |
  c-c-c   c-c-c
       \ /
        G
        |
6-c-c-c-c-c-c-c-5
|               |
c     P-c-H     c
|       |       |
c-c-5-c-c-c-6-c-c
        |
        F
        |
        E
```

`5` The Kneeling Hill, a lair; `6` The Kneeling Hill, a lair; `A` Before the Seat, a lair; `D` The Heralds' Stand, a lair; `E` The Foot of the Hill; `F` The First Step, a lair; `G` The Champion's Gate, a lair; `H` The Beacon; `K` The Seat, a boss; `L` The Ladies, a lair; `P` The Watchman's Shelter; `c` The Kneeling Hill

Leads on: `hill_foot` south to `seat_road`.
