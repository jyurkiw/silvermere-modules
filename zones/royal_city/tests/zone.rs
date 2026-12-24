//! Highcrown as it's drawn and lived in: every room reached, every monster and item somewhere, as
//! many rooms inside the walls as the city was to have, and the way in through a gate with no
//! handle.

use crate::realm_zones::{Allow, Zones};
use silvermere_engine::lua;
use silvermere_types::enums::ShopType;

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

#[test]
fn it_banks_heals_sells_and_trains() {
    let mut z = load();
    let ann = z.enter("Ann", "royal_city:kings_counters", 30);
    let p = crate::casting::plr(&mut z.w, ann);
    (p.basstr, p.str, p.maxwgt) = (250, 250, 30_000);
    p.coins.gold = 20_000;
    z.say(ann, "deposit 500");
    let seen = z.say(ann, "bankbook");
    assert!(seen.contains("The King's Counters"), "{seen}");
    for healer in ["barbers", "warrens_soup", "hospice"] {
        let room = z.room(&format!("royal_city:{healer}"));
        let shop = z.w.room(room).unwrap().shopnum;
        // the stock world here has a blank for the temple (4) that they're made like
        z.w.shops.get_mut(&shop).unwrap().shop_type = ShopType::Hospital;
        z.go(ann, &format!("royal_city:{healer}"));
        let p = crate::casting::plr(&mut z.w, ann);
        (p.hp, p.coins.gold) = (p.maxhp - 100, 20_000);
        let seen = z.say(ann, "buy healing");
        let p = crate::casting::plr(&mut z.w, ann);
        assert_eq!(p.hp, p.maxhp, "{healer}: {seen}");
    }
    for (room, item) in [
        ("white_forge", "court plate"),
        ("cutlers", "highcrown longsword"),
        ("under_stair", "quiet jack"),
        ("academy_store", "scholar's gown"),
    ] {
        z.go(ann, &format!("royal_city:{room}"));
        let seen = z.say(ann, "list");
        assert!(seen.contains(item), "{room}: {seen}");
    }
    let hall = z.room("royal_city:training_hall");
    let hall = &z.w.shops[&z.w.room(hall).unwrap().shopnum];
    assert_eq!(
        (hall.minlevel, hall.maxlevel, hall.trainclass.0, hall.markup),
        (26, 50, 0, 6000)
    );
    lua::stop();
}

#[test]
fn whoever_walks_into_a_lair_sees_whose_it_is() {
    let mut z = load();
    println!("{} lairs", z.walk_into_lairs("royal_city", &[]));
    silvermere_engine::lua::stop();
}
