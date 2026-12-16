//! The Newhaven arena (newhaven-arena/newhaven_arena.lua): the arena rooms become Normal
//! rooms, the level caps hold for a walk in and send back a player who arrives another
//! way, and each round a room with more players than wild monsters spawns one.
//!
//! The world is the combat fixture with the two arena rooms as the stock game has them
//! (Arena, group 6, levels 1-3 and 1-1, two monsters at most) and a hall south of the
//! first and west of the second.

use crate::casting::{lines, plr};
use crate::combat_flow::{KOBOLD, RAT, world as combat_world};

use std::sync::Arc;

use silvermere_engine::lua::{self, ScriptSetup, rooms};
use silvermere_engine::monsters::quickref;
use silvermere_engine::movement::move_user::{move_user, set_user_location};
use silvermere_engine::world::blank;
use silvermere_engine::{SessionId, World};
use silvermere_script::IdLock;
use silvermere_testkit::fixtures::base::enter;
use silvermere_types::enums::{ExitType, MessageLevel, MonsterType, RoomType};
use silvermere_types::ids::{ActiveMonsterId, RoomId, RoomKey};
use silvermere_types::records::Exit;

pub const PACK: &str = include_str!("../pack.toml");
pub const SCRIPT: &str = include_str!("../newhaven_arena.lua");

const HALL: RoomKey = RoomKey::new(1, 2149);
/// The arena for levels 1-3, north of the hall.
const BIG: RoomKey = RoomKey::new(1, 2150);
/// The arena for level 1, east of the hall.
const SMALL: RoomKey = RoomKey::new(1, 2155);
/// A room on map 2 with the big arena's number: no arena.
const ELSEWHERE: RoomKey = RoomKey::new(2, 2150);

const NORTH: i16 = 0;
const EAST: i16 = 2;

const TOO_HIGH: &str = "You have progressed too far for this room.";
const SENT_BACK: &str =
    "You have progressed too far for the arena, and find yourself back where you were.";

fn exit(target: RoomKey) -> Exit {
    Exit {
        target: target.room,
        kind: ExitType::Normal,
        par1: 0,
        par2: 0,
        par3: 0,
        par4: 0,
    }
}

/// The combat fixture with the hall and the stock arena rooms, the rat (level 1) and the
/// kobold (level 3) in group 6, and the pack over the manifest `pack`, set up but not run.
fn unstarted(pack: &str) -> World {
    let mut w = combat_world();
    let state = w.room_state.values().next().unwrap().clone();
    let mut hall = blank::clear_room(HALL);
    hall.name = "Newhaven, Arena Hall".into();
    hall.exits[0] = exit(BIG);
    hall.exits[2] = exit(SMALL);
    for (key, cap, back) in [(BIG, 3, 1), (SMALL, 1, 3)] {
        let mut r = blank::clear_room(key);
        r.name = "Newhaven, Arena".into();
        r.room_type = RoomType::Arena;
        r.mongroup = 6;
        r.minlevel = 1;
        r.maxlevel = cap;
        r.maxmonsters = 2;
        r.exits[back] = exit(HALL);
        w.rooms.insert(key, r);
    }
    w.rooms.insert(HALL, hall);
    let mut elsewhere = blank::clear_room(ELSEWHERE);
    elsewhere.name = "Elsewhere".into();
    w.rooms.insert(ELSEWHERE, elsewhere);
    for key in [HALL, BIG, SMALL, ELSEWHERE] {
        let mut st = state.clone();
        st.monsters = Default::default();
        st.nummonsters = 0;
        w.room_state.insert(key, st);
    }
    for (n, genindex) in [(RAT, 1), (KOBOLD, 3)] {
        let m = w.monsters.get_mut(&n).unwrap();
        m.montype = MonsterType::from_code(6);
        m.genindex = genindex;
    }
    quickref::rebuild(&mut w);
    w.script_setup = Some(Arc::new(ScriptSetup {
        sources: vec![
            (
                "packs/newhaven-arena/pack.toml".to_string(),
                pack.to_string(),
            ),
            (
                "packs/newhaven-arena/newhaven_arena.lua".to_string(),
                SCRIPT.to_string(),
            ),
        ],
        memory: 16 * 1024 * 1024,
        budgets: Default::default(),
        lock: IdLock::default(),
    }));
    w
}

