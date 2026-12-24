//! The fells played: the main story from the winch to the loaf in one go, everybody's own troubles, and what's said of other zones.

use crate::casting::plr;
use crate::high_fells_zone::{enter, fells, walk};
use crate::old_trade_road_raid::{ask as value, run};
use crate::realm_zones::Zones;
use silvermere_engine::SessionId;
use silvermere_engine::lua;

fn fell(name: &str) -> String {
    format!("high_fells:{name}")
}

/// Asks somebody at home about something.
pub fn ask(z: &mut Zones, id: SessionId, room: &str, who: &str, name: &str, word: &str) -> String {
    z.go(id, &fell(room));
    let (key, kind) = (z.room(&fell(room)), z.kind(&fell(who)));
    let there = z.w.room_state[&key].monsters.iter().any(|m| {
        z.w.active_monsters
            .peek(*m)
            .is_some_and(|a| a.knownnum == kind)
    });
    if !there {
        z.spawn(key, &fell(who));
    }
    z.say(id, &format!("ask {name} {word}"))
}

/// Takes everything of a kind out of a room.
pub fn clear(z: &mut Zones, room: &str, who: &str) {
    run(
        &mut z.w,
        &format!(
            "for _, m in ipairs(sm.room.monsters(sm.id.map('high_fells:high_fells'), sm.id.room('high_fells:{room}', sm.id.map('high_fells:high_fells')))) do
               if m.number == sm.id.monster('high_fells:{who}') then m:despawn('test') end end"
        ),
    );
}

pub fn has_mark(z: &mut Zones, mark: &str) -> bool {
    value(
        &mut z.w,
        &format!("sm.require('packs.realm.realm').has(sm.players()[1], '{mark}')"),
    )
}

pub fn mark(z: &mut Zones, mark: &str) {
    run(
        &mut z.w,
        &format!("sm.require('packs.realm.realm').mark(sm.players()[1], '{mark}')"),
    );
}

/// What a quest paid, in exp: `said` is the answer that ought to have finished it.
fn paid(z: &mut Zones, id: SessionId, before: i64, said: &str, exp: i64) {
    assert!(said.contains("Quest complete"), "{said}");
    let got = z.exp(id) - before;
    assert!(got >= exp && got < exp + 1000, "{got} for {exp}: {said}");
}

const DAGNA: (&str, &str, &str) = ("winch", "dagna_deepdelve", "dagna");
const NIB: (&str, &str, &str) = ("nibs_kitchen", "nib", "nib");
const TOBIT: (&str, &str, &str) = ("keepers_bunks", "old_tobit", "tobit");

fn talk(z: &mut Zones, id: SessionId, who: (&str, &str, &str), word: &str) -> String {
    ask(z, id, who.0, who.1, who.2, word)
}

/// Asks for a quest: whether it began.
fn begins(z: &mut Zones, id: SessionId, who: (&str, &str, &str), word: &str) {
    let said = talk(z, id, who, word);
    assert!(said.contains("Quest started"), "{who:?} {word}: {said}");
}

fn kill(z: &mut Zones, id: SessionId, room: &str, kind: &str, n: u32) {
    z.go(id, &fell(room));
    z.kill(id, &fell(kind), n);
    clear(z, room, kind);
}

