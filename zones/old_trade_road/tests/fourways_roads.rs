//! The six roads out of Fourways (fourways/roads_out.lua): where they go, where they stop, what lives on them, and
//! the gates they come in by.

use crate::old_trade_road::{
    EAST, NORTH, NORTHEAST, NORTHWEST, SOUTH, SOUTHEAST, SOUTHWEST, WEST, at, named, world,
};
use crate::old_trade_road_bull_yard::{monsters, name_of, player, put};
use crate::old_trade_road_shrine::lines;

use std::collections::{BTreeMap, BTreeSet};

use silvermere_engine::World;
use silvermere_engine::lua::{self, rooms};
use silvermere_engine::movement::move_user::move_user;
use silvermere_types::ids::RoomKey;

/// Each road: its rooms' prefix, its gate, the first step out, and where it ends.
pub const ROADS: [(&str, &str, i16, &str); 6] = [
    ("west", "west_gate", WEST, "Where the Forest Closes"),
    ("northwest", "west_gate", NORTHWEST, "The Lip of the Gorge"),
    ("pass", "north_gate", NORTH, "The Snowed Pass"),
    ("northeast", "east_gate", NORTHEAST, "The Gate in the Wall"),
    ("east", "east_gate", EAST, "The Ferry Landing"),
    ("southeast", "east_gate", SOUTHEAST, "The Landslide"),
];

pub fn road(name: &str, n: usize) -> RoomKey {
    named(&format!("{name}_road_{n}"))
}

pub fn step(dir: i16) -> (i32, i32) {
    match dir {
        NORTH => (0, 1),
        SOUTH => (0, -1),
        EAST => (1, 0),
        WEST => (-1, 0),
        NORTHEAST => (1, 1),
        NORTHWEST => (-1, 1),
        SOUTHEAST => (1, -1),
        SOUTHWEST => (-1, -1),
        _ => panic!("no such step: {dir}"),
    }
}

/// The exits of a room that go somewhere: (direction, room).
fn exits(w: &World, key: RoomKey) -> Vec<(i16, RoomKey)> {
    let room = w.room(key).unwrap();
    (0..8)
        .filter(|&d| room.exits[d as usize].target.0 != 0)
        .map(|d| (d, RoomKey::new(key.map.0, room.exits[d as usize].target.0)))
        .collect()
}

#[test]
fn nothing_crosses_itself_or_anything_else() {
    let w = world();
    // every room of the old trade road past the bridge, the post and the six roads, from the south end of the
    // bridge: each where its exits put it
    let start = named("trade_road_46");
    let mut where_is = BTreeMap::from([(start, (-45, 42))]);
    let mut queue = vec![start];
    let mut sides = BTreeSet::new();
    while let Some(key) = queue.pop() {
        let here = where_is[&key];
        for (dir, to) in exits(&w, key) {
            // not back down the old road
            if key == start && dir != NORTH {
                continue;
            }
            let (x, y) = step(dir);
            let there = (here.0 + x, here.1 + y);
            // the middle of the way between, doubled: two diagonals that cross share it
            sides.insert((
                (here.0 + there.0, here.1 + there.1),
                key.min(to),
                key.max(to),
            ));
            match where_is.get(&to) {
                Some(&seen) => assert_eq!(seen, there, "{key:?} to {to:?}"),
                None => {
                    where_is.insert(to, there);
                    queue.push(to);
                }
            }
        }
    }
    // 3 on the bridge, 60 of road, 25 of the post, 6 roads of 20
    assert!(where_is.len() >= 3 + 60 + 25 + 120, "{}", where_is.len());
    let mut taken = BTreeMap::new();
    for (&key, &square) in &where_is {
        let there = taken.insert(square, key);
        assert_eq!(there, None, "{key:?} is on top of another at {square:?}");
    }
    let mut middles = BTreeSet::new();
    for (middle, a, b) in sides {
        assert!(middles.insert(middle), "{a:?} to {b:?} crosses another way");
    }
    for (name, at) in [
        ("fourways_south_gate", (1, 81)),
        ("fourways_crossroads", (1, 83)),
        ("fourways_west_gate", (-3, 83)),
        ("fourways_east_gate", (5, 83)),
        ("fourways_north_gate", (1, 85)),
    ] {
        assert_eq!(where_is[&named(name)], at, "{name}");
    }
    lua::stop();
}

