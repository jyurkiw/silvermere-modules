//! The Shut Wood's quests, each from the asking to the pay, and the main story in one go.

use crate::realm_zones::Zones;
use crate::west_wood_zone::load;
use silvermere_engine::{SessionId, lua};

/// A character who can carry what they're paid.
pub fn enter(z: &mut Zones, name: &str, room: &str, level: u16) -> SessionId {
    let id = z.enter(name, room, level);
    let p = crate::casting::plr(&mut z.w, id);
    (p.basstr, p.str) = (200, 200);
    id
}

fn at(z: &mut Zones, id: SessionId, room: &str) -> String {
    z.go(id, &format!("west_wood:{room}"))
}

const PEOPLE: [(&str, &str); 11] = [
    ("camp", "hob_tarrant"),
    ("healers_tent", "mother_pym"),
    ("cook_fire", "big_nell"),
    ("kern_store", "dickon_marl"),
    ("verderers_lodge", "maud_verrill"),
    ("reels_cottage", "tib_reel"),
    ("mill_loft", "jennet_pask"),
    ("the_belfry", "sexton_orme"),
    ("elders_hut", "sister_elder"),
    ("tally_hut", "dilly_crouch"),
    ("toolmaker", "jem_adze"),
];

fn ask(z: &mut Zones, id: SessionId, room: &str, line: &str) -> String {
    at(z, id, room);
    // a room fills with its people in a round or so: not in a test that has no rounds
    let here = z.here(id);
    if z.w.room_state[&here].monsters.iter().all(|m| m.0 == 0) {
        let who = PEOPLE.iter().find(|p| p.0 == room).unwrap().1;
        z.spawn(here, &format!("west_wood:{who}"));
    }
    let said = z.say(id, &format!("ask {line}"));
    println!("{line}: {said}");
    said
}

fn kill(z: &mut Zones, id: SessionId, kind: &str, n: u32) {
    z.kill(id, &format!("west_wood:{kind}"), n);
}

fn starts(z: &mut Zones, id: SessionId, room: &str, line: &str, name: &str) {
    let said = ask(z, id, room, line);
    assert!(
        said.contains(&format!("Quest started: {name}")),
        "{line}: {said}"
    );
}

fn pays(z: &mut Zones, id: SessionId, room: &str, line: &str, name: &str, exp: i64) {
    let before = z.exp(id);
    let said = ask(z, id, room, line);
    assert!(
        said.contains(&format!("Quest complete: {name}")),
        "{line}: {said}"
    );
    assert_eq!(z.exp(id) - before, exp, "{name}");
}

fn waits(z: &mut Zones, id: SessionId, room: &str, line: &str) {
    let said = ask(z, id, room, line);
    assert!(
        !said.contains("Quest complete") && !said.contains("Quest started"),
        "{said}"
    );
}

