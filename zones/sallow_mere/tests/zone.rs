//! The Sallow Mere as a place: every room of it reachable, the way over, and the water.

use crate::old_trade_road_raid::{ask, fire};
use crate::realm_zones::{Allow, Zones};
use silvermere_engine::{SessionId, lua};

pub const PACK: &str = "sallow_mere";

/// The road has to be there before it can be opened, and the harness loads from the end of its list.
pub fn load() -> Zones {
    // and a hook of the tests' own, for old_trade_road_raid's `run` and `ask`
    Zones::load_with(
        &[PACK, "old_trade_road"],
        &[("test.lua", "sm.on('do', function() CODE() end)")],
    )
}

/// What only an event or the end of a fight brings.
const SCRIPTED: &[&str] = &[
    "cargo_runner",
    "dravitts_coxswain",
    "drowned_passenger",
    "pale_lantern",
    "river_eel",
    "wat_at_rest",
];

/// What only a quest or a thing in a room gives.
const PAID: &[&str] = &[
    "agnes_lamp",
    "blue_ribbon",
    "cash_box",
    "coggs_belt",
    "eft_eggs",
    "ensigns_gorget",
    "ferry_token",
    "ferrymans_coat",
    "ferrymans_lamp",
    "ferrymans_pole",
    "leech_ring",
    "mere_leech",
    "oilcloth_hat",
    "oswins_cloak",
    "paper_boat",
    "pips_boathook",
    "register",
    "school_slate",
    "six_spot_charm",
];

const WAYS: [&str; 10] = [
    "north",
    "south",
    "east",
    "west",
    "northeast",
    "northwest",
    "southeast",
    "southwest",
    "up",
    "down",
];

/// One step, as a typed move ends, and what's seen of it.
pub fn step(z: &mut Zones, id: SessionId, dir: &str) -> String {
    z.seen(id);
    let n = WAYS.iter().position(|d| *d == dir).unwrap() as i16;
    silvermere_engine::movement::move_user::move_user(&mut z.w, id, n, 0);
    lua::rooms::run_queued(&mut z.w);
    z.seen(id)
}

fn at(z: &Zones, id: SessionId, room: &str) -> bool {
    z.here(id) == z.room(&format!("sallow_mere:{room}"))
}

/// Moves the mere's clock on to where low water, or high, has just begun.
pub fn water(z: &mut Zones, low: bool) {
    fire(&mut z.w, "medium_tick");
    for _ in 0..40 {
        if ask::<bool>(&mut z.w, "sm.require('packs.sallow_mere.tide').low()") == low {
            fire(&mut z.w, "medium_tick");
            return;
        }
        z.w.wall += 60;
    }
    panic!("the water never turned");
}

#[test]
fn the_mere_holds_together() {
    let z = load();
    z.check(
        PACK,
        &Allow {
            kinds: SCRIPTED,
            items: PAID,
            ..Allow::default()
        },
    );
    println!("{:?}", z.variety(PACK));
    lua::stop();
}

#[test]
fn a_bell_and_a_table_of_fares_are_the_way_over() {
    let mut z = load();
    let road = "old_trade_road:east_road_20";
    let id = z.enter("Ann", road, 20);
    assert!(step(&mut z, id, "east").contains("lying slack"));
    assert_eq!(z.here(id), z.room(road));
    assert!(z.say(id, "read fares").contains("ONE RING"));
    assert!(z.say(id, "read table").contains("When she comes up TIGHT"));
    assert!(z.say(id, "look rope").contains("lies along the bottom"));
    assert!(z.say(id, "pull rope").contains("takes it back"));
    assert!(z.say(id, "ring bell").contains("You ring, once"));
    // it isn't up yet
    assert!(step(&mut z, id, "east").contains("lying slack"));
    z.w.wall += 7;
    fire(&mut z.w, "medium_tick");
    assert!(z.seen(id).contains("draws up tight"));
    step(&mut z, id, "east");
    assert!(at(&z, id, "sunk_ferry"));
    step(&mut z, id, "east");
    assert!(at(&z, id, "landing"));
    // the way back isn't held, and the rope goes down again behind them
    step(&mut z, id, "west");
    step(&mut z, id, "west");
    assert_eq!(z.here(id), z.room(road));
    z.w.wall += 70;
    fire(&mut z.w, "medium_tick");
    assert!(z.seen(id).contains("goes slack"));
    assert!(step(&mut z, id, "east").contains("lying slack"));
    lua::stop();
}