#[test]
fn the_main_story_goes_through_from_the_winch_to_the_loaf() {
    let mut z = fells();
    let id = enter(&mut z, "Ann", "high_fells:winch", 42);
    let mut before;
    macro_rules! ends {
        ($who:expr, $word:expr, $exp:expr) => {
            before = z.exp(id);
            let said = talk(&mut z, id, $who, $word);
            paid(&mut z, id, before, &said, $exp);
        };
    }

    // a line across. The bridge isn't there, and nor is the ride
    assert!(z.say(id, "ride").contains("a line across"));
    begins(&mut z, id, DAGNA, "work");
    assert_eq!(z.has(id, "high_fells:ball_of_line"), 1);
    assert!(z.say(id, "sit chair").contains("Your feet find a rock"));
    assert_eq!(z.here(id), z.room("high_fells:chair_foot"));
    z.go(id, "high_fells:far_wall");
    z.say(id, "pull chain");
    assert_eq!(z.here(id), z.room("high_fells:staples_low"));
    assert!(walk(&mut z, id, "up") && walk(&mut z, id, "up"));
    assert_eq!(z.here(id), z.room("high_fells:masons_door"));
    z.go(id, "high_fells:far_stump");
    assert!(z.say(id, "tie line").contains("bumps the stump"));
    z.say(id, "ride chair");
    assert_eq!(z.here(id), z.room("high_fells:winch"));
    z.say(id, "ride");
    assert_eq!(z.here(id), z.room("high_fells:far_stump"));
    ends!(DAGNA, "work", 250_000);

    // nine, with somebody sitting on it
    begins(&mut z, id, DAGNA, "work");
    z.go(id, "high_fells:ninth_stone");
    clear(&mut z, "ninth_stone", "under_toll");
    let key = z.room("high_fells:ninth_stone");
    z.spawn(key, "high_fells:under_toll");
    assert!(z.say(id, "set lewis").contains("sitting on it"));
    clear(&mut z, "ninth_stone", "under_toll");
    kill(&mut z, id, "ninth_stone", "under_toll", 1);
    assert!(z.say(id, "set lewis").contains("like a lark"));
    ends!(DAGNA, "stone", 350_000);

    // the paper
    let rafe = ("tollhouse", "rafe_tollen", "rafe");
    begins(&mut z, id, rafe, "work");
    let said = z.say(id, "read proclamation");
    assert!(said.contains("TRAITOR"), "{said}");
    kill(&mut z, id, "heather_gate", "ash_herd", 6);
    ends!(rafe, "work", 400_000);

    // fourteen, twenty-three and thirty
    let odd = ("odds_hut", "odd", "odd");
    begins(&mut z, id, odd, "work");
    kill(&mut z, id, "the_dairy", "mother_thrum", 1);
    z.go(id, "high_fells:fourteenth_stone");
    assert!(z.say(id, "set lewis").contains("pats you on the head"));
    ends!(odd, "work", 500_000);
    let bera = ("old_beras_seat", "old_bera", "bera");
    begins(&mut z, id, bera, "ask");
    kill(&mut z, id, "thirteenth_ring", "the_thirteenth", 1);
    assert!(z.say(id, "set lewis").contains("TWENTY-THREE"));
    ends!(bera, "work", 600_000);
    let marit = ("keepers_hall", "marit_wray", "marit");
    begins(&mut z, id, marit, "work");
    kill(&mut z, id, "hasks_camp", "hask", 1);
    z.go(id, "high_fells:thirtieth_stone");
    assert!(z.say(id, "set lewis").contains("Boswell"));
    ends!(marit, "work", 700_000);

    // what Tobit put down
    begins(&mut z, id, TOBIT, "saw");
    z.go(id, "high_fells:old_watch_hole");
    z.say(id, "get log");
    assert!(z.say(id, "read log").contains("Going north"));
    ends!(TOBIT, "saw", 750_000);

    // the hold
    begins(&mut z, id, TOBIT, "saw");
    kill(&mut z, id, "kettils_watch", "warden_kettil", 1);
    ends!(NIB, "work", 850_000);
    begins(&mut z, id, NIB, "work");
    z.go(id, "high_fells:bread_store");
    z.say(id, "get book");
    assert!(z.say(id, "read book").contains("He says thank you"));
    ends!(NIB, "work", 900_000);
    begins(&mut z, id, NIB, "next");
    kill(&mut z, id, "lamp_eaters_hall", "lamp_eater", 1);
    z.go(id, "high_fells:long_sit");
    ends!(NIB, "work", 1_000_000);
    begins(&mut z, id, NIB, "work");
    z.go(id, "high_fells:north_door");
    assert!(z.say(id, "knock").contains("somebody still there"));
    assert!(has_mark(&mut z, "high_fells:road"));
    ends!(NIB, "work", 900_000);

    // the pin, and the king
    begins(&mut z, id, NIB, "work");
    z.go(id, "high_fells:last_gate");
    assert!(!walk(&mut z, id, "north"));
    z.say(id, "say brunna");
    assert_eq!(z.has(id, "high_fells:bridge_pin"), 0);
    let said = talk(
        &mut z,
        id,
        ("last_gate", "brunna_deepdelve", "brunna"),
        "bridge",
    );
    assert!(said.contains("SAY something else"), "{said}");
    assert!(z.say(id, "say Dagna").contains("The gate swings"));
    assert_eq!(z.has(id, "high_fells:bridge_pin"), 1);
    z.say(id, "say Dagna");
    assert_eq!(z.has(id, "high_fells:bridge_pin"), 1);
    assert!(walk(&mut z, id, "north") && walk(&mut z, id, "up"));
    assert_eq!(z.here(id), z.room("high_fells:stair_head"));
    kill(&mut z, id, "skarns_throne", "king_skarn", 1);
    assert!(z.say(id, "set lewis").contains("turns it round"));
    ends!(DAGNA, "stone", 2_000_000);

    // one knock. Till then the road's end is an end
    z.go(id, "old_trade_road:northwest_road_20");
    assert!(!walk(&mut z, id, "northwest"));
    begins(&mut z, id, DAGNA, "work");
    z.go(id, "high_fells:shelf_stair");
    assert!(z.say(id, "drive pin").contains("Knock."));
    ends!(DAGNA, "work", 3_500_000);
    assert!(has_mark(&mut z, "high_fells:bridge"));
    z.go(id, "old_trade_road:northwest_road_20");
    for way in ["northwest"; 5] {
        assert!(walk(&mut z, id, way));
    }
    assert_eq!(z.here(id), z.room("high_fells:far_stump"));
    assert!(z.seen(id).contains("You did that"));
    assert!(walk(&mut z, id, "southeast"));

    // and bread
    begins(&mut z, id, DAGNA, "work");
    z.go(id, "high_fells:long_sit");
    assert!(z.say(id, "break loaf").contains("Bags I the crust"));
    ends!(DAGNA, "work", 1_000_000);
    assert!(talk(&mut z, id, DAGNA, "work").contains("boots resoled"));
    lua::stop();
}

