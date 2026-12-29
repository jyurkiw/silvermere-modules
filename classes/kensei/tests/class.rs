//! The Kensei's class, HELP topics, weapons, Kai powers and JUTSU list (kensei/kensei.lua),
//! and its swords, shop and back room (kensei/swords.lua), as design/kensei.md sets them.

use silvermere_engine::lua;
use silvermere_types::enums::{Ability, ArmourType, Currency, Magery, RoomType, WeaponClass};
use silvermere_types::ids::{ItemNo, SpellNo};

use crate::combat_flow::SHORTSWORD;
use crate::kensei_world::{
    BATTLE_AXE, BLADES, CLASS, CLUB, HELFGRIM, MYSTIC, SWAN, item_no, kensei, said, spell_no, world,
};
use crate::kensei_world::{JUTSU, KENSEI};
use crate::support::screen_rows;
use silvermere_engine::help::matches_any_word;
use silvermere_rules::rng::SeededRng;
use silvermere_script::define::install;
use silvermere_script::{IdLock, Kind, StockNames, load_sources};

#[test]
fn the_class_is_defined_as_designed() {
    let w = world();
    let c = &w.classes[&CLASS];
    assert_eq!(c.name, "Kensei");
    assert_eq!((c.basehp, c.hplevel), (4, 4));
    assert_eq!(c.exp, 100);
    assert_eq!((c.magery, c.magelvl), (Magery::Kai, 1));
    assert_eq!(c.combat, 7);
    assert_eq!(c.weapon, WeaponClass::AnyOneHand);
    assert_eq!(c.armour, ArmourType::StuddedRigidLeather);
    let abilities: Vec<(Ability, i16)> = c
        .abilities
        .iter()
        .copied()
        .filter(|a| a.0 != Ability::None)
        .collect();
    assert_eq!(
        abilities,
        [
            (Ability::Critical, 10),
            (Ability::Dodge, 25),
            (Ability::Bash, 0)
        ]
    );
    lua::stop();
}

#[test]
fn the_level_titles_follow_the_stock_bands() {
    let w = world();
    let block = w.classes[&CLASS].titles;
    let text: String = w
        .text_blocks
        .values()
        .filter(|b| b.number == block)
        .map(|b| b.text.as_str())
        .collect();
    let titles: Vec<&str> = text.lines().collect();
    for (level, title) in [
        (1, "Deshi"),
        (2, "Novice Blade"),
        (4, "Novice Blade"),
        (5, "Swordsman"),
        (10, "Kenshi"),
        (15, "Duelist"),
        (20, "Blade Adept"),
        (25, "Iai Adept"),
        (30, "Wandering Blade"),
        (35, "Blademaster"),
        (40, "Kengo"),
        (45, "Sword Sage"),
        (50, "Master of the Draw"),
        (55, "Edge of Heaven"),
        (60, "Grand Kengo"),
        (65, "Living Blade"),
        (70, "Sword Saint"),
        (110, "Sword Saint"),
    ] {
        assert_eq!(titles[level - 1], title, "level {level}");
    }
    lua::stop();
}

/// The pack's HELP topics, as the definitions give them to the server.
fn topics() -> Vec<(String, String)> {
    let vm = crate::support::vm();
    let mut stock = StockNames::default();
    for n in [37, 350] {
        stock.add(Kind::Spell, n, "");
    }
    for n in [64, 65, 67] {
        stock.add(Kind::Item, n, "stock");
    }
    stock.add(Kind::Shop, 5, "stock");
    let col = install(vm.lua(), IdLock::default(), stock).unwrap();
    let mut src = crate::commons::sources();
    src.retain(|(p, _)| p.ends_with(".lua"));
    src.push(crate::support::help_format());
    src.extend(crate::support::records("classes/kensei"));
    src.push(("packs/kensei/jutsu.lua".into(), JUTSU.into()));
    src.push(("packs/kensei/kensei.lua".into(), KENSEI.into()));
    load_sources(&vm, &src, &mut SeededRng::new(0)).expect("the Kensei loads for definitions");
    let (defs, _) = col.finish().unwrap_or_else(|missing| panic!("{missing:?}"));
    defs.help.into_iter().map(|h| (h.words, h.text)).collect()
}

