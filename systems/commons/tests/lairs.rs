//! commons.lairs: each character who walks in brings monsters, once, until the lair's budget is spent.
//!
//! The world is spawns.rs's: the casting world's start room, with its rat, slime and kobold. Their costs are
//! given in most tests, so the sums are plain; the formula has tests of its own.

use std::sync::Arc;

use silvermere_engine::lua::{self, ScriptSetup, rooms};
use silvermere_engine::movement::move_user::set_user_location;
use silvermere_engine::{SessionId, World};
use silvermere_script::mlua::{IntoLuaMulti, Value};
use silvermere_script::{IdLock, Tier};
use silvermere_types::enums::MonsterAttackType;
use silvermere_types::ids::{ActiveMonsterId, MonsterNo, RoomKey};

use crate::casting::{KOBOLD, RAT, ROOM, SLIME, druid, spawn};
use crate::commons::{USER_PACK, sources};

const HERE: RoomKey = RoomKey::new(1, ROOM);

/// The world with `script` in a pack of the test's own, whose pack.toml has `more` at its end.
fn try_world(script: &str, more: &str) -> Result<World, String> {
    let mut w = crate::casting::world();
    let r = w.rooms.get_mut(&HERE).unwrap();
    (r.minlevel, r.maxlevel, r.maxmonsters) = (0, 0, 15);
    let mut src = sources();
    src.push((
        "packs/user/pack.toml".to_string(),
        format!("{USER_PACK}{more}"),
    ));
    src.push((
        "packs/user/user.lua".to_string(),
        format!(
            "lairs = sm.require('packs.commons.commons').lairs
             sm.on('kill', function(n)
               for i, m in ipairs(sm.room.monsters(1, {ROOM})) do if i <= n then m:damage(30000) end end
             end)
             sm.on('run', function(code) return code() end)
             {script}"
        ),
    ));
    w.script_setup = Some(Arc::new(ScriptSetup {
        sources: src,
        memory: 16 * 1024 * 1024,
        budgets: Default::default(),
        lock: IdLock::default(),
    }));
    lua::define_into_world(&mut w)?;
    lua::start(&mut w)?;
    Ok(w)
}

/// A lair with these fields in the start room.
fn lair(fields: &str) -> World {
    try_world(
        &format!("lairs.lair{{ map = 1, room = {ROOM}, {fields} }}"),
        "",
    )
    .expect("the pack loads")
}

/// Rats of 10 to a budget of 60, and nothing by itself. With nothing left to luck: two for each character.
const RATS: &str = "monsters = { { 1, cost = 10 } }, budget = 60, min = 2, most = 2, auto = 0,
    shares = { 34, 67, 100 }, miss = { 0 }, spend = 100";

fn rats(more: &str) -> World {
    assert_eq!(RAT.0, 1);
    lair(&format!("{RATS}{more}"))
}

fn alive(w: &World) -> Vec<ActiveMonsterId> {
    let all = w.room_state[&HERE].monsters.iter();
    all.copied().filter(|m| m.0 != 0).collect()
}

fn kinds(w: &World) -> Vec<MonsterNo> {
    let kind = |n: ActiveMonsterId| w.active_monsters.peek(n).unwrap().knownnum;
    alive(w).into_iter().map(kind).collect()
}

fn count(w: &World, kind: MonsterNo) -> usize {
    kinds(w).iter().filter(|k| **k == kind).count()
}

/// Somewhere else.
fn away(w: &World) -> RoomKey {
    *w.rooms.keys().filter(|k| **k != HERE).min().unwrap()
}

/// A character who stands outside.
fn outside(w: &mut World, name: &str) -> SessionId {
    let id = druid(w, name, 5);
    leave(w, id);
    id
}

fn leave(w: &mut World, id: SessionId) {
    let to = away(w);
    set_user_location(w, id, to, true);
    rooms::run_queued(w);
}

fn walk_in(w: &mut World, id: SessionId) {
    set_user_location(w, id, HERE, true);
    rooms::run_queued(w);
}

/// Somebody walks in, or back in: how many monsters there are then.
fn comes(w: &mut World, name: &str) -> usize {
    let there = w.session_ids().into_iter().find(|&id| {
        let p = w.session(id).and_then(|s| s.player());
        p.is_some_and(|p| p.firstname == name)
    });
    let id = there.unwrap_or_else(|| druid(w, name, 5));
    leave(w, id);
    walk_in(w, id);
    alive(w).len()
}

fn kill(w: &mut World, n: i64) {
    lua::fire(w, "kill", Tier::Action, |_, l| n.into_lua_multi(l));
}

/// What a piece of Lua gives, in a hook.
fn run(w: &mut World, code: &str) -> String {
    let out = lua::fire(w, "run", Tier::Action, |_, l| {
        l.load(code).into_function()?.into_lua_multi(l)
    });
    match out.first() {
        Some(v @ (Value::String(_) | Value::Integer(_) | Value::Number(_))) => {
            v.to_string().unwrap()
        }
        v => format!("{v:?}"),
    }
}

#[test]
fn each_character_brings_their_own_until_the_budget_is_spent() {
    let mut w = rats("");
    rooms::tick(&mut w);
    assert!(alive(&w).is_empty(), "nobody has come");
    assert_eq!(comes(&mut w, "Ann"), 2);
    assert_eq!(comes(&mut w, "Bob"), 4);
    assert_eq!(comes(&mut w, "Cat"), 6);
    assert_eq!(comes(&mut w, "Dan"), 6, "60 is six rats");
    lua::stop();
}

