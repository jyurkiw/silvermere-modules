//! Highcrown played: the way in, the seals of the eight wards, the king, and everybody's own
//! troubles, each quest from its asking to its pay.

use crate::casting::plr;
use crate::realm_zones::Zones;
use crate::royal_city_zone::load;
use silvermere_engine::SessionId;
use silvermere_engine::lua::{self, rooms};
use silvermere_engine::movement::move_user::move_user;

fn city(name: &str) -> String {
    format!("royal_city:{name}")
}

/// Asks somebody at home about something.
pub fn ask(z: &mut Zones, id: SessionId, room: &str, who: &str, name: &str, word: &str) -> String {
    z.go(id, &city(room));
    let (key, kind) = (z.room(&city(room)), z.kind(&city(who)));
    let there = z.w.room_state[&key].monsters.iter().any(|m| {
        z.w.active_monsters
            .peek(*m)
            .is_some_and(|a| a.knownnum == kind)
    });
    if !there {
        z.spawn(key, &city(who));
    }
    z.say(id, &format!("ask {name} {word}"))
}

/// A step that way, in the engine's order (n, s, e, w, ne, nw, se, sw), and what they saw.
pub fn walk(z: &mut Zones, id: SessionId, dir: i16) -> String {
    z.seen(id);
    move_user(&mut z.w, id, dir, 0);
    rooms::run_queued(&mut z.w);
    z.seen(id)
}

/// A quest: who gives it and the word for it, what's killed, seen and brought, and its pay in
/// thousands.
pub struct Quest(
    &'static str,
    &'static str,
    &'static str,
    &'static str,
    &'static [(&'static str, u32)],
    &'static [&'static str],
    &'static [(&'static str, u32)],
    i64,
);