#[test]
fn help_kensei_is_the_stock_class_box() {
    let topics = topics();
    let (words, text) = topics
        .iter()
        .find(|(w, _)| w.starts_with("Kensei"))
        .unwrap();
    for typed in ["kensei", "sword", "Sword Saints"] {
        assert!(matches_any_word(typed, words), "{typed}");
    }
    let rows = screen_rows(text);
    let row = |text: &str| format!("║ {text:<74}║");
    assert_eq!(rows[1], row(&format!("KENSEI{}EXP: 200%", " ".repeat(58))));
    assert!(
        rows.iter()
            .any(|r| r.contains("given their lives to a single blade")),
        "{rows:#?}"
    );
    assert!(
        rows.contains(&row("Abilities: Jutsu, critical hits, dodge. (HELP JUTSU)")),
        "{rows:#?}"
    );
    assert!(rows.iter().all(|r| r.chars().count() == 77), "{rows:#?}");
    let (_, jutsu) = topics.iter().find(|(w, _)| w == "Jutsu").unwrap();
    assert!(jutsu.contains("Quick Draw (2)"), "{jutsu}");
    assert!(jutsu.contains("Peerless Blade (35)"), "{jutsu}");
    assert!(jutsu.lines().all(|l| l.len() <= 79), "{jutsu}");
}

/// A can_use refusal's line, `Some(None)` for the stock line, `None` when allowed.
fn wield(
    w: &mut silvermere_engine::World,
    id: silvermere_engine::SessionId,
    item: ItemNo,
) -> Option<Option<String>> {
    lua::refuse_use(w, id, item, "wield").map(|m| {
        m.map(|m| {
            let d = format!("{m:?}");
            d.strip_prefix("ScriptText { text: \"")
                .and_then(|t| t.strip_suffix("\" }"))
                .unwrap_or_else(|| panic!("a script line: {d}"))
                .to_owned()
        })
    })
}

#[test]
fn a_kensei_wields_blades_and_the_newhaven_club_only() {
    let mut w = world();
    let id = kensei(&mut w, "Devin", 1, &[]);
    assert_eq!(wield(&mut w, id, SHORTSWORD), None);
    assert_eq!(wield(&mut w, id, ItemNo(1337)), None, "a dagger is a blade");
    assert_eq!(wield(&mut w, id, CLUB), None, "the Newhaven club");
    assert_eq!(
        wield(&mut w, id, BATTLE_AXE),
        Some(Some("Kensei fight with a single blade.".into()))
    );
    for name in ["tanto", "kodachi", "chokuto", "tachi"] {
        let n = item_no(&w, name);
        assert_eq!(wield(&mut w, id, n), None, "{name}");
    }
    // anyone else may wield the axe
    let other =
        crate::combat_flow::kang(&mut w, "Ayla", silvermere_types::enums::MessageLevel::High);
    assert_eq!(wield(&mut w, other, BATTLE_AXE), None);
    lua::stop();
}

#[test]
fn every_tagged_stock_blade_may_be_wielded() {
    let mut w = world();
    let id = kensei(&mut w, "Devin", 1, &[]);
    for n in BLADES {
        assert_eq!(wield(&mut w, id, ItemNo(n)), None, "{n}");
    }
    lua::stop();
}

#[test]
fn the_new_swords_are_as_the_table() {
    let w = world();
    for (name, (min, max), speed, str, acc, wt, cost, (bsav, bsmin, bsmax)) in [
        ("tanto", (2, 8), 1000, 30, 4, 40, 10, (0, 0, 0)),
        ("kodachi", (3, 11), 1000, 30, 0, 65, 18, (-5, -2, -4)),
        ("chokuto", (5, 13), 1350, 45, 0, 90, 84, (-10, -4, -8)),
        ("tachi", (5, 15), 1450, 50, 0, 100, 195, (-15, -4, -10)),
    ] {
        let it = &w.items[&item_no(&w, name)];
        assert_eq!((it.mindmg, it.maxdmg), (min, max), "{name}");
        assert_eq!(it.speed, speed, "{name}");
        assert_eq!(it.strreq, str, "{name}");
        assert_eq!(it.accuracy, acc, "{name}");
        assert_eq!(it.weight, wt, "{name}");
        assert_eq!((it.cost, it.currency), (cost, Currency::Gold), "{name}");
        assert!(it.classes.iter().all(|c| c.0 == 0), "{name}: no class list");
        let ab = |a: Ability| it.abilities.iter().find(|x| x.0 == a).map(|x| x.1);
        assert_eq!(ab(Ability::BackstabAv), Some(bsav), "{name}");
        assert_eq!(ab(Ability::BackstabMin), Some(bsmin), "{name}");
        assert_eq!(ab(Ability::BackstabMax), Some(bsmax), "{name}");
        assert!(!it.desc[0].is_empty(), "{name}");
    }
    lua::stop();
}

