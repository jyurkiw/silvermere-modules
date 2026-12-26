//! Default Meditate (default_meditate.lua): resting casters get part of their usual tick
//! of mana on each rest tick, and nobody else does.

use crate::casting::{self, DRUID, druid, plr, run};

use std::sync::Arc;

use silvermere_engine::cycles::fast::fast_update_character;
use silvermere_engine::cycles::slow::slow_update_character;
use silvermere_engine::lua::{self, ScriptSetup};
use silvermere_engine::{SessionId, World};
use silvermere_script::IdLock;
use silvermere_types::enums::Magery;
use silvermere_types::flags::PlayerStatus;
use silvermere_types::ids::ClassNo;

const PACK: &str = include_str!("../pack.toml");
const SCRIPT: &str = include_str!("../default_meditate.lua");

/// Every class the pack gives mana, with the school and magic level of its record, and a
/// usual (30-second) tick's mana for the character `caster` makes. Their scores and level are picked so
/// that a formula slightly off (the level, the divisor, the Druid mean) rounds differently.
const CASTERS: [(&str, Magery, i16, i16); 12] = [
    ("Mage", Magery::Mage, 3, 31),         // 130 * 81 * 5 / 1650
    ("Warlock", Magery::Mage, 2, 25),      // 130 * 81 * 4 / 1650
    ("Gypsy", Magery::Mage, 2, 25),        // the same
    ("War Mage", Magery::Mage, 1, 19),     // 130 * 81 * 3 / 1650
    ("Priest", Magery::Priest, 3, 17),     // 73 * 81 * 5 / 1650
    ("Cleric", Magery::Priest, 2, 14),     // 73 * 81 * 4 / 1650
    ("Missionary", Magery::Priest, 2, 14), // the same
    ("Paladin", Magery::Priest, 1, 10),    // 73 * 81 * 3 / 1650
    ("Druid", Magery::Druid, 3, 24),       // (73 + 130) / 2 = 101, 101 * 81 * 5 / 1650
    ("Harrier", Magery::Druid, 2, 19),     // 101 * 81 * 4 / 1650
    ("Ranger", Magery::Druid, 1, 14),      // 101 * 81 * 3 / 1650
    ("Bard", Magery::Bard, 2, 29),         // 150 * 81 * 4 / 1650
];

/// The casting fixture with the pack running.
fn world() -> World {
    try_world(PACK).expect("the scripts start")
}

/// The same over the manifest `pack`.
fn try_world(pack: &str) -> Result<World, String> {
    let mut w = casting::world();
    w.script_setup = Some(Arc::new(ScriptSetup {
        sources: vec![
            ("packs/default_meditate/pack.toml".into(), pack.into()),
            (
                "packs/default_meditate/default_meditate.lua".into(),
                SCRIPT.into(),
            ),
        ],
        memory: 16 * 1024 * 1024,
        budgets: Default::default(),
        lock: IdLock::default(),
    }));
    lua::start(&mut w).map_err(|e| format!("{e:?}"))?;
    Ok(w)
}

/// A level 61 player of a class called `class`, with a different score in each casting stat
/// and 10 of 200 mana.
fn caster(w: &mut World, class: &str, magery: Magery, magelvl: i16) -> SessionId {
    let mut record = w.classes[&DRUID].clone();
    record.number = ClassNo(90);
    record.name = class.into();
    (record.magery, record.magelvl) = (magery, magelvl);
    w.classes.insert(record.number, record);
    let id = druid(w, "Gorin", 61);
    let c = plr(w, id);
    c.class = ClassNo(90);
    (c.intel, c.wil, c.cha) = (130, 73, 150);
    (c.mana, c.maxmana) = (10, 200);
    id
}

fn mage(w: &mut World) -> SessionId {
    caster(w, "Mage", Magery::Mage, 3)
}

/// `n` seconds of the fast cycle (one fast tick a second).
fn seconds(w: &mut World, id: SessionId, n: usize) {
    for _ in 0..n {
        fast_update_character(w, id);
    }
}

