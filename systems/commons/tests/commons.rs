//! commons, the shared helpers: a pack that depends on it requires it and checks its
//! version; installed, it hooks into nothing, so it changes nothing in the game.

use std::sync::Arc;

use silvermere_engine::World;
use silvermere_engine::lua::{self, ScriptSetup};
use silvermere_script::IdLock;

pub const PACK: &str = include_str!("../pack.toml");
pub const SCRIPT: &str = include_str!("../commons.lua");
pub const COMBAT: &str = include_str!("../combat.lua");
pub const WALK: &str = include_str!("../walk.lua");
pub const POWERS: &str = include_str!("../powers.lua");
pub const SPAWNS: &str = include_str!("../spawns.lua");
pub const LAIRS: &str = include_str!("../lairs.lua");
pub const AREAS: &str = include_str!("../areas.lua");
pub const ROOMS: &str = include_str!("../rooms.lua");
pub const MONSTERS: &str = include_str!("../monsters.lua");
pub const RACES: &str = include_str!("../races.lua");

/// commons' files, as a server loads them.
pub fn sources() -> Vec<(String, String)> {
    vec![
        ("packs/commons/pack.toml".to_string(), PACK.to_string()),
        ("packs/commons/combat.lua".to_string(), COMBAT.to_string()),
        ("packs/commons/walk.lua".to_string(), WALK.to_string()),
        ("packs/commons/powers.lua".to_string(), POWERS.to_string()),
        ("packs/commons/spawns.lua".to_string(), SPAWNS.to_string()),
        ("packs/commons/lairs.lua".to_string(), LAIRS.to_string()),
        ("packs/commons/areas.lua".to_string(), AREAS.to_string()),
        ("packs/commons/rooms.lua".to_string(), ROOMS.to_string()),
        (
            "packs/commons/monsters.lua".to_string(),
            MONSTERS.to_string(),
        ),
        ("packs/commons/races.lua".to_string(), RACES.to_string()),
        ("packs/commons/commons.lua".to_string(), SCRIPT.to_string()),
    ]
}

/// A pack of the tests' own, depending on commons.
pub const USER_PACK: &str = "name = \"user\"
version = \"0.1.0\"
description = \"a pack that uses commons\"
requires = \">=1\"
depends = [\"commons\"]
";

/// The casting world with commons and, when given, the user pack's `script`.
fn world(script: Option<&str>) -> Result<World, String> {
    let mut w = crate::casting::world();
    let mut sources = sources();
    if let Some(script) = script {
        sources.push(("packs/user/pack.toml".to_string(), USER_PACK.to_string()));
        sources.push(("packs/user/user.lua".to_string(), script.to_string()));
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

fn global<T: silvermere_script::mlua::FromLua>(name: &str) -> T {
    lua::host().unwrap().global::<T>(name).unwrap()
}

#[test]
fn a_pack_requires_commons_and_checks_its_version() {
    world(Some(
        "local commons = sm.require('packs.commons.commons')
         VERSION = commons.at_least(1).VERSION",
    ))
    .expect("the pack loads");
    assert_eq!(global::<i64>("VERSION"), 2);
    lua::stop();
}

#[test]
fn a_pack_written_for_a_later_commons_is_refused() {
    let Err(err) = world(Some("sm.require('packs.commons.commons').at_least(3)")) else {
        panic!("commons 2 is too old");
    };
    assert!(err.contains("needs commons 3 or later"), "{err}");
    assert!(
        err.contains("user.lua"),
        "the error is the user pack's: {err}"
    );
    lua::stop();
    let Err(err) = world(Some("sm.require('packs.commons.commons').at_least('1')")) else {
        panic!("a version is a whole number");
    };
    assert!(err.contains("a whole number"), "{err}");
    lua::stop();
}

#[test]
fn installed_alone_commons_hooks_into_nothing() {
    world(None).expect("commons loads");
    for event in [
        "login",
        "logout",
        "round_tick",
        "equip_changed",
        "can_use",
        "fighter",
        "blow",
        "hit_roll",
        "crit_roll",
        "damage_roll",
        "dodge_roll",
        "struck",
        "monster_choice",
        "counter",
        "cast",
        "cast_done",
        "swing",
        "round_order",
        "monster_loot",
        "pet_died",
        "monster_may_attack",
        "rested",
        "level_changed",
        "learns_power",
    ] {
        assert!(!lua::has_hooks(event), "commons hooked {event}");
    }
    lua::stop();
}