/// Everything from the cold hearth to Sister Elder's last word, short of the tree.
fn to_the_tree(z: &mut Zones, id: SessionId) {
    starts(z, id, "camp", "hob work", "The Cold Hearth");
    waits(z, id, "camp", "hob work");
    kill(z, id, "thornling", 12);
    at(z, id, "hearth_3");
    waits(z, id, "camp", "hob stacks");
    at(z, id, "hearth_4");
    pays(z, id, "camp", "hob stacks", "The Cold Hearth", 20_000);

    starts(z, id, "camp", "hob brothers", "Three Who Went for Wood");
    at(z, id, "gallows_oak");
    assert!(z.say(id, "take axe").contains("HATCHET"));
    assert!(z.say(id, "take hatchet").contains("ease the hatchet"));
    let twice = z.say(id, "take the hatchet");
    assert!(twice.contains("already"), "{twice}");
    assert_eq!(z.has(id, "west_wood:notched_hatchet"), 1);
    waits(z, id, "camp", "hob brothers");
    ask(z, id, "kern_store", "dickon amos");
    pays(
        z,
        id,
        "camp",
        "hob brothers",
        "Three Who Went for Wood",
        30_000,
    );
    assert_eq!(z.has(id, "west_wood:notched_hatchet"), 0);

    starts(z, id, "camp", "hob rooker", "The Toll");
    waits(z, id, "verderers_lodge", "maud map");
    kill(z, id, "gib_rooker", 1);
    z.give(id, "west_wood:verderers_map", 1);
    waits(z, id, "camp", "hob rooker");
    waits(z, id, "verderers_lodge", "maud wolves");
    pays(z, id, "verderers_lodge", "maud map", "The Toll", 45_000);

    starts(z, id, "verderers_lodge", "maud wolves", "The Grey Dam");
    kill(z, id, "grey_dam", 1);
    z.give(id, "west_wood:dam_collar", 1);
    waits(z, id, "reels_cottage", "tib thread");
    pays(
        z,
        id,
        "verderers_lodge",
        "maud wolves",
        "The Grey Dam",
        55_000,
    );

    starts(
        z,
        id,
        "reels_cottage",
        "tib thread",
        "What the Thread Is For",
    );
    kill(z, id, "hollow_spinner", 10);
    at(z, id, "the_larder");
    waits(z, id, "reels_cottage", "tib thread");
    z.give(id, "west_wood:grey_thread", 3);
    pays(
        z,
        id,
        "reels_cottage",
        "tib thread",
        "What the Thread Is For",
        65_000,
    );

    starts(z, id, "mill_loft", "jennet neighbours", "Nobody at Home");
    at(z, id, "the_green");
    at(z, id, "the_nave");
    z.give(id, "west_wood:hollin_key", 5);
    pays(
        z,
        id,
        "mill_loft",
        "jennet neighbours",
        "Nobody at Home",
        75_000,
    );

    starts(z, id, "mill_loft", "jennet reeve", "The Reeve's Count");
    waits(z, id, "the_belfry", "orme roots");
    kill(z, id, "reeve", 1);
    z.give(id, "west_wood:reeves_book", 1);
    pays(
        z,
        id,
        "mill_loft",
        "jennet reeve",
        "The Reeve's Count",
        80_000,
    );

    starts(z, id, "the_belfry", "orme roots", "Under the Floor");
    waits(z, id, "elders_hut", "elder asking");
    kill(z, id, "bootlace_king", 1);
    z.give(id, "west_wood:heartrot", 1);
    pays(
        z,
        id,
        "the_belfry",
        "orme roots",
        "Under the Floor",
        100_000,
    );

    starts(z, id, "elders_hut", "elder yews", "Those Who Ask");
    kill(z, id, "father_yew", 1);
    kill(z, id, "asker", 8);
    z.give(id, "west_wood:yew_cup", 1);
    pays(z, id, "elders_hut", "elder yews", "Those Who Ask", 120_000);
    starts(z, id, "elders_hut", "elder alder", "What Word");
}

const ENDS: [(&str, &str, &str); 3] = [
    ("enough", "quiet", "quiet_mantle"),
    ("cut", "cut", "hearts_blood"),
    ("want", "asks", "askers_branch"),
];

// She's fought, then she can hear, and each who fought says what they've to say.
#[test]
fn the_main_story_goes_from_the_cold_hearth_to_mother_alder() {
    let mut z = load();
    for (n, (word, mark, item)) in ENDS.iter().enumerate() {
        let name = ["Ann", "Bea", "Cat"][n];
        let id = enter(&mut z, name, "west_wood:gap", 21);
        to_the_tree(&mut z, id);
        at(&mut z, id, "mother_alder");
        kill(&mut z, id, "mother_alder", 1);
        // the greeting, and what she says of the boy
        for word in ["boy", "word", "seal"] {
            assert!(!z.say(id, &format!("ask old {word}")).is_empty());
        }
        let before = z.exp(id);
        let said = z.say(id, &format!("ask old {word}"));
        println!("{said}");
        assert!(said.contains("Quest complete: What Word"), "{said}");
        assert_eq!(z.exp(id) - before, 280_000);
        assert_eq!(z.has(id, &format!("west_wood:{item}")), 1);
        assert_eq!(z.has(id, "west_wood:alder_sprig"), 1);
        // it's said once
        let again = z.say(id, &format!("ask old {word}"));
        assert!(again.contains("You've told me"), "{again}");
        assert_eq!(z.has(id, "west_wood:alder_sprig"), 1);
        assert!(marks(
            &mut z,
            name,
            &["alder", &format!("alder_{mark}"), "hollinby"]
        ));
        // and people have heard
        assert!(ask(&mut z, id, "camp", "hob work").contains("half a yard"));
        assert!(!ask(&mut z, id, "elders_hut", "elder alder").contains("There's soup"));
    }
    lua::stop();
}

