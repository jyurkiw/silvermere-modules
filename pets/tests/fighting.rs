//! The pets pack's fighting (pets/pets.lua) on the combat_flow fixture: a pet attacks what its
//! owner attacks, else what attacks its owner, else what attacks it, and counts its kills.

use crate::combat_flow::{ARENA, KOBOLD, RAT, spawn};
use crate::pets_core::{PACK, call, owner_and_rat, with_pack};

use silvermere_engine::World;
use silvermere_engine::combat::attack::monster_round_on_monster;
use silvermere_engine::combat::{AutoTarget, attack_monster_user, engage_autocombat};
use silvermere_engine::lua;
use silvermere_engine::monsters::owned;
use silvermere_rules::combat::Move;
use silvermere_script::mlua::Value;
use silvermere_types::ids::ActiveMonsterId;

fn full(w: &mut World, m: ActiveMonsterId) {
    if let Some(m) = w.active_monsters.peek_mut(m) {
        m.energy = 10_000;
    }
}

#[test]
fn a_pet_attacks_what_its_owner_attacks() {
    let mut w = with_pack(PACK, &[]);
    let (p, pet) = owner_and_rat(&mut w, 1, 9, 20);
    call(&mut w, "adopt", p, pet);
    let kobold = spawn(&mut w, KOBOLD, ARENA, 3);
    engage_autocombat(&mut w, p, AutoTarget::Monster(kobold), Move::Attack);
    assert_eq!(owned::target_of(&w, pet), Some(kobold));
    lua::stop();
}

#[test]
fn a_pet_attacks_what_attacks_its_owner() {
    let mut w = with_pack(PACK, &[]);
    let (p, pet) = owner_and_rat(&mut w, 1, 9, 20);
    call(&mut w, "adopt", p, pet);
    let kobold = spawn(&mut w, KOBOLD, ARENA, 3);
    full(&mut w, kobold);
    attack_monster_user(&mut w, kobold, p);
    assert_eq!(owned::target_of(&w, pet), Some(kobold));
    lua::stop();
}

#[test]
fn its_owners_target_comes_first() {
    let mut w = with_pack(PACK, &[]);
    let (p, pet) = owner_and_rat(&mut w, 1, 9, 20);
    call(&mut w, "adopt", p, pet);
    let first = spawn(&mut w, KOBOLD, ARENA, 3);
    let second = spawn(&mut w, KOBOLD, ARENA, 4);
    engage_autocombat(&mut w, p, AutoTarget::Monster(first), Move::Attack);
    // set on the other one somehow; the next round its owner is attacked, it turns back
    assert!(owned::set_target(&mut w, pet, second));
    full(&mut w, second);
    attack_monster_user(&mut w, second, p);
    assert_eq!(owned::target_of(&w, pet), Some(first));
    lua::stop();
}

#[test]
fn a_pet_fighting_nothing_fights_back() {
    let mut w = with_pack(PACK, &[]);
    let (p, pet) = owner_and_rat(&mut w, 1, 9, 2000);
    call(&mut w, "adopt", p, pet);
    let kobold = spawn(&mut w, KOBOLD, ARENA, 3);
    assert_eq!(owned::target_of(&w, pet), None);
    assert!(owned::set_target(&mut w, kobold, pet));
    full(&mut w, kobold);
    monster_round_on_monster(&mut w, kobold, pet);
    assert_eq!(owned::target_of(&w, pet), Some(kobold));
    lua::stop();
}

#[test]
fn a_pets_kills_count_on_its_record() {
    let mut w = with_pack(PACK, &[]);
    let (p, pet) = owner_and_rat(&mut w, 1, 9, 2000);
    call(&mut w, "adopt", p, pet);
    let prey = spawn(&mut w, RAT, ARENA, 3);
    w.active_monsters.peek_mut(prey).unwrap().hp = 1;
    assert!(owned::set_target(&mut w, pet, prey));
    for _ in 0..200 {
        if w.active_monsters.peek(prey).is_none() {
            break;
        }
        full(&mut w, pet);
        monster_round_on_monster(&mut w, pet, prey);
    }
    assert!(w.active_monsters.peek(prey).is_none(), "the pet killed it");
    let Value::Table(t) = call(&mut w, "record", p, pet) else {
        panic!("a record")
    };
    assert_eq!(t.get::<i64>(4).unwrap(), 1, "one kill");
    lua::stop();
}
