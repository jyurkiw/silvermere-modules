//! What Fourways sells and does for a visitor: the new weapons, bows and drake-scale, the wizard's tower with its
//! shops and trainer, and the post's bank, healer and plain shops.

use crate::old_trade_road::{named, shop, world};
use crate::old_trade_road_bull_yard::{player, put};
use crate::old_trade_road_goatpath::put_monster;
use crate::old_trade_road_maze::say;

use silvermere_engine::combat::autocombat::do_autocombat_for_user;
use silvermere_engine::lua::{self, rooms};
use silvermere_engine::movement::move_user::move_user;
use silvermere_engine::shops::{check_initiate_restocking, restock_items};
use silvermere_engine::{AccountRef, SeededRng, SessionId, World};
use silvermere_script::Kind;
use silvermere_types::enums::{Ability, ArmourType, Currency, ItemType, ShopType, WeaponType};
use silvermere_types::ids::{AccountId, ItemNo, ShopNo};
use silvermere_types::records::Item;

const UP: i16 = 8;

/// The stock records the post's definitions name, as far as they matter here: what each item is, and who may use it.
/// Called while the test world is made, before the pack is defined.
pub fn stand_ins(w: &mut World) {
    use WeaponType::{OneHandBlunt, OneHandSharp, TwoHandBlunt, TwoHandSharp};
    let weapons = [
        (64, OneHandSharp),
        (65, OneHandSharp),
        (67, OneHandSharp),
        (68, OneHandSharp),
        (71, OneHandSharp),
        (78, TwoHandSharp),
        (87, OneHandBlunt),
        (91, OneHandBlunt),
        (100, TwoHandBlunt),
        (116, OneHandBlunt),
        (178, OneHandBlunt),
        (208, TwoHandSharp),
        (295, OneHandSharp),
        (514, OneHandSharp),
        (591, TwoHandSharp),
        (623, TwoHandSharp),
        (624, TwoHandSharp),
        (633, OneHandSharp),
        (863, TwoHandSharp),
        (864, OneHandBlunt),
    ];
    for (n, kind) in weapons {
        let item = stand_in(w, n);
        (item.item_type, item.wpntype) = (ItemType::Weapon, kind);
    }
    // the dagger is let into two classes' hands by name, and keeps that
    stand_in(w, 68).abilities[..2]
        .copy_from_slice(&[(Ability::ClassItem, 12), (Ability::ClassItem, 15)]);
    for n in [14, 15, 24, 25, 43] {
        let item = stand_in(w, n);
        item.item_type = ItemType::Armour;
        item.armtype = ArmourType::from_code(8);
    }
    for n in [
        12, 23, 30, 33, 40, 41, 49, 175, 176, 191, 281, 282, 283, 570,
    ] {
        stand_in(w, n);
    }
    // the city's armour shop adds 100%, as its weapon shops do
    w.shops.get_mut(&ShopNo(6)).unwrap().markup = 100;
    // the city's bank, a shop that adds 200% and one of the Blue Tower's
    for (n, kind, markup) in [
        (8, ShopType::Bank, 0),
        (69, ShopType::Specific, 200),
        (167, ShopType::General, 275),
    ] {
        let mut record = shop(ShopNo(n), kind);
        record.markup = markup;
        w.shops.insert(ShopNo(n), record);
    }
}

fn stand_in(w: &mut World, n: i32) -> &mut Item {
    let item = w
        .items
        .entry(ItemNo(n))
        .or_insert_with(|| silvermere_engine::world::blank::clear_item(ItemNo(n)));
    if item.name.is_empty() {
        item.name = format!("goods {n}");
    }
    item.gettable = 1;
    item
}

fn item(w: &World, name: &str) -> Item {
    let lock = &w.script_setup.as_ref().unwrap().lock;
    let n = lock
        .get(Kind::Item, &format!("old_trade_road:{name}"))
        .unwrap_or_else(|| panic!("no item {name}"));
    w.items[&ItemNo(n as i32)].clone()
}

fn has(item: &Item, ability: Ability) -> Option<i16> {
    item.abilities.iter().find(|a| a.0 == ability).map(|a| a.1)
}

