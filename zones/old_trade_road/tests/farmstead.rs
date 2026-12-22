//! The ruined farmstead (old_trade_road/ruined_farmstead.lua): the lane from the road's fork,
//! the farmhouse, the path behind it, the barn, the bull's pasture and the corn maze.

use crate::casting::lines;
use crate::old_trade_road::{
    EAST, GATE, NORTH, NORTHEAST, NORTHWEST, SOUTH, SOUTHEAST, SOUTHWEST, WEST, at, known,
    monster_in, named, world,
};

use std::collections::{BTreeMap, BTreeSet};

use silvermere_engine::commands::input::execute_input;
use silvermere_engine::lua::{self, rooms};
use silvermere_engine::movement::move_user::{move_user, set_user_location};
use silvermere_engine::{SessionId, World};
use silvermere_testkit::fixtures::base::enter;
use silvermere_types::enums::{ExitType, MessageLevel, MonsterType, RoomType};
use silvermere_types::ids::{MonsterNo, RoomKey};
use silvermere_types::records::Room;

const UP: i16 = 8;
const DOWN: i16 = 9;

/// The way back from a direction.
fn back(dir: i16) -> i16 {
    match dir {
        NORTH => SOUTH,
        SOUTH => NORTH,
        EAST => WEST,
        WEST => EAST,
        NORTHEAST => SOUTHWEST,
        SOUTHWEST => NORTHEAST,
        NORTHWEST => SOUTHEAST,
        SOUTHEAST => NORTHWEST,
        UP => DOWN,
        DOWN => UP,
        _ => panic!("no direction {dir}"),
    }
}

/// A farmstead room by its name in the pack, without `olgam_`: `farmstead_fork`.
fn farm(name: &str) -> RoomKey {
    named(&format!("olgam_{name}"))
}

/// The room `dir` leads to from `key`, on the same map.
fn leads(w: &World, key: RoomKey, dir: i16) -> Option<RoomKey> {
    let e = w.room(key).unwrap().exits[dir as usize];
    (e.target.0 != 0).then(|| RoomKey::new(key.map.0, e.target.0))
}

fn desc(w: &World, key: RoomKey) -> String {
    w.room(key).unwrap().desc.join(" ")
}

/// Ayla, standing in `key`.
fn ayla(w: &mut World, key: RoomKey) -> SessionId {
    let id = enter(w, "Ayla", GATE.room.0, MessageLevel::Low);
    set_user_location(w, id, key, true);
    lines(w, id);
    id
}

/// The kinds of the monsters in a room.
fn kinds(w: &World, key: RoomKey) -> Vec<MonsterNo> {
    w.room_state[&key]
        .monsters
        .iter()
        .filter(|m| m.0 != 0)
        .map(|m| w.active_monsters.peek(*m).unwrap().knownnum)
        .collect()
}

/// Group, level band, most monsters and minutes after a kill.
fn band(r: &Room) -> (i16, i32, i32, i32, i32) {
    (
        r.mongroup,
        r.minlevel as i32,
        r.maxlevel as i32,
        r.maxmonsters as i32,
        r.regendelay as i32,
    )
}

/// Checks a `width` by `height` field of rooms named `<base>_x_y`: x runs east, y north, each
/// room joined to its neighbours, and no way out of the sides but through `gates` (a room, a
/// direction and where it leads). `renamed` are the rooms with a name of their own.
fn check_grid(
    w: &World,
    base: &str,
    (width, height): (i32, i32),
    renamed: &[((i32, i32), &str)],
    gates: &[((i32, i32), i16, RoomKey)],
) {
    let key = |x: i32, y: i32| match renamed.iter().find(|r| r.0 == (x, y)) {
        Some((_, name)) => farm(name),
        None => farm(&format!("{base}_{x}_{y}")),
    };
    for x in 0..width {
        for y in 0..height {
            for dir in 0..10 {
                let (nx, ny) = match dir {
                    NORTH => (x, y + 1),
                    SOUTH => (x, y - 1),
                    EAST => (x + 1, y),
                    WEST => (x - 1, y),
                    _ => (-1, -1),
                };
                let inside = (0..width).contains(&nx) && (0..height).contains(&ny);
                let gate = gates.iter().find(|g| g.0 == (x, y) && g.1 == dir);
                let expected = if inside {
                    Some(key(nx, ny))
                } else {
                    gate.map(|g| g.2)
                };
                assert_eq!(
                    leads(w, key(x, y), dir),
                    expected,
                    "{base} {x},{y} direction {dir}"
                );
            }
        }
    }
}

