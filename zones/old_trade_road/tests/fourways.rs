//! The way over the gorge and the trade post at its end (fourways/): the bridge, the 60 rooms of road and who's on
//! them, and Fourways with its people and its gates.

use crate::old_trade_road::{
    EAST, NORTH, NORTHEAST, NORTHWEST, SOUTH, SOUTHEAST, SOUTHWEST, WEST, at, named, world,
};
use crate::old_trade_road_bull_yard::{monsters, name_of, player, put, room_of};
use crate::old_trade_road_goatpath::put_monster;
use crate::old_trade_road_maze::say;
use crate::old_trade_road_shrine::lines;

use std::collections::{BTreeMap, BTreeSet};

use silvermere_engine::World;
use silvermere_engine::lua::{self, rooms};
use silvermere_engine::monsters::move_monster::move_monster;
use silvermere_engine::movement::move_user::move_user;
use silvermere_types::ids::RoomKey;

/// The road's way from the north end of the bridge, and its last step into the gate.
const WAY: &str = "N NW N NW N N N NE N NE N NE NE E NE N NE E NE NE E E SE E NE E NE NE E NE \
    E E SE E NE NE E NE E NE NE E NE E E NE N NE E NE NE E NE NE E NE E E NE N N";

/// The post's rooms, and who is in each.
const POST: [(&str, &str); 25] = [
    ("south_gate", "gate guard"),
    ("south_lane", ""),
    ("crossroads", "townsman"),
    ("north_lane", ""),
    ("north_gate", "gate guard"),
    ("street_w1", ""),
    ("street_w2", "townswoman"),
    ("street_w3", ""),
    ("west_gate", "gate guard"),
    ("street_e1", "townsman"),
    ("street_e2", ""),
    ("street_e3", ""),
    ("east_gate", "gate guard"),
    ("stables", "ostler"),
    ("chandler", "chandler"),
    ("tower_hall", "Aldous Pell"),
    ("inn", "innkeeper"),
    ("bank", "counting-house clerk"),
    ("healer", "post healer"),
    ("tannery", "tanner"),
    ("smithy", "post smith"),
    ("general_store", "storekeeper"),
    ("guildhall", "guildmaster"),
    ("wagon_yard", "yardmaster"),
    ("guard_house", "gate captain"),
];

fn post(name: &str) -> RoomKey {
    named(&format!("fourways_{name}"))
}

fn road(n: usize) -> RoomKey {
    named(&format!("north_road_{n}"))
}

fn step(dir: i16) -> (i32, i32) {
    match dir {
        NORTH => (0, 1),
        SOUTH => (0, -1),
        EAST => (1, 0),
        WEST => (-1, 0),
        NORTHEAST => (1, 1),
        NORTHWEST => (-1, 1),
        SOUTHEAST => (1, -1),
        SOUTHWEST => (-1, -1),
        _ => panic!("no such step on the road: {dir}"),
    }
}

/// One of the way's steps, by its short name.
fn dir(short: &str) -> i16 {
    match short {
        "N" => NORTH,
        "NE" => NORTHEAST,
        "E" => EAST,
        "SE" => SOUTHEAST,
        "NW" => NORTHWEST,
        _ => panic!("{short}"),
    }
}

/// What a room says, checked to fit the screen.
fn desc(w: &World, key: RoomKey) -> String {
    let desc = &w.room(key).unwrap().desc;
    assert!(desc.iter().all(|l| l.len() <= 70), "{desc:?}");
    desc.join(" ")
}

#[test]
fn the_way_goes_over_the_gorge_and_never_crosses_itself() {
    let mut w = world();
    let id = player(&mut w, "Ayla", named("trade_road_46"));
    let mut here = (-45, 42); // from the fountain: design/trade_town.md, section 2
    let mut seen = BTreeSet::from([here]);
    let mut rooms = vec![named("gorge_bridge_middle"), named("gorge_bridge_north")];
    rooms.extend((1..=60).map(road));
    rooms.push(post("south_gate"));
    let steps: Vec<i16> = [NORTH, NORTH]
        .into_iter()
        .chain(WAY.split_whitespace().map(dir))
        .collect();
    assert_eq!(steps.len(), rooms.len());
    for (dir, key) in steps.into_iter().zip(rooms) {
        assert!(move_user(&mut w, id, dir, 0), "into {key:?}");
        assert_eq!(at(&w, id), key);
        desc(&w, key);
        let (x, y) = step(dir);
        here = (here.0 + x, here.1 + y);
        assert!(seen.insert(here), "it crosses itself at {here:?}");
        // and back again
        let back = w.room(key).unwrap().exits.iter();
        assert!(back.filter(|e| e.target.0 != 0).count() >= 2, "{key:?}");
    }
    assert_eq!(here, (1, 81), "straight north of the fountain");
    assert!(move_user(&mut w, id, SOUTH, 0));
    assert_eq!(at(&w, id), road(60));
    lua::stop();
}

