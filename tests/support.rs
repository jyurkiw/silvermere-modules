//! Helpers the definition tests share (silvermere-script's own test support).

use silvermere_script::{Limits, Vm};

/// A fresh VM with the default limits.
pub fn vm() -> Vm {
    Vm::new(Limits::default()).expect("a new VM")
}

/// The help_format library's script and where a pack requires it from.
pub const HELP_FORMAT_PATH: &str = "packs/help_format/help_format.lua";
pub const HELP_FORMAT: &str = include_str!("../tools/help_format/help_format.lua");

/// The help_format library, for loading beside a pack that requires it.
pub fn help_format() -> (String, String) {
    (HELP_FORMAT_PATH.into(), HELP_FORMAT.into())
}

/// `text` without its ANSI colour codes (`ESC [ ... m`) and the screen clear (`ESC [ 2J`).
pub fn strip_ansi(text: &str) -> String {
    let mut out = String::new();
    let mut chars = text.chars();
    while let Some(c) = chars.next() {
        if c == '\u{1b}' {
            for d in chars.by_ref() {
                if d.is_ascii_alphabetic() {
                    break;
                }
            }
        } else {
            out.push(c);
        }
    }
    out
}

/// The rows of a boxed help topic as they look on screen: colour codes gone, split at the
/// line ends, the blank line the screen clear starts with dropped.
pub fn screen_rows(text: &str) -> Vec<String> {
    strip_ansi(text)
        .split("\r\n")
        .skip_while(|l| l.is_empty())
        .filter(|l| !l.is_empty())
        .map(str::to_string)
        .collect()
}

/// What the world's scripts define, found by running them again, as the tools that show the world
/// do: the lairs they say they fill (`lairs`) and the spells they cast for monsters (`casts`).
pub fn definitions(w: &silvermere_engine::World) -> silvermere_script::Definitions {
    use silvermere_rules::rng::SeededRng;
    use silvermere_script::{Kind, StockNames, load_sources};
    let setup = w.script_setup.as_ref().expect("scripts");
    // the world as it was before the scripts: without the records the lock names
    let made: std::collections::HashSet<(Kind, i64)> =
        setup.lock.entries().map(|(k, _, n)| (k, n)).collect();
    let mut names = StockNames::default();
    let mut add = |kind, n: i64, name: &str| {
        if !made.contains(&(kind, n)) {
            names.add(kind, n, name);
        }
    };
    for c in w.classes.values() {
        add(Kind::Class, i64::from(c.number.0), &c.name);
    }
    for i in w.items.values() {
        add(Kind::Item, i64::from(i.number.0), &i.name);
    }
    for s in w.shops.values() {
        add(Kind::Shop, i64::from(s.number.0), &s.name);
    }
    for s in w.spells.values() {
        add(Kind::Spell, i64::from(s.number.0), &s.name);
    }
    for m in w.monsters.values() {
        add(Kind::Monster, i64::from(m.number.0), &m.name);
    }
    for k in w.rooms.keys() {
        let n = silvermere_script::ids::room_number(k.map.0, k.room.0);
        if !made.contains(&(Kind::Room, n)) {
            names.add_room(k.map.0, k.room.0);
        }
    }
    let vm = vm();
    let col = silvermere_script::define::install(vm.lua(), setup.lock.clone(), names).unwrap();
    load_sources(&vm, &setup.sources, &mut SeededRng::new(0)).expect("the scripts load");
    col.finish().expect("the definitions are whole").0
}

/// The lairs the world's scripts say they fill (`sm.define.lair`).
pub fn declared_lairs(w: &silvermere_engine::World) -> Vec<silvermere_script::ScriptedLair> {
    definitions(w).lairs
}

/// The JSON records of the pack in `folder` ("classes/kensei"), under the paths a server loads
/// them by. They go before the pack's Lua.
pub fn records(folder: &str) -> Vec<(String, String)> {
    let root = std::path::Path::new(env!("CARGO_MANIFEST_DIR")).join(folder);
    let pack = root.file_name().unwrap().to_str().unwrap().to_string();
    let mut all = Vec::new();
    for kind in std::fs::read_dir(&root).unwrap().flatten() {
        let name = kind.file_name().into_string().unwrap();
        if !kind.path().is_dir() || name == "tests" || name == "design" {
            continue;
        }
        for file in std::fs::read_dir(kind.path()).unwrap().flatten() {
            let path = file.path();
            if path.extension().is_some_and(|e| e == "json") {
                let file = file.file_name().into_string().unwrap();
                let text = std::fs::read_to_string(&path).unwrap();
                all.push((format!("packs/{pack}/{name}/{file}"), text));
            }
        }
    }
    all.sort();
    assert!(!all.is_empty(), "{folder} has no JSON records");
    all
}
