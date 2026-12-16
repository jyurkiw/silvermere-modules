//! The Armsman's debug feeds (phase 5 of silvermere-lua design/debug-plan.md): with the
//! debugger installed and an Armsman subscribed, tactic, maneuver and combat lines show.
//! armsman/debug.md says what each line means.

use crate::combat_flow::{ARENA, RAT, kang, lines, monster_round, spawn, world};

use std::sync::Arc;

use silvermere_engine::commands::input::execute_input;
use silvermere_engine::lua::{self, ScriptSetup};
use silvermere_engine::{SessionId, World};
use silvermere_script::IdLock;
use silvermere_types::enums::MessageLevel;
use silvermere_types::ids::ClassNo;

const ARMSMAN: &str = include_str!("../armsman.lua");
const DEBUGGER: &str = include_str!("../../../tools/debugger/debugger.lua");
const COMMANDS: &str = include_str!("../../../tools/debugger/commands.lua");

fn setup() -> World {
    let mut w = world();
    let mut cls = w.classes.values().next().unwrap().clone();
    cls.number = ClassNo(21);
    cls.name = "Armsman".into();
    w.classes.insert(cls.number, cls);
    w.script_setup = Some(Arc::new(ScriptSetup {
        sources: vec![
            crate::support::help_format(),
            ("packs/debugger/debugger.lua".into(), DEBUGGER.into()),
            ("packs/debugger/commands.lua".into(), COMMANDS.into()),
            ("packs/armsman/armsman.lua".into(), ARMSMAN.into()),
        ],
        memory: 16 * 1024 * 1024,
        budgets: Default::default(),
        lock: IdLock::parse("class armsman:armsman = 21\n").unwrap(),
    }));
    lua::start(&mut w).expect("the scripts start");
    w
}

fn said(w: &mut World, id: SessionId, line: &str) -> Vec<String> {
    lines(w, id);
    execute_input(w, id, line, false);
    lines(w, id)
}

/// The lines with each split debug line joined back up (pieces after the first start
/// `[dbg]   `).
fn joined(out: &[String]) -> Vec<String> {
    let mut all: Vec<String> = Vec::new();
    for l in out {
        match (l.strip_prefix("[dbg]   "), all.last_mut()) {
            (Some(rest), Some(last)) => {
                last.push(' ');
                last.push_str(rest);
            }
            _ => all.push(l.clone()),
        }
    }
    all
}

fn has(out: &[String], prefix: &str) -> bool {
    joined(out).iter().any(|l| l.starts_with(prefix))
}

#[test]
fn a_subscribed_armsman_sees_tactic_maneuver_and_combat_lines() {
    let mut w = setup();
    let id = kang(&mut w, "Kasimir", MessageLevel::High);
    let s = w.session_mut(id).unwrap();
    s.flags.sysop = true;
    let c = s.character.as_mut().unwrap();
    c.class = ClassNo(21);
    c.level = 10;
    c.readied = -1;

    let list = said(&mut w, id, "#debug list");
    for feed in ["tactic", "maneuver", "combat", "threat", "throw"] {
        assert!(has(&list, &format!("armsman.{feed} - ")), "{list:?}");
    }
    said(&mut w, id, "#debug on armsman trace");

    // no shield: Defensive is refused, and why
    let out = said(&mut w, id, "tactic defensive");
    assert!(
        has(
            &out,
            "[dbg] armsman.tactic info: Kasimir refused Defensive: shield rule (need)"
        ),
        "{out:?}"
    );
    let out = said(&mut w, id, "tactic aggressive");
    assert!(
        has(
            &out,
            "[dbg] armsman.tactic info: Kasimir: Balanced -> Aggressive, no change for 5 rounds"
        ),
        "{out:?}"
    );

    let rat = spawn(&mut w, RAT, ARENA, 1);
    execute_input(&mut w, id, "a rat", false);
    let out = said(&mut w, id, "kick");
    assert!(
        has(
            &out,
            "[dbg] armsman.maneuver info: Kasimir kicks giant rat: its hit chance -20"
        ),
        "{out:?}"
    );
    assert!(
        has(
            &out,
            "[dbg] armsman.maneuver info: Kasimir kick: charge 1 of 1, recovers in 12 rounds"
        ),
        "{out:?}"
    );
    let out = said(&mut w, id, "kick");
    assert!(
        has(
            &out,
            "[dbg] armsman.maneuver info: Kasimir refused kick: general cooldown, 6 rounds left"
        ),
        "{out:?}"
    );

    lines(&mut w, id);
    monster_round(&mut w, rat, id);
    let out = lines(&mut w, id);
    assert!(
        has(
            &out,
            "[dbg] armsman.combat trace: giant rat is off balance: hit -20"
        ),
        "{out:?}"
    );
    assert!(
        has(&out, "[dbg] armsman.combat trace: giant rat "),
        "{out:?}"
    );
    assert!(
        joined(&out)
            .iter()
            .any(|l| l.contains("-> Aggressive (against)")),
        "{out:?}"
    );

    lua::on_round(&mut w);
    let out = lines(&mut w, id);
    assert!(
        has(
            &out,
            "[dbg] armsman.maneuver trace: Kasimir after the round: kick 11/0; general 5, tactic wait 5"
        ),
        "{out:?}"
    );
    lua::stop();
}
