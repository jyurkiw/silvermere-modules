//! debugger (debugger/commands.lua), D2: #debug for operators, with subscriptions kept
//! with the character across logins.

use crate::combat_flow::{kang, lines, world};

use std::sync::Arc;

use silvermere_engine::commands::input::execute_input;
use silvermere_engine::lua::{self, ScriptSetup};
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
dbg.register('war', { feeds = { spawns = 'what spawns', ai = 'monster choices' } })
sm.on('ping', function()
  dbg.log('war', 'spawns', 'trace', 'pool of %d', 3)
  dbg.log('war', 'ai', 'info', 'chose %s', 'Kasimir')
end)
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
fn debug_lists_subscribes_and_unsubscribes() {
    let mut w = with_pack();
    let id = sysop(&mut w);
    assert_eq!(
        run(&mut w, id, "#debug"),
        ["You are subscribed to no debug feeds. #debug list shows them."]
    );
    assert_eq!(
        run(&mut w, id, "#debug list"),
        [
            "war:",
            "war.ai - monster choices",
            "war.spawns - what spawns"
        ]
    );
    assert_eq!(
        run(&mut w, id, "#debug on war.spawns trace"),
        ["Debug on: war.spawns (trace)"]
    );
    assert_eq!(
        run(&mut w, id, "#debug on WAR"),
        ["Debug on: war.ai, war.spawns (info)"]
    );
    // the later `on war` set spawns back to info
    assert_eq!(ping(&mut w, id), ["[dbg] war.ai info: chose Kasimir"]);
    assert_eq!(
        run(&mut w, id, "#debug"),
        ["Your debug feeds:", "war.ai (info)", "war.spawns (info)"]
    );
    assert_eq!(run(&mut w, id, "#debug off war.ai"), ["Debug off: 1 feed"]);
    assert_eq!(
        run(&mut w, id, "#debug on war.weather"),
        ["war has no feed weather"]
    );
    assert_eq!(run(&mut w, id, "#debug off all"), ["Debug off: 1 feed"]);
    assert!(ping(&mut w, id).is_empty());
}

#[test]
fn subscriptions_come_back_at_login() {
    let mut w = with_pack();
    let id = sysop(&mut w);
    run(&mut w, id, "#debug on war.spawns trace");
    lua::on_logout(&mut w, id);
    assert!(ping(&mut w, id).is_empty());
    lua::on_login(&mut w, id);
    assert_eq!(ping(&mut w, id), ["[dbg] war.spawns trace: pool of 3"]);
}

#[test]
fn debug_is_no_command_for_players() {
    let mut w = with_pack();
    let id = kang(&mut w, "Kasimir", MessageLevel::High);
    lines(&mut w, id);
    let out = run(&mut w, id, "#debug list");
    assert!(!out.iter().any(|l| l.contains("war")), "{out:?}");
}
