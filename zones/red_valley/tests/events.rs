//! The valley's two world events: the fall in the cutting and the supper, each won and lost.

use crate::old_trade_road_goatpath::medium_tick;
use crate::old_trade_road_raid::{ask, half_minutes, run};
use crate::realm_zones::Zones;
use crate::red_valley_zone::{enter, valley, walk};
use silvermere_engine::{SessionId, lua};

const WEST: &str = "red_valley:the_wet_place";
const EAST: &str = "red_valley:the_long_props";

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

fn walks(z: &mut Zones, id: SessionId, way: &str, to: &str) -> (bool, String) {
    z.seen(id);
    walk(z, id, way);
    (z.here(id) == z.room(to), z.seen(id))
}

#[test]
fn the_cutting_falls_and_is_dug_out() {
    let mut z = valley();
    let id = enter(&mut z, "Ann", WEST, 10);
    assert!(z.say(id, "dig").contains("nothing down"));
    begin(&mut z, "fall");
    assert!(z.seen(id).contains("The hill groans"));
    // there's time to be out from under it
    z.go(id, "red_valley:tunnel_3");
    half_minutes(&mut z.w, 1);
    assert!(z.seen(id).contains("thud"));
    assert_eq!(stage(&mut z, "fall"), "shut");
    z.go(id, WEST);
    let (through, seen) = walks(&mut z, id, "southeast", EAST);
    assert!(!through && seen.contains("the rope"), "{seen}");
    // the way over the top is open
    z.go(id, "red_valley:side_cut");
    assert!(walks(&mut z, id, "up", "red_valley:slip_rope").0);
    z.go(id, EAST);
    assert!(!walks(&mut z, id, "northwest", WEST).0);
    // it digs itself out in half an hour. She digs faster
    assert!(z.say(id, "dig").contains("fill a barrow"));
    assert!(z.say(id, "dig").contains("getting your breath"));
    let mut all = String::new();
    for _ in 0..60 {
        if stage(&mut z, "fall") == "over" {
            break;
        }
        z.w.wall += 6;
        all += &z.say(id, "dig");
        for _ in 0..2 {
            medium_tick(&mut z.w);
        }
        all += &z.seen(id);
    }
    assert_eq!(stage(&mut z, "fall"), "over");
    assert!(
        all.contains("other side") && all.contains("hat of money"),
        "{all}"
    );
    assert!(z.exp(id) >= 900);
    assert!(walks(&mut z, id, "northwest", WEST).0);
    lua::stop();
}

#[test]
fn it_hurts_to_be_under_it_and_the_camp_clears_it_alone() {
    let mut z = valley();
    let id = enter(&mut z, "Ann", EAST, 10);
    begin(&mut z, "fall");
    let hp = crate::casting::plr(&mut z.w, id).hp;
    half_minutes(&mut z.w, 1);
    assert!(crate::casting::plr(&mut z.w, id).hp <= hp - 20);
    assert!(z.seen(id).contains("no air in it"));
    z.go(id, "red_valley:daylight");
    half_minutes(&mut z.w, 65);
    assert_eq!(stage(&mut z, "fall"), "over");
    let seen = z.seen(id);
    assert!(
        seen.contains("cheers") && !seen.contains("hat of money"),
        "{seen}"
    );
    lua::stop();
}

/// Kills every hungry picker where she stands.
fn clear(z: &mut Zones, id: SessionId) -> u32 {
    let (here, kind) = (z.here(id), z.kind("red_valley:hungry_picker"));
    let there: Vec<_> = z.w.room_state[&here]
        .monsters
        .iter()
        .copied()
        .filter(|m| {
            z.w.active_monsters
                .peek(*m)
                .is_some_and(|m| m.knownnum == kind)
        })
        .collect();
    for m in &there {
        z.w.active_monsters.peek_mut(*m).unwrap().hp = 0;
        silvermere_engine::combat::kill_monster::check_kill_monster_with(
            &mut z.w,
            *m,
            Some(id),
            None,
        );
        silvermere_engine::lua::rooms::run_queued(&mut z.w);
    }
    there.len() as u32
}

#[test]
fn with_somebody_beside_them_they_get_their_supper() {
    let mut z = valley();
    let id = enter(&mut z, "Ann", "red_valley:redford_ford", 12);
    begin(&mut z, "supper");
    assert!(z.seen(id).contains("handbell"));
    let mut killed = 0;
    for _ in 0..500 {
        if stage(&mut z, "supper") == "over" {
            break;
        }
        medium_tick(&mut z.w);
        if z.w.wall % 30 == 0 {
            crate::old_trade_road_raid::fire(&mut z.w, "long_tick");
        }
        let room: i64 = ask(
            &mut z.w,
            "(function() local ev = EVENTS.running('supper') local b = ev and ev:bands('guests')[1] if not b then return 0 end local _, r = b:where() return r end)()",
        );
        if room != 0 {
            let key = silvermere_types::ids::RoomKey::new(z.here(id).map.0, room as u32);
            if z.here(id) != key {
                silvermere_engine::movement::move_user::set_user_location(&mut z.w, id, key, true);
            }
            killed += clear(&mut z, id);
        }
    }
    assert_eq!(stage(&mut z, "supper"), "over");
    let seen = z.seen(id);
    assert!(seen.contains("You're late"), "{seen}");
    assert!(seen.contains("warm slice of pie"), "{seen}");
    assert!(killed >= 12, "{killed}");
    // (these kills are the test's own, which pay nothing)
    assert_eq!(z.exp(id), 2_500);
    lua::stop();
}

#[test]
fn on_their_own_they_are_robbed_of_it() {
    let mut z = valley();
    let id = enter(&mut z, "Ann", "red_valley:belfry", 12);
    let mut won = 0;
    for _ in 0..4 {
        z.seen(id);
        begin(&mut z, "supper");
        for _ in 0..60 {
            half_minutes(&mut z.w, 1);
            for _ in 0..6 {
                for id in 1..400 {
                    let m = silvermere_types::ids::ActiveMonsterId(id);
                    if let Some(m) = z.w.active_monsters.peek_mut(m) {
                        m.energy = m.maxenergy as _;
                    }
                }
                silvermere_engine::monsters::combat_ai::do_monster_combat(&mut z.w);
                crate::old_trade_road_raid::fire(&mut z.w, "round_tick");
            }
        }
        assert_eq!(stage(&mut z, "supper"), "over");
        let seen = z.seen(id);
        assert!(seen.contains("supper bell rings"), "{seen}");
        won += usize::from(seen.contains("once more"));
    }
    assert!(won <= 1, "won {won} of 4 with nobody there");
    lua::stop();
}
