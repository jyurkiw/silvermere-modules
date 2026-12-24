//! The Red Valley as a whole: its ways, its texts, its kinds and its items, and how much of it is written by hand.

use crate::realm_zones::{Allow, Zones};

#[test]
fn everything_leads_somewhere_and_comes_from_somewhere() {
    let z = Zones::load(&["red_valley"]);
    z.check("red_valley", &Allow::default());
}

#[test]
fn a_third_of_the_descriptions_differ() {
    let z = Zones::load(&["red_valley"]);
    let (rooms, texts) = z.variety("red_valley");
    println!("{rooms} rooms, {texts} descriptions");
    assert!((450..=600).contains(&rooms), "{rooms} rooms");
    assert!(texts * 3 >= rooms, "{texts} descriptions for {rooms} rooms");
}