fn marks(z: &mut Zones, name: &str, marks: &[&str]) -> bool {
    marks.iter().all(|m| {
        crate::old_trade_road_raid::ask::<bool>(
            &mut z.w,
            &format!(
                "(function() for _, p in ipairs(sm.players()) do if p.name == '{name}' then \
                 return sm.require('packs.realm.realm').has(p, 'west_wood:{m}') end end end)()"
            ),
        )
    })
}

#[test]
fn nobody_is_given_what_they_arent_ready_for() {
    let mut z = load();
    let id = enter(&mut z, "Ann", "west_wood:camp", 14);
    waits(&mut z, id, "camp", "hob work");
    waits(&mut z, id, "healers_tent", "pym ears");
    waits(&mut z, id, "cook_fire", "nell bacon");
    waits(&mut z, id, "verderers_lodge", "maud wolves");
    waits(&mut z, id, "verderers_lodge", "maud pale");
    waits(&mut z, id, "mill_loft", "jennet neighbours");
    waits(&mut z, id, "mill_loft", "jennet bees");
    waits(&mut z, id, "elders_hut", "elder trees");
    // Amos's hatchet isn't theirs to take, and the bees want names
    at(&mut z, id, "gallows_oak");
    assert!(z.say(id, "take hatchet").contains("It's his"));
    at(&mut z, id, "eldest_hive");
    assert!(z.say(id, "tell the bees").contains("the names"));
    lua::stop();
}

#[test]
fn the_camps_other_errands() {
    let mut z = load();
    let id = enter(&mut z, "Ann", "west_wood:camp", 17);
    starts(
        &mut z,
        id,
        "healers_tent",
        "pym ears",
        "Something to Listen With",
    );
    let stumps: Vec<String> = z
        .names(silvermere_script::Kind::Room, "west_wood")
        .into_iter()
        .map(|(name, _)| name)
        .filter(|n| z.w.rooms[&z.room(&format!("west_wood:{n}"))].name == "An Elder Stump")
        .collect();
    assert!(stumps.len() >= 4, "{stumps:?}");
    for s in &stumps {
        at(&mut z, id, s);
        clear(&mut z, id);
        let took = z.say(id, "take ears");
        assert!(took.contains("cold kiss"), "{took}");
        assert!(z.say(id, "take ears").contains("good ones"));
    }
    assert_eq!(z.has(id, "west_wood:ladys_ear"), stumps.len());
    pays(
        &mut z,
        id,
        "healers_tent",
        "pym ears",
        "Something to Listen With",
        15_000,
    );
    z.give(id, "west_wood:ladys_ear", 4);
    let before = z.exp(id);
    ask(&mut z, id, "healers_tent", "pym ears");
    assert_eq!(z.exp(id) - before, 400);

    starts(&mut z, id, "cook_fire", "nell bacon", "Bacon");
    kill(&mut z, id, "old_sow", 1);
    z.give(id, "west_wood:sow_tusk", 1);
    pays(&mut z, id, "cook_fire", "nell bacon", "Bacon", 20_000);
    assert_eq!(z.has(id, "west_wood:tusk_charm"), 1);
    lua::stop();
}

/// Takes every monster out of the room she's in.
fn clear(z: &mut Zones, id: SessionId) {
    let r = z.here(id);
    crate::old_trade_road_raid::run(
        &mut z.w,
        &format!(
            "for _, m in ipairs(sm.room.monsters({}, {})) do m:despawn('test') end",
            r.map.0, r.room
        ),
    );
}

