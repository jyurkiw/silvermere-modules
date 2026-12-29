//! The fixture world the Sohei's tests share: the combat fixture (the arena, the
//! quarterstaff, a rat, a kobold and a slime) with stand-ins for the stock records the pack
//! copies or changes, a Mystic with Way of the Tiger, and the pack running beside commons
//! and help_format.

use crate::casting::{self, plr};
use crate::combat_flow::{self, ARENA, QUARTERSTAFF, SHORTSWORD, WITCHUNTER, kang};

use std::sync::Arc;

use silvermere_engine::lua::{self, ScriptSetup};
use silvermere_engine::world::blank;
use silvermere_engine::{SeededRng, SessionId, World};
use silvermere_script::IdLock;
use silvermere_types::enums::{
    Ability, ItemType, Magery, MessageLevel, ShopType, SpellTarget, SpellType, WeaponType,
    WornLocation,
};
use silvermere_types::flags::PlayerSettings;
use silvermere_types::ids::{
    ActiveMonsterId, ClassNo, ItemNo, MonsterNo, RoomKey, ShopNo, SpellNo,
};
use silvermere_types::records::{Shop, ShopSlot};

pub const PACK: &str = include_str!("../pack.toml");
pub const SOHEI: &str = include_str!("../sohei.lua");
pub const FORMS: &str = include_str!("../forms.lua");
pub const GEAR: &str = include_str!("../gear.lua");

pub const CLASS: ClassNo = ClassNo(19);
pub const MYSTIC: ClassNo = ClassNo(9);
pub const TIGER: SpellNo = SpellNo(38);
pub const SWAN: SpellNo = SpellNo(36);
pub const MANTIS: SpellNo = SpellNo(106);
pub const PURIFY: SpellNo = SpellNo(1268);
pub const SLOW: SpellNo = SpellNo(59);
pub const COLINS_SHOP: ShopNo = ShopNo(18);
pub const JORAH_2H: ShopNo = ShopNo(168);
pub const COLINS: RoomKey = RoomKey::new(1, 354);
pub const GUILD_ST: RoomKey = RoomKey::new(1, 222);
pub const CLEARING: RoomKey = RoomKey::new(1, 2326);
pub const TOWER: RoomKey = RoomKey::new(1, 2327);
pub const FORK: RoomKey = RoomKey::new(1, 1404);
/// A shield, worn in the off hand.
pub const SHIELD: ItemNo = ItemNo(2);
/// A two-handed sharp weapon.
pub const HALBERD: ItemNo = ItemNo(1);