/// `n` seconds of the whole clock: the fast cycle every second and the slow cycle (the stock
/// regeneration) every 30, the first one `offset` seconds in. Returns the second of each
/// separate rise in mana: the stock regeneration's, then the rest ticks'.
fn mana_ticks(w: &mut World, id: SessionId, n: usize, offset: usize) -> (Vec<usize>, Vec<usize>) {
    let (mut stock, mut rested) = (vec![], vec![]);
    for second in 1..=n {
        let before = plr(w, id).mana;
        fast_update_character(w, id);
        let between = plr(w, id).mana;
        if between > before {
            rested.push(second);
        }
        if second % 30 == offset {
            slow_update_character(w, id);
            if plr(w, id).mana > between {
                stock.push(second);
            }
        }
    }
    (stock, rested)
}

fn rest(w: &mut World, id: SessionId) {
    run(w, id, "rest");
    assert!(plr(w, id).status.contains(PlayerStatus::RESTING));
}

// Both ticks for every class: the stock one is the engine's, and the rest tick is half of it.
#[test]
fn a_rest_tick_gives_each_casting_class_half_its_usual_tick() {
    for (class, magery, magelvl, usual) in CASTERS {
        let mut w = world();
        let id = caster(&mut w, class, magery, magelvl);
        rest(&mut w, id);
        slow_update_character(&mut w, id);
        assert_eq!(plr(&mut w, id).mana, 10 + usual, "{class}, the usual tick");
        seconds(&mut w, id, 21);
        let both = 10 + usual + usual / 2;
        assert_eq!(plr(&mut w, id).mana, both, "{class}, and the rest tick");
        lua::stop();
    }
}

// At 100 the rest tick is the whole usual tick, so nothing is lost to the halving.
#[test]
fn at_100_percent_a_rest_tick_is_each_classs_usual_tick() {
    let pack = PACK.replace("rest_pct = 50", "rest_pct = 100");
    for (class, magery, magelvl, usual) in CASTERS {
        let mut w = try_world(&pack).unwrap();
        let id = caster(&mut w, class, magery, magelvl);
        rest(&mut w, id);
        seconds(&mut w, id, 21);
        assert_eq!(plr(&mut w, id).mana, 10 + usual, "{class}");
        lua::stop();
    }
}

#[test]
fn rest_pct_sets_the_share() {
    // the Mage's usual tick is 31
    for (pct, gain) in [(1, 1), (33, 10), (99, 30), (100, 31)] {
        let pack = PACK.replace("rest_pct = 50", &format!("rest_pct = {pct}"));
        let mut w = try_world(&pack).unwrap();
        let id = mage(&mut w);
        rest(&mut w, id);
        seconds(&mut w, id, 21);
        assert_eq!(plr(&mut w, id).mana, 10 + gain, "{pct}%");
        lua::stop();
    }
}

#[test]
fn a_rest_pct_out_of_range_is_refused() {
    for bad in ["0", "101", "-5", "12.5", "'half'"] {
        let pack = PACK.replace("rest_pct = 50", &format!("rest_pct = {bad}"));
        let error = try_world(&pack).err().unwrap_or_default();
        assert!(
            error.contains("rest_pct must be a whole number from 1 to 100"),
            "{bad}: {error}"
        );
        lua::stop();
    }
}

// A new caster's usual tick can be 1, or nothing: the rest tick still gives 1, as hit point
// ticks do.
#[test]
fn a_rest_tick_gives_at_least_1() {
    let mut w = world();
    let id = caster(&mut w, "Paladin", Magery::Priest, 1);
    let c = plr(&mut w, id);
    (c.level, c.wil) = (1, 40); // 40 * 21 * 3 / 1650 = 1
    rest(&mut w, id);
    seconds(&mut w, id, 21);
    assert_eq!(plr(&mut w, id).mana, 11);
    lua::stop();
}

#[test]
fn classes_without_magic_and_kai_classes_get_none() {
    for (class, magery, magelvl) in [
        ("Warrior", Magery::None, 0),
        ("Mystic", Magery::Kai, 1),
        ("Kensei", Magery::Kai, 1),
    ] {
        let mut w = world();
        let id = caster(&mut w, class, magery, magelvl);
        rest(&mut w, id);
        seconds(&mut w, id, 42);
        assert_eq!(plr(&mut w, id).mana, 10, "{class}");
        lua::stop();
    }
}

