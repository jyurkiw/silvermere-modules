//! The War Mage's debug feeds (phase 3 of silvermere-lua design/debug-plan.md): with the
//! debugger installed and a War Mage subscribed, Spellstrike, gear and round lines show.

use crate::casting::{KOBOLD, druid, energy_round, lines, plr, run, spawn, world};

use std::sync::Arc;

use silvermere_engine::World;
use silvermere_engine::combat::autocombat::do_autocombat_for_user;
use silvermere_engine::commands::input::execute_input;
use silvermere_engine::lua::{self, ScriptSetup};
use silvermere_script::IdLock;
use silvermere_types::enums::{ItemType, WornLocation};
use silvermere_types::ids::{ClassNo, ItemNo};

const WAR_MAGE: &str = include_str!("../war_mage.lua");
const DEBUGGER: &str = include_str!("../../../tools/debugger/debugger.lua");
const COMMANDS: &str = include_str!("../../../tools/debugger/commands.lua");

fn setup() -> World {
    let mut w = world();
    let mut cls = w
        .classes
        .values()
        .find(|c| c.name == "Druid")
        .unwrap()
        .clone();
    cls.number = ClassNo(16);
    cls.name = "War Mage".into();
    w.classes.insert(cls.number, cls);
    let dagger = w.items.get_mut(&ItemNo(1)).unwrap();
    dagger.item_type = ItemType::Weapon;
    dagger.mindmg = 1;
    dagger.maxdmg = 5;
    dagger.speed = 1200;
    let shield = w.items.get_mut(&ItemNo(2)).unwrap();
    shield.item_type = ItemType::Armour;
    shield.worn = WornLocation::OffHand;
    w.script_setup = Some(Arc::new(ScriptSetup {
        sources: vec![
            crate::support::help_format(),
            ("packs/debugger/debugger.lua".into(), DEBUGGER.into()),
            ("packs/debugger/commands.lua".into(), COMMANDS.into()),
            ("packs/war-mage/war_mage.lua".into(), WAR_MAGE.into()),
        ],
        memory: 16 * 1024 * 1024,
        budgets: Default::default(),
        lock: IdLock::parse("class war-mage:war_mage = 16\n").unwrap(),
    }));
    lua::start(&mut w).expect("the scripts start");
    w
}

#[test]
fn a_subscribed_war_mage_sees_spellstrike_gear_and_round_lines() {
    let mut w = setup();
    let id = druid(&mut w, "Gorin", 10);
    let c = plr(&mut w, id);
    c.class = ClassNo(16);
    c.weapon = ItemNo(1);
    c.spellcast = 200;
    w.session_mut(id).unwrap().flags.sysop = true;
    lines(&mut w, id);
    execute_input(&mut w, id, "#debug list", false);
    let list = lines(&mut w, id);
    assert!(
        list.iter()
            .any(|l| l.starts_with("war-mage.spellstrike - ")),
        "{list:?}"
    );
    execute_input(&mut w, id, "#debug on war-mage trace", false);
    lines(&mut w, id);

    assert_eq!(lua::refuse_use(&mut w, id, ItemNo(2), "wear"), Some(None));
    let gear = lines(&mut w, id);
    assert!(
        gear.iter()
            .any(|l| l.starts_with("[dbg] war-mage.gear info: Gorin refused ")),
        "{gear:?}"
    );

    spawn(&mut w, KOBOLD, 1);
    run(&mut w, id, "vine kobold");
    energy_round(&mut w, id);
    do_autocombat_for_user(&mut w, id);
    let round = lines(&mut w, id);
    let has = |p: &str| round.iter().any(|l| l.starts_with(p));
    assert!(
        has("[dbg] war-mage.spellstrike info: Gorin channels vine strike at "),
        "{round:?}"
    );
    assert!(
        has("[dbg] war-mage.spellstrike trace: chance "),
        "{round:?}"
    );

    // out of mana: the refusal says why
    plr(&mut w, id).mana = 0;
    energy_round(&mut w, id);
    do_autocombat_for_user(&mut w, id);
    let short = lines(&mut w, id);
    assert!(
        short
            .iter()
            .any(|l| l.starts_with("[dbg] war-mage.spellstrike info: Gorin: mana 0 < ")),
        "{short:?}"
    );
    lua::stop();
}
