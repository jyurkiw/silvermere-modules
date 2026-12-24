//! The Old Trade Road (old_trade_road/old_trade_road.lua): room 1/47 becomes the Western
//! Gate with an exit west, and the road starts on a map of its own.
//!
//! The world is the combat fixture with room 1/47 and its three stock neighbours as blank
//! rooms: the stock exits north (46), south (48) and east (449).

use crate::casting::{lines, plr};
use crate::combat_flow;
use crate::combat_flow::world as combat_world;

use std::sync::Arc;

use silvermere_engine::commands::input::execute_input;
use silvermere_engine::lua::{self, ScriptSetup, rooms};
use silvermere_engine::movement::move_user::{move_user, set_user_location};
use silvermere_engine::pack_store::PackStores;
use silvermere_engine::world::blank;
use silvermere_engine::{SessionId, World};
use silvermere_script::mlua::{Function, Table};
use silvermere_script::{IdLock, Kind};
use silvermere_testkit::fixtures::base::enter;
use silvermere_types::enums::{Alignment, ExitType, MessageLevel, MonsterType, RoomType, ShopType};
use silvermere_types::ids::{ClassNo, ItemNo, RoomId, RoomKey, ShopNo};
use silvermere_types::records::{Exit, Shop, ShopSlot};

pub const PACK: &str = include_str!("../pack.toml");
pub const SCRIPT: &str = include_str!("../old_trade_road.lua");
pub const WESTERN_GATE: &str = include_str!("../western_gate.lua");
pub const WARMAGE_CAMP: &str = include_str!("../warmage_camp.lua");
pub const GOBLIN: &str = include_str!("../monsters/goblin_tribesman.lua");
pub const SOLDIER: &str = include_str!("../monsters/royal_army_soldier.lua");
pub const ARCHER: &str = include_str!("../monsters/royal_army_archer.lua");
pub const ENGINEER: &str = include_str!("../monsters/royal_army_engineer.lua");
pub const WITCHUNTER: &str = include_str!("../monsters/royal_army_witchunter.lua");
pub const CICADA: &str = include_str!("../monsters/carniverous_giant_cicada.lua");
pub const JANUS: &str = include_str!("../monsters/captain_janus.lua");
pub const PRIEST: &str = include_str!("../monsters/tired_priest.lua");
pub const TOAD: &str = include_str!("../monsters/giant_cane_toad.lua");
pub const FORDE: &str = include_str!("../monsters/old_forde.lua");
pub const FORDE_QUEST: &str = include_str!("../forde_test_quest.lua");
pub const JANUS_EMBLEMS: &str = include_str!("../janus_emblems.lua");
pub const TOAD_VENOM: &str = include_str!("../toad_venom.lua");
pub const POISON_TOAD: &str = include_str!("../monsters/giant_poison_toad.lua");
pub const HEXER: &str = include_str!("../monsters/goblin_hexer.lua");
pub const FARMSTEAD: &str = include_str!("../ruined_farmstead.lua");
pub const BULL_YARD: &str = include_str!("../bull_yard.lua");
pub const FEUD: &str = include_str!("../goblin_feud.lua");
pub const MAZE_GOBLINS: &str = include_str!("../monsters/maze_goblins.lua");
pub const SCARECROW: &str = include_str!("../monsters/scarecrow.lua");
pub const GOBLIN_SHAMAN: &str = include_str!("../monsters/goblin_war_shaman.lua");
pub const HUNTSMAN: &str = include_str!("../monsters/goblin_huntsman.lua");
pub const RUSTLER: &str = include_str!("../monsters/goblin_rustler.lua");
pub const BULLS: &str = include_str!("../monsters/olgam_bulls.lua");
pub const SHRINE: &str = include_str!("../orc_shrine.lua");
pub const SHAMAN_FIGHT: &str = include_str!("../war_shaman_fight.lua");
pub const SHAMAN_FIGHTS: &str = include_str!("../shaman_fights.lua");
pub const JANUS_HEAD: &str = include_str!("../janus_head.lua");
pub const WAR_SHAMAN: &str = include_str!("../monsters/orc_war_shaman.lua");
pub const BODYGUARD: &str = include_str!("../monsters/orc_bodyguard.lua");

pub const MAZE_TABLES: &str = include_str!("../migrations/postgres/0001_corn_maze.sql");
/// The corn maze's files, `maze/<name>.lua`.
const MAZE: [(&str, &str); 7] = [
    ("heart", include_str!("../maze/heart.lua")),
    ("bull", include_str!("../maze/bull.lua")),
    ("secrets", include_str!("../maze/secrets.lua")),
    ("grow", include_str!("../maze/grow.lua")),
    ("goblins", include_str!("../maze/goblins.lua")),
    ("maze", include_str!("../maze/maze.lua")),
    ("scarecrows", include_str!("../maze/scarecrows.lua")),
];

/// The farm's files, `farm/<name>.lua`.
const FARM: [(&str, &str); 6] = [
    ("afflictions", include_str!("../farm/afflictions.lua")),
    ("barn", include_str!("../farm/barn.lua")),
    ("bloods", include_str!("../farm/bloods.lua")),
    ("etched_weapons", include_str!("../farm/etched_weapons.lua")),
    ("pond", include_str!("../farm/pond.lua")),
    ("toad_rider", include_str!("../farm/toad_rider.lua")),
];

/// The trade post's files, `fourways/<name>.lua`.
const FOURWAYS: [(&str, &str); 8] = [
    ("armour", include_str!("../fourways/armour.lua")),
    ("services", include_str!("../fourways/services.lua")),
    ("tower", include_str!("../fourways/tower.lua")),
    ("weapons", include_str!("../fourways/weapons.lua")),
    ("road", include_str!("../fourways/road.lua")),
    ("roads_out", include_str!("../fourways/roads_out.lua")),
    ("siege", include_str!("../fourways/siege.lua")),
    ("town", include_str!("../fourways/town.lua")),
];

/// The trade caravan's files, `caravan/<name>.lua`.
const CARAVAN: [(&str, &str); 8] = [
    ("caravan", include_str!("../caravan/caravan.lua")),
    (
        "caravan_monsters",
        include_str!("../caravan/caravan_monsters.lua"),
    ),
    ("sides", include_str!("../caravan/sides.lua")),
    ("spill", include_str!("../caravan/spill.lua")),
    ("burning", include_str!("../caravan/burning.lua")),
    ("goods", include_str!("../caravan/goods.lua")),
    ("prizes", include_str!("../caravan/prizes.lua")),
    ("shop", include_str!("../caravan/shop.lua")),
];

/// The caravan's three shelves, as goods.lua has them: each thing's number and price.
pub fn shelves() -> [Vec<(i32, u32)>; 3] {
    let mut out: [Vec<(i32, u32)>; 3] = Default::default();
    let mut shelf = 0;
    for line in include_str!("../caravan/goods.lua").lines().map(str::trim) {
        if line.starts_with("{ name = ") {
            shelf += 1;
        } else if let Some((n, rest)) = line.strip_prefix('[').and_then(|l| l.split_once("] = { "))
        {
            let price = rest.split(',').next().unwrap();
            out[shelf - 1].push((n.parse().unwrap(), price.parse().unwrap()));
        }
    }
    out
}

/// What the caravan's prizes are made like.
const PRIZES_LIKE: [i32; 11] = [
    64, 685, 1440, 1455, 1458, 1484, 1495, 1526, 1676, 1808, 1835,
];

const ROAD_NORTH: &str = include_str!("../road_north.lua");
const MERCENARY: &str = include_str!("../monsters/half_orc_mercenary.lua");

/// The raid's files, `raid/<name>.lua`.
const RAID: [(&str, &str); 11] = [
    ("spoils", include_str!("../raid/spoils.lua")),
    ("counter_attack", include_str!("../raid/counter_attack.lua")),
    ("soldiers", include_str!("../raid/soldiers.lua")),
    ("message", include_str!("../raid/message.lua")),
    ("raid", include_str!("../raid/raid.lua")),
    ("boss", include_str!("../raid/boss.lua")),
    ("boss_monsters", include_str!("../raid/boss_monsters.lua")),
    ("garrison", include_str!("../raid/garrison.lua")),
    ("clues", include_str!("../raid/clues.lua")),
    ("city", include_str!("../raid/city.lua")),
    ("city_monsters", include_str!("../raid/city_monsters.lua")),
];

/// What the maze's athame and its chest are made like: the stock iron key and alder chest.
const KEY_ITEM: i32 = 338;
const CHEST_ITEM: i32 = 974;

pub const GATE: RoomKey = RoomKey::new(1, 47);
/// The Silver River rooms JUMP lands in: east 2377 or 2378, west 2381 or 2370.
const RIVER: [u32; 4] = [2377, 2378, 2381, 2370];
const ROAD: RoomKey = RoomKey::new(18, 1);
pub const WEST: i16 = 3;
pub const EAST: i16 = 2;
pub const NORTH: i16 = 0;
pub const SOUTH: i16 = 1;
pub const NORTHWEST: i16 = 5;
pub const SOUTHEAST: i16 = 6;
pub const NORTHEAST: i16 = 4;
pub const SOUTHWEST: i16 = 7;

