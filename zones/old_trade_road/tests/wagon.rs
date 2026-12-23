//! The supply wagon (wagon/wagon.lua), from the Western Gate to the camp's wagon yard.

use crate::old_trade_road::{GATE, kill, named};
use crate::old_trade_road_bull_yard::{monsters, name_of, player, put};
use crate::old_trade_road_raid::{ask, fire, half_minutes, raid, run};
use crate::old_trade_road_raid_city::fight;
use crate::old_trade_road_shrine::lines;

use silvermere_engine::lua;
use silvermere_engine::{SeededRng, SessionId, World};
use silvermere_types::ids::{ActiveMonsterId, RoomKey};

const START: &str = "assert(EVENTS.start('supply_wagon'))";

fn wagon() -> (World, SessionId) {
    let (mut w, id) = raid(GATE);
    run(&mut w, "EVENTS.stop('raid')");
    lines(&mut w, id);
    run(&mut w, START);
    (w, id)
}

/// Off it goes: the 2 minutes are up.
fn leaves(w: &mut World) {
    half_minutes(w, 4);
}

/// Only one ambush, at this place; `nowhere` for none.
fn one_ambush(w: &mut World, place: &str) {
    run(
        w,
        &format!("EVENTS.running('supply_wagon').data.waiting = {{ {place} = true }}"),
    );
}

fn going(w: &mut World) -> bool {
    ask(w, "EVENTS.running('supply_wagon') ~= nil")
}

fn supplies(w: &mut World) -> i64 {
    ask(w, "sm.require('packs.old_trade_road.supplies').level()")
}

fn at(w: &World, room: RoomKey, who: &str) -> Vec<ActiveMonsterId> {
    let here = monsters(w, room).into_iter();
    here.filter(|&m| name_of(w, m).ends_with(who)).collect()
}

#[test]
fn it_rolls_in_with_nobody_in_its_way() {
    let (mut w, id) = wagon();
    let said = lines(&mut w, id).join(" ");
    assert!(said.contains("Wagon for the royal camp!"), "{said}");
    leaves(&mut w);
    one_ambush(&mut w, "nowhere");
    assert!(
        lines(&mut w, id)
            .join(" ")
            .contains("goes out under the gate")
    );
    let first = named("trade_road_1");
    for who in [
        "supply wagon",
        "wagon driver",
        "royal army soldier",
        "royal army archer",
    ] {
        assert!(!at(&w, first, who).is_empty(), "{who}");
    }
    let yard = named("army_camp_wagon_yard");
    put(&mut w, id, yard);
    let mut minutes = 0;
    while going(&mut w) {
        half_minutes(&mut w, 2);
        minutes += 1;
        assert!(minutes < 30);
    }
    assert!((14..=16).contains(&minutes), "{minutes}");
    let said = lines(&mut w, id).join(" ");
    assert!(said.contains("rolls into the yard"), "{said}");
    assert!(
        !said.contains("Quartermaster's compliments"),
        "she did nothing for it"
    );
    assert_eq!(supplies(&mut w), 4);
    assert!(at(&w, yard, "supply wagon").is_empty());
    lua::stop();
}

#[test]
fn whoever_beats_an_ambush_is_paid_then_and_again_when_its_in() {
    let (mut w, id) = wagon();
    let bryn = player(&mut w, "Bryn", GATE);
    let bushes = named("trade_road_4");
    put(&mut w, id, bushes);
    for m in monsters(&w, bushes) {
        kill(&mut w, id, m);
    }
    lines(&mut w, id);
    leaves(&mut w);
    one_ambush(&mut w, "bushes");
    while at(&w, bushes, "goblin ambusher").is_empty() {
        half_minutes(&mut w, 1);
    }
    let said = lines(&mut w, id).join(" ");
    assert!(said.contains("The dead bushes get up."), "{said}");
    let goblins = at(&w, bushes, "goblin ambusher");
    assert!((3..=4).contains(&goblins.len()));
    // it stands while they're about
    half_minutes(&mut w, 2);
    assert_eq!(at(&w, bushes, "supply wagon").len(), 1);
    crate::casting::plr(&mut w, id).level = 7;
    for m in goblins {
        kill(&mut w, id, m);
    }
    let before = crate::casting::plr(&mut w, id).exp;
    fire(&mut w, "medium_tick");
    assert_eq!(crate::casting::plr(&mut w, id).exp - before, 250);
    assert!(lines(&mut w, id).join(" ").contains("For the bushes"));
    while going(&mut w) {
        half_minutes(&mut w, 1);
    }
    assert_eq!(crate::casting::plr(&mut w, id).exp - before, 750);
    assert!(
        lines(&mut w, id)
            .join(" ")
            .contains("Quartermaster's compliments")
    );
    assert!(
        !lines(&mut w, bryn).join(" ").contains("compliments"),
        "not there"
    );
    lua::stop();
}