fn world_with(pack: &str) -> World {
    let mut w = unstarted(pack);
    lua::define_into_world(&mut w).expect("the definitions apply");
    lua::start(&mut w).expect("the pack starts");
    w
}

/// A player of `level` in the hall.
fn player(w: &mut World, name: &str, level: u16) -> SessionId {
    let id = enter(w, name, HALL.room.0, MessageLevel::Low);
    plr(w, id).level = level;
    lines(w, id);
    id
}

fn at(w: &World, id: SessionId) -> RoomKey {
    w.session(id).unwrap().room_key().unwrap()
}

/// A walk, and the hooks it set off, as the event's end runs them.
fn walk(w: &mut World, id: SessionId, dir: i16) -> bool {
    let moved = move_user(w, id, dir, 0);
    rooms::run_queued(w);
    moved
}

fn wild(w: &World, key: RoomKey) -> Vec<ActiveMonsterId> {
    w.room_state[&key]
        .monsters
        .iter()
        .copied()
        .filter(|m| m.0 != 0)
        .collect()
}

#[test]
fn the_arena_rooms_are_normal_rooms_that_spawn_nothing_themselves() {
    let w = world_with(PACK);
    for key in [BIG, SMALL] {
        let r = w.room(key).unwrap();
        assert_eq!(r.room_type, RoomType::Normal, "{key:?}");
        assert_eq!((r.minlevel, r.maxlevel), (0, 0), "{key:?}");
        assert_eq!((r.mongroup, r.maxmonsters), (6, 2), "the rest is kept");
    }
    lua::stop();
}

#[test]
fn a_player_above_the_cap_cant_walk_in() {
    let mut w = world_with(PACK);
    for (dir, room, cap) in [(NORTH, BIG, 3), (EAST, SMALL, 1)] {
        let over = player(&mut w, "Over", cap + 1);
        assert!(!walk(&mut w, over, dir), "level {} into {room:?}", cap + 1);
        assert_eq!(at(&w, over), HALL);
        assert!(lines(&mut w, over).contains(&TOO_HIGH.to_owned()));
        let at_cap = player(&mut w, "AtCap", cap);
        assert!(walk(&mut w, at_cap, dir), "level {cap} into {room:?}");
        assert_eq!(at(&w, at_cap), room);
    }
    lua::stop();
}

#[test]
fn a_player_above_the_cap_who_arrives_another_way_is_sent_back() {
    let mut w = world_with(PACK);
    let over = player(&mut w, "Over", 2);
    set_user_location(&mut w, over, SMALL, false);
    rooms::run_queued(&mut w);
    assert_eq!(at(&w, over), HALL, "sent back");
    assert!(lines(&mut w, over).contains(&SENT_BACK.to_owned()));
    // the same level may be in the big arena
    set_user_location(&mut w, over, BIG, false);
    rooms::run_queued(&mut w);
    assert_eq!(at(&w, over), BIG);
    assert!(!lines(&mut w, over).contains(&SENT_BACK.to_owned()));
    // grown past the big arena's cap inside it: not sent back there from the small one
    plr(&mut w, over).level = 4;
    lines(&mut w, over);
    set_user_location(&mut w, over, SMALL, false);
    rooms::run_queued(&mut w);
    assert_eq!(at(&w, over), SMALL, "nowhere they may be to send them");
    assert!(!lines(&mut w, over).contains(&SENT_BACK.to_owned()));
    // only map 1's rooms are the arena: map 2's room 2150 is somewhere they may be
    let far = player(&mut w, "Far", 4);
    set_user_location(&mut w, far, ELSEWHERE, false);
    set_user_location(&mut w, far, BIG, false);
    rooms::run_queued(&mut w);
    assert_eq!(at(&w, far), ELSEWHERE, "sent back to map 2");
    lua::stop();
}

