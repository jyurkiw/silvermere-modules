//! The feud in the fenced field (old_trade_road/bull_yard.lua): the Old Bull wanders it, the
//! goblins camp in it, and they fight each other and nobody else.

use crate::casting::lines;
use crate::old_trade_road::{EAST, GATE, NORTH, WEST, at, known, monster_in, named, world};

use std::collections::{BTreeMap, BTreeSet};

use silvermere_engine::lua::{self, rooms};
use silvermere_engine::monsters::combat_ai::do_monster_combat;
use silvermere_engine::monsters::owned::target_of;
use silvermere_engine::movement::move_user::{move_user, set_user_location};
use silvermere_engine::{SessionId, World};
use silvermere_script::Tier;
use silvermere_script::mlua::IntoLuaMulti;
use silvermere_testkit::fixtures::base::enter;
use silvermere_types::enums::{MessageLevel, MonsterType};
use silvermere_types::ids::{ActiveMonsterId, RoomKey};

const CAMPS: [(i32, i32); 12] = [
    (6, 2),
    (1, 7),
    (7, 7),
    (11, 5),
    (1, 1),
    (9, 1),
    (3, 3),
    (11, 3),
    (0, 5),
    (8, 5),
    (4, 6),
    (10, 7),
];
const GOBLINS: [&str; 3] = ["goblin tribesman", "goblin huntsman", "goblin rustler"];
/// Only in the corn maze (maze.rs).
const WARLOCK: &str = "goblin warlock";

fn cell(x: i32, y: i32) -> RoomKey {
    named(&format!("olgam_bull_yard_{x}_{y}"))
}

/// A player with hit points to spare, standing in `key`.
pub fn player(w: &mut World, name: &str, key: RoomKey) -> SessionId {
    let id = enter(w, name, GATE.room.0, MessageLevel::Low);
    put(w, id, key);
    let p = w.session_mut(id).unwrap().character.as_mut().unwrap();
    (p.hp, p.maxhp) = (20_000, 20_000);
    id
}

pub fn put(w: &mut World, id: SessionId, key: RoomKey) {
    set_user_location(w, id, key, true);
    rooms::run_queued(w);
}

pub fn hp(w: &World, id: SessionId) -> i16 {
    w.session(id).unwrap().player().unwrap().hp
}

pub fn monsters(w: &World, key: RoomKey) -> Vec<ActiveMonsterId> {
    let all = w.room_state[&key].monsters;
    all.into_iter().filter(|m| m.0 != 0).collect()
}

pub fn name_of(w: &World, m: ActiveMonsterId) -> String {
    let kind = w.active_monsters.peek(m).unwrap().knownnum;
    w.monsters[&kind].name.clone()
}

pub fn goblins(w: &World, key: RoomKey) -> Vec<ActiveMonsterId> {
    let mut v = monsters(w, key);
    v.retain(|&m| {
        let n = name_of(w, m);
        GOBLINS.contains(&n.as_str()) || n == WARLOCK
    });
    v
}

pub fn room_of(w: &World, m: ActiveMonsterId) -> RoomKey {
    let a = w.active_monsters.peek(m).unwrap();
    RoomKey {
        map: a.map,
        room: a.room,
    }
}

/// Moves a monster without a step: the game's own walk isn't what's tested.
pub fn place(w: &mut World, m: ActiveMonsterId, key: RoomKey) {
    let from = room_of(w, m);
    for slot in w.room_state.get_mut(&from).unwrap().monsters.iter_mut() {
        if *slot == m {
            *slot = ActiveMonsterId(0);
        }
    }
    let to = &mut w.room_state.get_mut(&key).unwrap().monsters;
    *to.iter_mut().find(|s| s.0 == 0).unwrap() = m;
    let a = w.active_monsters.peek_mut(m).unwrap();
    (a.map, a.room) = (key.map, key.room);
}

/// Ayla walks in on the bull, so he's there, and is sent away to the gate. He's told of the
/// script on the next tick.
fn with_bull(w: &mut World) -> (SessionId, ActiveMonsterId) {
    let id = player(w, "Ayla", cell(6, 3));
    assert!(move_user(w, id, NORTH, 0));
    let bull = monster_in(w, cell(6, 4), "Old Bull");
    put(w, id, GATE);
    (id, bull)
}