#[test]
fn nobody_brings_monsters_twice_before_the_cooldown_is_over() {
    let mut w = rats(", window = false, cooldown = 5");
    let ann = outside(&mut w, "Ann");
    walk_in(&mut w, ann);
    assert_eq!(alive(&w).len(), 2);
    kill(&mut w, 9);
    for _ in 0..3 {
        leave(&mut w, ann);
        w.wall += 60;
        walk_in(&mut w, ann);
        assert!(alive(&w).is_empty(), "she has had hers");
    }
    // somebody else hasn't
    assert_eq!(comes(&mut w, "Bob"), 2);
    kill(&mut w, 9);
    leave(&mut w, ann);
    w.wall += 119;
    walk_in(&mut w, ann);
    assert!(alive(&w).is_empty(), "a second short of five minutes");
    leave(&mut w, ann);
    w.wall += 1;
    walk_in(&mut w, ann);
    assert_eq!(alive(&w).len(), 2, "it all starts again");
    lua::stop();
}

#[test]
fn a_character_is_known_by_name_when_they_come_back_to_the_game() {
    let mut w = rats(", window = false");
    let ann = outside(&mut w, "Ann");
    walk_in(&mut w, ann);
    kill(&mut w, 9);
    leave(&mut w, ann);
    assert_eq!(comes(&mut w, "Ann"), 0);
    assert_eq!(comes(&mut w, "Bob"), 2);
    lua::stop();
}

#[test]
fn the_window_shuts_what_is_left_of_the_budget() {
    for (window, late, wanted) in [
        ("", 8, 4),
        ("", 9, 2),
        (", window = 30", 29, 4),
        (", window = 30", 30, 2),
        (", window = 0", 0, 2),
        (", window = false", 299, 4),
    ] {
        let mut w = rats(window);
        assert_eq!(comes(&mut w, "Ann"), 2);
        w.wall += late;
        assert_eq!(comes(&mut w, "Bob"), wanted, "{window} after {late}");
        // the window is only over for this time round
        kill(&mut w, 9);
        w.wall += 300;
        assert_eq!(comes(&mut w, "Cat"), 2);
        lua::stop();
    }
}

#[test]
fn the_window_starts_with_the_first_and_not_the_last() {
    let mut w = rats("");
    comes(&mut w, "Ann");
    w.wall += 6;
    assert_eq!(comes(&mut w, "Bob"), 4);
    w.wall += 6;
    assert_eq!(comes(&mut w, "Cat"), 4);
    lua::stop();
}

#[test]
fn survivors_are_paid_for_from_the_new_budget() {
    let mut w = rats("");
    for (name, n) in [("Ann", 2), ("Bob", 4), ("Cat", 6)] {
        assert_eq!(comes(&mut w, name), n);
    }
    // all six lived: there's nothing left to bring any with
    w.wall += 300;
    assert_eq!(comes(&mut w, "Dan"), 6);
    kill(&mut w, 1);
    assert_eq!(comes(&mut w, "Eve"), 6, "one was killed, and one comes");
    // what isn't its own costs it nothing
    kill(&mut w, 9);
    spawn(&mut w, SLIME, 900);
    w.wall += 300;
    assert_eq!(comes(&mut w, "Fay"), 3);
    lua::stop();
}

#[test]
fn a_harder_monster_takes_more_of_the_budget() {
    let mut w = lair(&format!(
        "monsters = {{ {{ {RAT}, cost = 10 }}, {{ {KOBOLD}, cost = 25 }} }}, budget = 60, min = 3, most = 3,
         auto = 0, window = false, shares = {{ 100 }}, miss = {{ 0 }}, spend = 100",
        RAT = RAT.0,
        KOBOLD = KOBOLD.0
    ));
    let mut mixes = std::collections::BTreeSet::new();
    for _ in 0..60 {
        for name in ["Ann", "Bob", "Cat", "Dan"] {
            comes(&mut w, name);
        }
        let (r, k) = (count(&w, RAT), count(&w, KOBOLD));
        let spent = 10 * r + 25 * k;
        // it stops when what's left doesn't pay for the cheapest
        assert!((51..=60).contains(&spent), "{r} rats and {k} kobolds");
        mixes.insert((r, k));
        kill(&mut w, 15);
        w.wall += 300;
    }
    assert_eq!(mixes, [(1, 2), (3, 1), (6, 0)].into());
    lua::stop();
}

#[test]
fn a_boss_that_takes_the_whole_budget_comes_alone() {
    let mut w = lair("monsters = { { 1, cost = 60 } }, budget = 60, min = 1, most = 3");
    for name in ["Ann", "Bob", "Cat"] {
        assert_eq!(comes(&mut w, name), 1);
    }
    lua::stop();
}

#[test]
fn the_first_brings_from_min_to_most() {
    let mut w =
        lair("monsters = { { 1, cost = 1 } }, budget = 99, min = 1, most = 3, auto = 0, spend = 0");
    let mut seen = [0; 4];
    for _ in 0..300 {
        seen[comes(&mut w, "Ann")] += 1;
        kill(&mut w, 15);
        w.wall += 300;
    }
    assert_eq!(seen[0], 0);
    assert!(seen[1..].iter().all(|n| (70..=130).contains(n)), "{seen:?}");
    lua::stop();
}

