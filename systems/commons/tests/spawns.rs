//! commons.spawns: a room's own list of monsters, spawned on the room's tick while a player
//! is in it, up to a count or one a player, a few a round, from the list by weight.
//!
//! The world is the casting world's start room, made to spawn nothing of its own (no level
//! band) with room for six monsters, and its three monster kinds: the rat, the slime and
//! the kobold.

use std::sync::Arc;

use silvermere_engine::World;
use silvermere_engine::lua::{self, ScriptSetup, rooms};
use silvermere_script::IdLock;
use silvermere_types::ids::{ActiveMonsterId, MonsterNo, RoomKey};

use crate::casting::{KOBOLD, RAT, ROOM, SLIME, druid, spawn};
use crate::commons::{USER_PACK, sources};

const HERE: RoomKey = RoomKey::new(1, ROOM);

/// The casting world with commons and `script` in the user pack, or the load's error.
fn try_world(script: &str) -> Result<World, String> {
    let mut w = crate::casting::world();
    let r = w.rooms.get_mut(&HERE).unwrap();
    r.minlevel = 0;
    r.maxlevel = 0;
    r.maxmonsters = 6;
    let mut src = sources();
    src.push(("packs/user/pack.toml".to_string(), USER_PACK.to_string()));
    src.push((
        "packs/user/user.lua".to_string(),
        format!("spawns = sm.require('packs.commons.commons').spawns\n{script}"),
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

fn world(script: &str) -> World {
    try_world(script).expect("the pack loads")
}

/// The load's error for `script`.
fn refused(script: &str) -> String {
    let Err(err) = try_world(script) else {
        panic!("{script} should be refused");
    };
    lua::stop();
    err
}

fn wild(w: &World) -> Vec<ActiveMonsterId> {
    w.room_state[&HERE]
        .monsters
        .iter()
        .copied()
        .filter(|m| m.0 != 0)
        .collect()
}

fn kinds(w: &World) -> Vec<MonsterNo> {
    wild(w)
        .into_iter()
        .map(|n| w.active_monsters.peek(n).unwrap().knownnum)
        .collect()
}

fn ticks(w: &mut World, n: usize) {
    for _ in 0..n {
        rooms::tick(w);
    }
}

#[test]
fn a_room_fills_to_max_from_its_list_a_few_a_round() {
    let mut w = world(&format!(
        "spawns.room{{ map = 1, room = {ROOM}, monsters = {{ {RAT}, {KOBOLD} }}, max = 4,
                       per_round = 2 }}",
        RAT = RAT.0,
        KOBOLD = KOBOLD.0
    ));
    druid(&mut w, "Ayla", 5);
    ticks(&mut w, 1);
    assert_eq!(wild(&w).len(), 2, "two in the first round");
    ticks(&mut w, 5);
    assert_eq!(wild(&w).len(), 4, "filled to max and no further");
    assert!(
        kinds(&w).iter().all(|k| [RAT, KOBOLD].contains(k)),
        "from the list: {:?}",
        kinds(&w)
    );
    lua::stop();
}

#[test]
fn nobody_in_the_room_spawns_nothing() {
    let mut w = world(&format!(
        "spawns.room{{ map = 1, room = {ROOM}, monsters = {{ {} }}, max = 3 }}",
        RAT.0
    ));
    ticks(&mut w, 10);
    assert!(wild(&w).is_empty());
    lua::stop();
}

#[test]
fn per_player_fills_to_one_a_player_from_min_to_max() {
    let mut w = world(&format!(
        "spawns.room{{ map = 1, room = {ROOM}, monsters = {{ {} }}, max = 3,
                       per_player = true, min = 2, per_round = 5 }}",
        RAT.0
    ));
    druid(&mut w, "Ayla", 5);
    ticks(&mut w, 3);
    assert_eq!(wild(&w).len(), 2, "one player: min");
    druid(&mut w, "Bram", 5);
    druid(&mut w, "Cyra", 5);
    ticks(&mut w, 3);
    assert_eq!(wild(&w).len(), 3, "three players: three");
    druid(&mut w, "Dain", 5);
    ticks(&mut w, 3);
    assert_eq!(wild(&w).len(), 3, "four players: still max");
    lua::stop();
}

