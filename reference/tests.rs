//! The function reference (reference/README.md): what's written in the repository is what the
//! source says, both versions of it say the same, and every example and error in it is real.
//!
//! `REFERENCE_WRITE=1 cargo test --test packs reference::` writes the pages again.

use std::path::Path;
use std::sync::Arc;

use silvermere_engine::commands::input::execute_input;
use silvermere_engine::lua::{self, ScriptSetup, rooms};
use silvermere_engine::scheduler::{Ran, Routine, on_fast_tick};
use silvermere_engine::{SessionId, World};
use silvermere_script::{IdLock, Kind};
use silvermere_testkit::pack_stores;
use silvermere_types::enums::MessageLevel;
use silvermere_types::ids::RoomKey;

use crate::combat_flow::{kang, raw};
use crate::quest_tracker::{PACK as TRACKER_PACK, TABLES, TRACKER};
use crate::reference_generate::{Entry, Example, entries, files};

const PACK: &str = r#"
name = "example"
version = "1"
requires = ">=1"
depends = [{ name = "commons" }, { name = "quest_tracker" }, { name = "practice" }]
"#;

/// The practice world with `script` as a pack of its own, running.
fn load(script: &str) -> Result<World, String> {
    let mut w = crate::combat_flow::world();
    pack_stores::install(&mut w, TRACKER_PACK, &[TABLES]).map_err(|e| e.to_string())?;
    let mut sources = crate::commons::sources();
    for (file, text) in [
        ("quest_tracker/pack.toml", TRACKER_PACK),
        ("quest_tracker/tracker.lua", TRACKER),
        ("practice/pack.toml", include_str!("practice/pack.toml")),
        (
            "practice/practice.lua",
            include_str!("practice/practice.lua"),
        ),
        ("example/pack.toml", PACK),
        ("example/example.lua", script),
    ] {
        sources.push((format!("packs/{file}"), text.to_string()));
    }
    w.script_setup = Some(Arc::new(ScriptSetup {
        sources,
        memory: 16 * 1024 * 1024,
        budgets: Default::default(),
        lock: IdLock::default(),
    }));
    lua::define_into_world(&mut w)?;
    lua::start(&mut w)?;
    Ok(w)
}

/// Ann, standing in the practice yard.
fn ann(w: &mut World) -> SessionId {
    let lock = &w.script_setup.as_ref().unwrap().lock;
    let yard = lock
        .entries()
        .find(|(kind, name, _)| *kind == Kind::Room && *name == "practice:yard")
        .map(|(.., n)| silvermere_script::ids::room_key(n))
        .expect("the yard");
    let id = kang(w, "Ann", MessageLevel::High);
    let account = w.session(id).unwrap().account.as_ref().unwrap().id;
    w.pack_stores.load_character(account, Vec::new());
    let c = w.session_mut(id).unwrap().character.as_mut().unwrap();
    let key = RoomKey::new(yard.0, yard.1);
    (c.map, c.room) = (key.map, key.room);
    screen(w, id);
    id
}

/// What `id` was told since the last call, as a terminal shows it: colours off, the prompt left
/// out, and the backspaces the game sends played.
fn screen(w: &mut World, id: SessionId) -> Vec<String> {
    let text = raw(w, id).replace("\x1b[79D\x1b[K", "\r\n");
    let mut shown = String::new();
    for c in crate::support::strip_ansi(&text).chars() {
        match c {
            '\u{8}' => {
                shown.pop();
            }
            '\u{7}' => {}
            c => shown.push(c),
        }
    }
    shown
        .split("\r\n")
        .map(|l| l.trim_end().to_string())
        .filter(|l| !l.is_empty() && !l.starts_with("[HP="))
        .collect()
}

/// One second of the game; whether a combat round was in it.
fn second(w: &mut World) -> bool {
    w.wall += 1;
    let report = on_fast_tick(w);
    rooms::run_queued(w);
    report.ran.contains(&Ran::Routine(Routine::Energy))
}

/// Plays a transcript's own lines, and answers with the whole transcript as it went.
fn play(x: &Example) -> Vec<String> {
    let mut w = load(&x.code).unwrap_or_else(|e| panic!("{}: {e}", x.title));
    let id = ann(&mut w);
    let mut out = Vec::new();
    for step in &x.transcript {
        if let Some(typed) = step.strip_prefix("> ") {
            execute_input(&mut w, id, typed, false);
            rooms::run_queued(&mut w);
            // a walk takes a moment
            for _ in 0..2 {
                second(&mut w);
            }
        } else if step == "[a round passes]" {
            while !second(&mut w) {}
        } else {
            continue;
        }
        out.push(step.clone());
        out.extend(screen(&mut w, id));
    }
    lua::stop();
    out
}

