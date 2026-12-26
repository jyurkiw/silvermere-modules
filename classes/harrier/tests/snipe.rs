//! SNIPE (snipe.lua): the pull and who comes with it, each check that refuses a shot, each
//! reason a monster stays, what counts as combat, and the evil of shooting something good.

use silvermere_engine::{SessionId, World, lua};
use silvermere_types::enums::{ExitType, GroupRole, MessageLevel, MonsterType};
use silvermere_types::flags::RoomFlags;
use silvermere_types::ids::{ActiveMonsterId, ItemNo, RoomId, RoomKey};
use silvermere_types::records::Room;

use crate::combat_flow::{ARENA, KOBOLD, QUARTERSTAFF, RAT, kang, lines, monster_round, spawn};
use crate::harrier_world::{
    LONGBOW, PACK, SAINT, THROWING_AXE, YARD, following, harrier, hold, in_yard, plr, room_of,
    said, try_world, world,
};

fn has(lines: &[String], text: &str) -> bool {
    lines.iter().any(|l| l.contains(text))
}

fn room(w: &mut World, n: u32) -> &mut Room {
    w.rooms.get_mut(&RoomKey::new(1, n)).unwrap()
}

/// The line is refused with `why`, and monster `m` stays in the yard, unangered.
fn refused(w: &mut World, id: SessionId, line: &str, why: &str, m: ActiveMonsterId) {
    let got = said(w, id, line);
    assert_eq!(got, [why], "{line}");
    assert_eq!(room_of(w, m), YARD, "{line}");
    assert_eq!(following(w, m), "", "{line}");
}

/// A Harrier with a longbow in the arena and a kobold in the yard to the east.
fn setup() -> (World, SessionId, ActiveMonsterId) {
    let mut w = world();
    let id = harrier(&mut w, "Devin", LONGBOW);
    let k = in_yard(&mut w, KOBOLD, 40);
    (w, id, k)
}

#[test]
fn a_sniped_monster_comes_unhurt_and_angry() {
    let (mut w, id, k) = setup();
    let bors = kang(&mut w, "Bors", MessageLevel::High);
    let cade = kang(&mut w, "Cade", MessageLevel::High);
    plr(&mut w, cade).room = RoomId(YARD);
    lines(&mut w, bors);
    lines(&mut w, cade);
    let hp = w.active_monsters.peek(k).unwrap().hp;
    let energy = plr(&mut w, id).energy;
    let got = said(&mut w, id, "snipe kobold east");
    assert!(
        has(
            &got,
            "You loose a shot to the east. The kobold thief turns your way!"
        ),
        "{got:#?}"
    );
    assert_eq!(room_of(&w, k), ARENA);
    assert_eq!(following(&w, k), "Devin");
    assert_eq!(w.active_monsters.peek(k).unwrap().hp, hp, "no damage");
    assert_eq!(plr(&mut w, id).energy, energy, "no round cost");
    assert_eq!(plr(&mut w, id).evil, 0, "a kobold isn't good");
    assert!(has(
        &lines(&mut w, bors),
        "Devin looses a shot to the east."
    ));
    let far = lines(&mut w, cade);
    assert!(
        has(
            &far,
            "A shot flies in from the west and startles the kobold thief!"
        ),
        "{far:#?}"
    );
    lua::stop();
}

#[test]
fn short_words_do_and_a_thrown_weapon_is_thrown() {
    let (mut w, id, k) = setup();
    hold(&mut w, id, THROWING_AXE);
    let got = said(&mut w, id, "sni kobold thief e");
    assert!(
        has(&got, "You throw your weapon to the east. The kobold thief"),
        "{got:#?}"
    );
    assert_eq!(room_of(&w, k), ARENA);
    assert_eq!(plr(&mut w, id).weapon, THROWING_AXE, "it isn't used up");
    lua::stop();
}