fn tick(w: &mut World) {
    lua::fire(w, "medium_tick", Tier::Event, |_, lua| {
        ().into_lua_multi(lua)
    });
    rooms::run_queued(w);
}

/// One combat round of the monsters, then the scripts' end of round.
pub fn round(w: &mut World, all: &[ActiveMonsterId]) {
    for &m in all {
        if let Some(a) = w.active_monsters.peek_mut(m) {
            a.energy = a.maxenergy as _;
        }
    }
    do_monster_combat(w);
    end_round(w);
}

pub fn end_round(w: &mut World) {
    lua::fire(w, "round_tick", Tier::Event, |_, lua| {
        ().into_lua_multi(lua)
    });
    rooms::run_queued(w);
}

/// Takes the goblins of a room out of the world with no kill (no wait for the camp).
pub fn clear(w: &mut World, key: RoomKey) {
    for m in goblins(w, key) {
        for slot in w.room_state.get_mut(&key).unwrap().monsters.iter_mut() {
            if *slot == m {
                *slot = ActiveMonsterId(0);
            }
        }
        silvermere_engine::monsters::active::delete_active_record(w, m);
    }
    w.room_state.get_mut(&key).unwrap().nummonsters = 0;
}

#[test]
fn the_goblins_step_up_from_the_tribesman() {
    let w = world();
    let k: Vec<_> = GOBLINS.iter().map(|n| known(&w, n)).collect();
    for pair in k.windows(2) {
        let (a, b) = (&pair[0], &pair[1]);
        assert!(b.level > a.level && b.maxhp > a.maxhp && b.ac > a.ac);
        // what a kill pays: exp times level
        assert!(i64::from(b.exp) * b.level as i64 > i64::from(a.exp) * a.level as i64);
        assert!(
            b.attacks[0].max > a.attacks[0].max && b.attacks[0].accuracy > a.attacks[0].accuracy
        );
    }
    // the two new ones spawn only in the camps, and stay there
    for m in &k[1..] {
        assert_eq!((m.montype, m.genindex), (MonsterType::Lair, 0));
    }
    lua::stop();
}

#[test]
fn the_camps_are_scattered_and_spawn_nothing_by_themselves() {
    let w = world();
    let camps: BTreeSet<_> = CAMPS.into_iter().collect();
    for x in 0..12 {
        for y in 0..8 {
            let r = w.room(cell(x, y)).unwrap();
            let text = r.desc.join(" ").contains("cookfire");
            assert_eq!(text, camps.contains(&(x, y)), "{x},{y}");
            if text {
                assert_eq!((r.maxlevel as i32, r.genmonster.0), (0, 0));
                assert_eq!((r.maxmonsters as i32, r.regendelay as i32), (6, 3));
                for n in [(x + 1, y), (x, y + 1)] {
                    assert!(!camps.contains(&n), "{x},{y} is beside {n:?}");
                }
            }
        }
    }
    assert!(!camps.contains(&(5, 0)) && !camps.contains(&(6, 4)));
    lua::stop();
}

#[test]
fn the_bull_takes_a_step_half_the_ticks_and_never_leaves_the_field() {
    let mut w = world();
    let (_, bull) = with_bull(&mut w);
    let field: BTreeSet<_> = (0..12)
        .flat_map(|x| (0..8).map(move |y| (x, y)))
        .map(|(x, y)| cell(x, y))
        .collect();
    let (mut steps, mut seen) = (0, BTreeSet::new());
    for _ in 0..4000 {
        let from = room_of(&w, bull);
        // the game's own cycle: the hook, then the monsters' own wandering
        w.medium_cycle();
        silvermere_engine::cycles::monsters::run_pending_passes(&mut w);
        let to = room_of(&w, bull);
        assert!(field.contains(&to), "out of the field: {to:?}");
        if from != to {
            steps += 1;
            assert!(
                w.room(from)
                    .unwrap()
                    .exits
                    .iter()
                    .any(|e| e.target == to.room),
                "one room at a time"
            );
        }
        seen.insert(to);
    }
    assert!((1850..=2150).contains(&steps), "{steps} steps in 4000");
    assert!(seen.len() > 80, "all over the field: {}", seen.len());
    lua::stop();
}

