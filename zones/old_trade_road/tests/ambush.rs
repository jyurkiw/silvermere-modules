//! What a scripted ambush pays (ambush.lua), on the supply wagon's goblins.

use crate::old_trade_road::{GATE, kill, named};
use crate::old_trade_road_bull_yard::{monsters, name_of, player, put};
use crate::old_trade_road_raid::{ask, half_minutes, run};
use crate::old_trade_road_raid_city::{fight, silvermere};
use crate::old_trade_road_shrine::lines;

use silvermere_engine::{SessionId, World, lua};
use silvermere_types::ids::{ActiveMonsterId, RoomKey};
use silvermere_types::records::Coins;

/// The wagon on the road, with goblins getting up at the bushes and nobody but Ayla to see it.
fn ambushed() -> (World, SessionId, RoomKey) {
    let mut w = silvermere();
    let id = player(&mut w, "Ayla", GATE);
    half_minutes(&mut w, 1);
    run(&mut w, "assert(EVENTS.start('supply_wagon'))");
    half_minutes(&mut w, 4);
    run(
        &mut w,
        "EVENTS.running('supply_wagon').data.waiting = { bushes = true }",
    );
    let bushes = named("trade_road_4");
    while goblins(&w, bushes).is_empty() {
        half_minutes(&mut w, 1);
    }
    (w, id, bushes)
}

fn goblins(w: &World, room: RoomKey) -> Vec<ActiveMonsterId> {
    let mut here = monsters(w, room);
    here.retain(|&m| name_of(w, m).ends_with("goblin ambusher"));
    here
}

/// What `m` leaves on an empty floor when it dies carrying `cash`.
fn leaves(w: &mut World, id: SessionId, m: ActiveMonsterId, cash: Coins) -> Coins {
    let mon = w.active_monsters.peek_mut(m).unwrap();
    mon.cash = cash;
    let room = RoomKey::new(mon.map.0, mon.room.0);
    w.room_state.get_mut(&room).unwrap().coins = Coins::default();
    kill(w, id, m);
    w.room_state[&room].coins
}

const SOME: Coins = Coins {
    copper: 20,
    silver: 3,
    gold: 1,
    platinum: 0,
    runic: 0,
};
const SOME_PAID: Coins = Coins {
    copper: 60,
    silver: 9,
    gold: 5,
    platinum: 0,
    runic: 0,
};
const LEAST: Coins = Coins {
    copper: 0,
    silver: 0,
    gold: 2,
    platinum: 0,
    runic: 0,
};

#[test]
fn an_ambusher_pays_three_times_its_coins_and_two_gold() {
    let (mut w, id, bushes) = ambushed();
    put(&mut w, id, bushes);
    let out = goblins(&w, bushes);
    lines(&mut w, id);
    assert_eq!(leaves(&mut w, id, out[0], SOME), SOME_PAID);
    let said = lines(&mut w, id).join("\n");
    for line in [
        "1 gold drop",
        "4 gold drop",
        "3 silver drop",
        "6 silver drop",
    ] {
        assert!(said.contains(line), "{line}: {said}");
    }
    assert_eq!(leaves(&mut w, id, out[1], Coins::default()), LEAST);
    // one of the same kind that nobody sent out pays what it has
    run(
        &mut w,
        "local kinds = sm.require('packs.old_trade_road.wagon.wagon_monsters')
         local p = sm.players()[1]
         LONE = sm.room.spawn(p.map, p.room, { monster = kinds.AMBUSHER, no_delay = true, crowd = true }).id",
    );
    let lone: i32 = lua::host().unwrap().global("LONE").unwrap();
    assert_eq!(leaves(&mut w, id, ActiveMonsterId(lone), SOME), SOME);
    // and so does the driver
    let driver = monsters(&w, bushes)
        .into_iter()
        .find(|&m| name_of(&w, m).ends_with("wagon driver"))
        .unwrap();
    assert_eq!(leaves(&mut w, id, driver, SOME), SOME);
    lua::stop();
}

#[test]
fn they_pay_once_the_wagon_is_lost_too() {
    let (mut w, id, bushes) = ambushed();
    let cart = monsters(&w, bushes)
        .into_iter()
        .find(|&m| name_of(&w, m).ends_with("supply wagon"))
        .unwrap();
    kill(&mut w, id, cart);
    half_minutes(&mut w, 1);
    assert!(!ask::<bool>(
        &mut w,
        "EVENTS.running('supply_wagon') ~= nil"
    ));
    let out = goblins(&w, bushes);
    assert_eq!(leaves(&mut w, id, out[0], SOME), SOME_PAID);
    lua::stop();
}

#[test]
fn they_pay_after_a_restart() {
    let (mut w, _, bushes) = ambushed();
    half_minutes(&mut w, 1);
    let before = goblins(&w, bushes).len();
    lua::stop();
    // a pack's rooms don't keep their monsters
    for m in monsters(&w, bushes) {
        silvermere_engine::monsters::active::remove_active_monster(&mut w, m, false);
    }
    lua::start(&mut w).unwrap();
    let id = player(&mut w, "Bryn", bushes);
    half_minutes(&mut w, 1);
    let out = goblins(&w, bushes);
    assert_eq!(out.len(), before);
    assert_eq!(leaves(&mut w, id, out[0], SOME), SOME_PAID);
    lua::stop();
}

#[test]
fn killed_by_the_escort_with_nobody_there_they_pay_the_road() {
    let (mut w, _, bushes) = ambushed();
    let out = goblins(&w, bushes);
    w.room_state.get_mut(&bushes).unwrap().coins = Coins::default();
    for &m in &out {
        let mon = w.active_monsters.peek_mut(m).unwrap();
        (mon.hp, mon.cash) = (1, SOME);
    }
    for _ in 0..20 {
        if goblins(&w, bushes).is_empty() {
            break;
        }
        fight(&mut w, 1);
    }
    assert!(goblins(&w, bushes).is_empty(), "the escort wins");
    let n = out.len() as u32;
    let floor = w.room_state[&bushes].coins;
    // the wagon's own people carry nothing
    assert_eq!(
        (floor.gold, floor.silver, floor.copper),
        (5 * n, 9 * n, 60 * n)
    );
    lua::stop();
}