/// Name, the stock item it's made like, least and most damage, speed, accuracy.
type Weapon = (&'static str, i32, i16, i16, i16, i16);

#[rustfmt::skip]
const MELEE: [Weapon; 33] = [
    ("fine rapier", 633, 3, 13, 1350, 0), ("silvered rapier", 633, 3, 13, 1350, 2),
    ("glowing rapier", 633, 4, 15, 1350, 3), ("silvery rapier", 633, 5, 16, 1300, 5),
    ("fine sabre", 514, 3, 15, 1485, 0), ("silvered sabre", 514, 3, 15, 1485, 2),
    ("glowing sabre", 514, 4, 17, 1485, 3), ("silvery sabre", 514, 5, 18, 1435, 5),
    ("fine longsword", 64, 3, 13, 1350, 0), ("silvered longsword", 64, 3, 13, 1350, 2),
    ("glowing longsword", 64, 4, 15, 1350, 3), ("silvery longsword", 64, 5, 16, 1300, 5),
    ("fine shortsword", 67, 2, 10, 1000, 0), ("silvered shortsword", 67, 2, 10, 1000, 2),
    ("glowing shortsword", 67, 3, 11, 1000, 3), ("silvery shortsword", 67, 4, 12, 950, 5),
    ("fine dagger", 68, 1, 6, 900, 0), ("silvered dagger", 68, 1, 6, 900, 2),
    ("glowing dagger", 68, 2, 7, 900, 3), ("silvery dagger", 68, 3, 8, 850, 5),
    ("silvered broadsword", 65, 3, 14, 1500, 2),
    ("fine battle axe", 71, 4, 16, 1725, 0), ("silvered battle axe", 71, 4, 16, 1725, 2),
    ("glowing battle axe", 71, 5, 19, 1725, 3),
    ("silvered mace", 87, 3, 13, 1350, 2), ("glowing mace", 87, 4, 15, 1350, 3),
    ("fine warhammer", 91, 4, 15, 1625, 0), ("silvered warhammer", 91, 4, 15, 1625, 2),
    ("silvered greatsword", 78, 6, 22, 2200, 2), ("glowing greatsword", 78, 7, 25, 2200, 3),
    ("fine quarterstaff", 100, 2, 13, 1200, 0), ("silvered quarterstaff", 100, 2, 13, 1200, 2),
    ("glowing quarterstaff", 100, 3, 15, 1200, 3),
];

#[rustfmt::skip]
const BOWS: [Weapon; 8] = [
    ("glowing shortbow", 208, 3, 13, 1300, 8), ("fey-oak shortbow", 208, 4, 15, 1200, 10),
    ("glowing longbow", 591, 4, 17, 1575, 10), ("fey-oak longbow", 591, 6, 20, 1475, 12),
    ("glowing crossbow", 623, 5, 20, 1800, 8), ("fey-oak crossbow", 623, 7, 23, 1700, 10),
    ("glowing heavy crossbow", 624, 8, 26, 2025, 8), ("fey-oak heavy crossbow", 624, 10, 30, 1925, 10),
];

fn id_of(name: &str) -> String {
    name.replace([' ', '-'], "_")
}

/// The same kind of thing as the plain one, so the same classes may use it.
fn used_as(new: &Item, plain: &Item) {
    assert_eq!(
        (new.item_type, new.wpntype, new.armtype, new.classes),
        (plain.item_type, plain.wpntype, plain.armtype, plain.classes),
        "{}",
        new.name
    );
    let named = |i: &Item| {
        let list = i.abilities.iter().filter(|a| a.0 == Ability::ClassItem);
        list.map(|a| a.1).collect::<Vec<_>>()
    };
    assert_eq!(named(new), named(plain), "{}", new.name);
}

#[test]
fn every_new_weapon_has_the_designs_numbers() {
    let w = world();
    for (name, like, min, max, speed, accuracy) in MELEE.into_iter().chain(BOWS) {
        let new = item(&w, &id_of(name));
        assert_eq!(new.name, name);
        assert_eq!(
            (new.mindmg, new.maxdmg, new.speed, new.accuracy),
            (min, max, speed, accuracy),
            "{name}"
        );
        used_as(&new, &w.items[&ItemNo(like)]);
        let grade = name.split(' ').next().unwrap();
        let (cost, level, magical) = match grade {
            "fine" => (250, None, None),
            "silvered" => (350, Some(10), None),
            "glowing" => (400, Some(10), Some(1)),
            "silvery" => (600, Some(12), Some(1)),
            _ => (1200, Some(20), Some(1)),
        };
        assert_eq!((new.cost, new.currency), (cost, Currency::Gold), "{name}");
        assert_eq!(has(&new, Ability::MinLevel), level, "{name}");
        assert_eq!(has(&new, Ability::Magical), magical, "{name}");
        assert!(new.desc.iter().all(|l| l.len() <= 60), "{:?}", new.desc);
        assert!(!new.desc[0].is_empty(), "{name}");
        assert!(new.name.len() <= 29, "{name}");
    }
    // silvery is easier to backstab with, and fey-oak harder to hit
    assert_eq!(
        has(&item(&w, "silvery_dagger"), Ability::BackstabAv),
        Some(15)
    );
    assert_eq!(
        has(&item(&w, "silvery_rapier"), Ability::BackstabAv),
        Some(-5)
    );
    assert_eq!(has(&item(&w, "fey_oak_longbow"), Ability::Dodge), Some(7));
    lua::stop();
}

/// Name, the plain scale piece, armour, damage resistance, weight, price in gold.
#[rustfmt::skip]
const ARMOUR: [(&str, i32, i16, i16, i16, u16); 3] = [
    ("drake-scale tunic", 15, 225, 68, 700, 2000),
    ("drake-scale leggings", 25, 82, 11, 220, 640),
    ("drake-scale gauntlets", 43, 68, 7, 220, 320),
];

#[test]
fn drake_scale_is_scales_step_at_level_twenty() {
    let w = world();
    for (name, like, ac, dr, weight, cost) in ARMOUR {
        let new = item(&w, &id_of(name));
        assert_eq!(new.name, name);
        assert_eq!(
            (new.ac, new.dr, new.weight, new.cost, new.currency),
            (ac, dr, weight, cost, Currency::Gold),
            "{name}"
        );
        assert_eq!(has(&new, Ability::MinLevel), Some(20), "{name}");
        used_as(&new, &w.items[&ItemNo(like)]);
    }
    lua::stop();
}

fn shop_of(w: &World, room: &str) -> ShopNo {
    w.room(named(room)).unwrap().shopnum
}

fn shelves(w: &World, room: &str) -> Vec<String> {
    let stock = w.shops[&shop_of(w, room)].stock.iter();
    let mut names: Vec<String> = stock
        .filter(|s| s.item.0 != 0)
        .map(|s| w.items[&s.item].name.clone())
        .collect();
    names.sort();
    names
}

/// The sorted names of `list` and of the stock items `sold` again.
fn expected<'a>(w: &World, list: impl IntoIterator<Item = &'a str>, sold: &[i32]) -> Vec<String> {
    let mut names: Vec<String> = list.into_iter().map(String::from).collect();
    names.extend(sold.iter().map(|&n| w.items[&ItemNo(n)].name.clone()));
    names.sort();
    names
}

