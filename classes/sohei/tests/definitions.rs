//! The Sohei's records (sohei/sohei.lua, forms.lua and gear.lua) as the design sets them:
//! the class, its titles and HELP topic, the thirteen forms, the weapons, the two shops and
//! their rooms.

use crate::sohei_world::*;

use silvermere_engine::lua;
use silvermere_rules::rng::SeededRng;
use silvermere_script::define::install;
use silvermere_script::{IdLock, Kind, StockNames, load_sources};
use silvermere_types::enums::{Ability, ArmourType, Magery, RoomType, WeaponClass, WeaponType};
use silvermere_types::ids::{ItemNo, RoomKey};

#[test]
fn the_class_is_class_19_as_designed() {
    let w = world(1);
    let c = &w.classes[&CLASS];
    assert_eq!(c.name, "Sohei");
    // 7-11 HP a level, 180% experience
    assert_eq!((c.basehp, c.hplevel), (7, 4));
    assert_eq!(c.exp, 80);
    assert_eq!((c.magery, c.magelvl), (Magery::Kai, 1));
    // fighting 4
    assert_eq!(c.combat, 6);
    assert_eq!(c.weapon, WeaponClass::All);
    assert_eq!(c.armour, ArmourType::Scalemail);
    let abilities: Vec<(Ability, i16)> = c
        .abilities
        .iter()
        .copied()
        .filter(|a| a.0 != Ability::None)
        .collect();
    assert_eq!(abilities, [(Ability::Critical, 10), (Ability::Bash, 0)]);
    // the block's parts in order
    let titles: String = w
        .text_blocks
        .values()
        .filter(|t| t.number == c.titles)
        .map(|t| t.text.as_str())
        .collect();
    let lines: Vec<&str> = titles.lines().collect();
    assert_eq!(lines[0], "Acolyte");
    assert_eq!(lines[1], "Temple Guard");
    assert_eq!(lines[14], "Warrior Monk");
    assert_eq!(lines[44], "Abbot's Fist");
    assert_eq!(lines[69], "Warrior Saint");
    assert_eq!(lines[109], "Warrior Saint");
    lua::stop();
}

#[test]
fn help_sohei_is_the_stock_class_box() {
    // the definitions alone, as `scripts check` collects them: the class and its forms,
    // with the stock spells the forms copy
    let vm = crate::support::vm();
    let mut stock = StockNames::default();
    for n in [SWAN, MANTIS, PURIFY] {
        stock.add(Kind::Spell, i64::from(n.0), "stock");
    }
    stock.add(Kind::Item, 100, "stock");
    stock.add(Kind::Shop, 18, "stock");
    stock.add(Kind::Shop, 168, "stock");
    let col = install(vm.lua(), IdLock::default(), stock).unwrap();
    let mut src = crate::commons::sources();
    src.retain(|(path, _)| path.ends_with(".lua"));
    src.push(crate::support::help_format());
    src.extend(crate::support::records("classes/sohei"));
    src.push((
        "packs/sohei/forms.lua".into(),
        crate::sohei_world::FORMS.into(),
    ));
    src.push(("packs/sohei/sohei.lua".into(), SOHEI.into()));
    load_sources(&vm, &src, &mut SeededRng::new(0)).expect("the pack loads");
    let (defs, _) = col.finish().unwrap_or_else(|e| panic!("{e:?}"));
    let help = defs.help.iter().find(|h| h.words == "Sohei").unwrap();
    let (words, text) = (&help.words, &help.text);
    // HELP finds it by the class's name
    for typed in ["sohei", "Sohei", "soh"] {
        assert!(
            silvermere_engine::help::matches_any_word(typed, words),
            "{typed}"
        );
    }
    let rows = crate::support::screen_rows(text);
    let row = |text: &str| format!("║ {text:<74}║");
    assert_eq!(rows[1], row(&format!("SOHEI{}EXP: 180%", " ".repeat(59))));
    let all = rows.join("\n");
    for part in [
        "warrior monks of the mountain temples",
        "HP/Level: 7-11",
        "Magic: Kai",
        "Combat: Good",
        "Weapons: Two-handed blunt",
        "Armour: Scale",
        "Abilities: Kai powers, critical hits.",
    ] {
        assert!(all.contains(part), "{part}: {all}");
    }
    assert!(rows.iter().all(|r| r.chars().count() == 77), "{rows:#?}");
}