const GATE_DESC: &str = "Before you stands the Western Gates of Silvermere. Smaller than the \
    Main gates across the city, they stand over ten feet high, and are made of three foot \
    thick, steel-banded hardwood. A guard tower stands north of the gate, manned by a lone \
    sentry. Westwall St. continues to the north and south, while Crown street angles off to \
    the east.";

/// What army_services.lua sells.
const CAMP_GOODS: [i32; 24] = [
    175, 176, 282, 283, 191, 570, 68, 64, 71, 87, 85, 100, 14, 24, 15, 25, 37, 44, 51, 18, 27, 19,
    28, 846,
];

/// One of the city's shops, with nothing on its shelves.
pub fn shop(number: ShopNo, shop_type: ShopType) -> Shop {
    Shop {
        number,
        name: format!("Shop {}", number.0),
        desc: Default::default(),
        shop_type,
        minlevel: 1,
        maxlevel: 500,
        markup: 0,
        ownable: 0,
        expandable: 0,
        trainclass: ClassNo(0),
        stock: std::array::from_fn(|_| ShopSlot {
            item: ItemNo(0),
            maxqty: 0,
            qty: 0,
            regentime: 0,
            regennum: 0,
            regenpct: 0,
        }),
    }
}

pub fn exit(room: u32) -> Exit {
    Exit {
        target: RoomId(room),
        ..Exit::NONE
    }
}

/// The world with the pack defined, and the lock the definitions left.
pub fn world() -> World {
    world_after(None)
}

/// The world as a server start makes it: with the pack's own tables as an earlier run left
/// them (`World::pack_stores`), or empty.
pub fn world_after(earlier: Option<&PackStores>) -> World {
    world_with(earlier, IdLock::default())
}

/// The same with the numbers an `ids.lock` has already given out.
fn world_with(earlier: Option<&PackStores>, lock: IdLock) -> World {
    let mut w = combat_world();
    let state = w.room_state.values().next().unwrap().clone();
    let mut gate = blank::clear_room(GATE);
    gate.name = "Intersection".into();
    gate.exits[0] = exit(46);
    gate.exits[1] = exit(48);
    gate.exits[2] = exit(449);
    w.rooms.insert(GATE, gate);
    // the gate's neighbours, and the Silver River below the bridge (JUMP's landings)
    for n in [46, 48, 449].into_iter().chain(RIVER) {
        w.rooms
            .insert(RoomKey::new(1, n), blank::clear_room(RoomKey::new(1, n)));
    }
    // the monsters the pack's rooms name (the lair's wild dog): a copy of the fixture's
    // first monster, renumbered
    let mut dog = w.monsters.values().next().unwrap().clone();
    dog.number = silvermere_types::ids::MonsterNo(50);
    w.monsters.insert(dog.number, dog.clone());
    // and the orc sentry
    dog.number = silvermere_types::ids::MonsterNo(18);
    dog.name = "orc sentry".into();
    w.monsters.insert(dog.number, dog.clone());
    // and those of the Dragon's Teeth Hills, on the road to the trade post
    for (n, name) in [
        (224, "gnoll scout"),
        (225, "gnoll axeman"),
        (294, "hobgoblin"),
    ] {
        dog.number = silvermere_types::ids::MonsterNo(n);
        dog.name = name.into();
        w.monsters.insert(dog.number, dog.clone());
    }
    // and the farm's undead, the graveyard's skeleton and zombie
    for (n, name) in [(11, "skeleton"), (12, "zombie")] {
        dog.number = silvermere_types::ids::MonsterNo(n);
        (dog.name, dog.undead) = (name.into(), 1);
        w.monsters.insert(dog.number, dog.clone());
    }
    // the items the camp's NPCs carry (the fine broadsword, the minor healing potion), Old
    // Forde's reward (the dagger) and what the black horse emblem is made like (the greater
    // hellhound hide), and three of what the toad's weapons are made like: blank items under their stock numbers
    for n in [295, 223, 68, 486, 65, 75, 103, KEY_ITEM, CHEST_ITEM] {
        let number = silvermere_types::ids::ItemNo(n);
        w.items.insert(number, blank::clear_item(number));
    }
    // the city's shops that the camp's are made like, and what the camp sells
    for (n, kind) in [
        (3, ShopType::Specific),
        (4, ShopType::Hospital),
        (6, ShopType::Specific),
    ] {
        let number = ShopNo(n);
        w.shops.insert(number, shop(number, kind));
    }
    let goods = shelves().into_iter().flatten().map(|x| x.0);
    for n in CAMP_GOODS.into_iter().chain(goods).chain(PRIZES_LIKE) {
        let number = silvermere_types::ids::ItemNo(n);
        let mut item = blank::clear_item(number);
        item.name = format!("goods {n}");
        item.gettable = 1;
        w.items.entry(number).or_insert(item);
    }
    // what Fourways' weapons and armour are made like, and what its shops sell
    crate::old_trade_road_fourways_tower::stand_ins(&mut w);
    for (n, kind) in [
        (KEY_ITEM, silvermere_types::enums::ItemType::Key),
        (CHEST_ITEM, silvermere_types::enums::ItemType::Container),
    ] {
        let item = w.items.get_mut(&silvermere_types::ids::ItemNo(n)).unwrap();
        (item.item_type, item.charges) = (kind, 1);
    }
    // the spells the pack names: magic missile (stock 1), the hexer's, and what the toad
    // venom is made like: a damage spell at one target
    {
        use silvermere_types::enums::{Ability, Magery, SpellTarget, SpellType};
        let mm = silvermere_testkit::fixtures::casting::spell(
            1,
            "magic missile",
            "mmis",
            SpellType::Autocombat,
            SpellTarget::MonsterOrSingle,
            Magery::Mage,
            1,
            1000,
            1,
            (4, 12),
            (0, 0, 0, 0),
            0,
            0,
            0,
            &[(Ability::DamageArmour, 0)],
        );
        // and elemental chaos (stock 30), the war-shaman's, which his own spells are made
        // like: the same without a resistance roll
        let mut chaos = mm.clone();
        chaos.number = silvermere_types::ids::SpellNo(30);
        chaos.name = "elemental chaos".into();
        chaos.resist = Default::default();
        // and the raptor's summoning (stock 198), cast on itself: the bloods' merging is like it
        let mut summon = chaos.clone();
        summon.number = silvermere_types::ids::SpellNo(198);
        summon.name = "raptor summon".into();
        summon.target = SpellTarget::OnSelf;
        w.spells.insert(summon.number, summon);
        w.spells.insert(chaos.number, chaos);
        w.spells.insert(mm.number, mm);
    }
    for n in [47, 46, 48, 449].into_iter().chain(RIVER) {
        let mut st = state.clone();
        st.monsters = Default::default();
        st.nummonsters = 0;
        w.room_state.insert(RoomKey::new(1, n), st);
    }
    // Old Forde's test quest keeps its progress in the quest tracker's stores
    silvermere_testkit::pack_stores::install(
        &mut w,
        crate::quest_tracker::PACK,
        &[crate::quest_tracker::TABLES],
    )
    .expect("the tracker's stores");
    // and the corn maze is kept in the pack's own
    silvermere_testkit::pack_stores::install(&mut w, PACK, &[MAZE_TABLES])
        .expect("the maze's stores");
    if let Some(earlier) = earlier {
        for name in ["maze", "maze_rooms", "maze_secrets", "maze_starts"] {
            let to = w.pack_stores.get_mut("old_trade_road", name).unwrap();
            for (_, row) in earlier.get("old_trade_road", name).unwrap().rows(None) {
                to.load(None, row.clone());
            }
        }
    }
    let at_start = w.pack_stores.at_start_sources();
    w.script_setup = Some(Arc::new(ScriptSetup {
        sources: {
            // the road is built with commons.rooms
            let mut src = crate::commons::sources();
            src.extend(at_start);
            // the raid is an event, and the events say what they do to the debugger
            for (file, text) in crate::events::DEBUGGER.iter().chain(&crate::events::EVENTS) {
                src.push(((*file).into(), (*text).into()));
            }
            for (file, text) in RAID {
                src.push((format!("packs/old_trade_road/raid/{file}.lua"), text.into()));
            }
            // the tests' own: a `do` hook runs what they ask for
            src.push((
                "packs/asks/pack.toml".into(),
                "name = \"asks\"\nversion = \"1.0.0\"\ndescription = \"x\"\nrequires = \">=1\"\norigin = \"x\"\n".into(),
            ));
            src.push((
                "packs/asks/asks.lua".into(),
                "sm.on('do', function() CODE() end)".into(),
            ));
            for (file, text) in FOURWAYS {
                src.push((
                    format!("packs/old_trade_road/fourways/{file}.lua"),
                    text.into(),
                ));
            }
            for (file, text) in CARAVAN {
                src.push((
                    format!("packs/old_trade_road/caravan/{file}.lua"),
                    text.into(),
                ));
            }
            for (file, text) in FARM {
                src.push((format!("packs/old_trade_road/farm/{file}.lua"), text.into()));
            }
            for (file, text) in MAZE {
                src.push((format!("packs/old_trade_road/maze/{file}.lua"), text.into()));
            }
            src.push((
                "packs/quest_tracker/pack.toml".into(),
                crate::quest_tracker::PACK.into(),
            ));
            src.push((
                "packs/quest_tracker/tracker.lua".into(),
                crate::quest_tracker::TRACKER.into(),
            ));
            src.push((
                "packs/old_trade_road/forde_test_quest.lua".into(),
                FORDE_QUEST.into(),
            ));
            src.push(("packs/old_trade_road/pack.toml".into(), PACK.into()));
            src.push((
                "packs/old_trade_road/old_trade_road.lua".into(),
                SCRIPT.into(),
            ));
            src.push((
                "packs/old_trade_road/monsters/goblin_tribesman.lua".into(),
                GOBLIN.into(),
            ));
            src.push((
                "packs/old_trade_road/monsters/royal_army_soldier.lua".into(),
                SOLDIER.into(),
            ));
            src.push((
                "packs/old_trade_road/monsters/royal_army_archer.lua".into(),
                ARCHER.into(),
            ));
            src.push((
                "packs/old_trade_road/monsters/royal_army_engineer.lua".into(),
                ENGINEER.into(),
            ));
            src.push((
                "packs/old_trade_road/monsters/royal_army_witchunter.lua".into(),
                WITCHUNTER.into(),
            ));
            src.push((
                "packs/old_trade_road/monsters/carniverous_giant_cicada.lua".into(),
                CICADA.into(),
            ));
            for (file, text) in [
                ("western_gate", WESTERN_GATE),
                ("warmage_camp", WARMAGE_CAMP),
                ("army_camp", include_str!("../army_camp.lua")),
                ("supplies", include_str!("../supplies.lua")),
                ("goatpath_quest", include_str!("../goatpath_quest.lua")),
                ("ambush", include_str!("../ambush.lua")),
                ("wagon/wagon", include_str!("../wagon/wagon.lua")),
                (
                    "wagon/wagon_monsters",
                    include_str!("../wagon/wagon_monsters.lua"),
                ),
                ("army_services", include_str!("../army_services.lua")),
                (
                    "monsters/camp_people",
                    include_str!("../monsters/camp_people.lua"),
                ),
                ("ruined_farmstead", FARMSTEAD),
                ("bull_yard", BULL_YARD),
                ("goblin_feud", FEUD),
                ("janus_emblems", JANUS_EMBLEMS),
                ("toad_venom", TOAD_VENOM),
                ("orc_shrine", SHRINE),
                ("road_north", ROAD_NORTH),
                ("goatpath", include_str!("../goatpath.lua")),
                ("berserk", include_str!("../berserk.lua")),
                ("stalkers", include_str!("../stalkers.lua")),
                ("larva", include_str!("../larva.lua")),
                ("war_shaman_fight", SHAMAN_FIGHT),
                ("shaman_fights", SHAMAN_FIGHTS),
                ("janus_head", JANUS_HEAD),
            ] {
                src.push((format!("packs/old_trade_road/{file}.lua"), text.into()));
            }
            for (file, text) in [
                ("captain_janus", JANUS),
                (
                    "fourways_soldiers",
                    include_str!("../monsters/fourways_soldiers.lua"),
                ),
                (
                    "fourways_people",
                    include_str!("../monsters/fourways_people.lua"),
                ),
                ("tired_priest", PRIEST),
                ("giant_cane_toad", TOAD),
                ("old_forde", FORDE),
                ("giant_poison_toad", POISON_TOAD),
                ("goblin_hexer", HEXER),
                ("olgam_bulls", BULLS),
                ("goblin_huntsman", HUNTSMAN),
                ("maze_goblins", MAZE_GOBLINS),
                ("scarecrow", SCARECROW),
                ("goblin_war_shaman", GOBLIN_SHAMAN),
                ("goblin_rustler", RUSTLER),
                ("orc_war_shaman", WAR_SHAMAN),
                ("orc_bodyguard", BODYGUARD),
                ("half_orc_mercenary", MERCENARY),
                (
                    "murder_of_ravens",
                    include_str!("../monsters/murder_of_ravens.lua"),
                ),
                (
                    "murder_of_crows",
                    include_str!("../monsters/murder_of_crows.lua"),
                ),
                (
                    "plague_of_rats",
                    include_str!("../monsters/plague_of_rats.lua"),
                ),
                (
                    "skeletal_horse",
                    include_str!("../monsters/skeletal_horse.lua"),
                ),
                (
                    "animated_bloods",
                    include_str!("../monsters/animated_bloods.lua"),
                ),
                ("pond_warlock", include_str!("../monsters/pond_warlock.lua")),
                (
                    "goblin_stalker",
                    include_str!("../monsters/goblin_stalker.lua"),
                ),
                (
                    "tribe_casters",
                    include_str!("../monsters/tribe_casters.lua"),
                ),
                (
                    "tribe_fighters",
                    include_str!("../monsters/tribe_fighters.lua"),
                ),
            ] {
                src.push((
                    format!("packs/old_trade_road/monsters/{file}.lua"),
                    text.into(),
                ));
            }
            // the zone's own files after the other packs', by path, as a server runs them
            src.sort_by_key(|(file, _)| {
                let own = file.strip_prefix("packs/old_trade_road/");
                own.filter(|f| f.ends_with(".lua")).map(str::to_string)
            });
            src
        },
        memory: 16 * 1024 * 1024,
        budgets: Default::default(),
        lock,
    }));
    lua::define_into_world(&mut w).expect("the definitions apply");
    lua::start(&mut w).expect("the pack starts");
    w
}