#[test]
fn mana_comes_every_21_seconds_and_only_while_resting() {
    let mut w = world();
    let id = mage(&mut w);
    seconds(&mut w, id, 42);
    assert_eq!(plr(&mut w, id).mana, 10, "standing");
    rest(&mut w, id);
    seconds(&mut w, id, 20);
    assert_eq!(plr(&mut w, id).mana, 10, "before the first rest tick");
    seconds(&mut w, id, 1);
    assert_eq!(plr(&mut w, id).mana, 25, "the first");
    seconds(&mut w, id, 21);
    assert_eq!(plr(&mut w, id).mana, 40, "the second");
    lua::stop();
}

// Not resting, a caster has the stock regeneration's one tick every 30 seconds and nothing
// from the pack: before resting, and again once they're up.
#[test]
fn no_rest_ticks_while_not_resting() {
    let mut w = world();
    let id = mage(&mut w);
    plr(&mut w, id).maxmana = 30_000;
    let (stock, rested) = mana_ticks(&mut w, id, 300, 0);
    assert_eq!((stock.len(), rested), (10, vec![]), "before resting");

    rest(&mut w, id);
    let (_, rested) = mana_ticks(&mut w, id, 300, 0);
    assert!(!rested.is_empty(), "resting");

    plr(&mut w, id).status.remove(PlayerStatus::RESTING);
    let (stock, rested) = mana_ticks(&mut w, id, 300, 0);
    assert_eq!((stock.len(), rested), (10, vec![]), "up again");
    lua::stop();
}

// Resting, any 30 seconds have two or three separate ticks of mana: the stock
// regeneration's one, and one or two rest ticks. Checked for every 30-second stretch of ten
// minutes, wherever in the stock 30 seconds the player sat down.
#[test]
fn two_or_three_separate_ticks_in_any_30_seconds_of_resting() {
    for offset in 0..30 {
        let mut w = world();
        let id = mage(&mut w);
        plr(&mut w, id).maxmana = 30_000;
        rest(&mut w, id);
        let (stock, rested) = mana_ticks(&mut w, id, 600, offset);
        let mut seen = std::collections::BTreeSet::new();
        for start in 1..=571 {
            let within = |ticks: &[usize]| {
                let window = start..start + 30;
                ticks.iter().filter(|&t| window.contains(t)).count()
            };
            let (a, b) = (within(&stock), within(&rested));
            assert_eq!(a, 1, "stock ticks from second {start}, offset {offset}");
            assert!((1..=2).contains(&b), "{b} rest ticks from second {start}");
            seen.insert(a + b);
        }
        assert_eq!(seen.into_iter().collect::<Vec<_>>(), [2, 3]);
        lua::stop();
    }
}

#[test]
fn mana_stops_at_the_maximum() {
    // mana, maximum, after a rest tick worth 15
    for (mana, maxmana, after) in [(195, 200, 200), (200, 200, 200), (0, 0, 0)] {
        let mut w = world();
        let id = mage(&mut w);
        let c = plr(&mut w, id);
        (c.mana, c.maxmana) = (mana, maxmana);
        rest(&mut w, id);
        seconds(&mut w, id, 21);
        assert_eq!(plr(&mut w, id).mana, after, "{mana} of {maxmana}");
        lua::stop();
    }
}

// The engine queues the rest tick's prompt before the hook runs.
#[test]
fn the_rest_ticks_prompt_shows_the_new_mana() {
    let mut w = world();
    let id = mage(&mut w);
    rest(&mut w, id);
    seconds(&mut w, id, 21);
    let prompt = silvermere_engine::tell::prompt_bytes(&w, id);
    let palette = silvermere_engine::tell::palette_of(&w, id);
    let sent = w.session_mut(id).unwrap().output.render(palette, &prompt);
    let sent = crate::support::strip_ansi(&String::from_utf8_lossy(&sent));
    assert!(sent.contains("MA=25"), "{sent:?}");
    lua::stop();
}
