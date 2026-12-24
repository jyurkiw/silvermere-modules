//! The Winter March played: the whole of the story in one go, everybody's own troubles, each quest
//! from its asking to its pay, and what the pack does with and without its neighbours.

use crate::casting::plr;
use crate::realm_zones::Zones;
use crate::winter_march_bosses::the_field_answers;
use crate::winter_march_zone::{PACK, beats, load};
use silvermere_engine::SessionId;
use silvermere_engine::lua;

pub fn march(name: &str) -> String {
    format!("winter_march:{name}")
}

/// Well, and able to carry things: what works a character out anew knows nothing of either.
pub fn fit(z: &mut Zones, id: SessionId) {
    let p = plr(&mut z.w, id);
    (p.hp, p.maxhp) = (30_000, 30_000);
    (p.basstr, p.str, p.maxwgt) = (250, 250, 17_000);
}

fn say(z: &mut Zones, id: SessionId, line: &str) -> String {
    fit(z, id);
    z.say(id, line)
}

fn give(z: &mut Zones, id: SessionId, item: &str, n: u32) {
    fit(z, id);
    z.give(id, &march(item), n);
}

/// Asks somebody at home about something, with nobody else in the room.
pub fn ask(z: &mut Zones, id: SessionId, room: &str, who: &str, name: &str, word: &str) -> String {
    z.go(id, &march(room));
    let (key, kind) = (z.room(&march(room)), z.kind(&march(who)));
    let there = z.w.room_state[&key].monsters.iter().any(|m| {
        z.w.active_monsters
            .peek(*m)
            .is_some_and(|a| a.knownnum == kind)
    });
    if !there {
        z.spawn(key, &march(who));
    }
    fit(z, id);
    z.say(id, &format!("ask {name} {word}"))
}

/// Takes every monster out of a room.
pub fn clear(z: &mut Zones, room: &str) {
    let key = z.room(&march(room));
    let here: Vec<_> =
        z.w.room_state
            .get(&key)
            .map(|r| r.monsters.iter().copied().filter(|m| m.0 != 0).collect())
            .unwrap_or_default();
    for m in here {
        silvermere_engine::monsters::owned::despawn(&mut z.w, m);
    }
}

/// Goes somewhere with nobody in it, and says something.
fn there(z: &mut Zones, id: SessionId, room: &str, line: &str) -> String {
    z.go(id, &march(room));
    clear(z, room);
    say(z, id, line)
}

/// Kills so many of each, somewhere out of everybody's way.
fn kill(z: &mut Zones, id: SessionId, kinds: &[(&str, u32)]) {
    fit(z, id);
    z.go(id, &march("last_farm"));
    for (kind, n) in kinds {
        z.kill(id, &march(kind), *n);
        fit(z, id);
    }
}

/// The last asking: it's finished, and pays so many thousands.
pub fn paid(
    z: &mut Zones,
    id: SessionId,
    who: (&str, &str, &str, &str),
    name: &str,
    thousands: i64,
) -> String {
    let before = z.exp(id);
    let seen = ask(z, id, who.0, who.1, who.2, who.3);
    assert!(
        seen.contains(&format!("Quest complete: {name}")),
        "{name}: {seen}"
    );
    assert_eq!(z.exp(id) - before, thousands * 1000, "{name}");
    seen
}

pub fn begun(z: &mut Zones, id: SessionId, who: (&str, &str, &str, &str), name: &str) -> String {
    let seen = ask(z, id, who.0, who.1, who.2, who.3);
    assert!(
        seen.contains(&format!("Quest started: {name}")),
        "{name}: {seen}"
    );
    let again = ask(z, id, who.0, who.1, who.2, who.3);
    assert!(!again.contains("Quest"), "{name}, asked twice: {again}");
    seen
}