/// What the player was sent, as rows on their screen, untrimmed.
fn screen(w: &mut World, id: SessionId) -> Vec<String> {
    let prompt = silvermere_engine::tell::prompt_bytes(w, id);
    let palette = silvermere_engine::tell::palette_of(w, id);
    let s = w.session_mut(id).unwrap();
    let b = s.output.render(palette, &prompt);
    s.output.clear();
    crate::support::screen_rows(&String::from_utf8_lossy(&b))
}

pub fn at(w: &World, id: SessionId) -> RoomKey {
    w.session(id).unwrap().room_key().unwrap()
}

#[test]
fn the_intersection_becomes_the_western_gate() {
    let w = world();
    let gate = w.room(GATE).unwrap();
    assert_eq!(gate.name, "Western Gate");
    let desc: Vec<&str> = gate
        .desc
        .iter()
        .map(String::as_str)
        .filter(|l| !l.is_empty())
        .collect();
    assert!(
        desc.iter().all(|l| l.len() <= 70 && !l.starts_with(' ')),
        "{desc:?}"
    );
    assert_eq!(
        desc.join(" "),
        GATE_DESC.split_whitespace().collect::<Vec<_>>().join(" ")
    );
    // the stock exits stay; west is new, onto the road's map
    assert_eq!(gate.exits[0].target, RoomId(46));
    assert_eq!(gate.exits[1].target, RoomId(48));
    assert_eq!(gate.exits[2].target, RoomId(449));
    let west = gate.exits[WEST as usize];
    assert_eq!(
        (west.kind, west.target, west.par1),
        (ExitType::MapChange, RoomId(1), 18)
    );
    lua::stop();
}

#[test]
fn the_road_starts_on_map_18_west_of_the_gate() {
    let w = world();
    let road = w.room(ROAD).unwrap();
    assert_eq!(road.name, "The Old Trade Road");
    let east = road.exits[EAST as usize];
    assert_eq!(
        (east.kind, east.target, east.par1),
        (ExitType::MapChange, RoomId(47), 1)
    );
    let lock = &w.script_setup.as_ref().unwrap().lock;
    assert_eq!(
        lock.get(Kind::Map, "old_trade_road:old_trade_road"),
        Some(18)
    );
    lua::stop();
}

/// A server that once had the pack under another name keeps map 18 for it in ids.lock.
#[test]
fn the_whole_zone_moves_when_map_18_is_taken() {
    let rooms_on = |w: &World, map| w.rooms.keys().filter(|k| k.map.0 == map).count();
    let w = world();
    let rooms = rooms_on(&w, 18);
    lua::stop();
    assert!(rooms > 100);

    let lock = IdLock::parse("map old-trade-road:old_trade_road = 18\n").unwrap();
    let w = world_with(None, lock);
    assert_eq!((rooms_on(&w, 18), rooms_on(&w, 19)), (0, rooms));
    for (key, room) in &w.rooms {
        for e in room.exits.iter().filter(|e| e.kind == ExitType::MapChange) {
            assert_ne!(e.par1, 18, "{key:?} still leads to map 18");
        }
    }
    lua::stop();
}

