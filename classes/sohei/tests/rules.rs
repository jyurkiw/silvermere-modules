//! The Sohei's rules (sohei/sohei.lua): two-handed blunt weapons only, no shield, and Kai
//! powers kept apart (`learns_power`).

use crate::casting::plr;
use crate::combat_flow::{QUARTERSTAFF, SHORTSWORD, kang};
use crate::sohei_world::*;

use silvermere_engine::spells::spellbook::update_kai_powers;
use silvermere_engine::{SessionId, World, lua};
use silvermere_types::enums::MessageLevel;
use silvermere_types::ids::{ItemNo, SpellNo};

/// A can_use refusal: `Some(Some(line))` with the script's line, `Some(None)` for the
/// stock line, `None` when allowed.
fn refusal(w: &mut World, id: SessionId, item: ItemNo, how: &str) -> Option<Option<String>> {
    lua::refuse_use(w, id, item, how).map(|m| {
        m.map(|m| {
            let d = format!("{m:?}");
            d.strip_prefix("ScriptText { text: \"")
                .and_then(|t| t.strip_suffix("\" }"))
                .unwrap_or_else(|| panic!("a script line: {d}"))
                .to_owned()
        })
    })
}

const ONLY: &str = "Sohei fight with two-handed staves and clubs.";

#[test]
fn a_sohei_wields_only_two_handed_blunt_weapons() {
    let mut w = world(1);
    let id = sohei(&mut w, "Devin", 5);
    assert_eq!(refusal(&mut w, id, QUARTERSTAFF, "wield"), None);
    let club = item(&w, "wolf-teeth club");
    assert_eq!(refusal(&mut w, id, club, "wield"), None);
    for weapon in [SHORTSWORD, HALBERD] {
        assert_eq!(
            refusal(&mut w, id, weapon, "wield"),
            Some(Some(ONLY.into()))
        );
    }
    // no shield beside the staff: the stock refusal
    assert_eq!(refusal(&mut w, id, SHIELD, "wear"), Some(None));
    lua::stop();
}

#[test]
fn other_classes_keep_their_weapons_and_shields() {
    let mut w = world(1);
    let id = kang(&mut w, "Thorin", MessageLevel::High);
    for weapon in [SHORTSWORD, HALBERD, QUARTERSTAFF] {
        assert_eq!(refusal(&mut w, id, weapon, "wield"), None);
    }
    assert_eq!(refusal(&mut w, id, SHIELD, "wear"), None);
    lua::stop();
}

fn book(w: &mut World, id: SessionId) -> Vec<SpellNo> {
    plr(w, id)
        .spellbook
        .iter()
        .copied()
        .filter(|n| n.0 != 0)
        .collect()
}

#[test]
fn a_sohei_learns_its_forms_and_no_other_kai_power() {
    let mut w = world(1);
    let id = sohei(&mut w, "Devin", 12);
    plr(&mut w, id)
        .spellbook
        .iter_mut()
        .for_each(|s| *s = SpellNo(0));
    update_kai_powers(&mut w, id);
    let mut learned = book(&mut w, id);
    learned.sort();
    let mut want: Vec<SpellNo> = ["bull", "lotu", "ox", "ring", "moun", "cran"]
        .iter()
        .map(|s| form(&w, s))
        .collect();
    want.sort();
    assert_eq!(learned, want, "the forms of level 12 and below, no Tiger");
    lua::stop();
}

#[test]
fn a_mystic_learns_no_sohei_form() {
    let mut w = world(1);
    let id = kang(&mut w, "Kenji", MessageLevel::High);
    let c = plr(&mut w, id);
    (c.class, c.level) = (MYSTIC, 40);
    c.spellbook = vec![SpellNo(0); 100];
    c.nspellslots = 100;
    update_kai_powers(&mut w, id);
    // the stock Kai powers (the fixture's stand-ins), and no form
    let learned = book(&mut w, id);
    assert!(learned.contains(&TIGER), "{learned:?}");
    assert!(learned.iter().all(|n| n.0 < 2000), "{learned:?}");
    lua::stop();
}
