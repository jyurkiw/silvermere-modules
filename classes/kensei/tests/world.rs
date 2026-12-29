//! The fixture world the Kensei's tests share: the combat fixture with the stock records the
//! pack builds on (stand-ins for way of the owl and way of the troll, a Mystic and its way
//! of the swan, the stock blades, the Newhaven club and a battle axe, Helfgrim's Blades and
//! its shop), commons and help_format, and the pack running.

use std::sync::Arc;

use silvermere_engine::lua::{self, ScriptSetup};
use silvermere_engine::world::blank;
use silvermere_engine::{SessionId, World};
use silvermere_script::IdLock;
use silvermere_types::enums::{
    Ability, Magery, MessageLevel, ShopType, SpellTarget, SpellType, WeaponType,
};
use silvermere_types::flags::PlayerSettings;
use silvermere_types::ids::{
    ActiveMonsterId, ClassNo, ItemNo, MonsterNo, RoomKey, ShopNo, SpellNo,
};
use silvermere_types::records::{Shop, ShopSlot};

use crate::casting::spell;
use crate::combat_flow::{ARENA, SHORTSWORD, WITCHUNTER, kang, world as combat_world};

pub const PACK: &str = include_str!("../pack.toml");
pub const KENSEI: &str = include_str!("../kensei.lua");
pub const JUTSU: &str = include_str!("../jutsu.lua");
pub const MONGOOSE: &str = include_str!("../mongoose.lua");
pub const SWORDS: &str = include_str!("../swords.lua");

pub const CLASS: ClassNo = ClassNo(18);
pub const MYSTIC: ClassNo = ClassNo(15);
pub const SWAN: SpellNo = SpellNo(36);
pub const OWL: SpellNo = SpellNo(37);
pub const TROLL: SpellNo = SpellNo(350);
pub const CLUB: ItemNo = ItemNo(90);
pub const BATTLE_AXE: ItemNo = ItemNo(71);
pub const HELFGRIM: RoomKey = RoomKey::new(1, 355);
pub const GUILD_STREET: RoomKey = RoomKey::new(1, 221);
pub const SWORD_SHOP: ShopNo = ShopNo(5);

/// The stock blades the pack tags (swords.lua's M.BLADES).
pub const BLADES: [i32; 99] = [
    64, 65, 67, 68, 69, 70, 72, 76, 115, 204, 205, 218, 220, 221, 265, 272, 295, 325, 342, 350,
    351, 352, 356, 359, 361, 364, 369, 372, 453, 458, 493, 497, 512, 514, 523, 609, 612, 633, 635,
    636, 646, 686, 711, 749, 822, 823, 917, 926, 932, 953, 954, 955, 969, 1004, 1005, 1023, 1082,
    1084, 1165, 1168, 1249, 1257, 1295, 1327, 1334, 1337, 1338, 1350, 1355, 1435, 1449, 1453, 1454,
    1487, 1495, 1498, 1505, 1506, 1508, 1511, 1530, 1590, 1592, 1594, 1596, 1616, 1622, 1624, 1626,
    1647, 1651, 1653, 1654, 1693, 1739, 1740, 1803, 1854, 1904,
];

/// The pack's files and the libraries it needs, as a server loads them; `extra` after them.
pub fn sources(extra: &[(&str, &str)]) -> Vec<(String, String)> {
    let mut src = crate::commons::sources();
    src.push(crate::support::help_format());
    src.push(("packs/kensei/pack.toml".into(), PACK.into()));
    src.extend(crate::support::records("classes/kensei"));
    for (path, text) in [
        ("packs/kensei/jutsu.lua", JUTSU),
        ("packs/kensei/kensei.lua", KENSEI),
        ("packs/kensei/mongoose.lua", MONGOOSE),
        ("packs/kensei/swords.lua", SWORDS),
    ] {
        src.push((path.to_string(), text.to_string()));
    }
    for (path, text) in extra {
        src.push((path.to_string(), text.to_string()));
    }
    src
}

fn shop(n: ShopNo, name: &str) -> Shop {
    Shop {
        number: n,
        name: name.into(),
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
    }
}