#[test]
fn weight_most_and_always_shape_the_company() {
    let mut w = lair(&format!(
        "monsters = {{ {{ {RAT}, cost = 1, weight = 1 }}, {{ {KOBOLD}, cost = 1, weight = 9, most = 2 }} }},
         always = {{ {SLIME} }}, budget = 1000, min = 5, most = 5, auto = 0,
         limit = 10, miss = {{ 0 }}, spend = 100",
        RAT = RAT.0,
        KOBOLD = KOBOLD.0,
        SLIME = SLIME.0
    ));
    let mut two = 0;
    for _ in 0..20 {
        assert_eq!(comes(&mut w, "Ann"), 5);
        assert_eq!(
            kinds(&w)[0],
            SLIME,
            "it comes first, and is one of the five"
        );
        assert_eq!(comes(&mut w, "Bob"), 10);
        assert_eq!(count(&w, SLIME), 1);
        assert!(count(&w, KOBOLD) <= 2);
        two += usize::from(count(&w, KOBOLD) == 2);
        kill(&mut w, 15);
        w.wall += 300;
    }
    assert!(two >= 18, "nine times as often: {two}");
    lua::stop();
}

#[test]
fn never_more_than_its_limit_nor_fifteen() {
    for (limit, wanted) in [("", 15), (", limit = 4", 4)] {
        let mut w = lair(&format!(
            "monsters = {{ {{ 1, cost = 1 }} }}, budget = 999, min = 4, most = 4, miss = {{ 0 }}, spend = 100{limit}"
        ));
        let mut last = 0;
        for i in 0..6 {
            last = comes(&mut w, &format!("P{i}"));
        }
        assert_eq!(last, wanted);
        lua::stop();
    }
}

#[test]
fn it_may_fill_around_those_who_stay_once_each_cooldown() {
    // 35 in a hundred when it isn't said
    for (auto, low, high) in [
        ("", 105, 175),
        (", auto = 100", 400, 400),
        (", auto = 0", 0, 0),
    ] {
        let mut w = lair(&format!(
            "monsters = {{ {{ 1, cost = 10 }} }}, budget = 60, min = 2, most = 2,
             shares = {{ 34, 67 }}, miss = {{ 0 }}, spend = 100{auto}"
        ));
        assert_eq!(comes(&mut w, "Ann"), 2);
        assert_eq!(comes(&mut w, "Bob"), 4);
        kill(&mut w, 15);
        let mut filled = 0;
        for _ in 0..400 {
            w.wall += 299;
            rooms::tick(&mut w);
            assert!(alive(&w).is_empty(), "not before the cooldown is over");
            w.wall += 1;
            rooms::tick(&mut w);
            let n = alive(&w).len();
            assert!(n == 0 || n == 4, "both of them bring theirs: {n}");
            // one try a cooldown, not one a round
            for _ in 0..5 {
                rooms::tick(&mut w);
            }
            assert_eq!(alive(&w).len(), n);
            filled += usize::from(n > 0);
            kill(&mut w, 15);
        }
        assert!((low..=high).contains(&filled), "{auto}: {filled}");
        lua::stop();
    }
}

#[test]
fn somebody_who_walks_in_after_a_try_that_failed_brings_theirs() {
    let mut w = lair("monsters = { { 1, cost = 10 } }, budget = 60, min = 2, most = 2, auto = 1");
    let ann = outside(&mut w, "Ann");
    walk_in(&mut w, ann);
    kill(&mut w, 9);
    w.wall += 300;
    rooms::tick(&mut w);
    if alive(&w).is_empty() {
        leave(&mut w, ann);
        walk_in(&mut w, ann);
        assert_eq!(alive(&w).len(), 2);
    }
    lua::stop();
}

#[test]
fn it_brings_nothing_while_its_condition_says_no() {
    let mut w = rats(", when = function() return OPEN end");
    assert_eq!(comes(&mut w, "Ann"), 0);
    lua::host().unwrap().eval("OPEN = true").unwrap();
    // she brought none, so hers are still to come
    assert_eq!(comes(&mut w, "Ann"), 2);
    lua::stop();
}

#[test]
fn a_kind_that_isnt_back_yet_costs_nothing_and_starts_nothing() {
    let mut w = rats("");
    w.monsters.get_mut(&RAT).unwrap().maxalive = 1;
    w.monsters.get_mut(&RAT).unwrap().curalive = 1;
    assert_eq!(comes(&mut w, "Ann"), 0);
    w.monsters.get_mut(&RAT).unwrap().maxalive = 0;
    let ann = outside(&mut w, "Bob");
    walk_in(&mut w, ann);
    assert_eq!(alive(&w).len(), 2, "no cooldown had begun");
    lua::stop();
}

#[test]
fn what_it_left_before_a_restart_is_still_its_own() {
    let mut w = rats("");
    for name in ["Ann", "Bob", "Cat"] {
        comes(&mut w, name);
    }
    lua::start(&mut w).unwrap();
    assert_eq!(comes(&mut w, "Dan"), 6);
    lua::stop();
}

#[test]
fn a_level_makes_no_difference() {
    for level in [1, 60] {
        let mut w = rats("");
        let id = druid(&mut w, "Ann", level);
        leave(&mut w, id);
        walk_in(&mut w, id);
        assert_eq!(alive(&w).len(), 2);
        lua::stop();
    }
}

// ---------------------------------------------------------------- a party's shares

