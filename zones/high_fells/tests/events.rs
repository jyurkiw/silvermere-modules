//! The fells' three world events, each won and lost.

use crate::casting::plr;
use crate::high_fells_zone::{enter, fells};
use crate::old_trade_road_raid::{ask, half_minutes, run};
use crate::realm_zones::Zones;
use silvermere_engine::SessionId;
use silvermere_engine::combat::kill_monster::check_kill_monster_with;
use silvermere_engine::lua::{self, rooms};
use silvermere_engine::movement::move_user::set_user_location;

fn begin(z: &mut Zones, id: &str) {
    half_minutes(&mut z.w, 1);
    run(&mut z.w, &format!("assert(EVENTS.start('{id}'))"));
}
fn stage(z: &mut Zones, id: &str) -> String {
    ask(
        &mut z.w,
        &format!("(EVENTS.running('{id}') or {{ stage = 'over' }}).stage"),
    )
}

/// Goes wherever there's one of the kinds and puts it down, till there's none.
fn hunt(z: &mut Zones, id: SessionId, kinds: &[&str]) -> u32 {
    let kinds: Vec<_> = kinds
        .iter()
        .map(|k| z.kind(&format!("high_fells:{k}")))
        .collect();
    let mut n = 0;
    loop {
        let found = z.w.room_state.iter().find_map(|(room, s)| {
            s.monsters
                .iter()
                .find(|m| {
                    z.w.active_monsters
                        .peek(**m)
                        .is_some_and(|a| kinds.contains(&a.knownnum))
                })
                .map(|m| (*room, *m))
        });
        let Some((room, m)) = found else { return n };
        set_user_location(&mut z.w, id, room, true);
        rooms::run_queued(&mut z.w);
        z.w.active_monsters.peek_mut(m).unwrap().hp = 0;
        assert!(check_kill_monster_with(&mut z.w, m, Some(id), None));
        rooms::run_queued(&mut z.w);
        n += 1;
    }
}

#[test]
fn the_cattle_are_kept_or_lifted() {
    let mut z = fells();
    let id = enter(&mut z, "Ann", "high_fells:the_pens", 42);
    begin(&mut z, "lifting");
    assert!(z.seen(id).contains("somebody being quiet"));
    half_minutes(&mut z.w, 3);
    assert_eq!(stage(&mut z, "lifting"), "raid");
    let before = z.exp(id);
    assert_eq!(hunt(&mut z, id, &["giant_reiver", "reiver_captain"]), 7);
    half_minutes(&mut z.w, 1);
    assert_eq!(stage(&mut z, "lifting"), "over");
    assert!(z.seen(id).contains("from Primrose"));
    assert!(z.exp(id) >= before + 120_000);

    // with nobody in the road they walk in and help themselves
    z.go(id, "high_fells:far_stump");
    begin(&mut z, "lifting");
    let mut all = String::new();
    for _ in 0..60 {
        if stage(&mut z, "lifting") == "over" {
            break;
        }
        half_minutes(&mut z.w, 1);
        all += &z.seen(id);
    }
    assert_eq!(stage(&mut z, "lifting"), "over");
    assert!(all.contains("big voices laughing"), "{all}");
    lua::stop();
}

#[test]
fn the_storm_is_sung_in_and_stopped() {
    let mut z = fells();
    let id = enter(&mut z, "Ann", "high_fells:winch", 42);
    begin(&mut z, "storm");
    assert!(z.seen(id).contains("in your teeth"));
    half_minutes(&mut z.w, 2);
    assert_eq!(stage(&mut z, "storm"), "storm");
    // no chair, but the goat still goes
    assert!(z.say(id, "sit chair").contains("Not in THIS"));
    assert_eq!(z.here(id), z.room("high_fells:winch"));
    // on the high ground it picks people out, and strikes where they were
    z.go(id, "high_fells:circles_0_4");
    plr(&mut z.w, id).hp = 5000;
    let mut told = String::new();
    for _ in 0..3 {
        half_minutes(&mut z.w, 1);
        told += &z.seen(id);
    }
    assert!(
        told.contains("taste of pennies") && told.contains("exactly where"),
        "{told}"
    );
    let hp = plr(&mut z.w, id).hp;
    z.go(id, "high_fells:winch");
    half_minutes(&mut z.w, 3);
    assert!(plr(&mut z.w, id).hp >= hp);
    let before = z.exp(id);
    assert_eq!(hunt(&mut z, id, &["storm_singer"]), 1);
    half_minutes(&mut z.w, 1);
    assert_eq!(stage(&mut z, "storm"), "over");
    assert!(z.exp(id) >= before + 120_000);

    // left alone it blows itself out
    begin(&mut z, "storm");
    z.go(id, "high_fells:winch");
    half_minutes(&mut z.w, 63);
    assert_eq!(stage(&mut z, "storm"), "over");
    assert!(z.seen(id).contains("sung itself hoarse"));
    lua::stop();
}

#[test]
fn something_goes_over() {
    let mut z = fells();
    // where the lines cross, so it's hers whichever line it is
    let id = enter(&mut z, "Ann", "high_fells:ashmanes_ring", 42);
    begin(&mut z, "flight");
    plr(&mut z.w, id).hp = 5000;
    assert!(z.seen(id).contains("The birds stop"));
    assert!(z.say(id, "lie down").contains("teaspoon"));
    half_minutes(&mut z.w, 2);
    assert!(z.seen(id).contains("face in the ash"));
    assert_eq!(plr(&mut z.w, id).hp, 5000);
    half_minutes(&mut z.w, 1);
    assert_eq!(stage(&mut z, "flight"), "fires");
    let before = z.exp(id);
    assert_eq!(hunt(&mut z, id, &["cinder_thing"]), 9);
    half_minutes(&mut z.w, 1);
    assert_eq!(stage(&mut z, "flight"), "over");
    assert!(z.exp(id) >= before + 100_000);

    // standing up, and then nobody treads them out
    z.go(id, "high_fells:ashmanes_ring");
    begin(&mut z, "flight");
    plr(&mut z.w, id).hp = 5000;
    half_minutes(&mut z.w, 2);
    assert!(plr(&mut z.w, id).hp <= 5000 - 200);
    z.go(id, "high_fells:winch");
    half_minutes(&mut z.w, 42);
    assert_eq!(stage(&mut z, "flight"), "over");
    assert!(z.seen(id).contains("running with buckets"));

    // and when she's dead there's nothing to stop the birds
    z.kill(id, "high_fells:scathe", 1);
    begin(&mut z, "flight");
    assert_eq!(stage(&mut z, "flight"), "over");
    lua::stop();
}
