//! debugger (debugger/debugger.lua), D1: packs register feeds and log to them; a character
//! subscribed to a feed at a level sees that level's lines and quieter ones, tagged.

use crate::combat_flow::{kang, lines, world};

use std::sync::Arc;

use silvermere_engine::World;
use silvermere_engine::lua::{self, ScriptSetup};
use silvermere_script::mlua::IntoLuaMulti;
use silvermere_script::{IdLock, Tier};
use silvermere_types::enums::MessageLevel;

const PACK: &str = include_str!("../pack.toml");
const SCRIPT: &str = include_str!("../debugger.lua");

// a pack that logs through the debugger, and lets the test subscribe a player
const WAR: &str = r#"
local dbg = sm.require('packs.debugger.debugger')
dbg.register('war', { feeds = { spawns = 'what spawns', ai = 'monster choices' } })
log = {}
sm.on('sub', function(p, feed, level)
  local ok, why = dbg.subscribe(p, 'war', feed, level)
  log[#log + 1] = ok and table.concat(ok, ',') or why
end)
sm.on('unsub', function(p, feed) log[#log + 1] = tostring(dbg.unsubscribe(p, 'war', feed)) end)
sm.on('ping', function(p)
  log[#log + 1] = tostring(dbg.wanted('war', 'spawns'))
  dbg.log('war', 'spawns', 'info', 'made %s', 'an orc')
  dbg.log('war', 'spawns', 'trace', 'pool of %d', 3)
  dbg.log('war', 'ai', 'error', 'no target')
  dbg.log('war', 'ai', 'info', 'bad %d format', 'x')
end)
sm.on('long', function() dbg.log('war', 'spawns', 'info', string.rep('word ', 40)) end)
sm.on('war_list', function()
  for _, p in ipairs(dbg.packs()) do
    for _, f in ipairs(p.feeds) do log[#log + 1] = p.pack .. '.' .. f.name .. ' ' .. f.description end
  end
end)
"#;

fn with_pack() -> World {
    let mut w = world();
    w.script_setup = Some(Arc::new(ScriptSetup {
        sources: vec![
            ("packs/debugger/pack.toml".into(), PACK.into()),
            ("packs/debugger/debugger.lua".into(), SCRIPT.into()),
            ("packs/war/war.lua".into(), WAR.into()),
        ],
        memory: 16 * 1024 * 1024,
        budgets: Default::default(),
        lock: IdLock::default(),
    }));
    lua::start(&mut w).expect("the pack starts");
    w
}

fn call(
    w: &mut World,
    event: &str,
    id: silvermere_engine::SessionId,
    a: Option<&str>,
    b: Option<&str>,
) {
    lua::fire(w, event, Tier::Event, |h, lua| {
        (h.player(id)?, a, b).into_lua_multi(lua)
    });
}

fn log() -> Vec<String> {
    let v: Vec<String> = lua::host().unwrap().global("log").unwrap();
    v
}

#[test]
fn nobody_subscribed_sees_nothing_and_a_subscriber_sees_their_levels() {
    let mut w = with_pack();
    let id = kang(&mut w, "Kasimir", MessageLevel::High);
    lines(&mut w, id);
    call(&mut w, "ping", id, None, None);
    assert!(lines(&mut w, id).is_empty());

    // info on every feed of the pack: no trace lines
    call(&mut w, "sub", id, None, None);
    call(&mut w, "ping", id, None, None);
    assert_eq!(
        lines(&mut w, id),
        [
            "[dbg] war.spawns info: made an orc",
            "[dbg] war.ai error: no target",
            "[dbg] war.ai info: bad %d format (bad format: bad argument #2 to",
            "[dbg]   'string.format' (number expected, got string))",
        ]
    );
    // trace on spawns only
    call(&mut w, "sub", id, Some("spawns"), Some("trace"));
    call(&mut w, "unsub", id, Some("ai"), None);
    call(&mut w, "ping", id, None, None);
    assert_eq!(
        lines(&mut w, id),
        [
            "[dbg] war.spawns info: made an orc",
            "[dbg] war.spawns trace: pool of 3"
        ]
    );
    assert_eq!(log(), ["false", "ai,spawns", "true", "spawns", "1", "true"]);
}

#[test]
fn bad_subscriptions_say_why_and_packs_list_their_feeds() {
    let mut w = with_pack();
    let id = kang(&mut w, "Kasimir", MessageLevel::High);
    call(&mut w, "sub", id, Some("weather"), None);
    call(&mut w, "sub", id, None, Some("loud"));
    call(&mut w, "war_list", id, None, None);
    assert_eq!(
        log(),
        [
            "war has no feed weather",
            "no level loud (error, info, trace)",
            "war.ai monster choices",
            "war.spawns what spawns",
        ]
    );
}

#[test]
fn logging_out_drops_the_subscriptions() {
    let mut w = with_pack();
    let id = kang(&mut w, "Kasimir", MessageLevel::High);
    call(&mut w, "sub", id, None, None);
    lua::on_logout(&mut w, id);
    call(&mut w, "ping", id, None, None);
    assert_eq!(log()[1], "false");
}

// the game wraps at 79 columns: a long line is split at spaces so every piece keeps its
// tag and fits, the later pieces indented
#[test]
fn long_lines_are_split_so_each_piece_keeps_the_tag() {
    let mut w = with_pack();
    let id = kang(&mut w, "Kasimir", MessageLevel::High);
    lines(&mut w, id);
    call(&mut w, "sub", id, Some("spawns"), Some("trace"));
    lua::fire(&mut w, "long", Tier::Event, |h, lua| {
        h.player(id)?.into_lua_multi(lua)
    });
    let out = lines(&mut w, id);
    assert!(out.len() >= 3, "{out:?}");
    for l in &out {
        assert!(l.starts_with("[dbg] "), "{l:?}");
        assert!(l.chars().count() <= 79, "{l:?}");
    }
    let joined: Vec<&str> = out
        .iter()
        .flat_map(|l| l["[dbg] ".len()..].split_whitespace())
        .collect();
    assert_eq!(joined.iter().filter(|w| **w == "word").count(), 40);
}
