//! The valley's quests, each from the asking to the pay, and the main story in one go.

use crate::casting::plr;
use crate::realm_zones::Zones;
use crate::red_valley_zone::{enter, valley};
use silvermere_engine::{SessionId, lua};

/// A pack of the tests' own.
const ZZ: &str =
    "name = \"zz\"\nversion = \"1.0.0\"\ndescription = \"x\"\nrequires = \">=1\"\norigin = \"x\"\n";

fn rv(id: &str) -> String {
    format!("red_valley:{id}")
}

/// Goes to a room of the valley's and says something there.
pub fn at(z: &mut Zones, id: SessionId, room: &str, line: &str) -> String {
    z.go(id, &rv(room));
    z.say(id, line)
}

pub fn has(z: &Zones, id: SessionId, item: &str) -> usize {
    z.has(id, &rv(item))
}

fn starts(z: &mut Zones, id: SessionId, room: &str, line: &str) {
    let seen = at(z, id, room, line);
    assert!(seen.contains("Quest started"), "{room}, {line}: {seen}");
}

/// Says it, and gives what was paid.
fn pays(z: &mut Zones, id: SessionId, room: &str, line: &str, name: &str) -> i64 {
    z.go(id, &rv(room));
    let before = z.exp(id);
    let seen = z.say(id, line);
    assert!(
        seen.contains(&format!("Quest complete: {name}")),
        "{room}, {line}: {seen}"
    );
    z.exp(id) - before
}

fn not_yet(z: &mut Zones, id: SessionId, room: &str, line: &str) {
    let seen = at(z, id, room, line);
    assert!(
        !seen.contains("Quest started") && !seen.contains("Quest complete") && seen.len() > 20,
        "{room}, {line}: {seen}"
    );
}

/// The first three, up to Marl's list.
fn as_far_as_the_names(z: &mut Zones, id: SessionId) -> i64 {
    let mut paid = 0;
    starts(z, id, "daylight", "ask corrie work");
    z.kill(id, &rv("prop_gnawer"), 6);
    not_yet(z, id, "daylight", "ask corrie work");
    assert!(
        z.go(id, &rv("road_shaft"))
            .contains("The foot of the shaft: done")
    );
    paid += pays(z, id, "daylight", "ask corrie work", "What Eats the Props");
    // nobody takes the bag before they've somebody to take it to
    assert!(at(z, id, "dabneys_wagon", "get bag").contains("nobody to take it to"));
    starts(z, id, "daylight", "ask corrie work");
    assert!(at(z, id, "dabneys_wagon", "get bag").contains("off its peg"));
    assert!(z.say(id, "get bag").contains("already"));
    assert!(z.say(id, "read paper").contains("from tomorrow"));
    paid += pays(z, id, "daylight", "ask corrie work", "Twelve Wagons");
    assert_eq!(has(z, id, "carters_bag"), 0);
    starts(z, id, "belfry", "ask marl list");
    assert!(at(z, id, "vestry", "take register").contains("surplice"));
    assert!(z.say(id, "read register").contains("Not yet named"));
    paid += pays(z, id, "belfry", "ask marl list", "The Parish Register");
    paid
}

