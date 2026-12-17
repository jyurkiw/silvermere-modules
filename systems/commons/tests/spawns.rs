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