#[test]
fn kuroganes_forge_is_west_of_helfgrims() {
    let w = world();
    let shop = w
        .shops
        .values()
        .find(|s| s.name == "Kurogane's Forge")
        .expect("the shop");
    assert_eq!(shop.markup, 100);
    let stock: Vec<ItemNo> = shop
        .stock
        .iter()
        .map(|s| s.item)
        .filter(|i| i.0 != 0)
        .collect();
    let swords: Vec<ItemNo> = ["tanto", "kodachi", "chokuto", "tachi"]
        .iter()
        .map(|n| item_no(&w, n))
        .collect();
    assert_eq!(stock, swords);
    let (key, room) = w
        .rooms
        .iter()
        .find(|(_, r)| r.name == "Helfgrim's Blades, Back Room")
        .expect("the back room");
    assert_eq!(key.map.0, 1);
    assert_eq!(room.room_type, RoomType::Shop);
    assert_eq!(room.shopnum, shop.number);
    // east back to Helfgrim's; Helfgrim's west to it, its east exit kept
    assert_eq!(room.exits[2].target, HELFGRIM.room);
    let helfgrim = &w.rooms[&HELFGRIM];
    assert_eq!(helfgrim.exits[3].target, key.room);
    assert_eq!(helfgrim.exits[2].target.0, 221);
    lua::stop();
}

#[test]
fn a_kensei_learns_only_jutsu_and_a_mystic_never_does() {
    let mut w = world();
    let k = kensei(&mut w, "Devin", 2, &[]);
    let mystic =
        crate::combat_flow::kang(&mut w, "Ayla", silvermere_types::enums::MessageLevel::High);
    crate::casting::plr(&mut w, mystic).class = MYSTIC;
    let quick = spell_no(&w, "quic");
    assert!(lua::learns_power(&mut w, k, quick));
    assert!(!lua::learns_power(&mut w, k, SWAN));
    assert!(lua::learns_power(&mut w, mystic, SWAN));
    assert!(!lua::learns_power(&mut w, mystic, quick));
    lua::stop();
}

#[test]
fn the_jutsu_are_kai_powers_at_their_levels() {
    let w = world();
    for (short, name, level, kai) in [
        ("quic", "quick draw jutsu", 2, 1),
        ("ling", "lingering mind jutsu", 3, 2),
        ("shou", "spirit shout jutsu", 5, 2),
        ("retu", "returning blade jutsu", 7, 6),
        ("flow", "flowing water jutsu", 9, 3),
        ("swal", "swallow's return jutsu", 12, 4),
        ("eigh", "eight directions jutsu", 15, 6),
        ("mong", "striking mongoose jutsu", 16, 6),
        ("stea", "steady breath jutsu", 18, 5),
        ("fore", "foreseeing eye jutsu", 21, 6),
        ("sund", "sundering cut jutsu", 24, 6),
        ("fini", "finishing stroke jutsu", 27, 8),
        ("nomi", "no-mind jutsu", 30, 12),
        ("dmng", "dancing mongoose jutsu", 32, 12),
        ("peer", "peerless blade jutsu", 35, 15),
    ] {
        let s = &w.spells[&spell_no(&w, short)];
        assert_eq!(s.name, name);
        assert_eq!((s.level, s.mana), (level, kai), "{short}");
        assert_eq!(s.magery, Magery::Kai, "{short}");
        assert_eq!(s.energy, 0, "{short}");
    }
    let lasting = |short: &str| w.spells[&spell_no(&w, short)].duration;
    assert_eq!(
        ["ling", "retu", "flow", "stea", "fore", "nomi", "peer"].map(lasting),
        [60, 30, 40, 10, 3, 28, 60]
    );
    let _ = SpellNo(0);
    lua::stop();
}

#[test]
fn jutsu_lists_the_book_and_jut_is_short_for_it() {
    let mut w = world();
    let id = kensei(&mut w, "Devin", 3, &["quic", "ling"]);
    let list = said(&mut w, id, "jutsu");
    assert_eq!(list[0], "You have the following jutsu:", "{list:?}");
    assert!(
        list.iter().any(|l| l.contains("quick draw jutsu")),
        "{list:?}"
    );
    assert!(
        list.iter().any(|l| l.contains("lingering mind jutsu")),
        "{list:?}"
    );
    assert_eq!(said(&mut w, id, "jut"), list);
    // POWERS still works
    let powers = said(&mut w, id, "powers");
    assert_eq!(powers[0], "You have the following powers:", "{powers:?}");
    lua::stop();
}
