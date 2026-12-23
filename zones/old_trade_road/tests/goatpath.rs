//! The road past the orc hole (road_north.lua): its rooms, who's on it, and where it ends.

use crate::old_trade_road::{NORTH, NORTHWEST, SOUTHEAST, WEST, named, world};
use crate::old_trade_road_bull_yard::{monsters, name_of, player};

use std::collections::BTreeSet;

use silvermere_engine::lua::{self, rooms};
use silvermere_engine::movement::move_user::move_user;

fn road(n: usize) -> String {
    format!("trade_road_{n}")
}

#[test]
fn the_road_goes_on_to_the_broken_bridge() {
    let mut w = world();
    let id = player(&mut w, "Ayla", named(&road(33)));
    let (n, nw, west) = (NORTH, NORTHWEST, WEST);
    let steps = [n, n, nw, west, nw, west, nw, n, n, nw, west, nw, nw];
    for (i, dir) in steps.into_iter().enumerate() {
        assert!(move_user(&mut w, id, dir, 0), "into room {}", 34 + i);
        let at = w.session(id).unwrap().room_key().unwrap();
        assert_eq!(at, named(&road(34 + i)));
        let desc = &w.room(at).unwrap().desc;
        assert!(desc.iter().all(|l| l.len() <= 70), "{desc:?}");
    }
    let end = w.room(named(&road(46))).unwrap();
    assert_eq!(end.name, "The Broken Bridge");
    let ways: Vec<usize> = (0..10).filter(|&i| end.exits[i].target.0 != 0).collect();
    assert_eq!(ways, [SOUTHEAST as usize], "the only way is back");
    // the fork: the hole is still northwest, and the road back southeast
    let fork = w.room(named(&road(33))).unwrap();
    assert_eq!(
        fork.exits[NORTHWEST as usize].target,
        named("orc_hole_1").room
    );
    assert!(fork.desc.join(" ").contains("north"), "{:?}", fork.desc);
    lua::stop();
}

// Coming after the road, on a new server the new rooms take new numbers and leave the old theirs.
#[test]
fn rooms_already_there_keep_their_numbers() {
    let w = world();
    assert_eq!(named(&road(33)).room.0, 33);
    let first = named(&road(34)).room.0;
    let old = [
        named("orc_hole_1").room.0,
        named("shadowy_shrine").room.0,
        named("olgam_farmstead_lane_1").room.0,
    ];
    assert!(old.iter().all(|&n| n < first), "{old:?} {first}");
    drop(w);
    lua::stop();
}

#[test]
fn a_lookout_stands_in_three_rooms() {
    let mut w = world();
    let id = player(&mut w, "Ayla", named(&road(37)));
    let mut seen = BTreeSet::new();
    for _ in 0..12 {
        for n in 38..=46 {
            let key = named(&road(n));
            crate::old_trade_road_bull_yard::put(&mut w, id, key);
            let here = monsters(&w, key);
            assert_eq!(here.len(), usize::from([38, 41, 44].contains(&n)), "{n}");
            for m in here {
                seen.insert(name_of(&w, m));
                silvermere_engine::monsters::owned::despawn(&mut w, m);
            }
        }
        rooms::run_queued(&mut w);
    }
    let both: Vec<&str> = seen.iter().map(String::as_str).collect();
    assert_eq!(both, ["half-orc mercenary", "orc sentry"]);
    lua::stop();
}
