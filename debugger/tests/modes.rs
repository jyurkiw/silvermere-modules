//! debugger, D3: `#debug mode` sends a character's lines to the screen, to their
//! server-side debug file, or both, and keeps the choice across logins.

use crate::combat_flow::{kang, lines, world};

use std::sync::Arc;

use silvermere_engine::commands::input::execute_input;
use silvermere_engine::lua::{self, DebugSink, ScriptSetup};
use silvermere_engine::{AccountRef, SessionId, World};
use silvermere_script::mlua::IntoLuaMulti;
use silvermere_script::{IdLock, Tier};
use silvermere_types::enums::MessageLevel;
use silvermere_types::ids::AccountId;

const PACK: &str = include_str!("../pack.toml");
const CORE: &str = include_str!("../debugger.lua");
const COMMANDS: &str = include_str!("../commands.lua");

const WAR: &str = r#"
local dbg = sm.require('packs.debugger.debugger')
dbg.register('war', { feeds = { spawns = 'what spawns' } })
sm.on('ping', function() dbg.log('war', 'spawns', 'info', 'made %s', 'an orc') end)
"#;

fn with_pack() -> World {
    let mut w = world();
    w.script_setup = Some(Arc::new(ScriptSetup {
        sources: vec![
            ("packs/debugger/pack.toml".into(), PACK.into()),
            ("packs/debugger/debugger.lua".into(), CORE.into()),
            ("packs/debugger/commands.lua".into(), COMMANDS.into()),
            ("packs/war/war.lua".into(), WAR.into()),
        ],
        memory: 16 * 1024 * 1024,
        budgets: Default::default(),
        lock: IdLock::default(),
    }));
    lua::start(&mut w).expect("the pack starts");
    w
}

fn sysop(w: &mut World) -> SessionId {
    let id = kang(w, "Kasimir", MessageLevel::High);
    let s = w.session_mut(id).unwrap();
    s.flags.sysop = true;
    s.account = Some(AccountRef {
        id: AccountId(7),
        username: "KASIMIR".into(),
        sysop: true,
        gameop: false,
        sex: b'M',
    });
    lines(w, id);
    id
}

fn run(w: &mut World, id: SessionId, typed: &str) -> Vec<String> {
    execute_input(w, id, typed, false);
    lines(w, id)
}

fn ping(w: &mut World, id: SessionId) -> Vec<String> {
    lua::fire(w, "ping", Tier::Event, |h, lua| {
        h.player(id)?.into_lua_multi(lua)
    });
    lines(w, id)
}

#[test]
fn lines_go_to_the_screen_the_file_or_both() {
    let dir = std::env::temp_dir().join(format!("sm-dbg-modes-{}", std::process::id()));
    let _ = std::fs::remove_dir_all(&dir);
    let mut w = with_pack();
    let id = sysop(&mut w);
    run(&mut w, id, "#debug on war");
    assert_eq!(
        run(&mut w, id, "#debug mode"),
        ["Debug lines go to: screen"]
    );
    // the sysop hasn't turned debug files on
    assert_eq!(
        run(&mut w, id, "#debug mode file"),
        [
            "Debug lines go to: file",
            "Server debug files are off: the sysop turns them on with [scripts.debug]."
        ]
    );
    assert!(ping(&mut w, id).is_empty());

    w.script_debug = Some(DebugSink {
        dir: dir.clone(),
        max_bytes: 1 << 20,
    });
    w.wall = 1_765_785_600;
    assert_eq!(
        run(&mut w, id, "#debug mode both"),
        ["Debug lines go to: both"]
    );
    assert_eq!(ping(&mut w, id), ["[dbg] war.spawns info: made an orc"]);
    let file = std::fs::read_to_string(dir.join("debugger--kasimir.log")).unwrap();
    assert_eq!(
        file,
        "2025-12-15T08:00:00Z debug file opened\n2025-12-15T08:00:00Z war.spawns info: made an orc\n"
    );
    assert_eq!(
        run(&mut w, id, "#debug mode loud"),
        ["#debug mode screen, file or both"]
    );

    // the mode comes back at login
    lua::on_logout(&mut w, id);
    lua::on_login(&mut w, id);
    assert_eq!(run(&mut w, id, "#debug mode"), ["Debug lines go to: both"]);
    let _ = std::fs::remove_dir_all(&dir);
}
