//! The Winter March as it's drawn and lived in: every room reached, every monster and item
//! somewhere, a way in that has to be worked out, and what the people at the top of the pass sell.

use crate::realm_zones::{Allow, Zones};
use silvermere_engine::lua;
use silvermere_engine::movement::move_user::move_user;
use silvermere_script::Tier;
use silvermere_script::mlua::IntoLuaMulti;
use silvermere_types::enums::ShopType;

pub const PACK: &str = "winter_march";
const NORTH: i16 = 0;
const SOUTH: i16 = 1;

pub fn allow() -> Allow<'static> {
    Allow {
        // those who only come with an event
        kinds: &[
            "called_bailiff",
            "marching_man",
            "marching_serjeant",
            "reckoner",
            "storm_rider",
            "taken_serjeant",
        ],
        // what's found, given or paid by a script
        items: &[
            "cold_hammer",
            "cold_knife",
            "cold_staff",
            "cold_sword",
            "cooks_ladle",
            "day_book",
            "fathers_glove",
            "fell_hammer",
            "fell_knife",
            "fell_staff",
            "fell_sword",
            "finch_note",
            "half_stave",
            "hatch_reply",
            "hearth_ember",
            "hollow_crown",
            "marshals_sword",
            "measuring_rod",
            "nosebag",
            "pay_key",
            "relief_answer",
            "relief_sheet",
            "waybill",
            "whole_stave",
        ],
        ..Allow::default()
    }
}

/// The march. The packs are run last to first, and it changes a room of the old trade road's.
pub fn load() -> Zones {
    Zones::load(&[PACK, "old_trade_road"])
}

/// So many of the engine's three-second ticks.
pub fn beats(z: &mut Zones, n: u32) {
    for _ in 0..n {
        z.w.wall += 3;
        lua::fire(&mut z.w, "medium_tick", Tier::Event, |_, lua| {
            ().into_lua_multi(lua)
        });
        silvermere_engine::lua::rooms::run_queued(&mut z.w);
    }
}

#[test]
fn the_march_holds_together() {
    let z = load();
    z.check(PACK, &allow());
    let (rooms, texts) = z.variety(PACK);
    println!("{texts} descriptions in {rooms} rooms");
    assert!(texts * 3 >= rooms, "{texts} descriptions in {rooms} rooms");
    lua::stop();
}

#[test]
fn the_relief_heals_sells_and_trains() {
    let mut z = load();
    let ann = z.enter("Ann", "winter_march:infirmary", 42);
    let room = z.room("winter_march:infirmary");
    let shop = z.w.room(room).unwrap().shopnum;
    // the stock world here has a blank for the temple (4) that it's made like
    z.w.shops.get_mut(&shop).unwrap().shop_type = ShopType::Hospital;
    let p = crate::casting::plr(&mut z.w, ann);
    (p.hp, p.coins.gold) = (p.maxhp - 100, 20_000);
    let seen = z.say(ann, "buy healing");
    let p = crate::casting::plr(&mut z.w, ann);
    assert_eq!(p.hp, p.maxhp, "{seen}");
    z.go(ann, "winter_march:vestry");
    let seen = z.say(ann, "list");
    assert!(seen.contains("dipped faggot"), "{seen}");
    let hall = z.room("winter_march:drill_barn");
    let hall = &z.w.shops[&z.w.room(hall).unwrap().shopnum];
    assert_eq!(
        (hall.minlevel, hall.maxlevel, hall.trainclass.0, hall.markup),
        (40, 50, 0, 9000)
    );
    lua::stop();
}

/// Walks the way a typed direction would, and gives what was seen.
pub fn walk(z: &mut Zones, id: silvermere_types::ids::SessionId, dir: i16) -> String {
    z.seen(id);
    move_user(&mut z.w, id, dir, 0);
    silvermere_engine::lua::rooms::run_queued(&mut z.w);
    z.seen(id)
}

#[test]
fn the_snow_wants_a_bare_hand() {
    let mut z = load();
    let pass = "old_trade_road:pass_road_20";
    let ann = z.enter("Ann", pass, 42);
    let bob = z.enter("Bob", pass, 42);
    let inside = z.room("winter_march:drift_mouth");
    let seen = walk(&mut z, ann, NORTH);
    assert!(seen.contains("hard as a church"), "{seen}");
    assert!(z.say(ann, "look gloves").contains("FINCH"));
    assert!(z.say(ann, "knock").contains("The dead knock"));
    let seen = z.say(ann, "touch snow");
    assert!(seen.contains("your hand has stuck"), "{seen}");
    // whoever walks off has to begin again
    z.go(ann, "old_trade_road:pass_road_19");
    beats(&mut z, 3);
    z.go(ann, pass);
    assert_ne!(z.here(ann), inside);
    walk(&mut z, ann, NORTH);
    assert_ne!(z.here(ann), inside);
    z.say(ann, "put hand in hollow");
    beats(&mut z, 1);
    assert!(z.seen(ann).contains("counting"));
    beats(&mut z, 1);
    assert!(z.seen(ann).contains("a live one"));
    // and whoever's quick may follow
    walk(&mut z, bob, NORTH);
    assert_eq!(z.here(bob), inside);
    walk(&mut z, bob, SOUTH);
    assert_ne!(z.here(bob), inside, "out is always open");
    z.w.wall += 120;
    walk(&mut z, bob, NORTH);
    assert_ne!(z.here(bob), inside, "but nobody knows his hand");
    walk(&mut z, ann, NORTH);
    assert_eq!(z.here(ann), inside);
    lua::stop();
}

#[test]
fn a_glove_is_no_use_and_a_letter_is() {
    let mut z = Zones::load_with(
        &[PACK, "old_trade_road"],
        &[("packs/winter_march/zz_letter.lua", LETTER)],
    );
    let ann = z.enter("Ann", "old_trade_road:pass_road_20", 42);
    z.give(ann, "winter_march:test_letter", 1);
    let seen = walk(&mut z, ann, NORTH);
    assert!(seen.contains("He's WRITTEN"), "{seen}");
    assert_eq!(z.here(ann), z.room("winter_march:drift_mouth"));
    let bob = z.enter("Bob", "old_trade_road:fourways_tower_hall", 42);
    assert!(z.say(bob, "ask pell ysolde").contains("umbrella"));
    assert!(z.say(bob, "ask pell snow").contains("mittens"));
    lua::stop();
}

const LETTER: &str = r#"
sm.define.item{ id = 'test_letter', like = 486, name = 'test letter', weight = 1, cost = 0, limit = 0,
    abilities = {}, tags = { 'kings_answer' } }
"#;

#[test]
fn whoever_walks_into_a_lair_sees_whose_it_is() {
    let mut z = load();
    println!("{} lairs", z.walk_into_lairs("winter_march", &[]));
    silvermere_engine::lua::stop();
}