#[test]
fn a_leader_brings_its_group_and_a_follower_stays_with_it() {
    let (mut w, id, leader) = setup();
    let follower = in_yard(&mut w, RAT, 41);
    let loner = in_yard(&mut w, RAT, 42);
    for n in [KOBOLD, RAT] {
        let k = w.monsters.get_mut(&n).unwrap();
        (k.group, k.maxfollow) = (100, 4);
    }
    let role = |w: &mut World, m, r| w.active_monsters.peek_mut(m).unwrap().grouprole = r;
    role(&mut w, leader, GroupRole::Leader);
    role(&mut w, follower, GroupRole::Follower);
    // the first rat is the follower
    let got = said(&mut w, id, "snipe rat east");
    assert!(
        has(&got, "The giant rat won't leave its leader."),
        "{got:#?}"
    );
    assert_eq!(room_of(&w, follower), YARD);
    let got = said(&mut w, id, "snipe kobold east");
    assert!(has(&got, "turns your way!"), "{got:#?}");
    assert_eq!((room_of(&w, leader), room_of(&w, follower)), (ARENA, ARENA));
    assert_eq!(room_of(&w, loner), YARD, "it's in no group");
    assert_eq!(following(&w, leader), "Devin");
    assert_eq!(following(&w, follower), "", "only the one shot is angry");
    lua::stop();
}

#[test]
fn what_you_type_and_hold_is_checked() {
    let (mut w, id, k) = setup();
    let usage = "Usage: SNIPE <monster> <direction>";
    for line in [
        "snipe",
        "snipe kobold",
        "snipe east",
        "snipe kobold sideways",
    ] {
        refused(&mut w, id, line, usage, k);
    }
    refused(
        &mut w,
        id,
        "snipe dragon east",
        "There is no dragon that way.",
        k,
    );
    for n in [QUARTERSTAFF, ItemNo(0)] {
        hold(&mut w, id, n);
        let why = "You need a ranged or thrown weapon in hand to snipe.";
        refused(&mut w, id, "snipe kobold east", why, k);
    }
    // nobody else has the command
    let bors = kang(&mut w, "Bors", MessageLevel::High);
    hold(&mut w, bors, LONGBOW);
    said(&mut w, bors, "snipe kobold east");
    assert_eq!(room_of(&w, k), YARD);
    lua::stop();
}

#[test]
fn the_way_there_must_be_clear() {
    let (mut w, id, k) = setup();
    let none = "You have no shot that way.";
    refused(&mut w, id, "snipe kobold north", none, k);
    // a hidden exit is told just as no exit is
    for kind in [ExitType::Hidden, ExitType::MapChange, ExitType::Toll] {
        room(&mut w, ARENA).exits[2].kind = kind;
        refused(&mut w, id, "snipe kobold east", none, k);
    }
    let east = &mut room(&mut w, ARENA).exits[2];
    (east.kind, east.par1) = (ExitType::Door, 2);
    refused(&mut w, id, "snipe kobold east", "The way east is shut.", k);
    lua::stop();
}

#[test]
fn the_way_back_must_be_clear() {
    let (mut w, id, k) = setup();
    room(&mut w, YARD).exits[3].kind = ExitType::Hidden;
    let never = "Nothing could reach you from there.";
    refused(&mut w, id, "snipe kobold east", never, k);
    let west = &mut room(&mut w, YARD).exits[3];
    (west.kind, west.par1) = (ExitType::Door, 2);
    let shut = "The way back from there is shut.";
    refused(&mut w, id, "snipe kobold east", shut, k);
    room(&mut w, YARD).exits[3].target = RoomId(0);
    refused(&mut w, id, "snipe kobold east", never, k);
    lua::stop();
}

#[test]
fn no_sniping_into_or_out_of_a_protected_room() {
    let (mut w, id, k) = setup();
    for (n, why) in [
        (ARENA, "You may not fight here."),
        (YARD, "You may not fight in there."),
    ] {
        room(&mut w, n).flags.insert(RoomFlags::PROTECTED);
        refused(&mut w, id, "snipe kobold east", why, k);
        room(&mut w, n).flags.remove(RoomFlags::PROTECTED);
    }
    lua::stop();
}

#[test]
fn a_monster_in_someone_elses_fight_is_left_to_them() {
    let (mut w, id, k) = setup();
    let cade = kang(&mut w, "Cade", MessageLevel::High);
    plr(&mut w, cade).room = RoomId(YARD);
    silvermere_engine::combat::engage_autocombat(
        &mut w,
        cade,
        silvermere_engine::combat::AutoTarget::Monster(k),
        silvermere_rules::combat::Move::Attack,
    );
    let why = "Someone else is fighting the kobold thief.";
    refused(&mut w, id, "snipe kobold east", why, k);
    lua::stop();
}

