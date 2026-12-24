//! What the mere's bosses do besides hitting people (bosses/*.lua), a round at a time.

use crate::realm_zones::Zones;
use crate::sallow_mere_quests::enter;
use crate::sallow_mere_zone::load;
use silvermere_engine::lua::{self, rooms};
use silvermere_engine::{SessionId, World};
use silvermere_types::ids::{ActiveMonsterId, RoomKey};

/// Rounds of a fight, without anybody's blows.
pub fn rounds(w: &mut World, n: usize) {
    for _ in 0..n {
        w.wall += 5;
        rooms::tick(w);
        rooms::run_queued(w);
    }
}

pub fn there(z: &Zones, room: RoomKey, kind: &str) -> Vec<ActiveMonsterId> {
    let no = z.kind(&format!("sallow_mere:{kind}"));
    z.w.room_state[&room]
        .monsters
        .iter()
        .copied()
        .filter(|m| {
            m.0 != 0
                && z.w
                    .active_monsters
                    .peek(*m)
                    .is_some_and(|a| a.knownnum == no)
        })
        .collect()
}

fn hp(z: &Zones, m: ActiveMonsterId) -> i32 {
    z.w.active_monsters.peek(m).unwrap().hp.into()
}
fn set_hp(z: &mut Zones, m: ActiveMonsterId, hp: i32) {
    z.w.active_monsters.peek_mut(m).unwrap().hp = hp.try_into().unwrap();
}
fn most(z: &Zones, kind: &str) -> i32 {
    z.w.monsters[&z.kind(&format!("sallow_mere:{kind}"))]
        .maxhp
        .into()
}
fn their_hp(z: &mut Zones, id: SessionId) -> i32 {
    crate::casting::plr(&mut z.w, id).hp.into()
}
fn whole(z: &mut Zones, id: SessionId) {
    crate::casting::plr(&mut z.w, id).hp = 30_000;
}

/// The boss in its room, with these people, and the first round over.
fn fight(room: &str, boss: &str, who: &[&str]) -> (Zones, ActiveMonsterId, Vec<SessionId>) {
    let mut z = load();
    let ids: Vec<_> = who.iter().map(|n| enter(&mut z, n, room, 28)).collect();
    let key = z.room(&format!("sallow_mere:{room}"));
    if there(&z, key, boss).is_empty() {
        z.spawn(key, &format!("sallow_mere:{boss}"));
    }
    rounds(&mut z.w, 1);
    let m = there(&z, key, boss)[0];
    (z, m, ids)
}

/// Rounds till the player is told something, thirty at the most.
fn until(z: &mut Zones, id: SessionId, text: &str) -> String {
    let mut all = String::new();
    for _ in 0..30 {
        rounds(&mut z.w, 1);
        all += &z.seen(id);
        if all.contains(text) {
            return all;
        }
    }
    panic!("never {text:?}: {all}");
}

#[test]
fn the_lamplighters_lamps_mend_him_and_can_be_doused() {
    let (mut z, m, ids) = fight("last_lamp", "the_lamplighter", &["Ann"]);
    until(&mut z, ids[0], "four lamps");
    set_hp(&mut z, m, 300);
    rounds(&mut z.w, 1);
    assert_eq!(hp(&z, m), 300 + 4 * 14);
    for _ in 0..4 {
        assert!(z.say(ids[0], "douse lamp").contains("It was hardly there"));
    }
    assert!(z.say(ids[0], "douse").contains("There isn't one lit"));
    lua::stop();
}

#[test]
fn the_dowager_takes_whoever_isnt_holding_on() {
    let (mut z, _, ids) = fight("dowagers_hall", "the_dowager", &["Ann", "Bea"]);
    until(&mut z, ids[0], "draws back from the posts");
    assert!(z.say(ids[0], "hold on").contains("both arms"));
    let before = (their_hp(&mut z, ids[0]), their_hp(&mut z, ids[1]));
    rounds(&mut z.w, 1);
    assert!(z.seen(ids[0]).contains("you're still there"));
    assert_eq!(their_hp(&mut z, ids[0]), before.0);
    let lost = before.1 - their_hp(&mut z, ids[1]);
    assert!((60..=95).contains(&lost), "{lost}");
    assert!(z.say(ids[0], "hold post").contains("let go again"));
    lua::stop();
}

#[test]
fn the_black_back_comes_down_on_whoever_isnt_under_the_bell() {
    let (mut z, _, ids) = fight("moot_roof", "the_black_back", &["Ann", "Bea"]);
    assert!(
        z.say(ids[0], "hide under bell")
            .contains("You come out again")
    );
    until(&mut z, ids[0], "till she's a speck");
    assert!(
        z.say(ids[0], "get under the bell")
            .contains("under the lip")
    );
    let before = (their_hp(&mut z, ids[0]), their_hp(&mut z, ids[1]));
    rounds(&mut z.w, 1);
    assert!(z.seen(ids[0]).contains("one enormous word"));
    assert_eq!(their_hp(&mut z, ids[0]), before.0);
    let lost = before.1 - their_hp(&mut z, ids[1]);
    assert!((65..=100).contains(&lost), "{lost}");
    lua::stop();
}