#[test]
fn every_wild_monster_in_the_room_counts() {
    let mut w = world(&format!(
        "spawns.room{{ map = 1, room = {ROOM}, monsters = {{ {} }}, max = 2, per_round = 5 }}",
        RAT.0
    ));
    // a high number, clear of the ones the generator hands out
    spawn(&mut w, SLIME, 900);
    druid(&mut w, "Ayla", 5);
    ticks(&mut w, 3);
    let mut got = kinds(&w);
    got.sort_by_key(|k| k.0);
    assert_eq!(got, vec![RAT, SLIME], "the slime counts toward max");
    lua::stop();
}

#[test]
fn weights_pick_some_kinds_more_than_others() {
    world(&format!(
        "counts = {{}}
         for _ = 1, 2000 do
           local n = spawns.pick{{ {RAT}, {{ {KOBOLD}, weight = 3 }} }}
           counts[n] = (counts[n] or 0) + 1
         end
         RATS, KOBOLDS = counts[{RAT}], counts[{KOBOLD}]",
        RAT = RAT.0,
        KOBOLD = KOBOLD.0
    ));
    let host = lua::host().unwrap();
    let rats: i64 = host.global("RATS").unwrap();
    let kobolds: i64 = host.global("KOBOLDS").unwrap();
    assert_eq!(rats + kobolds, 2000);
    assert!(
        (1300..1700).contains(&kobolds),
        "about three in four: {kobolds}"
    );
    lua::stop();
}

#[test]
fn a_chance_of_0_never_spawns() {
    let mut w = world(&format!(
        "spawns.room{{ map = 1, room = {ROOM}, monsters = {{ {} }}, max = 3, chance = 0 }}",
        RAT.0
    ));
    druid(&mut w, "Ayla", 5);
    ticks(&mut w, 10);
    assert!(wild(&w).is_empty());
    lua::stop();
}

#[test]
fn an_always_kind_comes_first_and_comes_back_while_there_is_room() {
    let mut w = world(&format!(
        "spawns.room{{ map = 1, room = {ROOM}, always = {{ {SLIME} }}, monsters = {{ {RAT} }},
                       max = 3, per_round = 3 }}",
        SLIME = SLIME.0,
        RAT = RAT.0
    ));
    druid(&mut w, "Ayla", 5);
    ticks(&mut w, 1);
    let mut got = kinds(&w);
    got.sort_by_key(|k| k.0);
    let mut want = vec![RAT, RAT, SLIME];
    want.sort_by_key(|k| k.0);
    assert_eq!(got, want, "one slime, the rest from the list");
    // the slime gone: the room spawns it again, ahead of the list, once there's room
    let slime = wild(&w)
        .into_iter()
        .find(|m| w.active_monsters.peek(*m).unwrap().knownnum == SLIME)
        .unwrap();
    let slot = w.room_state[&HERE]
        .monsters
        .iter()
        .position(|m| *m == slime)
        .unwrap();
    w.room_state.get_mut(&HERE).unwrap().monsters[slot] = ActiveMonsterId(0);
    ticks(&mut w, 1);
    assert_eq!(kinds(&w).iter().filter(|k| **k == SLIME).count(), 1);
    assert_eq!(wild(&w).len(), 3);
    lua::stop();
}

#[test]
fn a_wrong_spec_is_refused_at_the_calling_pack() {
    for (spec, what) in [
        (
            "{ map = 1, monsters = { 1 }, max = 2 }",
            "room is a room number",
        ),
        (
            "{ map = 1, room = 2, rooms = { 3 }, monsters = { 1 }, max = 2 }",
            "not both",
        ),
        (
            "{ map = 1, room = 2, monsters = {}, max = 2 }",
            "a list of monster numbers",
        ),
        (
            "{ map = 1, room = 2, monsters = { 'rat' }, max = 2 }",
            "monsters[1]: a monster number",
        ),
        (
            "{ map = 1, room = 2, monsters = { { 1, weight = 0 } }, max = 2 }",
            "weight is a whole number",
        ),
        (
            "{ map = 1, room = 2, monsters = { 1 } }",
            "max is a whole number",
        ),
        (
            "{ map = 1, room = 2, monsters = { 1 }, max = 2, min = 1 }",
            "min goes with per_player",
        ),
        (
            "{ map = 1, room = 2, monsters = { 1 }, max = 2, per_player = true, min = 3 }",
            "min is a whole number from 0 to max",
        ),
        (
            "{ map = 1, room = 2, monsters = { 1 }, max = 2, chance = 101 }",
            "chance is a whole number",
        ),
        (
            "{ map = 1, room = 2, monsters = { 1 }, max = 2, always = { 'rat' } }",
            "always[1]: a monster number",
        ),
        (
            "{ map = 1, room = 2, monsters = { 1 }, max = 1, always = { 1, 5 } }",
            "always names more monsters than max",
        ),
    ] {
        let err = refused(&format!("spawns.room{spec}"));
        assert!(err.contains(what), "{spec}: {err}");
        assert!(err.contains("user.lua"), "the user pack's error: {err}");
    }
}

