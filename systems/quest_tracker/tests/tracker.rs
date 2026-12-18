//! The quest_tracker pack (tracker.lua) on the combat_flow fixture: a quest pack defines its
//! quests, the first call in play syncs them into the tracker's tables, kills count for the
//! players a quest credits, and the pack starts, checks and finishes its quests. The stores
//! come from the pack's own migration (silvermere-testkit's pack_stores), so the tests use
//! the real schema.

use crate::combat_flow::{ARENA, KOBOLD, RAT, kang, lines, spawn, world};

use std::sync::Arc;

use silvermere_engine::lua::{self, ScriptSetup};
use silvermere_engine::pack_store::{Cell, RowOp};
use silvermere_engine::{EngineOutput, PersistRequest, SessionId, World};
use silvermere_script::mlua::{IntoLuaMulti, Value};
use silvermere_script::{IdLock, Tier};
use silvermere_testkit::pack_stores;
use silvermere_types::enums::MessageLevel;
use silvermere_types::ids::{AccountId, ActiveMonsterId};

pub const PACK: &str = include_str!("../pack.toml");
pub const TRACKER: &str = include_str!("../tracker.lua");
pub const TABLES: &str = include_str!("../migrations/postgres/0001_tables.sql");

const QUEST_PACK: &str = r#"
name = "orc_quests"
version = "1"
requires = ">=1"
depends = [{ name = "quest_tracker" }]
"#;

/// A quest pack, as a pack author would write one, and hooks for the tests to drive it.
const QUESTS: &str = r#"
local tracker = sm.require('packs.quest_tracker.tracker')
local quests = tracker.for_pack('orc_quests')

quests.define{
  key = 'rats', name = 'Rat catcher', description = 'Kill two rats in the arena.',
  objectives = {
    { id = 'rats', kind = 'kill', count = 2, monsters = { 1 },
      where = { map = 1, rooms = { 2150 } }, text = 'Rats killed in the arena' },
  },
}
quests.define{
  key = 'kobold', name = 'The kobold', description = 'Kill the kobold, with friends.',
  general = { reward = 50 }, ui_tracking = { opt_out = true },
  objectives = { { id = 'k', kind = 'kill_named', monster = 7, text = 'The kobold slain' } },
  -- everyone in the room gets the kill
  credit = function(m) return sm.room.players(m.map, m.room) end,
}

local function call(name, f)
  sm.on(name, function(p, key, a) return f(p, key, a) end)
end
call('start', function(p, key) return quests.start(p, key) end)
call('state', function(p, key) return quests.state(p, key) or 'none' end)
call('done', function(p, key) return quests.done(p, key) end)
call('finish', function(p, key) return quests.finish(p, key) end)
call('progress', function(p, key, id)
  local n, of = quests.progress(p, key, id)
  return n .. '/' .. of
end)
call('note', function(p, key, text)
  quests.set_data(p, key, { note = text })
  quests.set_flags(p, key, 5)
  local d = quests.data(p, key)
  return d.note .. '|' .. quests.flags(p, key) .. '|' .. (d.objectives == nil and 'hidden' or 'shown')
end)
call('try', function(p, key, what)
  local ok, e = pcall(function()
    if what == 'objectives' then quests.set_data(p, key, { objectives = 1 }) end
    if what == 'define' then quests.define{ key = 'late', name = 'x', description = 'y' } end
    if what == 'unknown' then quests.start(p, 'nope') end
  end)
  return ok and 'ok' or tostring(e):match('[^\n]*')
end)
"#;

/// The fixture world with the tracker, its stores and the quest pack running.
fn with_tracker() -> World {
    with_quests(QUESTS)
}

fn with_quests(quests: &str) -> World {
    let mut w = world();
    pack_stores::install(&mut w, PACK, &[TABLES]).expect("the tracker's stores");
    w.script_setup = Some(Arc::new(ScriptSetup {
        sources: vec![
            ("packs/quest_tracker/pack.toml".into(), PACK.into()),
            ("packs/quest_tracker/tracker.lua".into(), TRACKER.into()),
            ("packs/orc_quests/pack.toml".into(), QUEST_PACK.into()),
            ("packs/orc_quests/orc_quests.lua".into(), quests.into()),
        ],
        memory: 16 * 1024 * 1024,
        budgets: Default::default(),
        lock: IdLock::default(),
    }));
    lua::start(&mut w).expect("the tracker and the quest pack start");
    w
}

