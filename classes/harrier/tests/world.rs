//! The fixture world the Harrier's tests share: the combat fixture with a yard east of the
//! arena, stand-ins for the stock slings, bows, shields and Newhaven's weapon shop, thrown
//! weapons, and the pack running.

use std::sync::Arc;

use silvermere_engine::lua::{self, ScriptSetup};
use silvermere_engine::world::blank;
use silvermere_engine::{RoomState, SessionId, World};
use silvermere_script::IdLock;
use silvermere_types::enums::{
    Alignment, ItemType, MessageLevel, MonsterType, ShopType, WeaponType, WornLocation,
};
use silvermere_types::ids::{ActiveMonsterId, ClassNo, ItemNo, MonsterNo, RoomId, RoomKey, ShopNo};
use silvermere_types::records::{Shop, ShopSlot};

use crate::combat_flow::{ARENA, KOBOLD, QUARTERSTAFF, kang, lines, spawn, world as combat_world};
use crate::ranged_weapons_definitions::{self as ranged_weapons, RANGED};

pub const PACK: &str = include_str!("../pack.toml");
pub const HARRIER: &str = include_str!("../harrier.lua");
pub const GOOD: &str = include_str!("../good_monsters.lua");
pub const SNIPE: &str = include_str!("../snipe.lua");

pub const CLASS: ClassNo = ClassNo(20);
pub const NEWHAVEN: ShopNo = ShopNo(45);
pub const YARD: u32 = 2151;

pub const LONGBOW: ItemNo = ItemNo(591);
pub const SLING: ItemNo = ItemNo(625);
pub const BUCKLER: ItemNo = ItemNo(57);
/// Another shield, and thrown weapons for one hand and two.
pub const SHIELD: ItemNo = ItemNo(9100);
pub const THROWING_AXE: ItemNo = ItemNo(9101);
pub const JAVELIN: ItemNo = ItemNo(9102);
/// A one-handed blade with no tag, as the shuriken is.
pub const SHURIKEN: ItemNo = ItemNo(1079);

/// A Lawful Good kind on the pack's list.
pub const SAINT: MonsterNo = MonsterNo(13);

const THROWN: &str = "
for _, n in ipairs({ 9101, 9102 }) do
  sm.define.item{ change = n, tags = { 'thrown' } }
end
";

fn bare() -> World {
    let mut w = combat_world();
    let staff = w.items[&QUARTERSTAFF].clone();
    let mut item = |n: ItemNo, name: &str, kind: WeaponType| {
        let mut it = staff.clone();
        it.number = n;
        it.name = name.into();
        it.wpntype = kind;
        w.items.insert(n, it);
    };
    for n in RANGED {
        item(ItemNo(n), &format!("bow {n}"), WeaponType::TwoHandSharp);
    }
    item(SLING, "sling", WeaponType::OneHandBlunt);
    item(THROWING_AXE, "throwing axe", WeaponType::OneHandSharp);
    item(JAVELIN, "long javelin", WeaponType::TwoHandSharp);
    item(SHURIKEN, "shuriken", WeaponType::OneHandSharp);
    for (n, name) in [(BUCKLER, "buckler shield"), (SHIELD, "round shield")] {
        let mut it = blank::clear_item(n);
        it.name = name.into();
        it.item_type = ItemType::Armour;
        it.worn = WornLocation::OffHand;
        w.items.insert(n, it);
    }
    w.shops.insert(
        NEWHAVEN,
        Shop {
            number: NEWHAVEN,
            name: "Weapon Shop".into(),
            desc: Default::default(),
            shop_type: ShopType::Weapons,
            minlevel: 0,
            maxlevel: 0,
            markup: 0,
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
        },
    );
    let mut saint = w.monsters[&KOBOLD].clone();
    saint.number = SAINT;
    saint.name = "Brother Anselm".into();
    saint.alignment = Alignment::LawfulGood;
    w.monsters.insert(SAINT, saint);
    // the yard, east of the arena and west back; both are lair monsters' rooms
    let (arena, yard) = (RoomKey::new(1, ARENA), RoomKey::new(1, YARD));
    let mut r = blank::clear_room(yard);
    r.name = "Yard".into();
    r.exits[3].target = RoomId(ARENA);
    r.maxmonsters = 10;
    r.mongroup = MonsterType::Lair.code() as i16;
    w.room_state.insert(yard, RoomState::of(&r));
    w.rooms.insert(yard, r);
    let a = w.rooms.get_mut(&arena).unwrap();
    a.exits[2].target = RoomId(YARD);
    a.maxmonsters = 10;
    a.mongroup = MonsterType::Lair.code() as i16;
    w
}

/// The world with the pack running from the manifest `pack`, or why it wouldn't start.
pub fn try_world(pack: &str) -> Result<World, String> {
    let mut w = bare();
    w.script_setup = Some(Arc::new(ScriptSetup {
        sources: [
            ("packs/harrier/pack.toml", pack),
            ("packs/harrier/good_monsters.lua", GOOD),
            ("packs/harrier/harrier.lua", HARRIER),
            ("packs/harrier/snipe.lua", SNIPE),
            (
                crate::support::HELP_FORMAT_PATH,
                crate::support::HELP_FORMAT,
            ),
            (ranged_weapons::PATH, ranged_weapons::SCRIPT),
            ("zz_thrown.lua", THROWN),
        ]
        .iter()
        .map(|(p, t)| (p.to_string(), t.to_string()))
        .collect(),
        memory: 16 * 1024 * 1024,
        budgets: Default::default(),
        lock: IdLock::default(),
    }));
    lua::define_into_world(&mut w).map_err(|e| format!("{e:?}"))?;
    lua::start(&mut w).map_err(|e| format!("{e:?}"))?;
    Ok(w)
}

pub fn world() -> World {
    try_world(PACK).expect("the Harrier starts")
}

/// A level 1 Harrier in the arena with `weapon` in hand.
pub fn harrier(w: &mut World, name: &str, weapon: ItemNo) -> SessionId {
    let id = kang(w, name, MessageLevel::High);
    plr(w, id).class = CLASS;
    hold(w, id, weapon);
    lines(w, id);
    id
}

pub fn plr(w: &mut World, id: SessionId) -> &mut silvermere_types::records::Character {
    w.session_mut(id).unwrap().character.as_mut().unwrap()
}

pub fn hold(w: &mut World, id: SessionId, weapon: ItemNo) {
    let c = plr(w, id);
    c.items[0] = weapon;
    c.weapon = weapon;
}

/// A monster of `known` in the yard.
pub fn in_yard(w: &mut World, known: MonsterNo, n: u16) -> ActiveMonsterId {
    spawn(w, known, YARD, n)
}

pub fn room_of(w: &World, m: ActiveMonsterId) -> u32 {
    w.active_monsters.peek(m).unwrap().room.0
}

pub fn following(w: &World, m: ActiveMonsterId) -> String {
    w.active_monsters.peek(m).unwrap().following.clone()
}

/// What the line sends the player, as screen lines.
pub fn said(w: &mut World, id: SessionId, line: &str) -> Vec<String> {
    lines(w, id);
    silvermere_engine::commands::input::execute_input(w, id, line, false);
    lines(w, id)
}
