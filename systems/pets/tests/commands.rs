//! The pets pack's commands (pets/commands.lua) on the combat_flow fixture: COMPANION's sheet,
//! NAME COMPANION, FREE, and PET, SCRATCH and BELLYRUB.

use crate::combat_flow::{kang, lines};
use crate::pets_core::{PACK, call, owner_and_rat, with_pack};

use std::sync::Arc;

use silvermere_engine::commands::input::execute_input;
use silvermere_engine::lua::{self, ScriptSetup};
use silvermere_engine::monsters::owned;
use silvermere_engine::{SessionId, World};
use silvermere_script::IdLock;
use silvermere_script::mlua::Value;
use silvermere_types::enums::MessageLevel;
use silvermere_types::ids::ActiveMonsterId;

const COMMANDS: &str = include_str!("../commands.lua");

fn with_commands() -> World {
    with_pack(PACK, &[("packs/pets/commands.lua", COMMANDS)])
}

fn said(w: &mut World, id: SessionId, line: &str) -> Vec<String> {
    execute_input(w, id, line, false);
    lines(w, id)
}

/// Devin at `level` with a pet giant rat (level 1) of 14 hit points.
fn devin_and_pet(w: &mut World, level: u16) -> (SessionId, ActiveMonsterId) {
    let (p, rat) = owner_and_rat(w, level, 9, 14);
    assert_eq!(call(w, "adopt", p, rat), Value::Boolean(true));
    lines(w, p);
    (p, rat)
}

#[test]
fn companion_shows_the_pets_sheet() {
    let mut w = with_commands();
    let (p, rat) = devin_and_pet(&mut w, 4);
    w.active_monsters.peek_mut(rat).unwrap().ac = 2;
    said(&mut w, p, "name companion Fang");
    assert_eq!(
        said(&mut w, p, "companion"),
        [
            "Name: Fang                     Kind: giant rat",
            "Level: 1 (Devin's: 4)          Bonus: +12% hit points and damage, +3 accuracy",
            "Hits: 15/15                    Armour: 2",
            "Kills: 0                       Companion since: level 4",
        ]
    );
    // at its owner's level: no bonus; unnamed
    let mut w = with_commands();
    let (p, _rat) = devin_and_pet(&mut w, 1);
    let sheet = said(&mut w, p, "comp");
    assert!(sheet[0].starts_with("Name: (not named)"), "{sheet:?}");
    assert!(sheet[1].ends_with("Bonus: none"), "{sheet:?}");
    lua::stop();
}

#[test]
fn without_a_pet_there_is_nothing_to_show_or_free() {
    let mut w = with_commands();
    let p = kang(&mut w, "Devin", MessageLevel::High);
    lines(&mut w, p);
    assert_eq!(said(&mut w, p, "companion"), ["You have no companion."]);
    assert_eq!(said(&mut w, p, "free"), ["You have no companion."]);
    lua::stop();
}

#[test]
fn name_companion_takes_letters_only_and_few_of_them() {
    let mut w = with_commands();
    let (p, rat) = devin_and_pet(&mut w, 1);
    assert_eq!(
        said(&mut w, p, "name companion Fang"),
        ["Your giant rat is now called Fang."]
    );
    assert_eq!(w.active_monsters.peek(rat).unwrap().name, "Fang");
    // renamed any time, by the short word too; capitalised as typed
    assert_eq!(
        said(&mut w, p, "name comp rex"),
        ["Fang is now called rex."]
    );
    for bad in [
        "name companion F4ng",
        "name companion Fangfang",
        "name companion Big Rex",
    ] {
        assert_eq!(
            said(&mut w, p, bad),
            ["A companion's name is letters only, up to 7 of them."],
            "{bad}"
        );
    }
    assert_eq!(w.active_monsters.peek(rat).unwrap().name, "rex");
    lua::stop();
}

#[test]
fn a_name_longer_than_a_first_name_is_refused_at_start() {
    let pack = PACK.replace("name_max = 7", "name_max = 11");
    let mut w = crate::combat_flow::world();
    w.script_setup = Some(Arc::new(ScriptSetup {
        sources: vec![
            ("packs/pets/pack.toml".into(), pack),
            ("packs/pets/commands.lua".into(), COMMANDS.into()),
            ("packs/pets/pets.lua".into(), crate::pets_core::PETS.into()),
        ],
        memory: 16 * 1024 * 1024,
        budgets: Default::default(),
        lock: IdLock::default(),
    }));
    let e = lua::start(&mut w).unwrap_err();
    assert!(e.contains("name_max"), "{e}");
}