#[test]
fn what_is_in_the_repository_is_what_the_source_says() {
    let root = Path::new(env!("CARGO_MANIFEST_DIR"));
    let write = std::env::var_os("REFERENCE_WRITE").is_some();
    for (path, text) in files() {
        let at = root.join(&path);
        if write {
            std::fs::write(&at, &text).unwrap();
        }
        let have = std::fs::read_to_string(&at)
            .unwrap_or_default()
            .replace("\r\n", "\n");
        assert!(
            have == text,
            "{path} is out of date: run REFERENCE_WRITE=1 cargo test --test packs reference::"
        );
        let summary = include_str!("../book/src/SUMMARY.md");
        if let Some(page) = path.strip_prefix("book/src/") {
            assert!(
                summary.contains(&format!("({page})")),
                "SUMMARY.md has no {page}"
            );
        }
    }
}

/// Every piece of text an entry has: what both versions must say.
fn facts(e: &Entry) -> Vec<String> {
    let mut out = vec![
        e.summary.clone(),
        e.syntax.clone(),
        e.tier.clone(),
        e.about.clone(),
    ];
    out.push(e.returns_text.clone());
    for v in e
        .params
        .iter()
        .chain(&e.returns)
        .chain(e.tables.iter().flat_map(|t| &t.1))
    {
        out.extend([v.name.clone(), v.kind.clone(), v.text.clone()]);
    }
    for p in e.errors.iter().chain(&e.mistakes) {
        out.extend([p.title.clone(), p.text.clone()]);
    }
    for x in &e.examples {
        out.extend([x.title.clone(), x.code.clone(), x.transcript.join("\n")]);
        out.extend(x.notes.clone());
    }
    out.extend(e.see.clone());
    out
}

#[test]
fn both_versions_say_the_same() {
    let files = files();
    // without what a table escapes, how a long type is split, or how a name is linked
    let plain = |s: &str| {
        s.replace("` \\| `", "|")
            .replace("\\|", "|")
            .replace("[[", "`")
            .replace("]]", "`")
    };
    for e in entries() {
        let slug = e.name.replace(['.', ':'], "-");
        let mut book = plain(&files[&format!("book/src/reference/{slug}.md")]);
        for other in entries() {
            let to = other.name.replace(['.', ':'], "-");
            book = book.replace(
                &format!("[`{}`]({to}.md)", other.name),
                &format!("`{}`", other.name),
            );
        }
        let area = &files[&format!("reference/agent/{}.md", e.area.replace(' ', "_"))];
        let at = area.find(&format!("## {}\n", e.name)).expect("the entry");
        let agent = area[at + 3..].split("\n## ").next().unwrap();
        for fact in facts(&e) {
            let fact = plain(&fact);
            assert!(
                book.contains(&fact),
                "{}: the book doesn't say: {fact}",
                e.name
            );
            assert!(
                agent.contains(&fact),
                "{}: the agents' file doesn't say: {fact}",
                e.name
            );
        }
    }
}

#[test]
fn every_example_goes_as_written() {
    let mut wrong = String::new();
    for e in entries() {
        for x in &e.examples {
            let got = play(x);
            if got != x.transcript {
                wrong += &format!("\n== {}: {}\n{}\n", e.name, x.title, got.join("\n"));
            }
        }
    }
    assert!(wrong.is_empty(), "these went another way:\n{wrong}");
}

#[test]
fn every_error_is_the_one_listed() {
    let mut wrong = String::new();
    for e in entries() {
        for x in &e.errors {
            // the names the calls use
            let script = format!(
                "local rooms = sm.require('packs.commons.commons').rooms
                 local quests = sm.require('packs.quest_tracker.tracker').for_pack('example')
                 local f, g = function() end, rooms.graph()
                 local ok, err = pcall(function() {} end)
                 ERROR = ok and 'no error' or tostring(err)",
                x.title
            );
            // some come only in play, so both runs go on and the last one's is read
            let got = match load(&script) {
                Ok(_) => lua::host().unwrap().global::<String>("ERROR").unwrap(),
                Err(e) => e,
            };
            lua::stop();
            // without the file and line it names
            let got = got.lines().next().unwrap_or_default();
            let got = got.split_once(": ").map_or(got, |(at, rest)| {
                if at.contains("example.lua") {
                    rest
                } else {
                    got
                }
            });
            if got != x.text {
                wrong += &format!("\n== {}: {}\n{got}\n", e.name, x.title);
            }
        }
    }
    assert!(wrong.is_empty(), "these say something else:\n{wrong}");
}