pub const ORLA: (&str, &str, &str) = ("north_porch", "orla", "orla");
const YSOLDE: (&str, &str, &str) = ("still_place", "ysolde", "ysolde");
const RAGNA: (&str, &str, &str) = ("half_hall", "ragna", "ragna");
pub const FINCH: (&str, &str, &str) = ("wills_place", "will_finch", "finch");
const BRANNOCK: (&str, &str, &str) = ("drill_barn", "brannock", "brannock");
const PHILIPPA: (&str, &str, &str) = ("hospice_chapel", "philippa", "philippa");
pub const ASH: (&str, &str, &str) = ("marshals_room", "ash", "ash");
const KIT: (&str, &str, &str) = ("north_window", "kit_ludd", "kit");
const MARGET: (&str, &str, &str) = ("refectory", "marget", "marget");
const JONAS: (&str, &str, &str) = ("vestry", "jonas", "jonas");
const ANSEL: (&str, &str, &str) = ("thwaites_camp", "ansel", "ansel");
const DAVY: (&str, &str, &str) = ("pontoons", "davy", "davy");
const BESS: (&str, &str, &str) = ("cold_forge", "bess", "bess");
const COAT: (&str, &str, &str) = ("coats_cottage", "the_coat", "coat");

pub fn of(
    who: (&'static str, &'static str, &'static str),
    word: &'static str,
) -> (&'static str, &'static str, &'static str, &'static str) {
    (who.0, who.1, who.2, word)
}

/// The story as far as the answer, which there's more than one way to come by.
pub fn as_far_as_the_answer(z: &mut Zones, ann: SessionId) {
    // the snow
    begun(z, ann, of(ORLA, "bread"), "Bread for Four Thousand");
    kill(z, ann, &[("snow_tick", 6), ("snowed_carter", 6)]);
    assert!(there(z, ann, "tally_wagon", "take waybill").contains("quartermaster's copies"));
    assert!(there(z, ann, "lead_wagon", "take waybill").contains("off its spike"));
    assert!(say(z, ann, "read waybill").contains("J. TALLOW"));
    paid(z, ann, of(ORLA, "bread"), "Bread for Four Thousand", 600);
    begun(z, ann, of(ORLA, "bread"), "Cold Hands");
    kill(z, ann, &[("wagon_master", 1)]);
    paid(z, ann, of(YSOLDE, "knocking"), "Cold Hands", 800);

    // the field
    begun(z, ann, of(PHILIPPA, "roll"), "Twenty-Two Nights");
    kill(z, ann, &[("nameless_pike", 15), ("lost_drummer", 1)]);
    while z.has(ann, &march("roll_leaf")) < 4 {
        give(z, ann, "roll_leaf", 1);
    }
    paid(z, ann, of(PHILIPPA, "roll"), "Twenty-Two Nights", 1000);
    assert!(ask(z, ann, FINCH.0, FINCH.1, FINCH.2, "terms").contains("one glove"));
    begun(z, ann, of(ORLA, "father"), "One Glove");
    let seen = there(z, ann, "wills_place", "give glove to finch");
    assert!(seen.contains("Is she warm?"), "{seen}");
    assert_eq!(z.has(ann, &march("fathers_glove")), 0);
    paid(z, ann, of(ORLA, "father"), "One Glove", 1200);

    // the hillmen
    begun(z, ann, of(FINCH, "hillmen"), "The Last Hearth");
    kill(z, ann, &[("hill_reaver", 6), ("ash_wife", 6)]);
    for hearth in ["wolf_hearth", "hart_hearth", "long_hearth"] {
        let seen = there(z, ann, hearth, "dig in ash");
        assert!(seen.contains("wrap it in moss"), "{hearth}: {seen}");
        let seen = say(z, ann, "dig ash");
        assert!(
            seen.contains("had this one's"),
            "{hearth}, only once: {seen}"
        );
    }
    paid(z, ann, of(RAGNA, "crown"), "The Last Hearth", 1500);
    begun(z, ann, of(RAGNA, "crown"), "We Will Send");
    kill(z, ann, &[("glass_pike", 7), ("cold_drake", 7)]);
    assert!(there(z, ann, "old_post", "take stave").contains("draw it out"));
    paid(z, ann, of(RAGNA, "crown"), "We Will Send", 1800);

    // the wall
    begun(z, ann, of(BRANNOCK, "sentry"), "The Word for the Night");
    z.go(ann, &march("guardroom"));
    assert!(say(z, ann, "read board").contains("ORCHARD"));
    for post in ["wall_west_end", "bastion", "wall_gate", "far_hole"] {
        assert!(there(z, ann, post, "relief").contains("GIVE THE WORD"));
        assert!(say(z, ann, "say orchard").contains("The pike goes up"));
        say(z, ann, "dismiss");
        beats(z, 4);
        assert!(z.seen(ann).contains("done"), "{post}");
    }
    paid(
        z,
        ann,
        of(BRANNOCK, "sentry"),
        "The Word for the Night",
        2000,
    );

    // the hall
    begun(z, ann, of(FINCH, "adjutant"), "No Post Today");
    kill(z, ann, &[("marshals_own", 14), ("adjutant", 1)]);
    assert_eq!(z.has(ann, &march("day_book")), 1, "it was on him");
    paid(z, ann, of(FINCH, "adjutant"), "No Post Today", 2500);
    // asked once: with the king's letter on them already, a second asking pays
    let seen = ask(z, ann, ORLA.0, ORLA.1, ORLA.2, "answer");
    assert!(seen.contains("Quest started: An Answer"), "{seen}");
}

/// Everybody's name, and the player's own.
fn signed_by_all(z: &mut Zones, ann: SessionId) {
    for who in [YSOLDE, RAGNA, BRANNOCK, PHILIPPA, KIT] {
        ask(z, ann, who.0, who.1, who.2, "sign");
    }
    assert!(say(z, ann, "sign sheet").contains("still names to come"));
    let seen = ask(z, ann, MARGET.0, MARGET.1, MARGET.2, "sign");
    assert!(seen.contains("My Abel says"), "{seen}");
    assert!(say(z, ann, "sign sheet").contains("sign it: Ann"));
    assert_eq!(z.has(ann, &march("relief_answer")), 1);
}

/// From the Marshal's door to the end.
pub fn as_far_as_the_end(z: &mut Zones, ann: SessionId) {
    begun(z, ann, of(ASH, "answer"), "Here");
    kill(z, ann, &[("hollow_coat", 8), ("crownsman", 8)]);
    kill(z, ann, &[("hollow_king", 1)]);
    assert_eq!(z.has(ann, &march("hollow_crown")), 1);
    let seen = paid(z, ann, of(ORLA, "here"), "Here", 13_000);
    assert!(seen.contains("It's grown back"), "{seen}");
    assert!(seen.contains("DIS... MISS"), "{seen}");

    begun(z, ann, of(YSOLDE, "stop"), "You Can Stop Now");
    let seen = there(z, ann, "lead_wagon", "knock");
    assert!(seen.contains("Who's there?"), "{seen}");
    paid(z, ann, of(YSOLDE, "stop"), "You Can Stop Now", 1000);
    begun(z, ann, of(RAGNA, "crown"), "It Was Sent");
    let seen = there(z, ann, "old_post", "put stave on cairn");
    assert!(seen.contains("WE WILL SEND"), "{seen}");
    assert_eq!(z.has(ann, &march("hollow_crown")), 0);
    paid(z, ann, of(RAGNA, "crown"), "It Was Sent", 1600);
}

/// With no Highcrown there's no king to write. It can still be finished, by an honest answer.
#[test]
fn the_story_from_the_porch_to_the_hill_and_back() {
    let mut z = load();
    let ann = z.enter("Ann", &march("north_porch"), 39);
    let seen = ask(&mut z, ann, ORLA.0, ORLA.1, ORLA.2, "bread");
    assert!(seen.contains("Not yet"), "{seen}");
    plr(&mut z.w, ann).level = 50;
    as_far_as_the_answer(&mut z, ann);
    signed_by_all(&mut z, ann);
    paid(&mut z, ann, of(ORLA, "answer"), "An Answer", 1500);
    begun(&mut z, ann, of(ORLA, "marshal"), "In His Own Hand");
    // lost, and copied fair
    assert!(say(&mut z, ann, "drop relief's answer").contains("dropped"));
    clear(&mut z, "marshals_room");
    let seen = ask(&mut z, ann, ASH.0, ASH.1, ASH.2, "post");
    assert!(seen.contains("thank you for coming up"), "{seen}");
    let seen = ask(&mut z, ann, ORLA.0, ORLA.1, ORLA.2, "marshal");
    assert!(seen.contains("made two"), "{seen}");
    let seen = paid(&mut z, ann, of(ASH, "post"), "In His Own Hand", 5000);
    assert!(seen.contains("writing to the wrong man"), "{seen}");
    assert!(seen.contains("somewhere that somebody's glad"), "{seen}");
    assert_eq!(z.has(ann, &march("marshals_sword")), 1);
    assert_eq!(z.has(ann, &march("relief_answer")), 0);
    as_far_as_the_end(&mut z, ann);
    lua::stop();
}

const HELPER: &str = r#"
local realm = sm.require('packs.realm.realm')
sm.define.item{ id = 'test_answer', like = 486, name = 'test answer', weight = 1, cost = 0, limit = 0, abilities = {}, tags = { 'kings_answer' } }
sm.define.item{ id = 'test_letter', like = 486, name = 'test letter', weight = 1, cost = 0, limit = 0, abilities = {}, tags = { 'post_winter_march' } }
sm.define.item{ id = 'test_steel', like = 486, name = 'test steel', weight = 1, cost = 0, limit = 0, abilities = {}, tags = { 'fell_steel' } }
sm.command{ word = 'domark', min = 6, run = function(p, words) realm.mark(p, words[1]) p:tell('marked') end }
sm.command{ word = 'hasmark', min = 7, run = function(p, words) p:tell(realm.has(p, words[1]) and 'it has' or 'it hasn\'t') end }
"#;

pub fn helped() -> Zones {
    Zones::load_with(
        &[PACK, "old_trade_road"],
        &[("packs/winter_march/zz_helper.lua", HELPER)],
    )
}

/// The king's letter, which another pack makes, is an answer by itself.
#[test]
fn the_kings_letter_does_as_well() {
    let mut z = helped();
    let ann = z.enter("Ann", &march("north_porch"), 50);
    as_far_as_the_answer(&mut z, ann);
    give(&mut z, ann, "test_answer", 1);
    let seen = paid(&mut z, ann, of(ORLA, "answer"), "An Answer", 1500);
    assert!(seen.contains("He actually wrote"), "{seen}");
    for mark in [
        "high_fells:bridge",
        "red_valley:vail",
        "sallow_mere:sluice",
        "west_wood:alder",
    ] {
        say(&mut z, ann, &format!("domark {mark}"));
    }
    begun(&mut z, ann, of(ORLA, "marshal"), "In His Own Hand");
    let seen = paid(&mut z, ann, of(ASH, "post"), "In His Own Hand", 5000);
    for words in ["still crooked", "boatmen", "oranges", "by a mere", "hedger"] {
        assert!(seen.contains(words), "{words}: {seen}");
    }
    assert_eq!(z.has(ann, &march("test_answer")), 0, "he keeps it");
    // another sword for whoever has lost it, and none for whoever hasn't
    assert!(ask(&mut z, ann, ASH.0, ASH.1, ASH.2, "sword").contains("on you"));
    say(&mut z, ann, "drop marshal's sword");
    z.go(ann, &march("north_porch"));
    assert!(ask(&mut z, ann, ASH.0, ASH.1, ASH.2, "sword").contains("second time"));
    the_field_answers(&mut z, ann);
    as_far_as_the_end(&mut z, ann);
    assert!(say(&mut z, ann, "hasmark winter_march:answer").contains("it has\n"));
    assert!(say(&mut z, ann, "hasmark winter_march:thaw").contains("it has\n"));
    lua::stop();
}

type Side = (
    (&'static str, &'static str, &'static str),
    &'static str,
    &'static str,
    &'static [(&'static str, u32)],
    &'static [(&'static str, u32)],
    i64,
);