#[test]
fn free_lets_the_pet_go() {
    let mut w = with_commands();
    let (p, rat) = devin_and_pet(&mut w, 1);
    said(&mut w, p, "name companion Fang");
    assert_eq!(said(&mut w, p, "free"), ["Your pet Fang leaves you."]);
    assert!(w.active_monsters.peek(rat).is_none());
    assert!(owned::owned_by(&w, p).is_empty());
    // and it doesn't come back
    lua::on_login(&mut w, p);
    assert!(owned::owned_by(&w, p).is_empty());
    lua::stop();
}

#[test]
fn socials_have_lines_per_kind_and_for_the_room() {
    let mut w = with_commands();
    let (p, _rat) = devin_and_pet(&mut w, 1);
    let bors = kang(&mut w, "Bors", MessageLevel::High);
    lines(&mut w, bors);
    // the giant rat's own line
    assert_eq!(
        said(&mut w, p, "pet"),
        ["You stroke your giant rat. Its whiskers twitch."]
    );
    assert_eq!(lines(&mut w, bors), ["Devin strokes Devin's giant rat."]);
    // a line the giant rat leaves out is the default's
    assert_eq!(
        said(&mut w, p, "scratch rat"),
        ["You scratch your giant rat behind the ears. It closes its eyes."]
    );
    said(&mut w, p, "name companion Fang");
    lines(&mut w, bors);
    assert_eq!(
        said(&mut w, p, "bellyrub fang"),
        ["You rub Fang's belly. It squeaks and nibbles your finger."]
    );
    assert_eq!(
        lines(&mut w, bors),
        ["Devin rubs Fang's belly, and gets nibbled."]
    );
    // naming something else leaves the line to the game
    let out = said(&mut w, p, "pet bors");
    assert!(!out.iter().any(|l| l.contains("stroke")), "{out:?}");
    lua::stop();
}

#[test]
fn a_pet_takes_no_gifts() {
    let mut w = with_commands();
    let (p, _rat) = devin_and_pet(&mut w, 1);
    said(&mut w, p, "name companion Fang");
    let out = said(&mut w, p, "give quarterstaff to fang");
    assert!(
        out.contains(&"Fang has no use for that.".to_string()),
        "{out:?}"
    );
    lua::stop();
}

/// The help topics the pets pack defines, loaded with `pack` as its pack.toml.
fn help_topics(pack: &str) -> Vec<(String, String)> {
    use silvermere_rules::rng::SeededRng;
    use silvermere_script::define::install;
    use silvermere_script::{StockNames, load_sources};
    let vm = crate::support::vm();
    let col = install(vm.lua(), IdLock::default(), StockNames::default()).unwrap();
    load_sources(
        &vm,
        &[
            ("packs/pets/pack.toml".into(), pack.into()),
            ("packs/pets/pets.lua".into(), crate::pets_core::PETS.into()),
            ("packs/pets/commands.lua".into(), COMMANDS.into()),
        ],
        &mut SeededRng::new(0),
    )
    .expect("the pets pack loads for definitions");
    let (defs, _) = col.finish().unwrap();
    defs.help.into_iter().map(|h| (h.words, h.text)).collect()
}

// the Warden's help and TAME's send players to HELP COMPANION
#[test]
fn help_companion_tells_what_a_pet_does_and_its_commands() {
    use silvermere_engine::help::matches_any_word;
    let topics = help_topics(PACK);
    let (words, text) = topics
        .iter()
        .find(|(w, _)| matches_any_word("companion", w))
        .expect("a Companion topic");
    for typed in ["comp", "companions", "pet", "pets"] {
        assert!(matches_any_word(typed, words), "{typed}");
    }
    for command in [
        "COMPANION ",
        "NAME COMPANION <name>",
        "FREE ",
        "PET, SCRATCH, BELLYRUB",
    ] {
        assert!(text.contains(command), "{command}: {text}");
    }
    assert!(
        text.contains("gone for good") && text.contains("one at a time"),
        "{text}"
    );
    // the name limit is the pack's setting
    assert!(text.contains("up to 7 of them"), "{text}");
    let (_, text) = help_topics(&PACK.replace("name_max = 7", "name_max = 9"))
        .into_iter()
        .find(|(w, _)| matches_any_word("companion", w))
        .unwrap();
    assert!(text.contains("up to 9 of them"), "{text}");
    // the command column lines up
    let cols: Vec<usize> = text
        .lines()
        .filter(|l| l.starts_with("  "))
        .map(|l| {
            l.len()
                - l[2..]
                    .split("  ")
                    .skip(1)
                    .collect::<Vec<_>>()
                    .join("  ")
                    .trim_start()
                    .len()
        })
        .collect();
    assert!(cols.windows(2).all(|w| w[0] == w[1]), "{cols:?}\n{text}");
}