/// A player in the arena whose character rows are loaded, as a login loads them.
fn player(w: &mut World, name: &str) -> SessionId {
    let id = kang(w, name, MessageLevel::High);
    let account = w.session(id).unwrap().account.as_ref().unwrap().id;
    w.pack_stores.load_character(account, Vec::new());
    id
}

fn call(w: &mut World, event: &str, p: SessionId, key: &str, arg: &str) -> String {
    let out = lua::fire(w, event, Tier::Action, |h, lua| {
        (h.player(p)?, key, arg).into_lua_multi(lua)
    });
    match out.into_iter().next() {
        Some(Value::String(s)) => s.to_string_lossy(),
        Some(Value::Boolean(b)) => b.to_string(),
        other => format!("{other:?}"),
    }
}

fn kill(w: &mut World, kind: silvermere_types::ids::MonsterNo, n: u16, by: SessionId) {
    let mon: ActiveMonsterId = spawn(w, kind, ARENA, n);
    for m in w.active_monsters.values_mut() {
        if m.number == mon {
            m.hp = 0;
        }
    }
    silvermere_engine::combat::kill_monster::check_kill_monster(w, mon, Some(by));
}

/// The tracker's writes, as (store, op).
fn writes(w: &mut World) -> Vec<(String, Option<i64>, RowOp)> {
    w.take_outbox()
        .into_iter()
        .filter_map(|o| match o {
            EngineOutput::Persist(PersistRequest::PackRow { store, account, op }) => {
                Some((store.name.clone(), account.map(|a| a.0), op))
            }
            _ => None,
        })
        .collect()
}

fn quest_lines(w: &mut World, p: SessionId) -> Vec<String> {
    lines(w, p)
        .into_iter()
        .filter(|l| l.contains("Rats killed") || l.contains("kobold slain"))
        .collect()
}

#[test]
fn the_first_call_in_play_numbers_the_pack_and_writes_its_quests() {
    let mut w = with_tracker();
    let p = player(&mut w, "Devin");
    w.take_outbox();
    assert_eq!(call(&mut w, "state", p, "rats", ""), "none");
    let got = writes(&mut w);
    assert_eq!(
        got[0],
        (
            "packs".into(),
            None,
            RowOp::Upsert(vec![Cell::Int(1), Cell::Text("orc_quests".into())])
        )
    );
    let quests: Vec<&Vec<Cell>> = got
        .iter()
        .filter(|(s, ..)| s == "quests")
        .map(|(_, _, op)| match op {
            RowOp::Upsert(r) => r,
            other => panic!("{other:?}"),
        })
        .collect();
    assert_eq!(quests.len(), 2, "{got:?}");
    // columns: pack_id, quest_key, name, short_name, description, series, step, general,
    // ui_opt_out, retired; quests are written in key order
    let kobold = quests[0];
    assert_eq!(kobold[1], Cell::Text("kobold".into()));
    assert_eq!(
        kobold[3],
        Cell::Text("The kobold".into()),
        "short_name defaults to the name"
    );
    assert_eq!(kobold[5], Cell::Null);
    assert_eq!(kobold[7], Cell::Json(serde_json::json!({"reward": 50})));
    assert_eq!(kobold[8], Cell::Bool(true), "ui_tracking.opt_out");
    assert_eq!(quests[1][8], Cell::Bool(false));
    assert_eq!(quests[1][9], Cell::Bool(false));
    // once only, and nothing is written when nothing changed
    call(&mut w, "state", p, "rats", "");
    assert!(writes(&mut w).is_empty());
    lua::stop();
}

