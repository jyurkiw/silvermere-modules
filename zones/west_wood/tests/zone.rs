//! The Shut Wood as a place: every room of it reachable, the way in, and the camp.

use crate::realm_zones::{Allow, Zones};
use silvermere_engine::lua;

pub const PACK: &str = "west_wood";

/// The road has to be there before it can be opened, and the harness loads from the end of its list.
pub fn load() -> Zones {
    Zones::load(&[PACK, "old_trade_road"])
}

/// What only an event or a boss brings.
const SCRIPTED: &[&str] = &["alder_sucker", "alder_woman", "dam_whelp", "moon_wolf", "white_hunger"];

/// What only a quest, a thing in a room or the end of the story gives.
const PAID: &[&str] = &[
    "alder_sprig",
    "askers_branch",
    "dispatch_bag",
    "hearts_blood",
    "ladys_ear",
    "listeners_ring",
    "notched_hatchet",
    "pasks_ring",
    "quiet_mantle",
    "reels_shawl",
    "verderers_boots",
];

#[test]
fn the_wood_holds_together() {
    let z = load();
    z.check(
        PACK,
        &Allow {
            kinds: SCRIPTED,
            items: PAID,
            ..Allow::default()
        },
    );
    println!("{:?}", z.variety(PACK));
    lua::stop();
}