/// What each of six characters leaves alive, in a lair with these fields, over and over: a row a time round.
fn parties(fields: &str, times: usize) -> (World, Vec<Vec<usize>>) {
    let mut w = lair(&format!("auto = 0, {fields}"));
    let mut rows = Vec::new();
    for _ in 0..times {
        let names = ["Ann", "Bob", "Cat", "Dan", "Eve", "Fay"];
        rows.push(names.map(|n| comes(&mut w, n)).to_vec());
        kill(&mut w, 15);
        w.wall += 300;
    }
    (w, rows)
}

/// The mean of `f` over rows.
fn mean(rows: &[Vec<usize>], f: impl Fn(&[usize]) -> f64) -> f64 {
    rows.iter().map(|r| f(r)).sum::<f64>() / rows.len() as f64
}

#[test]
fn a_party_finds_more_with_nothing_said_but_the_monsters() {
    // the budget is worked out: 2.4 rats on average are 33 percent of 73
    let (mut w, rows) = parties("monsters = { { 1, cost = 10 } }", 1500);
    let budget: f64 = run(&mut w, &format!("return lairs.look(1, {ROOM}).budget"))
        .parse()
        .unwrap();
    lua::stop();
    assert_eq!(budget, 73.0);
    let share = |i: usize| mean(&rows, |r| r[i] as f64 * 10.0 / budget * 100.0);
    let none = |i: usize| mean(&rows, |r| f64::from(r[i] == r[i - 1])) * 100.0;
    println!("shares {:?}", [0, 1, 2, 3, 4, 5].map(|i| share(i).round()));
    println!("none {:?}", [1, 2, 3, 4, 5].map(|i| none(i).round()));
    assert!((30.0..=35.0).contains(&share(0)), "the first: {}", share(0));
    assert!(rows.iter().all(|r| (1..=3).contains(&r[0])));
    // the second and the fourth sometimes bring none, the third and the fifth never
    assert!((20.0..=30.0).contains(&none(1)) && (20.0..=30.0).contains(&none(3)));
    assert_eq!((none(2), none(4)), (0.0, 0.0));
    // nobody but those who are sure of one goes over their share
    assert!(
        rows.iter().all(|r| r[2] <= 5 && r[4] <= 7),
        "67 and 100 percent"
    );
    // some of the budget is left at times, and at times none that would pay for another
    let all = mean(&rows, |r| f64::from(r[4] == 7));
    assert!((0.4..0.9).contains(&all), "{all}");
}

#[test]
fn how_often_a_character_brings_none_can_be_set() {
    let fields =
        "monsters = { { 1, cost = 10 } }, budget = 1000, spend = 0, min = 1, most = 1, limit = 15";
    for (miss, low, high) in [
        ("{ 0, 35, 0 }", 0.28, 0.42),
        ("{ 0, 100, 0 }", 1.0, 1.0),
        ("{ 0 }", 0.0, 0.0),
    ] {
        let (_, rows) = parties(&format!("{fields}, miss = {miss}"), 500);
        lua::stop();
        let none = mean(&rows, |r| f64::from(r[1] == r[0]));
        assert!((low..=high).contains(&none), "{miss}: {none}");
        assert!(
            rows.iter().all(|r| r[5] == r[2] + 3),
            "the rest bring one each"
        );
    }
}

#[test]
fn a_monster_that_costs_too_much_gives_way_to_the_next_cheaper() {
    // the kobold nearly always comes up; what's left after one pays for a slime, and then a rat
    let mut w = lair(&format!(
        "monsters = {{ {{ {RAT}, cost = 10 }}, {{ {KOBOLD}, cost = 60, weight = 1000000 }}, {{ {SLIME}, cost = 30 }} }},
         budget = 100, min = 1, most = 1, auto = 0, miss = {{ 0 }}, spend = 0",
        RAT = RAT.0,
        KOBOLD = KOBOLD.0,
        SLIME = SLIME.0
    ));
    for (name, wanted) in [("Ann", KOBOLD), ("Bob", SLIME), ("Cat", RAT)] {
        comes(&mut w, name);
        assert_eq!(kinds(&w).last(), Some(&wanted), "{name}");
    }
    assert_eq!(comes(&mut w, "Dan"), 3, "nothing left");
    lua::stop();
}

#[test]
fn a_budget_thats_left_out_counts_a_boss_and_its_company() {
    let mut w = lair(
        "monsters = { { 1, cost = 10 } }, always = { 1 }, min = 2, most = 2, shares = { 40, 100 }",
    );
    let budget = run(&mut w, &format!("return lairs.look(1, {ROOM}).budget"));
    assert_eq!(budget, "50", "two of 10 are 40 percent");
    lua::stop();
}

// ---------------------------------------------------------------- what's left out

#[test]
fn a_pack_sets_its_own_usual_numbers() {
    let set = "\n[settings.lair]\nmin = 3\nmost = 3\nbudget = 40\ncooldown = 1\nauto = 0\nmiss = [0]\nspend = 0\n";
    let try_it = |fields: &str| {
        try_world(
            &format!("lairs.lair{{ map = 1, room = {ROOM}, monsters = {{ {{ 1, cost = 10 }} }}{fields} }}"),
            set,
        )
        .unwrap()
    };
    let mut w = try_it("");
    assert_eq!(comes(&mut w, "Ann"), 3);
    assert_eq!(comes(&mut w, "Bob"), 4);
    kill(&mut w, 9);
    w.wall += 60;
    assert_eq!(comes(&mut w, "Cat"), 3);
    lua::stop();
    // and a lair its own in place of those
    let mut w = try_it(", min = 1, most = 1");
    assert_eq!(comes(&mut w, "Ann"), 1);
    lua::stop();
}

