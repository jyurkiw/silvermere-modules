//! feedback (feedback/feedback.lua): #feedback keeps what an operator typed with the room
//! they stood in, and #debug feedback shows it. The store comes from the pack's own
//! migration (silvermere-testkit's pack_stores), so the tests use the real table.

use crate::combat_flow::{ARENA, kang, lines, world};

use std::sync::Arc;

use silvermere_engine::commands::input::execute_input;
use silvermere_engine::lua::{self, ScriptSetup};
use silvermere_engine::pack_store::{Cell, PackStores, RowOp};
use silvermere_engine::{EngineOutput, PersistRequest, SessionId, World};
use silvermere_script::IdLock;
use silvermere_testkit::pack_stores;
use silvermere_types::enums::MessageLevel;
use silvermere_types::ids::RoomId;

const PACK: &str = include_str!("../pack.toml");
const SCRIPT: &str = include_str!("../feedback.lua");
const TABLE: &str = include_str!("../migrations/postgres/0001_entries.sql");

/// 2025-12-15T08:00:00Z
const NOW: i64 = 1_765_785_600;

fn start(w: &mut World) {
    let sources = [
        (
            "debugger/pack.toml",
            include_str!("../../debugger/pack.toml"),
        ),
        (
            "debugger/debugger.lua",
            include_str!("../../debugger/debugger.lua"),
        ),
        (
            "debugger/commands.lua",
            include_str!("../../debugger/commands.lua"),
        ),
        (
            "debugger/markers.lua",
            include_str!("../../debugger/markers.lua"),
        ),
        ("feedback/pack.toml", PACK),
        ("feedback/feedback.lua", SCRIPT),
    ];
    w.script_setup = Some(Arc::new(ScriptSetup {
        sources: sources
            .iter()
            .map(|(p, t)| (format!("packs/{p}"), (*t).to_string()))
            .collect(),
        memory: 16 * 1024 * 1024,
        budgets: Default::default(),
        lock: IdLock::default(),
    }));
    w.wall = NOW;
    lua::start(w).expect("the packs start");
}

/// The world with the pack and its table, holding the rows `before` left.
fn with_pack(before: Option<&PackStores>) -> World {
    let mut w = world();
    pack_stores::install(&mut w, PACK, &[TABLE]).expect("the pack's store");
    if let Some(before) = before {
        let from = before.get("feedback", "entries").unwrap();
        let to = w.pack_stores.get_mut("feedback", "entries").unwrap();
        for (_, row) in from.rows(None) {
            to.load(None, row.clone());
        }
    }
    start(&mut w);
    w
}

fn sysop(w: &mut World, name: &str) -> SessionId {
    let id = kang(w, name, MessageLevel::High);
    w.session_mut(id).unwrap().flags.sysop = true;
    lines(w, id);
    id
}

fn run(w: &mut World, id: SessionId, typed: &str) -> Vec<String> {
    execute_input(w, id, typed, false);
    lines(w, id)
}

fn text(s: &str) -> Cell {
    Cell::Text(s.into())
}

/// The row the table should hold, its columns in the migration's order.
fn row(id: i64, at: i64, name: &str, room: u32, said: &str, done: bool) -> Vec<Cell> {
    vec![
        Cell::Int(id),
        Cell::Int(at),
        text(name),
        Cell::Int(1),
        Cell::Int(i64::from(room)),
        text(said),
        Cell::Bool(done),
    ]
}

fn rows(w: &World) -> Vec<Vec<Cell>> {
    let s = w.pack_stores.get("feedback", "entries").unwrap();
    s.rows(None).map(|(_, r)| r.clone()).collect()
}

/// The rows sent to the database since the last call.
fn written(w: &mut World) -> Vec<Vec<Cell>> {
    w.take_outbox()
        .into_iter()
        .filter_map(|o| match o {
            EngineOutput::Persist(PersistRequest::PackRow {
                op: RowOp::Upsert(row),
                ..
            }) => Some(row),
            _ => None,
        })
        .collect()
}

fn move_to(w: &mut World, id: SessionId, room: u32) {
    let s = w.session_mut(id).unwrap();
    s.character.as_mut().unwrap().room = RoomId(room);
}

#[test]
fn feedback_is_kept_as_typed_with_the_room() {
    let mut w = with_pack(None);
    let id = sysop(&mut w, "Kasimir");
    written(&mut w);
    let said = "The exit WEST of here  has no description; 100% 'odd', isn't it? \u{e9}";
    execute_input(&mut w, id, &format!("#feedback {said}"), false);
    let want = row(1, NOW, "Kasimir", ARENA, said, false);
    assert_eq!(written(&mut w), std::slice::from_ref(&want));
    assert_eq!(rows(&w), [want]);
    assert_eq!(
        lines(&mut w, id),
        [format!("Noted as 1, for map 1, room {ARENA}.")]
    );
    assert_eq!(
        run(&mut w, id, "#feedback another"),
        [format!("Noted as 2, for map 1, room {ARENA}.")]
    );
    lua::stop();
}

#[test]
fn alone_it_says_how_its_used() {
    let mut w = with_pack(None);
    let id = sysop(&mut w, "Kasimir");
    for typed in ["#feedback", "#feedback   "] {
        let out = run(&mut w, id, typed).join(" ");
        assert!(out.starts_with("#feedback <text> notes it"), "{out}");
    }
    assert!(rows(&w).is_empty());
    let out = run(&mut w, id, "#debug list").join(" ");
    assert!(out.contains("#feedback <text> - notes the text"), "{out}");
    assert!(out.contains("#debug feedback [here] [page]"), "{out}");
    lua::stop();
}

