//! What the wood's bosses do besides hitting people (bosses/*.lua), a round at a time.

use crate::old_trade_road_bull_yard::name_of;
use crate::realm_zones::Zones;
use crate::west_wood_quests::enter;
use crate::west_wood_zone::load;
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
    let no = z.kind(&format!("west_wood:{kind}"));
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
fn her_hp(z: &mut Zones, id: SessionId) -> i32 {
    crate::casting::plr(&mut z.w, id).hp.into()
}

/// The boss in its room, with these people, and the first round over.
fn fight(
    room: &str,
    boss: &str,
    who: &[&str],
) -> (Zones, RoomKey, ActiveMonsterId, Vec<SessionId>) {
    let mut z = load();
    let room = format!("west_wood:{room}");
    let ids: Vec<_> = who.iter().map(|n| enter(&mut z, n, &room, 20)).collect();
    let key = z.room(&room);
    rounds(&mut z.w, 1);
    // its den fills by itself; if it hasn't by now, it's put there
    if there(&z, key, boss).is_empty() {
        z.spawn(key, &format!("west_wood:{boss}"));
        rounds(&mut z.w, 1);
    }
    let m = there(&z, key, boss)[0];
    (z, key, m, ids)
}

#[test]
fn rooker_blows_his_horn_twice() {
    let (mut z, key, m, ids) = fight("rookers_chair", "gib_rooker", &["Ann"]);
    let men = |z: &Zones| there(z, key, "woodkern").len() + there(z, key, "kern_archer").len();
    assert_eq!(men(&z), 0);
    for (share, want) in [(60, 2), (30, 4), (10, 4)] {
        set_hp(&mut z, m, 850 * share / 100);
        z.seen(ids[0]);
        rounds(&mut z.w, 2);
        assert_eq!(men(&z), want, "{}", z.seen(ids[0]));
    }
    lua::stop();
}

#[test]
fn the_grey_dam_heals_while_she_has_a_whelp() {
    let (mut z, key, m, _) = fight("dams_den", "grey_dam", &["Ann"]);
    assert_eq!(there(&z, key, "dam_whelp").len(), 3);
    set_hp(&mut z, m, 800);
    rounds(&mut z.w, 1);
    assert_eq!(hp(&z, m), 800 + 3 * 28);
    set_hp(&mut z, m, 300);
    rounds(&mut z.w, 1);
    assert_eq!(there(&z, key, "dam_whelp").len(), 5);
    for w in there(&z, key, "dam_whelp") {
        silvermere_engine::monsters::active::delete_active_record(&mut z.w, w);
        for s in z.w.room_state.get_mut(&key).unwrap().monsters.iter_mut() {
            if *s == w {
                *s = ActiveMonsterId(0);
            }
        }
    }
    set_hp(&mut z, m, 300);
    rounds(&mut z.w, 3);
    assert_eq!(hp(&z, m), 300);
    lua::stop();
}

#[test]
fn the_thrums_silk_is_cut_or_struggled_out_of() {
    let (mut z, _, m, ids) = fight("the_loom", "thrum", &["Ann", "Bea"]);
    set_hp(&mut z, m, 700);
    let silk = |z: &mut Zones| {
        let mut wound = None;
        for _ in 0..30 {
            rounds(&mut z.w, 1);
            for (n, &id) in ids.iter().enumerate() {
                if z.seen(id).contains("You can STRUGGLE") {
                    wound = Some(n);
                }
            }
            if wound.is_some() {
                break;
            }
        }
        wound.expect("somebody's wound up")
    };
    let n = silk(&mut z);
    let (her, other) = (ids[n], ids[1 - n]);
    let (before, boss) = (her_hp(&mut z, her), hp(&z, m));
    rounds(&mut z.w, 1);
    assert_eq!(her_hp(&mut z, her), before - 12);
    assert!(hp(&z, m) >= boss);
    // she can't cut herself out, and the other needs something to do it with
    assert!(z.say(her, "cut silk").contains("STRUGGLE"));
    crate::casting::plr(&mut z.w, other).weapon = silvermere_types::ids::ItemNo(0);
    assert!(z.say(other, "cut silk").contains("something in your hand"));
    crate::casting::plr(&mut z.w, other).weapon = z.item("west_wood:spar_knife");
    assert!(z.say(other, "cut silk").contains("harp string"));
    let before = her_hp(&mut z, her);
    rounds(&mut z.w, 1);
    assert_eq!(her_hp(&mut z, her), before);
    // and by herself, sooner or later
    let n = silk(&mut z);
    let mut out = false;
    for _ in 0..60 {
        z.w.wall += 5;
        out = z.say(ids[n], "struggle").contains("You're out");
        if out {
            break;
        }
    }
    assert!(out);
    lua::stop();
}

#[test]
fn the_reeve_is_only_hurt_while_the_bell_rings() {
    let (mut z, key, m, ids) = fight("reeves_hall", "reeve", &["Ann", "Bea"]);
    let hurt = |z: &mut Zones| {
        set_hp(z, m, 1700);
        rounds(&mut z.w, 1);
        set_hp(z, m, 1500);
        rounds(&mut z.w, 1);
        hp(z, m)
    };
    assert_eq!(hurt(&mut z), 1650);
    z.go(ids[1], "west_wood:the_belfry");
    assert!(z.say(ids[1], "ring the bell").contains("the bell speaks"));
    assert!(z.say(ids[1], "ring bell").contains("still swinging"));
    assert_eq!(hurt(&mut z), 1500);
    assert!(z.seen(ids[0]).contains("puts down his pen"));
    z.w.wall += 60;
    assert_eq!(hurt(&mut z), 1650);
    let _ = key;
    lua::stop();
}

