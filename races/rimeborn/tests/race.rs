//! The Rimeborn: the race's numbers (races/rimeborn.json), and its help page (rimeborn.lua).

use silvermere_rules::rng::SeededRng;
use silvermere_script::define::{Definitions, RACE_STATS, Target, install};
use silvermere_script::{IdLock, Kind, StockNames, load_sources};
use silvermere_types::enums::Ability;

use crate::commons::sources;
use crate::support::{help_format, screen_rows, vm};

const PACK: &str = include_str!("../pack.toml");
const RACE: &str = include_str!("../races/rimeborn.json");
const SCRIPT: &str = include_str!("../rimeborn.lua");

fn defined() -> (Definitions, IdLock) {
    let vm = vm();
    let mut stock = StockNames::default();
    stock.add(Kind::Race, 2, "Dwarf");
    let col = install(vm.lua(), IdLock::default(), stock).unwrap();
    let mut files = sources();
    files.push(help_format());
    // as the server orders them: a pack's records in JSON, then its Lua
    for (file, text) in [
        ("pack.toml", PACK),
        ("races/rimeborn.json", RACE),
        ("rimeborn.lua", SCRIPT),
    ] {
        files.push((format!("packs/rimeborn/{file}"), text.into()));
    }
    load_sources(&vm, &files, &mut SeededRng::new(0)).expect("the pack loads for definitions");
    col.finish().unwrap()
}

#[test]
fn the_race_is_defined_as_designed() {
    let (defs, lock) = defined();
    let n = lock.get(Kind::Race, "rimeborn:rimeborn").unwrap();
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
    // it says what the race's own file does
    let race = &defs.races[0];
    let mut says = vec![format!("EXP: +{}%", race.exp.unwrap())];
    for (stat, range) in RACE_STATS.iter().zip(race.stats) {
        let (least, most) = range.unwrap();
        let (first, rest) = stat.split_at(1);
        says.push(format!("{}{rest}: {least}-{most}", first.to_uppercase()));
    }
    for &(ability, n) in &race.abilities {
        says.push(match ability {
            Ability::Encumbrance => format!("Encumbrance{n:+}%"),
            Ability::ColdDefence => format!("ColdRes{n:+}"),
            Ability::HotDefence => format!("FireRes{n:+}"),
            a => panic!("the help page has no word for {a:?}"),
        });
    }
    for s in &says {
        assert!(all.contains(s), "{s}: {all}");
    }
}