#[test]
fn a_wrong_lair_stops_the_load() {
    for (fields, why) in [
        ("budget = 9", "give monsters or band"),
        ("monsters = { 1 }, shares = { 50, 40 }", "never go down"),
        ("monsters = { 1 }, shares = {}", "shares is"),
        ("monsters = { 1 }, shares = { 101 }", "shares is"),
        ("monsters = { 1 }, miss = { 10 }", "miss starts with 0"),
        ("monsters = { 1 }, miss = 25", "miss is"),
        ("monsters = { 1 }, spend = 101", "spend is"),
        ("monsters = {}, budget = 9", "monsters is a list"),
        ("monsters = { 1 }, budget = 0", "budget is"),
        (
            "monsters = { 1 }, budget = 9, max = 3",
            "max is not a field",
        ),
        (
            "monsters = { { 1, wieght = 3 } }, budget = 9",
            "no field wieght",
        ),
        ("monsters = { { 1, cost = 0 } }, budget = 9", "cost is"),
        ("monsters = { 1 }, budget = 9, min = 0", "min is"),
        ("monsters = { 1 }, budget = 9, min = 3, most = 2", "most is"),
        ("monsters = { 1 }, budget = 9, limit = 16", "limit is"),
        ("monsters = { 1 }, budget = 9, cooldown = 0", "cooldown is"),
        ("monsters = { 1 }, budget = 9, window = true", "window is"),
        ("monsters = { 1 }, budget = 9, auto = 101", "auto is"),
        ("monsters = { 1 }, budget = 9, when = 1", "when is"),
        (
            "monsters = { 1 }, budget = 9, formula = { hp = 1 }",
            "no `hp`",
        ),
        (
            "monsters = { 1 }, budget = 9, formula = { power = 0 }",
            "formula.power",
        ),
        (
            "band = { group = 18, minlevel = 5, maxlevel = 4 }, budget = 9",
            "band is",
        ),
    ] {
        let script = format!("lairs.lair{{ map = 1, room = {ROOM}, {fields} }}");
        let Err(e) = try_world(&script, "") else {
            panic!("{fields} should be refused")
        };
        assert!(e.contains(why) && e.contains("user.lua"), "{fields}: {e}");
    }
    let twice = format!("for _ = 1, 2 do lairs.lair{{ map = 1, room = {ROOM}, {RATS} }} end");
    let e = try_world(&twice, "").err().unwrap();
    assert!(e.contains("is there already"), "{e}");
    lua::stop();
}

#[test]
fn a_budget_that_cant_pay_for_the_fewest_keeps_it_empty_and_says_so() {
    for (fields, why) in [
        (
            "monsters = { { 1, cost = 10 }, { 2, cost = 7 } }, budget = 13, min = 2",
            "13, and the fewest it may bring cost 14",
        ),
        (
            "monsters = { { 1, cost = 1, most = 1 } }, budget = 9, min = 2",
            "come to fewer",
        ),
        (
            "monsters = { { 1, cost = 1 } }, always = { 9999 }, budget = 9",
            "no monster 9999",
        ),
        (
            "band = { group = 18, minlevel = 1, maxlevel = 2 }, budget = 9",
            "no monster is in its band",
        ),
    ] {
        let mut w = lair(fields);
        let second = MonsterNo(2);
        let mut k = w.monsters[&RAT].clone();
        k.number = second;
        w.monsters.insert(second, k);
        assert_eq!(comes(&mut w, "Ann"), 0, "{fields}");
        let said = run(&mut w, "return table.concat(lairs.problems(), '|')");
        assert!(
            said.contains(why) && said.contains(&format!("room 1/{ROOM}")),
            "{said}"
        );
        lua::stop();
    }
}

// ---------------------------------------------------------------- the cost

/// The rat with these numbers and one attack.
fn made(w: &mut World, hp: i16, (ac, dr): (i16, i16), (min, max): (i16, i16), energy: i16) {
    let k = w.monsters.get_mut(&RAT).unwrap();
    (k.maxhp, k.ac, k.dr, k.energy) = (hp, ac, dr, 1000);
    k.attacks[0].kind = MonsterAttackType::Normal;
    (k.attacks[0].pct, k.attacks[0].accuracy) = (100, 60);
    (k.attacks[0].min, k.attacks[0].max, k.attacks[0].energy) = (min, max, energy);
}

fn cost(w: &mut World, formula: &str) -> f64 {
    run(w, &format!("return lairs.cost(1, {formula})"))
        .parse()
        .unwrap()
}

#[test]
fn a_cost_follows_hit_points_armour_and_damage_for_energy() {
    // on a scale fine enough to compare
    const F: &str = "{ scale = 1000, dr = 0 }";
    let mut w = rats("");
    made(&mut w, 100, (20, 0), (10, 20), 1000);
    let plain = cost(&mut w, F);
    let near = |a: f64, b: f64| (a / b - 1.0).abs() < 0.001;

    made(&mut w, 200, (20, 0), (20, 40), 1000);
    assert!(
        near(cost(&mut w, F), plain * 2.0),
        "twice as tough, twice as hard"
    );
    made(&mut w, 200, (20, 0), (10, 20), 1000);
    assert!(near(cost(&mut w, F), plain * 2f64.sqrt()), "hit points");
    made(&mut w, 100, (20, 0), (10, 20), 500);
    assert!(
        near(cost(&mut w, F), plain * 2f64.sqrt()),
        "two blows a round"
    );
    made(&mut w, 100, (50, 0), (10, 20), 1000);
    assert!(cost(&mut w, F) > plain * 1.1, "AC");
    made(&mut w, 100, (20, 10), (10, 20), 1000);
    assert!(cost(&mut w, F) > plain * 1.1, "DR");
    lua::stop();
}

