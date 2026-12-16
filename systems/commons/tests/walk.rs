//! commons.walk: 'random', on_done and the hand-over from a blow's hooks over the engine's
//! m:walk and p:walk; way_back over sm.room.exits.
//!
//! The world is the casting world with a small yard of the user pack's: the courtyard, a
//! stable to the east (and back), a locked door north to a shrine (and back), and a loft up
//! a one-way ladder.

use std::sync::Arc;

use silvermere_engine::lua::{self, ScriptSetup};
use silvermere_engine::{SeededRng, SessionId, World};
use silvermere_script::IdLock;
use silvermere_script::Tier;
use silvermere_script::mlua::{MultiValue, Value};
use silvermere_types::enums::{ExitType, MonsterType};
use silvermere_types::ids::{ActiveMonsterId, RoomKey};

use crate::casting::{KOBOLD, druid, lines, spawn, world};
use crate::commons::{USER_PACK, sources};

const YARD: &str = "
    local MAP = sm.id.map('yard')
    sm.define.room{ id = 'court', map = MAP, name = 'Courtyard', desc = 'A paved yard.',
      exits = { east = 'stable', north = 'shrine', up = 'loft' } }
    sm.define.room{ id = 'stable', map = MAP, name = 'Stable', desc = 'Straw and horses.',
      exits = { west = 'court' } }
    sm.define.room{ id = 'shrine', map = MAP, name = 'Shrine', desc = 'A quiet shrine.',
      exits = { south = 'court' } }
    sm.define.room{ id = 'loft', map = MAP, name = 'Loft', desc = 'A dusty loft.' }
    walk = sm.require('packs.commons.commons').walk
";

struct Yard {
    court: RoomKey,
    stable: RoomKey,
    shrine: RoomKey,
    loft: RoomKey,
}

/// The world with commons and the yard, and `script` in the user pack; the north door
/// locked.
fn yard_world(script: &str) -> (World, Yard) {
    let mut w = world();
    let mut src = sources();
    src.push(("packs/user/pack.toml".to_string(), USER_PACK.to_string()));
    src.push((
        "packs/user/user.lua".to_string(),
        format!("{YARD}\n{script}"),
    ));
    w.script_setup = Some(Arc::new(ScriptSetup {
        sources: src,
        memory: 16 * 1024 * 1024,
        budgets: Default::default(),
        lock: IdLock::default(),
    }));
    lua::define_into_world(&mut w).expect("the yard is defined");
    lua::start(&mut w).expect("the scripts start");
    let key = |w: &World, name: &str| {
        *w.rooms
            .iter()
            .find(|(_, r)| r.name == name)
            .map(|(k, _)| k)
            .unwrap()
    };
    let yard = Yard {
        court: key(&w, "Courtyard"),
        stable: key(&w, "Stable"),
        shrine: key(&w, "Shrine"),
        loft: key(&w, "Loft"),
    };
    let north = &mut w.rooms.get_mut(&yard.court).unwrap().exits[0];
    north.kind = ExitType::Door;
    north.par1 = 2;
    (w, yard)
}

/// A kobold of the yard's area in `room`.
fn kobold_in(w: &mut World, room: RoomKey, n: i32) -> ActiveMonsterId {
    let m = spawn(w, KOBOLD, n);
    let home = RoomKey::new(1, crate::casting::ROOM);
    let slot = w.room_state.get_mut(&home).unwrap();
    *slot.monsters.iter_mut().find(|x| **x == m).unwrap() = ActiveMonsterId(0);
    let group = w.rooms.get(&room).unwrap().mongroup;
    let mon = w.active_monsters.peek_mut(m).unwrap();
    (mon.map, mon.room, mon.genroom) = (room.map, room.room, room.room);
    mon.montype = MonsterType::from_code(group as u16);
    let rs = w.room_state.get_mut(&room).unwrap();
    *rs.monsters.iter_mut().find(|x| x.0 == 0).unwrap() = m;
    m
}

fn standing(w: &mut World, name: &str, room: RoomKey) -> SessionId {
    let id = druid(w, name, 5);
    silvermere_engine::movement::move_user::set_user_location(w, id, room, false);
    lines(w, id);
    id
}

fn where_is(w: &World, m: ActiveMonsterId) -> RoomKey {
    let mon = w.active_monsters.peek(m).unwrap();
    RoomKey {
        map: mon.map,
        room: mon.room,
    }
}

/// Fires `event` with whole numbers; the strings of the table it returns.
fn call(w: &mut World, event: &str, args: Vec<i64>) -> Vec<String> {
    let r = lua::fire(w, event, Tier::Action, |_, _| {
        Ok(MultiValue::from_iter(
            args.iter().map(|&n| Value::Integer(n)),
        ))
    });
    let Value::Table(t) = &r[0] else {
        panic!("{r:?}")
    };
    t.sequence_values::<String>().map(|v| v.unwrap()).collect()
}

const WALK: &str = "
    sm.on('walk', function(n, forced)
      local heard
      local ok, why = walk.monster(sm.monster(n), 'random', { forced = forced == 1,
        on_done = function(a, b) heard = tostring(a) .. ' ' .. tostring(b) end })
      return { tostring(ok), tostring(why), heard }
    end)
";

