//! The Thief's blades in a fight, on the combat fixture: what each ignores of a monster's
//! damage resistance.

use std::sync::Arc;

use silvermere_engine::combat::{Mode, attack_user_monster};
use silvermere_engine::lua::{self, ScriptSetup};
use silvermere_rules::combat::Move;
use silvermere_script::IdLock;
use silvermere_types::enums::{MessageLevel, ShopType};
use silvermere_types::ids::{ClassNo, ItemNo, ShopNo, TextBlockNo};
use silvermere_types::records::{Shop, ShopSlot, TextBlock};

use crate::combat_flow::{ARENA, RAT, WITCHUNTER, kang, spawn, world};

const SCRIPT: &str = include_str!("../thief_blades.lua");

/// The resistance left in the last blow, in tenths of a point.
const PROBE: &str = "sm.on('fighter', function(_, _, _, d) left = d.dr end)";

#[test]
fn a_blow_ignores_the_blades_share_of_the_resistance_and_no_more() {
    let mut w = world();
    // the stock records the pack starts from
    for n in [68, 69, 70] {
        let mut item = w.items[&ItemNo(100)].clone();
        item.number = ItemNo(n);
        w.items.insert(item.number, item);
    }
    let mut thief = w.classes[&WITCHUNTER].clone();
    thief.number = ClassNo(8);
    w.classes.insert(thief.number, thief);
    let store = Shop {
        number: ShopNo(3),
        name: "General Store".into(),
        desc: Default::default(),
        shop_type: ShopType::Weapons,
        minlevel: 0,
        maxlevel: 0,
        markup: 100,
        ownable: 0,
        expandable: 0,
        trainclass: ClassNo(0),
        stock: [ShopSlot {
            item: ItemNo(0),
            maxqty: 0,
            qty: 0,
            regentime: 0,
            regennum: 0,
            regenpct: 0,
        }; silvermere_types::NSHOPITEMS],
    };
    w.shops.insert(store.number, store);
    for n in [868, 2921] {
        let number = TextBlockNo(n);
        let block = TextBlock {
            number,
            part: 0,
            link: TextBlockNo(0),
            text: String::new(),
        };
        w.text_blocks.insert((0, number), block);
    }
    let mut lock =
        String::from("text blades = 9100\ntext box_gear = 9101\ntext chest_gear = 9102\n");
    let mut blades = Vec::new();
    let mut n = 9000;
    for make in ["black", "fine", "fine_silvery", "glowing"] {
        for (kind, pierce) in [("knife", 1), ("dagger", 2), ("stiletto", 4)] {
            lock += &format!("item {make}_{kind} = {n}\n");
            blades.push((ItemNo(n), pierce));
            n += 1;
        }
    }
    w.script_setup = Some(Arc::new(ScriptSetup {
        sources: vec![
            ("items/thief_blades.lua".into(), SCRIPT.into()),
            ("zz_probe.lua".into(), PROBE.into()),
        ],
        memory: 16 * 1024 * 1024,
        budgets: Default::default(),
        lock: IdLock::parse(&lock).unwrap(),
    }));
    lua::start(&mut w).expect("the blades script starts");
    let id = kang(&mut w, "Kasimir", MessageLevel::High);
    let rat = spawn(&mut w, RAT, ARENA, 1);
    let mut left = |weapon: ItemNo, dr: i16| -> i32 {
        let c = w.session_mut(id).unwrap().character.as_mut().unwrap();
        c.weapon = weapon;
        c.energy = c.maxenergy;
        let mon = w.active_monsters.peek_mut(rat).unwrap();
        (mon.hp, mon.maxhp, mon.dr) = (30_000, 30_000, dr);
        attack_user_monster(&mut w, id, rat, Move::Attack, Move::Attack, Mode::Auto);
        lua::host().unwrap().global("left").unwrap()
    };
    for (weapon, pierce) in blades {
        assert_eq!(left(weapon, 10), 100 - 10 * pierce, "{weapon:?}");
        assert_eq!(left(weapon, 0), 0, "{weapon:?}: nothing to ignore");
        assert_eq!(left(weapon, 1), 0, "{weapon:?}: never below none");
    }
    assert_eq!(left(ItemNo(100), 10), 100, "another weapon ignores nothing");
    lua::stop();
}