// ---- the whole map ----

// Every room of the road's map can be walked to from the gate, and every exit has its way
// back. (The game trail's way in is GO TRAIL, off the road's room 6.)
#[test]
fn every_room_is_reached_and_every_exit_leads_back() {
    let w = world();
    let on_map: BTreeSet<u32> = w
        .rooms
        .keys()
        .filter(|k| k.map.0 == 18)
        .map(|k| k.room.0)
        .collect();
    let mut seen = BTreeSet::from([1]);
    let mut next = vec![1];
    while let Some(n) = next.pop() {
        for (dir, e) in w
            .room(RoomKey::new(18, n))
            .unwrap()
            .exits
            .iter()
            .enumerate()
        {
            if e.target.0 == 0 || e.kind == ExitType::MapChange {
                continue;
            }
            let to = e.target.0;
            assert!(
                on_map.contains(&to),
                "room {n} leads to {to}, which isn't there"
            );
            assert_eq!(
                leads(&w, RoomKey::new(18, to), back(dir as i16)),
                Some(RoomKey::new(18, n)),
                "from {n} to {to} and back"
            );
            if seen.insert(to) {
                next.push(to);
            }
        }
    }
    assert_eq!(seen, on_map);
    lua::stop();
}

// A description built from parts can come out with a hole in it: a missing verb is written
// `nil`. And the game's text is CP437, so curly quotes and long dashes don't reach a player.
#[test]
fn no_description_has_a_hole_or_a_character_the_game_cannot_send() {
    let w = world();
    for (key, room) in w.rooms.iter().filter(|(k, _)| k.map.0 == 18) {
        let text = room.desc.join(" ");
        assert!(!text.trim().is_empty(), "{key:?} has a description");
        assert!(!text.contains("nil "), "{key:?}: {text}");
        assert!(!text.contains('%'), "{key:?}: {text}");
        assert!(text.is_ascii() && room.name.is_ascii(), "{key:?}: {text}");
    }
    lua::stop();
}

// ---- the fork and the lane ----

#[test]
fn the_fork_is_step_19_of_the_road_and_its_sign_can_be_read() {
    let mut w = world();
    let fork = farm("farmstead_fork");
    assert_eq!(fork, RoomKey::new(18, 19));
    assert_eq!(w.room(fork).unwrap().name, "The Farmstead Fork");
    assert_eq!(leads(&w, fork, SOUTH), Some(RoomKey::new(18, 18)));
    assert_eq!(leads(&w, fork, NORTH), Some(RoomKey::new(18, 20)));
    assert!(desc(&w, fork).contains("lane runs northeast"));

    let id = ayla(&mut w, fork);
    let watcher = enter(&mut w, "Bryn", GATE.room.0, MessageLevel::Low);
    set_user_location(&mut w, watcher, fork, true);
    lines(&mut w, id);
    lines(&mut w, watcher);
    let said = |w: &mut World, line: &str| {
        execute_input(w, id, line, false);
        lines(w, id).join(" ")
    };
    let seen = said(&mut w, "read sign");
    assert!(seen.contains("The Olgam Farm - Beef for sale!"), "{seen}");
    let seen = lines(&mut w, watcher).join(" ");
    assert!(seen.contains("Ayla reads the old signpost."), "{seen}");
    let seen = said(&mut w, "read");
    assert!(
        seen.contains("Read what? There is a sign here with directions on it."),
        "{seen}"
    );
    assert_eq!(at(&w, id), fork, "nobody moves");
    // the sign is only here
    set_user_location(&mut w, id, RoomKey::new(18, 18), true);
    lines(&mut w, id);
    let seen = said(&mut w, "read sign");
    assert!(!seen.contains("Beef for sale"), "{seen}");
    lua::stop();
}

