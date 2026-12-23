//! The sheriff's message in the raid (raid/message.lua): the runner who carries it, the letter he drops,
//! and who is paid for either.

use crate::old_trade_road::{GATE, kill, named};
use crate::old_trade_road_bull_yard::{monsters, name_of, player, put};
use crate::old_trade_road_maze::say;
use crate::old_trade_road_raid::{ask, bands, fire, half_minutes, raid, run};
use crate::old_trade_road_raid_city::fight;
use crate::old_trade_road_shrine::lines;

use silvermere_engine::lua::{self, rooms};
use silvermere_engine::{SeededRng, SessionId, World};
use silvermere_types::ids::{ActiveMonsterId, RoomKey};

const SHERIFF_ST: RoomKey = RoomKey::new(1, 102);

fn exp(w: &World, id: SessionId) -> i64 {
    w.session(id).unwrap().player().unwrap().exp as i64
}

/// High enough that what they're given doesn't make them train first.
fn grown(w: &mut World, id: SessionId) {
    crate::casting::plr(w, id).level = 30;
}

/// The monsters of the runner's band.
fn runners(w: &World) -> Vec<(ActiveMonsterId, RoomKey)> {
    let rooms: Vec<RoomKey> = w.room_state.keys().copied().collect();
    rooms
        .into_iter()
        .flat_map(|key| monsters(w, key).into_iter().map(move |m| (m, key)))
        .filter(|(m, _)| ["runner", "bodyguard"].contains(&name_of(w, *m).as_str()))
        .collect()
}

/// The raid with nobody between the runner and the camp.
fn clear_road(at: RoomKey) -> (World, SessionId) {
    let (mut w, id) = raid(at);
    grown(&mut w, id);
    // the fixture's item that it's made like is a blank one
    let letter = w.items.values_mut().find(|i| i.name == "request for aid");
    letter.unwrap().gettable = 1;
    run(
        &mut w,
        "sm.require('packs.old_trade_road.raid.raid').MOST = 0
         sm.require('packs.old_trade_road.raid.city').WATCH_MOST = 0
         for _, b in ipairs(EVENTS.running('raid'):bands('watch')) do b:dismiss() end",
    );
    no_raiders(&mut w);
    (w, id)
}

fn no_raiders(w: &mut World) {
    run(
        w,
        "for _, b in ipairs(EVENTS.running('raid'):bands('raiders')) do b:dismiss() end",
    );
}

fn message(w: &mut World) -> String {
    ask(w, "EVENTS.running('raid').data.message or 'none'")
}

#[test]
fn a_runner_with_a_clear_road_pays_everyone_in_the_captains_tent() {
    let (mut w, id) = clear_road(GATE);
    let seen = lines(&mut w, id).join("\n");
    assert!(
        !seen.contains("sealed letter"),
        "only the sheriff's street sees it"
    );
    let there = runners(&w);
    assert_eq!(there.len(), 3);
    assert!(there.iter().all(|(_, key)| *key == SHERIFF_ST));
    let tent = named("army_camp_pavilion");
    let bryn = player(&mut w, "Bryn", tent);
    let cato = player(&mut w, "Cato", named("army_camp_street_north"));
    grown(&mut w, bryn);
    grown(&mut w, cato);
    put(&mut w, id, tent);
    let before = [id, bryn, cato].map(|p| exp(&w, p));
    let mut waited = 0;
    while !runners(&w).iter().any(|(_, key)| *key == tent) {
        w.wall += 3;
        fire(&mut w, "medium_tick");
        waited += 1;
        assert!(waited < 400, "he's lost");
    }
    // 57 rooms or so, at 15 seconds each
    assert!((200..320).contains(&waited), "{waited}");
    for _ in 0..4 {
        fire(&mut w, "medium_tick");
    }
    assert_eq!(message(&mut w), "none", "he has to get his breath back");
    for _ in 0..2 {
        fire(&mut w, "medium_tick");
    }
    assert_eq!(message(&mut w), "runner");
    let gained: Vec<i64> = [id, bryn, cato]
        .iter()
        .zip(before)
        .map(|(p, b)| exp(&w, *p) - b)
        .collect();
    assert_eq!(gained, [5000, 5000, 0]);
    assert!(runners(&w).is_empty());
    half_minutes(&mut w, 2);
    assert_eq!(exp(&w, id) - before[0], 5000, "once");
    lua::stop();
}