#[test]
fn a_player_walks_out_of_the_gate_and_back() {
    let mut w = world();
    let id = enter(&mut w, "Ayla", GATE.room.0, MessageLevel::Low);
    plr(&mut w, id).verbose = 1; // rooms shown with their descriptions
    lines(&mut w, id);
    assert!(move_user(&mut w, id, WEST, 0));
    assert_eq!(at(&w, id), ROAD);
    let seen = lines(&mut w, id).join(" ");
    assert!(seen.contains("The Old Trade Road"), "{seen}");
    assert!(seen.contains("worn smooth by generations"), "{seen}");
    assert!(move_user(&mut w, id, EAST, 0));
    assert_eq!(at(&w, id), GATE);
    let rows = screen(&mut w, id);
    assert!(rows.iter().any(|r| r.trim() == "Western Gate"), "{rows:#?}");
    // the game indents the paragraph 4 spaces and wraps it to the screen
    let first = rows
        .iter()
        .position(|r| r.contains("Before you stands"))
        .unwrap_or_else(|| panic!("{rows:#?}"));
    assert!(
        rows[first].starts_with("    Before you stands"),
        "{rows:#?}"
    );
    assert!(rows[first + 1].starts_with(|c: char| c != ' '), "{rows:#?}");
    assert!(rows.iter().all(|r| r.trim_end().len() <= 79), "{rows:#?}");
    lua::stop();
}

#[test]
fn the_goblin_tribesman_is_the_packs_own_monster() {
    let w = world();
    let goblin = w
        .monsters
        .values()
        .find(|m| m.name == "goblin tribesman" && m.montype == MonsterType::Wanderer)
        .expect("monsters/goblin_tribesman.lua defines it");
    let sm: Table = lua::host().unwrap().global("sm").unwrap();
    // the pack's own name for it
    let id: Table = sm.get("id").unwrap();
    let monster: Function = id.get("monster").unwrap();
    let own: i64 = monster.call("old_trade_road:goblin_tribesman").unwrap();
    assert_eq!(i64::from(goblin.number.0), own);
    // old_trade_road.lua requires the file too: it still runs once (a second definition
    // would stop the load with "defined twice"), and the road keeps the goblin's number
    let require: Function = sm.get("require").unwrap();
    let road: Table = require.call("packs.old_trade_road.old_trade_road").unwrap();
    let kept: i64 = road.get("GOBLIN_TRIBESMAN").unwrap();
    assert_eq!(kept, own, "the road file keeps the goblin's number");
    assert_ne!(goblin.attacks[0].hitmsg.0, 0, "its messages are defined");
    lua::stop();
}

#[test]
fn the_wild_dogs_and_the_goblin_have_their_lairs() {
    let w = world();
    let goblin = w
        .monsters
        .values()
        .find(|m| m.name == "goblin tribesman" && m.montype == MonsterType::Wanderer)
        .expect("monsters/goblin_tribesman.lua defines it")
        .number;
    let room = |n: u32| w.room(RoomKey::new(18, n)).unwrap();
    // step 2, by the dead cow: two wild dogs (stock monster 50)
    let dogs = room(2);
    assert_eq!(dogs.room_type, RoomType::Lair);
    assert_eq!(
        (
            dogs.genmonster.0,
            dogs.maxmonsters,
            dogs.regendelay,
            dogs.mongroup
        ),
        (50, 2, 3, 1)
    );
    // step 4, the bushes: one goblin tribesman
    let bushes = room(4);
    assert_eq!(bushes.room_type, RoomType::Lair);
    assert_eq!(bushes.genmonster, goblin);
    assert_eq!(
        (bushes.maxmonsters, bushes.regendelay, bushes.mongroup),
        (1, 1, 1)
    );
    // the rest of the road, and the gate, are Wanderer rooms
    let plain = room(3);
    assert_eq!(plain.room_type, RoomType::Normal);
    assert_eq!(plain.mongroup, 1);
    assert_eq!(w.room(GATE).unwrap().mongroup, 1);
    lua::stop();
}

#[test]
fn the_orc_hole_is_at_the_end_of_the_road() {
    let w = world();
    let last = w.room(RoomKey::new(18, 33)).unwrap();
    let hole_room = last.exits[NORTHWEST as usize].target;
    assert_ne!(hole_room, RoomId(0), "trade_road_33 leads on northwest");
    let hole = w.room(RoomKey::new(18, hole_room.0)).unwrap();
    assert!(hole.desc.join(" ").contains("sinkhole"), "{:?}", hole.desc);
    assert_eq!(
        hole.exits[SOUTHEAST as usize].target,
        RoomId(33),
        "back southeast"
    );
    // an arena-spawn lair: nothing spawns on its own, its tick hook fills it to five
    assert_eq!(
        (
            hole.minlevel,
            hole.maxlevel,
            hole.maxmonsters,
            hole.mongroup
        ),
        (0, 0, 5, 1)
    );
    assert_eq!(hole.room_type, RoomType::Normal);
    let road_13 = w.room(RoomKey::new(18, 13)).unwrap();
    assert_eq!(
        road_13.exits[WEST as usize].target,
        RoomId(0),
        "nothing west of 13"
    );
    lua::stop();
}

/// The Western Bridge's three rooms, south to north: walking on north from trade_road_13.
fn bridge_rooms(w: &World) -> [RoomKey; 3] {
    let mut at = RoomKey::new(18, 13);
    [(); 3].map(|_| {
        at = RoomKey::new(18, w.room(at).unwrap().exits[NORTH as usize].target.0);
        at
    })
}

#[test]
fn the_western_bridge_is_three_rooms_of_their_own_in_the_middle_of_the_road() {
    let w = world();
    let [south, middle, north] = bridge_rooms(&w);
    for key in [south, middle, north] {
        let bridge = w.room(key).unwrap();
        assert_eq!(bridge.name, "The Western Bridge", "its own name");
        let desc = bridge.desc.join(" ");
        assert!(desc.contains("sturdy wooden bridge"), "{desc}");
        assert!(
            !desc.contains("The road runs"),
            "no road exits sentence: {desc}"
        );
        assert_eq!(bridge.mongroup, 1, "a Wanderer room, as it says");
    }
    // the road runs into it at 13, across it, and on out at 17, both ways
    let room = |k: RoomKey| w.room(k).unwrap();
    assert_eq!(room(south).exits[SOUTH as usize].target, RoomId(13));
    assert_eq!(
        room(middle).exits[SOUTH as usize].target,
        RoomId(south.room.0)
    );
    assert_eq!(
        room(north).exits[SOUTH as usize].target,
        RoomId(middle.room.0)
    );
    let road_17 = RoomKey::new(18, room(north).exits[NORTH as usize].target.0);
    assert_eq!(room(road_17).name, "The Old Trade Road");
    assert_eq!(
        room(road_17).exits[SOUTH as usize].target,
        RoomId(north.room.0),
        "and back"
    );
    // the royal army squad is the middle room's: four at the most, a kill holding the next back 5 minutes
    let squad = |k: RoomKey| {
        let r = room(k);
        (r.minlevel, r.maxlevel, r.maxmonsters, r.regendelay)
    };
    assert_eq!(squad(middle), (0, 0, 4, 5));
    assert_ne!(squad(south).2, 4, "no squad at the ends");
    assert_ne!(squad(north).2, 4, "no squad at the ends");
    lua::stop();
}

#[test]
fn the_royal_army_guards_the_bridge() {
    let mut w = world();
    let guard = |w: &World, name: &str| {
        w.monsters
            .values()
            .find(|m| m.name == name)
            .unwrap_or_else(|| panic!("{name} is defined"))
            .clone()
    };
    for (name, stats) in [
        ("royal army soldier", (46, 15, 1, 35)),
        ("royal army archer", (46, 15, 1, 35)),
        ("royal army engineer", (30, 10, 1, 22)),
    ] {
        let m = guard(&w, name);
        assert_eq!(m.montype, MonsterType::Guard, "{name}: a stock Guard");
        assert_eq!(m.alignment, Alignment::LawfulGood, "{name}");
        assert_eq!(m.genindex, 0, "{name}: in no stock Guard room's band");
        // a soldier and an archer are an orc sentry's equal, the engineer an orc rogue's
        assert_eq!((m.maxhp, m.ac, m.dr, m.exp), stats, "{name}");
    }
    assert_ne!(
        guard(&w, "royal army engineer").talktext.0,
        0,
        "the engineer answers ASK"
    );
    // the archer's lines are a bow's
    let archer = guard(&w, "royal army archer");
    let hit = &w.messages[&archer.attacks[0].hitmsg];
    assert_eq!(hit.msgs[0], "%s fires an arrow into you for %d damage!");
    // a player on the bridge: the squad of three comes on the next round
    let key = bridge_rooms(&w)[1];
    let ayla = enter(&mut w, "Ayla", GATE.room.0, MessageLevel::Low);
    set_user_location(&mut w, ayla, key, true);
    rooms::tick(&mut w);
    let engineer = guard(&w, "royal army engineer").number;
    let kinds = [
        guard(&w, "royal army soldier").number,
        guard(&w, "royal army archer").number,
        guard(&w, "royal army witchunter").number,
    ];
    let squad: Vec<_> = w.room_state[&key]
        .monsters
        .iter()
        .filter(|m| m.0 != 0)
        .map(|m| w.active_monsters.peek(*m).unwrap().knownnum)
        .collect();
    assert_eq!(squad.len(), 3, "{squad:?}");
    assert_eq!(
        squad.iter().filter(|k| **k == engineer).count(),
        1,
        "always one engineer: {squad:?}"
    );
    assert!(
        squad
            .iter()
            .filter(|k| **k != engineer)
            .all(|k| kinds.contains(k)),
        "the rest soldiers, archers and witchunters: {squad:?}"
    );
    lua::stop();
}

