//! The Armsman's class topic (help/armsman.json): the stock class box, from help_format.

use silvermere_rules::rng::SeededRng;
use silvermere_script::define::install;
use silvermere_script::{IdLock, StockNames, load_sources};

use silvermere_engine::help::matches_any_word;

use crate::support::{help_format, screen_rows, vm};

const PACK: &str = include_str!("../pack.toml");
const CLASS: &str = include_str!("../classes/armsman.json");
const HELP: &str = include_str!("../help/armsman.json");
const ARMSMAN: &str = include_str!("../armsman.lua");

#[test]
fn help_armsmen_is_the_stock_class_box() {
    let vm = vm();
    let lock = IdLock::parse(
        "class armsman:armsman = 21\nitem throwing_knife = 9000\nitem mjolnir = 9001\n\
         item incineration_gavel = 9002\n",
    )
    .unwrap();
    let col = install(vm.lua(), lock, StockNames::default()).unwrap();
    load_sources(
        &vm,
        &[
            help_format(),
            ("packs/armsman/pack.toml".into(), PACK.into()),
            ("packs/armsman/classes/armsman.json".into(), CLASS.into()),
            ("packs/armsman/help/armsman.json".into(), HELP.into()),
            ("packs/armsman/armsman.lua".into(), ARMSMAN.into()),
        ],
        &mut SeededRng::new(0),
    )
    .expect("the Armsman loads for definitions");
    let (defs, _) = col.finish().unwrap_or_else(|missing| panic!("{missing:?}"));
    let help = defs
        .help
        .iter()
        .find(|h| h.words.starts_with("Armsmen"))
        .unwrap();
    // HELP finds it by the class's name as well as the plural (HELP matches what's typed
    // against the start of any of the topic's words)
    for typed in ["armsmen", "armsman", "Armsman", "arms"] {
        assert!(matches_any_word(typed, &help.words), "{typed}");
    }
    let rows = screen_rows(&help.text);
    let row = |text: &str| format!("║ {text:<74}║");
    assert_eq!(rows[1], row(&format!("ARMSMEN{}EXP: 130%", " ".repeat(57))));
    assert!(rows.contains(&row(
        "HP/Level: 6-10  Magic: None  Combat: Good  Weapons: Any  Armour: Any"
    )));
    assert!(
        rows.contains(&row(
            "Abilities: Tactics, Maneuvers. (HELP TACTICS, HELP MANEUVERS)"
        )),
        "{rows:#?}"
    );
    assert!(rows.iter().all(|r| r.chars().count() == 77), "{rows:#?}");
}
