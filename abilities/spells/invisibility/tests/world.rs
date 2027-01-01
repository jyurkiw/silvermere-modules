//! The fixture world Invisibility's tests share: the combat fixture with a Mage and a Priest
//! class, stand-ins for blur and its scroll and the two spell shops, and the pack running.

use crate::casting::{self, lines, msg, plr};
use crate::combat_flow::{WITCHUNTER, kang, world as combat_world};

use std::sync::Arc;

use silvermere_engine::lua::{self, ScriptSetup};
use silvermere_engine::world::blank;
use silvermere_engine::{SessionId, World};
use silvermere_script::IdLock;
use silvermere_types::enums::{
    Ability, ItemType, Magery, MessageLevel, ShopType, SpellTarget, SpellType,
};
use silvermere_types::ids::{ClassNo, ItemNo, ShopNo, SpellNo};
use silvermere_types::records::{Shop, ShopSlot};

pub const PACK: &str = include_str!("../pack.toml");
pub const SCRIPT: &str = include_str!("../invisibility.lua");

pub const PRIEST: ClassNo = ClassNo(5);
pub const MAGE: ClassNo = ClassNo(12);
/// A Mage-school class of magic level 2, as the Warlock is.
pub const WARLOCK: ClassNo = ClassNo(11);
pub const BLUR: SpellNo = SpellNo(129);
pub const BLUR_SCROLL: ItemNo = ItemNo(373);
pub const JORAH_MAGE: ShopNo = ShopNo(174);
pub const JORAH_PRIEST: ShopNo = ShopNo(173);

/// A stand-in shop with its first `used` slots taken, as many as the game's own stock takes.
fn shop(n: ShopNo, name: &str, used: usize) -> Shop {
    let mut s = Shop {
        number: n,
        name: name.into(),
        desc: Default::default(),
        shop_type: ShopType::General,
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
    for slot in &mut s.stock[..used] {
        slot.item = BLUR_SCROLL;
    }
    s
}

/// The combat fixture with the stand-ins and the pack, over the manifest `pack`, set up but
/// not yet run.
pub fn unstarted(pack: &str) -> World {
    let mut w = combat_world();
    for (n, name, magery, magelvl) in [
        (MAGE, "Mage", Magery::Mage, 3),
        (PRIEST, "Priest", Magery::Priest, 3),
        (WARLOCK, "Warlock", Magery::Mage, 2),
    ] {
        let mut cls = w.classes[&WITCHUNTER].clone();
        cls.number = n;
        cls.name = name.into();
        cls.magery = magery;
        cls.magelvl = magelvl;
        w.classes.insert(n, cls);
    }
    w.spells.insert(
        BLUR,
        casting::spell(
            BLUR.0,
            "blur",
            "blur",
            SpellType::General,
            SpellTarget::from_code(2),
            Magery::Mage,
            1,
            0,
            4,
            (5, 5),
            (0, 0, 0, 0),
            10,
            70,
            7,
            &[(Ability::Dodge, 0), (Ability::DescMsg, 68)],
        ),
    );
    for m in casting::messages() {
        w.messages.entry(m.number).or_insert(m);
    }
    for m in [
        msg(
            7,
            "You cast %s on %s!",
            "%s casts %s upon you!",
            "%s casts %s on %s!",
        ),
        msg(68, "The effects of blur wear off.", "", "You are blurred!"),
    ] {
        w.messages.insert(m.number, m);
    }
    let mut scroll = blank::clear_item(BLUR_SCROLL);
    scroll.name = "scroll of blur".into();
    scroll.item_type = ItemType::Scroll;
    scroll.abilities[0] = (Ability::LinkSpell, BLUR.0);
    scroll.abilities[1] = (Ability::Magical, 1);
    w.items.insert(scroll.number, scroll);
    // as full as the game's own: 9 and 32 have no slot left, which a pack must not find out on
    // a real server
    for (n, name, used) in [
        (ShopNo(9), "Mage Spell Shop", 20),
        (ShopNo(32), "Holy Spell Shop", 20),
        (JORAH_PRIEST, "Jorah's Priest Spells", 14),
        (JORAH_MAGE, "Jorah's Mage Spells", 15),
    ] {
        w.shops.insert(n, shop(n, name, used));
    }
    let mut sources = vec![("packs/invisibility/pack.toml".to_string(), pack.to_string())];
    sources.extend(crate::support::records("abilities/spells/invisibility"));
    sources.push((
        "packs/invisibility/invisibility.lua".to_string(),
        SCRIPT.to_string(),
    ));
    w.script_setup = Some(Arc::new(ScriptSetup {
        sources,
        memory: 16 * 1024 * 1024,
        budgets: Default::default(),
        lock: IdLock::default(),
    }));
    w
}

/// The combat fixture with the stand-ins and the pack running over the manifest `pack`.
pub fn world_with(pack: &str) -> World {
    let mut w = unstarted(pack);
    lua::define_into_world(&mut w).expect("the definitions apply");
    lua::start(&mut w).expect("the pack starts");
    w
}

/// The spell a script defined, by its short name.
pub fn spell(w: &World, short: &str) -> SpellNo {
    *w.spells
        .keys()
        .find(|n| w.spells[n].shortnm == short)
        .unwrap_or_else(|| panic!("no spell {short}"))
}

/// The item a script defined, by its name.
pub fn item(w: &World, name: &str) -> ItemNo {
    *w.items
        .keys()
        .find(|n| w.items[n].name == name)
        .unwrap_or_else(|| panic!("no item {name}"))
}

/// `name`, a level 14 of `class` who knows the pack's spells, with a sure cast and mana to
/// spare.
pub fn caster(w: &mut World, name: &str, class: ClassNo) -> SessionId {
    let p = kang(w, name, MessageLevel::High);
    let defined: Vec<SpellNo> = w.spells.keys().copied().filter(|n| n.0 >= 2000).collect();
    let c = plr(w, p);
    c.class = class;
    c.level = 14;
    (c.mana, c.maxmana) = (100, 100);
    c.spellcast = 200;
    c.spellbook = vec![SpellNo(0); 100];
    c.nspellslots = 100;
    for (i, n) in defined.into_iter().enumerate() {
        c.spellbook[i] = n;
    }
    lines(w, p);
    p
}

/// Puts lasting spell `n` on the player, as a cast would, for `rounds`.
pub fn enchant(w: &mut World, p: SessionId, n: SpellNo, rounds: i16) {
    let c = plr(w, p);
    let i = c.spells.iter().position(|s| s.0 == 0).unwrap();
    c.spells[i] = n;
    c.spellrnds[i] = rounds;
}
