//! The fixture world the warlock weapon enchants' tests share: the combat fixture with a
//! Warlock class and stand-ins for the stock records the pack copies or works with (blur
//! and its scroll, frost jet, the three spell shops), and the pack running.

use crate::casting::{self, lines, msg, plr};
use crate::combat_flow::{ARENA, RAT, WITCHUNTER, kang, spawn, world as combat_world};

use std::sync::Arc;

use silvermere_engine::lua::{self, ScriptSetup};
use silvermere_engine::world::blank;
use silvermere_engine::{SessionId, World};
use silvermere_script::IdLock;
use silvermere_types::enums::{
    Ability, Element, ItemType, Magery, MessageLevel, ShopType, SpellTarget, SpellType,
};
use silvermere_types::ids::{ActiveMonsterId, ClassNo, ItemNo, RoomKey, ShopNo, SpellNo};
use silvermere_types::records::{Shop, ShopSlot};

pub const PACK: &str = include_str!("../pack.toml");
pub const ENCHANTS: &str = include_str!("../enchants.lua");
pub const FLAMETONGUE: &str = include_str!("../flametongue.lua");
pub const SHOCK_STRIKE: &str = include_str!("../shock_strike.lua");
pub const SHINING_STRIKE: &str = include_str!("../shining_strike.lua");
pub const ATHAME: &str = include_str!("../athame.lua");
pub const ACCRETION_BLADE: &str = include_str!("../accretion_blade.lua");
pub const WYRMTONGUE: &str = include_str!("../wyrmtongue.lua");
pub const GRIZZLED: &str = include_str!("../grizzled_warlock.lua");
/// The Arena Entrance, where the grizzled warlock keeps his shop.
pub const ARENA_ENTRANCE: RoomKey = RoomKey::new(1, 203);

pub const WARLOCK: ClassNo = ClassNo(11);
pub const BLUR: SpellNo = SpellNo(129);
pub const FROST_JET: SpellNo = SpellNo(5);
pub const LIGHTNING_BOLT: SpellNo = SpellNo(8);
pub const SUNBOLT: SpellNo = SpellNo(56);
pub const CONFUSION: SpellNo = SpellNo(63);
pub const ELDRITCH_BOLT: SpellNo = SpellNo(136);
pub const METEOR_SWARM: SpellNo = SpellNo(285);
pub const DRAGONFIRE: SpellNo = SpellNo(288);
pub const BLUR_SCROLL: ItemNo = ItemNo(373);
pub const AIKEN: ShopNo = ShopNo(9);
pub const NEWHAVEN: ShopNo = ShopNo(48);
pub const BLUE_TOWER: ShopNo = ShopNo(174);
pub const AGED_TITAN: ShopNo = ShopNo(75);

fn shop(n: ShopNo, name: &str) -> Shop {
    Shop {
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
    }
}

