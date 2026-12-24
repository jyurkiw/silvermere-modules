//! The Shut Wood as a place: every room of it reachable, the way in, and the camp.

use crate::realm_zones::{Allow, Zones};
use silvermere_engine::lua;

pub const PACK: &str = "west_wood";

/// The road has to be there before it can be opened, and the harness loads from the end of its list.
pub fn load() -> Zones {
    // and a hook of the tests' own, for old_trade_road_raid's `run` and `ask`
    Zones::load_with(
        &[PACK, "old_trade_road"],
        &[("test.lua", "sm.on('do', function() CODE() end)")],
    )
}

/// What only an event or a boss brings.
const SCRIPTED: &[&str] = &[
    "alder_sucker",
    "alder_woman",
    "dam_whelp",
    "green_beadle",
    "moon_wolf",
    "night_bramble",
    "waywarden",
    "white_hunger",
];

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

#[test]
fn whoever_walks_into_a_lair_sees_whose_it_is() {
    let mut z = load();
    println!("{} lairs", z.walk_into_lairs("west_wood", &[]));
    silvermere_engine::lua::stop();
}