pub const SEALS: [Quest; 9] = [
    Quest(
        "gatehouse",
        "quill",
        "quill",
        "post",
        &[("tollman", 11), ("toll_sergeant", 1)],
        &["sorting_house"],
        &[("sorting_key", 1)],
        120,
    ),
    Quest(
        "weigh_house",
        "joan_tully",
        "tully",
        "seal",
        &[("measure_man", 12)],
        &["granary_floor"],
        &[("false_weight", 4)],
        170,
    ),
    Quest(
        "guildmistress",
        "hild_arkwright",
        "hild",
        "seal",
        &[("press_ganger", 14)],
        &[],
        &[("press_list", 1)],
        200,
    ),
    Quest(
        "harbour_reeve",
        "moll_carver",
        "moll",
        "seal",
        &[("night_lighterman", 14)],
        &["chain_house"],
        &[("bill_of_lading", 1)],
        230,
    ),
    Quest(
        "sextons_hut",
        "sister_ebba",
        "ebba",
        "seal",
        &[("grave_robber", 10), ("restless_conscript", 8)],
        &["plague_pit"],
        &[("coffin_plate", 3)],
        260,
    ),
    Quest(
        "kings_archive",
        "piers_lorimer",
        "piers",
        "seal",
        &[("bound_librarian", 8), ("ink_familiar", 8)],
        &["provosts_study"],
        &[("cut_page", 1)],
        300,
    ),
    Quest(
        "rooks_kitchen",
        "mother_rook",
        "rook",
        "seals",
        &[("crow_boy", 8), ("knife_sister", 8)],
        &["rookery_foot"],
        &[("crow_ledger", 1)],
        320,
    ),
    Quest(
        "penhallow_parlour",
        "isaura_penhallow",
        "isaura",
        "seal",
        &[("masked_footman", 18)],
        &["verrel_hall"],
        &[("verrel_book", 1)],
        360,
    ),
    Quest(
        "heralds_office",
        "tobias_venn",
        "tobias",
        "petition",
        &[("council_halberdier", 12)],
        &[],
        &[],
        150,
    ),
];
pub const KING: [Quest; 2] = [
    Quest(
        "throne",
        "king_aldric",
        "aldric",
        "mud",
        &[("cellar_guard", 11), ("hand_clerk", 1)],
        &["marshals_box", "five_chairs"],
        &[("marshals_letters", 1)],
        1100,
    ),
    Quest(
        "throne",
        "king_aldric",
        "aldric",
        "council",
        &[("chancellor_thane", 1)],
        &[],
        &[("gate_handle", 1)],
        450,
    ),
];
const OTHERS: [Quest; 19] = [
    Quest(
        "guard_room",
        "bram_colley",
        "bram",
        "strake",
        &[("hob_strake", 1)],
        &[],
        &[],
        120,
    ),
    Quest(
        "dog_house",
        "hepsy_marl",
        "hepsy",
        "dogs",
        &[("ward_mastiff", 10)],
        &[],
        &[("mastiff_collar", 5)],
        90,
    ),
    Quest(
        "oddies_bakery",
        "wat_oddie",
        "wat",
        "flour",
        &[("bread_runner", 10)],
        &[],
        &[("flour_sack", 5)],
        100,
    ),
    Quest(
        "clerk_market",
        "percival_rudge",
        "percival",
        "fine",
        &[("factor_mould", 1)],
        &[],
        &[],
        130,
    ),
    Quest(
        "nell_strands",
        "nell_strand",
        "nell",
        "pennies",
        &[("drowned_man", 12)],
        &[],
        &[("river_penny", 6)],
        110,
    ),
    Quest(
        "reeds_shed",
        "abel_reed",
        "abel",
        "bite",
        &[("old_chain", 1)],
        &[],
        &[],
        170,
    ),
    Quest(
        "toymakers",
        "ned_fettle",
        "ned",
        "clay",
        &[("clay_journeyman", 12)],
        &[],
        &[("clay_tongue", 5)],
        110,
    ),
    Quest(
        "toymakers",
        "ned_fettle",
        "ned",
        "piece",
        &[("masters_piece", 1)],
        &[],
        &[],
        160,
    ),
    Quest(
        "rooks_kitchen",
        "mother_rook",
        "rook",
        "stove",
        &[("jack_halter", 1)],
        &[],
        &[],
        210,
    ),
    Quest(
        "doctor_fens",
        "herbalist_fen",
        "fen",
        "cough",
        &[("bone_picker", 12)],
        &[],
        &[("marrow_gland", 4)],
        120,
    ),
    Quest(
        "sextons_hut",
        "sister_ebba",
        "ebba",
        "almoner",
        &[("almoner_crewe", 1)],
        &[],
        &[],
        200,
    ),
    Quest(
        "bell_tower",
        "luke_amory",
        "luke",
        "roof",
        &[("temple_gargoyle", 12)],
        &["gargoyle_ledge"],
        &[],
        120,
    ),
    Quest(
        "kings_archive",
        "piers_lorimer",
        "piers",
        "index",
        &[("the_index", 1)],
        &[],
        &[],
        210,
    ),
    Quest(
        "warrenders_room",
        "tib_warrender",
        "tib",
        "thesis",
        &[("failed_student", 8), ("ink_familiar", 8)],
        &[],
        &[("thesis_page", 6)],
        130,
    ),
    Quest(
        "nightmens_hut",
        "gil_sparrow",
        "gil",
        "fat",
        &[("suet_ghast", 14)],
        &["broken_sluice"],
        &[],
        130,
    ),
    Quest(
        "nightmens_hut",
        "gil_sparrow",
        "gil",
        "mother",
        &[("mother_suet", 1)],
        &[],
        &[],
        180,
    ),
    Quest(
        "penhallow_parlour",
        "isaura_penhallow",
        "isaura",
        "verrel",
        &[("maud_verrel", 1)],
        &[],
        &[],
        230,
    ),
    Quest(
        "gardeners_ladder",
        "silas_thorne",
        "silas",
        "hedge",
        &[("topiary_beast", 14)],
        &["hedge_heart"],
        &[],
        150,
    ),
    Quest(
        "picture_room",
        "agnes_lisle",
        "agnes",
        "stairs",
        &[("portrait_shade", 14)],
        &["queens_room"],
        &[],
        160,
    ),
];
const KITCHEN: Quest = Quest(
    "great_kitchen",
    "martha_dunn",
    "martha",
    "soup",
    &[("silent_page", 12)],
    &["poisoners_closet"],
    &[("poison_vial", 4)],
    160,
);

/// Plays it through, and checks the experience it pays. What it pays for besides is the test's.
pub fn play(z: &mut Zones, id: SessionId, q: &Quest) -> String {
    let Quest(room, who, name, word, kills, places, brings, pay) = q;
    // the pay of the last one, in gold, is a weight
    plr(&mut z.w, id).coins = Default::default();
    let asked = ask(z, id, room, who, name, word);
    assert!(asked.contains("Quest started"), "{who} {word}: {asked}");
    for (kind, n) in *kills {
        z.go(id, &city("wicket_yard"));
        z.kill(id, &city(kind), *n);
    }
    for place in *places {
        z.go(id, &city(place));
    }
    for (item, n) in *brings {
        // what the kills dropped is on the floor; these are handed over
        let have = z.has(id, &city(item)) as u32;
        z.give(id, &city(item), n.saturating_sub(have));
    }
    let before = z.exp(id);
    let done = ask(z, id, room, who, name, word);
    assert!(done.contains("Quest complete"), "{who} {word}: {done}");
    assert_eq!(z.exp(id) - before, pay * 1000, "{who} {word}");
    done
}