/// The combat fixture with the stand-ins, and the pack's `files` (path in the pack, text)
/// running over the manifest `pack`, with `extra` loose scripts (a test's own hooks).
pub fn world_with(pack: &str, files: &[(&str, &str)], extra: &[(&str, &str)]) -> World {
    let mut w = combat_world();
    let mut cls = w.classes[&WITCHUNTER].clone();
    cls.number = WARLOCK;
    cls.name = "Warlock".into();
    cls.magery = Magery::Mage;
    cls.magelvl = 2;
    w.classes.insert(cls.number, cls);
    // blur: the self buff the enchants copy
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
    // frost jet: an instant cold attack
    let mut fjet = casting::spell(
        FROST_JET.0,
        "frost jet",
        "fjet",
        SpellType::Autocombat,
        SpellTarget::MonsterOrSingle,
        Magery::Mage,
        1,
        1000,
        3,
        (8, 14),
        (0, 0, 0, 0),
        5,
        0,
        14,
        &[(Ability::DamageArmour, 0)],
    );
    fjet.element = Element::from_code(0);
    // lightning bolt: the same, 5 mana, no difficulty, lightning
    let mut lbol = fjet.clone();
    lbol.number = LIGHTNING_BOLT;
    lbol.name = "lightning bolt".into();
    lbol.shortnm = "lbol".into();
    (lbol.mana, lbol.diff) = (5, 0);
    lbol.element = Element::from_code(3);
    // sunbolt: the same, 8 mana, fire
    let mut sbol = fjet.clone();
    sbol.number = SUNBOLT;
    sbol.name = "sunbolt".into();
    sbol.shortnm = "sbol".into();
    sbol.mana = 8;
    sbol.element = Element::from_code(1);
    w.spells.insert(FROST_JET, fjet);
    w.spells.insert(LIGHTNING_BOLT, lbol);
    // eldritch bolt: the same, 12 mana
    let mut ebol = sbol.clone();
    ebol.number = ELDRITCH_BOLT;
    ebol.name = "eldritch bolt".into();
    ebol.shortnm = "ebol".into();
    ebol.mana = 12;
    ebol.element = Element::from_code(4);
    // meteor swarm: a quarter round's energy, 4 mana, magic
    let mut mete = ebol.clone();
    mete.number = METEOR_SWARM;
    mete.name = "meteor swarm".into();
    mete.shortnm = "mete".into();
    (mete.mana, mete.energy) = (4, 250);
    // dragonfire: 16 mana, fire
    let mut dfir = sbol.clone();
    dfir.number = DRAGONFIRE;
    dfir.name = "dragonfire".into();
    dfir.shortnm = "dfir".into();
    dfir.mana = 16;
    w.spells.insert(SUNBOLT, sbol);
    w.spells.insert(ELDRITCH_BOLT, ebol);
    w.spells.insert(METEOR_SWARM, mete);
    w.spells.insert(DRAGONFIRE, dfir);
    // the stock confusion: a 25% chance to lose an action, for 10 rounds when cast
    w.spells.insert(
        CONFUSION,
        casting::spell(
            CONFUSION.0,
            "confusion",
            "conf",
            SpellType::General,
            SpellTarget::MonsterOrSingle,
            Magery::Mage,
            14,
            0,
            12,
            (25, 25),
            (0, 0, 0, 0),
            -30,
            10,
            0,
            &[(Ability::Confusion, 0)],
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
    for (n, name) in [
        (AIKEN, "Mage Spell Shop"),
        (NEWHAVEN, "Newhaven Spell Shop"),
        (BLUE_TOWER, "Jorah's Mage Spells"),
        (AGED_TITAN, "Very Powerful Spells"),
    ] {
        w.shops.insert(n, shop(n, name));
    }
    let mut entrance = blank::clear_room(ARENA_ENTRANCE);
    entrance.name = "Arena Entrance".into();
    entrance.flags = silvermere_types::flags::RoomFlags::PATROL;
    w.rooms.insert(ARENA_ENTRANCE, entrance);
    let mut sources = vec![(
        "packs/warlock_weapon_enchants/pack.toml".to_string(),
        pack.to_string(),
    )];
    sources.extend(crate::support::records(
        "abilities/spells/warlock_weapon_enchants",
    ));
    sources.push((
        "packs/warlock_weapon_enchants/enchants.lua".to_string(),
        ENCHANTS.to_string(),
    ));
    for (path, text) in files {
        sources.push((
            format!("packs/warlock_weapon_enchants/{path}"),
            text.to_string(),
        ));
    }
    for (path, text) in extra {
        sources.push((path.to_string(), text.to_string()));
    }
    w.script_setup = Some(Arc::new(ScriptSetup {
        sources,
        memory: 16 * 1024 * 1024,
        budgets: Default::default(),
        lock: IdLock::default(),
    }));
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

/// Vesper, a Warlock of `level` who knows frost jet, lightning bolt, sunbolt, eldritch bolt,
/// meteor swarm, dragonfire and every spell the pack defined, with
/// a sure cast and mana to spare, and a giant rat of 200 hit points.
pub fn warlock_and_rat(w: &mut World, level: u16) -> (SessionId, ActiveMonsterId) {
    let p = kang(w, "Vesper", MessageLevel::High);
    let defined: Vec<SpellNo> = w.spells.keys().copied().filter(|n| n.0 >= 2000).collect();
    let c = plr(w, p);
    c.class = WARLOCK;
    c.level = level;
    (c.mana, c.maxmana) = (200, 200);
    c.spellcast = 200;
    c.spellbook = vec![SpellNo(0); 100];
    c.nspellslots = 100;
    c.spellbook[0] = FROST_JET;
    c.spellbook[1] = LIGHTNING_BOLT;
    c.spellbook[2] = SUNBOLT;
    c.spellbook[3] = ELDRITCH_BOLT;
    c.spellbook[4] = METEOR_SWARM;
    c.spellbook[5] = DRAGONFIRE;
    for (i, n) in defined.into_iter().enumerate() {
        c.spellbook[6 + i] = n;
    }
    let rat = spawn(w, RAT, ARENA, 1);
    let m = w.active_monsters.peek_mut(rat).unwrap();
    (m.hp, m.maxhp) = (200, 200);
    lines(w, p);
    (p, rat)
}

/// Puts lasting spell `n` on the player, as a cast would, for `rounds`.
pub fn enchant(w: &mut World, p: SessionId, n: SpellNo, rounds: i16) {
    let c = plr(w, p);
    let i = c.spells.iter().position(|s| s.0 == 0).unwrap();
    c.spells[i] = n;
    c.spellrnds[i] = rounds;
}

/// The player casts the spell `short` at the rat in auto-combat; the lines.
pub fn cast_at_rat(w: &mut World, p: SessionId, short: &str) -> Vec<String> {
    casting::run(w, p, &format!("{short} rat"));
    casting::energy_round(w, p);
    assert!(silvermere_engine::combat::autocombat::do_autocombat_for_user(w, p));
    lines(w, p)
}
