//! The road past the orc hole (road_north.lua): its rooms, who's on it, and where it ends.

use crate::combat_flow;
use crate::old_trade_road::{EAST, GATE, NORTH, NORTHWEST, SOUTHEAST, WEST, named, world};
use crate::old_trade_road_bull_yard::{
    end_round, hp, monsters, name_of, place, player, put, room_of, round,
};
use crate::old_trade_road_shrine::lines;

use std::collections::{BTreeMap, BTreeSet};

use silvermere_engine::combat::monster_cast;
use silvermere_engine::lua::{self, rooms};
use silvermere_engine::movement::move_user::move_user;
use silvermere_engine::world::World;
use silvermere_script::Tier;
use silvermere_script::mlua::{Function, IntoLuaMulti, Table};
use silvermere_types::enums::ExitType;
use silvermere_types::ids::{ActiveMonsterId, MonsterNo, RoomKey, SessionId, SpellNo};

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
pub fn put_monster(w: &mut World, id: &str, n: u16, key: RoomKey) -> ActiveMonsterId {
    let sm: Table = lua::host().unwrap().global("sm").unwrap();
    let ids: Table = sm.get("id").unwrap();
    let find: Function = ids.get("monster").unwrap();
    let kind: i32 = find.call(format!("old_trade_road:{id}")).unwrap();
    let m = combat_flow::spawn(w, MonsterNo(kind), GATE.room.0, n);
    place(w, m, key);
    m
}

/// Sets a number in one of the zone's modules.
pub fn set(module: &str, field: &str, value: i64) {
    let sm: Table = lua::host().unwrap().global("sm").unwrap();
    let require: Function = sm.get("require").unwrap();
    let m: Table = require
        .call(format!("packs.old_trade_road.{module}"))
        .unwrap();
    m.set(field, value).unwrap();
}

