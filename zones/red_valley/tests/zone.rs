//! The Red Valley as a whole: its ways, its texts, its kinds and its items, and how much of it is written by hand.

use crate::realm_zones::{Allow, Zones};

/// The valley, with the pack whose road it changes. `Zones::load` starts from the end of the list, and that pack has to come first.
pub fn valley() -> Zones {
    Zones::load(&["red_valley", "old_trade_road"])
}

#[test]
fn everything_leads_somewhere_and_comes_from_somewhere() {
    let z = valley();
    z.check("red_valley", &Allow::default());
}

#[test]
fn a_third_of_the_descriptions_differ() {
    let z = valley();
    let (rooms, texts) = z.variety("red_valley");
    println!("{rooms} rooms, {texts} descriptions");
    assert!((450..=600).contains(&rooms), "{rooms} rooms");
    assert!(texts * 3 >= rooms, "{texts} descriptions for {rooms} rooms");
}