/// Somebody else's trouble: the quest to be done with first, who and what word, what's brought, its pay, and what it pays again.
struct Side(
    (&'static str, &'static str, &'static str),
    &'static str,
    &'static [(&'static str, u32)],
    i64,
    i64,
);

#[test]
fn everybody_elses_troubles_are_paid_and_paid_again() {
    let mut z = fells();
    let id = enter(&mut z, "Ann", "high_fells:winch", 42);
    const FENN: (&str, &str, &str) = ("the_mews", "fenn", "fenn");
    for Side(who, word, bring, exp, again) in [
        Side(
            ("wennas_porch", "sister_wenna", "wenna"),
            "salve",
            &[("drake_gland", 5)],
            250_000,
            20_000,
        ),
        Side(
            ("the_pens", "colm_drover", "colm"),
            "bounty",
            &[("giants_buckle", 5)],
            300_000,
            25_000,
        ),
        Side(FENN, "feather", &[("griffon_feather", 6)], 400_000, 30_000),
        Side(FENN, "egg", &[("griffon_egg", 1)], 500_000, 0),
        Side(
            ("stotes_cart", "jess_stote", "jess"),
            "steel",
            &[("fell_steel", 1)],
            600_000,
            0,
        ),
    ] {
        begins(&mut z, id, who, word);
        for (item, n) in bring {
            z.give(id, &fell(item), *n);
        }
        let before = z.exp(id);
        let said = talk(&mut z, id, who, word);
        paid(&mut z, id, before, &said, exp);
        for (item, n) in bring {
            assert_eq!(z.has(id, &fell(item)), 0, "{item}");
            z.give(id, &fell(item), *n);
        }
        let before = z.exp(id);
        talk(&mut z, id, who, word);
        assert_eq!(z.exp(id) - before, again, "{word}");
    }

    // the calf's bell, which isn't there for anybody else
    let odd = ("odds_hut", "odd", "odd");
    z.go(id, "high_fells:scree_gap");
    assert!(z.say(id, "get bell").contains("come back for it"));
    begins(&mut z, id, odd, "calf");
    z.go(id, "high_fells:scree_gap");
    assert!(z.say(id, "get bell").contains("Tonk"));
    let before = z.exp(id);
    let said = talk(&mut z, id, odd, "calf");
    paid(&mut z, id, before, &said, 350_000);

    // four of the family
    let bera = ("old_beras_seat", "old_bera", "bera");
    begins(&mut z, id, bera, "name");
    for room in ["orms_stone", "singers_stone", "the_wives", "the_liar"] {
        z.go(id, &fell(room));
    }
    let before = z.exp(id);
    let said = talk(&mut z, id, bera, "name");
    paid(&mut z, id, before, &said, 350_000);
    lua::stop();
}

fn finish(z: &mut Zones, key: &str) {
    run(
        &mut z.w,
        &format!(
            "local q = sm.require('packs.quest_tracker.tracker').for_pack('high_fells')
             q.start(sm.players()[1], '{key}') q.finish(sm.players()[1], '{key}')"
        ),
    );
}

