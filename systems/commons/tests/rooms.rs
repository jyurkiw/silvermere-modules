//! commons.rooms: a run of rooms laid out from a list of directions, each joined to the one
//! before (the first to where the road starts) and the one after, with descriptions from a
//! shared base, an extra detail where given, and a sentence naming the exits.

use std::sync::Arc;

use silvermere_engine::World;
use silvermere_engine::lua::{self, ScriptSetup};
use silvermere_script::IdLock;
use silvermere_types::ids::{RoomId, RoomKey};
use silvermere_types::records::Room;

use crate::commons::{USER_PACK, sources};

const ROAD: &str = r#"
    local rooms = sm.require('packs.commons.commons').rooms
    local MAP = sm.id.map('road')
    sm.define.room{ id = 'start', map = MAP, name = 'Gate', desc = 'A gate.',
      exits = { west = 'road_1' } }
    rooms.build_rooms_from_path {
      pack = 'user',
      path = { rooms.W, rooms.W, rooms.NW },
      origin = 'start',
      map = MAP,
      path_id_base = 'road_%d',
      path_map_name = 'Dusty Road',
      path_addendum_list = { [2] = 'Flies buzz.' },
      room_blueprints = {
        room_desc = 'A dusty road.',
        verb_list = { 'runs', 'spreads out' },
        room_exit_desc = ' The road %s to the %s.',
        room_exit_addt = ', the %s',
        room_exit_addt_final = ', and the %s',
      },
    }
    MAP_N = MAP
    START, ROAD_1, ROAD_2, ROAD_3 = sm.id.room('start', MAP), sm.id.room('road_1', MAP),
      sm.id.room('road_2', MAP), sm.id.room('road_3', MAP)
    NE_BACK = rooms.BACK[rooms.NE]
    CROSSROADS = rooms.build_room_desc {
      room_desc = 'A square.', directions_out = { rooms.N, rooms.E, rooms.S },
      verb_list = { 'runs', 'spreads out' }, room_exit_desc = ' The road %s to the %s.',
      room_exit_addt = ', the %s', room_exit_addt_final = ', and the %s',
    }
"#;

// exit slots, as the room record keeps them
const SOUTH: usize = 1;
const EAST: usize = 2;
const WEST: usize = 3;
const NORTHWEST: usize = 5;
const SOUTHEAST: usize = 6;

fn world() -> World {
    let mut w = crate::casting::world();
    let mut src = sources();
    src.push(("packs/user/pack.toml".to_string(), USER_PACK.to_string()));
    src.push(("packs/user/user.lua".to_string(), ROAD.to_string()));
    w.script_setup = Some(Arc::new(ScriptSetup {
        sources: src,
        memory: 16 * 1024 * 1024,
        budgets: Default::default(),
        lock: IdLock::default(),
    }));
    lua::define_into_world(&mut w).expect("the road is defined");
    lua::start(&mut w).expect("the scripts start");
    w
}

fn global(name: &str) -> i64 {
    lua::host().unwrap().global(name).unwrap()
}

fn room<'a>(w: &'a World, name: &str) -> &'a Room {
    let key = RoomKey::new(global("MAP_N") as u32, global(name) as u32);
    &w.rooms[&key]
}

/// Where the room's exit in `slot` leads, as a room number on its map (0 for none).
fn exit(w: &World, name: &str, slot: usize) -> u32 {
    room(w, name).exits[slot].target.0
}

fn id(name: &str) -> u32 {
    global(name) as u32
}

/// The description's lines, joined as one paragraph.
fn desc(w: &World, name: &str) -> String {
    room(w, name)
        .desc
        .iter()
        .map(|l| l.trim())
        .filter(|l| !l.is_empty())
        .collect::<Vec<_>>()
        .join(" ")
}

#[test]
fn each_room_joins_the_one_before_and_the_one_after() {
    let w = world();
    assert_eq!(
        exit(&w, "ROAD_1", EAST),
        id("START"),
        "the first leads back to the start"
    );
    assert_eq!(exit(&w, "ROAD_1", WEST), id("ROAD_2"));
    assert_eq!(exit(&w, "ROAD_2", EAST), id("ROAD_1"));
    assert_eq!(
        exit(&w, "ROAD_2", NORTHWEST),
        id("ROAD_3"),
        "the next step's direction"
    );
    assert_eq!(
        exit(&w, "ROAD_3", SOUTHEAST),
        id("ROAD_2"),
        "back the way it came"
    );
    let last = room(&w, "ROAD_3");
    let open = last.exits.iter().filter(|e| e.target != RoomId(0)).count();
    assert_eq!(open, 1, "the last room has only its way back");
    assert_eq!(exit(&w, "ROAD_3", SOUTH), 0);
    assert_eq!(room(&w, "ROAD_2").name, "Dusty Road");
    lua::stop();
}

#[test]
fn descriptions_have_the_base_once_the_detail_and_the_exits() {
    let w = world();
    assert_eq!(
        desc(&w, "ROAD_1"),
        "A dusty road. The road runs to the east, and the west."
    );
    assert_eq!(
        desc(&w, "ROAD_2"),
        "A dusty road. Flies buzz. The road runs to the east, and the northwest."
    );
    assert_eq!(
        desc(&w, "ROAD_3"),
        "A dusty road. The road runs to the southeast."
    );
    lua::stop();
}

#[test]
fn a_road_with_no_pack_is_refused() {
    let mut w = crate::casting::world();
    let mut src = sources();
    src.push(("packs/user/pack.toml".to_string(), USER_PACK.to_string()));
    src.push((
        "packs/user/user.lua".to_string(),
        ROAD.replace("pack = 'user',", ""),
    ));
    w.script_setup = Some(Arc::new(ScriptSetup {
        sources: src,
        memory: 16 * 1024 * 1024,
        budgets: Default::default(),
        lock: IdLock::default(),
    }));
    let err = lua::define_into_world(&mut w).expect_err("no pack");
    assert!(err.contains("pack is the calling pack's name"), "{err}");
    assert!(err.contains("user.lua"), "the user pack's error: {err}");
    lua::stop();
}

#[test]
fn three_exits_take_the_crossroads_verb_and_back_is_the_opposite() {
    world();
    let host = lua::host().unwrap();
    let crossroads: String = host.global("CROSSROADS").unwrap();
    assert_eq!(
        crossroads,
        "A square. The road spreads out to the north, the east, and the south."
    );
    let ne_back: String = host.global("NE_BACK").unwrap();
    assert_eq!(ne_back, "southwest");
    lua::stop();
}