fn rich(w: &mut World, id: SessionId) {
    let p = crate::casting::plr(w, id);
    p.coins.gold = 20_000;
    (p.basstr, p.str, p.maxwgt) = (250, 250, 17_000);
}

#[test]
fn the_towers_floors_have_their_stock() {
    let mut w = world();
    let id = player(&mut w, "Ayla", named("fourways_tower_hall"));
    for floor in ["second", "third", "fourth", "top"] {
        assert!(move_user(&mut w, id, UP, 0), "up to {floor}");
        let key = named(&format!("fourways_tower_{floor}"));
        assert_eq!(crate::old_trade_road::at(&w, id), key);
        let desc = &w.room(key).unwrap().desc;
        assert!(desc.iter().all(|l| l.len() <= 70), "{desc:?}");
    }
    let melee = |from: usize, to: usize| MELEE[from..to].iter().map(|x| x.0);
    assert_eq!(
        shelves(&w, "fourways_tower_second"),
        expected(&w, melee(0, 20), &[])
    );
    assert_eq!(
        shelves(&w, "fourways_tower_third"),
        expected(&w, melee(20, 33), &[116, 178, 295, 863, 864])
    );
    let bows = BOWS.iter().map(|x| x.0).chain(ARMOUR.iter().map(|x| x.0));
    assert_eq!(
        shelves(&w, "fourways_tower_fourth"),
        expected(&w, bows, &[])
    );
    for floor in ["second", "third", "fourth"] {
        let number = shop_of(&w, &format!("fourways_tower_{floor}"));
        assert_eq!(w.shops[&number].markup, 275, "{floor}");
    }
    lua::stop();
}