#[test]
fn the_mere_breathes_and_the_ways_go_with_it() {
    let mut z = load();
    let id = z.enter("Ann", "sallow_mere:low_road_head", 24);
    water(&mut z, true);
    assert!(z.seen(id).is_empty() || at(&z, id, "low_road_head"));
    step(&mut z, id, "east");
    assert!(at(&z, id, "low_road_0_0"));
    z.go(id, "sallow_mere:holm_hard");
    assert!(step(&mut z, id, "east").contains("sitting on the mud"));
    step(&mut z, id, "southeast");
    assert!(at(&z, id, "causeway_0_0"));

    // in a street when it comes up: warned twice, and floated
    z.go(id, "sallow_mere:the_blue_door");
    let mut told = String::new();
    for _ in 0..25 {
        z.w.wall += 60;
        fire(&mut z.w, "medium_tick");
        told += &z.seen(id);
        if !ask::<bool>(&mut z.w, "sm.require('packs.sallow_mere.tide').low()") {
            break;
        }
    }
    assert!(told.contains("carrying a spoon"), "{told}");
    assert!(told.contains("It's at your knees"), "{told}");
    assert!(told.contains("come out of it by a chimney"), "{told}");
    let up = z.here(id);
    assert_eq!(up.map, z.room("sallow_mere:landing").map);
    assert!(
        z.w.rooms[&up].name == "A Chimney Stack"
            || z.w.rooms[&up].name.contains("oft")
            || z.w.rooms[&up].name.contains("Attic")
    );
    // the stairs are shut, the punts float, and the way back is never held
    z.go(id, "sallow_mere:school_loft");
    assert!(step(&mut z, id, "down").contains("a chair in it"));
    z.go(id, "sallow_mere:low_road_head");
    assert!(step(&mut z, id, "east").contains("two fathoms"));
    z.go(id, "sallow_mere:low_road_0_0");
    step(&mut z, id, "west");
    assert!(at(&z, id, "low_road_head"));
    z.go(id, "sallow_mere:holm_hard");
    step(&mut z, id, "east");
    assert!(at(&z, id, "holm_water_0_0"));
    // the post says so, and the Town Hatch lets it down
    z.go(id, "sallow_mere:nick_roof");
    assert!(z.say(id, "read post").contains("over the lot"));
    z.go(id, "sallow_mere:town_hatch");
    assert!(z.say(id, "turn wheel").contains("goes up in its grooves"));
    assert!(ask::<bool>(
        &mut z.w,
        "sm.require('packs.sallow_mere.tide').low()"
    ));
    assert!(z.say(id, "turn wheel").contains("as far as it'll go"));
    z.go(id, "sallow_mere:landing");
    assert!(z.say(id, "read post").contains("first nick"));
    lua::stop();
}

/// The moot stair and the sluice-house door, without their keys and with.
#[test]
fn the_locks_want_their_keys() {
    let mut z = load();
    let id = z.enter("Ann", "sallow_mere:moot_door", 27);
    water(&mut z, true);
    z.go(id, "sallow_mere:moot_door");
    assert!(step(&mut z, id, "down").contains("it's locked"));
    z.give(id, "sallow_mere:moot_key", 1);
    step(&mut z, id, "down");
    assert!(at(&z, id, "moot_stair"));
    z.go(id, "sallow_mere:sluice_door");
    assert!(step(&mut z, id, "east").contains("it's locked"));
    z.give(id, "sallow_mere:sluice_key", 1);
    step(&mut z, id, "east");
    assert!(!at(&z, id, "sluice_door"));
    lua::stop();
}

#[test]
fn whoever_walks_into_a_lair_sees_whose_it_is() {
    let mut z = load();
    println!("{} lairs", z.walk_into_lairs("sallow_mere", &[]));
    silvermere_engine::lua::stop();
}