fn shop(n: ShopNo, name: &str, markup: u16) -> Shop {
    Shop {
        number: n,
        name: name.into(),
        desc: Default::default(),
        shop_type: ShopType::from_code(10),
        minlevel: 0,
        maxlevel: 0,
        markup,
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

#[allow(clippy::too_many_arguments)]
fn kai(
    n: SpellNo,
    name: &str,
    short: &str,
    level: u16,
    mana: i16,
    vals: (i16, i16),
    duration: i16,
    abilities: &[(Ability, i16)],
) -> silvermere_types::records::Spell {
    casting::spell(
        n.0,
        name,
        short,
        SpellType::General,
        SpellTarget::OnSelf,
        Magery::Kai,
        level,
        0,
        mana,
        vals,
        (0, 0, 0, 0),
        100,
        duration,
        8276,
        abilities,
    )
}

/// The combat fixture with the stand-ins, the pack's files given in `sources`, set up but
/// not yet run.
pub fn unstarted(sources: Vec<(String, String)>) -> World {
    let mut w = combat_flow::world();
    // the stock quarterstaff is two-handed blunt; the shortsword one-handed sharp
    w.items.get_mut(&QUARTERSTAFF).unwrap().wpntype = WeaponType::TwoHandBlunt;
    w.items.get_mut(&SHORTSWORD).unwrap().wpntype = WeaponType::OneHandSharp;
    let halberd = w.items.get_mut(&HALBERD).unwrap();
    (halberd.name, halberd.item_type, halberd.wpntype) =
        ("halberd".into(), ItemType::Weapon, WeaponType::TwoHandSharp);
    let shield = w.items.get_mut(&SHIELD).unwrap();
    (shield.name, shield.item_type, shield.worn) = (
        "round shield".into(),
        ItemType::Armour,
        WornLocation::OffHand,
    );
    let mut mystic = w.classes[&WITCHUNTER].clone();
    (mystic.number, mystic.name, mystic.magery, mystic.magelvl) =
        (MYSTIC, "Mystic".into(), Magery::Kai, 1);
    w.classes.insert(MYSTIC, mystic);
    for s in [
        kai(
            TIGER,
            "way of the tiger",
            "tige",
            5,
            3,
            (2, 2),
            60,
            &[(Ability::Damage, 0)],
        ),
        kai(
            SWAN,
            "way of the swan",
            "swan",
            2,
            1,
            (3, 3),
            0,
            &[(Ability::Heal, 0)],
        ),
        kai(
            MANTIS,
            "way of the mantis",
            "mant",
            10,
            6,
            (85, 85),
            20,
            &[(Ability::EnergyUse, 85), (Ability::RemoveSpell, 59)],
        ),
        kai(
            PURIFY,
            "purify",
            "puri",
            35,
            15,
            (9, 9),
            0,
            &[(Ability::CurePoison, 0), (Ability::CurePoison, 0)],
        ),
        casting::spell(
            SLOW.0,
            "slow",
            "slow",
            SpellType::General,
            SpellTarget::MonsterOrSingle,
            Magery::Mage,
            1,
            0,
            1,
            (0, 0),
            (0, 0, 0, 0),
            0,
            10,
            8276,
            &[(Ability::Slowness, 0)],
        ),
    ] {
        w.spells.insert(s.number, s);
    }
    w.messages.insert(
        silvermere_types::ids::MessageNo(8276),
        casting::msg(8276, "You invoke the %s.", "", "%s invokes the %s!"),
    );
    for (n, name, markup) in [
        (COLINS_SHOP, "Blunt Weapons", 100),
        (JORAH_2H, "Jorah's 2H", 275),
    ] {
        w.shops.insert(n, shop(n, name, markup));
    }
    // Colin's Maces east to Guild Street; the clearing west to the Tower and northeast to
    // the fork
    let state = w.room_state.values().next().unwrap().clone();
    let exit = |to: RoomKey| silvermere_types::records::Exit {
        target: to.room,
        ..silvermere_types::records::Exit::NONE
    };
    for (key, name, exits) in [
        (COLINS, "Colin's Maces", vec![(2usize, GUILD_ST)]),
        (GUILD_ST, "Guild Street", vec![(3, COLINS)]),
        (
            CLEARING,
            "Darkwood Forest, Small Clearing",
            vec![(3, TOWER), (4, FORK)],
        ),
        (TOWER, "Blue Tower, Bottom Floor", vec![(2, CLEARING)]),
        (FORK, "Darkwood Forest, Fork", vec![(7, CLEARING)]),
    ] {
        let mut r = blank::clear_room(key);
        r.name = name.into();
        for (dir, to) in exits {
            r.exits[dir] = exit(to);
        }
        w.rooms.insert(key, r);
        let mut st = state.clone();
        st.monsters = Default::default();
        st.nummonsters = 0;
        w.room_state.insert(key, st);
    }
    let mut src = crate::commons::sources();
    src.push(crate::support::help_format());
    src.extend(sources);
    w.script_setup = Some(Arc::new(ScriptSetup {
        sources: src,
        memory: 16 * 1024 * 1024,
        budgets: Default::default(),
        lock: IdLock::parse("class sohei:sohei = 19\n").unwrap(),
    }));
    w
}

/// The pack's own files, as a server loads them.
pub fn pack_sources() -> Vec<(String, String)> {
    let mut all = vec![("packs/sohei/pack.toml".into(), PACK.into())];
    all.extend(crate::support::records("classes/sohei"));
    all.push(("packs/sohei/forms.lua".into(), FORMS.into()));
    all.push(("packs/sohei/gear.lua".into(), GEAR.into()));
    all.push(("packs/sohei/sohei.lua".into(), SOHEI.into()));
    all
}

/// The world with the pack running, seeded `seed`.
pub fn world(seed: u64) -> World {
    world_with(seed, "")
}

/// The world with the pack running, seeded `seed`, and `probe`, a loose script of the
/// test's own loaded after the pack (its hooks run after the pack's).
pub fn world_with(seed: u64, probe: &str) -> World {
    let mut src = pack_sources();
    if !probe.is_empty() {
        src.push(("zz_probe.lua".into(), probe.into()));
    }
    let mut w = unstarted(src);
    lua::define_into_world(&mut w).expect("the definitions apply");
    lua::start(&mut w).expect("the pack starts");
    w.rng = SeededRng::new(seed);
    w
}

/// A form the pack defined, by its short name.
pub fn form(w: &World, short: &str) -> SpellNo {
    *w.spells
        .keys()
        .find(|n| n.0 >= 2000 && w.spells[n].shortnm == short)
        .unwrap_or_else(|| panic!("no form {short}"))
}

/// An item the pack defined, by its name.
pub fn item(w: &World, name: &str) -> ItemNo {
    *w.items
        .keys()
        .find(|n| w.items[n].name == name)
        .unwrap_or_else(|| panic!("no item {name}"))
}

/// A Sohei of `level` in the arena with the quarterstaff wielded, every form in the book, a
/// sure invoke and Kai to spare.
pub fn sohei(w: &mut World, name: &str, level: u16) -> SessionId {
    let id = kang(w, name, MessageLevel::High);
    let forms: Vec<SpellNo> = w.spells.keys().copied().filter(|n| n.0 >= 2000).collect();
    let c = plr(w, id);
    c.settings = PlayerSettings::VALIDATED | PlayerSettings::CANCAST;
    c.class = CLASS;
    c.level = level;
    (c.hp, c.maxhp) = (500, 500);
    (c.mana, c.maxmana) = (100, 100);
    c.spellcast = 300;
    c.spellbook = vec![SpellNo(0); 100];
    c.nspellslots = 100;
    for (i, n) in forms.into_iter().enumerate() {
        c.spellbook[i] = n;
    }
    combat_flow::lines(w, id);
    id
}

/// A monster of `kind` in the arena, numbered `n`, too sturdy to die in a test.
pub fn sturdy(w: &mut World, kind: MonsterNo, n: u16) -> ActiveMonsterId {
    let m = combat_flow::spawn(w, kind, ARENA, n);
    let mon = w.active_monsters.peek_mut(m).unwrap();
    (mon.hp, mon.maxhp, mon.dr) = (30_000, 30_000, 0);
    m
}

/// What `line` sends the player: the screen lines.
pub fn run(w: &mut World, id: SessionId, line: &str) -> Vec<String> {
    combat_flow::lines(w, id);
    silvermere_engine::commands::input::execute_input(w, id, line, false);
    combat_flow::lines(w, id)
}

/// The rounds the player has left of lasting spell `n`, if it's on them.
pub fn rounds_of(w: &mut World, id: SessionId, n: SpellNo) -> Option<i16> {
    let c = plr(w, id);
    c.spells
        .iter()
        .position(|s| *s == n)
        .map(|i| c.spellrnds[i])
}

/// Puts lasting spell `n` on the player for `rounds`, as a cast would.
pub fn enchant(w: &mut World, id: SessionId, n: SpellNo, rounds: i16) {
    let c = plr(w, id);
    let i = c.spells.iter().position(|s| s.0 == 0).unwrap();
    c.spells[i] = n;
    c.spellrnds[i] = rounds;
}