#[test]
fn the_lane_winds_from_the_fork_to_the_farmhouse_and_back() {
    const LANE: [i16; 22] = [
        NORTHEAST, NORTHEAST, NORTH, NORTH, NORTH, NORTHEAST, NORTH, NORTH, NORTHEAST, NORTH,
        NORTHWEST, NORTH, NORTH, NORTH, NORTHEAST, NORTH, NORTHEAST, NORTHWEST, NORTH, NORTH,
        NORTHWEST, NORTH,
    ];
    let mut w = world();
    let id = ayla(&mut w, farm("farmstead_fork"));
    for (i, dir) in LANE.into_iter().enumerate() {
        assert!(move_user(&mut w, id, dir, 0), "step {}", i + 1);
        let to = match i + 1 {
            22 => farm("farmstead_farmhouse_entrance"),
            n => farm(&format!("farmstead_lane_{n}")),
        };
        assert_eq!(at(&w, id), to, "step {}", i + 1);
    }
    for dir in LANE.into_iter().rev() {
        assert!(move_user(&mut w, id, back(dir), 0));
    }
    assert_eq!(at(&w, id), farm("farmstead_fork"));
    lua::stop();
}

#[test]
fn three_ambushes_wait_on_the_lane() {
    let mut w = world();
    let toad = known(&w, "giant cane toad").number;
    let cicada = known(&w, "carniverous giant cicada").number;
    let goblin = known(&w, "goblin tribesman").number;
    let hexer = known(&w, "goblin hexer").number;
    let dog = MonsterNo(50);
    let id = ayla(&mut w, farm("farmstead_lane_1"));
    for (n, hint, delay, list) in [
        (4, "The body of a farmer", 2, [toad, dog, cicada]),
        (6, "blocks the middle of the lane", 3, [toad, dog, cicada]),
        (8, "used by goblins to waylay", 4, [toad, goblin, hexer]),
    ] {
        let key = farm(&format!("farmstead_lane_{n}"));
        assert!(desc(&w, key).contains(hint), "lane {n}: {}", desc(&w, key));
        assert_eq!(band(w.room(key).unwrap()), (1, 0, 0, 2, delay), "lane {n}");
        // two come at once when a player's there, both from the room's own list
        assert_eq!(kinds(&w, key), [], "lane {n}, nobody there");
        set_user_location(&mut w, id, key, true);
        rooms::tick(&mut w);
        let here = kinds(&w, key);
        assert_eq!(here.len(), 2, "lane {n}: {here:?}");
        assert!(here.iter().all(|k| list.contains(k)), "lane {n}: {here:?}");
        // and no more after them
        rooms::tick(&mut w);
        assert_eq!(kinds(&w, key).len(), 2, "lane {n}, the next round");
    }
    // the rest of the lane has the road's wanderers
    for n in [1, 5, 7, 9, 21] {
        let r = w.room(farm(&format!("farmstead_lane_{n}"))).unwrap();
        assert_eq!(band(r), (1, 3, 5, 2, 3), "lane {n}");
    }
    lua::stop();
}

// ---- the farmhouse ----

#[test]
fn the_farmhouse_rooms_join_up() {
    let w = world();
    let entrance = farm("farmstead_farmhouse_entrance");
    let kitchen = farm("farmstead_farmhouse_kitchen");
    let hall = |n: u32| farm(&format!("farmstead_farmhouse_hallway_{n}"));
    for (from, dir, to, name) in [
        (entrance, EAST, kitchen, "Ruined Farmhouse, Kitchen"),
        (kitchen, NORTH, named("larder"), "Ruined Farmhouse, Larder"),
        (
            entrance,
            NORTH,
            named("sitting_room"),
            "Ruined Farmhouse, Sitting Room",
        ),
        (entrance, WEST, hall(1), "Ruined Farmhouse, Hallway"),
        (hall(1), WEST, hall(2), "Ruined Farmhouse, Hallway"),
        (hall(2), WEST, hall(3), "Ruined Farmhouse, Hallway"),
        (hall(3), WEST, hall(4), "Ruined Farmhouse, Hallway"),
        (
            hall(1),
            NORTH,
            farm("farmstead_farmhouse_master_bedroom"),
            "Ruined Farmhouse, Master Bedroom",
        ),
        (
            hall(2),
            NORTH,
            farm("farmstead_farmhouse_older_boys_room"),
            "Ruined Farmhouse, Older Boys' Room",
        ),
        (
            hall(3),
            NORTH,
            farm("farmstead_farmhouse_childrens_room"),
            "Ruined Farmhouse, Children's Room",
        ),
        (
            hall(4),
            NORTH,
            farm("farmstead_farmhouse_study"),
            "Ruined Farmhouse, Study",
        ),
        (
            hall(4),
            UP,
            farm("farmstead_farmhouse_attic_0_0"),
            "Ruined Farmhouse, Attic",
        ),
    ] {
        assert_eq!(leads(&w, from, dir), Some(to), "to {name}");
        let room = w.room(to).unwrap();
        assert_eq!(room.name, name);
        assert_eq!(band(room), (1, 3, 5, 2, 3), "{name}");
    }
    // the hallway ends at the attic's trapdoor
    assert_eq!(leads(&w, hall(4), WEST), None);
    assert!(desc(&w, hall(4)).contains("A door leading into the ceiling lies open"));
    for n in 1..=4 {
        let text = desc(&w, hall(n));
        assert!(text.contains("The hallway continues to the"), "{n}: {text}");
    }
    lua::stop();
}

