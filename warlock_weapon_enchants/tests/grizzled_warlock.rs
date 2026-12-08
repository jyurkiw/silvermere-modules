//! The grizzled warlock (warlock_weapon_enchants/grizzled_warlock.lua): a shop of his own in
//! the Arena Entrance selling every enchant's scroll, and none left at Aiken.

use crate::wwe_world::{
    ACCRETION_BLADE, AIKEN, ARENA_ENTRANCE, ATHAME, FLAMETONGUE, GRIZZLED, PACK, SHINING_STRIKE,
    SHOCK_STRIKE, WYRMTONGUE, item, world_with,
};

use silvermere_engine::lua;
use silvermere_types::enums::RoomType;
use silvermere_types::flags::RoomFlags;

#[test]
fn the_grizzled_warlock_sells_every_enchant_in_the_arena_entrance() {
    let w = world_with(
        PACK,
        &[
            ("flametongue.lua", FLAMETONGUE),
            ("shock_strike.lua", SHOCK_STRIKE),
            ("shining_strike.lua", SHINING_STRIKE),
            ("athame.lua", ATHAME),
            ("accretion_blade.lua", ACCRETION_BLADE),
            ("wyrmtongue.lua", WYRMTONGUE),
            ("grizzled_warlock.lua", GRIZZLED),
        ],
        &[],
    );
    let room = w.room(ARENA_ENTRANCE).unwrap();
    assert_eq!(room.room_type, RoomType::Shop);
    assert_eq!(room.name, "Arena Entrance", "the name is kept");
    assert!(room.flags.contains(RoomFlags::PROTECTED), "a safe room");
    assert!(
        room.flags.contains(RoomFlags::PATROL),
        "its stock flag is kept"
    );
    assert!(room.desc[0].starts_with("Fighters pass through"));
    let shop = &w.shops[&room.shopnum];
    assert_eq!(shop.name, "The Grizzled Warlock");
    for name in [
        "flametongue",
        "shock strike",
        "shining strike",
        "athame",
        "accretion blade",
        "wyrmtongue",
    ] {
        let scroll = item(&w, &format!("scroll of {name}"));
        assert!(
            shop.stock.iter().any(|s| s.item == scroll),
            "the warlock sells {name}"
        );
        assert!(
            !w.shops[&AIKEN].stock.iter().any(|s| s.item == scroll),
            "Aiken doesn't sell {name}"
        );
    }
    lua::stop();
}