#[test]
fn the_bull_stands_while_he_fights() {
    let mut w = world();
    let (id, bull) = with_bull(&mut w);
    tick(&mut w);
    let here = room_of(&w, bull);
    put(&mut w, id, here);
    for _ in 0..60 {
        round(&mut w, &[bull]);
        tick(&mut w);
        tick(&mut w);
        assert_eq!(room_of(&w, bull), here);
    }
    assert!(hp(&w, id) < 20_000, "he fought");
    // left alone, he's off again
    put(&mut w, id, GATE);
    for _ in 0..40 {
        tick(&mut w);
    }
    assert_ne!(room_of(&w, bull), here);
    lua::stop();
}

#[test]
fn a_player_walking_into_a_camp_finds_two_to_four_goblins() {
    let mut w = world();
    let id = player(&mut w, "Ayla", GATE);
    let (mut sizes, mut kinds) = (BTreeMap::new(), BTreeMap::new());
    for i in 0..320 {
        let (x, y) = CAMPS[i % CAMPS.len()];
        put(&mut w, id, cell(x, y));
        let g = goblins(&w, cell(x, y));
        assert_eq!(g.len(), monsters(&w, cell(x, y)).len(), "only goblins");
        *sizes.entry(g.len()).or_insert(0) += 1;
        for m in g {
            *kinds.entry(name_of(&w, m)).or_insert(0) += 1;
        }
        clear(&mut w, cell(x, y));
    }
    assert_eq!(sizes.keys().copied().collect::<Vec<_>>(), [2, 3, 4]);
    assert!(sizes.values().all(|&n| n > 70), "{sizes:?}");
    // 3 : 2 : 1
    let n = |i: usize| kinds[GOBLINS[i]];
    assert!(n(0) > n(1) && n(1) > n(2) && n(2) > 100, "{kinds:?}");
    lua::stop();
}

#[test]
fn a_camp_with_goblins_in_it_isnt_filled_again_and_a_cleared_one_waits() {
    let mut w = world();
    // none of them follows her out
    for m in w.monsters.values_mut() {
        m.followpct = 0;
    }
    let id = player(&mut w, "Ayla", cell(1, 1));
    let first = goblins(&w, cell(1, 1));
    assert!(first.len() >= 2);
    // a friend walks in, and she walks out and back
    player(&mut w, "Bern", cell(1, 1));
    assert!(move_user(&mut w, id, EAST, 0));
    assert!(move_user(&mut w, id, WEST, 0));
    rooms::run_queued(&mut w);
    assert_eq!(goblins(&w, cell(1, 1)), first);
    // killed, they're gone for the room's wait (a kill in minute 0 of the day isn't kept)
    (w.boot_minute, w.minute) = (0, 600);
    for m in first {
        w.active_monsters.peek_mut(m).unwrap().hp = 0;
        assert!(
            silvermere_engine::combat::kill_monster::check_kill_monster_with(
                &mut w,
                m,
                Some(id),
                None
            )
        );
    }
    for (minute, back) in [(600, false), (603, false), (604, true)] {
        w.minute = minute;
        put(&mut w, id, cell(2, 1));
        put(&mut w, id, cell(1, 1));
        assert_eq!(!goblins(&w, cell(1, 1)).is_empty(), back, "minute {minute}");
    }
    lua::stop();
}

#[test]
fn with_the_bull_in_the_camp_a_quarter_of_them_stayed() {
    let mut w = world();
    let (id, bull) = with_bull(&mut w);
    tick(&mut w);
    let (mut found, mut runs) = (0, 0);
    for i in 0..400 {
        let (x, y) = CAMPS[i % CAMPS.len()];
        let camp = cell(x, y);
        // the wait of the camps he scared off, 60 ticks, runs out while he's elsewhere
        if i % CAMPS.len() == 0 {
            for _ in 0..60 {
                tick(&mut w);
            }
        }
        place(&mut w, bull, camp);
        put(&mut w, id, camp);
        let n = goblins(&w, camp).len();
        assert!(n <= 4);
        (found, runs) = (found + n, runs + 1);
        // walking out and in again doesn't ask again
        clear(&mut w, camp);
        put(&mut w, id, GATE);
        put(&mut w, id, camp);
        assert!(goblins(&w, camp).is_empty());
        put(&mut w, id, GATE);
    }
    // 3 on average, a quarter of them: 0.75 a camp
    let each = found as f64 / f64::from(runs);
    assert!((0.6..0.9).contains(&each), "{each} a camp");
    lua::stop();
}