/// A den in the druid's room, its monsters' names in `kinds`.
fn den(fields: &str) -> World {
    world(&format!(
        "spawns.den{{ map = 1, room = {ROOM}, {fields} }}
         sm.on('kill', function(ids) for _, m in ipairs(sm.room.monsters(1, {ROOM})) do m:damage(30000) end end)"
    ))
}

fn kill_all(w: &mut World) {
    use silvermere_script::mlua::IntoLuaMulti;
    lua::fire(w, "kill", silvermere_script::Tier::Action, |_, l| {
        ().into_lua_multi(l)
    });
    assert!(wild(w).is_empty());
}

#[test]
fn a_den_draws_its_count_and_fills_again_after_its_delay() {
    let mut w = den(&format!(
        "monsters = {{ {}, {} }}, count = {{ [2] = 1, [3] = 2, [4] = 1 }}, delay = 5",
        RAT.0, KOBOLD.0
    ));
    ticks(&mut w, 3);
    assert!(wild(&w).is_empty(), "nobody has come");
    druid(&mut w, "Ayla", 5);
    let mut drawn = [0; 5];
    for _ in 0..200 {
        ticks(&mut w, 1);
        let n = wild(&w).len();
        drawn[n] += 1;
        ticks(&mut w, 5);
        assert_eq!(wild(&w).len(), n, "it doesn't top itself up");
        kill_all(&mut w);
        w.wall += 299;
        ticks(&mut w, 1);
        assert!(wild(&w).is_empty(), "five minutes");
        w.wall += 1;
    }
    assert_eq!(drawn[0] + drawn[1], 0);
    // a quarter, half, a quarter
    assert!((30..=70).contains(&drawn[2]), "{drawn:?}");
    assert!((75..=125).contains(&drawn[3]), "{drawn:?}");
    assert!((30..=70).contains(&drawn[4]), "{drawn:?}");
    lua::stop();
}

#[test]
fn a_den_waits_for_its_last_monster_and_no_other() {
    let mut w = den(&format!("monsters = {{ {} }}, count = 2", RAT.0));
    // one that wandered in
    spawn(&mut w, SLIME, 900);
    druid(&mut w, "Ayla", 5);
    ticks(&mut w, 1);
    assert_eq!(wild(&w).len(), 3, "the slime doesn't count");
    let rat = *wild(&w).iter().find(|m| m.0 != 900).unwrap();
    silvermere_engine::monsters::owned::despawn(&mut w, rat);
    ticks(&mut w, 2);
    assert_eq!(wild(&w).len(), 2, "one is alive");
    kill_all(&mut w);
    ticks(&mut w, 1);
    assert_eq!(wild(&w).len(), 2, "no delay");
    lua::stop();
}

#[test]
fn a_den_has_few_of_the_kinds_it_should() {
    let mut w = den(&format!(
        "monsters = {{ {}, {{ {}, weight = 9 }} }}, count = {{ [2] = 1, [3] = 1, [4] = 1 }}, few = {{ {} }}",
        RAT.0, KOBOLD.0, KOBOLD.0
    ));
    druid(&mut w, "Ayla", 5);
    let mut most = 0;
    for _ in 0..60 {
        ticks(&mut w, 1);
        let all = kinds(&w);
        let few = all.iter().filter(|k| **k == KOBOLD).count();
        assert!(few <= all.len().div_ceil(2), "{all:?}");
        most = most.max(few);
        kill_all(&mut w);
    }
    assert_eq!(most, 2);
    lua::stop();
}

