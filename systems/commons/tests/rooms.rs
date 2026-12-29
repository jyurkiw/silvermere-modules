//! commons.rooms: a zone's rooms as a graph. Paths, branches and loops are added to it,
//! and nothing is defined until `define` walks it: each room then gets its exits both ways
//! and a description naming the exits it ended up with.

use std::sync::Arc;

use silvermere_engine::World;
use silvermere_engine::lua::{self, ScriptSetup};
use silvermere_script::IdLock;
use silvermere_types::enums::{ExitType, RoomType};
use silvermere_types::ids::{RoomId, RoomKey};
use silvermere_types::records::{ExitParams, Lock, Room};

use silvermere_engine::commands::input::execute_input;
use silvermere_engine::lua::rooms;
use silvermere_engine::movement::move_user::{move_user, set_user_location};

use crate::casting::{druid, lines};
use crate::commons::{USER_PACK, sources};

// A road west from a gate, a farm track branching north off its middle room, and the track
// looping back to the road's end.
const ROAD: &str = r#"
    local rooms = sm.require('packs.commons.commons').rooms
    local MAP = sm.id.map('road')
    sm.define.room{ id = 'start', map = MAP, name = 'Gate', desc = 'A gate.',
      exits = { west = 'road_1' } }
    local blueprint = {
      room_desc = 'A dusty road.',
      verb_list = { 'runs', 'spreads out' },
      room_exit_desc = ' The road %s to the %s.',
      room_exit_addt = ', the %s',
      room_exit_addt_final = ', and the %s',
    }
    local g = rooms.graph()
    ROAD_IDS = rooms.path(g, {
      path = { rooms.W, rooms.W, rooms.NW },
      origin = 'start',
      path_id_base = 'road_%d',
      path_map_name = 'Dusty Road',
      path_addendum_list = { [2] = 'Flies buzz.' },
      room_blueprints = blueprint,
      spawn = rooms.spawn_group{ group = 'Wanderer', minlevel = 1, maxlevel = 4, regendelay = 5 },
      path_spawn_list = { [3] = rooms.lair{ group = 'Group3', minlevel = 2, maxlevel = 6,
        maxmonsters = 3, genmonster = 5 } },
    })
    rooms.path(g, {
      path = { rooms.N, rooms.W },
      origin = 'road_2',
      path_id_base = 'track_%d',
      path_map_name = 'Farm Track',
      room_blueprints = blueprint,
    })
    rooms.link(g, 'track_2', rooms.SW, 'road_3')
    LANE_IDS = rooms.path(g, {
      path = { rooms.S, rooms.W, rooms.N },
      origin = 'road_1',
      to = 'road_2',
      path_id_base = 'lane_%d',
      path_map_name = 'Muddy Lane',
      room_blueprints = blueprint,
    })
    -- a single room in the middle of a path, by number
    FORD_IDS = rooms.path(g, {
      path = { rooms.N, rooms.N, rooms.N },
      origin = 'road_3',
      path_id_base = 'ford_%d',
      path_map_name = 'A Ford',
      room_blueprints = blueprint,
      path_room_list = { [2] = { id = 'stones', name = 'Stepping Stones', desc = 'Wet stones.' } },
      path_addendum_list = { [3] = 'Reeds sway.' },
    })
    -- the same by two paths meeting a room, the second carrying on the first's numbers
    rooms.room(g, { id = 'weir', name = 'A Weir', desc = 'Water spills over a weir.' })
    rooms.path(g, { path = { rooms.E, rooms.E }, origin = 'ford_3', to = 'weir',
      path_id_base = 'brook_%d', path_map_name = 'A Brook', room_blueprints = blueprint })
    BROOK_IDS = rooms.path(g, { path = { rooms.E }, origin = 'weir', path_id_start = 3,
      path_id_base = 'brook_%d', path_map_name = 'A Brook', room_blueprints = blueprint })
    rooms.existing(g, 'square', { map = 1, room = 2140 }, { name = 'Town Square',
      spawn = rooms.lair{ group = 7, minlevel = 1, maxlevel = 2, maxmonsters = 2 } })
    LOFT_IDS = rooms.path(g, {
      path = { rooms.U },
      origin = 'square',
      path_id_base = 'loft_%d',
      path_map_name = 'A Loft',
      room_blueprints = blueprint,
      path_handler_list = { [1] = { after_enter = function(ctx, p) LOFT_ENTERED = true end } },
    })
    NOOK_ID = rooms.side_room(g, 'loft_1', rooms.N, {
      id = 'nook', name = 'A Nook', desc = 'A rat-gnawed nook.',
      spawn = rooms.lair{ type = 'arena-spawn', monsters = { 1 }, min = 1, max = 2 },
      on = { after_enter = function(ctx, p) NOOK_ENTERED = (NOOK_ENTERED or 0) + 1 end },
    })
    rooms.room(g, { id = 'shed', name = 'A Shed', desc = 'A tumbledown shed.',
      exits = { south = 'track_2' }, maxlevel = 0 })
    UNDEFINED = rooms.graph()
    rooms.room(UNDEFINED, { id = 'nowhere', name = 'Nowhere', desc = 'Not built.' })
    rooms.define(g, { pack = 'user', map = MAP })
    MAP_N = MAP
    START, ROAD_1, ROAD_2, ROAD_3 = sm.id.room('start', MAP), sm.id.room('road_1', MAP),
      sm.id.room('road_2', MAP), sm.id.room('road_3', MAP)
    TRACK_1, TRACK_2, SHED = sm.id.room('track_1', MAP), sm.id.room('track_2', MAP),
      sm.id.room('shed', MAP)
    LANE_1, LANE_2 = sm.id.room('lane_1', MAP), sm.id.room('lane_2', MAP)
    LOFT_1, NOOK = sm.id.room('loft_1', MAP), sm.id.room('nook', MAP)
    FORD_1, STONES, FORD_3 = sm.id.room('ford_1', MAP), sm.id.room('stones', MAP),
      sm.id.room('ford_3', MAP)
    BROOK_1, WEIR, BROOK_3 = sm.id.room('brook_1', MAP), sm.id.room('weir', MAP),
      sm.id.room('brook_3', MAP)
    NE_BACK = rooms.BACK[rooms.NE]
    CROSSROADS = rooms.build_room_desc {
      room_desc = 'A square.', directions_out = { rooms.N, rooms.E, rooms.S },
      verb_list = { 'runs', 'spreads out' }, room_exit_desc = ' The road %s to the %s.',
      room_exit_addt = ', the %s', room_exit_addt_final = ', and the %s',
    }
"#;

// exit slots, as the room record keeps them
const NORTH: usize = 0;
const SOUTH: usize = 1;
const EAST: usize = 2;
const WEST: usize = 3;
const NORTHEAST: usize = 4;
const NORTHWEST: usize = 5;
const SOUTHEAST: usize = 6;
const SOUTHWEST: usize = 7;
const UP: usize = 8;
// a player's walking directions, as move_user takes them, are the same numbers
const DOWN: usize = 9;

/// A world with `script` as the user pack's file, or the defining error.
fn try_world(script: &str) -> Result<World, String> {
    let mut w = crate::casting::world();
    let mut src = sources();
    src.push(("packs/user/pack.toml".to_string(), USER_PACK.to_string()));
    src.push(("packs/user/user.lua".to_string(), script.to_string()));
    w.script_setup = Some(Arc::new(ScriptSetup {
        sources: src,
        memory: 16 * 1024 * 1024,
        budgets: Default::default(),
        lock: IdLock::default(),
    }));
    lua::define_into_world(&mut w)?;
    lua::start(&mut w).expect("the scripts start");
    Ok(w)
}

fn world() -> World {
    try_world(ROAD).expect("the road is defined")
}