#[test]
fn the_attic_is_six_rooms_by_two_over_the_hallways_end() {
    let w = world();
    let hall = farm("farmstead_farmhouse_hallway_4");
    check_grid(
        &w,
        "farmstead_farmhouse_attic",
        (6, 2),
        &[],
        &[((0, 0), DOWN, hall)],
    );
    let window = farm("farmstead_farmhouse_attic_5_0");
    assert!(desc(&w, window).contains("A cracked window frames the withered corn field"));
    lua::stop();
}

// ---- behind the farmhouse ----

// From the cornfield west to the barn, eleven rooms, passing the farmhouse's back door and
// the gate to the pasture.
#[test]
fn the_back_path_joins_the_cornfield_the_house_the_pasture_and_the_barn() {
    let w = world();
    let corn = farm("farmstead_cornfield_entrance");
    let junction = farm("farmstead_farm_path_junction_1");
    let barn = farm("farmstead_barn_entrance");
    let mut here = corn;
    for n in 1..=12 {
        here = leads(&w, here, WEST).unwrap_or_else(|| panic!("no way on at {n}"));
        let expected = match n {
            6 => junction,
            12 => barn,
            _ => farm(&format!("farmstead_farm_path_{n}")),
        };
        assert_eq!(here, expected, "room {n}");
    }
    assert_eq!(leads(&w, junction, SOUTH), Some(named("sitting_room")));
    assert_eq!(leads(&w, named("sitting_room"), NORTH), Some(junction));
    assert_eq!(leads(&w, junction, NORTH), Some(farm("bull_yard_5_0")));
    assert_eq!(leads(&w, corn, EAST), Some(farm("cornfield_maze_0_0")));

    let path = |n: u32| farm(&format!("farmstead_farm_path_{n}"));
    assert!(desc(&w, path(4)).contains("the brutalized corpse of a goblin"));
    assert!(desc(&w, path(7)).contains("a severed human hand"));
    assert_eq!(band(w.room(path(1)).unwrap()), (1, 4, 6, 2, 3));
    assert_eq!(band(w.room(corn).unwrap()), (1, 5, 8, 2, 3));
    // the back door and the barn's entrance are quiet
    for key in [junction, barn] {
        assert_eq!(band(w.room(key).unwrap()), (0, 0, 0, 0, 0), "{key:?}");
    }
    lua::stop();
}

#[test]
fn the_barn_is_six_rooms_by_three_with_its_entrance_on_the_east() {
    let w = world();
    let path = farm("farmstead_farm_path_11");
    check_grid(
        &w,
        "farmstead_barn",
        (6, 3),
        &[((5, 1), "farmstead_barn_entrance")],
        &[((5, 1), EAST, path)],
    );
    let entrance = w.room(farm("farmstead_barn_entrance")).unwrap();
    assert_eq!(entrance.name, "The Ruined Barn Entrance");
    let inside = w.room(farm("farmstead_barn_0_0")).unwrap();
    assert_eq!(inside.name, "Ruined Farmstead, Barn");
    assert_eq!(band(inside), (1, 4, 6, 2, 3));
    lua::stop();
}

// ---- the bulls ----

