//! The stock bows, crossbows and slings, tagged 'ranged' (ranged_weapons.lua).

use silvermere_rules::rng::SeededRng;
use silvermere_script::define::install;
use silvermere_script::{IdLock, Kind, StockNames, load_sources};

use crate::support::vm;

pub const SCRIPT: &str = include_str!("../ranged_weapons.lua");
pub const PATH: &str = "packs/ranged_weapons/ranged_weapons.lua";

/// The stock bows, crossbows and slings.
pub const RANGED: [i32; 16] = [
    208, 591, 592, 610, 623, 624, 625, 626, 632, 1201, 1229, 1476, 1486, 1644, 1907, 1913,
];

#[test]
fn the_stock_missile_weapons_are_tagged_ranged_and_nothing_else_is() {
    let mut stock = StockNames::default();
    for n in RANGED {
        stock.add(Kind::Item, i64::from(n), "");
    }
    let vm = vm();
    let col = install(vm.lua(), IdLock::default(), stock).unwrap();
    load_sources(&vm, &[(PATH.into(), SCRIPT.into())], &mut SeededRng::new(0))
        .expect("the tags load for definitions");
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
