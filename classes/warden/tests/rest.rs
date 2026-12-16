//! The Warden's companion at rest (warden/companion.lua): a pet beside its resting Warden
//! heals three times its own rate on each of the Warden's rest ticks.

use crate::combat_flow::{ARENA, RAT, kang, spawn};
use crate::warden_tame::{PACK, said, warden_and_rat, with_warden};

use silvermere_engine::cycles::fast::fast_update_character;
use silvermere_engine::lua;
use silvermere_engine::{SessionId, World};
use silvermere_types::enums::MessageLevel;
use silvermere_types::flags::PlayerStatus;
use silvermere_types::ids::ActiveMonsterId;

/// Devin, a level 5 Warden, with a pet giant rat at 10 of 40 hit points that heals 2 every
/// 30 seconds.
fn warden_and_hurt_pet() -> (World, SessionId, ActiveMonsterId) {
    let pack = PACK
        .replace("base_pct = 50", "base_pct = 100")
        .replace("max_pct = 90", "max_pct = 100");
    let mut w = with_warden(&pack);
    let (p, rat) = warden_and_rat(&mut w, 5);
    said(&mut w, p, "tame rat");
    let m = w.active_monsters.peek_mut(rat).unwrap();
    (m.maxhp, m.hp, m.hpregen) = (40, 10, 2);
    (w, p, rat)
}

fn rest(w: &mut World, p: SessionId, on: bool) {
    let c = w.session_mut(p).unwrap().character.as_mut().unwrap();
    c.status.set(PlayerStatus::RESTING, on);
}

/// `n` seconds of the fast cycle for `p` (one fast tick a second).
fn seconds(w: &mut World, p: SessionId, n: usize) {
    for _ in 0..n {
        fast_update_character(w, p);
    }
}

fn hp(w: &World, m: ActiveMonsterId) -> i16 {
    w.active_monsters.peek(m).unwrap().hp
}

#[test]
fn a_pet_heals_faster_while_its_warden_rests() {
    let (mut w, p, rat) = warden_and_hurt_pet();
    // awake: the fast cycle heals the pet nothing
    seconds(&mut w, p, 42);
    assert_eq!(hp(&w, rat), 10);
    // resting: 3 x 2 on each of two rest ticks
    rest(&mut w, p, true);
    seconds(&mut w, p, 42);
    assert_eq!(hp(&w, rat), 22);
    // never past its maximum
    seconds(&mut w, p, 21 * 5);
    assert_eq!(hp(&w, rat), 40);
    lua::stop();
}

#[test]
fn only_a_pet_beside_its_warden() {
    let (mut w, p, rat) = warden_and_hurt_pet();
    // the pet somewhere else
    w.active_monsters.peek_mut(rat).unwrap().room.0 = ARENA + 1;
    rest(&mut w, p, true);
    seconds(&mut w, p, 42);
    assert_eq!(hp(&w, rat), 10);
    lua::stop();
}

#[test]
fn others_resting_pets_are_untouched() {
    let (mut w, _p, _rat) = warden_and_hurt_pet();
    // a pet of a player who isn't a Warden
    let bors = kang(&mut w, "Bors", MessageLevel::High);
    let other = spawn(&mut w, RAT, ARENA, 2);
    silvermere_engine::monsters::owned::set_owner(&mut w, other, Some(bors));
    let m = w.active_monsters.peek_mut(other).unwrap();
    (m.maxhp, m.hp, m.hpregen) = (40, 10, 2);
    rest(&mut w, bors, true);
    seconds(&mut w, bors, 42);
    assert_eq!(hp(&w, other), 10);
    lua::stop();
}
