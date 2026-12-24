//! The Red Valley as a whole: its ways, its texts, its kinds and its items, and how much of it is written by hand.

use crate::casting::plr;
use crate::realm_zones::{Allow, Zones};
use silvermere_engine::SessionId;
use silvermere_engine::lua::rooms;
use silvermere_engine::movement::move_user::move_user;

/// The valley, with the pack whose road it changes. `Zones::load` starts from the end of the list, and that pack has to come first.
pub fn valley() -> Zones {
    Zones::load_with(
        &["red_valley", "old_trade_road"],
        &[(
            // for `run` and `ask` of the raid's tests
            "packs/red_valley/zz_do.lua",
            "sm.on('do', function() CODE() end)",
        )],
    )
}

/// A character in a room of the valley, strong enough to carry a quest's worth of things.
pub fn enter(z: &mut Zones, name: &str, room: &str, level: u16) -> SessionId {
    let id = z.enter(name, room, level);
    let p = plr(&mut z.w, id);
    (p.basstr, p.str) = (200, 200);
    id
}

/// A step, whatever's in the way of it: whether they went.
pub fn walk(z: &mut Zones, id: SessionId, way: &str) -> bool {
    let dir = [
        "north",
        "south",
        "east",
        "west",
        "northeast",
        "northwest",
        "southeast",
        "southwest",
        "up",
        "down",
    ]
    .iter()
    .position(|w| *w == way)
    .unwrap();
    let went = move_user(&mut z.w, id, dir as i16, 0);
    rooms::run_queued(&mut z.w);
    went
}

#[test]
fn everything_leads_somewhere_and_comes_from_somewhere() {
    let z = valley();
    z.check(
        "red_valley",
        &Allow {
            // the night of the supper's
            kinds: &["hungry_picker", "late_guest"],
            // given by a quest, or found by somebody who's on one
            items: &[
                "carters_bag",
                "corries_hammer",
                "glazed_ring",
                "house_key",
                "hymn_beads",
                "kings_order",
                "parish_register",
                "pit_book",
                "rose_cutting",
                "seal_iron",
                "sows_ear_purse",
                "star_ceiling",
                "star_cradle",
                "tally_stick",
                "vail_seal",
                "wall_rubbing",
            ],
            ..Allow::default()
        },
    );
}

#[test]
fn a_third_of_the_descriptions_differ() {
    let z = valley();
    let (rooms, texts) = z.variety("red_valley");
    println!("{rooms} rooms, {texts} descriptions");
    assert!((450..=600).contains(&rooms), "{rooms} rooms");
    assert!(texts * 3 >= rooms, "{texts} descriptions for {rooms} rooms");
}

#[test]
fn whoever_walks_into_a_lair_sees_whose_it_is() {
    let mut z = valley();
    println!("{} lairs", z.walk_into_lairs("red_valley", &[]));
    silvermere_engine::lua::stop();
}