#[test]
fn a_caster_costs_for_its_spells() {
    let mut w = rats("");
    made(&mut w, 100, (20, 0), (1, 2), 1000);
    let plain = cost(&mut w, "{}");
    let spell = crate::casting::VINE;
    w.monsters.get_mut(&RAT).unwrap().spells[0] = silvermere_types::records::MonsterSpell {
        spell,
        pct: 100,
        level: 20,
    };
    assert!(cost(&mut w, "{}") > plain);
    lua::stop();
}

#[test]
fn a_pack_says_what_a_record_doesnt() {
    const F: &str = "{ scale = 1000, dr = 0 }";
    let with = |lua: &str| {
        let mut w = try_world(lua, "").unwrap();
        made(&mut w, 100, (20, 0), (10, 20), 1000);
        for kind in [KOBOLD, SLIME] {
            let mut k = w.monsters[&RAT].clone();
            k.number = kind;
            w.monsters.insert(kind, k);
        }
        let c = cost(&mut w, F);
        lua::stop();
        c
    };
    let near = |a: f64, b: f64| (a / b - 1.0).abs() < 0.001;
    let plain = with("");
    assert!(near(
        with("lairs.worth(1, { hp = 100 })"),
        plain * 2f64.sqrt()
    ));
    assert!(with("lairs.worth(1, { harm = 10 })") > plain * 1.1);
    assert!(near(with("lairs.worth(1, { cost = 50 })"), 50.0));
    // two that it calls, each like itself
    let calls = format!(
        "lairs.worth(1, {{ summons = {{ {{ {}, 2 }} }} }})",
        KOBOLD.0
    );
    assert!(near(with(&calls), plain * 3.0));
    // and those call too; one that calls its caller doesn't go on for ever
    let chain = format!(
        "{calls} lairs.worth({}, {{ summons = {{ {{ {}, 1 }}, {{ 1, 4 }} }} }})",
        KOBOLD.0, SLIME.0
    );
    assert!(near(with(&chain), plain * 5.0));
    for (bad, why) in [
        ("lairs.worth(1, { harms = 1 })", "no field harms"),
        ("lairs.worth(1, { harm = 'x' })", "harm is a number"),
        ("lairs.worth(1, { summons = { 5 } })", "summons[1]"),
        ("for _ = 1, 2 do lairs.worth(1, {}) end", "has one already"),
        ("lairs.spell(1, 5)", "a spell number and a function"),
        (
            "for _ = 1, 2 do lairs.spell(1, print) end",
            "has one already",
        ),
    ] {
        let e = try_world(bad, "").err().unwrap();
        assert!(e.contains(why), "{e}");
    }
}

#[test]
fn a_spell_does_what_its_pack_says_at_its_level() {
    let spell = crate::casting::VINE;
    let with = |lua: &str, level: i16, pct: i16| {
        let set = format!(
            "local VINE = {} {lua} lairs.lair{{ map = 1, room = {ROOM}, monsters = {{ 1 }} }}",
            spell.0
        );
        let mut w = try_world(&set, "").unwrap();
        made(&mut w, 100, (20, 0), (0, 0), 1000);
        w.spells.get_mut(&spell).unwrap().abilities =
            [(silvermere_types::enums::Ability::None, 0); 10];
        w.monsters.get_mut(&RAT).unwrap().spells[0] = silvermere_types::records::MonsterSpell {
            spell,
            pct: pct as _,
            level: level as _,
        };
        let harm = run(&mut w, "return select(3, lairs.cost(1))")
            .parse::<f64>()
            .unwrap();
        let untold = run(&mut w, "return table.concat(lairs.untold(), '|')");
        lua::stop();
        (harm, untold)
    };
    // its record says nothing, and that's told
    let (harm, untold) = with("", 10, 100);
    assert!(
        harm == 1.0 && untold.contains("does no harm"),
        "{harm} {untold}"
    );
    // a range by level
    const BOLT: &str = "lairs.spell(VINE, function(level) return level, 3 * level end)";
    assert_eq!(with(BOLT, 10, 100), (20.0, String::new()));
    assert_eq!(with(BOLT, 20, 50).0, 20.0);
    // one that lasts does its own a round, however often it's cast, and less when that's seldom
    const VENOM: &str = "lairs.spell(VINE, function() return 40, 40, 5 end)";
    assert_eq!(with(VENOM, 10, 100).0, 8.0);
    assert_eq!(with(VENOM, 10, 10).0, 4.0);
    // and one that does none is told so
    assert_eq!(
        with("lairs.spell(VINE, function() return 0 end)", 10, 100),
        (1.0, String::new())
    );
}