#[test]
fn it_gets_harder_the_further_you_go() {
    let mut w = world();
    let id = player(&mut w, "Ayla", named("trade_road_46"));
    // by which third of the road it is: who was there, and the most at once
    let mut who: BTreeMap<usize, BTreeSet<String>> = BTreeMap::new();
    let mut most = [0; 3];
    for _ in 0..12 {
        for n in 1..=60 {
            put(&mut w, id, road(n));
            let here = monsters(&w, road(n));
            assert!(here.is_empty() || n <= 56, "room {n} is kept clear");
            most[(n - 1) / 20] = here.len().max(most[(n - 1) / 20]);
            for m in here {
                let name = name_of(&w, m);
                who.entry((n - 1) / 20).or_default().insert(name);
                silvermere_engine::monsters::owned::despawn(&mut w, m);
            }
        }
        rooms::run_queued(&mut w);
    }
    assert_eq!(most, [1, 2, 2]);
    let names = |list: &[&str]| list.iter().map(|s| s.to_string()).collect::<BTreeSet<_>>();
    assert_eq!(
        who[&0],
        names(&[
            "goblin warrior",
            "half-orc mercenary",
            "orc berserker",
            "orc sentry",
            "orc warrior"
        ])
    );
    assert_eq!(
        who[&1],
        names(&["gnoll scout", "orc berserker", "orc warrior"])
    );
    assert_eq!(
        who[&2],
        names(&[
            "gnoll axeman",
            "gnoll scout",
            "hobgoblin",
            "orc berserker",
            "orc warrior"
        ])
    );
    lua::stop();
}

#[test]
fn everybody_in_the_post_is_at_their_post() {
    let mut w = world();
    let id = player(&mut w, "Ayla", post("south_gate"));
    for (room, who) in POST {
        let key = post(room);
        put(&mut w, id, key);
        rooms::tick(&mut w);
        let here = monsters(&w, key);
        let n = match who {
            "" => 0,
            "gate guard" => 2,
            _ => 1,
        };
        assert_eq!(here.len(), n, "{room}");
        assert!(here.iter().all(|&m| name_of(&w, m) == who), "{room}");
        desc(&w, key);
        // every way out has a way back
        for exit in w.room(key).unwrap().exits {
            if exit.target.0 == 0 {
                continue;
            }
            let there = w.room(RoomKey::new(key.map.0, exit.target.0)).unwrap();
            assert!(there.exits.iter().any(|e| e.target == key.room), "{room}");
        }
    }
    lua::stop();
}

#[test]
fn one_long_street_with_six_buildings_a_side() {
    let mut w = world();
    let id = player(&mut w, "Ayla", post("west_gate"));
    let (mut north, mut south) = (0, 0);
    for i in 0..9 {
        let exits = w.room(at(&w, id)).unwrap().exits;
        if ![0, 4, 8].contains(&i) {
            north += usize::from(exits[NORTH as usize].target.0 != 0);
            south += usize::from(exits[SOUTH as usize].target.0 != 0);
        }
        // the ninth is the last: past the east gate is the east road
        if i < 8 {
            assert!(move_user(&mut w, id, EAST, 0), "step {i}");
        }
    }
    assert_eq!((north, south), (6, 6));
    assert_eq!(at(&w, id), post("east_gate"));
    lua::stop();
}

#[test]
fn an_outlaw_is_turned_away_and_nothing_follows_anybody_in() {
    let mut w = world();
    let id = player(&mut w, "Ayla", road(60));
    lines(&mut w, id);
    crate::casting::plr(&mut w, id).evil = 40;
    move_user(&mut w, id, NORTH, 0);
    assert_eq!(at(&w, id), road(60));
    let seen = lines(&mut w, id).join("\n");
    assert!(seen.contains("enough of your sort outside"), "{seen}");
    crate::casting::plr(&mut w, id).evil = 39;
    assert!(move_user(&mut w, id, NORTH, 0));
    // the tribes' monsters don't come in after her
    for (n, kind) in [(900, "orc_warrior"), (901, "goblin_warrior")] {
        let m = put_monster(&mut w, kind, n, road(60));
        let north = silvermere_types::enums::Direction::North;
        move_monster(&mut w, m, north, None, false);
        assert_eq!(room_of(&w, m), road(60), "{kind}");
    }
    // an outlaw who got in some other way may leave
    crate::casting::plr(&mut w, id).evil = 400;
    assert!(move_user(&mut w, id, SOUTH, 0));
    lua::stop();
}

#[test]
fn its_people_talk_and_its_signs_can_be_read() {
    let mut w = world();
    let id = player(&mut w, "Ayla", post("south_gate"));
    for (room, line, answer) in [
        ("south_gate", "read sign", "SOUTH ROAD LEADS TO SILVERMERE!"),
        ("crossroads", "read post", "seven arms"),
        ("tower_hall", "ask pell jorah", "boil an egg"),
        ("guildhall", "ask guildmaster bridge", "Nine weeks"),
        ("guard_house", "ask captain bridge", "no hand in it"),
        ("wagon_yard", "ask yardmaster tally", "wagons lost"),
    ] {
        put(&mut w, id, post(room));
        rooms::tick(&mut w);
        let seen = say(&mut w, id, line).replace(['\r', '\n'], " ");
        assert!(seen.contains(answer), "{line}: {seen}");
    }
    lua::stop();
}
