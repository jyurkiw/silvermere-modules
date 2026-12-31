//! The Warden's class and gear definitions (warden/warden.lua), as design/warden.md sets
//! them.

use silvermere_rules::rng::SeededRng;
use silvermere_script::define::{Target, install};
use silvermere_script::{IdLock, Kind, StockNames, Tier, Vm, load_sources};
use silvermere_types::enums::{Ability, ArmourType, Magery, WeaponClass};

use crate::support::{screen_rows, vm};

pub const PACK: &str = include_str!("../pack.toml");
pub const CLASS: &str = include_str!("../classes/warden.json");
const HELP: &str = include_str!("../help/warden.json");
pub const WARDEN: &str = include_str!("../warden.lua");

/// The stock bows, crossbows and slings the Warden tags 'ranged'.
pub const RANGED: [i32; 16] = [
    208, 591, 592, 610, 623, 624, 625, 626, 632, 1201, 1229, 1476, 1486, 1644, 1907, 1913,
];

fn stock() -> StockNames {
    let mut s = StockNames::default();
    for n in RANGED {
        s.add(Kind::Item, i64::from(n), "");
    }
    s
}

fn loaded() -> (Vm, silvermere_script::Collector) {
    let vm = vm();
    let col = install(vm.lua(), IdLock::default(), stock()).unwrap();
    load_sources(
        &vm,
        &[
            crate::support::help_format(),
            ("packs/warden/pack.toml".into(), PACK.into()),
            ("packs/warden/classes/warden.json".into(), CLASS.into()),
            ("packs/warden/help/warden.json".into(), HELP.into()),
            ("packs/warden/warden.lua".into(), WARDEN.into()),
            (
                "zz_test.lua".into(),
                "W = sm.require('packs.warden.warden')".into(),
            ),
        ],
        &mut SeededRng::new(0),
    )
    .expect("the Warden loads for definitions");
    (vm, col)
}

#[test]
fn the_class_is_defined_as_designed() {
    let (_vm, col) = loaded();
    let (defs, lock) = col.finish().unwrap();
    // a pack's ids are its own: warden:warden
    assert_eq!(lock.get(Kind::Class, "warden:warden"), Some(16));
    let c = &defs.classes[0];
    // the first number free: an existing server's lock keeps the one it has
    assert_eq!(c.target, Target::New(16));
    assert_eq!(c.name.as_deref(), Some("Warden"));
    assert_eq!(c.hp, Some((7, 11)));
    assert_eq!(c.exp, Some(140));
    assert_eq!(c.magic, Some((Magery::None, 0)));
    assert_eq!(c.fighting, Some(3));
    // the record allows the most; the pack's can_use narrows it
    assert_eq!(c.weapons, Some(WeaponClass::All));
    assert_eq!(c.armour, Some(ArmourType::Scalemail));
    assert_eq!(c.abilities, vec![(Ability::Bash, 0)]);
    let (_, titles) = c.titles.as_ref().unwrap();
    let lines: Vec<&str> = titles.lines().collect();
    assert_eq!(lines[0], "Cub");
    assert_eq!(lines[1], "Scout");
    assert_eq!(lines[9], "Venturer");
    assert_eq!(lines[54], "Pathfinder");
    assert_eq!(lines[69], "Huntsman");
    assert_eq!(lines[109], "Huntsman");
    assert_eq!(defs.help[0].words, "Wardens");
    // HELP finds it by the class's name as well as the plural
    for typed in ["warden", "wardens"] {
        assert!(
            silvermere_engine::help::matches_any_word(typed, &defs.help[0].words),
            "{typed}"
        );
    }
    // the stock class box (help_format), its long stats wrapped over two rows
    let rows = screen_rows(&defs.help[0].text);
    let row = |text: &str| format!("║ {text:<74}║");
    assert_eq!(rows[1], row(&format!("WARDENS{}EXP: 140%", " ".repeat(57))));
    assert!(
        rows.contains(&row(
            "HP/Level: 7-11  Magic: None  Combat: Average  Weapons: Two-handed and"
        )),
        "{rows:#?}"
    );
    assert!(
        rows.contains(&row(
            "ranged  Armour: Leather; chain from level 10; scale from level 20"
        )),
        "{rows:#?}"
    );
    assert!(rows.contains(&row("Abilities: Taming. (HELP TAMING, HELP COMPANION)")));
    assert!(rows.iter().all(|r| r.chars().count() == 77), "{rows:#?}");
}

#[test]
fn the_stock_missile_weapons_are_tagged_ranged() {
    let (_vm, col) = loaded();
    let (defs, _) = col.finish().unwrap();
    for n in RANGED {
        assert_eq!(
            defs.tags[&(Kind::Item, i64::from(n))],
            vec!["ranged".to_owned()],
            "{n}"
        );
    }
    assert_eq!(defs.tags.len(), RANGED.len());
}

fn call(vm: &Vm, source: &str) -> Vec<String> {
    let f = vm.lua().load(source).into_function().unwrap();
    vm.call::<Vec<String>>(&f, (), Tier::Event.budget(), &mut SeededRng::new(0))
        .unwrap()
        .value
}

// leather to level 9, chain from 10, scale from 20, never plate
#[test]
fn the_armour_steps_with_level() {
    let (vm, _) = loaded();
    let got = call(
        &vm,
        "return { W.armour_limit(1), W.armour_limit(9), W.armour_limit(10),
                  W.armour_limit(19), W.armour_limit(20), W.armour_limit(70),
                  W.armour_refusal(9, 'Chainmail'), W.armour_refusal(9, 'Scalemail'),
                  W.armour_refusal(10, 'Scalemail'), W.armour_refusal(70, 'Platemail'),
                  tostring(W.armour_refusal(9, 'StuddedRigidLeather')),
                  tostring(W.armour_refusal(10, 'Chainmail')) }",
    );
    assert_eq!(
        got,
        [
            "StuddedRigidLeather",
            "StuddedRigidLeather",
            "Chainmail",
            "Chainmail",
            "Scalemail",
            "Scalemail",
            "You may not wear chainmail until level 10.",
            "You may not wear scalemail until level 20.",
            "You may not wear scalemail until level 20.",
            "Wardens may not wear armour that heavy.",
            "nil",
            "nil",
        ]
    );
}
