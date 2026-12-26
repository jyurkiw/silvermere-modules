//! commons.races: a pack's race passes the stock text scripts' lines for the race it counts as.

use std::sync::Arc;

use crate::casting::druid;
use crate::commons::{USER_PACK, sources};

use silvermere_engine::lua::{self, ScriptSetup};
use silvermere_engine::scripts::{LineResult, perform_matched_action};
use silvermere_engine::{SessionId, World};
use silvermere_script::IdLock;
use silvermere_types::ids::RaceNo;

const HEAD: &str = "local races = sm.require('packs.commons.commons').races\n";

fn world(script: &str) -> Result<(World, SessionId), String> {
    let mut w = crate::casting::world();
    let mut src = sources();
    src.push(("packs/user/pack.toml".to_string(), USER_PACK.to_string()));
    src.push(("packs/user/user.lua".to_string(), format!("{HEAD}{script}")));
    w.script_setup = Some(Arc::new(ScriptSetup {
        sources: src,
        memory: 16 * 1024 * 1024,
        budgets: Default::default(),
        lock: IdLock::default(),
    }));
    lua::define_into_world(&mut w)?;
    lua::start(&mut w)?;
    let id = druid(&mut w, "Ayla", 5);
    Ok((w, id))
}

/// Whether a text line for race `asked` goes on for a player of race `race`.
fn passes(w: &mut World, id: SessionId, race: u16, asked: u16) -> bool {
    w.session_mut(id).unwrap().character.as_mut().unwrap().race = RaceNo(race);
    perform_matched_action(w, id, &format!("race {asked}")) != LineResult::Stop
}

#[test]
fn a_race_passes_as_the_one_it_counts_as_and_no_other() {
    let (mut w, id) = world("races.counts_as(14, 2)").unwrap();
    assert!(passes(&mut w, id, 14, 2));
    assert!(passes(&mut w, id, 14, 14), "and as itself");
    assert!(!passes(&mut w, id, 14, 3));
    // nobody else is let through, the race it counts as included
    assert!(!passes(&mut w, id, 2, 14));
    assert!(!passes(&mut w, id, 15, 2));
    assert!(passes(&mut w, id, 2, 2));
    lua::stop();
}

#[test]
fn with_no_race_named_there_is_no_hook() {
    let (mut w, id) = world("").unwrap();
    assert!(!lua::has_hooks("text_race"));
    assert!(!passes(&mut w, id, 14, 2));
    lua::stop();
}

#[test]
fn what_it_cannot_mean_is_an_error() {
    for (script, says) in [
        ("races.counts_as(14)", "two race numbers"),
        ("races.counts_as(14, 14)", "counts as itself already"),
        (
            "races.counts_as(14, 2) races.counts_as(14, 3)",
            "race 14 counts as race 2 already",
        ),
    ] {
        let e = world(script).map(|_| ()).unwrap_err();
        assert!(e.contains(says), "{script}: {e}");
        lua::stop();
    }
}