#[test]
fn the_main_story_from_the_props_to_the_last_name() {
    let mut z = valley();
    let id = enter(&mut z, "Ann", &rv("tunnel_mouth"), 10);
    let mut paid = as_far_as_the_names(&mut z, id);
    // eleven is for the supper
    not_yet(&mut z, id, "belfry", "ask marl list");
    plr(&mut z.w, id).level = 15;

    starts(&mut z, id, "belfry", "ask marl list");
    not_yet(&mut z, id, "cider_house", "ask hanna supper");
    z.give(id, &rv("supper_card"), 1);
    assert!(z.say(id, "read card").contains("Bring the dogs"));
    paid += pays(
        &mut z,
        id,
        "cider_house",
        "ask hanna supper",
        "Supper at the Manor",
    );

    starts(&mut z, id, "cider_house", "ask hanna question");
    z.go(id, &rv("drains_end"));
    at(&mut z, id, "pitmens_bothy", "get book");
    assert!(z.say(id, "read book").contains("runs uphill"));
    paid += pays(&mut z, id, "garrows_pottery", "ask ned drain", "A Drain");

    starts(&mut z, id, "garrows_pottery", "ask ned drain");
    z.go(id, &rv("manor_gate"));
    z.kill(id, &rv("topiary_hound"), 5);
    z.kill(id, &rv("garden_statue"), 3);
    paid += pays(
        &mut z,
        id,
        "the_lodge",
        "ask lisle business",
        "Her Ladyship's Gate",
    );

    starts(&mut z, id, "the_lodge", "ask lisle business");
    assert_eq!(has(&z, id, "house_key"), 1);
    assert!(at(&mut z, id, "the_study", "open drawer").contains("one sheet of paper"));
    assert_eq!(has(&z, id, "kings_order"), 1);
    assert!(z.say(id, "read order").contains("Biscuit"));
    paid += pays(
        &mut z,
        id,
        "the_lodge",
        "ask lisle business",
        "The King's Order",
    );

    starts(&mut z, id, "the_lodge", "ask lisle business");
    for lamp in ["lamp_east", "lamp_west", "lamp_far"] {
        let seen = at(&mut z, id, lamp, "light lamp");
        assert!(
            seen.contains(": done") && seen.contains("sits up"),
            "{lamp}: {seen}"
        );
    }
    not_yet(&mut z, id, "the_lodge", "ask lisle business");
    at(&mut z, id, "lamp_south", "light lamp");
    paid += pays(&mut z, id, "the_lodge", "ask lisle business", "Four Lamps");

    starts(&mut z, id, "the_lodge", "ask lisle business");
    assert_eq!(has(&z, id, "seal_iron"), 1);
    z.go(id, &rv("harls_hall"));
    z.kill(id, &rv("harl"), 1);
    not_yet(&mut z, id, "dames_chamber", "ask vail wall");
    assert!(z.say(id, "read wall").contains("no name yet"));
    paid += pays(
        &mut z,
        id,
        "dames_chamber",
        "ask vail wall",
        "The Door in the Red Barrow",
    );

    starts(&mut z, id, "dames_chamber", "ask vail wall");
    assert_eq!(has(&z, id, "wall_rubbing"), 1);
    paid += pays(&mut z, id, "wrens_roof", "ask wren list", "Dabney's Child");
    assert_eq!(
        (has(&z, id, "vail_seal"), has(&z, id, "wall_rubbing")),
        (1, 0)
    );
    assert_eq!(paid, 209_000);
    // and what they say afterwards
    assert!(at(&mut z, id, "dames_chamber", "read wall").contains("62"));
    assert!(z.say(id, "ask vail wall").contains("bringing pie"));
    assert!(at(&mut z, id, "the_lodge", "ask lisle business").contains("MISS W. DABNEY"));
    lua::stop();
}

#[test]
fn a_lost_key_is_lent_again() {
    let mut z = Zones::load_with(
        &["red_valley", "old_trade_road"],
        &[
            ("packs/zz/pack.toml", ZZ),
            (
                "packs/zz/zz.lua",
                "local s = sm.require('packs.red_valley.story.main').story
                sm.command{ word = 'zzfar', run = function(p)
                    for _, k in ipairs{ 'props', 'wagon', 'names', 'supper', 'drain', 'gate' } do
                        s.quests.start(p, k) s.quests.finish(p, k)
                    end
                end }",
            ),
        ],
    );
    let id = enter(&mut z, "Ann", &rv("tunnel_mouth"), 15);
    z.say(id, "zzfar");
    starts(&mut z, id, "the_lodge", "ask lisle order");
    z.say(id, "drop key to vail manor");
    z.say(id, "drop key");
    assert_eq!(has(&z, id, "house_key"), 0);
    assert!(z.say(id, "ask lisle order").contains("had it copied"));
    assert_eq!(has(&z, id, "house_key"), 1);
    lua::stop();
}

