//! What the fells' scripts do besides the quests: the ways that are shut, and the bosses round by round (story/bosses.lua).

use crate::casting::plr;
use crate::high_fells_story::{clear, has_mark, mark};
use crate::high_fells_zone::{enter, fells, walk};
use crate::realm_zones::Zones;
use silvermere_engine::SessionId;
use silvermere_engine::lua::{self, rooms};
use silvermere_types::ids::ActiveMonsterId;

/// A fight: the boss in its own room, hurt a little, and nobody striking.
fn fight(z: &mut Zones, room: &str, boss: &str, who: &[SessionId]) -> ActiveMonsterId {
    let (room, boss) = (format!("high_fells:{room}"), format!("high_fells:{boss}"));
    let (key, kind) = (z.room(&room), z.kind(&boss));
    for &id in who {
        z.go(id, &room);
        plr(&mut z.w, id).hp = 30_000;
    }
    let there = z.w.room_state[&key].monsters.iter().copied().find(|m| {
        z.w.active_monsters
            .peek(*m)
            .is_some_and(|a| a.knownnum == kind)
    });
    let m = there.unwrap_or_else(|| z.spawn(key, &boss));
    set_pct(z, m, 97);
    m
}

fn most(z: &Zones, m: ActiveMonsterId) -> i32 {
    let kind = z.w.active_monsters.peek(m).unwrap().knownnum;
    i32::from(z.w.monsters[&kind].maxhp)
}
fn set_pct(z: &mut Zones, m: ActiveMonsterId, pct: i32) {
    let hp = most(z, m) * pct / 100;
    z.w.active_monsters.peek_mut(m).unwrap().hp = hp as i16;
}
fn pct(z: &Zones, m: ActiveMonsterId) -> i32 {
    i32::from(z.w.active_monsters.peek(m).unwrap().hp) * 100 / most(z, m)
}
fn lost(z: &mut Zones, id: SessionId) -> i32 {
    30_000 - i32::from(plr(&mut z.w, id).hp)
}
fn rounds(z: &mut Zones, id: SessionId, n: usize) -> String {
    let mut out = String::new();
    for _ in 0..n {
        rooms::tick(&mut z.w);
        rooms::run_queued(&mut z.w);
        out += &z.seen(id);
    }
    out
}
/// Rounds until the player is told something.
fn until(z: &mut Zones, id: SessionId, what: &str) -> String {
    let mut out = String::new();
    for _ in 0..20 {
        out += &rounds(z, id, 1);
        if out.contains(what) {
            return out;
        }
    }
    panic!("never '{what}': {out}");
}
fn count(z: &Zones, room: &str, kind: &str) -> usize {
    let key = z.room(&format!("high_fells:{room}"));
    let kind = z.kind(&format!("high_fells:{kind}"));
    z.w.room_state[&key]
        .monsters
        .iter()
        .filter(|m| {
            z.w.active_monsters
                .peek(**m)
                .is_some_and(|a| a.knownnum == kind)
        })
        .count()
}

/// A trick that's warned of: the word saves whoever says it, and it hurts whoever doesn't.
fn dodged(z: &mut Zones, id: SessionId, warning: &str, word: &str, safe: &str, hurt: i32) {
    until(z, id, warning);
    let before = lost(z, id);
    z.say(id, word);
    until(z, id, safe);
    assert_eq!(lost(z, id), before, "{word}");
    until(z, id, warning);
    until(z, id, "damage!");
    assert_eq!(lost(z, id) - before, hurt, "{word}");
}