#[test]
fn kills_count_for_a_started_quest_with_a_line_each_and_stop_when_met() {
    let mut w = with_tracker();
    let p = player(&mut w, "Devin");
    // not started: a kill counts for nothing and says nothing
    kill(&mut w, RAT, 1, p);
    assert!(quest_lines(&mut w, p).is_empty());
    assert_eq!(call(&mut w, "start", p, "rats", ""), "true");
    assert_eq!(
        call(&mut w, "start", p, "rats", ""),
        "false",
        "already started"
    );
    assert_eq!(call(&mut w, "state", p, "rats", ""), "active");
    w.take_outbox();
    kill(&mut w, RAT, 2, p);
    assert_eq!(quest_lines(&mut w, p), ["Rats killed in the arena: 1/2"]);
    let got = writes(&mut w);
    let account = w.session(p).unwrap().account.as_ref().unwrap().id.0;
    assert_eq!(got.len(), 1, "{got:?}");
    let (store, acct, RowOp::Upsert(row)) = &got[0] else {
        panic!("{got:?}")
    };
    assert_eq!(
        (store.as_str(), *acct),
        ("quest_character_data", Some(account))
    );
    // pack_id, quest_key, character_id (the server's), complete, status_flags, status_json
    assert_eq!(row[2], Cell::Null);
    assert_eq!(
        row[5],
        Cell::Json(serde_json::json!({"objectives": {"rats": 1}}))
    );
    assert_eq!(call(&mut w, "done", p, "rats", ""), "false");
    kill(&mut w, RAT, 3, p);
    assert_eq!(quest_lines(&mut w, p), ["Rats killed in the arena: done"]);
    kill(&mut w, RAT, 4, p);
    assert!(quest_lines(&mut w, p).is_empty(), "met: no more counting");
    assert_eq!(call(&mut w, "progress", p, "rats", "rats"), "2/2");
    assert_eq!(call(&mut w, "done", p, "rats", ""), "true");
    assert_eq!(call(&mut w, "finish", p, "rats", ""), "true");
    assert_eq!(call(&mut w, "state", p, "rats", ""), "complete");
    assert_eq!(call(&mut w, "finish", p, "rats", ""), "false");
    assert_eq!(
        call(&mut w, "done", p, "rats", ""),
        "false",
        "complete isn't active"
    );
    lua::stop();
}

#[test]
fn a_quests_credit_decides_who_a_kill_counts_for() {
    let mut w = with_tracker();
    let (a, b) = (player(&mut w, "Devin"), player(&mut w, "Ayla"));
    for p in [a, b] {
        call(&mut w, "start", p, "kobold", "");
    }
    // the kobold quest credits everyone in the room, so Ayla counts Devin's kill
    kill(&mut w, KOBOLD, 1, a);
    assert_eq!(quest_lines(&mut w, a), ["The kobold slain: done"]);
    assert_eq!(quest_lines(&mut w, b), ["The kobold slain: done"]);
    // the rat quest credits the killer alone
    for p in [a, b] {
        call(&mut w, "start", p, "rats", "");
    }
    kill(&mut w, RAT, 2, a);
    assert_eq!(call(&mut w, "progress", a, "rats", "rats"), "1/2");
    assert_eq!(call(&mut w, "progress", b, "rats", "rats"), "0/2");
    lua::stop();
}

#[test]
fn a_packs_own_data_and_flags_sit_beside_the_counts() {
    let mut w = with_tracker();
    let p = player(&mut w, "Devin");
    call(&mut w, "start", p, "rats", "");
    kill(&mut w, RAT, 1, p);
    assert_eq!(
        call(&mut w, "note", p, "rats", "met Janus"),
        "met Janus|5|hidden"
    );
    assert_eq!(
        call(&mut w, "progress", p, "rats", "rats"),
        "1/2",
        "the count is kept"
    );
    assert!(
        call(&mut w, "try", p, "rats", "objectives").contains("'objectives' is the tracker's own")
    );
    assert!(
        call(&mut w, "try", p, "rats", "define").contains("define quests when your pack loads")
    );
    assert!(
        call(&mut w, "try", p, "rats", "unknown").contains("pack orc_quests has no quest 'nope'")
    );
    lua::stop();
}

#[test]
fn a_quest_no_pack_defines_any_more_is_retired_and_its_progress_kept() {
    let mut w = with_tracker();
    // from an earlier start: pack 1 is orc_quests, and it had a quest it no longer defines
    let packs = w.pack_stores.get_mut("quest_tracker", "packs").unwrap();
    packs.load(None, vec![Cell::Int(1), Cell::Text("orc_quests".into())]);
    let quests = w.pack_stores.get_mut("quest_tracker", "quests").unwrap();
    quests.load(
        None,
        vec![
            Cell::Int(1),
            Cell::Text("old".into()),
            Cell::Text("An old quest".into()),
            Cell::Text("Old".into()),
            Cell::Text("Gone now.".into()),
            Cell::Null,
            Cell::Int(0),
            Cell::Null,
            Cell::Bool(false),
            Cell::Bool(false),
        ],
    );
    let p = player(&mut w, "Devin");
    w.take_outbox();
    call(&mut w, "state", p, "rats", "");
    let got = writes(&mut w);
    assert!(
        !got.iter().any(|(s, ..)| s == "packs"),
        "pack 1 is kept: {got:?}"
    );
    let retired: Vec<&RowOp> = got
        .iter()
        .filter(|(s, _, op)| {
            s == "quests" && matches!(op, RowOp::Upsert(r) if r[1] == Cell::Text("old".into()))
        })
        .map(|(_, _, op)| op)
        .collect();
    let [RowOp::Upsert(row)] = retired.as_slice() else {
        panic!("{got:?}")
    };
    assert_eq!(row[9], Cell::Bool(true), "retired");
    assert!(
        !got.iter().any(|(_, _, op)| matches!(op, RowOp::Delete(_))),
        "nothing deleted"
    );
    lua::stop();
}