/// The error defining `script` stops with.
fn refused(script: &str) -> String {
    let Err(err) = try_world(script) else {
        panic!("refused");
    };
    lua::stop();
    err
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

/// A walk, and the hooks it set off, as the event's end runs them.
fn walk(w: &mut World, who: silvermere_engine::SessionId, dir: usize) -> bool {
    let moved = move_user(w, who, dir as i16, 0);
    rooms::run_queued(w);
    moved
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
    assert_eq!(exit(&w, "ROAD_3", SOUTH), 0);
    assert_eq!(room(&w, "ROAD_2").name, "Dusty Road");
    let ids: Vec<String> = lua::host().unwrap().global("ROAD_IDS").unwrap();
    assert_eq!(ids, ["road_1", "road_2", "road_3"], "path answers its ids");
    lua::stop();
}

#[test]
fn a_branch_joins_its_origin_both_ways() {
    let w = world();
    assert_eq!(
        exit(&w, "ROAD_2", NORTH),
        id("TRACK_1"),
        "the branch leaves the road"
    );
    assert_eq!(
        exit(&w, "TRACK_1", SOUTH),
        id("ROAD_2"),
        "and leads back to it"
    );
    assert_eq!(exit(&w, "TRACK_1", WEST), id("TRACK_2"));
    assert_eq!(room(&w, "TRACK_1").name, "Farm Track");
    let junction = room(&w, "ROAD_2");
    let open = junction
        .exits
        .iter()
        .filter(|e| e.target != RoomId(0))
        .count();
    assert_eq!(
        open, 4,
        "the road's two ways, the branch and the lane's end"
    );
    lua::stop();
}

#[test]
fn a_link_closes_a_loop_both_ways() {
    let w = world();
    assert_eq!(exit(&w, "TRACK_2", SOUTHWEST), id("ROAD_3"));
    assert_eq!(
        exit(&w, "ROAD_3", NORTHEAST),
        id("TRACK_2"),
        "the way back is made"
    );
    lua::stop();
}

#[test]
fn a_path_with_an_end_joins_it_on_its_last_step() {
    let w = world();
    let ids: Vec<String> = lua::host().unwrap().global("LANE_IDS").unwrap();
    assert_eq!(ids, ["lane_1", "lane_2"], "three steps, two new rooms");
    assert_eq!(exit(&w, "ROAD_1", SOUTH), id("LANE_1"), "off the start");
    assert_eq!(exit(&w, "LANE_1", NORTH), id("ROAD_1"));
    assert_eq!(exit(&w, "LANE_1", WEST), id("LANE_2"));
    assert_eq!(
        exit(&w, "LANE_2", NORTH),
        id("ROAD_2"),
        "the last step leads into the end"
    );
    assert_eq!(
        exit(&w, "ROAD_2", SOUTH),
        id("LANE_2"),
        "and the end leads back"
    );
    lua::stop();
}

#[test]
fn a_stock_room_in_the_graph_is_changed_not_made() {
    let before = crate::casting::world();
    let stock = &before.rooms[&RoomKey::new(1, 2140)];
    let w = world();
    let square = &w.rooms[&RoomKey::new(1, 2140)];
    let loft = room(&w, "LOFT_1");
    assert_eq!(
        square.exits[UP].target.0,
        id("LOFT_1"),
        "the path leaves it"
    );
    assert_eq!(
        square.exits[UP].par1,
        global("MAP_N") as u32,
        "to the path's map"
    );
    assert_eq!(loft.exits[DOWN].target.0, 2140, "and leads back to it");
    assert_eq!(loft.exits[DOWN].par1, 1, "on the stock room's map");
    for (slot, exit) in stock.exits.iter().enumerate() {
        if slot != UP {
            assert_eq!(
                square.exits[slot].target, exit.target,
                "its own exits stay ({slot})"
            );
        }
    }
    assert_eq!(square.name, "Town Square", "fields change it");
    let ids: Vec<String> = lua::host().unwrap().global("LOFT_IDS").unwrap();
    assert_eq!(
        ids,
        ["loft_1"],
        "the stock room isn't one of the path's rooms"
    );
    lua::stop();
}

#[test]
fn a_stock_room_needs_its_map_and_number() {
    let err = refused(&ROAD.replace("{ map = 1, room = 2140 }", "'1/2140'"));
    assert!(
        err.contains("room square: the room is { map = m, room = r }, by number"),
        "{err}"
    );
    assert!(err.contains("user.lua"), "at the caller: {err}");
}

#[test]
fn a_paths_spawn_group_is_every_rooms() {
    let w = world();
    for name in ["ROAD_1", "ROAD_2"] {
        let r = room(&w, name);
        assert_eq!(
            (r.mongroup, r.minlevel, r.maxlevel, r.regendelay),
            (1, 1, 4, 5),
            "{name} spawns wanderers of index 1 to 4"
        );
        assert_eq!(r.room_type, RoomType::Normal, "{name} isn't a lair");
    }
    let track = room(&w, "TRACK_1");
    assert_eq!(track.mongroup, 0, "a path without a spawn group sets none");
    lua::stop();
}

#[test]
fn a_step_of_the_path_can_be_a_lair() {
    let w = world();
    let lair = room(&w, "ROAD_3");
    assert_eq!(lair.room_type, RoomType::Lair);
    assert_eq!(
        (
            lair.mongroup,
            lair.minlevel,
            lair.maxlevel,
            lair.maxmonsters
        ),
        (8, 2, 6, 3),
        "Group3 is monster type 8"
    );
    assert_eq!(lair.genmonster.0, 5, "the lair's own monster");
    assert_eq!(lair.regendelay, 0, "the step's lair, not the path's group");
    lua::stop();
}

#[test]
fn a_stock_room_can_become_a_lair() {
    let w = world();
    let square = &w.rooms[&RoomKey::new(1, 2140)];
    assert_eq!(square.room_type, RoomType::Lair);
    assert_eq!(
        (
            square.mongroup,
            square.minlevel,
            square.maxlevel,
            square.maxmonsters
        ),
        (7, 1, 2, 2)
    );
    lua::stop();
}

#[test]
fn a_spawn_group_is_checked() {
    for (bad, says) in [
        (
            "rooms.lair{ group = 'Group3', minlevel = 2, maxlevel = 6, genmonster = 5 }",
            "commons.rooms.lair: maxmonsters is a whole number from 1 to 15: not nil",
        ),
        (
            "rooms.lair{ group = 'Group31', minlevel = 2, maxlevel = 6, maxmonsters = 3 }",
            "group is a monster type, by name ('Wanderer', 'Group3') or number: not Group31",
        ),
        (
            "rooms.lair{ group = 'Group3', minlevel = 2, maxmonsters = 3 }",
            "give minlevel and maxlevel together, or neither",
        ),
        (
            "rooms.lair{ group = 'Group3', minlevel = 7, maxlevel = 6, maxmonsters = 3 }",
            "minlevel 7 is above maxlevel 6",
        ),
        (
            "rooms.lair{ group = 'Group3', minlevel = 2, maxlevel = 6, maxmonsters = 16 }",
            "maxmonsters is a whole number from 1 to 15: not 16",
        ),
        (
            "rooms.lair{ group = 'Group3', minlevel = 2, maxlevel = 6, size = 3 }",
            "size is not a field of a spawn group",
        ),
        (
            "rooms.lair{ group = 'Group3', maxmonsters = 2, genmonster = 5, 6 }",
            "commons.rooms.lair: genmonster is one monster; for several, use type = 'arena-spawn' with monsters = { ... } and max = n",
        ),
        (
            "rooms.lair{ group = 'Group3', maxmonsters = 2, 5, 6 }",
            "commons.rooms.lair: genmonster is one monster; for several, use type = 'arena-spawn' with monsters = { ... } and max = n",
        ),
        (
            "rooms.lair{ group = 'Group3', maxmonsters = 2, genmonster = { 5, 6 } }",
            "commons.rooms.lair: genmonster is one monster; for several, use type = 'arena-spawn' with monsters = { ... } and max = n",
        ),
        (
            "rooms.lair{ group = 'Group3', maxmonsters = 2, monsters = { 5, 6 } }",
            "commons.rooms.lair: genmonster is one monster; for several, use type = 'arena-spawn' with monsters = { ... } and max = n",
        ),
        (
            "rooms.spawn_group{ group = 'Group3', genmonster = { 5, 6 } }",
            "commons.rooms.spawn_group: genmonster is one monster; for several, use rooms.lair{ type = 'arena-spawn', ... } with monsters = { ... } and max = n",
        ),
        (
            "{ mongroup = 8 }",
            "room road_3: spawn is rooms.spawn_group{...} or rooms.lair{...}",
        ),
    ] {
        let script = ROAD.replace(
            "rooms.lair{ group = 'Group3', minlevel = 2, maxlevel = 6,\n        maxmonsters = 3, genmonster = 5 }",
            bad,
        );
        let err = refused(&script);
        assert!(err.contains(says), "{bad}: {err}");
        assert!(err.contains("user.lua"), "at the caller: {err}");
    }
}

// An arena-spawn lair is filled by script, in a room of any type: a shop with its keeper. A stock lair is a type.
#[test]
fn only_an_arena_spawn_lair_goes_beside_a_room_type() {
    let shed = |spawn: &str| {
        ROAD.replace(
            "exits = { south = 'track_2' }, maxlevel = 0 })",
            &format!(
                "exits = {{ south = 'track_2' }}, room_type = 'Shop',\n      spawn = rooms.lair{{ {spawn} }} }})"
            ),
        )
    };
    let err = refused(&shed(
        "group = 1, minlevel = 1, maxlevel = 2, maxmonsters = 2",
    ));
    assert!(
        err.contains("room shed: give spawn or room_type, not both"),
        "{err}"
    );
    let w = try_world(&shed("type = 'arena-spawn', monsters = { 1 }, max = 1"))
        .expect("the shed is a shop");
    let shed = w.rooms.values().find(|r| r.name == "A Shed").unwrap();
    assert_eq!(shed.room_type, RoomType::Shop);
    silvermere_engine::lua::stop();
}

#[test]
fn spawn_and_the_fields_it_sets_are_refused_together() {
    let err = refused(&ROAD.replace(
        "exits = { south = 'track_2' }, maxlevel = 0 })",
        "exits = { south = 'track_2' }, maxlevel = 0,\n      spawn = rooms.spawn_group{ group = 1, minlevel = 1, maxlevel = 2 } })",
    ));
    assert!(
        err.contains("room shed: give spawn or maxlevel, not both"),
        "{err}"
    );
    assert!(err.contains("user.lua"), "at the caller: {err}");
}

#[test]
fn a_side_room_joins_the_room_it_leads_off_both_ways() {
    let w = world();
    assert_eq!(exit(&w, "LOFT_1", NORTH), id("NOOK"), "the way in");
    assert_eq!(exit(&w, "NOOK", SOUTH), id("LOFT_1"), "the way back");
    let nook = room(&w, "NOOK");
    assert_eq!(nook.name, "A Nook");
    let open = nook.exits.iter().filter(|e| e.target != RoomId(0)).count();
    assert_eq!(open, 1, "only its way back");
    let name: String = lua::host().unwrap().global("NOOK_ID").unwrap();
    assert_eq!(name, "nook", "side_room answers its id");
    lua::stop();
}

#[test]
fn an_arena_spawn_lair_fills_to_one_a_player_on_its_ticks() {
    let mut w = world();
    let nook = room(&w, "NOOK");
    assert_eq!(
        (nook.minlevel, nook.maxlevel, nook.maxmonsters),
        (0, 0, 2),
        "no stock spawns, room for max"
    );
    assert_eq!(nook.room_type, RoomType::Normal, "not a stock lair");
    let key = RoomKey::new(global("MAP_N") as u32, id("NOOK"));
    let who = druid(&mut w, "Ayla", 5);
    assert!(move_user(&mut w, who, UP as i16, 0), "up into the loft");
    assert!(
        move_user(&mut w, who, NORTH as i16, 0),
        "north into the nook"
    );
    assert_eq!(w.session(who).unwrap().room_key().unwrap(), key);
    for _ in 0..3 {
        rooms::tick(&mut w);
    }
    let wild: Vec<_> = w.room_state[&key]
        .monsters
        .iter()
        .filter(|m| m.0 != 0)
        .collect();
    assert_eq!(wild.len(), 1, "one player: min 1");
    lua::stop();
}

#[test]
fn a_den_fills_as_a_player_walks_in() {
    let arena = "rooms.lair{ type = 'arena-spawn', monsters = { 1 }, min = 1, max = 2 }";
    let den =
        "rooms.lair{ type = 'den', monsters = { 1 }, count = { [2] = 1, [3] = 1 }, delay = 5 }";
    let mut w = try_world(&ROAD.replace(arena, den)).expect("the pack loads");
    let nook = room(&w, "NOOK");
    assert_eq!((nook.minlevel, nook.maxlevel, nook.maxmonsters), (0, 0, 3));
    let key = RoomKey::new(global("MAP_N") as u32, id("NOOK"));
    let who = druid(&mut w, "Ayla", 5);
    assert!(walk(&mut w, who, UP));
    crate::casting::lines(&mut w, who);
    assert!(walk(&mut w, who, NORTH));
    // the room as it's shown on the way in has them, and nobody "arrives" after it
    let seen = crate::casting::lines(&mut w, who).join("\n");
    assert!(seen.contains("Also here:"), "{seen}");
    rooms::run_queued(&mut w);
    let after = crate::casting::lines(&mut w, who).join("\n");
    assert_eq!(after, "", "all said before");
    let here = w.room_state[&key].monsters;
    let n = here.iter().filter(|m| m.0 != 0).count();
    assert!(
        (2..=3).contains(&n),
        "there already, with no round gone by: {n}"
    );
    lua::stop();
    let bad = den.replace("count =", "max = 3, count =");
    let err = try_world(&ROAD.replace(arena, &bad)).err().unwrap();
    assert!(err.contains("max is not a field of a den"), "{err}");
}

#[test]
fn an_arena_spawn_lairs_regendelay_is_the_rooms_and_holds_its_spawns() {
    let arena = "rooms.lair{ type = 'arena-spawn', monsters = { 1 }, min = 1, max = 2 }";
    let mut w = try_world(&ROAD.replace(
        arena,
        "rooms.lair{ type = 'arena-spawn', monsters = { 1 }, min = 1, max = 2, regendelay = 5 }",
    ))
    .expect("the pack loads");
    assert_eq!(room(&w, "NOOK").regendelay, 5, "the room's own delay");
    let key = RoomKey::new(global("MAP_N") as u32, id("NOOK"));
    // a kill at minute 100: the room waits its 5 minutes before it spawns again
    (w.boot_minute, w.minute) = (0, 102);
    w.room_state.get_mut(&key).unwrap().lastkill = 100;
    let who = druid(&mut w, "Ayla", 5);
    assert!(walk(&mut w, who, UP));
    assert!(walk(&mut w, who, NORTH));
    let wild = |w: &World| {
        w.room_state[&key]
            .monsters
            .iter()
            .filter(|m| m.0 != 0)
            .count()
    };
    for _ in 0..3 {
        rooms::tick(&mut w);
    }
    assert_eq!(wild(&w), 0, "held back by the delay");
    w.minute = 106;
    rooms::tick(&mut w);
    assert_eq!(wild(&w), 1, "and spawns once it's waited out");
    lua::stop();
}

#[test]
fn a_rooms_commands_are_checked() {
    let nook = "id = 'nook', name = 'A Nook',";
    let ok = "ways = { east = { to = { map = 1, room = 1 }, you = 'You go.' } }";
    for (commands, says) in [
        ("commands = 'jump'", "room nook: commands is a table"),
        ("commands = { ['2up'] = { ", "2up is not a command word"),
        ("commands = { jump = {} }", "commands.jump needs ways"),
        (
            "commands = { jump = { WAYS, sound = 'x' } }",
            "commands.jump.sound is not a field of a command (ways, usage, min)",
        ),
        (
            "commands = { jump = { WAYS, min = 5 } }",
            "commands.jump.min is a whole number from 1 to 4",
        ),
        (
            "commands = { jump = { ways = { east = { to = { map = 1, room = 1 } } } } }",
            "commands.jump.ways.east.you is the player's line, or a list of lines",
        ),
        (
            "commands = { jump = { ways = { east = { to = {}, you = 'x' } } } }",
            "commands.jump.ways.east.to is a room, or a list of rooms with weights",
        ),
        (
            "commands = { jump = { ways = { east = { to = { { map = 1, room = 1, weight = 0 } }, you = 'x' } } } }",
            "commands.jump.ways.east.to[1]: weight is a whole number, 1 or more",
        ),
        (
            "commands = { peer = { ways = { crack = { you = 'x', arrive = 'y' } } } }",
            "commands.peer.ways.crack.arrive is the room reached's line: give `to`",
        ),
        (
            "commands = { peer = { ways = { crack = { you = 'x', damage = { 1, 2 } } } } }",
            "commands.peer.ways.crack: land and damage come with `to`",
        ),
        (
            "commands = { jump = { ways = { east = { to = { map = 1, room = 1 }, you = 'x', damage = { 3, 2 } } } } }",
            "commands.jump.ways.east.damage is { least, most }, whole numbers from 1",
        ),
        (
            "commands = { peer = { ways = { crack = { you = {} } } } }",
            "commands.peer.ways.crack.you is the player's line, or a list of lines",
        ),
        (
            "commands = { jump = { ways = { east = { to = { map = 1, room = 1 }, you = 'x', smell = 'y' } } } }",
            "commands.jump.ways.east.smell is not a field of a way (to, you, room, arrive, land, damage)",
        ),
    ] {
        let commands = commands.replace("WAYS", ok);
        // a table cut short above is closed here, so only the checked mistake is wrong
        let commands = if commands.ends_with("{ ") {
            format!("{commands}{ok} }} }}")
        } else {
            commands
        };
        let err = refused(&ROAD.replace(nook, &format!("{nook} {commands},")));
        assert!(err.contains(says), "{commands}: {err}");
        assert!(err.contains("user.lua"), "at the caller: {err}");
    }
    let err = refused(&ROAD.replace(
        nook,
        &format!("{nook} commands = {{ jump = {{ ways = {{ east = {{ to = 'nowhere', you = 'x' }} }} }} }},"),
    ));
    assert!(
        err.contains("room nook: a command leads to nowhere, which is not in the graph"),
        "{err}"
    );
}

#[test]
fn a_command_takes_the_player_to_a_room_of_the_graph_by_name() {
    let nook = "id = 'nook', name = 'A Nook',";
    let mut w = try_world(&ROAD.replace(
        nook,
        &format!(
            "{nook} commands = {{ squeeze = {{ usage = 'Squeeze where?', ways = {{ down = {{ to = 'loft_1', you = 'You squeeze down.', room = '%s squeezes away.' }} }} }} }},"
        ),
    ))
    .expect("the pack loads");
    let who = druid(&mut w, "Ayla", 5);
    assert!(walk(&mut w, who, UP));
    assert!(walk(&mut w, who, NORTH));
    let nook_key = w.session(who).unwrap().room_key().unwrap();
    execute_input(&mut w, who, "squeeze", false);
    assert_eq!(
        w.session(who).unwrap().room_key().unwrap(),
        nook_key,
        "no way given"
    );
    execute_input(&mut w, who, "squeeze d", false);
    assert_eq!(
        w.session(who).unwrap().room_key().unwrap(),
        RoomKey::new(global("MAP_N") as u32, id("LOFT_1")),
        "the short name of a direction way works too"
    );
    lua::stop();
}

#[test]
fn a_way_with_no_room_only_tells() {
    let nook = "id = 'nook', name = 'A Nook',";
    let mut w = try_world(&ROAD.replace(
        nook,
        &format!(
            "{nook} commands = {{ peer = {{ ways = {{ crack = {{ you = {{ 'Through the crack you see', 'a dusty lane.' }}, room = '%s peers through a crack.' }} }} }} }},"
        ),
    ))
    .expect("the pack loads");
    let ayla = druid(&mut w, "Ayla", 5);
    assert!(walk(&mut w, ayla, UP));
    assert!(walk(&mut w, ayla, NORTH));
    let nook_key = w.session(ayla).unwrap().room_key().unwrap();
    let bryn = druid(&mut w, "Bryn", 5);
    set_user_location(&mut w, bryn, nook_key, true);
    lines(&mut w, ayla);
    lines(&mut w, bryn);
    execute_input(&mut w, ayla, "peer crack", false);
    assert_eq!(
        w.session(ayla).unwrap().room_key().unwrap(),
        nook_key,
        "nobody moves"
    );
    let seen = lines(&mut w, ayla);
    let at = seen
        .iter()
        .position(|l| l.contains("Through the crack you see"))
        .unwrap_or_else(|| panic!("{seen:?}"));
    assert!(
        seen[at + 1].contains("a dusty lane."),
        "a line at a time: {seen:?}"
    );
    let seen = lines(&mut w, bryn).join(" ");
    assert!(seen.contains("Ayla peers through a crack."), "{seen}");
    lua::stop();
}

#[test]
fn a_rooms_own_hooks_come_from_its_spec_or_its_paths_handler_list() {
    let mut w = world();
    let who = druid(&mut w, "Ayla", 5);
    assert!(walk(&mut w, who, UP));
    let host = lua::host().unwrap();
    let loft: Option<bool> = host.global("LOFT_ENTERED").unwrap();
    assert_eq!(
        loft,
        Some(true),
        "path_handler_list[1] is loft_1's after_enter"
    );
    assert!(walk(&mut w, who, NORTH));
    let nook: Option<i64> = host.global("NOOK_ENTERED").unwrap();
    assert_eq!(nook, Some(1), "the side room's on.after_enter");
    lua::stop();
}

#[test]
fn a_side_room_through_an_exit_in_use_is_refused() {
    let err = refused(&ROAD.replace(
        "NOOK_ID = rooms.side_room(g, 'loft_1', rooms.N,",
        "NOOK_ID = rooms.side_room(g, 'road_2', rooms.N,",
    ));
    assert!(
        err.contains("commons.rooms.side_room: room road_2 already has an exit north"),
        "{err}"
    );
    assert!(err.contains("user.lua"), "at the caller: {err}");
    let err = refused(&ROAD.replace(
        "id = 'nook', name = 'A Nook',",
        "id = 'nook', exits = { south = 'road_1' }, name = 'A Nook',",
    ));
    assert!(
        err.contains("room nook: its way back, south, is made for it"),
        "{err}"
    );
}

#[test]
fn lair_types_and_handlers_are_checked() {
    let arena = "rooms.lair{ type = 'arena-spawn', monsters = { 1 }, min = 1, max = 2 }";
    for (bad, says) in [
        (
            "rooms.lair{ type = 'arena', monsters = { 1 }, min = 1, max = 2 }",
            "commons.rooms.lair: type is 'basic', 'budget', 'arena-spawn' or 'den': not arena",
        ),
        (
            "rooms.lair{ type = 'arena-spawn', 1, 2, max = 2 }",
            "commons.rooms.lair: an arena-spawn lair takes its monsters as a list: monsters = { ... }",
        ),
        (
            "rooms.lair{ type = 'arena-spawn', genmonster = 1, max = 2 }",
            "commons.rooms.lair: an arena-spawn lair takes its monsters as a list: monsters = { ... }",
        ),
        (
            "rooms.lair{ type = 'arena-spawn', min = 1, max = 2 }",
            "arena-spawn: monsters is a list of monster numbers",
        ),
        (
            "rooms.lair{ type = 'arena-spawn', monsters = { 1 }, min = 1, max = 2, maxmonsters = 2 }",
            "maxmonsters is not a field of an arena-spawn lair",
        ),
        (
            "rooms.lair{ type = 'arena-spawn', monsters = { 1 }, min = 3, max = 2 }",
            "arena-spawn: min is a whole number from 0 to max",
        ),
        (
            "rooms.lair{ type = 'arena-spawn', monsters = { 1 }, max = 16 }",
            "arena-spawn: max is at most 15: not 16",
        ),
        (
            "rooms.lair{ type = 'arena-spawn', monsters = { 1 }, min = 1, max = 2, regendelay = 0 }",
            "arena-spawn: regendelay is a whole number of minutes, 1 or more: not 0",
        ),
        (
            "rooms.lair{ type = 'arena-spawn', monsters = { 1 }, min = 1, max = 2, regendelay = 5, delay = false }",
            "arena-spawn: regendelay waits after a kill, so it needs delay",
        ),
    ] {
        let err = refused(&ROAD.replace(arena, bad));
        assert!(err.contains(says), "{bad}: {err}");
        assert!(err.contains("user.lua"), "at the caller: {err}");
    }
    let err = refused(&ROAD.replace("path_handler_list = { [1] =", "path_handler_list = { [9] ="));
    assert!(
        err.contains("path_handler_list[9]: the path has no room 9"),
        "{err}"
    );
    let err = refused(&ROAD.replace(
        "on = { after_enter = function(ctx, p) NOOK_ENTERED",
        "on = { after_enter = 'nope', x = function(ctx, p) NOOK_ENTERED",
    ));
    assert!(
        err.contains("room nook: on.after_enter is a function"),
        "{err}"
    );
}

#[test]
fn a_single_room_takes_its_place_in_the_middle_of_a_path() {
    let w = world();
    let ids: Vec<String> = lua::host().unwrap().global("FORD_IDS").unwrap();
    assert_eq!(ids, ["ford_1", "stones", "ford_3"], "no ford_2");
    assert_eq!(exit(&w, "ROAD_3", NORTH), id("FORD_1"));
    assert_eq!(
        exit(&w, "FORD_1", NORTH),
        id("STONES"),
        "the path runs into it"
    );
    assert_eq!(exit(&w, "STONES", SOUTH), id("FORD_1"));
    assert_eq!(exit(&w, "STONES", NORTH), id("FORD_3"), "and on out of it");
    assert_eq!(exit(&w, "FORD_3", SOUTH), id("STONES"));
    let stones = room(&w, "STONES");
    assert_eq!(
        stones.name, "Stepping Stones",
        "its own name, not the path's"
    );
    assert_eq!(desc(&w, "STONES"), "Wet stones.", "its own description");
    assert_eq!(room(&w, "FORD_3").name, "A Ford");
    assert!(
        desc(&w, "FORD_3").contains("Reeds sway."),
        "room 3's addendum"
    );
    lua::stop();
}

#[test]
fn two_paths_meet_a_single_room_and_carry_on_its_numbers() {
    let w = world();
    assert_eq!(
        exit(&w, "BROOK_1", EAST),
        id("WEIR"),
        "the first path ends in it"
    );
    assert_eq!(exit(&w, "WEIR", WEST), id("BROOK_1"));
    assert_eq!(
        exit(&w, "WEIR", EAST),
        id("BROOK_3"),
        "the second starts from it"
    );
    assert_eq!(exit(&w, "BROOK_3", WEST), id("WEIR"));
    let ids: Vec<String> = lua::host().unwrap().global("BROOK_IDS").unwrap();
    assert_eq!(ids, ["brook_3"], "path_id_start carries the numbering on");
    assert_eq!(room(&w, "WEIR").name, "A Weir");
    lua::stop();
}

#[test]
fn a_list_naming_a_single_room_is_refused() {
    for (list, says) in [
        (
            "path_addendum_list = { [2] = 'Splash.', [3] = 'Reeds sway.' },",
            "path_addendum_list[2]: room 2 is the single room stones, which takes only its own spec",
        ),
        (
            "path_addendum_list = { [3] = 'Reeds sway.' }, path_spawn_list = { [2] = rooms.spawn_group{ group = 1 } },",
            "path_spawn_list[2]: room 2 is the single room stones",
        ),
        (
            "path_addendum_list = { [3] = 'Reeds sway.' }, path_handler_list = { [2] = { tick = function() end } },",
            "path_handler_list[2]: room 2 is the single room stones",
        ),
    ] {
        let err = refused(&ROAD.replace("path_addendum_list = { [3] = 'Reeds sway.' },", list));
        assert!(err.contains(says), "{list}: {err}");
        assert!(err.contains("user.lua"), "at the caller: {err}");
    }
}

#[test]
fn path_numbers_and_single_rooms_are_checked() {
    for (from, to, says) in [
        (
            "path_room_list = { [2] = { id = 'stones',",
            "path_room_list = { [2] = { ",
            "path_room_list[2] is a room spec with its own id",
        ),
        (
            "path_room_list = { [2] =",
            "path_room_list = { [4] =",
            "path_room_list[4]: the path has no room 4 (its rooms are 1 to 3)",
        ),
        (
            "origin = 'weir', path_id_start = 3,",
            "origin = 'weir', path_id_start = 0,",
            "path_id_start is a whole number, 1 or more: not 0",
        ),
        (
            "origin = 'weir', path_id_start = 3,",
            "origin = 'weir', path_id_start = 3, path_addendum_list = { [1] = 'x' },",
            "path_addendum_list[1]: the path has no room 1 (its rooms are 3 to 3)",
        ),
    ] {
        let err = refused(&ROAD.replace(from, to));
        assert!(err.contains(says), "{to}: {err}");
    }
}

#[test]
fn a_room_of_its_own_keeps_its_one_way_exits() {
    let w = world();
    assert_eq!(exit(&w, "SHED", SOUTH), id("TRACK_2"));
    assert_eq!(
        exit(&w, "TRACK_2", NORTH),
        0,
        "a room's own exits are one way"
    );
    assert_eq!(room(&w, "SHED").name, "A Shed");
    lua::stop();
}

#[test]
fn nothing_is_defined_until_define() {
    let w = world();
    assert!(
        !w.rooms.values().any(|r| r.name == "Nowhere"),
        "a graph never given to define makes no rooms"
    );
    lua::stop();
}

#[test]
fn descriptions_name_the_exits_each_room_ends_up_with() {
    let w = world();
    assert_eq!(
        desc(&w, "ROAD_1"),
        "A dusty road. The road spreads out to the east, the west, and the south."
    );
    assert_eq!(
        desc(&w, "ROAD_2"),
        "A dusty road. Flies buzz. The road spreads out to the east, the northwest, the north, and the south.",
        "the junction names the branch too, with the crossroads verb"
    );
    assert_eq!(
        desc(&w, "ROAD_3"),
        "A dusty road. The road spreads out to the southeast, the northeast, and the north.",
        "the loop's end names the link, and the ford leaving it"
    );
    assert_eq!(
        desc(&w, "TRACK_1"),
        "A dusty road. The road runs to the south, and the west.",
        "the way back first"
    );
    lua::stop();
}

#[test]
fn define_needs_the_pack() {
    let err = refused(&ROAD.replace("pack = 'user', ", ""));
    assert!(err.contains("pack is the calling pack's name"), "{err}");
    assert!(err.contains("user.lua"), "the user pack's error: {err}");
}

#[test]
fn two_rooms_through_one_exit_are_refused() {
    let err = refused(&ROAD.replace(
        "rooms.link(g, 'track_2', rooms.SW, 'road_3')",
        "rooms.link(g, 'track_2', rooms.SW, 'road_3') rooms.link(g, 'track_2', rooms.SW, 'road_1')",
    ));
    assert!(
        err.contains("room track_2 already has an exit southwest"),
        "{err}"
    );
    assert!(err.contains("user.lua"), "at the caller: {err}");
}

#[test]
fn a_room_id_twice_is_refused() {
    let err = refused(&ROAD.replace(
        "rooms.room(g, { id = 'shed'",
        "rooms.room(g, { id = 'track_1', name = 'x', desc = 'x' }) rooms.room(g, { id = 'shed'",
    ));
    assert!(err.contains("there is already a room track_1"), "{err}");
    assert!(err.contains("user.lua"), "at the caller: {err}");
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

/// A keep of doors: a locked gate and a hard door along a path, a door down to a cellar off
/// the yard, and an open door north to a shed.
const KEEP: &str = r#"
    local rooms = sm.require('packs.commons.commons').rooms
    local MAP = sm.id.map('keep')
    local g = rooms.graph()
    rooms.room(g, { id = 'yard', name = 'Yard', desc = 'A yard.' })
    rooms.path(g, {
      path = { rooms.E, rooms.E },
      origin = 'yard',
      path_id_base = 'hall_%d',
      path_map_name = 'Hall',
      room_blueprints = { room_desc = 'A hall.', verb_list = { 'leads' },
        room_exit_desc = ' It %s %s.', room_exit_addt = ', %s', room_exit_addt_final = ' and %s' },
      path_exit_list = {
        [1] = rooms.door{ gate = true, lock = 'locked' },
        [2] = rooms.door{ lock = 'locked', bonus = -250, open_steps = 1 },
      },
    })
    rooms.side_room(g, 'yard', rooms.D, { id = 'cellar', name = 'Cellar', desc = 'A cellar.',
      via = rooms.door{} })
    rooms.room(g, { id = 'shed', name = 'Shed', desc = 'A shed.' })
    rooms.link(g, 'yard', rooms.N, 'shed', { exit = rooms.door{ lock = 'open' } })
    rooms.define(g, { pack = 'user', map = MAP })
    KEEP_MAP = MAP
    YARD, SHED = sm.id.room('yard', MAP), sm.id.room('shed', MAP)
    HALL_1, HALL_2 = sm.id.room('hall_1', MAP), sm.id.room('hall_2', MAP)
    CELLAR = sm.id.room('cellar', MAP)
"#;

/// A room of the keep, by the global its number is in.
fn keep_room(w: &World, name: &str) -> Room {
    let host = lua::host().unwrap();
    let map = host.global::<i64>("KEEP_MAP").unwrap() as u32;
    let n = host.global::<i64>(name).unwrap() as u32;
    w.room(RoomKey::new(map, n)).unwrap().clone()
}

/// A door's type and settings, as the room's record has them.
fn door(r: &Room, slot: usize) -> (ExitType, Lock, i16, i32) {
    let e = &r.exits[slot];
    match e.params() {
        ExitParams::Door(d) | ExitParams::Gate(d) => (e.kind, d.lock, d.bonus, d.open_steps),
        other => panic!("{} exit {slot} is no door: {other:?}", r.name),
    }
}

#[test]
fn a_door_is_the_same_door_from_both_rooms() {
    let w = try_world(KEEP).expect("the keep is defined");
    let (yard, hall_1, hall_2) = (
        keep_room(&w, "YARD"),
        keep_room(&w, "HALL_1"),
        keep_room(&w, "HALL_2"),
    );
    // the gate at 1/1 east: a Gate, locked, no bonus, no key; from both sides
    let gate = (ExitType::Gate, Lock::Locked, 0, 0);
    assert_eq!(door(&yard, EAST), gate);
    assert_eq!(door(&hall_1, WEST), gate, "the way back is the same gate");
    // the door at 9/724 east: locked, a bonus of -250, open a step
    let hard = (ExitType::Door, Lock::Locked, -250, 1);
    assert_eq!(door(&hall_1, EAST), hard);
    assert_eq!(door(&hall_2, WEST), hard);
    // a side room's `via`, and a link's `exit`
    let cellar = keep_room(&w, "CELLAR");
    assert_eq!(
        door(&yard, DOWN),
        (ExitType::Door, Lock::Closed, 0, 0),
        "closed when left out"
    );
    assert_eq!(door(&cellar, UP), (ExitType::Door, Lock::Closed, 0, 0));
    let shed = keep_room(&w, "SHED");
    assert_eq!(door(&yard, NORTH), (ExitType::Door, Lock::Open, 0, 0));
    assert_eq!(door(&shed, SOUTH), (ExitType::Door, Lock::Open, 0, 0));
    lua::stop();
}

#[test]
fn closing_a_door_closes_it_on_both_sides() {
    let mut w = try_world(KEEP).expect("the keep is defined");
    let map = lua::host().unwrap().global::<i64>("KEEP_MAP").unwrap() as u32;
    let yard = RoomKey::new(
        map,
        lua::host().unwrap().global::<i64>("YARD").unwrap() as u32,
    );
    let shed = RoomKey::new(
        map,
        lua::host().unwrap().global::<i64>("SHED").unwrap() as u32,
    );
    let ayla = druid(&mut w, "Ayla", 5);
    set_user_location(&mut w, ayla, yard, true);
    let bryn = druid(&mut w, "Bryn", 5);
    set_user_location(&mut w, bryn, shed, true);
    execute_input(&mut w, ayla, "close north", false);
    assert!(
        !move_user(&mut w, bryn, SOUTH as i16, 0),
        "shut from the shed's side too"
    );
    assert!(
        !move_user(&mut w, ayla, NORTH as i16, 0),
        "and from the yard's"
    );
    lua::stop();
}

#[test]
fn doors_are_checked() {
    for (from, to, says) in [
        (
            "rooms.door{ lock = 'open' }",
            "rooms.door{ lock = 'ajar' }",
            "commons.rooms.door: lock is 'open', 'closed' or 'locked': not ajar",
        ),
        (
            "rooms.door{ lock = 'open' }",
            "rooms.door{ lock = 'open', hinges = 2 }",
            "hinges is not a field of a door (gate, lock, bonus, open_steps, key)",
        ),
        (
            "rooms.door{ lock = 'open' }",
            "rooms.door{ lock = 'locked', bonus = 10 }",
            "a door with a bonus above 0 never locks",
        ),
        (
            "rooms.door{ lock = 'open' }",
            "rooms.door{ open_steps = -1 }",
            "open_steps is a whole number, 0 or more: not -1",
        ),
        (
            "{ exit = rooms.door{ lock = 'open' } }",
            "{ exit = rooms.door{ lock = 'open' }, one_way = true }",
            "a door from yard north is one door seen from both rooms",
        ),
        (
            "{ exit = rooms.door{ lock = 'open' } }",
            "{ exit = 'door' }",
            "exit is an exit builder's: rooms.door{ ... }",
        ),
        (
            "[2] = rooms.door{ lock = 'locked', bonus = -250, open_steps = 1 },",
            "[3] = rooms.door{},",
            "path_exit_list[3]: the path has no exit into room 3 (its rooms are 1 to 2)",
        ),
        (
            "origin = 'yard',",
            "origin = { map = 1, room = 1 },",
            "path_exit_list[1]: a door into the first room joins it to origin, so origin must be a room of the graph",
        ),
    ] {
        let err = refused(&KEEP.replace(from, to));
        assert!(err.contains(says), "{to}: {err}");
        assert!(err.contains("user.lua"), "at the caller: {err}");
    }
    // a link to a room outside the graph can't be a door: the far side isn't the graph's
    let err = refused(&KEEP.replace(
        "rooms.link(g, 'yard', rooms.N, 'shed',",
        "rooms.link(g, 'yard', rooms.N, { map = 1, room = 1 },",
    ));
    assert!(err.contains("is one door seen from both rooms"), "{err}");
}

/// A wood with the Darkwood's GO PATH (1/1398): a command exit from the clearing southwest to a
/// camp, a plain way back; and a hollow off the clearing with words both ways.
const WOOD: &str = r#"
    local rooms = sm.require('packs.commons.commons').rooms
    local MAP = sm.id.map('wood')
    local g = rooms.graph()
    rooms.path(g, {
      path = { rooms.N, rooms.N },
      path_id_base = 'clearing_%d',
      path_map_name = 'Clearing',
      room_blueprints = { room_desc = 'Trees all around.', verb_list = { 'leads' },
        room_exit_desc = ' A trail %s %s.', room_exit_addt = ', %s', room_exit_addt_final = ' and %s' },
    })
    rooms.room(g, { id = 'camp', name = 'Camp', desc = 'A camp.' })
    rooms.link(g, 'clearing_1', rooms.SW, 'camp', { exit = rooms.command_exit{
      words = { 'go path', 'enter path', 'walk path' },
      you = 'You push through the dense foliage, and walk onto a small path.',
      leave = '%s shoves aside the foliage, and disappears among the trees.',
      arrive = 'You hear a loud crashing sound, and %s appears through the trees!' } })
    rooms.side_room(g, 'clearing_2', rooms.E, { id = 'hollow', name = 'Hollow', desc = 'A hollow.',
      via = rooms.command_exit{ words = 'crawl in', you = 'You crawl in.', leave = '%s crawls in.',
        arrive = '%s crawls in.',
        back = rooms.command_exit{ words = 'crawl out', you = 'You crawl out.',
          leave = '%s crawls out.', arrive = '%s crawls out.' } } })
    rooms.define(g, { pack = 'user', map = MAP })
    WOOD_MAP = MAP
    CLEARING_1, CLEARING_2 = sm.id.room('clearing_1', MAP), sm.id.room('clearing_2', MAP)
    CAMP, HOLLOW = sm.id.room('camp', MAP), sm.id.room('hollow', MAP)
"#;

fn wood_key(name: &str) -> RoomKey {
    let host = lua::host().unwrap();
    let map = host.global::<i64>("WOOD_MAP").unwrap() as u32;
    RoomKey::new(map, host.global::<i64>(name).unwrap() as u32)
}

/// A Text exit's words and its way-through lines, as the room's record has them.
fn text_exit(w: &World, key: RoomKey, slot: usize) -> ([String; 3], [String; 3]) {
    let e = &w.room(key).unwrap().exits[slot];
    assert_eq!(e.kind, ExitType::Text, "exit {slot} of {key:?}");
    let ExitParams::Text(t) = e.params() else {
        panic!("no text exit")
    };
    let texts = |n| w.messages[&n].msgs.clone();
    (texts(t.words), texts(t.message))
}

#[test]
fn a_command_exit_is_a_text_exit_with_its_words_and_lines() {
    let w = try_world(WOOD).expect("the wood is defined");
    let (words, way) = text_exit(&w, wood_key("CLEARING_1"), SOUTHWEST);
    assert_eq!(words, ["go path", "enter path", "walk path"]);
    assert_eq!(
        way[1],
        "%s shoves aside the foliage, and disappears among the trees."
    );
    // the way back is plain, and listed
    let camp = w.room(wood_key("CAMP")).unwrap();
    assert_eq!(camp.exits[NORTHEAST].kind, ExitType::Normal);
    // the clearing's exits sentence leaves the path out
    let desc = w.room(wood_key("CLEARING_1")).unwrap().desc.join(" ");
    assert!(desc.contains("A trail leads north."), "{desc}");
    assert!(!desc.contains("southwest"), "{desc}");
    // a side room's `via`, with words of its own both ways: one word is enough
    let (words, _) = text_exit(&w, wood_key("CLEARING_2"), EAST);
    assert_eq!(words, ["crawl in", "", ""]);
    let (words, _) = text_exit(&w, wood_key("HOLLOW"), WEST);
    assert_eq!(words, ["crawl out", "", ""]);
    lua::stop();
}

#[test]
fn a_hidden_exit_is_found_by_searching_and_leads_back_plainly() {
    let hidden = "rooms.hidden_exit{ bonus = -10, on = { before_search = function() SEARCHED = true return true end } }";
    let i = WOOD.find("exit = rooms.command_exit{").unwrap();
    let start = i + "exit = ".len();
    let end = start + WOOD[start..].find("} })").unwrap() + 1;
    let wood = format!("{}{hidden}{}", &WOOD[..start], &WOOD[end..]);
    let mut w = try_world(&wood).expect("the wood is defined");
    let (clearing, camp) = (wood_key("CLEARING_1"), wood_key("CAMP"));
    assert_eq!(
        w.room(clearing).unwrap().exits[SOUTHWEST].kind,
        ExitType::Hidden
    );
    assert_eq!(
        w.exit_search_bonus[&(clearing, SOUTHWEST as u8)],
        -10,
        "harder to find"
    );
    assert_eq!(
        w.room(camp).unwrap().exits[NORTHEAST].kind,
        ExitType::Normal
    );
    let desc = w.room(clearing).unwrap().desc.join(" ");
    assert!(!desc.contains("southwest"), "{desc}");
    let ayla = druid(&mut w, "Ayla", 5);
    set_user_location(&mut w, ayla, clearing, true);
    assert!(!move_user(&mut w, ayla, SOUTHWEST as i16, 0), "not found");
    execute_input(&mut w, ayla, "search southwest", false);
    assert!(move_user(&mut w, ayla, SOUTHWEST as i16, 0), "found");
    assert!(move_user(&mut w, ayla, NORTHEAST as i16, 0), "and back");
    lua::stop();
    for (bad, says) in [("bonus = -10", "bonus = 101"), ("bonus = -10", "smell = 1")]
        .map(|(a, b)| (wood.replace(a, b), b))
    {
        let err = refused(&bad);
        assert!(err.contains("commons.rooms.hidden_exit"), "{says}: {err}");
    }
}

#[test]
fn its_words_take_the_player_through_and_its_direction_does_not() {
    let mut w = try_world(WOOD).expect("the wood is defined");
    let (clearing, camp) = (wood_key("CLEARING_1"), wood_key("CAMP"));
    let ayla = druid(&mut w, "Ayla", 5);
    set_user_location(&mut w, ayla, clearing, true);
    let bryn = druid(&mut w, "Bryn", 5);
    set_user_location(&mut w, bryn, clearing, true);
    let cara = druid(&mut w, "Cara", 5);
    set_user_location(&mut w, cara, camp, true);
    for id in [ayla, bryn, cara] {
        lines(&mut w, id);
    }
    assert!(
        !move_user(&mut w, ayla, SOUTHWEST as i16, 0),
        "southwest isn't a way"
    );
    execute_input(&mut w, ayla, "enter path", false);
    assert_eq!(w.session(ayla).unwrap().room_key().unwrap(), camp);
    let seen = lines(&mut w, ayla).join(" ");
    assert!(
        seen.contains("You push through the dense foliage"),
        "{seen}"
    );
    let seen = lines(&mut w, bryn).join(" ");
    assert!(seen.contains("Ayla shoves aside the foliage"), "{seen}");
    let seen = lines(&mut w, cara).join(" ");
    assert!(seen.contains("Ayla appears through the trees"), "{seen}");
    // and back by the plain way
    assert!(move_user(&mut w, ayla, NORTHEAST as i16, 0));
    assert_eq!(w.session(ayla).unwrap().room_key().unwrap(), clearing);
    lua::stop();
}

#[test]
fn command_exits_are_checked() {
    let ok = "words = 'crawl in', you = 'You crawl in.'";
    for (to, says) in [
        (
            "words = {}, you = 'You crawl in.'",
            "words is 1 to 3 lines that take the exit",
        ),
        (
            "words = { 'a', 'b', 'c', 'd' }, you = 'You crawl in.'",
            "words is 1 to 3 lines that take the exit",
        ),
        (
            "words = { '  ' }, you = 'You crawl in.'",
            "words[1] is a line to type",
        ),
        (
            "words = 'crawl in', you = 'You crawl in.', smell = 'damp'",
            "smell is not a field of a command exit (words, you, leave, arrive, back)",
        ),
        (
            "words = 'crawl in'",
            "you is a line of text: what the player sees going through",
        ),
    ] {
        let err = refused(&WOOD.replace(ok, to));
        assert!(err.contains(says), "{to}: {err}");
        assert!(err.contains("user.lua"), "at the caller: {err}");
    }
    // `back` is another command exit, and needs the far room in the graph, both ways
    let err = refused(&WOOD.replace(
        "back = rooms.command_exit{",
        "back = rooms.door{}, x = rooms.command_exit{",
    ));
    assert!(err.contains("x is not a field of a command exit"), "{err}");
    let err = refused(&WOOD.replace("back = rooms.command_exit{", "back = {"));
    assert!(
        err.contains("back is left out (a plain way back) or rooms.command_exit"),
        "{err}"
    );
}

// A field of 3 by 2 rooms north of a lane, entered in the middle of its bottom row: a well
// in its top right corner, a scarecrow's addendum and a lair in two cells. A loft of 2 by 2
// reached up from a barn into its top right cell, and an orchard reached northeast from a
// stock room outside the graph.
//
//   y 1   field_0_1  field_1_1  well
//   y 0   field_0_0  field_1_0  field_2_0
//                       ^ lane
const GRID: &str = r#"
    local rooms = sm.require('packs.commons.commons').rooms
    local MAP = sm.id.map('farm')
    local blueprint = {
      room_desc = 'A muddy field.',
      verb_list = { 'runs', 'spreads out' },
      room_exit_desc = ' The field %s to the %s.',
      room_exit_addt = ', the %s',
      room_exit_addt_final = ', and the %s',
    }
    local g = rooms.graph()
    rooms.room(g, { id = 'lane', name = 'A Lane', desc = 'A lane.' })
    FIELD_IDS = rooms.grid(g, {
      width = 3, height = 2,
      origin = 'lane', direction = rooms.N, entry = { x = 1, y = 0 },
      grid_id_base = 'field_%d_%d',
      grid_map_name = 'A Field',
      room_blueprints = blueprint,
      grid_addendum_list = { ['0,1'] = 'A scarecrow leans.' },
      grid_room_list = { ['2,1'] = { id = 'well', name = 'A Well', desc = 'An old well.' } },
      spawn = rooms.spawn_group{ group = 'Wanderer', minlevel = 1, maxlevel = 4, regendelay = 5 },
      grid_spawn_list = { ['0,0'] = rooms.lair{ group = 'Group3', minlevel = 2, maxlevel = 6,
        maxmonsters = 3, genmonster = 5 } },
      grid_handler_list = { ['1,1'] = { after_enter = function(ctx, p) MIDDLE_ENTERED = true end } },
    })
    rooms.room(g, { id = 'barn', name = 'A Barn', desc = 'A barn.' })
    rooms.grid(g, { width = 2, height = 2, origin = 'barn', direction = rooms.U,
      entry = { x = 1, y = 1 }, grid_id_base = 'loft_%d_%d', grid_map_name = 'A Loft',
      room_blueprints = blueprint })
    rooms.grid(g, { width = 2, height = 2, origin = { map = 1, room = 2140 },
      direction = rooms.NE, entry = { x = 0, y = 1 }, grid_id_base = 'orchard_%d_%d',
      grid_map_name = 'An Orchard', room_blueprints = blueprint })
    rooms.define(g, { pack = 'user', map = MAP })
    MAP_N = MAP
    LANE, BARN, WELL = sm.id.room('lane', MAP), sm.id.room('barn', MAP), sm.id.room('well', MAP)
    F00, F10, F20 = sm.id.room('field_0_0', MAP), sm.id.room('field_1_0', MAP),
      sm.id.room('field_2_0', MAP)
    F01, F11 = sm.id.room('field_0_1', MAP), sm.id.room('field_1_1', MAP)
    LOFT11, LOFT00 = sm.id.room('loft_1_1', MAP), sm.id.room('loft_0_0', MAP)
    ORCHARD01 = sm.id.room('orchard_0_1', MAP)
    WELL_ID = FIELD_IDS['2,1']
"#;

fn grid_world() -> World {
    try_world(GRID).expect("the field is defined")
}

/// Every open exit of a room, by slot.
fn open_exits(w: &World, name: &str) -> Vec<usize> {
    (0..10).filter(|&s| exit(w, name, s) != 0).collect()
}

#[test]
fn a_grids_rooms_join_their_neighbours_north_south_east_and_west() {
    let w = grid_world();
    assert_eq!(exit(&w, "F00", EAST), id("F10"));
    assert_eq!(exit(&w, "F10", WEST), id("F00"));
    assert_eq!(exit(&w, "F00", NORTH), id("F01"), "0,1 is north of 0,0");
    assert_eq!(exit(&w, "F01", SOUTH), id("F00"));
    assert_eq!(
        exit(&w, "F11", EAST),
        id("WELL"),
        "the single room keeps the grid's exits"
    );
    assert_eq!(exit(&w, "WELL", SOUTH), id("F20"));
    assert_eq!(
        open_exits(&w, "F00"),
        [NORTH, EAST],
        "a corner has two neighbours and nothing diagonal"
    );
    assert_eq!(
        open_exits(&w, "F11"),
        [SOUTH, EAST, WEST],
        "the top middle: south, east and west"
    );
    lua::stop();
}

#[test]
fn a_grid_joins_its_origin_at_its_entry() {
    let w = grid_world();
    assert_eq!(
        exit(&w, "LANE", NORTH),
        id("F10"),
        "north from the lane into 1,0"
    );
    assert_eq!(exit(&w, "F10", SOUTH), id("LANE"), "and back");
    assert_eq!(
        exit(&w, "BARN", UP),
        id("LOFT11"),
        "up reaches any cell, 1,1 here"
    );
    assert_eq!(exit(&w, "LOFT11", DOWN), id("BARN"));
    let back = room(&w, "ORCHARD01").exits[SOUTHWEST].target;
    assert_eq!(
        back.0, 2140,
        "outside the graph: only the way back, to 1/2140"
    );
    lua::stop();
}

#[test]
fn a_grids_cells_take_its_name_lists_and_single_rooms() {
    let mut w = grid_world();
    let ids: std::collections::HashMap<String, String> =
        lua::host().unwrap().global("FIELD_IDS").unwrap();
    assert_eq!(ids.len(), 6);
    assert_eq!(ids["0,0"], "field_0_0");
    assert_eq!(ids["2,1"], "well", "the single room's own id");
    assert_eq!(room(&w, "F20").name, "A Field");
    assert_eq!(
        room(&w, "WELL").name,
        "A Well",
        "its own name, not the grid's"
    );
    assert_eq!(desc(&w, "WELL"), "An old well.");
    assert!(
        desc(&w, "F01").contains("A scarecrow leans."),
        "0,1's addendum"
    );
    assert!(!desc(&w, "F00").contains("scarecrow"));
    let lair = room(&w, "F00");
    assert_eq!(lair.room_type, RoomType::Lair, "0,0's lair");
    assert_eq!(lair.genmonster.0, 5);
    let plain = room(&w, "F20");
    assert_eq!(
        (
            plain.mongroup,
            plain.minlevel,
            plain.maxlevel,
            plain.regendelay
        ),
        (1, 1, 4, 5),
        "the grid's spawn group everywhere else"
    );
    assert_eq!(
        room(&w, "LOFT00").mongroup,
        0,
        "a grid without one sets none"
    );
    // 1,1's handler: walk in from the lane, north into 1,0, north again into 1,1
    let who = druid(&mut w, "Ayla", 5);
    let lane = RoomKey::new(global("MAP_N") as u32, id("LANE"));
    set_user_location(&mut w, who, lane, true);
    assert!(walk(&mut w, who, NORTH));
    assert!(walk(&mut w, who, NORTH));
    let entered: Option<bool> = lua::host().unwrap().global("MIDDLE_ENTERED").unwrap();
    assert_eq!(
        entered,
        Some(true),
        "grid_handler_list['1,1'] is its after_enter"
    );
    lua::stop();
}

#[test]
fn a_grid_room_names_its_exits() {
    let w = grid_world();
    assert_eq!(
        desc(&w, "F10"),
        "A muddy field. The field spreads out to the south, the west, the east, and the north.",
        "the way back to the lane first"
    );
    lua::stop();
}

#[test]
fn a_grids_entry_is_on_the_edge_facing_its_origin() {
    let entry = "direction = rooms.N, entry = { x = 1, y = 0 },";
    for (to, says) in [
        (
            "direction = rooms.N, entry = { x = 1, y = 1 },",
            "entry 1,1: going north into the grid, the entry is on the bottom row (y = 0)",
        ),
        (
            "direction = rooms.S, entry = { x = 1, y = 0 },",
            "entry 1,0: going south into the grid, the entry is on the top row (y = 1)",
        ),
        (
            "direction = rooms.E, entry = { x = 1, y = 0 },",
            "going east into the grid, the entry is on the left column (x = 0)",
        ),
        (
            "direction = rooms.W, entry = { x = 1, y = 0 },",
            "going west into the grid, the entry is on the right column (x = 2)",
        ),
        (
            "direction = rooms.NE, entry = { x = 1, y = 1 },",
            "going northeast into the grid, the entry is on the bottom row (y = 0) or the left column (x = 0)",
        ),
        (
            "direction = rooms.SW, entry = { x = 0, y = 0 },",
            "going southwest into the grid, the entry is on the top row (y = 1) or the right column (x = 2)",
        ),
        (
            "direction = rooms.N, entry = { x = 3, y = 0 },",
            "entry: the grid has no cell 3,0 (x is 0 to 2, y is 0 to 1)",
        ),
        (
            "direction = 'sideways', entry = { x = 1, y = 0 },",
            "direction is the way from origin into the grid: not sideways",
        ),
        (
            "direction = rooms.N, entry = { 1, 0 },",
            "entry is the cell origin leads into, { x = 0, y = 0 }",
        ),
        (
            "direction = rooms.N,",
            "entry is the cell origin leads into",
        ),
    ] {
        let err = refused(&GRID.replace(entry, to));
        assert!(err.contains(says), "{to}: {err}");
        assert!(err.contains("user.lua"), "at the caller: {err}");
    }
    // the diagonals' other edge, and a corner, are fine
    for ok in [
        "direction = rooms.NE, entry = { x = 2, y = 0 },",
        "direction = rooms.NE, entry = { x = 0, y = 1 },",
        "direction = rooms.SE, entry = { x = 0, y = 0 },",
        "direction = rooms.D, entry = { x = 1, y = 1 },",
    ] {
        try_world(&GRID.replace(entry, ok)).unwrap_or_else(|e| panic!("{ok}: {e}"));
        lua::stop();
    }
}

#[test]
fn a_grids_size_names_and_cells_are_checked() {
    for (from, to, says) in [
        (
            "width = 3,",
            "width = 0,",
            "width is a whole number of rooms, 1 or more: not 0",
        ),
        (
            "height = 2,",
            "height = 1.5,",
            "height is a whole number of rooms, 1 or more: not 1.5",
        ),
        (
            "grid_id_base = 'field_%d_%d',",
            "grid_id_base = 'field_%d',",
            "grid_id_base is the rooms' ids with two %d, for x and y",
        ),
        (
            "grid_addendum_list = { ['0,1'] =",
            "grid_addendum_list = { ['3,1'] =",
            "grid_addendum_list[3,1]: the grid has no cell 3,1 (x is 0 to 2, y is 0 to 1)",
        ),
        (
            "grid_addendum_list = { ['0,1'] =",
            "grid_addendum_list = { [1] =",
            "grid_addendum_list[1]: a cell is written 'x,y', as '2,3'",
        ),
        (
            "grid_addendum_list = { ['0,1'] = 'A scarecrow leans.' },",
            "grid_addendum_list = { ['0,1'] = 'A scarecrow leans.', [' 0, 1'] = 'Again.' },",
            "grid_addendum_list names cell 0,1 twice",
        ),
        (
            "grid_addendum_list = { ['0,1'] =",
            "grid_addendum_list = { ['2,1'] =",
            "grid_addendum_list['2,1']: cell 2,1 is the single room well, which takes only its own spec",
        ),
        (
            "grid_room_list = { ['2,1'] = { id = 'well',",
            "grid_room_list = { ['2,1'] = {",
            "grid_room_list['2,1'] is a room spec with its own id",
        ),
        (
            "grid_map_name = 'A Field',",
            "path_map_name = 'A Field',",
            "path_map_name is not a field of a grid (a grid has grid_map_name)",
        ),
        (
            "origin = 'lane', direction = rooms.N, entry = { x = 1, y = 0 },",
            "direction = rooms.N, entry = { x = 1, y = 0 },",
            "direction and entry join the grid to its origin: give origin too",
        ),
    ] {
        let script = GRID.replace(from, to);
        assert_ne!(script, GRID, "{from} is in the fixture");
        let Err(err) = try_world(&script) else {
            panic!("{to}: accepted");
        };
        lua::stop();
        assert!(err.contains(says), "{to}: {err}");
    }
}

#[test]
fn a_grid_through_an_origins_exit_in_use_is_refused() {
    let script = GRID
        .replace(
            "origin = 'barn', direction = rooms.U,",
            "origin = 'lane', direction = rooms.N,",
        )
        .replace(
            "entry = { x = 1, y = 1 }, grid_id_base = 'loft",
            "entry = { x = 1, y = 0 }, grid_id_base = 'loft",
        );
    let err = refused(&script);
    assert!(err.contains("room lane already has an exit north"), "{err}");
}

#[test]
fn a_grid_on_its_own_has_no_way_in() {
    let w = try_world(&GRID.replace(
        "origin = 'lane', direction = rooms.N, entry = { x = 1, y = 0 },",
        "",
    ))
    .expect("a grid without an origin");
    assert!(open_exits(&w, "LANE").is_empty(), "the lane leads nowhere");
    assert_eq!(open_exits(&w, "F10"), [NORTH, EAST, WEST]);
    lua::stop();
}

// A pond of eight sides north of a lane, with two holes in it, the second cell of its middle row
// walled off to the east. A stable of 3 by 1, walled between every stall.
//
//   y 4         o  o
//   y 3   o  o  o  o  o
//   y 2   o  o| o  .  o
//   y 1   o  o  .  o  o
//   y 0      o  o  o
const POND: &str = r#"
    local rooms = sm.require('packs.commons.commons').rooms
    local MAP = sm.id.map('farm')
    local blueprint = { room_desc = 'Green water.', room_exit_noun = 'water' }
    local g = rooms.graph()
    rooms.room(g, { id = 'lane', name = 'A Lane', desc = 'A lane.' })
    IDS = rooms.polygon(g, {
      vertices = { { 1, 0 }, { 3, 0 }, { 4, 1 }, { 4, 3 }, { 3, 4 }, { 2, 4 }, { 0, 3 }, { 0, 1 } },
      holes = { '3,2', '2,1' },
      origin = 'lane', direction = rooms.N, entry = { x = 2, y = 0 },
      grid_id_base = 'pond_%d_%d', grid_map_name = 'A Pond', room_blueprints = blueprint,
      grid_addendum_list = { ['0,1'] = 'A frog croaks.' },
      grid_wall_list = { ['1,2'] = { rooms.E } },
      grid_room_list = { ['2,3'] = { id = 'island', name = 'An Island', desc = 'Mud.' } },
    })
    rooms.grid(g, { width = 3, height = 1, grid_id_base = 'stall_%d_%d', grid_map_name = 'A Stall',
      room_blueprints = blueprint,
      grid_wall_list = { ['0,0'] = { rooms.W, rooms.E }, ['2,0'] = { rooms.W } } })
    rooms.define(g, { pack = 'user', map = MAP })
    LANE, ISLAND = sm.id.room('lane', MAP), sm.id.room('island', MAP)
    MAP_N = MAP
    local function cell(k) return sm.id.room(IDS[k], MAP) end
    P01, P12, P20, P22, P24, P42 = cell('0,1'), cell('1,2'), cell('2,0'), cell('2,2'), cell('2,4'), cell('4,2')
    S0, S1, S2 = sm.id.room('stall_0_0', MAP), sm.id.room('stall_1_0', MAP), sm.id.room('stall_2_0', MAP)
"#;

#[test]
fn a_polygon_is_the_cells_inside_its_sides_but_its_holes() {
    let w = try_world(POND).expect("the pond is defined");
    let ids: std::collections::HashMap<String, String> =
        lua::host().unwrap().global("IDS").unwrap();
    let rows: Vec<String> = (0..5)
        .map(|y| {
            (0..5)
                .map(|x| match ids.contains_key(&format!("{x},{y}")) {
                    true => 'o',
                    false => '.',
                })
                .collect()
        })
        .collect();
    assert_eq!(rows, [".ooo.", "oo.oo", "ooo.o", "ooooo", "..oo."]);
    assert_eq!(ids["0,1"], "pond_0_1", "named by its cell");
    assert_eq!(ids["2,3"], "island");
    assert_eq!(room(&w, "P01").name, "A Pond");
    assert!(desc(&w, "P01").contains("A frog croaks."));
    // the lane, neighbours, holes and the outside
    assert_eq!(exit(&w, "LANE", NORTH), id("P20"));
    assert_eq!(open_exits(&w, "P20"), [SOUTH, EAST, WEST], "2,1 is a hole");
    assert_eq!(exit(&w, "P20", SOUTH), id("LANE"));
    assert_eq!(open_exits(&w, "P42"), [NORTH, SOUTH], "3,2 is a hole");
    assert_eq!(exit(&w, "ISLAND", NORTH), id("P24"));
    lua::stop();
}

#[test]
fn a_wall_shuts_both_sides() {
    let w = try_world(POND).expect("the pond is defined");
    assert_eq!(open_exits(&w, "P12"), [NORTH, SOUTH, WEST]);
    assert_eq!(open_exits(&w, "P22"), [NORTH], "named from the other side");
    for stall in ["S0", "S1", "S2"] {
        assert!(open_exits(&w, stall).is_empty(), "{stall}");
    }
    lua::stop();
}

#[test]
fn a_polygons_shape_and_cells_are_checked() {
    let shape = "vertices = { { 1, 0 }, { 3, 0 }, { 4, 1 }, { 4, 3 }, { 3, 4 }, { 2, 4 }, { 0, 3 }, { 0, 1 } },";
    for (from, to, says) in [
        (shape, "", "vertices is a list of 3 corners or more"),
        (
            shape,
            "vertices = { { 1, 0 }, { 3, 0 } },",
            "vertices is a list of 3 corners or more",
        ),
        (
            shape,
            "vertices = { { 1, 0 }, { 3, -1 }, { 4, 4 } },",
            "vertices[2] is a corner, { x, y }, each 0 or more",
        ),
        (
            shape,
            "vertices = { { 0, 0 }, { 4, 4 }, { 4, 0 }, { 0, 4 } },",
            "the side from corner 1 crosses the side from corner 3",
        ),
        (
            shape,
            "vertices = { { 0, 0 }, { 0, 0 }, { 4, 0 }, { 0, 4 } },",
            "corners 1 and 2 are the same",
        ),
        (
            shape,
            "vertices = { { 0.2, 0.2 }, { 0.8, 0.2 }, { 0.5, 0.8 } },",
            "outside the polygon already",
        ),
        (
            "holes = { '3,2', '2,1' },",
            "holes = { '0,0' },",
            "holes[1]: 0,0 is outside the polygon already",
        ),
        (
            "holes = { '3,2', '2,1' },",
            "holes = { { 3, 2 } },",
            "holes[1]: a cell is written 'x,y'",
        ),
        (
            "holes = { '3,2', '2,1' },",
            "holes = { '0,2', '1,1', '1,0' },",
            "cell 0,1 is cut off from cell 2,0",
        ),
        (
            "entry = { x = 2, y = 0 },",
            "entry = { x = 2, y = 1 },",
            "entry: the polygon has no cell 2,1",
        ),
        (
            "entry = { x = 2, y = 0 },",
            "entry = { x = 1, y = 1 },",
            "entry 1,1: going north into the polygon, the entry has no room south of it, and 1,0 is one",
        ),
        (
            "grid_addendum_list = { ['0,1'] =",
            "grid_addendum_list = { ['3,2'] =",
            "grid_addendum_list[3,2]: the polygon has no cell 3,2",
        ),
        (
            "grid_wall_list = { ['1,2'] = { rooms.E } },",
            "grid_wall_list = { ['1,2'] = { rooms.NE } },",
            "grid_wall_list['1,2']: a side is north, south, east or west: not northeast",
        ),
        (
            "grid_wall_list = { ['1,2'] = { rooms.E } },",
            "grid_wall_list = { ['1,2'] = rooms.E },",
            "grid_wall_list['1,2'] is a list of the cell's walled sides",
        ),
        (
            "holes = { '3,2', '2,1' },",
            "width = 3,",
            "width is not a field of a polygon",
        ),
    ] {
        let script = POND.replacen(from, to, 1);
        assert_ne!(script, POND, "{from} is in the fixture");
        let err = refused(&script);
        assert!(err.contains(says), "{to}: {err}");
        assert!(err.contains("user.lua"), "at the caller: {err}");
    }
    // an entry facing a hole, and corners the other way round, are fine
    for (from, to) in [
        ("entry = { x = 2, y = 0 },", "entry = { x = 2, y = 2 },"),
        (
            shape,
            "vertices = { { 0, 1 }, { 0, 3 }, { 2, 4 }, { 3, 4 }, { 4, 3 }, { 4, 1 }, { 3, 0 }, { 1, 0 } },",
        ),
    ] {
        try_world(&POND.replacen(from, to, 1)).unwrap_or_else(|e| panic!("{to}: {e}"));
        lua::stop();
    }
}

// A blueprint that gives `room_exit_noun` in place of `room_exit_desc`, `verb_list` and the
// joins: through define (and so the blueprint factory), and by build_room_desc directly.
const NOUN: &str = r#"
    local rooms = sm.require('packs.commons.commons').rooms
    local MAP = sm.id.map('noun')
    local g = rooms.graph()
    rooms.room(g, { id = 'hub', name = 'Hub',
      room_blueprint = { room_desc = 'A hub.', room_exit_noun = 'road' } })
    rooms.side_room(g, 'hub', rooms.E, { id = 'spur', name = 'Spur', adder_detail = 'Flies buzz.',
      room_blueprint = { room_desc = 'A spur.', room_exit_noun = 'lane' } })
    rooms.define(g, { pack = 'user', map = MAP })
    MAP_N = MAP
    HUB, SPUR = sm.id.room('hub', MAP), sm.id.room('spur', MAP)
    local base = { room_desc = 'A road.', room_exit_noun = 'road' }
    local fresh = rooms.room_blueprint_factory(base)
    fresh.directions_out = { rooms.W }
    ONE = rooms.build_room_desc(fresh)
    fresh.directions_out = { rooms.N, rooms.E, rooms.S }
    THREE = rooms.build_room_desc(fresh)
    UNCHANGED = fresh.room_exit_desc == nil and fresh.verb_list == nil
    EXPLICIT = rooms.build_room_desc { room_desc = 'A.', directions_out = { rooms.W },
      room_exit_noun = 'lane', room_exit_desc = ' A lane %s to the %s.' }
    PERCENT = rooms.build_room_desc { room_desc = 'A.', directions_out = { rooms.W },
      room_exit_noun = '50% road' }
    NONE = rooms.build_room_desc { room_desc = 'A.', directions_out = {}, room_exit_noun = 'road' }
"#;

#[test]
fn an_exit_noun_writes_the_exits_sentence_with_the_usual_verbs_and_joins() {
    let w = try_world(NOUN).expect("the noun blueprints define");
    assert_eq!(
        desc(&w, "HUB"),
        "A hub. The road runs to the east.",
        "through define and the blueprint factory"
    );
    assert_eq!(
        desc(&w, "SPUR"),
        "A spur. Flies buzz. The lane runs to the west.",
        "after the adder detail"
    );
    let host = lua::host().unwrap();
    let text = |name: &str| -> String { host.global(name).unwrap() };
    assert_eq!(text("ONE"), "A road. The road runs to the west.");
    assert_eq!(
        text("THREE"),
        "A road. The road spreads out to the north, the east, and the south.",
        "three exits: the crossroads verb, the usual joins"
    );
    let unchanged: bool = host.global("UNCHANGED").unwrap();
    assert!(
        unchanged,
        "build_room_desc leaves the table it was given as it was"
    );
    assert_eq!(
        text("EXPLICIT"),
        "A. A lane runs to the west.",
        "a room_exit_desc given wins over the noun"
    );
    assert_eq!(
        text("PERCENT"),
        "A. The 50% road runs to the west.",
        "a % is text"
    );
    assert_eq!(text("NONE"), "A.", "no exits, no sentence");
    lua::stop();
}

#[test]
fn a_description_needs_an_exits_sentence_or_a_noun() {
    for (opts, says) in [
        (
            "{ room_desc = 'A.', directions_out = { rooms.W } }",
            "give room_exit_desc (the exits sentence, with two %s: the verb, then the exits) or room_exit_noun",
        ),
        (
            "{ room_desc = 'A.', directions_out = { rooms.W }, room_exit_noun = '' }",
            "room_exit_noun is a word",
        ),
        (
            "{ room_desc = 'A.', directions_out = { rooms.W }, room_exit_noun = 4 }",
            "room_exit_noun is a word",
        ),
    ] {
        let err = refused(&format!(
            "local rooms = sm.require('packs.commons.commons').rooms\nrooms.build_room_desc({opts})"
        ));
        assert!(err.contains(says), "{opts}: {err}");
    }
}

// The same rooms built twice on one map: `a_` with every room in the graph before a builder
// names it, `b_` with every builder first and the rooms it names added after. A gate room, a
// lane from it ending in a hall, a kitchen off the hall, a door from the kitchen to a pantry,
// a 2 by 1 grid north of the pantry, and a link from the hall to a stock room.
const ORDER: &str = r#"
    local rooms = sm.require('packs.commons.commons').rooms
    local MAP = sm.id.map('order')
    local g = rooms.graph()
    local function build(p, rooms_first)
      local function the_rooms()
        rooms.room(g, { id = p .. 'gate', name = 'Gate', desc = 'A gate.' })
        rooms.room(g, { id = p .. 'hall', name = 'Hall', desc = 'A hall.' })
        rooms.room(g, { id = p .. 'pantry', name = 'Pantry', desc = 'A pantry.' })
      end
      if rooms_first then the_rooms() end
      rooms.path(g, { path = { rooms.N, rooms.N }, origin = p .. 'gate', to = p .. 'hall',
        path_exit_list = { [2] = rooms.door{ gate = true } },
        path_id_base = p .. 'lane_%d', path_map_name = 'Lane', room_blueprints = { room_desc = 'A lane.', room_exit_noun = 'lane' } })
      rooms.link(g, p .. 'kitchen', rooms.N, p .. 'pantry', { exit = rooms.door{} })
      rooms.grid(g, { width = 2, height = 1, origin = p .. 'pantry', direction = rooms.N,
        entry = { x = 0, y = 0 }, grid_id_base = p .. 'field_%d_%d', grid_map_name = 'Field',
        room_blueprints = { room_desc = 'A field.', room_exit_noun = 'field' } })
      rooms.side_room(g, p .. 'hall', rooms.E, { id = p .. 'kitchen', name = 'Kitchen', desc = 'A kitchen.' })
      if not rooms_first then the_rooms() end
    end
    build('a_', true)
    build('b_', false)
    rooms.define(g, { pack = 'user', map = MAP })
    MAP_N = MAP
    A, B = {}, {}
    for _, name in ipairs({ 'gate', 'lane_1', 'hall', 'kitchen', 'pantry', 'field_0_0', 'field_1_0' }) do
      A[name], B[name] = sm.id.room('a_' .. name, MAP), sm.id.room('b_' .. name, MAP)
    end
"#;

#[test]
fn the_order_rooms_are_added_in_makes_no_difference() {
    use std::collections::HashMap;
    let w = try_world(ORDER).expect("both orders define");
    let host = lua::host().unwrap();
    let a: HashMap<String, i64> = host.global("A").unwrap();
    let b: HashMap<String, i64> = host.global("B").unwrap();
    let names = |side: &HashMap<String, i64>| -> HashMap<u32, String> {
        side.iter().map(|(n, &r)| (r as u32, n.clone())).collect()
    };
    let (a_names, b_names) = (names(&a), names(&b));
    let map = global("MAP_N") as u32;
    // each room's exits, slot by slot, as the names they lead to
    let exits = |side: &HashMap<String, i64>, back: &HashMap<u32, String>, name: &str| {
        let r = &w.rooms[&RoomKey::new(map, side[name] as u32)];
        r.exits
            .iter()
            .map(|e| back.get(&e.target.0).cloned().unwrap_or_default())
            .collect::<Vec<_>>()
    };
    for name in a.keys() {
        assert_eq!(
            exits(&a, &a_names, name),
            exits(&b, &b_names, name),
            "{name}'s exits"
        );
    }
    // and they are the right ones, both ways
    let at = |name: &str, slot: usize| exits(&b, &b_names, name)[slot].clone();
    assert_eq!(
        at("gate", NORTH),
        "lane_1",
        "an origin added after the path"
    );
    assert_eq!(at("lane_1", SOUTH), "gate");
    assert_eq!(at("lane_1", NORTH), "hall");
    assert_eq!(at("hall", SOUTH), "lane_1", "a `to` added after the path");
    assert_eq!(
        at("hall", EAST),
        "kitchen",
        "a side room off a room added after it"
    );
    assert_eq!(at("kitchen", WEST), "hall");
    assert_eq!(
        at("kitchen", NORTH),
        "pantry",
        "a link between rooms added after it"
    );
    assert_eq!(at("pantry", SOUTH), "kitchen");
    assert_eq!(
        at("pantry", NORTH),
        "field_0_0",
        "a grid's origin added after it"
    );
    assert_eq!(at("field_0_0", SOUTH), "pantry");
    // the door is one door from both sides
    let kind = |name: &str, slot: usize| door(&w.rooms[&RoomKey::new(map, b[name] as u32)], slot).0;
    assert_eq!(kind("kitchen", NORTH), ExitType::Door);
    assert_eq!(kind("pantry", SOUTH), ExitType::Door);
    // the gate into a `to` added after the path: one gate from both sides
    assert_eq!(kind("lane_1", NORTH), ExitType::Gate);
    assert_eq!(kind("hall", SOUTH), ExitType::Gate);
    lua::stop();
}

#[test]
fn a_link_waiting_for_a_room_is_checked_when_define_finishes_it() {
    for (from, to, says) in [
        (
            "rooms.side_room(g, p .. 'hall', rooms.E,",
            "rooms.side_room(g, p .. 'hal', rooms.E,",
            "commons.rooms.side_room: no room a_hal in the graph",
        ),
        (
            "rooms.link(g, p .. 'kitchen', rooms.N, p .. 'pantry', { exit = rooms.door{} })",
            "rooms.link(g, p .. 'kitchen', rooms.N, p .. 'pantri', { exit = rooms.door{} })",
            "a door from a_kitchen north is one door seen from both rooms: a_pantri must be a room of the graph",
        ),
        (
            "rooms.room(g, { id = p .. 'hall', name = 'Hall', desc = 'A hall.' })",
            "rooms.room(g, { id = p .. 'hall', name = 'Hall', desc = 'A hall.', exits = p == 'b_' and { south = p .. 'gate' } or nil })",
            "room b_hall already has an exit south: the link from b_lane_1 north, made once both rooms were added",
        ),
        (
            "rooms.room(g, { id = p .. 'pantry', name = 'Pantry', desc = 'A pantry.' })",
            "rooms.room(g, { id = p .. 'pantry', name = 'Pantry', desc = 'A pantry.', exits = p == 'b_' and { north = p .. 'gate' } or nil })",
            "room b_pantry already has an exit north: it would be the way back to b_field_0_0, which leads into it",
        ),
    ] {
        let script = ORDER.replace(from, to);
        assert_ne!(script, ORDER, "{from} is in the fixture");
        let err = refused(&script);
        assert!(err.contains(says), "{to}: {err}");
        assert!(err.contains("user.lua"), "at the caller: {err}");
    }
}