#[test]
fn the_formula_is_the_packs_to_set() {
    let fields = "monsters = { 1 }, budget = 9999, auto = 0";
    let look = format!("return lairs.look(1, {ROOM}).costs[1]");
    let mut w = lair(fields);
    let plain: i64 = run(&mut w, &look).parse().unwrap();
    lua::stop();
    let mut w = lair(&format!("{fields}, formula = {{ scale = 100 }}"));
    let own: i64 = run(&mut w, &look).parse().unwrap();
    lua::stop();
    let script = format!("lairs.lair{{ map = 1, room = {ROOM}, {fields} }}");
    let mut w = try_world(&script, "\n[settings.lair.formula]\nscale = 100.0\n").unwrap();
    let set: i64 = run(&mut w, &look).parse().unwrap();
    lua::stop();
    assert!((own - plain * 10).abs() <= 5, "{plain} {own}");
    assert_eq!(own, set);
}

// ---------------------------------------------------------------- the ways to make one

#[test]
fn a_band_is_what_the_game_would_draw_from() {
    let mut w = lair(
        "band = { group = 18, minlevel = 30, maxlevel = 31 }, budget = 99999, min = 15, most = 15",
    );
    for (n, genindex) in [(700, 30), (701, 31), (702, 32)] {
        let mut k = w.monsters[&RAT].clone();
        (k.number, k.genindex) = (MonsterNo(n), genindex);
        k.montype = silvermere_types::enums::MonsterType::Group13;
        w.monsters.insert(k.number, k);
    }
    silvermere_engine::monsters::quickref::rebuild(&mut w);
    for name in ["Ann", "Bob", "Cat"] {
        comes(&mut w, name);
    }
    let got: std::collections::BTreeSet<_> = kinds(&w).iter().map(|k| k.0).collect();
    assert_eq!(got, [700, 701].into());
    lua::stop();
}

#[test]
fn a_graphs_room_is_one() {
    let script = format!(
        "local rooms = sm.require('packs.commons.commons').rooms
         local g = rooms.graph()
         rooms.existing(g, 'here', {{ map = 1, room = {ROOM} }}, {{ name = 'Rat Hole',
           spawn = rooms.lair{{ type = 'budget', group = 'Wanderer', {RATS}, limit = 5 }} }})
         rooms.define(g, {{ pack = 'user', map = 1 }})"
    );
    let mut w = try_world(&script, "").unwrap();
    let r = &w.rooms[&HERE];
    assert_eq!((r.maxmonsters, r.maxlevel, r.mongroup), (5, 0, 1));
    assert_eq!(comes(&mut w, "Ann"), 2);
    assert_eq!(comes(&mut w, "Bob"), 4);
    let told = crate::support::declared_lairs(&w);
    lua::stop();
    assert_eq!((told[0].monsters.clone(), told[0].max), (vec![1], 5));
    for (more, why) in [
        ("room = 5", "the room is the one"),
        ("max = 3", "max is not"),
    ] {
        let bad = format!(
            "sm.require('packs.commons.commons').rooms.lair{{ type = 'budget', {RATS}, {more} }}"
        );
        let e = try_world(&bad, "").err().unwrap();
        assert!(e.contains(why), "{e}");
    }
}

#[test]
fn an_areas_json_makes_one() {
    let area = format!(
        r#"{{ "id": "hole", "lairs": {{ "rats": {{ "monsters": [{{ "monster": 1, "cost": 10 }}],
                "budget": 60, "min": 2, "most": 2, "window": false, "auto": 0,
                "shares": [34, 67], "miss": [0], "spend": 100,
                "formula": {{ "scale": 2.5 }} }} }},
             "rooms": [{{ "id": "here", "stock": "1/{ROOM}", "lair": "rats" }}] }}"#
    );
    let mut w = crate::casting::world();
    let mut src = sources();
    src.push(("packs/user/pack.toml".to_string(), USER_PACK.to_string()));
    src.push(("packs/user/areas/hole.json".to_string(), area));
    w.script_setup = Some(Arc::new(ScriptSetup {
        sources: src,
        ..ScriptSetup::default()
    }));
    lua::define_into_world(&mut w).unwrap();
    lua::start(&mut w).unwrap();
    assert_eq!(comes(&mut w, "Ann"), 2);
    w.wall += 60;
    assert_eq!(comes(&mut w, "Bob"), 4, "the window stays open");
    lua::stop();
}

// ---------------------------------------------------------------- the zones' monsters

