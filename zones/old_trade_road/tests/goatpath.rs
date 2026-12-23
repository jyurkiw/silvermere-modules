//! The road past the orc hole (road_north.lua): its rooms, who's on it, and where it ends.

use crate::combat_flow;
use crate::old_trade_road::{GATE, NORTH, NORTHWEST, SOUTHEAST, WEST, named, world};
use crate::old_trade_road_bull_yard::{monsters, name_of, place, player, round};
use crate::old_trade_road_shrine::lines;

use std::collections::BTreeSet;

use silvermere_engine::lua::{self, rooms};
use silvermere_engine::movement::move_user::move_user;
use silvermere_engine::world::World;
use silvermere_script::mlua::{Function, Table};
use silvermere_types::ids::{ActiveMonsterId, MonsterNo, RoomKey, SessionId};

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

/// A monster of the pack's by its id, as active monster `n`, whole, in room `key`.
fn put_monster(w: &mut World, id: &str, n: u16, key: RoomKey) -> ActiveMonsterId {
    let sm: Table = lua::host().unwrap().global("sm").unwrap();
    let ids: Table = sm.get("id").unwrap();
    let find: Function = ids.get("monster").unwrap();
    let kind: i32 = find.call(format!("old_trade_road:{id}")).unwrap();
    let m = combat_flow::spawn(w, MonsterNo(kind), GATE.room.0, n);
    place(w, m, key);
    m
}

/// Sets a number in one of the zone's modules.
fn set(module: &str, field: &str, value: i64) {
    let sm: Table = lua::host().unwrap().global("sm").unwrap();
    let require: Function = sm.get("require").unwrap();
    let m: Table = require
        .call(format!("packs.old_trade_road.{module}"))
        .unwrap();
    m.set(field, value).unwrap();
}

fn m_hp(w: &World, m: ActiveMonsterId) -> i32 {
    i32::from(w.active_monsters.peek(m).unwrap().hp)
}

/// One round of a monster's blows at Ayla, who can't be killed: how many he struck, and whether he
/// raged at the end of it.
fn blows(w: &mut World, id: SessionId, m: ActiveMonsterId) -> (usize, bool) {
    let p = w.session_mut(id).unwrap().character.as_mut().unwrap();
    (p.hp, p.maxhp) = (5000, 5000);
    lines(w, id);
    round(w, &[m]);
    let seen = lines(w, id);
    let count = seen
        .iter()
        .filter(|l| l.contains("rc berserker") && l.contains(" you"))
        .count();
    (count, seen.iter().any(|l| l.contains("howls and tears")))
}

#[test]
fn a_berserker_pays_for_one_round_of_three_blows_and_never_with_his_life() {
    let mut w = world();
    let key = named(&road(40));
    let id = player(&mut w, "Ayla", key);
    let m = put_monster(&mut w, "orc_berserker", 9001, key);
    // never, at first: two blows in a round that he fights
    set("berserk", "PCT", 0);
    let mut fought = 0;
    for _ in 0..40 {
        let (n, raged) = blows(&mut w, id, m);
        assert!(!raged && (n == 0 || n == 2), "{n}");
        fought += n / 2;
    }
    assert!(fought > 5, "{fought}");
    assert_eq!(m_hp(&w, m), 90);
    // once: he pays 22 at the end of a round he fought, has three blows in the next, then two
    let mut thrice = 0;
    for _ in 0..40 {
        w.active_monsters.peek_mut(m).unwrap().hp = 90;
        set("berserk", "PCT", 100);
        let (n, raged) = blows(&mut w, id, m);
        assert_eq!(raged, n > 0, "only after a round he fought");
        assert_eq!(m_hp(&w, m), if raged { 68 } else { 90 });
        set("berserk", "PCT", 0);
        let (n, _) = blows(&mut w, id, m);
        assert!(n == 0 || n == if raged { 3 } else { 2 }, "{n} {raged}");
        thrice += usize::from(n == 3);
        let (n, _) = blows(&mut w, id, m);
        assert!(n == 0 || n == 2, "one round only: {n}");
    }
    assert!(thrice > 3, "{thrice}");
    // with 22 left he keeps them
    set("berserk", "PCT", 100);
    for _ in 0..20 {
        w.active_monsters.peek_mut(m).unwrap().hp = 22;
        assert!(!blows(&mut w, id, m).1);
        assert_eq!(m_hp(&w, m), 22);
    }
    lua::stop();
}

#[test]
fn the_fighters_are_as_strong_as_the_design_has_them() {
    let w = world();
    for (name, hp, ac, dr, exp) in [
        ("half-orc mercenary", 60, 20, 1, 50),
        ("goblin warrior", 60, 20, 1, 50),
        ("orc warrior", 85, 30, 2, 155),
        ("orc berserker", 90, 30, 3, 160),
    ] {
        let k = w.monsters.values().find(|m| m.name == name).unwrap();
        let has = (k.maxhp as i32, k.ac as i32, k.dr as i32, k.exp as i32);
        assert_eq!(has, (hp, ac, dr, exp), "{name}");
        // the server keeps them added up
        let pct = k.attacks.iter().map(|a| a.pct as i32).max();
        assert_eq!(pct, Some(100), "{name}");
        assert_eq!(k.genindex, 0, "{name} never spawns by himself");
    }
    lua::stop();
}