#[test]
fn his_letter_pays_the_group_of_whoever_brings_it_once() {
    let (mut w, id) = clear_road(SHERIFF_ST);
    let bryn = player(&mut w, "Bryn", SHERIFF_ST);
    grown(&mut w, bryn);
    say(&mut w, id, "invite bryn");
    say(&mut w, bryn, "join ayla");
    for (m, _) in runners(&w) {
        kill(&mut w, id, m);
    }
    say(&mut w, bryn, "get request");
    let before = [id, bryn].map(|p| exp(&w, p));
    // with nobody there to take it
    let tent = named("army_camp_pavilion");
    put(&mut w, bryn, tent);
    let seen = say(&mut w, bryn, "turn in request");
    assert!(seen.contains("nobody here"), "{seen}");
    rooms::tick(&mut w);
    let seen = say(&mut w, bryn, "turn in request");
    assert!(
        seen.contains("You hand the captain the sheriff's letter."),
        "{seen}"
    );
    assert_eq!(message(&mut w), "letter");
    let gained: Vec<i64> = [id, bryn]
        .iter()
        .zip(before)
        .map(|(p, b)| exp(&w, *p) - b)
        .collect();
    assert_eq!(gained, [3000, 3000]);
    let seen = say(&mut w, bryn, "turn in request");
    assert!(seen.contains("What request?"), "{seen}");
    lua::stop();
}

#[test]
fn a_letter_outlives_its_raid_by_nothing() {
    let (mut w, id) = clear_road(SHERIFF_ST);
    for (m, _) in runners(&w) {
        kill(&mut w, id, m);
    }
    say(&mut w, id, "get request");
    assert!(say(&mut w, id, "inventory").contains("request for aid"));
    run(&mut w, "EVENTS.stop('raid')");
    let seen = lines(&mut w, id).join(" ");
    assert!(seen.contains("comes to pieces"), "{seen}");
    assert!(!say(&mut w, id, "inventory").contains("request for aid"));
    lua::stop();
}

#[test]
fn by_himself_he_never_gets_there() {
    for seed in 1..=5 {
        let (mut w, id) = raid(GATE);
        w.rng = SeededRng::new(seed);
        put(&mut w, id, named("command_tent"));
        for _ in 0..40 {
            fight(&mut w, 1);
            if bands(&mut w, "runner").0 == 0 {
                break;
            }
        }
        assert_eq!(bands(&mut w, "runner").0, 0, "seed {seed}");
        assert_eq!(message(&mut w), "none", "seed {seed}");
        lua::stop();
    }
}

#[test]
fn the_camp_sends_eight_and_makes_them_up_every_five_minutes() {
    let (mut w, id) = clear_road(GATE);
    let soldiers = |w: &World, key: RoomKey| -> Vec<ActiveMonsterId> {
        let here = monsters(w, key).into_iter();
        here.filter(|&m| name_of(w, m).ends_with("royal army soldier"))
            .collect()
    };
    half_minutes(&mut w, 12);
    assert_eq!(bands(&mut w, "soldiers").0, 0, "nobody has asked");
    run(
        &mut w,
        "local ev = EVENTS.running('raid') ev.data.message, ev.data.asked = 'letter', ev.ticks",
    );
    half_minutes(&mut w, 1);
    assert_eq!(bands(&mut w, "soldiers"), (1, 8));
    // 16 rooms
    half_minutes(&mut w, 9);
    let north = named("western_bridge_north");
    let there = soldiers(&w, north);
    assert_eq!(there.len(), 8);
    assert!(
        there
            .iter()
            .all(|&m| w.active_monsters.peek(m).unwrap().hpregen == 0)
    );
    for &m in &there[..3] {
        kill(&mut w, id, m);
    }
    assert_eq!(bands(&mut w, "soldiers").1, 5);
    half_minutes(&mut w, 1);
    assert_eq!(bands(&mut w, "soldiers"), (2, 8), "made up to eight");
    half_minutes(&mut w, 30);
    assert_eq!(bands(&mut w, "soldiers").1, 8, "and never more");
    run(&mut w, "EVENTS.stop('raid')");
    assert!(soldiers(&w, north).is_empty());
    lua::stop();
}