/// A kobold's random walk out of the courtyard, in a world seeded `seed`: where it went
/// and what on_done heard.
fn random_from_court(seed: u64) -> (String, String) {
    let (mut w, y) = yard_world(WALK);
    w.rng = SeededRng::new(seed);
    let k = kobold_in(&mut w, y.court, 40);
    let out = call(&mut w, "walk", vec![i64::from(k.0), 0]);
    assert_eq!(out[0], "true", "{out:?}");
    let to = match out[1].as_str() {
        "east" => y.stable,
        "up" => y.loft,
        other => panic!("went {other}"),
    };
    assert_eq!(where_is(&w, k), to);
    lua::stop();
    (out[1].clone(), out[2].clone())
}

#[test]
fn a_random_walk_tries_every_exit_in_an_order_from_math_random() {
    // north is locked: east or up, as the seed falls
    let mut went = std::collections::BTreeSet::new();
    for seed in 0..12 {
        let (dir, heard) = random_from_court(seed);
        assert_eq!(heard, format!("true {dir}"), "on_done hears it");
        went.insert(dir);
    }
    assert_eq!(went.len(), 2, "the order is random: {went:?}");
    // the same seed, the same walk
    assert_eq!(random_from_court(3), random_from_court(3));
}

#[test]
fn a_random_walk_with_no_way_out_is_refused() {
    let (mut w, y) = yard_world(WALK);
    // the loft has no way out
    let l = kobold_in(&mut w, y.loft, 40);
    assert_eq!(
        call(&mut w, "walk", vec![i64::from(l.0), 1])[..2],
        ["false", "no_exit"]
    );
    // only the locked door: its refusal
    w.rooms.get_mut(&y.court).unwrap().exits[2].target = silvermere_types::ids::RoomId(0);
    w.rooms.get_mut(&y.court).unwrap().exits[8].target = silvermere_types::ids::RoomId(0);
    let c = kobold_in(&mut w, y.court, 41);
    assert_eq!(
        call(&mut w, "walk", vec![i64::from(c.0), 0])[..2],
        ["false", "locked"]
    );
    lua::stop();
}

// The Sohei's throw, short: the round's first blow on the kobold hurls it out once the
// blow is over, and on_done tells.
const THROW: &str = "
    local s = {}
    sm.on('blow', function(a, d, b)
      if s.answer or not d.kind_name then return end
      s.answer = tostring(walk.monster(d, 'random', { forced = true, quiet = true,
        on_done = function(ok, why) s.said = tostring(ok) .. ' ' .. tostring(why) end }))
    end)
    sm.on('read', function() return { s.answer, s.said } end)
";

#[test]
fn a_walk_from_a_blows_hook_is_made_when_the_blow_is_over() {
    let (mut w, y) = yard_world(THROW);
    let a = standing(&mut w, "Ayla", y.court);
    let k = kobold_in(&mut w, y.court, 40);
    if let Some(m) = w.active_monsters.peek_mut(k) {
        (m.hp, m.maxhp) = (30_000, 30_000);
    }
    crate::combat_flow::round(&mut w, a, k);
    let out = call(&mut w, "read", vec![]);
    assert_eq!(out[0], "nil", "handed over: no answer in the hook");
    assert!(out[1] == "true east" || out[1] == "true up", "{out:?}");
    assert_ne!(where_is(&w, k), y.court, "thrown out");
    lua::stop();
}

const PLAYER: &str = "
    sm.on('pwalk', function(id)
      local heard
      local ok, why = walk.player(sm.player(id), 'east',
        { on_done = function(a, b) heard = tostring(a) .. ' ' .. tostring(b) end })
      return { tostring(ok), tostring(why), heard }
    end)
    sm.on('back', function(fm, fr, tm, tr)
      return { tostring(walk.way_back({ map = fm, room = fr }, { map = tm, room = tr })) }
    end)
    sm.on('bad', function(id, n)
      local p, m = sm.player(id), sm.monster(n)
      return {
        tostring(pcall(walk.monster, m, 5)),
        tostring(pcall(walk.monster, m, 'east', { on_done = 5 })),
        tostring(pcall(walk.monster, m, 'east', { followers = 'yes' })),
        tostring(pcall(walk.player, p, 'east', 5)),
        tostring(pcall(walk.way_back, {}, 5)),
      }
    end)
";

#[test]
fn a_players_walk_hears_its_answer() {
    let (mut w, y) = yard_world(PLAYER);
    let a = standing(&mut w, "Ayla", y.court);
    assert_eq!(
        call(&mut w, "pwalk", vec![i64::from(a.0)]),
        ["true", "east", "true east"]
    );
    assert_eq!(w.session(a).unwrap().room_key().unwrap(), y.stable);
    lua::stop();
}

#[test]
fn the_way_back_is_found_or_is_nil() {
    let (mut w, y) = yard_world(PLAYER);
    let k = |k: RoomKey| vec![i64::from(k.map.0), i64::from(k.room.0)];
    let mut back = |from: RoomKey, to: RoomKey| call(&mut w, "back", [k(from), k(to)].concat());
    assert_eq!(back(y.court, y.stable), ["west"]);
    assert_eq!(back(y.court, y.shrine), ["south"]);
    // the ladder goes one way
    assert_eq!(back(y.court, y.loft), ["nil"]);
    lua::stop();
}

#[test]
fn bad_walks_are_errors() {
    let (mut w, y) = yard_world(PLAYER);
    let a = standing(&mut w, "Ayla", y.court);
    let k = kobold_in(&mut w, y.court, 40);
    let out = call(&mut w, "bad", vec![i64::from(a.0), i64::from(k.0)]);
    assert_eq!(out, ["false"; 5]);
    assert_eq!(where_is(&w, k), y.court);
    lua::stop();
}