/// What every hunted monster of the zones costs, for design/lairs/costs.md. Not a check, and slow, so it's
/// only run when it's asked for: `LAIR_COSTS=1 cargo test --test packs zones_monsters_cost`.
#[test]
fn zones_monsters_cost() {
    use silvermere_script::Kind;
    use std::fmt::Write as _;
    if std::env::var_os("LAIR_COSTS").is_none() {
        return;
    }
    const ZONES: [&str; 7] = [
        "old_trade_road",
        "sallow_mere",
        "west_wood",
        "red_valley",
        "royal_city",
        "high_fells",
        "winter_march",
    ];
    // a zone to a thread: each has scripts of its own
    let zone = |zone: &'static str| {
        let mut z = crate::realm_zones::Zones::load_with(
            &[zone],
            &[
                ("packs/user/pack.toml", USER_PACK),
                (
                    "packs/user/user.lua",
                    "sm.on('costs', function(code) return code() end)",
                ),
            ],
        );
        let mut rows = Vec::new();
        for (name, n) in z.names(Kind::Monster, zone) {
            let code = format!(
                "local l = sm.require('packs.commons.commons').lairs
                 local c, rounds, harm = l.cost({n})
                 return ('%d %.1f %.1f'):format(c, rounds, harm)"
            );
            let out = lua::fire(&mut z.w, "costs", Tier::Action, |_, l| {
                l.load(&code).into_function()?.into_lua_multi(l)
            });
            let said = out[0].to_string().unwrap();
            let v: Vec<f64> = said.split(' ').map(|x| x.parse().unwrap()).collect();
            let k = &z.w.monsters[&MonsterNo(n as i32)];
            if !k.attacks.iter().any(|a| a.pct > 0) {
                continue;
            }
            rows.push((
                v[0] as i64,
                name,
                k.maxhp,
                k.ac,
                k.dr,
                v[1],
                v[2],
                k.exp as i64 * i64::from(k.level),
            ));
        }
        lua::stop();
        rows.sort_by(|a, b| (a.0, &a.1).cmp(&(b.0, &b.1)));
        let mut out = format!(
            "\n## {zone}\n\n| Monster | Cost | HP | AC/DR | Rounds it lasts | Damage a round | Experience |\n|---|---|---|---|---|---|---|\n"
        );
        for (cost, name, hp, ac, dr, rounds, harm, exp) in rows {
            writeln!(
                out,
                "| `{name}` | {cost} | {hp} | {ac}/{dr} | {rounds} | {harm} | {exp} |"
            )
            .unwrap();
        }
        out
    };
    let all: Vec<String> = std::thread::scope(|s| {
        let hands = ZONES.map(|z| s.spawn(move || zone(z)));
        hands.into_iter().map(|h| h.join().unwrap()).collect()
    });
    let head = "# What the zones' monsters cost\n\nWorked out by `commons.lairs.cost` with its usual formula. Written by\n`LAIR_COSTS=1 cargo test --test packs zones_monsters_cost`: don't edit it here. Those with no attack are left out.\n";
    let to = concat!(env!("CARGO_MANIFEST_DIR"), "/design/lairs/costs.md");
    std::fs::create_dir_all(std::path::Path::new(to).parent().unwrap()).unwrap();
    std::fs::write(to, format!("{head}{}", all.concat())).unwrap();
}

// ---------------------------------------------------------------- played

/// Ann leads Bob and Cat in by typed commands: each sees the monsters there are as they come in.
#[test]
fn a_party_walks_in() {
    let rooms_lua = "
        local rooms = sm.require('packs.commons.commons').rooms
        sm.define.monster{ id = 'imp', name = 'imp', level = 1, maxhp = 40, exp = 5, energy = 1000,
          attacks = { { name = 'claw', verb = 'claws', miss_verb = 'claws at', pct = 100, accuracy = 30, min = 1, max = 3, energy = 500 } } }
        local g, map = rooms.graph(), sm.id.map('hills')
        rooms.room(g, { id = 'yard', name = 'A Yard', desc = 'A yard.', maxlevel = 0 })
        rooms.side_room(g, 'yard', rooms.N, { id = 'hole', name = 'An Imp Hole', desc = 'A hole.',
          spawn = rooms.lair{ type = 'budget', monsters = { { sm.id.monster('imp'), cost = 20 } }, budget = 100,
            min = 2, most = 2, auto = 100, shares = { 40, 80, 100 }, miss = { 0 }, spend = 100 } })
        rooms.define(g, { pack = 'user', map = map })";
    let mut z = crate::realm_zones::Zones::load_with(
        &["commons"],
        &[
            ("packs/user/pack.toml", USER_PACK),
            ("packs/user/user.lua", rooms_lua),
        ],
    );
    let hole = z.room("user:hole");
    let here = |z: &crate::realm_zones::Zones| {
        let all = z.w.room_state[&hole].monsters.iter();
        all.filter(|m| m.0 != 0).count()
    };
    let ann = z.enter("Ann", "user:yard", 10);
    let bob = z.enter("Bob", "user:yard", 60);
    let cat = z.enter("Cat", "user:yard", 1);
    for (who, name) in [(bob, "bob"), (cat, "cat")] {
        z.say(ann, &format!("invite {name}"));
        z.say(who, "join ann");
    }
    // where she'd be on her own trail, had she come into the game by its door: they follow that
    let p = crate::casting::plr(&mut z.w, ann);
    (p.trailmaps[0], p.trailrooms[0]) = (p.map, p.room);
    let looked = z.say(ann, "look north");
    assert!(looked.contains("An Imp Hole"), "{looked}");
    assert_eq!(here(&z), 0, "looking in doesn't fill it");
    // a step is typed, and made in the fast updates that follow; the others go after her in theirs
    z.say(ann, "north");
    let mut seen = String::new();
    let mut counts = vec![here(&z)];
    for _ in 0..40 {
        for id in [ann, bob, cat] {
            silvermere_engine::cycles::fast::fast_update_character(&mut z.w, id);
            rooms::run_queued(&mut z.w);
            counts.push(here(&z));
        }
        seen += &z.seen(ann);
    }
    assert_eq!(z.here(ann), hole, "{seen}");
    let hers = &seen[seen.find("An Imp Hole").expect("she sees the room")..];
    let also = hers.lines().find(|l| l.contains("Also here")).unwrap();
    assert_eq!(
        also.matches("imp").count(),
        2,
        "there as she comes in: {also}"
    );
    counts.dedup();
    assert_eq!(counts, [0, 2, 4, 5], "two each, and 100 pays for five");
    assert_eq!((z.here(bob), z.here(cat)), (hole, hole), "they've followed");
    // five still alive when the cooldown is over: there's nothing to bring more with
    z.w.wall += 300;
    rooms::tick(&mut z.w);
    assert_eq!(here(&z), 5);
    lua::stop();
}