/// Kills on one person's word: where, who's asked, what about, what's killed, and what it pays.
#[test]
fn the_quests_on_the_side() {
    let mut z = valley();
    let id = enter(&mut z, "Ann", &rv("tunnel_mouth"), 15);
    let mut paid = 0;
    for (room, line, kind, n, name) in [
        ("cook_fire", "ask bet dogs", "slip_hound", 8, "Bet's Bacon"),
        (
            "hale_attic",
            "ask hale noise",
            "buried_villager",
            10,
            "Goody Hale's Neighbours",
        ),
        (
            "cider_house",
            "ask hanna wasps",
            "wasp_queen",
            1,
            "The Wasp Tree",
        ),
        ("cider_house", "ask hanna pigs", "duchess", 1, "First Prize"),
        (
            "garrows_pottery",
            "ask ned wife",
            "kilnwife",
            1,
            "Isobel's Kiln",
        ),
        (
            "rose_garden",
            "ask amery cutting",
            "topiary_hound",
            10,
            "Cutting Back",
        ),
    ] {
        starts(&mut z, id, room, line);
        not_yet(&mut z, id, room, line);
        z.kill(id, &rv(kind), n);
        paid += pays(&mut z, id, room, line, name);
        not_yet(&mut z, id, room, line);
    }
    for (room, line, item, n, name, again) in [
        (
            "the_lodge",
            "ask lisle silver",
            "vail_spoon",
            6,
            "Two Hundred and Four Spoons",
            1_400,
        ),
        (
            "robbers_camp",
            "ask crake torcs",
            "red_torc",
            3,
            "Trade",
            1_800,
        ),
    ] {
        starts(&mut z, id, room, line);
        z.give(id, &rv(item), n);
        paid += pays(&mut z, id, room, line, name);
        assert_eq!(has(&z, id, item), 0);
        z.give(id, &rv(item), n);
        let before = z.exp(id);
        z.say(id, line);
        assert_eq!(z.exp(id) - before, again, "{name} again");
    }
    assert_eq!(paid, 83_500);
    lua::stop();
}

#[test]
fn a_child_is_told_to_come_back() {
    let mut z = valley();
    let id = enter(&mut z, "Ann", &rv("tunnel_mouth"), 9);
    for (room, line) in [
        ("daylight", "ask corrie work"),
        ("cook_fire", "ask bet dogs"),
        ("hale_attic", "ask hale noise"),
        ("wrens_roof", "ask wren star"),
        ("garrows_pottery", "ask ned wife"),
    ] {
        not_yet(&mut z, id, room, line);
    }
    lua::stop();
}

/// The letter is royal_city's. This stands in for that pack, with the tag it's found by.
#[test]
fn the_undelivered_letter() {
    let mut z = Zones::load_with(
        &["red_valley", "old_trade_road"],
        &[
            ("packs/zz/pack.toml", ZZ),
            (
                "packs/zz/zz.lua",
                "sm.define.item{ id = 'letter', like = 486, name = 'old letter', desc = 'x', tags = { 'post_red_valley' } }",
            ),
        ],
    );
    let id = enter(&mut z, "Ann", &rv("daylight"), 10);
    assert!(z.say(id, "ask corrie letter").contains("Wednesday"));
    z.give(id, "zz:letter", 1);
    let before = z.exp(id);
    assert!(z.say(id, "ask corrie letter").contains("a kite"));
    assert_eq!(z.exp(id) - before, 3_000);
    assert_eq!(z.has(id, "zz:letter"), 0);
    assert!(
        z.say(id, "ask corrie letter")
            .contains("always going to be late")
    );
    lua::stop();
}