#[test]
fn a_round_spawns_while_players_outnumber_the_wild_monsters() {
    let mut w = world_with(PACK);
    // a recent kill and a long delay hold a room's own spawns, not the arena's
    w.rooms.get_mut(&BIG).unwrap().regendelay = 30;
    w.minute = w.boot_minute + 60;
    let now = w.minute_stamp();
    w.room_state.get_mut(&BIG).unwrap().lastkill = now - 1;
    let a = player(&mut w, "Ayla", 3);
    assert!(walk(&mut w, a, NORTH));
    for _ in 0..20 {
        rooms::tick(&mut w);
    }
    let one = wild(&w, BIG);
    assert_eq!(one.len(), 1, "one player, one monster");
    let b = player(&mut w, "Bram", 3);
    assert!(walk(&mut w, b, NORTH));
    for _ in 0..20 {
        rooms::tick(&mut w);
    }
    assert_eq!(wild(&w, BIG).len(), 2, "two players, two monsters");
    // nobody in the small arena: nothing there
    assert!(wild(&w, SMALL).is_empty());
    for n in wild(&w, BIG) {
        let m = w.active_monsters.peek(n).unwrap();
        assert!([RAT, KOBOLD].contains(&m.knownnum), "from the group");
    }
    lua::stop();
}

#[test]
fn the_small_arena_spawns_only_level_1() {
    let mut w = world_with(PACK);
    w.rooms.get_mut(&SMALL).unwrap().maxmonsters = 15;
    for (i, name) in ["Ayla", "Bram", "Cara", "Dov", "Ewan", "Fen"]
        .iter()
        .enumerate()
    {
        let id = player(&mut w, name, 1);
        assert!(walk(&mut w, id, EAST), "{i}");
    }
    for _ in 0..40 {
        rooms::tick(&mut w);
    }
    let made = wild(&w, SMALL);
    assert_eq!(made.len(), 6);
    for n in made {
        assert_eq!(
            w.active_monsters.peek(n).unwrap().knownnum,
            RAT,
            "level 1 only"
        );
    }
    lua::stop();
}

#[test]
fn the_chance_comes_from_the_settings() {
    let mut w = world_with(&PACK.replace("chance = 90", "chance = 0"));
    let a = player(&mut w, "Ayla", 3);
    assert!(walk(&mut w, a, NORTH));
    for _ in 0..50 {
        rooms::tick(&mut w);
    }
    assert!(wild(&w, BIG).is_empty(), "chance 0: never");
    lua::stop();
    let mut w = world_with(&PACK.replace("group = 6", "group = 7"));
    let a = player(&mut w, "Ayla", 3);
    assert!(walk(&mut w, a, NORTH));
    for _ in 0..50 {
        rooms::tick(&mut w);
    }
    assert!(wild(&w, BIG).is_empty(), "group 7 has no monsters");
    lua::stop();
    for bad in [
        "chance = 101",
        "chance = -1",
        "chance = 'often'",
        "group = -1",
    ] {
        let key = bad.split(' ').next().unwrap();
        let pack = PACK
            .lines()
            .map(|l| {
                if l.starts_with(&format!("{key} =")) {
                    bad
                } else {
                    l
                }
            })
            .collect::<Vec<_>>()
            .join("\n");
        let mut w = unstarted(&pack);
        let e = lua::define_into_world(&mut w).unwrap_err();
        assert!(e.contains(&format!("settings.{key}")), "{bad}: {e}");
        lua::stop();
    }
}

#[test]
fn a_room_with_only_monsters_in_it_spawns_nothing() {
    let mut w = world_with(PACK);
    let a = player(&mut w, "Ayla", 3);
    assert!(walk(&mut w, a, NORTH));
    for _ in 0..20 {
        rooms::tick(&mut w);
    }
    assert_eq!(wild(&w, BIG).len(), 1);
    // the player leaves: the monster stays, and no more come
    plr(&mut w, a).room = RoomId(HALL.room.0);
    for _ in 0..20 {
        rooms::tick(&mut w);
    }
    assert_eq!(wild(&w, BIG).len(), 1);
    lua::stop();
}
