//! room_command (room_command/room_command.lua): #room tells an operator the map and room
//! number, and is no command for anyone else.

use crate::combat_flow::{ARENA, kang, lines, world};

use std::sync::Arc;

use silvermere_engine::World;
use silvermere_engine::commands::input::execute_input;
use silvermere_engine::lua::{self, ScriptSetup};
use silvermere_script::IdLock;
use silvermere_types::enums::MessageLevel;

const PACK: &str = include_str!("../pack.toml");
const SCRIPT: &str = include_str!("../room_command.lua");

fn with_pack() -> World {
    let mut w = world();
    w.script_setup = Some(Arc::new(ScriptSetup {
        sources: vec![
            ("packs/room_command/pack.toml".into(), PACK.into()),
            ("packs/room_command/room_command.lua".into(), SCRIPT.into()),
        ],
        memory: 16 * 1024 * 1024,
        budgets: Default::default(),
        lock: IdLock::default(),
    }));
    lua::start(&mut w).expect("the pack starts");
    w
}

#[test]
fn room_tells_an_operator_where_they_stand() {
    let mut w = with_pack();
    let id = kang(&mut w, "Kasimir", MessageLevel::High);
    lines(&mut w, id);
    let here = format!("Map 1, Room {ARENA}");
    // a player: the stock game's answer, not the room
    execute_input(&mut w, id, "#room", false);
    let out = lines(&mut w, id);
    assert!(!out.contains(&here), "{out:?}");
    // the sysop, and a game operator; by abbreviation too
    w.session_mut(id).unwrap().flags.sysop = true;
    for typed in ["#room", "#ROOM", "#r"] {
        execute_input(&mut w, id, typed, false);
        assert!(lines(&mut w, id).contains(&here), "{typed}");
    }
    w.session_mut(id).unwrap().flags.sysop = false;
    w.session_mut(id).unwrap().flags.gameop = true;
    execute_input(&mut w, id, "#room", false);
    assert!(lines(&mut w, id).contains(&here));
    lua::stop();
}