#[test]
fn the_bootlace_kings_dust_is_for_holding_your_breath_in() {
    let (mut z, _, _, ids) = fight("kings_hall", "bootlace_king", &["Ann", "Bea"]);
    let mut shaken = 0;
    for _ in 0..20 {
        rounds(&mut z.w, 1);
        if z.seen(ids[0]).contains("begin to tremble") {
            assert!(z.say(ids[0], "hold breath").contains("shut your mouth"));
            let before = (her_hp(&mut z, ids[0]), her_hp(&mut z, ids[1]));
            rounds(&mut z.w, 1);
            assert_eq!(her_hp(&mut z, ids[0]), before.0);
            let lost = before.1 - her_hp(&mut z, ids[1]);
            assert!((45..=75).contains(&lost), "{lost}");
            shaken += 1;
        }
    }
    assert!(shaken >= 2);
    assert!(z.say(ids[0], "hold breath").contains("let it go"));
    lua::stop();
}

#[test]
fn father_yew_drinks_the_askers() {
    let (mut z, key, m, _) = fight("listening_yew", "father_yew", &["Ann"]);
    assert_eq!(there(&z, key, "asker").len(), 3);
    set_hp(&mut z, m, 1000);
    rounds(&mut z.w, 5);
    assert_eq!(there(&z, key, "asker").len(), 2);
    assert_eq!(hp(&z, m), 1240);
    set_hp(&mut z, m, 700);
    rounds(&mut z.w, 1);
    assert_eq!(there(&z, key, "asker").len(), 4);
    lua::stop();
}

#[test]
fn mother_alder_asks_and_is_answered() {
    let (mut z, key, m, ids) = fight("mother_alder", "mother_alder", &["Ann"]);
    let ann = ids[0];
    set_hp(&mut z, m, 1900);
    rounds(&mut z.w, 14);
    let n = there(&z, key, "alder_sucker").len();
    assert!((2..=4).contains(&n), "{n}");
    // under two fifths she asks
    let asks = |z: &mut Zones, line: Option<&str>| -> (i32, String) {
        z.seen(ann);
        for _ in 0..12 {
            set_hp(z, m, 1000);
            rounds(&mut z.w, 1);
            if z.seen(ann).contains("Will you stand here with me?") {
                let before = her_hp(z, ann);
                let mut said = line.map(|l| z.say(ann, l)).unwrap_or_default();
                rounds(&mut z.w, 2);
                said += &z.seen(ann);
                return (before - her_hp(z, ann), said);
            }
        }
        panic!("she never asked");
    };
    let (lost, said) = asks(&mut z, Some("say no"));
    assert!(lost == 0 && said.contains("That's right"), "{lost} {said}");
    let (lost, said) = asks(&mut z, Some("no"));
    assert!(lost == 0 && said.contains("That's right"), "{lost} {said}");
    let (lost, said) = asks(&mut z, Some("yes"));
    assert!(lost > 0 && said.contains("asking too"), "{lost} {said}");
    let (lost, said) = asks(&mut z, None);
    assert!(lost > 0 && said.contains("mouth open"), "{lost} {said}");
    lua::stop();
}

// When she's beaten an old woman is there to be talked to, for ten minutes.
#[test]
fn the_old_woman_goes_back() {
    let (mut z, key, _, ids) = fight("mother_alder", "mother_alder", &["Ann"]);
    z.kill(ids[0], "west_wood:mother_alder", 1);
    let old = there(&z, key, "alder_woman");
    assert_eq!(old.len(), 1);
    assert_eq!(name_of(&z.w, old[0]), "an old woman");
    assert!(
        z.say(ids[0], "ask old enough")
            .contains("doesn't seem to see you")
    );
    z.w.wall += 601;
    crate::old_trade_road_raid::fire(&mut z.w, "medium_tick");
    assert!(there(&z, key, "alder_woman").is_empty());
    lua::stop();
}

// Everybody of a party who was sent for the map gets one off him, and nobody who wasn't.
#[test]
fn a_party_needs_one_rooker() {
    let (mut z, key, _, ids) = fight("rookers_chair", "gib_rooker", &["Ann", "Bea", "Cat"]);
    for (id, name) in [(ids[1], "bea"), (ids[2], "cat")] {
        z.say(ids[0], &format!("invite {name}"));
        z.say(id, "join ann");
    }
    for who in ["Ann", "Bea"] {
        crate::old_trade_road_raid::run(
            &mut z.w,
            &format!(
                "local s = sm.require('packs.west_wood.story.book').story for _, p in ipairs(sm.players()) do if p.name == '{who}' then s:start(p, 'rooker') end end"
            ),
        );
    }
    z.kill(ids[0], "west_wood:gib_rooker", 1);
    assert_eq!(z.has(ids[1], "west_wood:verderers_map"), 1);
    assert_eq!(z.has(ids[2], "west_wood:verderers_map"), 0);
    assert!(z.w.room_state.contains_key(&key));
    lua::stop();
}