#[test]
fn a_player_who_sees_him_charge_in_sees_the_whole_camp_turn_out() {
    let mut w = world();
    let (id, bull) = with_bull(&mut w);
    tick(&mut w);
    let mut sizes = BTreeSet::new();
    // a goblin was killed here this very minute: his charge brings them out all the same
    (w.boot_minute, w.minute) = (0, 600);
    for i in 0..60 {
        let (x, y) = [(3, 3), (8, 5)][i % 2];
        let camp = cell(x, y);
        put(&mut w, id, camp);
        clear(&mut w, camp);
        w.room_state.get_mut(&camp).unwrap().lastkill = 600;
        lines(&mut w, id);
        // he steps in from beside it, of his own accord
        for _ in 0..1000 {
            if room_of(&w, bull) == camp {
                break;
            }
            place(&mut w, bull, cell(x - 1, y));
            tick(&mut w);
        }
        let g = goblins(&w, camp);
        assert!((2..=4).contains(&g.len()), "{}", g.len());
        sizes.insert(g.len());
        let out = lines(&mut w, id);
        let count = |s: &str| out.iter().filter(|l| l.contains(s)).count();
        assert_eq!(
            count("springs up out of the tall grass!"),
            g.len(),
            "{out:?}"
        );
        assert_eq!(count("Old Bull moves into the room from"), 1, "{out:?}");
        // and he has already picked one
        assert!(g.contains(&target_of(&w, bull).unwrap()));
        clear(&mut w, camp);
        place(&mut w, bull, cell(6, 4));
    }
    assert_eq!(sizes.len(), 3, "{sizes:?}");
    lua::stop();
}

/// The bull, a full camp, and a player among them.
fn melee(w: &mut World) -> (SessionId, ActiveMonsterId, Vec<ActiveMonsterId>) {
    let (id, bull) = with_bull(w);
    tick(w);
    let camp = cell(3, 3);
    put(w, id, camp);
    place(w, bull, camp);
    end_round(w);
    let g = goblins(w, camp);
    assert!(g.len() >= 2);
    (id, bull, g)
}

#[test]
fn he_goes_for_the_goblins_first_and_they_for_him_or_the_player() {
    let mut w = world();
    let (id, bull, g) = melee(&mut w);
    let (mut at_bull, mut at_player) = (0, 0);
    let first = target_of(&w, bull).unwrap();
    for _ in 0..200 {
        // nobody dies: only who swings at whom
        for &m in g.iter().chain([&bull]) {
            let a = w.active_monsters.peek_mut(m).unwrap();
            (a.hp, a.maxhp) = (20_000, 20_000);
            // only the bull strikes: `round` gives him his strength back
            a.energy = 0;
        }
        assert_eq!(target_of(&w, bull), Some(first), "one at a time");
        for &m in &g {
            match target_of(&w, m) {
                Some(t) => {
                    assert_eq!(t, bull, "goblins never fight goblins");
                    at_bull += 1;
                }
                None => at_player += 1,
            }
        }
        round(&mut w, &[bull]);
        assert_eq!(hp(&w, id), 20_000, "the bull leaves her alone");
    }
    let share = f64::from(at_bull) / f64::from(at_bull + at_player);
    assert!((0.4..0.6).contains(&share), "{share}");
    // and the goblins do hurt both
    for _ in 0..100 {
        round(&mut w, &g);
    }
    assert!(hp(&w, id) < 20_000);
    assert!(w.active_monsters.peek(bull).unwrap().hp < 20_000);
    // the goblins gone, it's her turn
    clear(&mut w, cell(3, 3));
    end_round(&mut w);
    let before = hp(&w, id);
    for _ in 0..20 {
        round(&mut w, &[bull]);
    }
    assert!(hp(&w, id) < before);
    lua::stop();
}