/// A player standing in the middle of the Western Bridge, and its key.
fn on_the_bridge(w: &mut World, name: &str) -> (SessionId, RoomKey) {
    let key = bridge_rooms(w)[1];
    let id = enter(w, name, GATE.room.0, MessageLevel::Low);
    set_user_location(w, id, key, true);
    lines(w, id);
    (id, key)
}

#[test]
fn jump_east_or_west_lands_in_the_silver_river_by_weight() {
    let mut w = world();
    let mut landed = std::collections::BTreeMap::<u32, u32>::new();
    let (id, bridge) = on_the_bridge(&mut w, "Ayla");
    for i in 0..200 {
        set_user_location(&mut w, id, bridge, true);
        lines(&mut w, id);
        let way = if i % 2 == 0 { "jump east" } else { "jump w" };
        execute_input(&mut w, id, way, false);
        let seen = lines(&mut w, id).join(" ");
        assert!(seen.contains("leap into the Silver River"), "{way}: {seen}");
        let at = at(&w, id);
        assert_eq!(at.map.0, 1, "{way}: into the river on map 1");
        let east = [2377, 2378].contains(&at.room.0);
        let west = [2381, 2370].contains(&at.room.0);
        assert!(if i % 2 == 0 { east } else { west }, "{way}: {at:?}");
        *landed.entry(at.room.0).or_default() += 1;
    }
    // 100 jumps each way: every landing is reached, the heavier one more often
    for room in RIVER {
        assert!(landed.get(&room).copied().unwrap_or(0) > 15, "{landed:?}");
    }
    assert!(landed[&2378] > landed[&2377], "east: 60 to 40 {landed:?}");
    assert!(landed[&2381] > landed[&2370], "west: 60 to 40 {landed:?}");
    lua::stop();
}

#[test]
fn jump_only_works_on_the_bridge() {
    let mut w = world();
    let (id, bridge) = on_the_bridge(&mut w, "Ayla");
    // no way given: the command says which ways there are, and nobody moves
    execute_input(&mut w, id, "jump", false);
    let seen = lines(&mut w, id).join(" ");
    assert!(seen.contains("Jump which way? East or west"), "{seen}");
    assert_eq!(at(&w, id), bridge);
    execute_input(&mut w, id, "jump north", false);
    assert!(lines(&mut w, id).join(" ").contains("Jump which way?"));
    assert_eq!(at(&w, id), bridge);
    // from either end of the bridge too, into the river
    for end in [bridge_rooms(&w)[0], bridge_rooms(&w)[2]] {
        set_user_location(&mut w, id, end, true);
        lines(&mut w, id);
        execute_input(&mut w, id, "jump east", false);
        let landed = at(&w, id);
        assert!(
            landed.map.0 == 1 && [2377, 2378].contains(&landed.room.0),
            "{landed:?}"
        );
    }
    // off the bridge, the line isn't the bridge's: the player stays where they are
    let other = enter(&mut w, "Bryn", GATE.room.0, MessageLevel::Low);
    lines(&mut w, other);
    execute_input(&mut w, other, "jump east", false);
    let seen = lines(&mut w, other).join(" ");
    assert!(!seen.contains("Silver River"), "{seen}");
    assert_eq!(at(&w, other), GATE);
    lua::stop();
}

#[test]
fn the_bridge_sees_a_jump_and_the_river_a_landing() {
    let mut w = world();
    let (jumper, bridge) = on_the_bridge(&mut w, "Ayla");
    let (watcher, _) = on_the_bridge(&mut w, "Bryn");
    lines(&mut w, jumper);
    execute_input(&mut w, jumper, "jump west", false);
    let seen = lines(&mut w, watcher).join(" ");
    assert!(
        seen.contains("Ayla climbs the west railing and leaps into the river!"),
        "{seen}"
    );
    assert_ne!(at(&w, jumper), bridge);
    lua::stop();
}

/// A room of the road's map by its name in the pack: `warmage_camp`, `hidden_trail_1`.
pub fn named(name: &str) -> RoomKey {
    let sm: Table = lua::host().unwrap().global("sm").unwrap();
    let id: Table = sm.get("id").unwrap();
    let room: Function = id.get("room").unwrap();
    let n: i64 = room.call((format!("old_trade_road:{name}"), 18)).unwrap();
    RoomKey::new(18, n as u32)
}

#[test]
fn go_trail_leads_off_room_6_down_a_warded_trail_to_the_hidden_camp() {
    let mut w = world();
    let room_6 = RoomKey::new(18, 6);
    let desc = w.room(room_6).unwrap().desc.join(" ");
    assert!(
        desc.contains("You almost miss an old game trail heading to the southwest"),
        "the addendum hints at it: {desc}"
    );
    assert!(
        desc.contains("The road runs into the distance to the southeast, and the north."),
        "the exits sentence leaves the trail out: {desc}"
    );
    let id = enter(&mut w, "Ayla", GATE.room.0, MessageLevel::Low);
    set_user_location(&mut w, id, room_6, true);
    lines(&mut w, id);
    assert!(
        !move_user(&mut w, id, SOUTHWEST, 0),
        "southwest isn't a way"
    );
    execute_input(&mut w, id, "go trail", false);
    assert_eq!(at(&w, id), named("hidden_trail_1"));
    let seen = lines(&mut w, id).join(" ");
    assert!(
        seen.contains("You slip off the road and onto a narrow game trail"),
        "{seen}"
    );
    let trail = w.room(named("hidden_trail_1")).unwrap();
    assert_eq!(trail.name, "Hidden Game Trail");
    assert!(
        trail
            .desc
            .join(" ")
            .contains("feel the wards crackling in the air"),
        "{:?}",
        trail.desc
    );
    // SW, W, then W into the camp
    for (dir, to) in [
        (SOUTHWEST, "hidden_trail_2"),
        (WEST, "hidden_trail_3"),
        (WEST, "warmage_camp"),
    ] {
        assert!(move_user(&mut w, id, dir, 0), "on to {to}");
        assert_eq!(at(&w, id), named(to));
    }
    assert_eq!(
        w.room(named("warmage_camp")).unwrap().name,
        "Hidden Warmage Camp"
    );
    for (dir, back, tent, name) in [
        (SOUTH, NORTH, "medical_tent", "Medical Tent"),
        (WEST, EAST, "command_tent", "Command Tent"),
    ] {
        assert!(move_user(&mut w, id, dir, 0));
        assert_eq!(at(&w, id), named(tent));
        assert_eq!(w.room(named(tent)).unwrap().name, name);
        assert!(move_user(&mut w, id, back, 0));
    }
    // and the way back to the road is plain
    set_user_location(&mut w, id, named("hidden_trail_1"), true);
    assert!(move_user(&mut w, id, NORTHEAST, 0));
    assert_eq!(at(&w, id), room_6);
    lua::stop();
}

#[test]
fn read_map_in_the_command_tent_tells_of_the_army_and_the_bridge() {
    let mut w = world();
    let tent = named("command_tent");
    let id = enter(&mut w, "Ayla", GATE.room.0, MessageLevel::Low);
    set_user_location(&mut w, id, tent, true);
    lines(&mut w, id);
    execute_input(&mut w, id, "read map", false);
    assert_eq!(at(&w, id), tent, "nobody moves");
    let seen = lines(&mut w, id).join(" ");
    assert!(
        seen.contains("detachment of the royal army encamped"),
        "{seen}"
    );
    assert!(seen.contains("a big red X"), "{seen}");
    lua::stop();
}

#[test]
fn janus_and_the_tired_priest_keep_their_tents_and_answer() {
    let mut w = world();
    let npc = |w: &World, name: &str| {
        w.monsters
            .values()
            .find(|m| m.name == name)
            .unwrap_or_else(|| panic!("{name} is defined"))
            .clone()
    };
    for name in ["Captain Janus", "tired priest"] {
        let m = npc(&w, name);
        assert_eq!(m.alignment, Alignment::LawfulGood, "{name}");
        assert_eq!(m.montype, MonsterType::Npc, "{name}: an NPC, not a Guard");
        assert_eq!(m.genindex, 0, "{name}: in no stock room's band");
        assert_ne!(m.talktext.0, 0, "{name} answers ASK");
    }
    // killable, for modest treasure: a purse and one small chance at an item each
    for (name, exp, silver, gold, item, pct) in [
        ("Captain Janus", 700, 10, 5, 295, 1),
        ("tired priest", 400, 3, 4, 223, 20),
    ] {
        let m = npc(&w, name);
        assert_eq!(m.exp, exp, "{name}");
        assert_eq!(
            (m.cash.silver, m.cash.gold, m.cash.platinum),
            (silver, gold, 0),
            "{name}"
        );
        let carried: Vec<_> = m
            .items
            .iter()
            .filter(|i| i.item.0 != 0)
            .map(|i| (i.item.0, i.pct))
            .collect();
        assert_eq!(carried, [(item, pct)], "{name}");
    }
    for (who, tent, name, greet, ask, answer) in [
        (
            "Ayla",
            "command_tent",
            "Captain Janus",
            "greet janus",
            "ask janus about the black horse",
            "far greater DANGER",
        ),
        (
            "Bryn",
            "medical_tent",
            "tired priest",
            "greet priest",
            "ask priest poison",
            "WRANGLING giant poisonous toads",
        ),
    ] {
        let key = named(tent);
        let id = enter(&mut w, who, GATE.room.0, MessageLevel::Low);
        set_user_location(&mut w, id, key, true);
        lines(&mut w, id);
        rooms::tick(&mut w);
        let kinds: Vec<_> = w.room_state[&key]
            .monsters
            .iter()
            .filter(|m| m.0 != 0)
            .map(|m| w.active_monsters.peek(*m).unwrap().knownnum)
            .collect();
        assert_eq!(kinds, [npc(&w, name).number], "{tent} holds {name}, alone");
        // the arrival line: with no name list the game gives where they came from first
        let seen = lines(&mut w, id).join("\n");
        let arrives = if name == "Captain Janus" {
            ", Captain Janus strides in, a sheaf of dispatches under his arm."
        } else {
            ", tired priest shuffles in, wiping his hands on his robe."
        };
        assert!(seen.contains(arrives), "{name}: {seen}");
        lines(&mut w, id);
        execute_input(&mut w, id, greet, false);
        let seen = lines(&mut w, id).join(" ");
        assert!(
            seen.contains("ENEMIES") || seen.contains("POISON"),
            "{greet}: {seen}"
        );
        execute_input(&mut w, id, ask, false);
        let seen = lines(&mut w, id).join(" ");
        assert!(seen.contains(answer), "{ask}: {seen}");
    }
    lua::stop();
}

