//! The Warden's gear rules (warden/warden.lua's can_use) on the casting fixture: armour by
//! level, and two-handed and ranged weapons only.

use crate::casting::{druid, plr, world};
use crate::warden_definitions::{CLASS, PACK, RANGED, WARDEN};

use std::sync::Arc;

use silvermere_engine::lua::{self, ScriptSetup};
use silvermere_engine::{SessionId, World};
use silvermere_script::IdLock;
use silvermere_types::enums::{ArmourType, ItemType, WeaponType, WornLocation};
use silvermere_types::ids::{ClassNo, ItemNo};

const WEAPON: ItemNo = ItemNo(1);
const ARMOUR: ItemNo = ItemNo(2);
/// The stock sling: one-handed, tagged ranged.
const SLING: ItemNo = ItemNo(625);

/// The casting fixture with the Warden script running, class 17 in the world, item 1 a
/// weapon, item 2 body armour, and the stock missile weapons.
fn setup() -> World {
    let mut w = world();
    let mut cls = w.classes.values().next().unwrap().clone();
    cls.number = ClassNo(17);
    cls.name = "Warden".into();
    w.classes.insert(cls.number, cls);
    w.items.get_mut(&WEAPON).unwrap().item_type = ItemType::Weapon;
    let armour = w.items.get_mut(&ARMOUR).unwrap();
    armour.item_type = ItemType::Armour;
    armour.worn = WornLocation::Torso;
    // the stock missile weapons the pack tags, as one-handed blunt weapons
    for n in RANGED {
        let mut it = w.items[&WEAPON].clone();
        it.number = ItemNo(n);
        it.wpntype = WeaponType::OneHandBlunt;
        w.items.insert(it.number, it);
    }
    w.script_setup = Some(Arc::new(ScriptSetup {
        sources: vec![
            crate::support::help_format(),
            ("packs/warden/pack.toml".into(), PACK.into()),
            ("packs/warden/classes/warden.json".into(), CLASS.into()),
            ("packs/warden/warden.lua".into(), WARDEN.into()),
        ],
        memory: 16 * 1024 * 1024,
        budgets: Default::default(),
        lock: IdLock::parse("class warden:warden = 17\n").unwrap(),
    }));
    lua::start(&mut w).expect("the Warden starts");
    w
}

fn warden(w: &mut World, level: u16) -> SessionId {
    let id = druid(w, "Devin", level);
    plr(w, id).class = ClassNo(17);
    id
}

/// A can_use refusal with the script's line as text: `Some(Some(line))`, `Some(None)` for
/// the stock line, `None` when allowed.
fn refusal(w: &mut World, id: SessionId, item: ItemNo, how: &str) -> Option<Option<String>> {
    lua::refuse_use(w, id, item, how).map(|m| {
        m.map(|m| {
            let d = format!("{m:?}");
            let text = d
                .strip_prefix("ScriptText { text: \"")
                .and_then(|t| t.strip_suffix("\" }"))
                .unwrap_or_else(|| panic!("a script line: {d}"));
            text.to_owned()
        })
    })
}

fn wear(w: &mut World, id: SessionId, armour: ArmourType) -> Option<Option<String>> {
    w.items.get_mut(&ARMOUR).unwrap().armtype = armour;
    refusal(w, id, ARMOUR, "wear")
}

fn wield(w: &mut World, id: SessionId, kind: WeaponType) -> Option<Option<String>> {
    w.items.get_mut(&WEAPON).unwrap().wpntype = kind;
    refusal(w, id, WEAPON, "wield")
}

#[test]
fn a_warden_wears_heavier_armour_as_it_levels() {
    let mut w = setup();
    let id = warden(&mut w, 9);
    assert_eq!(wear(&mut w, id, ArmourType::StuddedRigidLeather), None);
    assert_eq!(
        wear(&mut w, id, ArmourType::Chainmail),
        Some(Some("You may not wear chainmail until level 10.".into()))
    );
    plr(&mut w, id).level = 10;
    assert_eq!(wear(&mut w, id, ArmourType::Chainmail), None);
    assert_eq!(
        wear(&mut w, id, ArmourType::Scalemail),
        Some(Some("You may not wear scalemail until level 20.".into()))
    );
    plr(&mut w, id).level = 20;
    assert_eq!(wear(&mut w, id, ArmourType::Scalemail), None);
    assert_eq!(
        wear(&mut w, id, ArmourType::Platemail),
        Some(Some("Wardens may not wear armour that heavy.".into()))
    );
    lua::stop();
}

#[test]
fn a_warden_wields_two_handers_and_ranged_weapons() {
    let mut w = setup();
    let id = warden(&mut w, 1);
    assert_eq!(wield(&mut w, id, WeaponType::TwoHandSharp), None);
    assert_eq!(wield(&mut w, id, WeaponType::TwoHandBlunt), None);
    let refused = Some(Some(
        "Wardens fight with two-handed and ranged weapons only.".into(),
    ));
    assert_eq!(wield(&mut w, id, WeaponType::OneHandBlunt), refused);
    // a one-handed ranged weapon is allowed by its tag
    assert_eq!(refusal(&mut w, id, SLING, "wield"), None);
    lua::stop();
}

#[test]
fn other_classes_are_untouched() {
    let mut w = setup();
    let id = druid(&mut w, "Bors", 1);
    assert_eq!(wear(&mut w, id, ArmourType::Platemail), None);
    assert_eq!(wield(&mut w, id, WeaponType::OneHandSharp), None);
    lua::stop();
}