#[test]
fn moll_dravitts_fire_is_rolled_out_or_doused() {
    let (mut z, m, ids) = fight("molls_room", "moll_dravitt", &["Ann"]);
    until(&mut z, ids[0], "You're alight!");
    whole(&mut z, ids[0]);
    rounds(&mut z.w, 1);
    assert_eq!(30_000 - their_hp(&mut z, ids[0]), 30);
    assert!(z.say(ids[0], "roll").contains("it's out"));
    whole(&mut z, ids[0]);
    rounds(&mut z.w, 1);
    assert_eq!(their_hp(&mut z, ids[0]), 30_000);
    // and she whistles twice
    let key = z.here(ids[0]);
    let crew = |z: &Zones| there(z, key, "wet_trader").len() + there(z, key, "holm_archer").len();
    let all = most(&z, "moll_dravitt");
    set_hp(&mut z, m, all / 2);
    rounds(&mut z.w, 2);
    assert_eq!(crew(&z), 2);
    set_hp(&mut z, m, all / 4);
    rounds(&mut z.w, 2);
    assert_eq!(crew(&z), 4);
    // somebody else can do it
    let bea = enter(&mut z, "Bea", "molls_room", 28);
    for _ in 0..40 {
        rounds(&mut z.w, 1);
        if z.seen(ids[0]).contains("You're alight!") {
            break;
        }
        z.say(bea, "roll");
    }
    assert!(z.say(bea, "douse ann").contains("throw a coat over Ann"));
    lua::stop();
}

#[test]
fn the_bellman_asks_what_the_hour_is() {
    let (mut z, _, ids) = fight("the_bellmans_round", "the_bellman", &["Ann"]);
    until(&mut z, ids[0], "What's the hour?");
    let said = z.say(ids[0], "say midnight");
    assert!(said.contains("Twelve o'clock"), "{said}");
    until(&mut z, ids[0], "What's the hour?");
    assert!(!z.say(ids[0], "say noon").contains("Twelve o'clock"));
    whole(&mut z, ids[0]);
    until(&mut z, ids[0], "It's a wall");
    let lost = 30_000 - their_hp(&mut z, ids[0]);
    assert!((75..=115).contains(&lost), "{lost}");
    lua::stop();
}

#[test]
fn the_long_light_mends_the_abbot_if_anybody_looks() {
    let (mut z, m, ids) = fight("the_long_light", "abbot_sewell", &["Ann"]);
    set_hp(&mut z, m, 500);
    until(&mut z, ids[0], "starts to come round the wall");
    whole(&mut z, ids[0]);
    assert!(z.say(ids[0], "shut eyes").contains("your hand over them"));
    rounds(&mut z.w, 1);
    assert!(z.seen(ids[0]).contains("all your edges"));
    assert_eq!(their_hp(&mut z, ids[0]), 30_000);
    assert_eq!(hp(&z, m), 500);
    until(&mut z, ids[0], "You see it. You see everything");
    let lost = 30_000 - their_hp(&mut z, ids[0]);
    assert!((80..=125).contains(&lost), "{lost}");
    assert_eq!(hp(&z, m), 590);
    lua::stop();
}

#[test]
fn the_undershot_shuts_and_the_gate_comes_down_on_it() {
    let (mut z, m, ids) = fight("undershots_pit", "the_undershot", &["Ann"]);
    until(&mut z, ids[0], "folds everything in");
    let was = hp(&z, m);
    set_hp(&mut z, m, was - 100);
    rounds(&mut z.w, 1);
    assert_eq!(hp(&z, m), was - 20);
    let bea = enter(&mut z, "Bea", "chain_room", 28);
    assert!(
        z.say(bea, "pull chain")
            .contains("crash from under your feet")
    );
    assert!(z.seen(ids[0]).contains("cracks it like a plate"));
    assert_eq!(hp(&z, m), was - 20 - 260);
    // it can't shut under that
    rounds(&mut z.w, 1);
    set_hp(&mut z, m, 800);
    rounds(&mut z.w, 1);
    assert_eq!(hp(&z, m), 800);
    assert!(z.say(bea, "pull chain").contains("run right out"));
    until(&mut z, ids[0], "gets its back under the gate");
    lua::stop();
}

#[test]
fn wat_runs_the_water_up_and_the_windlasses_let_it_down() {
    let (mut z, m, ids) = fight("wats_wheel", "wat_sallow", &["Ann"]);
    let bea = enter(&mut z, "Bea", "windlass_east", 28);
    assert!(z.say(bea, "heave").contains("as low as it goes"));
    until(&mut z, ids[0], "at your waist");
    whole(&mut z, ids[0]);
    rounds(&mut z.w, 1);
    assert_eq!(30_000 - their_hp(&mut z, ids[0]), 1_200);
    z.w.wall += 6;
    assert!(z.say(bea, "heave").contains("goes down with a groan"));
    assert!(z.say(bea, "heave").contains("Wait for it"));
    assert!(z.seen(ids[0]).contains("east arch"));
    until(&mut z, ids[0], "over your head");
    // his helpers
    let key = z.here(ids[0]);
    let all = most(&z, "wat_sallow");
    set_hp(&mut z, m, all / 2);
    rounds(&mut z.w, 2);
    assert_eq!(there(&z, key, "wheel_bound").len(), 2);
    lua::stop();
}