#[test]
fn the_rent_the_lamps_and_the_game() {
    let mut z = fells();
    let id = enter(&mut z, "Ann", "high_fells:winch", 42);
    let odd = ("odds_hut", "odd", "odd");
    assert!(talk(&mut z, id, odd, "rent").contains("grown-up thing"));
    finish(&mut z, "press");
    begins(&mut z, id, odd, "rent");
    z.go(id, "high_fells:orms_stone");
    assert!(z.say(id, "sing").contains("no cask"));
    z.go(id, "high_fells:rent_cellar");
    z.say(id, "get cask");
    z.go(id, "high_fells:orms_stone");
    assert!(z.say(id, "sing").contains("bass line"));
    assert_eq!(z.has(id, "high_fells:old_cask"), 0);
    let before = z.exp(id);
    let said = talk(&mut z, id, odd, "rent");
    paid(&mut z, id, before, &said, 700_000);

    finish(&mut z, "bread");
    begins(&mut z, id, NIB, "lamp");
    z.give(id, "high_fells:miners_lamp", 8);
    let before = z.exp(id);
    let said = talk(&mut z, id, NIB, "lamp");
    paid(&mut z, id, before, &said, 600_000);
    begins(&mut z, id, NIB, "game");
    for (room, what) in [
        ("school_corner", "queen"),
        ("armoury_end", "smith"),
        ("foremans_hut", "cook"),
        ("skarns_seat", "king"),
    ] {
        z.go(id, &fell(room));
        z.say(id, &format!("get {what}"));
    }
    let before = z.exp(id);
    let said = talk(&mut z, id, NIB, "game");
    paid(&mut z, id, before, &said, 700_000);
    lua::stop();
}

#[test]
fn a_thing_thats_been_lost_is_lent_again() {
    let mut z = fells();
    let id = enter(&mut z, "Ann", "high_fells:winch", 42);
    begins(&mut z, id, DAGNA, "work");
    plr(&mut z.w, id).items.fill(0.into());
    assert_eq!(z.has(id, "high_fells:ball_of_line"), 0);
    talk(&mut z, id, DAGNA, "work");
    talk(&mut z, id, DAGNA, "work");
    assert_eq!(z.has(id, "high_fells:ball_of_line"), 1);
    lua::stop();
}

#[test]
fn they_have_heard_of_the_neighbours() {
    let mut z = fells();
    let id = enter(&mut z, "Ann", "high_fells:winch", 42);
    let people = [
        (DAGNA, "only questions", "four abreast"),
        (("tollhouse", "rafe_tollen", "rafe"), "by arrow", "Relieved"),
        (
            ("old_beras_seat", "old_bera", "bera"),
            "To what",
            "Two hundred boots",
        ),
        (
            ("keepers_hall", "marit_wray", "marit"),
            "mutton",
            "the pass is open",
        ),
        (NIB, "where things go", "gone HOME"),
    ];
    for (who, not, _) in people {
        let said = talk(&mut z, id, who, "answer");
        assert!(said.contains(not), "{said}");
    }
    mark(&mut z, "winter_march:answer");
    for (who, _, heard) in people {
        let said = talk(&mut z, id, who, "answer");
        assert!(said.contains(heard), "{said}");
    }
    assert!(!talk(&mut z, id, NIB, "answer").contains("from the hands"));
    mark(&mut z, "winter_march:thanks");
    assert!(talk(&mut z, id, NIB, "answer").contains("from the hands"));
    // neither the letter nor the sprig's here, without their packs
    assert!(talk(&mut z, id, DAGNA, "letter").contains("Nobody writes"));
    let marit = ("keepers_hall", "marit_wray", "marit");
    assert!(talk(&mut z, id, marit, "sprig").contains("a green bit"));
    lua::stop();
}

#[test]
fn a_letter_thats_late() {
    let mut z = Zones::load_with(
        &["high_fells", "old_trade_road"],
        &[
            (
                "packs/zz/pack.toml",
                "name = \"zz\"\nversion = \"1.0.0\"\ndescription = \"x\"\nrequires = \">=1\"\norigin = \"x\"\n",
            ),
            (
                "packs/zz/zz.lua",
                "sm.define.item{ id = 'letter', like = 486, name = 'old letter', desc = 'x', tags = { 'post_high_fells' } }",
            ),
        ],
    );
    let id = enter(&mut z, "Ann", &fell("winch"), 33);
    assert!(
        ask(&mut z, id, "winch", "dagna_deepdelve", "dagna", "letter").contains("Nobody writes")
    );
    z.give(id, "zz:letter", 1);
    let before = z.exp(id);
    assert!(ask(&mut z, id, "winch", "dagna_deepdelve", "dagna", "letter").contains("her writing"));
    assert_eq!(z.exp(id) - before, 60_000);
    assert_eq!(z.has(id, "zz:letter"), 0);
    assert!(ask(&mut z, id, "winch", "dagna_deepdelve", "dagna", "letter").contains("pinned up"));
    lua::stop();
}
