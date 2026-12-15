//! debugger, D4: #mark sets numbered markers, kept server-wide, with notes added later and
//! an export beside the debug log.

use crate::combat_flow::{ARENA, kang, lines, world};

use std::sync::Arc;

use silvermere_engine::commands::input::execute_input;
use silvermere_engine::lua::{self, DebugSink, ScriptSetup};
use silvermere_engine::{AccountRef, SessionId, World};
use silvermere_script::IdLock;
use silvermere_types::enums::MessageLevel;
use silvermere_types::ids::AccountId;

const PACK: &str = include_str!("../pack.toml");
const CORE: &str = include_str!("../debugger.lua");
const COMMANDS: &str = include_str!("../commands.lua");
const MARKERS: &str = include_str!("../markers.lua");

fn with_pack() -> World {
    let mut w = world();
    w.script_setup = Some(Arc::new(ScriptSetup {
        sources: vec![
            ("packs/debugger/pack.toml".into(), PACK.into()),
            ("packs/debugger/debugger.lua".into(), CORE.into()),
            ("packs/debugger/commands.lua".into(), COMMANDS.into()),
            ("packs/debugger/markers.lua".into(), MARKERS.into()),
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

#[test]
fn markers_are_numbered_noted_listed_and_exported() {
    let dir = std::env::temp_dir().join(format!("sm-dbg-marks-{}", std::process::id()));
    let _ = std::fs::remove_dir_all(&dir);
    let mut w = with_pack();
    let id = sysop(&mut w);
    w.wall = 1_765_785_600;
    let at = format!("Kasimir 1/{ARENA}");
    assert_eq!(
        run(&mut w, id, "#mark orc stuck in the doorway"),
        [format!(
            "[dbg] MARK 0001 2025-12-15T08:00:00Z {at} orc stuck in the doorway"
        )]
    );
    w.wall += 61;
    assert_eq!(
        run(&mut w, id, "#mark"),
        [format!("[dbg] MARK 0002 2025-12-15T08:01:01Z {at}")]
    );
    assert_eq!(
        run(&mut w, id, "#mark note 1 the door was locked"),
        ["Noted on marker 1."]
    );
    assert_eq!(run(&mut w, id, "#mark note 9 nothing"), ["No marker 9."]);
    assert_eq!(
        run(&mut w, id, "#mark note x"),
        ["#mark note <number> <text>"]
    );
    assert_eq!(
        run(&mut w, id, "#mark list"),
        [
            format!("MARK 0001 2025-12-15T08:00:00Z {at} orc stuck in the doorway (1 notes)"),
            format!("MARK 0002 2025-12-15T08:01:01Z {at}"),
        ]
    );
    assert_eq!(
        run(&mut w, id, "#mark export"),
        ["Server debug files are off: the sysop turns them on with [scripts.debug]."]
    );
    w.script_debug = Some(DebugSink {
        dir: dir.clone(),
        max_bytes: 1 << 20,
    });
    assert_eq!(
        run(&mut w, id, "#mark export"),
        ["Exported 2 markers to debugger--kasimir-markers.log."]
    );
    let file = std::fs::read_to_string(dir.join("debugger--kasimir-markers.log")).unwrap();
    let stamp = "2025-12-15T08:01:01Z";
    assert_eq!(
        file,
        format!(
            "{stamp} --- marker export, 2 markers\n\
             {stamp} MARK 0001 2025-12-15T08:00:00Z {at} orc stuck in the doorway\n\
             {stamp}     note: the door was locked\n\
             {stamp} MARK 0002 2025-12-15T08:01:01Z {at}\n"
        )
    );
    let _ = std::fs::remove_dir_all(&dir);
}

#[test]
fn a_marker_goes_into_the_debug_file_in_file_mode() {
    let dir = std::env::temp_dir().join(format!("sm-dbg-markfile-{}", std::process::id()));
    let _ = std::fs::remove_dir_all(&dir);
    let mut w = with_pack();
    let id = sysop(&mut w);
    w.script_debug = Some(DebugSink {
        dir: dir.clone(),
        max_bytes: 1 << 20,
    });
    run(&mut w, id, "#debug mode file");
    run(&mut w, id, "#mark here");
    let file = std::fs::read_to_string(dir.join("debugger--kasimir.log")).unwrap();
    assert!(
        file.lines()
            .last()
            .unwrap()
            .ends_with(&format!("Kasimir 1/{ARENA} here")),
        "{file}"
    );
    let _ = std::fs::remove_dir_all(&dir);
}

#[test]
fn mark_is_no_command_for_players() {
    let mut w = with_pack();
    let id = kang(&mut w, "Kasimir", MessageLevel::High);
    lines(&mut w, id);
    let out = run(&mut w, id, "#mark here");
    assert!(!out.iter().any(|l| l.contains("MARK")), "{out:?}");
}
