//! What the bosses of Highcrown do besides hitting (story/bosses.lua), round by round.

use crate::casting::plr;
use crate::realm_zones::Zones;
use crate::royal_city_zone::load;
use silvermere_engine::SessionId;
use silvermere_engine::lua::{self, rooms};
use silvermere_types::ids::ActiveMonsterId;

/// A fight: the boss in its own room, hurt a little, and nobody striking.
fn fight(z: &mut Zones, room: &str, boss: &str, who: &[SessionId]) -> ActiveMonsterId {
    let key = z.room(&format!("royal_city:{room}"));
    for &id in who {
        z.go(id, &format!("royal_city:{room}"));
        plr(&mut z.w, id).hp = 30_000;
    }
    let kind = z.kind(&format!("royal_city:{boss}"));
    let there = z.w.room_state[&key].monsters.iter().copied().find(|m| {
        z.w.active_monsters
            .peek(*m)
            .is_some_and(|a| a.knownnum == kind)
    });
    let m = there.unwrap_or_else(|| z.spawn(key, &format!("royal_city:{boss}")));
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
fn hp(z: &Zones, m: ActiveMonsterId) -> i32 {
    i32::from(z.w.active_monsters.peek(m).unwrap().hp)
}
fn lost(z: &mut Zones, id: SessionId) -> i32 {
    30_000 - i32::from(plr(&mut z.w, id).hp)
}

/// Rounds, and what the player was told.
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
    for _ in 0..15 {
        out += &rounds(z, id, 1);
        if out.contains(what) {
            return out;
        }
    }
    panic!("never '{what}': {out}");
}
fn count(z: &Zones, room: &str, kind: &str) -> usize {
    let (key, kind) = (
        z.room(&format!("royal_city:{room}")),
        z.kind(&format!("royal_city:{kind}")),
    );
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
fn each_boss_has_a_trick_and_each_trick_an_answer() {
    let mut z = load();
    let ann = z.enter("Ann", "royal_city:toll_house", 34);
    let one = [ann];

    // helpers, once at each mark
    let m = fight(&mut z, "toll_house", "hob_strake", &one);
    rounds(&mut z, ann, 3);
    assert_eq!(count(&z, "toll_house", "tollman"), 0);
    set_pct(&mut z, m, 49);
    assert!(rounds(&mut z, ann, 1).contains("whistle"));
    assert_eq!(count(&z, "toll_house", "tollman"), 2);
    rounds(&mut z, ann, 5);
    assert_eq!(count(&z, "toll_house", "tollman"), 2);

    // steam: seen coming, and nobody's hurt who has left
    fight(&mut z, "casting_pit", "masters_piece", &one);
    until(&mut z, ann, "white");
    until(&mut z, ann, "live steam");
    assert_eq!(lost(&mut z, ann), 140);
    until(&mut z, ann, "white");
    z.go(ann, "royal_city:guildmistress");
    rounds(&mut z, ann, 3);
    assert_eq!(lost(&mut z, ann), 140);

    // taken hold of, until the rest have hurt it enough
    let m = fight(&mut z, "water_gate", "old_chain", &one);
    until(&mut z, ann, "under the water");
    rounds(&mut z, ann, 2);
    assert_eq!(lost(&mut z, ann), 100);
    set_pct(&mut z, m, 90);
    assert!(rounds(&mut z, ann, 1).contains("goes slack"));
    assert_eq!(lost(&mut z, ann), 100);

    // a prayer heals him, unless it's spoiled
    let m = fight(&mut z, "chapter_house", "almoner_crewe", &one);
    set_pct(&mut z, m, 60);
    until(&mut z, ann, "begins to pray");
    until(&mut z, ann, "Amen");
    assert!(hp(&z, m) > most(&z, m) * 68 / 100);
    until(&mut z, ann, "begins to pray");
    set_pct(&mut z, m, 60);
    until(&mut z, ann, "loses his place");
    assert_eq!(hp(&z, m), most(&z, m) * 60 / 100);

    // a name is given back by saying it
    fight(&mut z, "nameless_vault", "the_unnamed", &one);
    until(&mut z, ann, "whispers your name");
    z.say(ann, "say ann");
    until(&mut z, ann, "lets go of a name");
    assert_eq!(lost(&mut z, ann), 0);
    until(&mut z, ann, "whispers your name");
    until(&mut z, ann, "can't think who you are");
    assert_eq!(lost(&mut z, ann), 175);

    // the one that's called gets out of the room
    fight(&mut z, "index_hall", "the_index", &one);
    until(&mut z, ann, "OVERDUE");
    until(&mut z, ann, "put in a drawer");
    assert_eq!(lost(&mut z, ann), 185);

    // two masks, by turns
    let m = fight(&mut z, "verrel_ballroom", "maud_verrel", &one);
    until(&mut z, ann, "gold mask");
    assert_eq!(z.w.monster_bonuses[&m].bonus.ac, 45);
    until(&mut z, ann, "silver mask");
    assert_eq!(z.w.monster_bonuses[&m].bonus.damage_pct, 30);

    // pieces of her, and what's left of them goes back in
    let m = fight(&mut z, "great_bend", "mother_suet", &one);
    set_pct(&mut z, m, 84);
    until(&mut z, ann, "gets up");
    assert_eq!(count(&z, "great_bend", "suet_ghast"), 1);
    until(&mut z, ann, "crawls back up her");
    assert_eq!(count(&z, "great_bend", "suet_ghast"), 0);
    assert!(hp(&z, m) > most(&z, m) * 90 / 100);

    // the rest of them, at least the once
    fight(&mut z, "counting_room", "factor_mould", &one);
    until(&mut z, ann, "a hatch creaks");
    until(&mut z, ann, "ton of wheat");
    fight(&mut z, "halters_yard", "jack_halter", &one);
    until(&mut z, ann, "Your feet leave the boards");

    // the Chancellor's four parts
    let m = fight(&mut z, "chancellors_hall", "chancellor_thane", &one);
    until(&mut z, ann, "Now, now");
    set_pct(&mut z, m, 74);
    until(&mut z, ann, "Two masks turn");
    assert_eq!(count(&z, "chancellors_hall", "cellar_guard"), 2);
    set_pct(&mut z, m, 49);
    until(&mut z, ann, "messengers");
    until(&mut z, ann, "Red wax begins");
    until(&mut z, ann, "Burning wax");
    set_pct(&mut z, m, 24);
    until(&mut z, ann, "in both hands");

    // and the king's old men come when he's struck
    fight(&mut z, "throne", "king_aldric", &one);
    until(&mut z, ann, "Two old men in white plate");
    assert_eq!(count(&z, "throne", "kings_lion"), 2);
    lua::stop();
}
