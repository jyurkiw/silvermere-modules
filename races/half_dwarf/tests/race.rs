//! The Half-dwarves: the race's numbers (races/half_dwarf.json), and its help page (help/half_dwarf.json).

use silvermere_rules::rng::SeededRng;
use silvermere_script::define::{Definitions, RACE_STATS, Target, install};
use silvermere_script::{IdLock, Kind, StockNames, load_sources};
use silvermere_types::enums::Ability;

use crate::commons::sources;
use crate::support::{help_format, screen_rows, vm};

const PACK: &str = include_str!("../pack.toml");
const RACE: &str = include_str!("../races/half_dwarf.json");
const HELP: &str = include_str!("../help/half_dwarf.json");
const SCRIPT: &str = include_str!("../half_dwarf.lua");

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
        ("races/half_dwarf.json", RACE),
        ("help/half_dwarf.json", HELP),
        ("half_dwarf.lua", SCRIPT),
    ] {
        files.push((format!("packs/half_dwarf/{file}"), text.into()));
    }
    load_sources(&vm, &files, &mut SeededRng::new(0)).expect("the pack loads for definitions");
    col.finish().unwrap()
}

#[test]
fn the_race_is_defined_as_designed() {
    let (defs, lock) = defined();
    let n = lock.get(Kind::Race, "half_dwarf:half_dwarf").unwrap();
    let r = &defs.races[0];
    assert_eq!(r.target, Target::New(n));
    assert_eq!(r.name.as_deref(), Some("Half-dwarf"));
    // strength, intellect, willpower, agility, health, charm
    assert_eq!(
        r.stats.map(Option::unwrap),
        [
            (40, 110),
            (30, 100),
            (50, 120),
            (40, 90),
            (50, 120),
            (40, 90)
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
    assert_eq!(defs.help[0].words, "Half-dwarf");
    let rows = screen_rows(&defs.help[0].text);
    assert!(rows.len() <= 24, "{} rows", rows.len());
    for r in &rows {
        assert_eq!(r.chars().count(), 78, "{r}");
    }
    assert!(rows[1].starts_with("║ HALF-DWARF"), "{}", rows[1]);
    let all = rows.join("\n");
    // it says what the race's own file does
    let race = &defs.races[0];
    let mut says = vec![format!("EXP: +{}%", race.exp.unwrap())];
    for (stat, range) in RACE_STATS.iter().zip(race.stats) {
        let (least, most) = range.unwrap();
        let (first, rest) = stat.split_at(1);
        let stat = format!("{}{rest}", first.to_uppercase());
        says.push(format!("║ {stat:<10}{least}-{most}"));
    }
    for part in ["Encumbrance+10%", "ColdRes+10", "FireRes-10", "Clerics and"] {
        says.push(part.into());
    }
    for s in &says {
        assert!(all.contains(s), "{s}: {all}");
    }
}