#[test]
fn nobody_else_is_drawn_into_the_feud() {
    let mut w = world();
    let (id, bull, g) = melee(&mut w);
    let camp = cell(3, 3);
    // every other kind the pack has, in the camp with them, and a pile of them by themselves
    let others = [
        "giant cane toad",
        "giant poison toad",
        "goblin hexer",
        "Bull",
        "carnivorous giant cicada",
    ];
    let known: Vec<_> = others
        .iter()
        .filter_map(|n| w.monsters.values().find(|m| m.name == *n))
        .map(|m| m.number)
        .collect();
    assert!(known.len() >= 4, "{}", known.len());
    let mut extra = Vec::new();
    for key in [camp, cell(6, 6)] {
        for &kind in &known {
            let n = 500 + extra.len() as u16;
            let m = crate::combat_flow::spawn(&mut w, kind, crate::combat_flow::ARENA, n);
            place(&mut w, m, key);
            extra.push(m);
        }
    }
    player(&mut w, "Bern", cell(6, 6));
    let all: Vec<_> = g
        .iter()
        .copied()
        .chain([bull])
        .chain(extra.clone())
        .collect();
    for _ in 0..200 {
        for &m in &all {
            let a = w.active_monsters.peek_mut(m).unwrap();
            (a.hp, a.maxhp) = (20_000, 20_000);
        }
        round(&mut w, &all);
        for &m in &extra {
            assert_eq!(target_of(&w, m), None, "{}", name_of(&w, m));
            assert_eq!(
                w.active_monsters.peek(m).unwrap().hp,
                20_000,
                "{} was hurt",
                name_of(&w, m)
            );
        }
    }
    assert_eq!(at(&w, id), camp);
    // away from the bull, goblins only fight players
    place(&mut w, bull, cell(6, 4));
    for _ in 0..50 {
        end_round(&mut w);
        assert!(g.iter().all(|&m| target_of(&w, m).is_none()));
    }
    lua::stop();
}

#[test]
fn he_runs_a_camp_down_and_nobody_is_paid() {
    let mut w = world();
    let (id, bull, g) = melee(&mut w);
    let exp = w.session(id).unwrap().player().unwrap().exp;
    let all: Vec<_> = g.iter().copied().chain([bull]).collect();
    let mut rounds = 0;
    while !goblins(&w, cell(3, 3)).is_empty() && rounds < 100 {
        round(&mut w, &all);
        rounds += 1;
    }
    assert!(goblins(&w, cell(3, 3)).is_empty(), "{rounds} rounds");
    let a = w.active_monsters.peek(bull).expect("he's still up");
    eprintln!(
        "{} goblins in {rounds} rounds, bull at {}/{}",
        g.len(),
        a.hp,
        a.maxhp
    );
    assert_eq!(w.session(id).unwrap().player().unwrap().exp, exp);
    lua::stop();
}

#[test]
fn a_restart_finds_him_where_he_was_and_a_new_bull_is_found_too() {
    let mut w = world();
    let (id, bull) = with_bull(&mut w);
    place(&mut w, bull, cell(2, 6));
    lua::stop();
    lua::start(&mut w).expect("the pack starts again");
    for _ in 0..40 {
        tick(&mut w);
    }
    assert_ne!(room_of(&w, bull), cell(2, 6), "he wanders on");
    // killed, and back after the room's wait
    w.active_monsters.peek_mut(bull).unwrap().hp = 0;
    assert!(
        silvermere_engine::combat::kill_monster::check_kill_monster_with(
            &mut w,
            bull,
            Some(id),
            None
        )
    );
    tick(&mut w);
    w.room_state.get_mut(&cell(6, 4)).unwrap().lastkill = Default::default();
    put(&mut w, id, cell(6, 3));
    assert!(move_user(&mut w, id, NORTH, 0));
    let next = monster_in(&w, cell(6, 4), "Old Bull");
    put(&mut w, id, GATE);
    for _ in 0..40 {
        tick(&mut w);
    }
    assert_ne!(room_of(&w, next), cell(6, 4));
    lua::stop();
}