#[test]
fn a_monster_that_cant_come_stays_and_says_why() {
    let (mut w, id, k) = setup();
    let stays = |w: &mut World, why: &str| {
        let got = said(w, id, "snipe kobold east");
        assert!(has(&got, why), "{why}: {got:#?}");
        assert_eq!(room_of(w, k), YARD, "{why}");
        assert_eq!(following(w, k), "", "{why}");
    };
    w.active_monsters.peek_mut(k).unwrap().grouprole = GroupRole::Stationary;
    stays(&mut w, "The kobold thief doesn't move.");
    w.active_monsters.peek_mut(k).unwrap().grouprole = GroupRole::Solo;
    // the arena is another area's: a boss can't be drawn out of its own
    room(&mut w, ARENA).mongroup = MonsterType::Guard.code() as i16;
    stays(&mut w, "The kobold thief won't come this way.");
    room(&mut w, ARENA).mongroup = MonsterType::Lair.code() as i16;
    lua::stop();
}

#[test]
fn no_sniping_in_combat() {
    // a monster hitting a Harrier who doesn't hit back is combat
    let (mut w, id, k) = setup();
    let rat = spawn(&mut w, RAT, ARENA, 41);
    plr(&mut w, id).hp = 1000;
    monster_round(&mut w, rat, id);
    let busy = "You are already fighting!";
    refused(&mut w, id, "snipe kobold east", busy, k);
    lua::on_round(&mut w);
    refused(&mut w, id, "snipe kobold east", busy, k);
    // two rounds without a blow, and it's over
    lua::on_round(&mut w);
    let got = said(&mut w, id, "snipe kobold east");
    assert!(has(&got, "turns your way!"), "{got:#?}");
    // and the one that came is a fight at once: no sniping a second before it swings
    let second = in_yard(&mut w, KOBOLD, 42);
    refused(&mut w, id, "snipe kobold east", busy, second);
    lua::stop();
}

#[test]
fn a_dead_foe_and_ones_own_attack() {
    let (mut w, id, k) = setup();
    let rat = spawn(&mut w, RAT, ARENA, 41);
    silvermere_engine::combat::engage_autocombat(
        &mut w,
        id,
        silvermere_engine::combat::AutoTarget::Monster(rat),
        silvermere_rules::combat::Move::Attack,
    );
    let busy = "You are already fighting!";
    refused(&mut w, id, "snipe kobold east", busy, k);
    silvermere_engine::combat::autocombat::kill_autocombat_against_monster(&mut w, rat);
    // a foe that hit this round but is gone is no fight
    plr(&mut w, id).hp = 1000;
    monster_round(&mut w, rat, id);
    silvermere_engine::monsters::active::remove_active_monster(&mut w, rat, true);
    let got = said(&mut w, id, "snipe kobold east");
    assert!(has(&got, "turns your way!"), "{got:#?}");
    lua::stop();
}

#[test]
fn sniping_a_good_monster_is_evil_once() {
    let mut w = world();
    let id = harrier(&mut w, "Devin", LONGBOW);
    let saint = in_yard(&mut w, SAINT, 40);
    let got = said(&mut w, id, "snipe anselm east");
    // a name keeps its capital and takes no article
    assert!(has(&got, "Brother Anselm turns your way!"), "{got:#?}");
    assert_eq!(room_of(&w, saint), ARENA);
    assert_eq!(plr(&mut w, id).evil, 10);
    // it's after them now, so the stock attack charges nothing more
    said(&mut w, id, "attack anselm");
    assert_eq!(plr(&mut w, id).evil, 10);
    lua::stop();
}

#[test]
fn someone_the_game_wont_let_do_evil_cant_snipe_the_good() {
    let mut w = world();
    let id = harrier(&mut w, "Devin", LONGBOW);
    let saint = in_yard(&mut w, SAINT, 40);
    plr(&mut w, id).evil = 301;
    let why = "You may not attack Brother Anselm.";
    refused(&mut w, id, "snipe anselm east", why, saint);
    lua::stop();
}

#[test]
fn the_evil_is_a_setting() {
    for (n, evil) in [(0, 0), (25, 25)] {
        let pack = PACK.replace("good_evil = 10", &format!("good_evil = {n}"));
        let mut w = try_world(&pack).unwrap();
        let id = harrier(&mut w, "Devin", LONGBOW);
        let saint = in_yard(&mut w, SAINT, 40);
        said(&mut w, id, "snipe anselm east");
        assert_eq!(room_of(&w, saint), ARENA);
        assert_eq!(plr(&mut w, id).evil, evil);
        lua::stop();
    }
}
