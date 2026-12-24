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
        // those who only come with an event
        kinds: &["agitator", "called_dead", "called_serjeant", "hired_rioter"],
        // a quest's pay, its letters, and the seals
        items: &[
            "porters_cape",
            "post_bundle",
            "guild_bracers",
            "lion_signet",
            "penhallow_fan",
            "kings_answer",
            "letter_high_fells",
            "letter_red_valley",
            "letter_royal_city",
            "letter_sallow_mere",
            "letter_west_wood",
            "letter_winter_march",
            "seal_crafts",
            "seal_docks",
            "seal_heights",
            "seal_market",
            "seal_scholars",
            "seal_temple",
            "seal_warrens",
            "thursday_loaf",
        ],
        ..Allow::default()
    }
}

/// The city. The packs are run last to first, and it changes a room of the old trade road's.
pub fn load() -> Zones {
    Zones::load(&[PACK, "old_trade_road"])
}

/// The rooms under the ground that have a name of their own.
const BELOW: [&str; 26] = [
    "nightmens_hut",
    "foot_of_the_well",
    "broken_sluice",
    "great_bend",
    "tunnellers_camp",
    "outfall",
    "pearl_cistern",
    "lost_property",
    "under_the_fountain",
    "nameless_vault",
    "queens_grave",
    "plague_pit",
    "bone_scales",
    "drummers_row",
    "charnel_stair",
    "embalmers",
    "crypt_foot",
    "council_stair",
    "marshals_box",
    "five_chairs",
    "forgers",
    "the_works",
    "messengers_rest",
    "confessional",
    "founders_cell",
    "chancellors_hall",
];

/// The rooms on or over the ground, and those under it.
fn counted(z: &Zones) -> (usize, usize) {
    let below = |n: &str| {
        ["sewers_", "catacombs_", "cellars_"]
            .iter()
            .any(|a| n.starts_with(a))
            || BELOW.contains(&n)
    };
    let names = z.names(silvermere_script::Kind::Room, PACK);
    let under = names.iter().filter(|(n, _)| below(n)).count();
    (names.len() - under, under)
}

#[test]
fn the_city_holds_together() {
    let z = load();
    z.check(PACK, &allow());
    let (inside, under) = counted(&z);
    println!("{inside} rooms inside the walls, {under} under them");
    assert!(
        inside >= INSIDE_THE_WALLS,
        "{inside} rooms inside the walls"
    );
    assert!((200..=400).contains(&under), "{under} rooms under the city");
    let (rooms, texts) = z.variety(PACK);
    println!("{texts} descriptions in {rooms} rooms");
    assert!(texts * 3 >= rooms, "{texts} descriptions in {rooms} rooms");
    lua::stop();
}