#[test]
fn a_floor_lists_sells_and_buys_back() {
    let mut w = world();
    let id = player(&mut w, "Ayla", named("fourways_tower_second"));
    rich(&mut w, id);
    let seen = say(&mut w, id, "list");
    assert!(
        seen.contains("silvery rapier") && seen.contains("fine dagger"),
        "{seen}"
    );
    say(&mut w, id, "buy silvery rapier");
    assert!(say(&mut w, id, "inventory").contains("silvery rapier"));
    // 600 gold and 275% more, in copper; Charm then moves it a little
    let charm = crate::casting::plr(&mut w, id).cha;
    let price = silvermere_rules::economy::buy_price(600, Currency::Gold, 275, charm);
    let c = crate::casting::plr(&mut w, id).coins;
    let held = [
        (c.copper, 1),
        (c.silver, 10),
        (c.gold, 100),
        (c.platinum, 10_000),
        (c.runic, 1_000_000),
    ];
    let left: u64 = held.iter().map(|&(n, v)| u64::from(n) * v).sum();
    assert_eq!(left, 20_000 * 100 - price);
    say(&mut w, id, "sell silvery rapier");
    assert!(!say(&mut w, id, "inventory").contains("silvery rapier"));
    lua::stop();
}

#[test]
fn the_top_trains_anybody_from_fifteen_to_thirty() {
    let w = world();
    let trainer = &w.shops[&shop_of(&w, "fourways_tower_top")];
    assert_eq!(trainer.shop_type, ShopType::Training);
    assert_eq!(
        (
            trainer.minlevel,
            trainer.maxlevel,
            trainer.trainclass.0,
            trainer.markup
        ),
        (15, 30, 0, 5000)
    );
    lua::stop();
}

#[test]
fn the_post_banks_and_heals() {
    let mut w = world();
    let id = player(&mut w, "Ayla", named("fourways_bank"));
    rich(&mut w, id);
    // a bank keeps its book by the account
    w.session_mut(id).unwrap().account = Some(AccountRef {
        id: AccountId(1),
        username: "AYLA".into(),
        sysop: false,
        gameop: false,
        sex: b'F',
    });
    assert_eq!(
        w.shops[&shop_of(&w, "fourways_bank")].shop_type,
        ShopType::Bank
    );
    say(&mut w, id, "deposit 500");
    assert_ne!(crate::casting::plr(&mut w, id).coins.gold, 20_000);
    let seen = say(&mut w, id, "bankbook");
    assert!(seen.contains("Fourways Counting House"), "{seen}");
    say(&mut w, id, "withdraw 500");
    put(&mut w, id, named("fourways_healer"));
    rooms::tick(&mut w);
    crate::casting::plr(&mut w, id).hp = 19_900;
    say(&mut w, id, "buy healing");
    assert_eq!(crate::casting::plr(&mut w, id).hp, 20_000);
    lua::stop();
}

const BLADES: [i32; 10] = [64, 65, 67, 68, 71, 78, 87, 91, 514, 633];
const PLATE: [i32; 9] = [14, 18, 19, 24, 27, 28, 37, 44, 51];

#[test]
fn the_posts_shops_have_plain_goods_at_a_siege_price() {
    let w = world();
    for (room, goods) in [
        ("fourways_general_store", &[175, 282, 283, 570][..]),
        ("fourways_chandler", &[30, 33, 175, 176, 191]),
        ("fourways_tannery", &[12, 23, 40, 41, 49, 281]),
    ] {
        assert_eq!(shelves(&w, room), expected(&w, [], goods), "{room}");
        assert_eq!(w.shops[&shop_of(&w, room)].markup, 200, "{room}");
    }
    lua::stop();
}