/// The combat fixture with the stand-ins, not yet scripted.
pub fn bare() -> World {
    let mut w = combat_world();
    let mut mystic = w.classes[&WITCHUNTER].clone();
    mystic.number = MYSTIC;
    mystic.name = "Mystic".into();
    mystic.magery = Magery::Kai;
    mystic.magelvl = 1;
    w.classes.insert(MYSTIC, mystic);
    for s in [
        spell(
            SWAN.0,
            "way of the swan",
            "swan",
            SpellType::General,
            SpellTarget::OnSelf,
            Magery::Kai,
            2,
            0,
            1,
            (3, 3),
            (0, 0, 0, 0),
            100,
            0,
            0,
            &[(Ability::Heal, 0)],
        ),
        spell(
            OWL.0,
            "way of the owl",
            "owl",
            SpellType::General,
            SpellTarget::OnSelf,
            Magery::Kai,
            3,
            0,
            2,
            (10, 10),
            (0, 0, 0, 0),
            0,
            60,
            0,
            &[(Ability::MagicResist, 0)],
        ),
        spell(
            TROLL.0,
            "way of the troll",
            "trol",
            SpellType::General,
            SpellTarget::OnSelf,
            Magery::Kai,
            16,
            0,
            5,
            (3, 3),
            (0, 0, 0, 0),
            100,
            10,
            0,
            &[(Ability::Heal, 0)],
        ),
    ] {
        w.spells.insert(s.number, s);
    }
    // the stock blades, as copies of the shortsword
    let sword = w.items[&SHORTSWORD].clone();
    for n in BLADES {
        if w.items.contains_key(&ItemNo(n)) {
            continue;
        }
        let mut it = sword.clone();
        it.number = ItemNo(n);
        it.name = format!("blade {n}");
        w.items.insert(it.number, it);
    }
    for (n, name, kind) in [
        (CLUB, "club", WeaponType::OneHandBlunt),
        (BATTLE_AXE, "battle axe", WeaponType::OneHandSharp),
    ] {
        let mut it = sword.clone();
        it.number = n;
        it.name = name.into();
        it.wpntype = kind;
        w.items.insert(n, it);
    }
    let mut cleaver = sword.clone();
    cleaver.number = ItemNo(98);
    cleaver.name = "greatsword".into();
    cleaver.wpntype = WeaponType::TwoHandSharp;
    w.items.insert(cleaver.number, cleaver);
    w.shops.insert(SWORD_SHOP, shop(SWORD_SHOP, "Sword Shop"));
    for (key, name) in [
        (HELFGRIM, "Helfgrim's Blades"),
        (GUILD_STREET, "Guild Street"),
    ] {
        let mut r = blank::clear_room(key);
        r.name = name.into();
        w.room_state
            .insert(key, silvermere_engine::world::RoomState::of(&r));
        w.rooms.insert(key, r);
    }
    let east = &mut w.rooms.get_mut(&HELFGRIM).unwrap().exits[2];
    east.target = GUILD_STREET.room;
    let back = &mut w.rooms.get_mut(&GUILD_STREET).unwrap().exits[3];
    back.target = HELFGRIM.room;
    w
}

/// The fixture with the pack, and `extra` scripts after it, running.
pub fn world_with(extra: &[(&str, &str)]) -> World {
    let mut w = bare();
    w.script_setup = Some(Arc::new(ScriptSetup {
        sources: sources(extra),
        memory: 16 * 1024 * 1024,
        budgets: Default::default(),
        lock: IdLock::parse("class kensei:kensei = 18\n").unwrap(),
    }));
    lua::define_into_world(&mut w).expect("the Kensei is defined");
    lua::start(&mut w).expect("the Kensei starts");
    w
}

pub fn world() -> World {
    world_with(&[])
}

/// A spell the pack defined, by its short name.
pub fn spell_no(w: &World, short: &str) -> SpellNo {
    *w.spells
        .keys()
        .find(|n| w.spells[n].shortnm == short)
        .unwrap_or_else(|| panic!("no spell {short}"))
}

/// An item the pack defined, by its name.
pub fn item_no(w: &World, name: &str) -> ItemNo {
    *w.items
        .keys()
        .find(|n| w.items[n].name == name)
        .unwrap_or_else(|| panic!("no item {name}"))
}

/// A Kensei of `level` in the arena with the shortsword in hand, a full Kai pool of 40 and
/// the jutsu `known` in its book.
pub fn kensei(w: &mut World, name: &str, level: u16, known: &[&str]) -> SessionId {
    let id = kang(w, name, MessageLevel::High);
    let book: Vec<SpellNo> = known.iter().map(|s| spell_no(w, s)).collect();
    let c = w.session_mut(id).unwrap().character.as_mut().unwrap();
    c.class = CLASS;
    c.level = level;
    c.readied = -1;
    c.settings.insert(PlayerSettings::CANCAST);
    (c.mana, c.maxmana) = (40, 40);
    c.items[0] = SHORTSWORD;
    c.weapon = SHORTSWORD;
    c.nspellslots = 100;
    c.spellbook = vec![SpellNo(0); 100];
    for (slot, s) in c.spellbook.iter_mut().zip(book) {
        *slot = s;
    }
    // the class's abilities (Critical, Dodge) in the player's numbers
    silvermere_engine::items::equip::recalc(w, id);
    id
}

pub fn mana(w: &World, id: SessionId) -> i16 {
    w.session(id).unwrap().player().unwrap().mana
}

/// A monster of `known` in the arena, with `hp` hit points of `maxhp`.
pub fn foe(w: &mut World, known: MonsterNo, n: u16, hp: i16, maxhp: i16) -> ActiveMonsterId {
    let m = crate::combat_flow::spawn(w, known, ARENA, n);
    let mon = w.active_monsters.peek_mut(m).unwrap();
    (mon.hp, mon.maxhp) = (hp, maxhp);
    m
}

pub fn hp_of(w: &World, m: ActiveMonsterId) -> Option<i16> {
    w.active_monsters.peek(m).map(|m| m.hp)
}

/// Rounds pass: the combat-round tick, without the fight.
pub fn rounds(w: &mut World, n: usize) {
    for _ in 0..n {
        lua::on_round(w);
    }
}

/// What the line sends the player, as screen lines.
pub fn said(w: &mut World, id: SessionId, line: &str) -> Vec<String> {
    crate::combat_flow::lines(w, id);
    silvermere_engine::commands::input::execute_input(w, id, line, false);
    crate::combat_flow::lines(w, id)
}