#[test]
fn the_bosses_tricks_and_their_answers() {
    let mut z = fells();
    let ann = enter(&mut z, "Ann", "high_fells:winch", 42);
    let bob = enter(&mut z, "Bob", "high_fells:winch", 42);
    let one = [ann];

    fight(&mut z, "ninth_stone", "under_toll", &one);
    dodged(&mut z, ann, "whole roof off", "dive", "You go under", 110);

    let m = fight(&mut z, "ashmanes_ring", "ashmane", &one);
    until(&mut z, ann, "on fire, all down the back");
    rounds(&mut z, ann, 1);
    assert_eq!(lost(&mut z, ann), 34);
    z.say(ann, "roll");
    assert!(rounds(&mut z, ann, 1).contains("You're out"));
    assert_eq!(lost(&mut z, ann), 34);
    set_pct(&mut z, m, 74);
    rounds(&mut z, ann, 1);
    assert_eq!(count(&z, "ashmanes_ring", "fell_wolf"), 2);

    // into the press, and out by wriggling, or by what the others do to her
    let m = fight(&mut z, "the_dairy", "mother_thrum", &one);
    until(&mut z, ann, "puts you in the cheese press");
    rounds(&mut z, ann, 1);
    assert_eq!(lost(&mut z, ann), 48);
    z.say(ann, "wriggle");
    z.say(ann, "wriggle");
    assert!(rounds(&mut z, ann, 1).contains("shoot out sideways"));
    until(&mut z, ann, "puts you in the cheese press");
    set_pct(&mut z, m, 90);
    assert!(rounds(&mut z, ann, 1).contains("shoot out sideways"));

    fight(&mut z, "thirteenth_ring", "the_thirteenth", &one);
    dodged(
        &mut z,
        ann,
        "the Thirteenth's nearer",
        "still",
        "stand like a stone",
        135,
    );

    // over the edge
    fight(&mut z, "hasks_camp", "hask", &one);
    until(&mut z, ann, "it's you that he's looking at");
    z.say(ann, "hold on");
    until(&mut z, ann, "and back.");
    assert_eq!(z.here(ann), z.room("high_fells:hasks_camp"));
    until(&mut z, ann, "it's you that he's looking at");
    until(&mut z, ann, "land on the bones");
    assert_eq!(z.here(ann), z.room("high_fells:bone_fall"));

    // the day's word, which is written up in the guardroom
    z.go(ann, "high_fells:guardroom");
    assert!(z.say(ann, "read slate").contains("TREACLE"));
    let m = fight(&mut z, "kettils_watch", "warden_kettil", &one);
    until(&mut z, ann, "THE WORD");
    z.say(ann, "say treacle");
    until(&mut z, ann, "Pass, friend");
    assert_eq!(z.w.monster_bonuses[&m].bonus.damage_pct, -50);
    assert_eq!(lost(&mut z, ann), 0);
    until(&mut z, ann, "THE WORD");
    until(&mut z, ann, "NOT PAST ME");
    assert_eq!(lost(&mut z, ann), 165);

    // a light, in front of what can't bear one
    let m = fight(&mut z, "lamp_eaters_hall", "lamp_eater", &one);
    until(&mut z, ann, "breathes in");
    assert_eq!(z.w.monster_bonuses[&m].bonus.ac, 45);
    rounds(&mut z, ann, 2);
    assert_eq!(lost(&mut z, ann), 44);
    assert!(z.say(ann, "light lamp").contains("strike a light"));
    assert_eq!(z.w.monster_bonuses[&m].bonus.ac, -30);
    rounds(&mut z, ann, 2);
    assert_eq!(lost(&mut z, ann), 44);

    // the king, and the stone under his feet: two get it out in half the time
    let m = fight(&mut z, "skarns_throne", "king_skarn", &[ann, bob]);
    dodged(
        &mut z,
        ann,
        "lifts one foot",
        "brace",
        "come down on your feet",
        185,
    );
    set_pct(&mut z, m, 74);
    until(&mut z, ann, "still chewing");
    assert!(count(&z, "skarns_throne", "kings_man") >= 2);
    set_pct(&mut z, m, 49);
    until(&mut z, ann, "both boots up");
    let was = pct(&z, m);
    until(&mut z, ann, "He has a chop");
    assert!(pct(&z, m) > was);
    z.say(ann, "pull stone");
    assert!(z.say(ann, "pull stone").contains("breath back"));
    z.say(bob, "pull");
    rounds(&mut z, ann, 1);
    z.say(ann, "pull stone");
    until(&mut z, ann, "bowling away");
    assert_eq!(z.w.monster_bonuses[&m].bonus.ac, -30);
    lua::stop();
}

#[test]
fn what_nobody_talks_about() {
    let mut z = fells();
    let ann = enter(&mut z, "Ann", "high_fells:winch", 42);
    fight(&mut z, "the_warm_tarn", "scathe", &[ann]);
    until(&mut z, ann, "Scathe breathes in");
    z.say(ann, "lie down");
    until(&mut z, ann, "The sky goes white");
    until(&mut z, ann, "long wet noise");
    z.say(ann, "jump");
    until(&mut z, ann, "You go up");
    until(&mut z, ann, "Scathe breathes in");
    until(&mut z, ann, "like noon");
    assert_eq!(lost(&mut z, ann), 290);
    until(&mut z, ann, "opens her wings");
    until(&mut z, ann, "in primroses");
    assert_eq!(z.here(ann), z.room("high_fells:warm_beck"));
    // and whoever was there when she fell is known for it
    assert!(!has_mark(&mut z, "high_fells:scathe"));
    z.kill(ann, "high_fells:scathe", 1);
    assert!(has_mark(&mut z, "high_fells:scathe"));
    lua::stop();
}

#[test]
fn a_shut_way_is_shut_to_each_by_themselves() {
    let mut z = fells();
    let ann = enter(&mut z, "Ann", "high_fells:far_stump", 42);
    let bob = enter(&mut z, "Bob", "high_fells:far_stump", 42);
    // the first in the game is whom `mark` marks
    let marked = if has_first(&mut z, "Ann") { ann } else { bob };
    let other = if marked == ann { bob } else { ann };
    mark(&mut z, "high_fells:bridge");
    assert!(!walk(&mut z, other, "southeast"));
    assert!(walk(&mut z, marked, "southeast"));
    // the last gate lets a party through behind whoever has the pin
    mark(&mut z, "high_fells:pin");
    for id in [marked, other] {
        z.go(id, "high_fells:last_gate");
    }
    assert!(!walk(&mut z, other, "north"));
    assert!(walk(&mut z, marked, "north"));
    assert!(walk(&mut z, marked, "south"));
    // the goat's way needs no winch
    z.go(other, "high_fells:goat_ledge");
    z.say(other, "climb down");
    assert_eq!(z.here(other), z.room("high_fells:goat_foot"));
    z.say(other, "climb up");
    assert_eq!(z.here(other), z.room("high_fells:goat_ledge"));
    clear(&mut z, "goat_ledge", "gorge_troll");
    lua::stop();
}

fn has_first(z: &mut Zones, name: &str) -> bool {
    crate::old_trade_road_raid::ask(&mut z.w, &format!("sm.players()[1].name == '{name}'"))
}