/// A character who may be given any amount of experience: the game stops it at two levels ahead.
pub fn hero(z: &mut Zones, name: &str, room: &str) -> SessionId {
    let id = z.enter(name, &city(room), 40);
    let p = plr(&mut z.w, id);
    (p.basstr, p.str, p.maxwgt) = (250, 250, 30_000);
    z.seen(id);
    id
}

#[test]
fn the_gate_opens_for_the_post() {
    let mut z = load();
    let (gate, stone) = (
        "old_trade_road:northeast_road_20",
        "old_trade_road:northeast_road_19",
    );
    let inside = z.room("royal_city:gate_passage");
    let ann = z.enter("Ann", gate, 26);
    let bob = z.enter("Bob", gate, 26);
    // shut, and a knock gets a hint
    let seen = walk(&mut z, ann, 4);
    assert!(seen.contains("nothing on this side"), "{seen}");
    let seen = z.say(ann, "knock");
    assert!(seen.contains("only for post"), "{seen}");
    assert!(
        z.say(ann, "post letters")
            .contains("nothing to put through")
    );
    // the letters are under the stone, and say what to do with them
    z.go(ann, stone);
    assert!(z.say(ann, "lift stone").contains("bundle"));
    assert_eq!(z.has(ann, "royal_city:post_bundle"), 1);
    assert!(z.say(ann, "lift stone").contains("nothing under"));
    assert!(z.say(ann, "read letters").contains("THE PORTER HAS A FLAP"));
    z.go(ann, gate);
    let seen = z.say(ann, "post letters");
    assert!(seen.contains("\"Post.\""), "{seen}");
    assert_eq!(z.has(ann, "royal_city:post_bundle"), 0);
    // she's in, and so is whoever's quick
    walk(&mut z, ann, 4);
    assert_eq!(z.here(ann), inside);
    walk(&mut z, bob, 4);
    assert_eq!(z.here(bob), inside);
    // a minute later it's shut to him, and never again to her
    z.w.wall += 61;
    walk(&mut z, bob, 7);
    assert_ne!(z.here(bob), inside, "out is always free");
    walk(&mut z, bob, 4);
    assert_ne!(z.here(bob), inside);
    walk(&mut z, ann, 7);
    walk(&mut z, ann, 4);
    assert_eq!(z.here(ann), inside);
    // she can let him in
    walk(&mut z, ann, 7);
    assert!(z.say(ann, "knock").contains("I know that knock"));
    walk(&mut z, bob, 4);
    assert_eq!(z.here(bob), inside);
    lua::stop();
}