/// Kills a wild dog (stock monster 50) at the gate, with `by` as its killer.
fn kill_a_dog(w: &mut World, by: SessionId, n: u16) {
    kill_one(w, by, silvermere_types::ids::MonsterNo(50), n);
}

/// Spawns a `kind` at the gate as active monster `n` and kills it, with `by` as its killer.
fn kill_one(w: &mut World, by: SessionId, kind: silvermere_types::ids::MonsterNo, n: u16) {
    let mon = combat_flow::spawn(w, kind, GATE.room.0, n);
    kill(w, by, mon);
}

pub fn kill(w: &mut World, by: SessionId, mon: silvermere_types::ids::ActiveMonsterId) {
    if let Some(m) = w.active_monsters.peek_mut(mon) {
        m.hp = 0;
    }
    silvermere_engine::combat::kill_monster::check_kill_monster(w, mon, Some(by));
}

/// The goblin tribesman's monster number.
fn goblin(w: &World) -> silvermere_types::ids::MonsterNo {
    w.monsters
        .values()
        .find(|m| m.name == "goblin tribesman" && m.montype == MonsterType::Wanderer)
        .unwrap()
        .number
}

#[test]
fn old_fordes_test_quest_is_taken_tracked_and_handed_in() {
    let mut w = world();
    let forde = w
        .monsters
        .values()
        .find(|m| m.name == "Old Forde")
        .expect("monsters/old_forde.lua defines him")
        .clone();
    assert_eq!(forde.alignment, Alignment::LawfulGood);
    assert_eq!(forde.montype, MonsterType::Npc);
    let camp = named("warmage_camp");
    // a player with an account (the quest's rows are kept by character)
    let id = combat_flow::kang(&mut w, "Ayla", MessageLevel::Low);
    // the character's rows, as a login loads them
    let account = w.session(id).unwrap().account.as_ref().unwrap().id;
    w.pack_stores.load_character(account, Vec::new());
    set_user_location(&mut w, id, camp, true);
    lines(&mut w, id);
    rooms::tick(&mut w);
    // his arrival line: with no name list the game gives where he came from first
    let seen = lines(&mut w, id).join("\n");
    assert!(
        seen.contains(", Old Forde hobbles in and settles onto an upturned crate."),
        "{seen}"
    );
    let kinds: Vec<_> = w.room_state[&camp]
        .monsters
        .iter()
        .filter(|m| m.0 != 0)
        .map(|m| w.active_monsters.peek(*m).unwrap().knownnum)
        .collect();
    assert_eq!(kinds, [forde.number], "he sits at the camp's edge, alone");
    let say = |w: &mut World, line: &str| {
        lines(w, id);
        execute_input(w, id, line, false);
        lines(w, id).join("\n")
    };
    let seen = say(&mut w, "greet forde");
    assert!(seen.contains("Got a TEST for you"), "{seen}");
    let seen = say(&mut w, "ask forde dogs");
    assert!(seen.contains("Ask me about the TEST first"), "{seen}");
    assert!(say(&mut w, "quests").contains("You have no quests in progress."));
    // accept
    let seen = say(&mut w, "ask forde test");
    assert!(
        seen.contains("Help me test this quest! Go kill two wild dogs for me and come back."),
        "{seen}"
    );
    assert!(
        seen.contains("Quest started: Old Forde's test quest"),
        "{seen}"
    );
    let seen = say(&mut w, "quests");
    assert!(seen.contains("Old Forde's test quest"), "{seen}");
    assert!(seen.contains("Kill two wild dogs: 0/2"), "{seen}");
    // track: each dog counts, and Forde isn't satisfied until both are dead
    set_user_location(&mut w, id, GATE, true);
    lines(&mut w, id);
    kill_a_dog(&mut w, id, 9001);
    let seen = lines(&mut w, id).join("\n");
    assert!(seen.contains("Kill two wild dogs: 1/2"), "{seen}");
    set_user_location(&mut w, id, camp, true);
    assert!(say(&mut w, "quests").contains("Kill two wild dogs: 1/2"));
    let seen = say(&mut w, "ask forde dogs");
    assert!(
        seen.contains("Why are we still talking? That quest ain't gunna complete itself!"),
        "{seen}"
    );
    set_user_location(&mut w, id, GATE, true);
    lines(&mut w, id);
    kill_a_dog(&mut w, id, 9002);
    let seen = lines(&mut w, id).join("\n");
    assert!(seen.contains("Kill two wild dogs: done"), "{seen}");
    set_user_location(&mut w, id, camp, true);
    assert!(say(&mut w, "quests").contains("Kill two wild dogs: 2/2"));
    // complete: handed in, paid 5 gold and 250 experience, and off the list
    let purse = |w: &World| {
        let p = w.session(id).unwrap().player().unwrap();
        (p.coins.gold, p.exp)
    };
    let (gold, exp) = purse(&w);
    let seen = say(&mut w, "ask forde dogs");
    assert!(seen.contains("Well damn! Ya did it!"), "{seen}");
    assert!(
        seen.contains("Quest complete: Old Forde's test quest"),
        "{seen}"
    );
    assert!(seen.contains("Old Forde presses 5 gold on you."), "{seen}");
    assert!(seen.contains("You gain 250 experience"), "{seen}");
    assert_eq!(purse(&w), (gold + 5, exp + 250));
    assert!(seen.contains("Old Forde hands you a "), "{seen}");
    let carries = |w: &World, n: i32| {
        let p = w.session(id).unwrap().player().unwrap();
        p.items.iter().filter(|i| i.0 == n).count()
    };
    assert_eq!(carries(&w, 68), 1, "the stock dagger");
    assert!(seen.contains("Ask me about the GOBLIN"), "{seen}");
    let seen = say(&mut w, "quests");
    assert!(seen.contains("You have no quests in progress."), "{seen}");
    assert!(!seen.contains("wild dogs"), "{seen}");
    let seen = say(&mut w, "ask forde dogs");
    assert!(seen.contains("Ya already did it"), "{seen}");
    // the follow-up: the goblin
    let seen = say(&mut w, "ask forde goblin");
    assert!(seen.contains("Kill me one of them tribesmen"), "{seen}");
    assert!(seen.contains("Quest started: Old Forde's goblin"), "{seen}");
    assert!(say(&mut w, "quests").contains("Kill a goblin tribesman: 0/1"));
    let seen = say(&mut w, "ask forde goblin");
    assert!(
        !seen.contains("Quest complete"),
        "not before the kill: {seen}"
    );
    set_user_location(&mut w, id, GATE, true);
    lines(&mut w, id);
    let kind = goblin(&w);
    kill_one(&mut w, id, kind, 9003);
    set_user_location(&mut w, id, camp, true);
    let (gold, exp) = purse(&w);
    let seen = say(&mut w, "ask forde goblin");
    assert!(
        seen.contains("Quest complete: Old Forde's goblin."),
        "{seen}"
    );
    assert!(seen.contains("Old Forde presses 50 gold on you."), "{seen}");
    assert!(seen.contains("You gain 2500 experience"), "{seen}");
    assert_eq!(purse(&w), (gold + 50, exp + 2500));
    assert!(say(&mut w, "ask forde goblin").contains("Ya already did it"));
    assert!(say(&mut w, "quests").contains("You have no quests in progress."));
    lua::stop();
}