/// Those that only want something killed or brought.
const PLAIN: [Side; 9] = [
    (
        JONAS,
        "boots",
        "Sixty Pair, Unpaid",
        &[],
        &[("boot_chit", 5)],
        500,
    ),
    (JONAS, "paymaster", "Arrears", &[("paymaster", 1)], &[], 900),
    (
        DAVY,
        "salt",
        "No Work for a Boatman",
        &[],
        &[("blue_salt", 3)],
        700,
    ),
    (
        ANSEL,
        "rent",
        "Rent",
        &[("hoar_spider", 14)],
        &[("measuring_rod", 4)],
        900,
    ),
    (
        ANSEL,
        "landlady",
        "Notice to Quit",
        &[("the_landlady", 1)],
        &[],
        1600,
    ),
    (
        BESS,
        "mine",
        "What's Under the Wall",
        &[("captain_engineer", 1)],
        &[],
        1400,
    ),
    (
        COAT,
        "name",
        "The Name in the Collar",
        &[],
        &[("name_tape", 5)],
        1500,
    ),
    (
        COAT,
        "dinner",
        "Dinner Is Served",
        &[("chamberlain", 1)],
        &[],
        2000,
    ),
    (
        MARGET,
        "ladle",
        "The Cook's Ladle",
        &[],
        &[("cooks_ladle", 1)],
        500,
    ),
];