pub fn m_hp(w: &World, m: ActiveMonsterId) -> i32 {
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
fn the_tribes_are_as_strong_as_the_design_has_them() {
    let w = world();
    for (name, hp, ac, dr, exp) in [
        ("half-orc mercenary", 60, 20, 1, 50),
        ("goblin warrior", 60, 20, 1, 50),
        ("orc warrior", 85, 30, 2, 155),
        ("orc berserker", 90, 30, 3, 160),
        ("goblin stalker", 70, 25, 1, 155),
        ("goblin shaman", 70, 15, 1, 150),
        ("orc mage", 65, 10, 0, 150),
        ("orc priest", 75, 10, 1, 150),
    ] {
        let k = w.monsters.values().find(|m| m.name == name).unwrap();
        let has = (k.maxhp as i32, k.ac as i32, k.dr as i32, k.exp);
        assert_eq!(has, (hp, ac, dr, exp), "{name}");
        // the server keeps them added up
        let pct = k.attacks.iter().map(|a| a.pct as i32).max();
        assert_eq!(pct, Some(100), "{name}");
        assert_eq!(k.genindex, 0, "{name} never spawns by himself");
    }
    lua::stop();
}

pub fn spell_no(w: &World, name: &str) -> SpellNo {
    w.spells.values().find(|s| s.name == name).unwrap().number
}

pub fn heal(w: &mut World, id: SessionId) {
    let p = w.session_mut(id).unwrap().character.as_mut().unwrap();
    (p.hp, p.maxhp, p.mr) = (5000, 5000, 0);
}

#[test]
fn each_caster_has_a_spell_of_its_own() {
    let mut w = world();
    let key = named(&road(40));
    let id = player(&mut w, "Ayla", key);
    for (n, kind, spell, pct, least, most, says) in [
        (
            9001,
            "goblin_shaman",
            "hex",
            45,
            4,
            14,
            "spits a hex at you",
        ),
        (
            9002,
            "orc_mage",
            "fire bolt",
            50,
            6,
            18,
            "throws a fire bolt at you",
        ),
        (
            9003,
            "orc_priest",
            "dark prayer",
            40,
            4,
            14,
            "gurgles a dark prayer at you",
        ),
    ] {
        let m = put_monster(&mut w, kind, n, key);
        let number = spell_no(&w, spell);
        let k = &w.monsters[&w.active_monsters.peek(m).unwrap().knownnum];
        assert_eq!(
            (k.spells[0].spell, k.spells[0].pct),
            (number, pct),
            "{kind}"
        );
        let (mut low, mut high) = (i16::MAX, 0);
        for _ in 0..300 {
            heal(&mut w, id);
            lines(&mut w, id);
            w.active_monsters.peek_mut(m).unwrap().energy = 1000;
            monster_cast(&mut w, m, None, id, i32::from(number.0));
            let lost = 5000 - hp(&w, id);
            let seen = lines(&mut w, id).join(" ");
            assert!(lost == 0 || seen.contains(says), "{lost} {seen}");
            if lost > 0 {
                (low, high) = (low.min(lost), high.max(lost));
            }
        }
        assert_eq!((low, high), (least, most), "{kind}");
        silvermere_engine::monsters::owned::despawn(&mut w, m);
    }
    lua::stop();
}

/// Ayla with a larva under her skin.
fn spat_at(w: &mut World, id: SessionId, priest: ActiveMonsterId) {
    let larva = spell_no(w, "strange larva");
    w.active_monsters.peek_mut(priest).unwrap().energy = 1000;
    monster_cast(w, priest, None, id, i32::from(larva.0));
}

fn has_larva(w: &World, id: SessionId) -> bool {
    let larva = spell_no(w, "strange larva");
    w.session(id)
        .unwrap()
        .player()
        .unwrap()
        .spells
        .contains(&larva)
}

#[test]
fn the_larva_bites_for_twelve_rounds() {
    let mut w = world();
    let key = named(&road(40));
    let id = player(&mut w, "Ayla", key);
    let m = put_monster(&mut w, "orc_priest", 9001, key);
    // the spit: a twentieth of its attacks, and the larva with it
    let k = &w.monsters[&w.active_monsters.peek(m).unwrap().knownnum];
    assert_eq!((k.attacks[0].pct, k.attacks[1].pct), (95, 100));
    assert_eq!(k.attacks[1].hitspell, spell_no(&w, "strange larva"));
    let mut total = 0;
    for _ in 0..100 {
        heal(&mut w, id);
        lines(&mut w, id);
        spat_at(&mut w, id, m);
        let seen = lines(&mut w, id).join(" ");
        assert!(seen.contains("It burrows under your skin!"), "{seen}");
        let (mut rounds, mut bites, mut since) = (0, 0, 0);
        while has_larva(&w, id) {
            (rounds, since) = (rounds + 1, since + 1);
            let before = hp(&w, id);
            end_round(&mut w);
            let lost = before - hp(&w, id);
            if lost > 0 {
                assert!((5..=7).contains(&lost), "{lost}");
                assert!((2..=4).contains(&since), "{since} rounds after the last");
                (bites, since) = (bites + 1, 0);
                total += i32::from(lost);
            }
        }
        assert_eq!(rounds, 12);
        assert_eq!(since, 0, "the last bite is in the last round");
        assert!((3..=6).contains(&bites), "{bites}");
    }
    assert!((2250..2800).contains(&total), "25 each or so: {total}");
    lua::stop();
}

#[test]
fn a_second_larva_starts_the_minute_again_and_a_cure_ends_it() {
    let mut w = world();
    let key = named(&road(40));
    let id = player(&mut w, "Ayla", key);
    let m = put_monster(&mut w, "orc_priest", 9001, key);
    heal(&mut w, id);
    spat_at(&mut w, id, m);
    for _ in 0..8 {
        end_round(&mut w);
    }
    spat_at(&mut w, id, m);
    let mut rounds = 0;
    while has_larva(&w, id) {
        end_round(&mut w);
        rounds += 1;
    }
    assert_eq!(rounds, 12, "the minute again, and only one larva");
    // it ends as any poison does
    spat_at(&mut w, id, m);
    assert!(has_larva(&w, id));
    crate::old_trade_road_shrine::cure_poison(&mut w, id);
    assert!(!has_larva(&w, id));
    let before = hp(&w, id);
    for _ in 0..12 {
        end_round(&mut w);
    }
    assert_eq!(hp(&w, id), before);
    lua::stop();
}

// ---- the path's rooms (goatpath.lua) ----

const DENS: [&str; 8] = [
    "raiders_banner",
    "raiders_tents",
    "raiders_cook_fires",
    "weeping_cave",
    "goatpath_overlook",
    "goatherds_hut",
    "goat_pen",
    "sunken_barge",
];
const LONERS: [&str; 7] = [
    "raiders_camp_2",
    "goatpath_3",
    "goatpath_6",
    "goatpath_9",
    "goatpath_12",
    "goatpath_15",
    "goatpath_17",
];

/// Every room of the path that can be walked to from `start`, without the road.
fn path_rooms(w: &World, start: RoomKey) -> BTreeSet<u32> {
    let last = named("sunken_barge").room.0;
    let first = named("goatpath_1").room.0;
    let mut seen = BTreeSet::from([start.room.0]);
    let mut todo = vec![start];
    while let Some(key) = todo.pop() {
        for e in &w.room(key).unwrap().exits {
            let to = e.target.0;
            if (first..=last).contains(&to) && e.kind == ExitType::Normal && seen.insert(to) {
                todo.push(RoomKey::new(key.map.0, to));
            }
        }
    }
    seen
}

#[test]
fn the_goatpath_runs_from_the_crossing_to_the_bridge() {
    let mut w = world();
    // 30 rooms on the path's side of the road, and the raiders' camp's 6 on the other
    let river = path_rooms(&w, named("goatpath_18"));
    assert_eq!(river.len(), 30);
    let camp = path_rooms(&w, named("raiders_camp_1"));
    assert_eq!(camp.len(), 6);
    assert!(river.is_disjoint(&camp));
    // both start at the crossing, and the hole has no way in
    let crossing = w.room(named(&road(36))).unwrap();
    let to: Vec<u32> = crossing.exits.iter().map(|e| e.target.0).collect();
    for name in ["goatpath_1", "raiders_camp_1"] {
        assert!(to.contains(&named(name).room.0), "{name}");
    }
    for e in &w.room(named("orc_hole_1")).unwrap().exits {
        assert!(!river.contains(&e.target.0) && !camp.contains(&e.target.0));
    }
    // each room names the ways out it has, and fits the screen
    for &n in river.iter().chain(&camp) {
        let r = w.room(RoomKey::new(18, n)).unwrap();
        let desc = r.desc.join(" ");
        assert!(r.desc.iter().all(|l| l.len() <= 70), "{desc}");
        for (i, name) in [
            (0, "north"),
            (1, "south"),
            (2, "east"),
            (3, "west"),
            (4, "northeast"),
            (5, "northwest"),
            (6, "southeast"),
            (7, "southwest"),
        ] {
            let words: Vec<&str> = desc.split(|c: char| !c.is_alphabetic()).collect();
            if r.exits[i].target.0 != 0 {
                assert!(words.contains(&name), "{name}: {desc}");
            }
        }
        assert_eq!(
            (r.minlevel, r.maxlevel),
            (0, 0),
            "nothing by itself: {desc}"
        );
    }
    // the way out by the river is plain, and the way in has to be found
    let id = player(&mut w, "Ayla", named("goatpath_18"));
    assert!(move_user(&mut w, id, EAST, 0), "nobody is stuck");
    assert!(!move_user(&mut w, id, WEST, 0), "hidden");
    let bridge = w.room(named(&road(17))).unwrap();
    assert!(
        !bridge.desc.join(" ").contains("the west"),
        "{:?}",
        bridge.desc
    );
    let mut tries = 0;
    while !move_user(&mut w, id, WEST, 0) {
        crate::old_trade_road_maze::say(&mut w, id, "search west");
        tries += 1;
        assert!(tries < 500, "never found");
    }
    lua::stop();
}

#[test]
fn a_dead_end_holds_two_to_four_and_the_path_one() {
    let mut w = world();
    let id = player(&mut w, "Ayla", GATE);
    let mut counts = [0; 5];
    let mut who: BTreeMap<&str, BTreeSet<String>> = BTreeMap::new();
    for _ in 0..40 {
        for name in DENS.into_iter().chain(LONERS) {
            let key = named(name);
            put(&mut w, id, key);
            let here = monsters(&w, key);
            if LONERS.contains(&name) {
                assert_eq!(here.len(), 1, "{name}");
            } else {
                counts[here.len()] += 1;
            }
            let names: Vec<String> = here.iter().map(|&m| name_of(&w, m)).collect();
            let casters = names
                .iter()
                .filter(|n| ["orc priest", "orc mage", "goblin shaman"].contains(&n.as_str()))
                .count();
            if name != "weeping_cave" {
                assert!(casters <= names.len().div_ceil(2), "{name}: {names:?}");
            }
            who.entry(name).or_default().extend(names);
            for m in here {
                silvermere_engine::monsters::owned::despawn(&mut w, m);
            }
        }
        put(&mut w, id, GATE);
    }
    // 320 of them: a quarter, half, a quarter
    assert_eq!(counts[0] + counts[1], 0);
    assert!((50..115).contains(&counts[2]), "{counts:?}");
    assert!((125..195).contains(&counts[3]), "{counts:?}");
    assert!((50..115).contains(&counts[4]), "{counts:?}");
    assert!(who["weeping_cave"].contains("orc priest"));
    assert!(who["goatpath_3"].contains("goblin warrior"));
    lua::stop();
}

// ---- the stalkers (stalkers.lua) ----

pub fn medium_tick(w: &mut World) {
    w.wall += 3;
    lua::fire(w, "medium_tick", Tier::Event, |_, lua| {
        ().into_lua_multi(lua)
    });
    rooms::run_queued(w);
}

/// Every stalker in the world, and where it is.
fn stalkers(w: &World) -> Vec<(ActiveMonsterId, RoomKey)> {
    (1..=60)
        .map(|n| RoomKey::new(18, n))
        .chain([named(&road(36))])
        .chain(goatpath(w))
        .collect::<BTreeSet<_>>()
        .into_iter()
        .flat_map(|key| monsters(w, key).into_iter().map(move |m| (m, key)))
        .filter(|&(m, _)| name_of(w, m) == "goblin stalker")
        .collect()
}

fn goatpath(w: &World) -> Vec<RoomKey> {
    let mut all = path_rooms(w, named("goatpath_1"));
    all.extend(path_rooms(w, named("raiders_camp_1")));
    all.into_iter().map(|n| RoomKey::new(18, n)).collect()
}

#[test]
fn three_stalkers_roam_the_path_and_nowhere_else() {
    let mut w = world();
    let path: BTreeSet<RoomKey> = goatpath(&w).into_iter().collect();
    assert_eq!(path.len(), 36);
    let crossing = named(&road(36));
    let (mut seen, mut steps, mut last) = (BTreeSet::new(), 0, BTreeMap::new());
    let ticks = 2000;
    for _ in 0..ticks {
        medium_tick(&mut w);
        let now = stalkers(&w);
        assert_eq!(now.len(), 3, "with nobody near");
        for (m, key) in now {
            assert!(path.contains(&key) || key == crossing, "{key:?}");
            if let Some(before) = last.insert(m, key)
                && before != key
            {
                steps += 1;
            } else {
                assert_ne!(key, crossing, "it doesn't stop on the road");
            }
            seen.insert(key);
        }
    }
    assert_eq!(seen.len(), 37, "everywhere, the crossing too");
    let share = f64::from(steps) / f64::from(ticks * 3);
    assert!((0.32..0.40).contains(&share), "{share}");
    lua::stop();
}

#[test]
fn a_dead_stalker_is_made_good_out_of_sight() {
    let mut w = world();
    let id = player(&mut w, "Ayla", named("goatpath_10"));
    medium_tick(&mut w);
    let first = stalkers(&w);
    assert_eq!(first.len(), 3);
    // one dead: two are enough, for five minutes
    crate::old_trade_road::kill(&mut w, id, first[0].0);
    medium_tick(&mut w);
    assert_eq!(stalkers(&w).len(), 2);
    // two dead: another at once, neither where she is nor next to it
    let near: Vec<RoomKey> = ["goatpath_9", "goatpath_10", "goatpath_11"]
        .map(named)
        .into();
    crate::old_trade_road::kill(&mut w, id, first[1].0);
    medium_tick(&mut w);
    let now = stalkers(&w);
    assert_eq!(now.len(), 2);
    // (its id may be a dead one's)
    let new = now.iter().find(|s| s.0 != first[2].0).unwrap();
    assert!(!near.contains(&new.1), "{new:?}");
    // and the third when its time has come
    w.wall += 4 * 60;
    medium_tick(&mut w);
    assert_eq!(stalkers(&w).len(), 2);
    w.wall += 61;
    medium_tick(&mut w);
    assert_eq!(stalkers(&w).len(), 3);
    lua::stop();
}

#[test]
fn its_first_blow_in_a_room_is_a_backstab() {
    let mut w = world();
    let id = player(&mut w, "Ayla", GATE);
    medium_tick(&mut w);
    let (m, _) = stalkers(&w)[0];
    set("stalkers", "STEP_PCT", 100);
    let (mut stabs, mut most, mut plain) = (0, 0, 0);
    for _ in 0..60 {
        // it walks somewhere, and there she is
        medium_tick(&mut w);
        let at = room_of(&w, m);
        put(&mut w, id, at);
        let mut blow = 0;
        for _ in 0..4 {
            // the two of them alone
            for other in monsters(&w, at) {
                if other != m {
                    silvermere_engine::monsters::owned::despawn(&mut w, other);
                }
            }
            heal(&mut w, id);
            lines(&mut w, id);
            round(&mut w, &[m]);
            for line in lines(&mut w, id) {
                if line.contains("steps out from behind you") {
                    assert_eq!(blow, 0, "the first only");
                    stabs += 1;
                } else if line.contains("talker cuts") && line.contains(" you") {
                    blow += 1;
                    if let Some(d) = line
                        .split(" for ")
                        .nth(1)
                        .and_then(|s| s.split(' ').next())
                        .and_then(|n| n.parse::<i32>().ok())
                    {
                        most = most.max(d);
                        plain += i32::from(blow > 1);
                        assert!(blow == 1 || d <= 11, "{line}");
                    }
                }
            }
            medium_tick(&mut w);
            assert_eq!(room_of(&w, m), at, "it stays with her");
        }
        put(&mut w, id, GATE);
        // it lets go of the fight
        for _ in 0..3 {
            medium_tick(&mut w);
        }
    }
    assert!(stabs > 20 && plain > 50, "{stabs} {plain}");
    assert!((12..=16).contains(&most), "half as much again: {most}");
    lua::stop();
}

#[test]
fn a_restart_finds_them_and_one_that_strays_is_replaced() {
    let mut w = world();
    medium_tick(&mut w);
    let old: BTreeSet<ActiveMonsterId> = stalkers(&w).iter().map(|s| s.0).collect();
    lua::stop();
    lua::start(&mut w).expect("the pack starts again");
    for _ in 0..40 {
        medium_tick(&mut w);
        let now: BTreeSet<ActiveMonsterId> = stalkers(&w).iter().map(|s| s.0).collect();
        assert_eq!(now, old, "the same three, and no more");
    }
    // one runs after her down the road, and stays while she's there
    let road = named(&road(34));
    let id = player(&mut w, "Ayla", road);
    let m = *old.first().unwrap();
    place(&mut w, m, road);
    for _ in 0..10 {
        medium_tick(&mut w);
        assert_eq!(room_of(&w, m), road);
    }
    // she's gone: so is it, and another is on the path
    put(&mut w, id, GATE);
    for _ in 0..4 {
        medium_tick(&mut w);
    }
    let path = goatpath(&w);
    assert!(monsters(&w, road).is_empty());
    let now = stalkers(&w);
    assert_eq!(now.len(), 3);
    assert!(
        now.iter()
            .all(|s| path.contains(&s.1) || s.1 == named("trade_road_36"))
    );
    lua::stop();
}

// what tools that draw the world are told: the dens, and the goblins' camps in the field
#[test]
fn the_zones_scripted_lairs_are_declared() {
    let w = world();
    let lairs = crate::support::declared_lairs(&w);
    let of = |name: &str| {
        let key = named(name);
        let l = lairs
            .iter()
            .find(|l| (l.map, l.room) == (key.map.0, key.room.0))
            .unwrap_or_else(|| panic!("{name} isn't declared"));
        let mut kinds: Vec<String> = l
            .monsters
            .iter()
            .map(|n| {
                w.monsters[&silvermere_types::ids::MonsterNo(*n as _)]
                    .name
                    .clone()
            })
            .collect();
        kinds.sort();
        (l.max, kinds)
    };
    for n in [3, 6, 9, 12, 15, 17] {
        assert_eq!(of(&format!("goatpath_{n}")).0, 1, "one on the path");
    }
    for den in [
        "weeping_cave",
        "goatpath_overlook",
        "goatherds_hut",
        "goat_pen",
        "sunken_barge",
        "raiders_banner",
        "raiders_tents",
        "raiders_cook_fires",
    ] {
        assert_eq!(of(den).0, 4, "{den}");
    }
    assert_eq!(of("raiders_camp_2").0, 1);
    let field = ["goblin huntsman", "goblin rustler", "goblin tribesman"];
    assert_eq!(
        of("olgam_bull_yard_1_1"),
        (4, field.map(String::from).to_vec())
    );
    let below = ["goblin huntsman", "goblin rustler", "goblin war-shaman"];
    assert_eq!(
        of("olgam_cornfield_pit"),
        (4, below.map(String::from).to_vec())
    );
    // the maze's: some with a warlock and some without
    let warlock = w
        .monsters
        .values()
        .find(|m| m.name == "goblin warlock")
        .unwrap();
    let camps = lairs.iter().filter(|l| {
        let r = &w.rooms[&RoomKey::new(l.map, l.room)];
        r.name == "The Cornfield Maze"
    });
    let (with, without): (Vec<_>, Vec<_>) =
        camps.partition(|l| l.monsters.contains(&i64::from(warlock.number.0)));
    assert!(!with.is_empty() && !without.is_empty());
    lua::stop();
}