/// The follow-up isn't offered before the test quest is done.
#[test]
fn old_fordes_goblin_waits_for_the_dogs() {
    let mut w = world();
    let camp = named("warmage_camp");
    let id = combat_flow::kang(&mut w, "Ayla", MessageLevel::Low);
    let account = w.session(id).unwrap().account.as_ref().unwrap().id;
    w.pack_stores.load_character(account, Vec::new());
    set_user_location(&mut w, id, camp, true);
    rooms::tick(&mut w);
    lines(&mut w, id);
    execute_input(&mut w, id, "ask forde goblin", false);
    let seen = lines(&mut w, id).join("\n");
    assert!(
        seen.contains("One thing at a time. Ask me about the TEST first."),
        "{seen}"
    );
    execute_input(&mut w, id, "quests", false);
    let seen = lines(&mut w, id).join("\n");
    assert!(seen.contains("You have no quests in progress."), "{seen}");
    lua::stop();
}

#[test]
fn the_cane_toad_has_a_lair_and_spawns_now_and_then_on_the_road() {
    let w = world();
    let toad = w
        .monsters
        .values()
        .find(|m| m.name == "giant cane toad")
        .expect("monsters/giant_cane_toad.lua defines it")
        .clone();
    // an orc sentry's equal, with one heavy bite a round
    assert_eq!(
        (toad.level, toad.maxhp, toad.ac, toad.dr, toad.exp),
        (1, 46, 15, 1, 35)
    );
    assert_eq!((toad.attacks[0].min, toad.attacks[0].max), (6, 16));
    assert_eq!(toad.attacks[0].energy, 1000);
    let room = |k: RoomKey| w.room(k).unwrap().clone();
    let lair = room(RoomKey::new(18, 12));
    assert_eq!(
        (lair.room_type, lair.genmonster),
        (RoomType::Lair, toad.number)
    );
    // the road spawns genindex 4, the toad's and the goblin's, one at a time
    let goblin = w
        .monsters
        .values()
        .find(|m| m.name == "goblin tribesman" && m.montype == MonsterType::Wanderer)
        .unwrap();
    assert_eq!((toad.montype, toad.genindex), (MonsterType::Wanderer, 4));
    assert_eq!(
        (goblin.montype, goblin.genindex),
        (MonsterType::Wanderer, 4)
    );
    let band = |r: &silvermere_types::records::Room| {
        (
            r.mongroup,
            r.minlevel,
            r.maxlevel,
            r.maxmonsters,
            r.regendelay,
        )
    };
    // (13, before the bridge, is a lair of its own: the poison toad and the hexer)
    for n in [3, 5, 6, 17, 30] {
        assert_eq!(
            band(&room(RoomKey::new(18, n))),
            (1, 4, 4, 1, 10),
            "road room {n}"
        );
    }
    // but not on the bridge, on the trail or in the camp (whose only spawns are its NPCs:
    // Old Forde at its edge, the tents' priest and captain)
    let [south, _, north] = bridge_rooms(&w);
    for k in [south, north] {
        assert_eq!(
            (room(k).minlevel, room(k).maxlevel),
            (0, 0),
            "bridge end {k:?}"
        );
    }
    for name in ["hidden_trail_1", "hidden_trail_3"] {
        let r = room(named(name));
        assert_eq!((r.mongroup, r.maxlevel), (0, 0), "{name} spawns nothing");
    }
    let camp = room(named("warmage_camp"));
    assert_eq!(camp.maxlevel, 0, "no random spawns in the camp");
    lua::stop();
}

/// An item of the pack by its name: `black_horse_emblem`.
fn item_named(name: &str) -> i32 {
    let sm: Table = lua::host().unwrap().global("sm").unwrap();
    let id: Table = sm.get("id").unwrap();
    let item: Function = id.get("item").unwrap();
    let n: i64 = item.call(format!("old_trade_road:{name}")).unwrap();
    n as i32
}

/// Sets janus_emblems.lua's drop chance, in percent.
fn emblem_drop_pct(pct: i64) {
    let sm: Table = lua::host().unwrap().global("sm").unwrap();
    let require: Function = sm.get("require").unwrap();
    let m: Table = require.call("packs.old_trade_road.janus_emblems").unwrap();
    m.set("DROP_PCT", pct).unwrap();
}

/// A wild dog as active monster `n`, generated in `from` and standing in `at` now.
fn dog_from(
    w: &mut World,
    n: u16,
    from: RoomKey,
    at: RoomKey,
) -> silvermere_types::ids::ActiveMonsterId {
    let dog = combat_flow::spawn(w, silvermere_types::ids::MonsterNo(50), GATE.room.0, n);
    // the fixture places it at the gate: it isn't there
    for slot in w.room_state.get_mut(&GATE).unwrap().monsters.iter_mut() {
        if *slot == dog {
            *slot = silvermere_types::ids::ActiveMonsterId(0);
        }
    }
    let m = w.active_monsters.peek_mut(dog).unwrap();
    m.map = at.map;
    m.room = at.room;
    m.genroom = from.room;
    assert_eq!(
        from.map, at.map,
        "a monster stays on the map it was generated on"
    );
    dog
}

fn floor_count(w: &World, room: RoomKey, item: i32) -> usize {
    w.room_state[&room]
        .items
        .iter()
        .filter(|i| i.item.0 == item)
        .count()
}

#[test]
fn black_horse_emblems_drop_only_from_the_orc_holes_own_monsters() {
    let mut w = world();
    let emblem = item_named("black_horse_emblem");
    assert_eq!(
        w.items[&silvermere_types::ids::ItemNo(emblem)].name,
        "black horse emblem"
    );
    let id = combat_flow::kang(&mut w, "Ayla", MessageLevel::Low);
    let hole = named("orc_hole_1");
    let road = named("trade_road_33");
    emblem_drop_pct(100);
    // generated in the hole, killed after it wandered out onto the road: it drops one
    let dog = dog_from(&mut w, 9101, hole, road);
    kill(&mut w, id, dog);
    assert_eq!(floor_count(&w, road, emblem), 1);
    // generated on the road, killed in the hole: nothing, as a slum orc in the slums
    let dog = dog_from(&mut w, 9102, road, hole);
    kill(&mut w, id, dog);
    assert_eq!(floor_count(&w, hole, emblem), 0);
    // the tribes' own drop one wherever they die: here, on the bridge
    let bridge = named("trade_road_17");
    let orc = w
        .monsters
        .values()
        .find(|m| m.name == "orc warrior")
        .unwrap()
        .number;
    let orc = combat_flow::spawn(&mut w, orc, GATE.room.0, 9150);
    crate::old_trade_road_bull_yard::place(&mut w, orc, bridge);
    kill(&mut w, id, orc);
    assert_eq!(floor_count(&w, bridge, emblem), 1);
    // at the stock 10%, not every kill (all 20 dropping is a 1 in 10^20 chance)
    emblem_drop_pct(10);
    for n in 0..20 {
        let dog = dog_from(&mut w, 9200 + n, hole, hole);
        kill(&mut w, id, dog);
    }
    assert!(floor_count(&w, hole, emblem) < 20);
    lua::stop();
}

#[test]
fn turn_in_emblems_pays_janus_bounty_all_at_once() {
    let mut w = world();
    let emblem = silvermere_types::ids::ItemNo(item_named("black_horse_emblem"));
    let tent = named("command_tent");
    let id = combat_flow::kang(&mut w, "Ayla", MessageLevel::Low);
    let account = w.session(id).unwrap().account.as_ref().unwrap().id;
    w.pack_stores.load_character(account, Vec::new());
    set_user_location(&mut w, id, tent, true);
    rooms::tick(&mut w);
    let say = |w: &mut World, line: &str| {
        lines(w, id);
        execute_input(w, id, line, false);
        lines(w, id).join("\n")
    };
    let seen = say(&mut w, "ask janus horse");
    assert!(seen.contains("EMBLEM"), "{seen}");
    let seen = say(&mut w, "turn in emblems");
    assert!(seen.contains("You've no emblems on you"), "{seen}");
    let seen = say(&mut w, "ask janus emblems");
    assert!(seen.contains("ten silver apiece"), "{seen}");
    assert!(
        seen.contains("Quest started: Captain Janus's black horse emblems"),
        "{seen}"
    );
    assert!(say(&mut w, "quests").contains("Captain Janus's black horse emblems"));
    let count = |w: &World| {
        let p = w.session(id).unwrap().player().unwrap();
        p.items.iter().filter(|i| **i == emblem).count()
    };
    let gold = |w: &World| w.session(id).unwrap().player().unwrap().coins.gold;
    // the fixture's character has no carrying capacity worked out: give them some
    w.session_mut(id)
        .unwrap()
        .character
        .as_mut()
        .unwrap()
        .maxwgt = 2000;
    for _ in 0..3 {
        assert!(silvermere_engine::items::inventory::add_item_to_inventory(
            &mut w, id, emblem, -2
        ));
    }
    // not outside the tent: the line isn't Janus's there
    set_user_location(&mut w, id, named("warmage_camp"), true);
    say(&mut w, "turn in emblems");
    assert_eq!(count(&w), 3);
    set_user_location(&mut w, id, tent, true);
    let before = gold(&w);
    let seen = say(&mut w, "turn in emblems");
    assert!(
        seen.contains("You hand Captain Janus 3 black horse emblems."),
        "{seen}"
    );
    assert!(seen.contains("Janus counts out 3 gold"), "{seen}");
    assert_eq!(count(&w), 0);
    assert_eq!(gold(&w), before + 3, "10 silver, a gold crown, each");
    // again and again: the bounty stands
    assert!(silvermere_engine::items::inventory::add_item_to_inventory(
        &mut w, id, emblem, -2
    ));
    let seen = say(&mut w, "turn in emblem");
    assert!(
        seen.contains("You hand Captain Janus 1 black horse emblem."),
        "{seen}"
    );
    assert_eq!(gold(&w), before + 4);
    assert!(say(&mut w, "quests").contains("Captain Janus's black horse emblems"));
    lua::stop();
}

