//! How well the army's camp is supplied (supplies.lua), and what shows it.

use crate::old_trade_road::{GATE, kill, named};
use crate::old_trade_road_bull_yard::{monsters, put};
use crate::old_trade_road_maze::say;
use crate::old_trade_road_raid::{ask, half_minutes, raid, run};

use silvermere_engine::lua::{self, rooms};
use silvermere_engine::{SessionId, World};

fn quiet() -> (World, SessionId) {
    let (mut w, id) = raid(GATE);
    run(&mut w, "EVENTS.stop('raid')");
    crate::events::make_sysop(&mut w, id, "Ayla");
    (w, id)
}

fn level(w: &mut World) -> i64 {
    ask(w, "sm.require('packs.old_trade_road.supplies').level()")
}

#[test]
fn the_bridge_is_as_strong_as_the_camp_is_fed() {
    let (mut w, id) = quiet();
    let bridge = named("western_bridge");
    for (supplies, squad) in [(3, 3), (0, 2), (1, 2), (2, 3), (4, 4), (5, 4)] {
        let said =
            crate::events::typed(&mut w, id, &format!("#debug supplies {supplies}")).join(" ");
        assert!(said.contains(&format!("{squad} on the bridge")), "{said}");
        put(&mut w, id, bridge);
        for m in monsters(&w, bridge) {
            kill(&mut w, id, m);
        }
        w.wall += 6 * 60;
        for _ in 0..3 {
            rooms::tick(&mut w);
        }
        assert_eq!(monsters(&w, bridge).len(), squad, "supplies {supplies}");
    }
    let said = crate::events::typed(&mut w, id, "#debug supplies 6").join(" ");
    assert!(said.contains("0 to 5"), "{said}");
    lua::stop();
}

#[test]
fn the_shops_go_by_the_supplies() {
    let (mut w, id) = quiet();
    let p = crate::casting::plr(&mut w, id);
    p.coins.gold = 1000;
    (p.basstr, p.str, p.maxwgt) = (250, 250, 17_000);
    let set = |w: &mut World, n: i32| {
        crate::events::typed(w, id, &format!("#debug supplies {n}"));
    };
    // torches are 175, longswords 64, scalemail 15, full plate 19
    for (supplies, sword, mail, plate) in [
        (0, false, false, false),
        (1, false, false, false),
        (2, true, true, false),
        (3, true, true, false),
        (4, true, true, true),
        (5, true, true, true),
    ] {
        set(&mut w, supplies);
        put(&mut w, id, named("army_camp_quartermaster"));
        let list = say(&mut w, id, "list");
        assert!(list.contains("goods 175 "), "{supplies}: {list}");
        assert_eq!(list.contains("goods 64 "), sword, "{supplies}: {list}");
        put(&mut w, id, named("army_camp_smithy"));
        let list = say(&mut w, id, "list");
        assert_eq!(list.contains("goods 15 "), mail, "{supplies}: {list}");
        assert_eq!(list.contains("goods 19 "), plate, "{supplies}: {list}");
        assert_eq!(
            list.contains("The forge is cold"),
            supplies < 2,
            "{supplies}: {list}"
        );
        let said = say(&mut w, id, "buy goods 19");
        let no = match supplies {
            0 | 1 => "The forge is cold",
            2 | 3 => "if I'd the IRON",
            _ => "You just bought goods 19",
        };
        assert!(said.contains(no), "{supplies}: {said}");
        if supplies == 4 {
            // there was one; the smith makes another for the last round
            let shop = w.room(named("army_camp_smithy")).unwrap().shopnum;
            for s in w.shops.get_mut(&shop).unwrap().stock.iter_mut() {
                s.qty = s.maxqty as _;
            }
        }
    }
    lua::stop();
}

#[test]
fn a_quiet_day_brings_it_a_step_back() {
    let (mut w, _) = quiet();
    for (from, to) in [(0, [1, 2, 3, 3]), (5, [4, 3, 3, 3])] {
        run(
            &mut w,
            &format!("sm.require('packs.old_trade_road.supplies').change({from} - 3)"),
        );
        half_minutes(&mut w, 1);
        assert_eq!(level(&mut w), from);
        for expected in to {
            w.wall += 24 * 60 * 60;
            half_minutes(&mut w, 1);
            assert_eq!(level(&mut w), expected, "from {from}");
        }
    }
    lua::stop();
}

#[test]
fn a_taken_city_costs_the_camp() {
    let (mut w, _) = raid(GATE);
    run(&mut w, "EVENTS.go('raid', 'taken')");
    assert_eq!(level(&mut w), 2);
    // and it never goes past either end
    run(
        &mut w,
        "sm.require('packs.old_trade_road.supplies').change(-9)",
    );
    assert_eq!(level(&mut w), 0);
    run(
        &mut w,
        "sm.require('packs.old_trade_road.supplies').change(9)",
    );
    assert_eq!(level(&mut w), 5);
    lua::stop();
}

#[test]
fn it_shows_in_the_yard_from_the_overlook_and_on_the_slate() {
    let (mut w, id) = quiet();
    for (supplies, yard, camp, slate) in [
        (
            0,
            "nothing in any of them",
            "no wagons",
            "water to put in it",
        ),
        (
            3,
            "unloaded and greased",
            "three wagons",
            "bread on the table",
        ),
        (5, "give up", "five wagons", "pudding"),
    ] {
        crate::events::typed(&mut w, id, &format!("#debug supplies {supplies}"));
        put(&mut w, id, named("army_camp_wagon_yard"));
        let seen = say(&mut w, id, "look wagons");
        assert!(seen.contains(yard), "{seen}");
        put(&mut w, id, named("goatpath_overlook"));
        for line in ["look camp", "l camp"] {
            let seen = say(&mut w, id, line);
            assert!(seen.contains(camp), "{seen}");
        }
        put(&mut w, id, named("army_camp_gate"));
        rooms::tick(&mut w);
        let seen = say(&mut w, id, "ask sergeant supplies");
        assert!(seen.contains(slate), "{seen}");
        // LOOK is the game's own for everything else
        let seen = say(&mut w, id, "look");
        assert!(seen.contains("Inside the Gate"), "{seen}");
        assert!(!say(&mut w, id, "look camp").contains("below you"));
    }
    lua::stop();
}

/// The squad's hook is the bridge's alone: with it at full strength the zone's other lairs still
/// fill, of both kinds. (It was once every room's, so they stood empty from the first walk over
/// the bridge until the server restarted.)
#[test]
fn a_full_squad_on_the_bridge_stops_no_other_lair() {
    let (mut w, id) = quiet();
    let bridge = named("western_bridge");
    put(&mut w, id, bridge);
    for _ in 0..3 {
        rooms::tick(&mut w);
    }
    assert_eq!(monsters(&w, bridge).len(), 3, "the squad is whole");
    for lair in [
        "army_camp_gate",
        "orc_hole_1",
        "olgam_farmstead_farmhouse_master_bedroom",
    ] {
        let room = named(lair);
        put(&mut w, id, room);
        rooms::run_queued(&mut w);
        for _ in 0..3 {
            rooms::tick(&mut w);
        }
        assert!(!monsters(&w, room).is_empty(), "{lair} stands empty");
    }
    lua::stop();
}