#[test]
fn a_bad_definition_stops_the_pack_and_says_what_to_fix() {
    for (quests, says) in [
        (
            "q.define{ key = 'muchtoolong', name = 'x', description = 'y' }",
            "1 to 8 of a-z",
        ),
        (
            "q.define{ key = 'a', name = 'x' }",
            "description is what the quest is about",
        ),
        (
            "q.define{ key = 'a', name = 'x', description = 'y', objectives = { { id = 'o', kind = 'kill', text = 't' } } }",
            "a kill objective has a count",
        ),
        (
            "q.define{ key = 'a', name = 'x', description = 'y', renamed_from = 'b' }",
            "renamed_from is not supported yet",
        ),
        (
            "q.define{ key = 'a', name = string.rep('x', 30), description = 'y' }",
            "short_name is at most 27 characters",
        ),
    ] {
        let mut w = world();
        pack_stores::install(&mut w, PACK, &[TABLES]).unwrap();
        let script = format!(
            "local q = sm.require('packs.quest_tracker.tracker').for_pack('orc_quests')\n{quests}"
        );
        w.script_setup = Some(Arc::new(ScriptSetup {
            sources: vec![
                ("packs/quest_tracker/pack.toml".into(), PACK.into()),
                ("packs/quest_tracker/tracker.lua".into(), TRACKER.into()),
                ("packs/orc_quests/pack.toml".into(), QUEST_PACK.into()),
                ("packs/orc_quests/orc_quests.lua".into(), script),
            ],
            memory: 16 * 1024 * 1024,
            budgets: Default::default(),
            lock: IdLock::default(),
        }));
        let e = lua::start(&mut w).expect_err(quests);
        assert!(e.to_string().contains(says), "{quests}: {e}");
        lua::stop();
    }
}

#[test]
fn quests_lists_the_quests_in_progress_with_their_counts() {
    let mut w = with_tracker();
    let p = player(&mut w, "Devin");
    let quests = |w: &mut World| {
        lines(w, p);
        silvermere_engine::commands::input::execute_input(w, p, "quests", false);
        lines(w, p).join("\n")
    };
    assert!(quests(&mut w).contains("You have no quests in progress."));
    call(&mut w, "start", p, "rats", "");
    call(&mut w, "start", p, "kobold", "");
    kill(&mut w, RAT, 1, p);
    let seen = quests(&mut w);
    assert!(seen.contains("Your quests:"), "{seen}");
    assert!(seen.contains("Rat catcher"), "{seen}");
    assert!(seen.contains("Rats killed in the arena: 1/2"), "{seen}");
    assert!(
        !seen.contains("kobold"),
        "the kobold quest opts out of the display: {seen}"
    );
    kill(&mut w, RAT, 2, p);
    assert!(quests(&mut w).contains("Rats killed in the arena: 2/2"));
    call(&mut w, "finish", p, "rats", "");
    let seen = quests(&mut w);
    assert!(seen.contains("You have no quests in progress."), "{seen}");
    lua::stop();
}

#[test]
fn the_tracker_is_called_by_account_and_kills_without_a_player_count_for_no_one() {
    let mut w = with_tracker();
    let p = player(&mut w, "Devin");
    let account = w.session(p).unwrap().account.as_ref().unwrap().id;
    assert_eq!(account, AccountId(i64::from(p.0) + 1));
    call(&mut w, "start", p, "rats", "");
    // a rat that dies with no killer (a room's damage, say)
    let mon = spawn(&mut w, RAT, ARENA, 9);
    for m in w.active_monsters.values_mut() {
        if m.number == mon {
            m.hp = 0;
        }
    }
    silvermere_engine::combat::kill_monster::check_kill_monster(&mut w, mon, None);
    assert_eq!(call(&mut w, "progress", p, "rats", "rats"), "0/2");
    lua::stop();
}
