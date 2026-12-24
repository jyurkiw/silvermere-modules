//! Pell's three stars and the training to level 11 (story/stars.lua).

use crate::casting::plr;
use crate::realm_zones::Zones;
use crate::red_valley_story::{at, has};
use crate::red_valley_zone::{enter, valley};
use silvermere_engine::{SessionId, lua};

const HALL: &str = "old_trade_road:fourways_tower_hall";
const SKY: [(&str, &str, &str); 4] = [
    ("plough", "seven", "eight"),
    ("goose", "eleven", "twelve"),
    ("lantern", "five", "six"),
    ("cup", "six", "seven"),
];

/// The constellation with one too many, for this character.
fn odd_one(z: &mut Zones, id: SessionId) -> usize {
    let mut odd = Vec::new();
    for (i, (word, right, wrong)) in SKY.iter().enumerate() {
        let seen = at(z, id, "chancel", &format!("count {word}"));
        if seen.contains(&format!("make it {wrong}")) {
            odd.push(i);
        } else {
            assert!(seen.contains(&format!("make it {right}")), "{seen}");
        }
    }
    assert_eq!(odd.len(), 1);
    odd[0]
}

#[test]
fn three_stars_and_he_trains_anybody() {
    let mut z = valley();
    let id = enter(&mut z, "Ann", HALL, 10);
    let hall = z.room(HALL);
    z.spawn(hall, "old_trade_road:fourways_wizard");
    let seen = z.say(id, "ask pell stars");
    assert!(
        seen.contains("there was a baby") && seen.contains("Quest started"),
        "{seen}"
    );
    assert!(z.say(id, "ask pell teaching").contains("A bird"));
    let refused = z.say(id, "train");
    assert!(refused.contains("not dressed for it"), "{refused}");
    // the rest is his own
    assert!(z.say(id, "ask pell jorah").contains("blue tower"));
    assert!(z.say(id, "ask pell hill").contains("Rain"));

    // the fight
    z.go(id, "red_valley:old_jacks_tree");
    z.kill(id, "red_valley:old_jack", 1);
    z.say(id, "get star");
    if has(&z, id, "star_nest") == 0 {
        z.say(id, "get silver star with a beak mark");
    }
    assert_eq!(has(&z, id, "star_nest"), 1);

    // the puzzle: the parish book says how many, and counting says which is wrong
    let book = at(&mut z, id, "vestry", "read book");
    assert!(book.contains("Goose, eleven"), "{book}");
    let odd = odd_one(&mut z, id);
    let wrong = SKY[(odd + 1) % 4].0;
    let hp = plr(&mut z.w, id).hp;
    let seen = z.say(id, &format!("prise {wrong}"));
    assert!(seen.contains("a good deal of the ceiling"), "{seen}");
    assert!(plr(&mut z.w, id).hp < hp);
    assert_eq!(has(&z, id, "star_ceiling"), 0);
    z.say(id, &format!("prise {}", SKY[odd].0));
    assert_eq!(has(&z, id, "star_ceiling"), 1);
    assert!(
        z.say(id, &format!("prise {}", SKY[odd].0))
            .contains("paint")
    );

    // the person
    assert!(at(&mut z, id, "wrens_roof", "ask wren star").contains("Quest started"));
    at(&mut z, id, "dabneys_wagon", "get stick");
    assert_eq!(has(&z, id, "tally_stick"), 1);
    let seen = at(&mut z, id, "wrens_roof", "ask wren star");
    assert!(seen.contains("cut a WREN"), "{seen}");
    assert_eq!(has(&z, id, "star_cradle"), 1);

    z.go(id, HALL);
    // he can't be paid in experience when he has to train, and isn't
    let seen = z.say(id, "ask pell stars");
    assert!(
        seen.contains("Quest complete: Three Silver Stars"),
        "{seen}"
    );
    for s in ["star_nest", "star_ceiling", "star_cradle"] {
        assert_eq!(has(&z, id, s), 0);
    }
    let p = plr(&mut z.w, id);
    (p.expbil, p.exprem) = (1, 0);
    p.coins.gold = 1_000_000;
    let seen = z.say(id, "train");
    assert_eq!(plr(&mut z.w, id).level, 11, "{seen}");
    z.say(id, "train");
    assert_eq!(plr(&mut z.w, id).level, 11, "only to eleven");
    lua::stop();
}

#[test]
fn the_odd_one_goes_by_the_name() {
    let mut z = valley();
    let mut seen = std::collections::BTreeSet::new();
    for name in [
        "Ann", "Bob", "Cy", "Dot", "Eve", "Flo", "Gus", "Hal", "Ida", "Jo",
    ] {
        let id = enter(&mut z, name, "red_valley:chancel", 10);
        seen.insert(odd_one(&mut z, id));
    }
    assert!(seen.len() >= 3, "{seen:?}");
    lua::stop();
}

#[test]
fn wren_finds_a_lost_star() {
    let mut z = valley();
    let id = enter(&mut z, "Ann", "red_valley:wrens_roof", 10);
    z.say(id, "ask wren star");
    z.give(id, "red_valley:tally_stick", 1);
    z.say(id, "ask wren star");
    let star = z.item("red_valley:star_cradle");
    plr(&mut z.w, id).items.iter_mut().for_each(|i| {
        if *i == star {
            i.0 = 0;
        }
    });
    assert!(z.say(id, "ask wren star").contains("Down my chimney"));
    assert_eq!(has(&z, id, "star_cradle"), 1);
    assert!(!z.say(id, "ask wren star").contains("Down my chimney"));
    lua::stop();
}