#[test]
fn everybodys_own_troubles() {
    let mut z = helped();
    let ann = z.enter("Ann", &march("north_porch"), 50);
    for (who, word, name, kills, bring, pays) in PLAIN {
        begun(&mut z, ann, of(who, word), name);
        kill(&mut z, ann, kills);
        for (item, n) in bring {
            give(&mut z, ann, item, *n);
        }
        paid(&mut z, ann, of(who, word), name, pays);
        for (item, _) in bring {
            assert_eq!(z.has(ann, &march(item)), 0, "{name}");
        }
    }
    // once more, for a tenth
    give(&mut z, ann, "boot_chit", 5);
    let before = z.exp(ann);
    ask(&mut z, ann, JONAS.0, JONAS.1, JONAS.2, "boots");
    assert_eq!(z.exp(ann) - before, 50_000);
    // Pell hears of his brother
    z.go(ann, "old_trade_road:fourways_tower_hall");
    assert!(say(&mut z, ann, "ask pell edmund").contains("good scarf"));

    // the letters, read aloud
    begun(&mut z, ann, of(PHILIPPA, "letter"), "The Letter Tree");
    for n in 1..=6 {
        give(&mut z, ann, "unsent_letter", 1);
        let seen = there(&mut z, ann, "letter_tree", "read letter");
        assert!(seen.contains("by its thread"), "{seen}");
        assert_eq!(seen.contains("going back to their places"), n == 6);
    }
    paid(&mut z, ann, of(PHILIPPA, "letter"), "The Letter Tree", 700);

    // half a tune
    begun(&mut z, ann, of(KIT, "dad"), "Older Than My Father");
    assert!(there(&mut z, ann, "third_line", "whistle").contains("does the other half"));
    paid(&mut z, ann, of(KIT, "dad"), "Older Than My Father", 700);

    // the horses
    begun(&mut z, ann, of(BRANNOCK, "horses"), "Nosebags");
    for line in [
        "west_horse_lines",
        "east_horse_lines",
        "north_horse_lines",
        "far_horse_lines",
    ] {
        assert!(there(&mut z, ann, line, "feed horses").contains("done"));
    }
    paid(&mut z, ann, of(BRANNOCK, "horses"), "Nosebags", 700);

    // the watch-fires: nobody leaves one, and something comes to put it out
    begun(&mut z, ann, of(BRANNOCK, "fires"), "The Watch-Fires");
    let braziers = [
        "first_brazier",
        "second_brazier",
        "third_brazier",
        "fourth_brazier",
    ];
    for (n, fire) in braziers.into_iter().enumerate() {
        assert!(there(&mut z, ann, fire, "light fire").contains("nothing in the basket"));
        give(&mut z, ann, "faggot", if n == 0 { 2 } else { 1 });
        assert!(say(&mut z, ann, "light fire").contains("Something's climbing"));
        if n == 0 {
            z.go(ann, &march("over_the_gate"));
            beats(&mut z, 1);
            assert!(z.seen(ann).contains("the fire goes out"));
            there(&mut z, ann, fire, "light fire");
        }
        beats(&mut z, 6);
        assert!(!z.seen(ann).contains("It's taken"), "not with them there");
        clear(&mut z, fire);
        beats(&mut z, 1);
        assert!(z.seen(ann).contains("It's taken"));
    }
    paid(&mut z, ann, of(BRANNOCK, "fires"), "The Watch-Fires", 1000);

    // the note through the hatch, and Skarde: they come after a part of the story
    let seen = ask(&mut z, ann, FINCH.0, FINCH.1, FINCH.2, "bread");
    assert!(!seen.contains("Quest"), "{seen}");
    lua::stop();
}

