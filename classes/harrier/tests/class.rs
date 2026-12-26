//! The Harrier's class, help, hunting sling and gear rules (harrier.lua).

use silvermere_engine::{SessionId, World, lua};
use silvermere_types::enums::{Ability, ArmourType, Magery, MessageLevel, WeaponClass, WeaponType};
use silvermere_types::ids::ItemNo;

use crate::combat_flow::{QUARTERSTAFF, kang};
use crate::harrier_world::{
    BUCKLER, CLASS, JAVELIN, LONGBOW, NEWHAVEN, PACK, SHIELD, SHURIKEN, SLING, THROWING_AXE,
    harrier, hold, plr, try_world, world,
};

/// A can_use refusal's line, `None` when allowed.
fn refusal(w: &mut World, id: SessionId, item: ItemNo, how: &str) -> Option<String> {
    lua::refuse_use(w, id, item, how).map(|m| format!("{:?}", m.expect("a line of the pack's")))
}

fn refused(w: &mut World, id: SessionId, item: ItemNo, how: &str, line: &str) {
    let got = refusal(w, id, item, how).unwrap_or_else(|| panic!("{item:?} {how}: allowed"));
    assert!(got.contains(line), "{got}");
}

#[test]
fn the_class_is_defined_as_designed() {
    let w = world();
    let defs = crate::support::definitions(&w);
    let c = &defs.classes[0];
    assert_eq!(c.name.as_deref(), Some("Harrier"));
    assert_eq!(c.hp, Some((4, 8)));
    assert_eq!(c.exp, Some(200));
    assert_eq!(c.magic, Some((Magery::Druid, 2)));
    assert_eq!(c.fighting, Some(3), "on par with the Cleric and Warlock");
    assert_eq!(c.weapons, Some(WeaponClass::All));
    assert_eq!(c.armour, Some(ArmourType::StuddedRigidLeather));
    assert_eq!(c.abilities, [(Ability::Dodge, 25), (Ability::Bash, 0)]);
    assert!(w.classes.contains_key(&CLASS));
    lua::stop();
}

#[test]
fn the_last_title_goes_by_sex() {
    let w = world();
    let title = |level, sex| silvermere_engine::player::create::class_title(&w, CLASS, level, sex);
    assert_eq!(title(1, b'M'), "Fledgling");
    assert_eq!(title(69, b'F'), "Master Harrier");
    assert_eq!(title(70, b'M'), "Grand Huntsman");
    assert_eq!(title(110, b'F'), "Grand Huntswoman");
    lua::stop();
}

#[test]
fn help_finds_the_class_and_snipe() {
    let w = world();
    let defs = crate::support::definitions(&w);
    let topic = |typed: &str| {
        defs.help
            .iter()
            .find(|h| silvermere_engine::help::matches_any_word(typed, &h.words))
            .unwrap_or_else(|| panic!("no help for {typed}"))
    };
    for typed in ["harrier", "harriers"] {
        // the box's words in order, whatever row each falls on
        let rows = crate::support::screen_rows(&topic(typed).text).join(" ");
        let words: Vec<&str> = rows.split_whitespace().filter(|w| *w != "║").collect();
        let rows = words.join(" ");
        assert!(rows.contains("HARRIERS"), "{rows}");
        assert!(rows.contains("Ranged and thrown"), "{rows}");
    }
    assert!(topic("snipe").text.contains("SNIPE ORC NORTH"));
    lua::stop();
}

#[test]
fn newhaven_sells_a_free_hunting_sling() {
    let w = world();
    let sling = w
        .items
        .values()
        .find(|i| i.name == "hunting sling")
        .unwrap();
    assert_eq!((sling.mindmg, sling.maxdmg, sling.speed), (2, 9, 1000));
    assert_eq!((sling.strreq, sling.cost), (30, 0));
    assert_eq!(sling.wpntype, WeaponType::OneHandBlunt);
    assert!(
        sling
            .abilities
            .iter()
            .any(|(a, _)| *a == Ability::DelCleanup)
    );
    assert!(
        w.shops[&NEWHAVEN]
            .stock
            .iter()
            .any(|s| s.item == sling.number)
    );
    lua::stop();
}

#[test]
fn a_harrier_wields_ranged_and_thrown_weapons_only() {
    let mut w = world();
    let id = harrier(&mut w, "Devin", LONGBOW);
    let sling = w
        .items
        .values()
        .find(|i| i.name == "hunting sling")
        .unwrap()
        .number;
    for n in [LONGBOW, SLING, THROWING_AXE, JAVELIN, sling] {
        assert_eq!(refusal(&mut w, id, n, "wield"), None, "{n:?}");
    }
    for n in [QUARTERSTAFF, SHURIKEN] {
        refused(&mut w, id, n, "wield", "ranged and thrown weapons only");
    }
    lua::stop();
}

#[test]
fn a_buckler_goes_with_a_one_handed_thrown_weapon_only() {
    let mut w = world();
    let id = harrier(&mut w, "Devin", THROWING_AXE);
    assert_eq!(refusal(&mut w, id, BUCKLER, "wear"), None);
    refused(&mut w, id, SHIELD, "wear", "is a buckler");
    for n in [SLING, LONGBOW, JAVELIN, ItemNo(0)] {
        hold(&mut w, id, n);
        refused(&mut w, id, BUCKLER, "wear", "one-handed throwing weapon");
    }
    // and the other way about: the buckler is on
    hold(&mut w, id, THROWING_AXE);
    plr(&mut w, id).worn[0] = BUCKLER;
    assert_eq!(refusal(&mut w, id, THROWING_AXE, "wield"), None);
    for n in [SLING, LONGBOW, JAVELIN] {
        refused(&mut w, id, n, "wield", "Take off your buckler");
    }
    lua::stop();
}

#[test]
fn other_classes_are_untouched() {
    let mut w = world();
    let id = kang(&mut w, "Bors", MessageLevel::High);
    assert_eq!(refusal(&mut w, id, QUARTERSTAFF, "wield"), None);
    assert_eq!(refusal(&mut w, id, SHIELD, "wear"), None);
    lua::stop();
}

#[test]
fn a_bad_setting_stops_the_pack() {
    for bad in ["-1", "301", "\"ten\""] {
        let pack = PACK.replace("good_evil = 10", &format!("good_evil = {bad}"));
        let Err(why) = try_world(&pack) else {
            panic!("{bad} was taken");
        };
        assert!(why.contains("good_evil must be"), "{why}");
        lua::stop();
    }
}