#[test]
fn lost_it_costs_the_camp_and_the_goblins_stay() {
    let (mut w, id) = wagon();
    leaves(&mut w);
    one_ambush(&mut w, "bushes");
    let bushes = named("trade_road_4");
    while at(&w, bushes, "goblin ambusher").is_empty() {
        half_minutes(&mut w, 1);
    }
    put(&mut w, id, bushes);
    let cart = at(&w, bushes, "supply wagon")[0];
    kill(&mut w, id, cart);
    half_minutes(&mut w, 1);
    assert!(!going(&mut w));
    assert_eq!(supplies(&mut w), 2);
    let left = at(&w, bushes, "goblin ambusher");
    assert!(left.len() >= 3);
    assert!(at(&w, bushes, "royal army archer").is_empty());
    for m in left {
        assert!(!w.active_monsters.is_pinned(m));
    }
    lua::stop();
}

#[test]
fn a_sysop_can_send_one() {
    let (mut w, id) = raid(GATE);
    crate::events::make_sysop(&mut w, id, "Ayla");
    // beside a raid, too
    let said = crate::events::typed(&mut w, id, "#debug spawn event supply_wagon").join(" ");
    assert!(said.contains("supply_wagon begins."), "{said}");
    assert!(going(&mut w));
    let said = crate::events::typed(&mut w, id, "sys events").join(" ");
    assert!(said.contains("supply_wagon"), "{said}");
    crate::events::typed(&mut w, id, "#debug end event supply_wagon");
    assert!(!going(&mut w));
    crate::events::typed(&mut w, id, "#debug spawn event supply_wagon road");
    half_minutes(&mut w, 2);
    let waiting: bool = ask(
        &mut w,
        "next(EVENTS.running('supply_wagon').data.waiting) ~= nil",
    );
    assert!(waiting, "begun on the road, there are goblins on it too");
    crate::events::typed(&mut w, id, "#debug end event supply_wagon");
    assert_eq!(supplies(&mut w), 3, "stopped, it counts for nothing");
    lua::stop();
}

/// How many get there with nobody helping. RAIDS is how many wagons (200), and TUNE a line of Lua on
/// `wagon`, as `wagon.MOST = 5`.
#[test]
#[ignore = "a measurement"]
fn wagons_nobody_helps() {
    let n: u64 = std::env::var("RAIDS").map_or(200, |n| n.parse().unwrap());
    let tune = std::env::var("TUNE").unwrap_or_default();
    let (mut won, mut turns) = (0, 0);
    for seed in 1..=n {
        let (mut w, _) = wagon();
        run(
            &mut w,
            &format!("local wagon = sm.require('packs.old_trade_road.wagon.wagon') {tune}"),
        );
        w.rng = SeededRng::new(seed);
        run(&mut w, "EVENTS.stop('supply_wagon')");
        run(
            &mut w,
            "sm.require('packs.old_trade_road.supplies').change(3 - sm.require('packs.old_trade_road.supplies').level())",
        );
        run(&mut w, START);
        while going(&mut w) {
            fight(&mut w, 1);
            turns += 1;
        }
        won += u64::from(supplies(&mut w) == 4);
        lua::stop();
    }
    eprintln!(
        "{won} of {n} got there, in {} minutes on average",
        turns / 2 / n
    );
}