#[test]
fn rods_ladles_and_what_isnt_anybody_elses_to_take() {
    let mut z = load();
    let ann = z.enter("Ann", &march("north_porch"), 50);
    assert!(there(&mut z, ann, "field_kitchens", "take ladle").contains("isn't yours"));
    begun(&mut z, ann, of(MARGET, "ladle"), "The Cook's Ladle");
    assert!(there(&mut z, ann, "field_kitchens", "take ladle").contains("for Marget"));
    begun(&mut z, ann, of(ANSEL, "rent"), "Rent");
    for room in ["glass_bridge", "ice_shaft", "ice_window", "rent_table"] {
        there(&mut z, ann, room, "take rod");
        assert!(
            say(&mut z, ann, "take rod").contains("only the hole"),
            "{room}"
        );
    }
    assert_eq!(z.has(ann, &march("measuring_rod")), 4);
    lua::stop();
}

#[test]
fn a_hatch_a_forge_and_a_letter() {
    let mut z = helped();
    let ann = z.enter("Ann", &march("north_porch"), 50);
    as_far_as_the_answer(&mut z, ann);
    begun(&mut z, ann, of(FINCH, "bread"), "He Always Says Thank You");
    let seen = there(&mut z, ann, "bread_hatch", "put note in hatch");
    assert!(seen.contains("shakes it, twice"), "{seen}");
    paid(
        &mut z,
        ann,
        of(FINCH, "bread"),
        "He Always Says Thank You",
        800,
    );
    begun(&mut z, ann, of(RAGNA, "skarde"), "Halfburned");
    kill(&mut z, ann, &[("skarde", 1)]);
    paid(&mut z, ann, of(RAGNA, "skarde"), "Halfburned", 1200);

    begun(&mut z, ann, of(BESS, "cold"), "Cold Iron");
    give(&mut z, ann, "test_steel", 1);
    let seen = ask(&mut z, ann, BESS.0, BESS.1, BESS.2, "iron");
    assert!(seen.contains("What's it to be?"), "{seen}");
    ask(&mut z, ann, BESS.0, BESS.1, BESS.2, "staff");
    paid(&mut z, ann, of(BESS, "iron"), "Cold Iron", 1200);
    assert_eq!(z.has(ann, &march("fell_staff")), 1);
    let bob = z.enter("Bob", &march("north_porch"), 50);
    begun(&mut z, bob, of(BESS, "cold"), "Cold Iron");
    ask(&mut z, bob, BESS.0, BESS.1, BESS.2, "hammer");
    give(&mut z, bob, "snapped_sword", 7);
    paid(&mut z, bob, of(BESS, "iron"), "Cold Iron", 1200);
    assert_eq!(z.has(bob, &march("cold_hammer")), 1);
    assert_eq!(z.has(bob, &march("snapped_sword")), 1);

    give(&mut z, ann, "test_letter", 1);
    let before = z.exp(ann);
    let seen = ask(&mut z, ann, FINCH.0, FINCH.1, FINCH.2, "letter");
    assert!(seen.contains("thumb on it"), "{seen}");
    assert_eq!(z.exp(ann) - before, 400_000);
    assert!(say(&mut z, ann, "hasmark winter_march:post").contains("it has\n"));
    lua::stop();
}