#[test]
fn the_other_quests_of_the_wood() {
    let mut z = load();
    let id = enter(&mut z, "Ann", "west_wood:camp", 21);
    to_the_tree(&mut z, id);

    // Maud's
    starts(&mut z, id, "verderers_lodge", "maud pale", "The Deer Pale");
    for r in ["pale_break_1", "pale_break_2", "pale_break_3"] {
        at(&mut z, id, r);
        let here = z.here(id);
        z.spawn(here, "west_wood:grey_wolf");
        assert!(z.say(id, "mend the pale").contains("kneel"));
        clear(&mut z, id);
        assert!(z.say(id, "mend pale").contains("knock on the post"));
    }
    pays(
        &mut z,
        id,
        "verderers_lodge",
        "maud pale",
        "The Deer Pale",
        25_000,
    );
    assert_eq!(z.has(id, "west_wood:verderers_boots"), 1);
    starts(
        &mut z,
        id,
        "verderers_lodge",
        "maud tokens",
        "Who Went Down",
    );
    at(&mut z, id, "the_dry_end");
    kill(&mut z, id, "drowned_drover", 40);
    assert_eq!(z.has(id, "west_wood:dispatch_bag"), 1);
    z.give(id, "west_wood:army_token", 6);
    pays(
        &mut z,
        id,
        "verderers_lodge",
        "maud tokens",
        "Who Went Down",
        40_000,
    );

    // Tib's
    starts(&mut z, id, "reels_cottage", "tib thrum", "The Other Weaver");
    kill(&mut z, id, "thrum", 1);
    z.give(id, "west_wood:thrum_shuttle", 1);
    pays(
        &mut z,
        id,
        "reels_cottage",
        "tib thrum",
        "The Other Weaver",
        45_000,
    );

    // the bees'
    starts(&mut z, id, "mill_loft", "jennet bees", "Telling the Bees");
    at(&mut z, id, "eldest_hive");
    clear(&mut z, id);
    assert!(z.say(id, "tell the bees").contains("the noise stops"));
    pays(
        &mut z,
        id,
        "mill_loft",
        "jennet bees",
        "Telling the Bees",
        30_000,
    );

    // the trees'
    starts(
        &mut z,
        id,
        "elders_hut",
        "elder trees",
        "Nobody Thanked the Trees",
    );
    for (r, line) in [
        ("old_harry", "thank harry"),
        ("gallows_oak", "thank you"),
        ("fallen_beech", "thank the beech"),
        ("kings_oak", "thank"),
    ] {
        at(&mut z, id, r);
        let said = z.say(id, line);
        assert!(said.contains(": done"), "{line}: {said}");
    }
    pays(
        &mut z,
        id,
        "elders_hut",
        "elder trees",
        "Nobody Thanked the Trees",
        45_000,
    );
    lua::stop();
}

// The letter's another zone's: here it's a stand-in, found by its name.
#[test]
fn jennet_gets_her_letter() {
    let mut z = Zones::load_with(
        &["west_wood", "old_trade_road"],
        &[
            ("test.lua", "sm.on('do', function() CODE() end)"),
            (
                "letter.lua",
                "sm.define.item{ id = 'letter', like = 1100, name = 'letter to Jennet Pask', desc = { 'A letter.' } } LETTER = sm.id.item('letter')",
            ),
        ],
    );
    let id = enter(&mut z, "Ann", "west_wood:mill_loft", 18);
    assert!(ask(&mut z, id, "mill_loft", "jennet letter").contains("who'd bring it"));
    crate::old_trade_road_raid::run(&mut z.w, "sm.players()[1]:give(LETTER)");
    let before = z.exp(id);
    assert!(ask(&mut z, id, "mill_loft", "jennet letter").contains("By apple time"));
    assert_eq!(z.exp(id) - before, 15_000);
    assert_eq!(z.has(id, "west_wood:pasks_ring"), 1);
    assert!(marks(&mut z, "Ann", &["letter", "post"]));
    assert!(ask(&mut z, id, "mill_loft", "jennet letter").contains("in her apron"));
    assert_eq!(z.exp(id) - before, 15_000);
    lua::stop();
}
