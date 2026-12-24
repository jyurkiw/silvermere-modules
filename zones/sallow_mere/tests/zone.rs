//! The Sallow Mere as a place: every room of it reachable, the way over, and the water.

use crate::realm_zones::{Allow, Zones};
use silvermere_engine::lua;

pub const PACK: &str = "sallow_mere";

/// The road has to be there before it can be opened, and the harness loads from the end of its list.
pub fn load() -> Zones {
    // and a hook of the tests' own, for old_trade_road_raid's `run` and `ask`
    Zones::load_with(
        &[PACK, "old_trade_road"],
        &[("test.lua", "sm.on('do', function() CODE() end)")],
    )
}

#[test]
fn the_mere_holds_together() {
    let z = load();
    z.check(PACK, &Allow::default());
    println!("{:?}", z.variety(PACK));
    lua::stop();
}