#[test]
fn a_den_stands_empty_while_its_condition_says_so() {
    let mut w = den(&format!(
        "monsters = {{ {} }}, count = 2, when = function() return sm.now() >= WHEN end",
        RAT.0
    ));
    let lua = lua::host().unwrap();
    let now = w.wall;
    lua.eval(&format!("WHEN = {}", now + 60)).unwrap();
    druid(&mut w, "Ayla", 5);
    ticks(&mut w, 3);
    assert!(wild(&w).is_empty());
    w.wall += 60;
    ticks(&mut w, 1);
    assert_eq!(wild(&w).len(), 2);
    lua::stop();
}

#[test]
fn a_den_always_holds_one_of_each_it_should() {
    let mut w = den(&format!(
        "monsters = {{ {} }}, always = {{ {} }}, count = {{ [1] = 1, [3] = 1 }}",
        RAT.0, KOBOLD.0
    ));
    druid(&mut w, "Ayla", 5);
    for _ in 0..40 {
        ticks(&mut w, 1);
        let all = kinds(&w);
        assert_eq!(all.iter().filter(|k| **k == KOBOLD).count(), 1, "{all:?}");
        assert!(all.len() == 1 || all.len() == 3, "{all:?}");
        kill_all(&mut w);
    }
    lua::stop();
}

#[test]
fn a_den_with_a_chance_is_sometimes_empty_until_its_delay_is_over() {
    let mut w = den(&format!(
        "monsters = {{ {} }}, count = 1, delay = 5, chance = 40",
        RAT.0
    ));
    druid(&mut w, "Ayla", 5);
    let mut full = 0;
    for _ in 0..300 {
        ticks(&mut w, 1);
        let n = wild(&w).len();
        ticks(&mut w, 5);
        assert_eq!(wild(&w).len(), n, "it doesn't try again at once");
        full += n;
        if n > 0 {
            kill_all(&mut w);
        }
        w.wall += 300;
    }
    assert!((90..=150).contains(&full), "{full} of 300");
    lua::stop();
}

#[test]
fn a_dens_fields_are_checked() {
    for (fields, why) in [
        ("count = 2", "monsters is a list"),
        ("monsters = { 1 }", "count is how many"),
        ("monsters = { 1 }, count = { [16] = 1 }", "1 to 15"),
        ("monsters = { 1 }, count = { [2] = 0 }", "count[2]"),
        (
            "monsters = { 1 }, count = 2, few = { 1 }",
            "one that isn't in few",
        ),
        ("monsters = { 1 }, count = 2, delay = -1", "delay is"),
        (
            "monsters = { 1 }, count = 2, when = true",
            "when is a function",
        ),
        (
            "monsters = { 1 }, count = 2, delay = 5, chance = 0",
            "chance is a whole number from 1 to 100",
        ),
        (
            "monsters = { 1 }, count = { [1] = 1, [2] = 1 }, always = { 1, 2 }",
            "always names more monsters than the smallest count",
        ),
        (
            "monsters = { 1 }, count = 2, chance = 50",
            "chance needs a delay",
        ),
    ] {
        let err = refused(&format!("spawns.den{{ map = 1, room = {ROOM}, {fields} }}"));
        assert!(err.contains(why), "{fields}: {err}");
    }
}

// a room's record doesn't show what a script spawns there: tools are told
#[test]
fn a_spawn_list_and_a_den_say_what_they_hold() {
    let w = world(&format!(
        "spawns.room{{ map = 1, rooms = {{ {ROOM} }}, monsters = {{ {{ {rat}, weight = 3 }}, {slime} }},
                       always = {{ {kobold} }}, max = 4 }}
         spawns.den{{ map = 1, room = {ROOM}, monsters = {{ {rat}, {slime} }},
                      count = {{ [2] = 1, [3] = 1 }} }}",
        rat = RAT.0,
        slime = SLIME.0,
        kobold = KOBOLD.0
    ));
    let lairs = crate::support::declared_lairs(&w);
    lua::stop();
    let n = |m: MonsterNo| i64::from(m.0);
    let held: Vec<_> = lairs
        .iter()
        .map(|l| (l.map, l.room, l.monsters.clone(), l.max))
        .collect();
    assert_eq!(
        held,
        [
            (1, ROOM, vec![n(KOBOLD), n(RAT), n(SLIME)], 4),
            (1, ROOM, vec![n(RAT), n(SLIME)], 3),
        ]
    );
}