#[test]
fn too_long_is_refused_whole() {
    let mut w = with_pack(None);
    let id = sysop(&mut w, "Kasimir");
    // characters, not bytes
    let most = "\u{e9}".repeat(240);
    run(&mut w, id, &format!("#feedback {most}"));
    assert_eq!(rows(&w), [row(1, NOW, "Kasimir", ARENA, &most, false)]);
    assert_eq!(
        run(&mut w, id, &format!("#feedback {most}x")),
        ["Not saved: that is 241 characters, and 240 is the most."]
    );
    assert_eq!(rows(&w).len(), 1);
    lua::stop();
}

#[test]
fn only_operators_have_it() {
    let mut w = with_pack(None);
    let id = kang(&mut w, "Bors", MessageLevel::High);
    lines(&mut w, id);
    let out = run(&mut w, id, "#feedback the bridge is out");
    assert!(!out.iter().any(|l| l.contains("Noted")), "{out:?}");
    assert!(rows(&w).is_empty());
    // a game operator is one
    w.session_mut(id).unwrap().flags.gameop = true;
    run(&mut w, id, "#feedback the bridge is out");
    assert_eq!(
        rows(&w),
        [row(1, NOW, "Bors", ARENA, "the bridge is out", false)]
    );
    lua::stop();
}

#[test]
fn the_same_second_and_a_restart_keep_every_entry() {
    let mut w = with_pack(None);
    let (a, b) = (sysop(&mut w, "Kasimir"), sysop(&mut w, "Bors"));
    run(&mut w, a, "#feedback one");
    run(&mut w, b, "#feedback one");
    lua::stop();
    let mut w = with_pack(Some(&w.pack_stores));
    let a = sysop(&mut w, "Kasimir");
    run(&mut w, a, "#feedback three");
    assert_eq!(
        rows(&w),
        [
            row(1, NOW, "Kasimir", ARENA, "one", false),
            row(2, NOW, "Bors", ARENA, "one", false),
            row(3, NOW, "Kasimir", ARENA, "three", false),
        ]
    );
    lua::stop();
}

#[test]
fn words_of_the_reader_are_text_after_feedback() {
    let mut w = with_pack(None);
    let id = sysop(&mut w, "Kasimir");
    for said in ["list", "here", "done 1"] {
        run(&mut w, id, &format!("#feedback {said}"));
    }
    let kept: Vec<Cell> = rows(&w).into_iter().map(|r| r[5].clone()).collect();
    assert_eq!(kept, [text("list"), text("here"), text("done 1")]);
    lua::stop();
}

#[test]
fn operators_read_it_newest_first() {
    let mut w = with_pack(None);
    let id = sysop(&mut w, "Kasimir");
    assert_eq!(run(&mut w, id, "#debug feedback"), ["No feedback yet."]);
    for n in 1..=11 {
        run(&mut w, id, &format!("#feedback note {n}"));
    }
    let line = |n: i64| format!("{n} 2025-12-15T08:00:00Z Kasimir 1/{ARENA}: note {n}");
    let mut first = vec!["Feedback, page 1 of 2:".to_string()];
    first.extend((2..=11).rev().map(line));
    assert_eq!(run(&mut w, id, "#debug feedback"), first);
    let second = ["Feedback, page 2 of 2:".to_string(), line(1)];
    // past the last page is the last
    for typed in ["#debug feedback 2", "#debug feedback 99"] {
        assert_eq!(run(&mut w, id, typed), second);
    }
    // another room's
    move_to(&mut w, id, ARENA + 1);
    assert_eq!(
        run(&mut w, id, "#debug feedback here"),
        ["No feedback for this room."]
    );
    run(&mut w, id, "#feedback next door");
    assert_eq!(
        run(&mut w, id, "#debug feedback HERE 1"),
        [
            "Feedback for this room, page 1 of 1:".to_string(),
            format!("12 2025-12-15T08:00:00Z Kasimir 1/{}: next door", ARENA + 1)
        ]
    );
    for typed in ["x", "0", "here x", "done", "done x", "99999999999999999999"] {
        assert_eq!(
            run(&mut w, id, &format!("#debug feedback {typed}")),
            ["#debug feedback [here] [page] | done <id>"],
            "{typed}"
        );
    }
    lua::stop();
}

#[test]
fn an_entry_is_marked_done() {
    let mut w = with_pack(None);
    let id = sysop(&mut w, "Kasimir");
    run(&mut w, id, "#feedback a typo");
    assert_eq!(
        run(&mut w, id, "#debug feedback done 1"),
        ["Feedback 1 is done."]
    );
    assert_eq!(rows(&w), [row(1, NOW, "Kasimir", ARENA, "a typo", true)]);
    assert_eq!(
        run(&mut w, id, "#debug feedback done 2"),
        ["No feedback 2."]
    );
    let out = run(&mut w, id, "#debug feedback");
    assert!(out[1].starts_with("1 (done) 2025"), "{out:?}");
    lua::stop();
}

#[test]
fn without_a_table_it_says_nothing_was_saved() {
    let mut w = world();
    start(&mut w);
    let id = sysop(&mut w, "Kasimir");
    // taken by the command each time, never left to be said aloud
    for _ in 0..3 {
        assert_eq!(
            run(&mut w, id, "#feedback the bridge is out"),
            ["Your feedback was not saved. The server log says why."]
        );
    }
    assert_eq!(
        run(&mut w, id, "#debug feedback"),
        ["The feedback can't be read. The server log says why."]
    );
    assert_eq!(
        run(&mut w, id, "#debug feedback done 1"),
        ["The feedback was not changed. The server log says why."]
    );
    lua::stop();
}