/// The rooms of the map that are a lair of `kind`.
fn lairs_of(w: &World, kind: MonsterNo) -> Vec<RoomKey> {
    w.rooms
        .iter()
        .filter(|(k, r)| k.map.0 == 18 && r.genmonster == kind)
        .map(|(k, _)| *k)
        .collect()
}

#[test]
fn the_pasture_is_twelve_rooms_by_eight_and_holds_the_old_bull() {
    let mut w = world();
    let gate = farm("farmstead_farm_path_junction_1");
    check_grid(&w, "bull_yard", (12, 8), &[], &[((5, 0), SOUTH, gate)]);
    let plain = w.room(farm("bull_yard_0_0")).unwrap();
    assert_eq!(band(plain), (1, 4, 8, 2, 3));

    let lair = farm("bull_yard_6_4");
    let bull = known(&w, "Old Bull");
    assert_eq!(lairs_of(&w, bull.number), [lair], "his only place");
    let r = w.room(lair).unwrap();
    assert_eq!(
        (r.room_type, r.maxmonsters, r.regendelay),
        (RoomType::Lair, 1, 2)
    );
    // walk in on him
    let id = ayla(&mut w, farm("bull_yard_6_3"));
    assert!(move_user(&mut w, id, NORTH, 0));
    assert_eq!(at(&w, id), lair);
    monster_in(&w, lair, "Old Bull");
    assert_eq!(kinds(&w, lair).len(), 1, "alone");
    lua::stop();
}

#[test]
fn the_corn_maze_is_twenty_rooms_square_and_holds_the_drunk_bull() {
    let mut w = world();
    let corn = farm("farmstead_cornfield_entrance");
    check_grid(&w, "cornfield_maze", (20, 20), &[], &[((0, 0), WEST, corn)]);
    let plain = w.room(farm("cornfield_maze_19_19")).unwrap();
    assert_eq!(band(plain), (1, 4, 8, 2, 3));

    let lair = farm("cornfield_maze_10_10");
    let bull = known(&w, "Bull");
    assert_eq!(lairs_of(&w, bull.number), [lair], "his only place");
    let r = w.room(lair).unwrap();
    assert_eq!(
        (r.room_type, r.maxmonsters, r.regendelay),
        (RoomType::Lair, 1, 2)
    );
    let id = ayla(&mut w, farm("cornfield_maze_9_10"));
    assert!(move_user(&mut w, id, EAST, 0));
    monster_in(&w, lair, "Bull");
    assert_eq!(kinds(&w, lair).len(), 1, "alone");
    lua::stop();
}

#[test]
fn the_bulls_are_the_farms_hardest_monsters() {
    let w = world();
    // hit points, armour, damage resistance, magic resistance, experience; then each
    // attack's chance (kept as a running total), accuracy, damage and energy
    for (name, stats, attacks) in [
        (
            "Old Bull",
            (240, 45, 2, 60, 1200),
            [
                (40, 140, 4, 16, 350),
                (80, 170, 12, 70, 800),
                (100, 110, 4, 12, 200),
            ],
        ),
        (
            "Bull",
            (275, 35, 6, 40, 1500),
            [
                (20, 110, 4, 22, 350),
                (70, 60, 40, 120, 800),
                (100, 90, 4, 18, 200),
            ],
        ),
    ] {
        let m = known(&w, name);
        assert_eq!((m.maxhp, m.ac, m.dr, m.magicres, m.exp), stats, "{name}");
        // no room's level band reaches 0: a bull spawns only in his lair. The old bull is
        // moved by his script, so the game mustn't wander him as well
        let montype = match name {
            "Old Bull" => MonsterType::Lair,
            _ => MonsterType::Wanderer,
        };
        assert_eq!((m.montype, m.genindex), (montype, 0));
        let mut verbs = BTreeMap::new();
        for (i, a) in m.attacks[..3].iter().enumerate() {
            assert_eq!(
                (a.pct, a.accuracy, a.min, a.max, a.energy),
                attacks[i],
                "{name}'s attack {i}"
            );
            verbs.insert(i, w.messages[&a.hitmsg].msgs[0].clone());
        }
        assert!(
            verbs[&0].contains("gores")
                && verbs[&1].contains("tramples")
                && verbs[&2].contains("kicks"),
            "{name}: {verbs:?}"
        );
    }
    lua::stop();
}