#[test]
fn the_smithy_has_blades_in_stock_and_no_armour_yet() {
    let mut w = world();
    let id = player(&mut w, "Ayla", named("fourways_smithy"));
    rich(&mut w, id);
    let sold: Vec<i32> = BLADES.into_iter().chain(PLATE).collect();
    assert_eq!(shelves(&w, "fourways_smithy"), expected(&w, [], &sold));
    let smithy = w.shops[&shop_of(&w, "fourways_smithy")].clone();
    // the city's own prices
    assert_eq!(smithy.markup, w.shops[&ShopNo(6)].markup);
    for slot in smithy.stock.iter().filter(|s| s.item.0 != 0) {
        let rule = (slot.maxqty, slot.regentime, slot.regennum, slot.regenpct);
        if PLATE.contains(&slot.item.0) {
            assert_eq!(rule, (1, 240, 1, 10), "item {}", slot.item.0);
            assert_eq!(slot.qty, 0, "item {}", slot.item.0);
        } else {
            assert_eq!(rule, (5, 180, 1, 50), "item {}", slot.item.0);
            assert_eq!(slot.qty, 5, "item {}", slot.item.0);
        }
    }
    let seen = say(&mut w, id, "list");
    assert!(
        seen.contains("goods 633") && !seen.contains("goods 37 "),
        "{seen}"
    );
    say(&mut w, id, "buy goods 37");
    assert!(!say(&mut w, id, "inventory").contains("goods 37"));
    say(&mut w, id, "buy goods 633");
    assert!(say(&mut w, id, "inventory").contains("goods 633"));
    put(&mut w, id, named("fourways_smithy"));
    rooms::tick(&mut w);
    let seen = say(&mut w, id, "ask smith plate").replace(['\r', '\n'], " ");
    assert!(seen.contains("on a peg"), "{seen}");
    lua::stop();
}

/// What a shelf of the smithy holds now.
fn held(w: &World, shop: ShopNo, item: i32) -> u16 {
    let slot = w.shops[&shop].stock.iter().find(|s| s.item.0 == item);
    slot.unwrap().qty
}

#[test]
fn a_restock_brings_one_piece_of_armour_at_most() {
    let mut w = world();
    let shop = shop_of(&w, "fourways_smithy");
    // queue the smithy's timed shelves as a server start does, then pass restock times until one brings something
    let mut rng = SeededRng::new(1);
    check_initiate_restocking(&mut w, shop, &mut rng);
    let mut most = 0;
    for _ in 0..200 {
        for node in w.restock.iter_mut() {
            node.due = 0;
        }
        restock_items(&mut w, &mut rng);
        most = PLATE
            .iter()
            .map(|&n| held(&w, shop, n))
            .fold(most, u16::max);
    }
    assert_eq!(most, 1);
    lua::stop();
}

#[test]
fn pell_says_whats_upstairs() {
    let mut w = world();
    let id = player(&mut w, "Ayla", named("fourways_tower_hall"));
    rooms::tick(&mut w);
    for (line, answer) in [
        ("ask pell upstairs", "BOWS"),
        ("ask pell blades", "better than it was"),
        ("ask pell teaching", "JORAH turns people away"),
        ("ask pell scales", "Drake."),
    ] {
        let seen = say(&mut w, id, line).replace(['\r', '\n'], " ");
        assert!(seen.contains(answer), "{line}: {seen}");
    }
    lua::stop();
}

/// The least damage of many blows at a monster of this kind with one of the post's weapons, which does 10.
fn least_blow(kind: &str, weapon: &str) -> i32 {
    let mut w = world();
    let key = named("north_road_30");
    let id = player(&mut w, "Ayla", key);
    let number = item(&w, weapon).number;
    let it = w.items.get_mut(&number).unwrap();
    (it.mindmg, it.maxdmg) = (10, 10);
    let c = crate::casting::plr(&mut w, id);
    (c.weapon, c.level) = (number, 20);
    let m = put_monster(&mut w, kind, 9001, key);
    say(&mut w, id, "attack horse");
    say(&mut w, id, "attack orc");
    let mut least = i32::MAX;
    for _ in 0..60 {
        let mon = w.active_monsters.peek_mut(m).unwrap();
        (mon.hp, mon.maxhp, mon.ac, mon.dr) = (30_000, 30_000, 0, 0);
        crate::old_trade_road_shrine::lines(&mut w, id);
        crate::casting::plr(&mut w, id).energy = 1000;
        do_autocombat_for_user(&mut w, id);
        for line in crate::old_trade_road_shrine::lines(&mut w, id) {
            if let Some((_, rest)) = line.split_once(" for ")
                && let Some((n, _)) = rest.split_once(" damage")
                && line.starts_with("You ")
            {
                least = least.min(n.parse().unwrap());
            }
        }
    }
    assert!(least < i32::MAX, "nothing hit");
    lua::stop();
    least
}

#[test]
fn silver_hurts_the_undead() {
    let plain = least_blow("skeletal_horse", "fine_dagger");
    assert_eq!(least_blow("skeletal_horse", "silvered_dagger"), plain + 2);
    // and nobody else
    assert_eq!(
        least_blow("orc_berserker", "silvered_dagger"),
        least_blow("orc_berserker", "fine_dagger")
    );
}
