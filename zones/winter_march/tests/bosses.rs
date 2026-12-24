//! What the bosses of the march do besides hitting (bosses/), and what can be done about each.

use crate::casting::plr;
use crate::realm_zones::Zones;
use crate::winter_march_quests::{fit, helped, march};
use silvermere_engine::SessionId;
use silvermere_engine::lua::{self, rooms};
use silvermere_types::ids::ActiveMonsterId;

/// A fight: the boss in its own room, hurt a little, and nobody striking.
fn fight(z: &mut Zones, room: &str, boss: &str, who: &[SessionId]) -> ActiveMonsterId {
    let key = z.room(&march(room));
    for &id in who {
        z.go(id, &march(room));
        fit(z, id);
    }
    let kind = z.kind(&march(boss));
    let there = z.w.room_state[&key].monsters.iter().copied().find(|m| {
        z.w.active_monsters
            .peek(*m)
            .is_some_and(|a| a.knownnum == kind)
    });
    let m = there.unwrap_or_else(|| z.spawn(key, &march(boss)));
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
/// What they've lost since the last time, in hundredths of what they had.
fn lost(z: &mut Zones, id: SessionId) -> i32 {
    let gone = (30_000 - i32::from(plr(&mut z.w, id).hp)) / 300;
    fit(z, id);
    gone
}

fn rounds(z: &mut Zones, id: SessionId, n: usize) -> String {
    let mut out = String::new();
    for _ in 0..n {
        z.w.wall += 5;
        rooms::tick(&mut z.w);
        rooms::run_queued(&mut z.w);
        out += &z.seen(id);
    }
    out
}
fn until(z: &mut Zones, id: SessionId, what: &str) -> String {
    let mut out = String::new();
    for _ in 0..25 {
        out += &rounds(z, id, 1);
        if out.contains(what) {
            return out;
        }
    }
    panic!("never '{what}': {out}");
}
fn count(z: &Zones, room: &str, kind: &str) -> usize {
    let (key, kind) = (z.room(&march(room)), z.kind(&march(kind)));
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

#[test]
fn each_of_the_lesser_ones_can_be_answered() {
    let mut z = helped();
    let ann = z.enter("Ann", &march("north_porch"), 50);
    let one = [ann];

    // the roof: whoever steps out isn't under it
    let m = fight(&mut z, "lead_wagon", "wagon_master", &one);
    until(&mut z, ann, "The roof says something");
    until(&mut z, ann, "ton of snow");
    assert_eq!(lost(&mut z, ann), 22);
    let mules = count(&z, "lead_wagon", "harness_mule");
    set_pct(&mut z, m, 59);
    until(&mut z, ann, "HUP, Bessie");
    assert_eq!(count(&z, "lead_wagon", "harness_mule"), mules + 1);
    until(&mut z, ann, "The roof says something");
    z.go(ann, &march("north_porch"));
    rounds(&mut z, ann, 3);
    assert_eq!(lost(&mut z, ann), 0);

    // the pen: NO, or it's signed
    let m = fight(&mut z, "pay_table", "paymaster", &one);
    until(&mut z, ann, "SIGN HERE");
    assert!(z.say(ann, "no").contains("IN DISPUTE"));
    rounds(&mut z, ann, 2);
    assert_eq!(lost(&mut z, ann), 0);
    set_pct(&mut z, m, 80);
    until(&mut z, ann, "You've signed");
    assert_eq!(lost(&mut z, ann), 30);
    assert!(pct(&z, m) > 82);

    // the thatch, which he won't get out from under
    let m = fight(&mut z, "burned_seat", "skarde", &one);
    set_pct(&mut z, m, 39);
    until(&mut z, ann, "behind the posts");
    until(&mut z, ann, "Burning thatch");
    assert!(pct(&z, m) < 36, "{}", pct(&z, m));

    // the breath; and drakes, unless the rent's been paid
    let m = fight(&mut z, "landladys_parlour", "the_landlady", &one);
    until(&mut z, ann, "breathes IN");
    until(&mut z, ann, "breathes on you");
    assert_eq!(lost(&mut z, ann), 45);
    let drakes = count(&z, "landladys_parlour", "cold_drake");
    set_pct(&mut z, m, 65);
    until(&mut z, ann, "squabbling");
    assert_eq!(count(&z, "landladys_parlour", "cold_drake"), drakes + 2);
    z.go(ann, &march("rent_table"));
    fit(&mut z, ann);
    z.give(ann, &march("heart_of_ice"), 1);
    assert!(z.say(ann, "put heart in dish").contains("settles its chin"));
    rounds(&mut z, ann, 1);
    let m = fight(&mut z, "landladys_parlour", "the_landlady", &one);
    set_pct(&mut z, m, 65);
    until(&mut z, ann, "they're asleep");

    // the fuse
    fight(&mut z, "powder_room", "captain_engineer", &one);
    until(&mut z, ann, "touches the match");
    assert!(z.say(ann, "stamp").contains("small sad noise"));
    rounds(&mut z, ann, 3);
    assert_eq!(lost(&mut z, ann), 0);
    until(&mut z, ann, "240 damage");

    // his book, and who's called in
    let m = fight(&mut z, "outer_office", "adjutant", &one);
    until(&mut z, ann, "ABSENT WITHOUT LEAVE");
    assert_eq!(z.w.monster_bonuses[&m].bonus.damage_pct, 15);
    rounds(&mut z, ann, 3);
    assert_eq!(lost(&mut z, ann), 27);
    set_pct(&mut z, m, 24);
    let seen = rounds(&mut z, ann, 1);
    assert!(
        seen.contains("touches the bell") || seen.contains("side door"),
        "{seen}"
    );
    until(&mut z, ann, "side door");
    assert_eq!(count(&z, "outer_office", "black_charger"), 1);

    // manners
    fight(&mut z, "dining_room", "chamberlain", &one);
    until(&mut z, ann, "is SERVED");
    assert!(z.say(ann, "bow").contains("isn't the moment"));
    assert!(z.say(ann, "sit").contains("pick up a spoon"));
    until(&mut z, ann, "nothing to correct");
    assert_eq!(lost(&mut z, ann), 0);
    until(&mut z, ann, "BOWS to you");
    until(&mut z, ann, "corrects you");
    assert_eq!(lost(&mut z, ann), 32);
    lua::stop();
}

#[test]
fn somebody_answers_for_you_on_the_hill() {
    let mut z = helped();
    let ann = z.enter("Ann", &march("north_porch"), 50);
    let bob = z.enter("Bob", &march("north_porch"), 50);
    let both = [ann, bob];

    // whoever's called can't say it, and the other can
    let m = fight(&mut z, "the_seat", "hollow_king", &both);
    let seen = until(&mut z, ann, "Is there anybody here for");
    let (called, other) = if seen.contains("here for Ann") {
        (ann, bob)
    } else {
        (bob, ann)
    };
    assert!(z.say(called, "answer").contains("isn't for you to say"));
    assert!(z.say(other, "answer").contains("I'm here for"));
    assert!(z.say(other, "answer").contains("hasn't asked"));

    // the cold's shared
    until(&mut z, ann, "undoes a button");
    let seen = until(&mut z, ann, "Your share of it");
    assert!(seen.contains("450 damage"), "{seen}");

    // nobody answers
    until(&mut z, ann, "Is there anybody here for");
    until(&mut z, ann, "Nobody");
    let most_lost = lost(&mut z, ann).max(lost(&mut z, bob));
    assert!((35..=37).contains(&most_lost), "{most_lost}");

    // into the coat, and pulled out of it, and not
    set_pct(&mut z, m, 33);
    until(&mut z, ann, "Two of the nearest");
    assert!(count(&z, "the_seat", "crownsman") >= 2);
    until(&mut z, ann, "puts");
    assert_eq!(z.w.monster_bonuses[&m].bonus.ac, -18);
    set_pct(&mut z, m, 28);
    let seen = until(&mut z, ann, "out of").to_lowercase();
    assert!(!seen.contains("such a lot of you"), "{seen}");

    // at the last he calls them all, and it's very quiet
    lost(&mut z, ann);
    set_pct(&mut z, m, 14);
    let seen = until(&mut z, ann, "He calls you all");
    assert!(seen.contains("Nobody says anything"), "{seen}");
    assert_eq!(lost(&mut z, ann), 40);
    assert!(pct(&z, m) > 20);
    lua::stop();
}

/// The last call, with somebody there who has given the Marshal his letter.
pub fn the_field_answers(z: &mut Zones, ann: SessionId) {
    let m = fight(z, "the_seat", "hollow_king", &[ann]);
    set_pct(z, m, 14);
    let seen = until(z, ann, "Somebody CAME?");
    assert!(seen.contains("\"HERE,\" says somebody"), "{seen}");
    assert_eq!(lost(z, ann), 0);
    assert_eq!(z.w.monster_bonuses[&m].bonus.damage_pct, -60);
    assert!(pct(z, m) < 15);
    silvermere_engine::monsters::owned::despawn(&mut z.w, m);
}