/// (short, name, level, Kai, duration in rounds, energy)
const FORMS: [(&str, &str, u16, i16, i16, u16); 13] = [
    ("bull", "way of the bull", 2, 1, 60, 0),
    ("lotu", "way of the lotus", 3, 2, 0, 0),
    ("ox", "way of the ox", 5, 3, 60, 0),
    ("ring", "way of the ringing staff", 7, 3, 10, 0),
    ("moun", "way of the mountain", 9, 4, 45, 0),
    ("cran", "way of the crane", 12, 4, 20, 0),
    ("metr", "way of the meteor", 15, 6, 0, 1000),
    ("iskn", "way of the iron skin", 18, 6, 40, 0),
    ("ghst", "way of the hungry ghost", 21, 20, 0, 1000),
    ("typh", "way of the typhoon", 24, 6, 10, 0),
    ("bell", "way of the golden bell", 27, 8, 28, 0),
    ("heav", "way of the shaking heavens", 30, 12, 28, 0),
    ("stil", "way of the still water", 35, 15, 0, 0),
];

#[test]
fn the_forms_are_kai_powers_at_their_levels_and_costs() {
    let w = world(1);
    for (short, name, level, kai, duration, energy) in FORMS {
        let s = &w.spells[&form(&w, short)];
        assert_eq!(s.name, name);
        assert_eq!(s.magery, Magery::Kai, "{name}");
        assert_eq!((s.level, s.mana), (level, kai), "{name}");
        assert_eq!(s.duration, duration, "{name}");
        assert_eq!(s.energy, energy, "{name}");
        // no level scaling on the lasting ones: their numbers are their own
        if duration > 0 {
            assert_eq!((s.mininc, s.maxinc, s.durinc), (0, 0, 0), "{name}");
        }
    }
    let abilities = |short: &str| -> Vec<(Ability, i16)> {
        w.spells[&form(&w, short)]
            .abilities
            .iter()
            .copied()
            .filter(|a| a.0 != Ability::None && a.0 != Ability::DescMsg)
            .collect()
    };
    assert_eq!(abilities("ox"), [(Ability::Strength, 10)]);
    assert_eq!(
        abilities("moun"),
        [
            (Ability::Defence, 10),
            (Ability::DamageResist, 2),
            (Ability::EnergyUse, 110)
        ]
    );
    assert_eq!(abilities("iskn"), [(Ability::DamageResist, 5)]);
    // Lotus heals as the Swan; the Meteor and the Hungry Ghost are the hooks' alone
    assert_eq!(abilities("lotu"), [(Ability::Heal, 0)]);
    assert!(abilities("metr").is_empty());
    assert!(abilities("ghst").is_empty());
    // poison, and the stock slow: a defined spell holds each ability once
    assert_eq!(
        abilities("stil"),
        [(Ability::CurePoison, 0), (Ability::RemoveSpell, 59)]
    );
    lua::stop();
}

/// (name, level, damage, speed, Str, accuracy, gold, magical, quality, hits magical)
type Weapon = (
    &'static str,
    i16,
    (i16, i16),
    i16,
    i16,
    i16,
    u16,
    i16,
    i16,
    i16,
);

const WEAPONS: [Weapon; 13] = [
    ("wolf-teeth club", 0, (6, 21), 2100, 70, -1, 15, 0, 0, 0),
    ("metal staff", 0, (8, 26), 2600, 85, -3, 25, 0, 0, 0),
    ("three-piece staff", 0, (3, 14), 1350, 40, 2, 20, 0, 0, 0),
    ("meteor hammer", 0, (5, 18), 1800, 55, 3, 30, 0, 0, 0),
    ("three-ringed staff", 0, (4, 15), 1500, 45, 3, 40, 0, 0, 0),
    ("four-ringed staff", 10, (5, 18), 1550, 50, 4, 600, 0, 1, 0),
    (
        "iron-fanged wolf-teeth club",
        12,
        (8, 26),
        2200,
        75,
        0,
        800,
        0,
        1,
        0,
    ),
    ("six-ringed staff", 15, (7, 22), 1700, 55, 5, 1500, 1, 2, 0),
    (
        "dragon-knot three-piece staff",
        15,
        (6, 21),
        1600,
        50,
        5,
        1600,
        1,
        2,
        0,
    ),
    (
        "black iron war-staff",
        18,
        (12, 36),
        2800,
        90,
        -2,
        1800,
        1,
        2,
        0,
    ),
    ("nine-ringed staff", 20, (9, 28), 2000, 60, 6, 4000, 2, 3, 2),
    (
        "star-metal meteor hammer",
        25,
        (10, 29),
        2200,
        60,
        6,
        5000,
        3,
        3,
        0,
    ),
    (
        "twelve-ringed staff",
        30,
        (11, 34),
        2400,
        65,
        8,
        7500,
        3,
        4,
        3,
    ),
];

