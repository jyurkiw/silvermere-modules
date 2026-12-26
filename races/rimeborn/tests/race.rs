//! The Rimeborn (races/rimeborn/rimeborn.lua): the race's numbers, and its help page.

use silvermere_rules::rng::SeededRng;
use silvermere_script::define::{Definitions, Target, install};
use silvermere_script::{IdLock, Kind, StockNames, load_sources};
use silvermere_types::enums::Ability;

use crate::commons::sources;
use crate::support::{help_format, screen_rows, vm};

const SCRIPT: &str = include_str!("../rimeborn.lua");

fn defined() -> (Definitions, IdLock) {
    let vm = vm();
    let mut stock = StockNames::default();
    stock.add(Kind::Race, 2, "Dwarf");
    let col = install(vm.lua(), IdLock::default(), stock).unwrap();
    let mut files = sources();
    files.push(help_format());
    files.push(("races/rimeborn.lua".into(), SCRIPT.into()));
    load_sources(&vm, &files, &mut SeededRng::new(0))
        .expect("the Rimeborn script loads for definitions");
    col.finish().unwrap()
}

#[test]
fn the_race_is_defined_as_designed() {
    let (defs, lock) = defined();
    let n = lock.get(Kind::Race, "rimeborn").unwrap();
    let r = &defs.races[0];
    assert_eq!(r.target, Target::New(n));
    assert_eq!(r.name.as_deref(), Some("Rimeborn"));
    // strength, intellect, willpower, agility, health, charm
    assert_eq!(
        r.stats.map(Option::unwrap),
        [
            (40, 100),
            (30, 90),
            (50, 120),
            (30, 90),
            (50, 120),
            (40, 100)
        ]
    );
    assert_eq!(r.exp, Some(20));
    // the stock hundred character points, and no hit points of its own
    assert_eq!((r.cp, r.hpbonus), (None, None));
    assert_eq!(
        r.abilities,
        [
            (Ability::Encumbrance, 10),
            (Ability::ColdDefence, 10),
            (Ability::HotDefence, -10),
        ]
    );
}

#[test]
fn its_help_page_fits_the_box_and_a_screen() {
    let (defs, _) = defined();
    assert_eq!(defs.help[0].words, "Rimeborn");
    let rows = screen_rows(&defs.help[0].text);
    assert!(rows.len() <= 24, "{} rows", rows.len());
    for r in &rows {
        assert_eq!(r.chars().count(), 77, "{r}");
    }
    assert!(rows[1].starts_with("║ RIMEBORN"), "{}", rows[1]);
    let all = rows.join("\n");
    for s in [
        "EXP: +20%",
        "Strength: 40-100",
        "Health: 50-120",
        "ColdRes+10",
    ] {
        assert!(all.contains(s), "{s}: {all}");
    }
}
