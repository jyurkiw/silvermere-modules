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
use silvermere_types::enums::Alignment;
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

/// An evil pet that always takes its swing, as the one that bit its owner walking out.
fn evil(w: &mut World, m: ActiveMonsterId) {
    let mon = w.active_monsters.peek_mut(m).unwrap();
    mon.followpct = 100;
    mon.alignment = Alignment::ChaoticEvil;
    mon.friendly = 0;
}

#[test]
fn a_pet_takes_no_free_swing_at_a_player_walking_out() {
    use silvermere_engine::movement::move_user::give_monsters_a_free_attack;
    let mut w = with_pack(PACK, &[]);
    let (p, pet) = owner_and_rat(&mut w, 1, 9, 20);
    call(&mut w, "adopt", p, pet);
    evil(&mut w, pet);
    give_monsters_a_free_attack(&mut w, p);
    let attackers = |w: &World| w.session(p).unwrap().player().unwrap().attackers;
    assert_eq!(attackers(&w), 0, "its owner walks out unbitten");
    // a wild monster beside it still swings
    let wild = spawn(&mut w, RAT, ARENA, 2);
    evil(&mut w, wild);
    give_monsters_a_free_attack(&mut w, p);
    assert_eq!(attackers(&w), 1);
    lua::stop();
}

#[test]
fn a_pet_doesnt_stop_its_owner_hiding() {
    use silvermere_engine::combat::monster_could_attack;
    let mut w = with_pack(PACK, &[]);
    let (p, pet) = owner_and_rat(&mut w, 1, 9, 20);
    call(&mut w, "adopt", p, pet);
    evil(&mut w, pet);
    assert!(!monster_could_attack(&mut w, p));
    lua::stop();
}

#[test]
fn a_pet_joins_its_owners_next_fight_too() {
    use silvermere_engine::combat::attack::{Mode, attack_user_monster};
    use silvermere_engine::monsters::active::remove_active_monster;
    let mut w = with_pack(PACK, &[]);
    let (p, pet) = owner_and_rat(&mut w, 1, 9, 20);
    call(&mut w, "adopt", p, pet);
    let first = spawn(&mut w, KOBOLD, ARENA, 3);
    attack_user_monster(&mut w, p, first, Move::Attack, Move::Attack, Mode::Command);
    assert_eq!(owned::target_of(&w, pet), Some(first));
    remove_active_monster(&mut w, first, true);
    // the next kobold is given the dead one's number
    let second = spawn(&mut w, KOBOLD, ARENA, 3);
    assert_eq!(second, first);
    attack_user_monster(&mut w, p, second, Move::Attack, Move::Attack, Mode::Command);
    assert_eq!(owned::target_of(&w, pet), Some(second));
    lua::stop();
}