/// The room before the bridge (18/13), where the road's first casting monsters keep.
const BEFORE_BRIDGE: RoomKey = RoomKey::new(18, 13);

/// The road's and the farm's monster of a name. The corn maze has goblins of its own by the same
/// names, in its own group: maze.rs finds those.
pub fn known(w: &World, name: &str) -> silvermere_types::records::KnownMonster {
    w.monsters
        .values()
        .find(|m| m.name == name && m.montype != MonsterType::Group30)
        .unwrap_or_else(|| panic!("{name} is defined"))
        .clone()
}

/// The active monster of `name` in `key`.
pub fn monster_in(w: &World, key: RoomKey, name: &str) -> silvermere_types::ids::ActiveMonsterId {
    let k = known(w, name).number;
    *w.room_state[&key]
        .monsters
        .iter()
        .find(|m| m.0 != 0 && w.active_monsters.peek(**m).is_some_and(|a| a.knownnum == k))
        .unwrap_or_else(|| panic!("no {name} in {key:?}"))
}

#[test]
fn a_giant_poison_toad_and_a_goblin_hexer_keep_the_room_before_the_bridge() {
    let mut w = world();
    // the venom: a Monster school spell of the Poison element, longer than its 6 rounds
    let venom = w
        .spells
        .values()
        .find(|s| s.name == "toad venom")
        .expect("the toad venom is defined")
        .clone();
    assert_eq!(
        (venom.magery, venom.magelvl),
        (silvermere_types::enums::Magery::Monster, 0)
    );
    assert_eq!(venom.element, silvermere_types::enums::Element::Poison);
    assert_eq!(venom.duration, 16);
    // the toad's bite carries it; the hexer casts magic missile a quarter of the time
    let toad = known(&w, "giant poison toad");
    assert_eq!(toad.attacks[0].hitspell, venom.number);
    let hexer = known(&w, "goblin hexer");
    assert_eq!(
        (hexer.spells[0].spell.0, hexer.spells[0].pct),
        (1, 25),
        "magic missile, 25%"
    );
    // a player before the bridge: one of each, and a kill holds the next back 4 minutes
    assert_eq!(w.room(BEFORE_BRIDGE).unwrap().regendelay, 4);
    let ayla = enter(&mut w, "Ayla", GATE.room.0, MessageLevel::Low);
    set_user_location(&mut w, ayla, BEFORE_BRIDGE, true);
    rooms::tick(&mut w);
    monster_in(&w, BEFORE_BRIDGE, "giant poison toad");
    monster_in(&w, BEFORE_BRIDGE, "goblin hexer");
    lua::stop();
}

#[test]
fn the_toad_venom_poisons_a_tenth_of_bites_ticks_and_wears_off() {
    use silvermere_engine::combat::monster_cast;
    use silvermere_script::Tier;
    use silvermere_script::mlua::IntoLuaMulti;

    let mut w = world();
    let venom = w
        .spells
        .values()
        .find(|s| s.name == "toad venom")
        .unwrap()
        .number;
    let ayla = enter(&mut w, "Ayla", GATE.room.0, MessageLevel::Low);
    set_user_location(&mut w, ayla, BEFORE_BRIDGE, true);
    rooms::tick(&mut w);
    let toad = monster_in(&w, BEFORE_BRIDGE, "giant poison toad");
    let me = |w: &World| w.session(ayla).unwrap().player().unwrap().clone();
    let poisoned = |w: &World| me(w).spells.contains(&venom);
    let bite = |w: &mut World| {
        let p = w.session_mut(ayla).unwrap().character.as_mut().unwrap();
        (p.hp, p.maxhp, p.mr) = (500, 500, 0);
        if let Some(m) = w.active_monsters.peek_mut(toad) {
            m.energy = 1000;
        }
        monster_cast(w, toad, None, ayla, i32::from(venom.0));
    };
    // the bite's venom: most bites don't poison; one in ten or so does
    let mut tries = 0;
    while !poisoned(&w) {
        tries += 1;
        assert!(tries < 300, "300 bites and no venom");
        bite(&mut w);
    }
    lines(&mut w, ayla);

    // each round: 1 or 2 damage, until it's shaken off
    let round = |w: &mut World| {
        lua::fire(w, "round_tick", Tier::Event, |_, lua| {
            ().into_lua_multi(lua)
        });
    };
    let mut lasted = std::collections::BTreeSet::new();
    let mut seen = Vec::new();
    for _ in 0..60 {
        while !poisoned(&w) {
            bite(&mut w);
        }
        let mut dealt = Vec::new();
        while poisoned(&w) {
            let before = me(&w).hp;
            round(&mut w);
            dealt.push(before - me(&w).hp);
        }
        // damage every round, the one it ends in too
        assert!(dealt.iter().all(|d| [1, 2].contains(d)), "{dealt:?}");
        lasted.insert(dealt.len());
        seen.extend(lines(&mut w, ayla));
    }
    assert_eq!(lasted.last(), Some(&6), "{lasted:?}");
    for line in [
        "The toad venom burns in your veins for",
        "The toad venom wears off.",
        "You shake off the toad venom.",
    ] {
        assert!(seen.iter().any(|l| l.contains(line)), "{line}: {seen:?}");
    }

    // a kang: racial Poison Immunity keeps the venom off
    let race = me(&w).race;
    w.races.get_mut(&race).unwrap().abilities[0] =
        (silvermere_types::enums::Ability::PoisonImmune, 100);
    for _ in 0..300 {
        bite(&mut w);
    }
    assert!(!poisoned(&w), "a poison-immune player took the venom");
    lua::stop();
}

/// The road's step `n`, on its own map.
fn step(n: u32) -> RoomKey {
    RoomKey::new(18, n)
}

#[test]
fn the_road_runs_33_steps_from_the_gate_and_back() {
    const PATH: [i16; 33] = [
        WEST, WEST, WEST, WEST, WEST, NORTHWEST, NORTH, NORTH, NORTHWEST, NORTHWEST, WEST,
        NORTHWEST, NORTH, NORTH, NORTH, NORTH, NORTH, NORTH, NORTH, NORTH, NORTHWEST, WEST, WEST,
        WEST, NORTHWEST, NORTH, NORTH, NORTH, WEST, WEST, WEST, NORTHWEST, NORTHWEST,
    ];
    let back = |d: i16| match d {
        WEST => EAST,
        NORTH => SOUTH,
        _ => SOUTHEAST,
    };
    let mut w = world();
    let id = enter(&mut w, "Ayla", GATE.room.0, MessageLevel::Low);
    for (i, dir) in PATH.into_iter().enumerate() {
        assert!(move_user(&mut w, id, dir, 0), "step {}", i + 1);
        assert_eq!(at(&w, id), step(i as u32 + 1));
    }
    for dir in PATH.into_iter().rev() {
        assert!(move_user(&mut w, id, back(dir), 0), "{:?}", at(&w, id));
    }
    assert_eq!(at(&w, id), GATE);
    lua::stop();
}

#[test]
fn the_roads_descriptions_hint_at_what_is_near() {
    let w = world();
    for (n, hint) in [
        (2, "Flies swarm"),
        (4, "Dead bushes are stacked"),
        (6, "an old game trail"),
        (7, "a low stringed instrument"),
        (9, "a low stringed instrument"),
        (21, "a low stringed instrument"),
        (23, "a low stringed instrument"),
    ] {
        let desc = w.room(step(n)).unwrap().desc.join(" ");
        assert!(desc.contains(hint), "step {n}: {desc}");
    }
    lua::stop();
}

#[test]
fn the_cicadas_and_the_lone_dog_have_their_lairs() {
    let w = world();
    let cicada = known(&w, "carniverous giant cicada");
    assert_eq!(
        (cicada.level, cicada.maxhp, cicada.ac, cicada.exp),
        (1, 32, 12, 25)
    );
    // the chances are kept as running totals: 80% and 20%
    let bites: Vec<_> = cicada.attacks[..2]
        .iter()
        .map(|a| (a.pct, a.min, a.max, a.energy))
        .collect();
    assert_eq!(bites, [(80, 1, 4, 400), (100, 4, 16, 800)], "bite, pounce");
    // step, what lives there, how many, minutes after a kill
    for (n, monster, most, delay) in [
        (8, cicada.number.0, 1, 1),
        (10, 50, 1, 2),
        (20, cicada.number.0, 2, 1),
        (22, cicada.number.0, 2, 1),
    ] {
        let r = w.room(step(n)).unwrap();
        assert_eq!(r.room_type, RoomType::Lair, "step {n}");
        assert_eq!(
            (r.genmonster.0, r.maxmonsters, r.regendelay),
            (monster, most, delay),
            "step {n}"
        );
    }
    lua::stop();
}