#[test]
fn a_sentry_does_as_he_was_taught() {
    let mut z = load();
    let ann = z.enter("Ann", &march("wall_gate"), 50);
    assert!(there(&mut z, ann, "wall_gate", "relief").contains("haven't been taught"));
    as_far_as_the_answer_but_the_wall(&mut z, ann);
    // the wrong word, and out of order
    there(&mut z, ann, "wall_gate", "relief");
    assert!(say(&mut z, ann, "say supper").contains("isn't the word"));
    let hp = plr(&mut z.w, ann).hp;
    assert!(hp < 30_000, "{hp}");
    say(&mut z, ann, "relief");
    assert!(say(&mut z, ann, "dismiss").contains("haven't given the word"));
    // and nobody walks off from a post
    say(&mut z, ann, "relief");
    say(&mut z, ann, "orchard");
    assert!(say(&mut z, ann, "dismiss").contains("I kept hoping"));
    z.go(ann, &march("guardroom"));
    beats(&mut z, 1);
    assert!(z.seen(ann).contains("walks all the way back"));
    lua::stop();
}

/// Only what `a_sentry_does_as_he_was_taught` needs: the story up to Brannock's asking.
fn as_far_as_the_answer_but_the_wall(z: &mut Zones, ann: SessionId) {
    begun(z, ann, of(ORLA, "bread"), "Bread for Four Thousand");
    kill(z, ann, &[("snow_tick", 12)]);
    give(z, ann, "waybill", 1);
    ask(z, ann, ORLA.0, ORLA.1, ORLA.2, "bread");
    ask(z, ann, ORLA.0, ORLA.1, ORLA.2, "bread");
    kill(z, ann, &[("wagon_master", 1)]);
    ask(z, ann, YSOLDE.0, YSOLDE.1, YSOLDE.2, "knocking");
    ask(z, ann, PHILIPPA.0, PHILIPPA.1, PHILIPPA.2, "roll");
    kill(z, ann, &[("nameless_pike", 16)]);
    give(z, ann, "roll_leaf", 4);
    ask(z, ann, PHILIPPA.0, PHILIPPA.1, PHILIPPA.2, "roll");
    ask(z, ann, ORLA.0, ORLA.1, ORLA.2, "father");
    there(z, ann, "wills_place", "give glove");
    ask(z, ann, ORLA.0, ORLA.1, ORLA.2, "father");
    ask(z, ann, FINCH.0, FINCH.1, FINCH.2, "hillmen");
    kill(z, ann, &[("hill_reaver", 12)]);
    give(z, ann, "hearth_ember", 3);
    ask(z, ann, RAGNA.0, RAGNA.1, RAGNA.2, "crown");
    ask(z, ann, RAGNA.0, RAGNA.1, RAGNA.2, "crown");
    kill(z, ann, &[("ice_lodger", 14)]);
    give(z, ann, "half_stave", 1);
    ask(z, ann, RAGNA.0, RAGNA.1, RAGNA.2, "crown");
    begun(z, ann, of(BRANNOCK, "sentry"), "The Word for the Night");
}