#[test]
fn twenty_rooms_each_and_every_one_stops() {
    let mut w = world();
    let id = player(&mut w, "Ayla", named("fourways_crossroads"));
    for (name, gate, first, end) in ROADS {
        let gate = named(&format!("fourways_{gate}"));
        put(&mut w, id, gate);
        assert!(move_user(&mut w, id, first, 0), "out on {name}");
        for n in 1..=20 {
            let key = road(name, n);
            assert_eq!(at(&w, id), key, "{name} {n}");
            let room = w.room(key).unwrap();
            assert!(room.desc.iter().all(|l| l.len() <= 70), "{name} {n}");
            // the exits' sentence is the last thing said, so it all fitted
            let desc = room.desc.join(" ");
            let desc = desc.trim_end();
            assert!(
                desc.contains(" The road ") && desc.ends_with('.'),
                "{name} {n}: {desc}"
            );
            let ways = exits(&w, key);
            let back = if n == 1 { gate } else { road(name, n - 1) };
            if n == 20 {
                assert_eq!(room.name, end);
                assert_eq!(ways.len(), 1, "{name} stops");
                assert_eq!(ways[0].1, back);
            } else {
                assert_eq!(ways.len(), 2, "{name} {n}");
                let on = ways.iter().find(|(_, to)| *to != back).unwrap().0;
                assert!(move_user(&mut w, id, on, 0), "{name} {n}");
            }
        }
    }
    lua::stop();
}

#[test]
fn two_or_three_dens_a_road_well_away_from_the_gates() {
    let mut w = world();
    let id = player(&mut w, "Ayla", named("fourways_crossroads"));
    let mut who = BTreeSet::new();
    for (name, ..) in ROADS {
        let mut dens = BTreeSet::new();
        for _ in 0..6 {
            for n in 1..=20 {
                put(&mut w, id, road(name, n));
                for m in monsters(&w, road(name, n)) {
                    dens.insert(n);
                    who.insert(name_of(&w, m));
                    silvermere_engine::monsters::owned::despawn(&mut w, m);
                }
            }
            rooms::run_queued(&mut w);
        }
        assert!((2..=3).contains(&dens.len()), "{name}: {dens:?}");
        assert!(dens.iter().all(|&n| n > 4 && n < 20), "{name}: {dens:?}");
    }
    let kinds = [
        "gnoll axeman",
        "gnoll scout",
        "hobgoblin",
        "orc berserker",
        "orc warrior",
    ];
    assert_eq!(who, kinds.map(String::from).into());
    lua::stop();
}

#[test]
fn an_outlaw_is_turned_away_from_every_gate() {
    let mut w = world();
    let id = player(&mut w, "Ayla", named("north_road_60"));
    let mut ways: Vec<(RoomKey, i16, RoomKey)> =
        vec![(named("north_road_60"), NORTH, named("fourways_south_gate"))];
    for (name, gate, first, _) in ROADS {
        // back the way it went out
        let back = match first {
            NORTH => SOUTH,
            EAST => WEST,
            WEST => EAST,
            NORTHEAST => SOUTHWEST,
            SOUTHEAST => NORTHWEST,
            NORTHWEST => SOUTHEAST,
            _ => panic!("{first}"),
        };
        ways.push((road(name, 1), back, named(&format!("fourways_{gate}"))));
    }
    for (from, dir, gate) in ways {
        put(&mut w, id, from);
        lines(&mut w, id);
        crate::casting::plr(&mut w, id).evil = 40;
        move_user(&mut w, id, dir, 0);
        assert_eq!(at(&w, id), from);
        let seen = lines(&mut w, id).join("\n");
        assert!(seen.contains("enough of your sort outside"), "{seen}");
        crate::casting::plr(&mut w, id).evil = 39;
        assert!(move_user(&mut w, id, dir, 0));
        assert_eq!(at(&w, id), gate);
    }
    lua::stop();
}
