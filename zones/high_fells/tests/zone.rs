//! The High Fells as a whole: its ways, its texts, its kinds and its items, and how much of it is written by hand.

use crate::casting::plr;
use crate::realm_zones::{Allow, Zones};
use silvermere_engine::SessionId;
use silvermere_engine::lua::rooms;
use silvermere_engine::movement::move_user::move_user;

/// The fells, with the pack whose road they change. `Zones::load` starts from the end of the list, and that pack has to come first.
pub fn fells() -> Zones {
    Zones::load_with(
        &["high_fells", "old_trade_road"],
        &[(
            // for `run` and `ask` of the raid's tests
            "packs/high_fells/zz_do.lua",
            "sm.on('do', function() CODE() end)",
        )],
    )
}

/// A character in a room of the fells, strong enough to carry a quest's worth of things.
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
    let z = fells();
    z.check(
        "high_fells",
        &Allow {
            // the events'
            kinds: &[
                "cinder_thing",
                "giant_reiver",
                "reiver_captain",
                "storm_singer",
            ],
            // given by a quest, or found by somebody who's on one
            items: &[
                "ball_of_line",
                "bread_book",
                "bridge_pin",
                "calf_bell",
                "dagnas_gloves",
                "deepdelve_signet",
                "first_loaf",
                "hearth_mittens",
                "keepers_cloak",
                "keepers_ring",
                "lewis",
                "miners_chessman",
                "nibs_apron",
                "odds_scarf",
                "old_cask",
                "piece_cook",
                "piece_king",
                "piece_queen",
                "piece_smith",
                "proclamation",
                "toll_badge",
                "watch_glass",
                "watch_log",
                "wren_brooch",
            ],
            ..Allow::default()
        },
    );
}

#[test]
fn a_third_of_the_descriptions_differ() {
    let z = fells();
    let (rooms, texts) = z.variety("high_fells");
    println!("{rooms} rooms, {texts} descriptions");
    assert!((600..=800).contains(&rooms), "{rooms} rooms");
    assert!(texts * 3 >= rooms, "{texts} descriptions for {rooms} rooms");
}

#[test]
fn whoever_walks_into_a_lair_sees_whose_it_is() {
    let mut z = fells();
    println!("{} lairs", z.walk_into_lairs("high_fells", &[]));
    silvermere_engine::lua::stop();
}
