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
local function say(name) return function(p, args) p:tell(name .. ': ' .. table.concat(args, ',')) end end
dbg.command('war', { words = 'spawn', run = say('spawn') })
dbg.command('war', { words = 'spawn event', usage = '[name]', help = 'starts a battle', run = say('event') })
refused = {}
for i, c in ipairs{ { 'war', 'on fire' }, { 'peace', 'spawn' }, { 'war', '' }, { 'war', 'Spawn' } } do
  refused[i] = not pcall(dbg.command, c[1], { words = c[2], run = print or say('') })
end
refused[5] = not pcall(dbg.command, 'war', { words = 'x' })
dbg.word('war', { word = 'muster', run = say('old') })
dbg.word('war', { word = 'muster', usage = '<text>', help = 'calls the troops',
  run = function(p, words, rest) p:tell(#words .. ' <' .. rest .. '>') end })
for i, c in ipairs{ { 'war', 'debug' }, { 'war', 'mark' }, { 'peace', 'muster' }, { 'war', 'Horn' },
                    { 'war', 'two words' }, { 'war', '' } } do
  refused[5 + i] = not pcall(dbg.word, c[1], { word = c[2], run = say('') })
end
refused[12] = not pcall(dbg.word, 'war', { word = 'x' })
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
            "war.spawns - what spawns",
            "Commands:",
            "#debug spawn",
            "#debug spawn event [name] - starts a battle",
            "#muster <text> - calls the troops"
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
fn a_packs_own_commands_run_for_operators() {
    let mut w = with_pack();
    let id = sysop(&mut w);
    // the longest that fits, whatever its case; the rest as typed
    assert_eq!(
        run(&mut w, id, "#debug spawn EVENT Raid fast"),
        ["event: Raid,fast"]
    );
    assert_eq!(run(&mut w, id, "#debug spawn orc"), ["spawn: orc"]);
    assert_eq!(run(&mut w, id, "#debug spawn"), ["spawn:"]);
    assert_eq!(
        run(&mut w, id, "#debug despawn"),
        ["#debug [show|list|on|off|mode], or a command from #debug list"]
    );
    let refused: Vec<bool> = lua::host().unwrap().global("refused").unwrap();
    assert_eq!(refused, [true; 12]);
    let p = kang(&mut w, "Bors", MessageLevel::High);
    lines(&mut w, p);
    let out = run(&mut w, p, "#debug spawn event raid");
    assert!(!out.iter().any(|l| l.contains("event:")), "{out:?}");
}

#[test]
fn a_packs_own_word_runs_for_operators() {
    let mut w = with_pack();
    let id = sysop(&mut w);
    // whatever the word's case, and the rest exactly as typed
    assert_eq!(
        run(&mut w, id, "#MUSTER  At  the Ford! "),
        ["3 <At  the Ford!>"]
    );
    assert_eq!(run(&mut w, id, "#muster"), ["0 <>"]);
    // only the whole word
    let out = run(&mut w, id, "#muste now");
    assert!(!out.iter().any(|l| l.contains("<now>")), "{out:?}");
    let p = kang(&mut w, "Bors", MessageLevel::High);
    lines(&mut w, p);
    let out = run(&mut w, p, "#muster now");
    assert!(!out.iter().any(|l| l.contains("<now>")), "{out:?}");
    // a game operator is one too
    w.session_mut(p).unwrap().flags.gameop = true;
    assert_eq!(run(&mut w, p, "#muster now"), ["1 <now>"]);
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