#[test]
fn the_eight_seals_the_king_and_everybody_else() {
    let mut z = load();
    let ann = hero(&mut z, "Ann", "gate_passage");
    // nothing out of its order, and no way to the king
    let not_yet = ask(&mut z, ann, "weigh_house", "joan_tully", "tully", "seal");
    assert!(not_yet.contains("starts at the gate"), "{not_yet}");
    z.go(ann, "royal_city:last_antechamber");
    z.say(ann, "open east");
    let seen = walk(&mut z, ann, 2);
    assert!(seen.contains("Is there a petition"), "{seen}");
    let mut exp = 0;
    for q in &SEALS {
        play(&mut z, ann, q);
        exp += q.7;
    }
    for ward in [
        "market", "crafts", "docks", "temple", "scholars", "warrens", "heights",
    ] {
        assert_eq!(
            z.has(ann, &format!("royal_city:seal_{ward}")),
            0,
            "{ward}'s is given in"
        );
    }
    z.go(ann, "royal_city:last_antechamber");
    let door = z.room("royal_city:last_antechamber");
    z.say(ann, "open east");
    walk(&mut z, ann, 2);
    assert_ne!(z.here(ann), door, "the petition opens the doors");
    // the king, and what he asks
    for q in &KING {
        play(&mut z, ann, q);
        exp += q.7;
    }
    assert_eq!(z.has(ann, "royal_city:lion_signet"), 1);
    // no Winter March, so there's nobody to take an answer to
    let seen = ask(&mut z, ann, "throne", "king_aldric", "aldric", "answer");
    assert!(
        seen.contains("The pass is shut") && !seen.contains("Quest started"),
        "{seen}"
    );
    assert_eq!(z.has(ann, "royal_city:kings_answer"), 0);
    for q in OTHERS.iter().chain([&KITCHEN]) {
        play(&mut z, ann, q);
        exp += q.7;
    }
    // the post: only this city's letter, with no other zone installed
    let seen = ask(&mut z, ann, "gatehouse", "quill", "quill", "letters");
    assert!(
        seen.contains("Quest started: The Undelivered Post"),
        "{seen}"
    );
    assert_eq!(z.has(ann, "royal_city:letter_royal_city"), 1);
    assert_eq!(z.has(ann, "royal_city:letter_red_valley"), 0);
    assert!(z.say(ann, "read letter").contains("Leave the lamp"));
    let seen = z.go(ann, "royal_city:tansys_room");
    assert!(seen.contains("Quest started: Leave the Lamp"), "{seen}");
    assert_eq!(z.has(ann, "royal_city:letter_royal_city"), 0);
    z.go(ann, "royal_city:foot_of_the_well");
    let seen = ask(&mut z, ann, "tansys_room", "tansy_rook", "tansy", "letter");
    assert!(seen.contains("Quest complete"), "{seen}");
    let seen = ask(&mut z, ann, "gatehouse", "quill", "quill", "letters");
    assert!(seen.contains("Quest complete"), "{seen}");
    assert_eq!(z.has(ann, "royal_city:porters_cape"), 1);
    exp += 90 + 150;
    println!("{exp},000 experience for the city's quests");
    assert!((5_500..=7_000).contains(&exp), "{exp},000");
    lua::stop();
}

const MARCH: &str = "name = \"winter_march\"\nversion = \"1.0.0\"\ndescription = \"x\"\nrequires = \">=1\"\norigin = \"x\"\n\
    depends = [{ name = \"realm\", source = \"x\" }]\n";
/// As much of the Winter March as the king has to do with.
const MARCH_LUA: &str = r#"
local realm = sm.require('packs.realm.realm')
realm.zone{ pack = 'winter_march', name = 'The Winter March', road = 'pass_road' }
sm.define.item{ id = 'marshals_sword', like = 486, name = 'marshal\'s sword', desc = 'A long black sword.', tags = { 'marshals_sword' } }
sm.command{ word = 'marchdone', min = 9, run = function(p)
    realm.mark(p, 'winter_march:answer')
    realm.mark(p, 'high_fells:bridge')
    realm.mark(p, 'winter_march:post')
end }
"#;

#[test]
fn the_king_answers_his_marshal() {
    let mut z = Zones::load_with(
        &["royal_city", "old_trade_road"],
        &[
            ("packs/winter_march/pack.toml", MARCH),
            ("packs/winter_march/winter_march.lua", MARCH_LUA),
        ],
    );
    let ann = hero(&mut z, "Ann", "gate_passage");
    let talk = |z: &mut Zones| ask(z, ann, "throne", "king_aldric", "aldric", "answer");
    assert!(talk(&mut z).contains("He never wrote"));
    for q in SEALS.iter().chain([&KING[0]]) {
        play(&mut z, ann, q);
    }
    let seen = talk(&mut z);
    assert!(seen.contains("Quest started: The King's Answer"), "{seen}");
    assert_eq!(z.has(ann, "royal_city:kings_answer"), 1);
    assert!(z.say(ann, "read answer").contains("You are relieved"));
    assert!(talk(&mut z).contains("till it's done"));
    // the sword alone isn't enough, nor is the word alone
    z.give(ann, "winter_march:marshals_sword", 1);
    assert!(!talk(&mut z).contains("Quest complete"));
    z.say(ann, "marchdone");
    let before = z.exp(ann);
    let seen = talk(&mut z);
    assert!(seen.contains("Quest complete"), "{seen}");
    assert_eq!(z.has(ann, "winter_march:marshals_sword"), 0);
    // and a million for the bridge
    assert_eq!(z.exp(ann) - before, 9_000_000);
    // a letter for each zone that's there
    ask(&mut z, ann, "gatehouse", "quill", "quill", "letters");
    assert_eq!(
        z.has(ann, "royal_city:letter_winter_march"),
        0,
        "that one has come"
    );
    assert_eq!(z.has(ann, "royal_city:letter_royal_city"), 1);
    lua::stop();
}
