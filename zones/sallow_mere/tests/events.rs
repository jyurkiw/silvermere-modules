//! The Sallow Mere's events (events/*.lua), each won and lost.

use crate::old_trade_road_raid::{ask, fire, half_minutes, run};
use crate::realm_zones::Zones;
use crate::sallow_mere_bosses::there;
use crate::sallow_mere_quests::enter;
use crate::sallow_mere_zone::{load, water};
use silvermere_engine::{SessionId, lua};

fn begin(z: &mut Zones, id: &str) {
    half_minutes(&mut z.w, 1);
    run(&mut z.w, &format!("assert(EVENTS.start('{id}'))"));
}
fn going(z: &mut Zones, id: &str) -> bool {
    ask(&mut z.w, &format!("EVENTS.running('{id}') ~= nil"))
}
fn low(z: &mut Zones) -> bool {
    ask(
        &mut z.w,
        "sm.require('packs.sallow_mere.tide').low()",
    )
}

/// Kills every one of a kind there is, wherever it is.
fn end_them(z: &mut Zones, id: SessionId, kind: &str) -> usize {
    let mut n = 0;
    let rooms: Vec<_> = z.w.room_state.keys().copied().collect();
    for r in rooms {
        for m in there(z, r, kind) {
            silvermere_engine::movement::move_user::set_user_location(&mut z.w, id, r, true);
            z.w.active_monsters.peek_mut(m).unwrap().hp = 0;
            assert!(
                silvermere_engine::combat::kill_monster::check_kill_monster_with(
                    &mut z.w,
                    m,
                    Some(id),
                    None
                )
            );
            lua::rooms::run_queued(&mut z.w);
            n += 1;
        }
    }
    n
}

fn protected(z: &mut Zones, room: &str) -> bool {
    let r = z.room(&format!("sallow_mere:{room}"));
    ask(
        &mut z.w,
        &format!("sm.room.flags({}, {}).protected", r.map.0, r.room),
    )
}

const HATCHES: [&str; 3] = ["hatch_north", "hatch_middle", "hatch_south"];

/// All three up, a heave at a time, with the eels killed first.
fn raise(z: &mut Zones, id: SessionId) -> String {
    let mut last = String::new();
    for h in HATCHES {
        for _ in 0..3 {
            end_them(z, id, "river_eel");
            z.go(id, &format!("sallow_mere:{h}"));
            z.w.wall += 16;
            last = z.say(id, "raise hatch");
        }
    }
    last
}

#[test]
fn the_mere_comes_over_and_the_hatches_let_it_off() {
    let mut z = load();
    let id = enter(&mut z, "Ann", "hatch_north", 22);
    water(&mut z, true);
    z.go(id, "sallow_mere:hatch_north");
    assert!(z.say(id, "raise hatch").contains("She hasn't"));
    begin(&mut z, "mere_rise");
    assert!(z.seen(id).contains("misses a beat"));
    assert!(!low(&mut z));
    half_minutes(&mut z.w, 2);
    let here = z.here(id);
    assert_eq!(there(&z, here, "river_eel").len(), 1);
    assert!(z.say(id, "raise hatch").contains("there's an eel"));
    let last = raise(&mut z, id);
    assert!(last.contains("The south hatch is up"), "{last}");
    assert!(last.contains("80 gold crowns"), "{last}");
    assert!(!going(&mut z, "mere_rise"));
    assert!(low(&mut z));

    // left alone, it's in the houses, till the hatches are up
    begin(&mut z, "mere_rise");
    assert!(protected(&mut z, "the_dry_boots"));
    half_minutes(&mut z.w, 38);
    assert!(z.seen(id).contains("noise of crockery"));
    assert!(!protected(&mut z, "the_dry_boots"));
    half_minutes(&mut z.w, 10);
    let last = raise(&mut z, id);
    assert!(!going(&mut z, "mere_rise"), "{last}");
    assert!(protected(&mut z, "the_dry_boots"));
    assert_eq!(end_them(&mut z, id, "river_eel"), 0);

    // or it goes down by itself
    begin(&mut z, "mere_rise");
    half_minutes(&mut z.w, 125);
    assert!(!going(&mut z, "mere_rise"));
    assert!(protected(&mut z, "landing"));
    lua::stop();
}

#[test]
fn the_people_of_sallow_go_to_the_ferry() {
    let mut z = load();
    let id = enter(&mut z, "Ann", "landing", 22);
    begin(&mut z, "sallow_bell");
    assert!(z.seen(id).contains("It rings twelve"));
    let mut lights = 0;
    for _ in 0..80 {
        half_minutes(&mut z.w, 1);
        lights += end_them(&mut z, id, "pale_lantern");
        z.go(id, "sallow_mere:landing");
        if !going(&mut z, "sallow_bell") {
            break;
        }
    }
    assert_eq!(lights, 6);
    assert!(!going(&mut z, "sallow_bell"));
    assert_eq!(z.has(id, "sallow_mere:grave_penny"), 3);

    // with nobody to see to the lights, not enough of them get there
    begin(&mut z, "sallow_bell");
    z.seen(id);
    half_minutes(&mut z.w, 95);
    let said = z.seen(id);
    assert!(said.contains("all going away"), "{said}");
    assert!(!going(&mut z, "sallow_bell"));
    assert_eq!(end_them(&mut z, id, "drowned_passenger"), 0);
    assert_eq!(end_them(&mut z, id, "pale_lantern"), 0);
    lua::stop();
}

#[test]
fn the_wet_run_gets_to_the_road_or_doesnt() {
    let mut z = load();
    let id = enter(&mut z, "Ann", "landing", 24);
    begin(&mut z, "wet_run");
    assert!(z.seen(id).contains("three lights go out"));
    half_minutes(&mut z.w, 6);
    assert_eq!(end_them(&mut z, id, "dravitts_coxswain"), 1);
    assert_eq!(end_them(&mut z, id, "cargo_runner"), 4);
    z.seen(id);
    half_minutes(&mut z.w, 2);
    assert!(!going(&mut z, "wet_run"));
    let said = z.seen(id);
    assert!(said.contains("no tea at all"), "{said}");

    // whatever the water's doing, and nobody in the way
    z.go(id, "sallow_mere:causey_head");
    begin(&mut z, "wet_run");
    half_minutes(&mut z.w, 58);
    assert!(!going(&mut z, "wet_run"));
    let said = z.seen(id);
    assert!(said.contains("There's a cart waiting"), "{said}");
    assert!(said.contains("three lights come on again"), "{said}");
    fire(&mut z.w, "medium_tick");
    lua::stop();
}
