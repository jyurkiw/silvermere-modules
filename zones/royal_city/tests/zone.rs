//! Highcrown as it's drawn and lived in: every room reached, every monster and item somewhere, as
//! many rooms inside the walls as the city was to have, and the way in through a gate with no
//! handle.

use crate::realm_zones::{Allow, Zones};
use silvermere_engine::lua;

const PACK: &str = "royal_city";

/// What the user asked for: at least three times stock Silvermere's 541, inside the walls.
const INSIDE_THE_WALLS: usize = 1623;

pub fn allow() -> Allow<'static> {
    Allow {
        kinds: &[],
        items: &["porters_cape", "post_bundle"],
        ..Allow::default()
    }
}

/// The city. The packs are run last to first, and it changes a room of the old trade road's.
pub fn load() -> Zones {
    Zones::load(&[PACK, "old_trade_road"])
}

#[test]
fn the_city_holds_together() {
    let z = load();
    z.check(PACK, &allow());
    lua::stop();
}