#[test]
fn the_weapons_are_two_handed_blunt_as_designed() {
    let w = world(1);
    for (name, level, (lo, hi), speed, str, acc, gold, magical, quality, hits) in WEAPONS {
        let it = &w.items[&item(&w, name)];
        assert_eq!(it.wpntype, WeaponType::TwoHandBlunt, "{name}");
        assert_eq!((it.mindmg, it.maxdmg), (lo, hi), "{name}");
        assert_eq!(
            (it.speed, it.strreq, it.accuracy),
            (speed, str, acc),
            "{name}"
        );
        assert_eq!(it.cost, gold, "{name}");
        assert_eq!(format!("{:?}", it.currency), "Gold", "{name}");
        let has = |a: Ability| it.abilities.iter().find(|x| x.0 == a).map_or(0, |x| x.1);
        assert_eq!(has(Ability::MinLevel), level, "{name}");
        assert_eq!(has(Ability::Magical), magical, "{name}");
        assert_eq!(has(Ability::Quality), quality, "{name}");
        assert_eq!(has(Ability::HitMagical), hits, "{name}");
        // no class list
        assert!(it.classes.iter().all(|c| c.0 == 0), "{name}");
        // the look text: the old names only there, lines of the stock width
        assert!(it.desc.iter().all(|l| l.len() <= 60), "{name}");
        assert!(!it.desc[0].is_empty(), "{name}");
    }
    let staff = &w.items[&item(&w, "metal staff")];
    assert!(staff.desc.join(" ").contains("tiebang"), "{:?}", staff.desc);
    lua::stop();
}

fn stock(w: &silvermere_engine::World, shop: &str) -> (u16, Vec<ItemNo>) {
    let s = w.shops.values().find(|s| s.name == shop).unwrap();
    let items = s
        .stock
        .iter()
        .map(|x| x.item)
        .filter(|n| n.0 != 0)
        .collect();
    (s.markup, items)
}

#[test]
fn the_shops_sell_them_at_colins_and_the_towers_markup() {
    let w = world(1);
    let (markup, jade) = stock(&w, "The Jade Ring Armoury");
    assert_eq!(markup, 100);
    let names: Vec<&str> = jade.iter().map(|n| w.items[n].name.as_str()).collect();
    assert_eq!(names, WEAPONS[..5].iter().map(|x| x.0).collect::<Vec<_>>());
    let (markup, wagon) = stock(&w, "The Traveling Wagon");
    assert_eq!(markup, 275);
    let names: Vec<&str> = wagon.iter().map(|n| w.items[n].name.as_str()).collect();
    assert_eq!(names, WEAPONS[5..].iter().map(|x| x.0).collect::<Vec<_>>());
    lua::stop();
}

fn room_named(w: &silvermere_engine::World, name: &str) -> RoomKey {
    *w.rooms
        .iter()
        .find(|(_, r)| r.name == name)
        .map(|(k, _)| k)
        .unwrap_or_else(|| panic!("no room {name}"))
}

/// Exit `dir` (0 north ... 8 up, 9 down) of `room`, as a room on map 1.
fn exit(w: &silvermere_engine::World, room: RoomKey, dir: usize) -> u32 {
    w.rooms[&room].exits[dir].target.0
}

#[test]
fn the_armoury_is_up_from_colins_and_the_wagon_north_of_the_clearing() {
    let w = world(1);
    let jade = room_named(&w, "Colin's Maces, Upper Floor");
    let wagon = room_named(&w, "Darkwood Forest, Traveling Wagon");
    for (room, shop) in [
        (jade, "The Jade Ring Armoury"),
        (wagon, "The Traveling Wagon"),
    ] {
        let r = &w.rooms[&room];
        assert_eq!(room.map.0, 1);
        assert_eq!(r.room_type, RoomType::Shop);
        assert_eq!(w.shops[&r.shopnum].name, shop);
        assert!(r.desc.iter().filter(|l| !l.is_empty()).count() <= 7);
    }
    // up and down between Colin's and the armoury; Colin's keeps its east exit
    assert_eq!(exit(&w, COLINS, 8), jade.room.0);
    assert_eq!(exit(&w, jade, 9), COLINS.room.0);
    assert_eq!(exit(&w, COLINS, 2), GUILD_ST.room.0);
    // north and south between the clearing and the wagon; the clearing keeps its exits
    assert_eq!(exit(&w, CLEARING, 0), wagon.room.0);
    assert_eq!(exit(&w, wagon, 1), CLEARING.room.0);
    assert_eq!(exit(&w, CLEARING, 3), TOWER.room.0);
    assert_eq!(exit(&w, CLEARING, 4), FORK.room.0);
    lua::stop();
}
