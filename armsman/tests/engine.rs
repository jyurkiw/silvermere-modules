//! The Armsman script (scripts/classes/armsman.lua) on the combat_flow fixture: TACTIC and
//! its rules, what the tactics do to blows, and the five maneuvers with their cooldowns.

use crate::combat_flow::{ARENA, RAT, alive, kang, lines, monster_round, round, spawn, world};

use std::sync::Arc;

use silvermere_engine::combat::{Mode, attack_user_monster};
use silvermere_engine::commands::input::execute_input;
use silvermere_engine::lua::{self, ScriptSetup};
use silvermere_engine::{SessionId, World};
use silvermere_rules::combat::Move;
use silvermere_script::IdLock;
use silvermere_script::mlua::Table;
use silvermere_types::enums::{ItemType, MessageLevel, WornLocation};
use silvermere_types::ids::{ActiveMonsterId, ClassNo, ItemNo};

const ARMSMAN: &str = include_str!("../armsman.lua");
const SHIELD: i32 = 67;
const KNIFE: i32 = 9000;
const MJOLNIR: i32 = 9001;
const GAVEL: i32 = 9002;

/// A hook after the Armsman's, recording the numbers of every blow it sees.
const PROBE: &str = r#"
seen = {}
sm.on('fighter', function(att, def, a, d, mv)
  seen[#seen + 1] = { who = tostring(att.name), energy = a.energy, crit = a.crit,
                      hit = a.hit_pct, min = a.mindmg, max = a.maxdmg, dv = d.dv, dr = d.dr }
end)
sm.define.item{ id = 'throwing_knife', like = 100, tags = { 'thrown' } }
sm.define.item{ id = 'mjolnir', like = 100, tags = { 'thrown', 'mjolnir' } }
sm.define.item{ id = 'incineration_gavel', like = 100, tags = { 'thrown', 'gavel' } }
"#;

fn setup() -> World {
    let mut w = world();
    let mut cls = w.classes.values().next().unwrap().clone();
    cls.number = ClassNo(21);
    cls.name = "Armsman".into();
    w.classes.insert(cls.number, cls);
    // a shield (item 67, the fixture's shortsword, made a shield) and a throwing knife
    let shield = w.items.get_mut(&ItemNo(SHIELD)).unwrap();
    shield.item_type = ItemType::Armour;
    shield.worn = WornLocation::OffHand;
    shield.ac = 60;
    shield.dr = 10;
    let mut knife = w.items.get(&ItemNo(100)).unwrap().clone();
    knife.number = ItemNo(KNIFE);
    knife.name = "throwing knife".into();
    w.items.insert(knife.number, knife.clone());
    for (n, name, min, max) in [
        (MJOLNIR, "Mjolnir", 12, 28),
        (GAVEL, "Incineration Gavel", 10, 24),
    ] {
        let mut it = knife.clone();
        it.number = ItemNo(n);
        it.name = name.into();
        it.mindmg = min;
        it.maxdmg = max;
        w.items.insert(it.number, it);
    }
    w.script_setup = Some(Arc::new(ScriptSetup {
        sources: vec![
            crate::support::help_format(),
            ("classes/armsman.lua".into(), ARMSMAN.into()),
            ("zz_probe.lua".into(), PROBE.into()),
        ],
        memory: 16 * 1024 * 1024,
        budgets: Default::default(),
        lock: IdLock::parse(
            "class armsman = 21\nitem throwing_knife = 9000\nitem mjolnir = 9001\n\
             item incineration_gavel = 9002\n",
        )
        .unwrap(),
    }));
    lua::start(&mut w).expect("the Armsman script starts");
    w
}

fn armsman(w: &mut World, name: &str, level: u16) -> SessionId {
    let id = kang(w, name, MessageLevel::High);
    let c = w.session_mut(id).unwrap().character.as_mut().unwrap();
    c.class = ClassNo(21);
    c.level = level;
    c.readied = -1;
    id
}

fn wear_shield(w: &mut World, id: SessionId) {
    let c = w.session_mut(id).unwrap().character.as_mut().unwrap();
    c.worn[0] = ItemNo(SHIELD);
}

fn said(w: &mut World, id: SessionId, line: &str) -> Vec<String> {
    lines(w, id);
    execute_input(w, id, line, false);
    lines(w, id)
}

/// As `said`, but each line keeps its leading spaces, for lists laid out in columns.
fn listed(w: &mut World, id: SessionId, line: &str) -> Vec<String> {
    lines(w, id);
    execute_input(w, id, line, false);
    let text = crate::combat_flow::raw(w, id).replace("\x1b[79D\x1b[K", "\r\n");
    crate::support::strip_ansi(&text)
        .split("\r\n")
        .map(|l| {
            l.trim_end_matches([' ', '\u{7}'])
                .trim_start_matches('\u{7}')
                .to_owned()
        })
        .filter(|l| !l.trim().is_empty() && !l.starts_with("[HP="))
        .collect()
}

/// The last blow the probe saw by `who`.
fn last_blow(_w: &World, who: &str) -> Table {
    let seen: Table = lua::host().unwrap().global("seen").unwrap();
    let mut found = None;
    for t in seen.sequence_values::<Table>().flatten() {
        if t.get::<String>("who").unwrap() == who {
            found = Some(t);
        }
    }
    found.unwrap_or_else(|| panic!("no blow by {who}"))
}

/// Rounds pass: the combat-round tick, without the fight.
fn rounds(w: &mut World, n: usize) {
    for _ in 0..n {
        lua::on_round(w);
    }
}

#[test]
fn tactic_shows_changes_and_keeps_its_rules() {
    let mut w = setup();
    let id = armsman(&mut w, "Kasimir", 6);
    // above your level
    assert_eq!(
        said(&mut w, id, "tactic threat"),
        vec!["You have not learned that tactic."]
    );
    // a shield rule
    assert_eq!(
        said(&mut w, id, "tactic defensive"),
        vec!["You must have a shield equipped to use Defensive Tactics."]
    );
    let out = said(&mut w, id, "tactic aggr");
    assert!(
        out.contains(&"You take up Aggressive Tactics.".to_owned()),
        "{out:?}"
    );
    // once every 5 rounds
    assert_eq!(
        said(&mut w, id, "tactic precise"),
        vec!["You can't change tactics for 5 more rounds."]
    );
    rounds(&mut w, 5);
    assert!(
        said(&mut w, id, "tactic precise").contains(&"You take up Precise Tactics.".to_owned())
    );
    lua::stop();
}

// TACTICS (TAC, TACT, TACTIC) alone: the tactics known, the one in use marked, each one's
// shield rule, and when the tactic can next change
#[test]
fn tactics_lists_the_tactics_known() {
    let mut w = setup();
    let id = armsman(&mut w, "Kasimir", 6);
    let list = vec![
        "Your tactics (* the one you fight with):",
        " * Balanced",
        "   Aggressive",
        "   Defensive       (needs a shield)",
        "   Precise         (no shield)",
        "TACTIC <name> takes another.",
    ];
    for word in ["tac", "tact", "tactic", "tactics", "TAC"] {
        assert_eq!(listed(&mut w, id, word), list, "{word}");
    }
    said(&mut w, id, "tactic aggressive");
    assert_eq!(
        listed(&mut w, id, "tac"),
        vec![
            "Your tactics (* the one you fight with):",
            "   Balanced",
            " * Aggressive",
            "   Defensive       (needs a shield)",
            "   Precise         (no shield)",
            "You can change tactics in 5 rounds.",
        ]
    );
    rounds(&mut w, 4);
    assert_eq!(
        listed(&mut w, id, "tac").last().unwrap(),
        "You can change tactics in 1 round."
    );
    // a tactic opens at its level
    let id = armsman(&mut w, "Alaric", 30);
    let out = listed(&mut w, id, "tac");
    assert_eq!(out.len(), 12, "{out:?}");
    assert_eq!(out[10], "   Aegis");
    // a second charge recovering holds the tactic
    said(&mut w, id, "tactic destroyer");
    rounds(&mut w, 5);
    said(&mut w, id, "strike");
    // the general cooldown holds the tactic too
    assert_eq!(
        listed(&mut w, id, "tac").last().unwrap(),
        "You can change tactics in 6 rounds."
    );
    rounds(&mut w, 6);
    said(&mut w, id, "strike");
    rounds(&mut w, 6);
    assert_eq!(
        listed(&mut w, id, "tac").last().unwrap(),
        "You can change tactics once your maneuvers recover."
    );
    lua::stop();
}

// MANEUVERS (MAN): the maneuvers known, whether each is ready, and its cooldown
#[test]
fn maneuvers_lists_the_maneuvers_known_and_when_they_are_ready() {
    let mut w = setup();
    let id = armsman(&mut w, "Kasimir", 1);
    assert_eq!(
        listed(&mut w, id, "man"),
        vec!["You have not learned any maneuvers yet."]
    );
    let id = armsman(&mut w, "Alaric", 6);
    let list = vec![
        "Your maneuvers:",
        "  STRIKE  ready              18 rounds cooldown",
        "  KICK    ready              12 rounds cooldown",
        "  STOMP   ready              12 rounds cooldown",
    ];
    for word in ["man", "mane", "maneuver", "maneuvers"] {
        assert_eq!(listed(&mut w, id, word), list, "{word}");
    }
    said(&mut w, id, "strike");
    let out = listed(&mut w, id, "man");
    assert_eq!(out[1], "  STRIKE  ready in 18 rounds 18 rounds cooldown");
    assert_eq!(out[4], "You can maneuver again in 6 rounds.");
    rounds(&mut w, 5);
    let out = listed(&mut w, id, "man");
    assert_eq!(out[1], "  STRIKE  ready in 13 rounds 18 rounds cooldown");
    assert_eq!(out[4], "You can maneuver again in 1 round.");
    rounds(&mut w, 1);
    assert_eq!(
        listed(&mut w, id, "man").len(),
        4,
        "the general cooldown is over"
    );
    // Threatening takes a round off Stomp's cooldown
    let id = armsman(&mut w, "Gunnar", 8);
    said(&mut w, id, "tactic threatening");
    assert_eq!(
        listed(&mut w, id, "man")[3],
        "  STOMP   ready              11 rounds cooldown"
    );
    // a doubling tactic gives two charges
    let id = armsman(&mut w, "Brand", 25);
    said(&mut w, id, "tactic destroyer");
    rounds(&mut w, 5);
    assert_eq!(
        listed(&mut w, id, "man")[1],
        "  STRIKE  2 of 2 ready       18 rounds cooldown"
    );
    said(&mut w, id, "strike");
    assert_eq!(
        listed(&mut w, id, "man")[1],
        "  STRIKE  1 of 2 ready       18 rounds cooldown"
    );
    // both recovering: the sooner one counts
    rounds(&mut w, 6);
    said(&mut w, id, "strike");
    assert_eq!(
        listed(&mut w, id, "man")[1],
        "  STRIKE  ready in 12 rounds 18 rounds cooldown"
    );
    rounds(&mut w, 12);
    assert_eq!(
        listed(&mut w, id, "man")[1],
        "  STRIKE  1 of 2 ready       18 rounds cooldown"
    );
    lua::stop();
}

#[test]
fn a_shield_put_on_under_precise_drops_to_balanced() {
    let mut w = setup();
    let id = armsman(&mut w, "Kasimir", 6);
    said(&mut w, id, "tactic precise");
    wear_shield(&mut w, id);
    lua::on_equip_changed(&mut w, id);
    let out = lines(&mut w, id);
    assert!(
        out.iter().any(|l| l.contains("fall back to Balanced")),
        "{out:?}"
    );
    lua::stop();
}

#[test]
fn other_classes_get_the_stock_words() {
    let mut w = setup();
    let other = kang(&mut w, "Bob", MessageLevel::High);
    for word in ["tac", "tactic", "tactics", "man", "maneuvers"] {
        let out = said(&mut w, other, word);
        assert!(
            !out.iter().any(|l| l.starts_with("Your tactics")
                || l.starts_with("Your maneuvers")
                || l.contains("any maneuvers")),
            "{word}: {out:?}"
        );
    }
    let out = said(&mut w, other, "strike");
    assert!(
        !out.iter().any(|l| l.contains("crushing strike")),
        "{out:?}"
    );
    lua::stop();
}

fn blow_after(w: &mut World, id: SessionId, rat: ActiveMonsterId) -> (i64, i64, i64, i64, i64) {
    round(w, id, rat);
    let b = last_blow(w, "Kasimir");
    (
        b.get("energy").unwrap(),
        b.get("crit").unwrap(),
        b.get("hit").unwrap(),
        b.get("min").unwrap(),
        b.get("max").unwrap(),
    )
}

#[test]
fn tactics_change_the_armsmans_blows() {
    let mut w = setup();
    let id = armsman(&mut w, "Kasimir", 30);
    let rat = spawn(&mut w, RAT, ARENA, 1);
    if let Some(m) = w.active_monsters.values_mut().find(|m| m.number == rat) {
        m.hp = 30000;
        m.maxhp = 30000;
    }
    let (e0, c0, h0, min0, max0) = blow_after(&mut w, id, rat);
    said(&mut w, id, "tactic aggressive");
    let (e1, c1, h1, _, _) = blow_after(&mut w, id, rat);
    assert_eq!(e1, (e0 * 100 / 120).max(200));
    assert_eq!(c1, c0 + 5);
    assert_eq!(h1, h0);
    rounds(&mut w, 5);
    said(&mut w, id, "tactic precise");
    let (_, _, h2, min2, max2) = blow_after(&mut w, id, rat);
    assert_eq!(h2, h0 + 50);
    assert_eq!(min2, min0 * 120 / 100);
    assert_eq!(max2, (max0 * 90 / 100).max(min2));
    rounds(&mut w, 5);
    said(&mut w, id, "tactic destroyer");
    let (_, _, h3, _, _) = blow_after(&mut w, id, rat);
    assert_eq!(h3, h0 + 20);
    lua::stop();
}

#[test]
fn a_shields_armour_counts_twice_defending_and_not_at_all_aggressive() {
    let mut w = setup();
    let id = armsman(&mut w, "Kasimir", 30);
    wear_shield(&mut w, id);
    let rat = spawn(&mut w, RAT, ARENA, 1);
    monster_round(&mut w, rat, id);
    let base = last_blow(&w, "giant rat");
    let (dv0, dr0): (i64, i64) = (base.get("dv").unwrap(), base.get("dr").unwrap());
    said(&mut w, id, "tactic defensive");
    monster_round(&mut w, rat, id);
    let b = last_blow(&w, "giant rat");
    assert_eq!(b.get::<i64>("dv").unwrap(), dv0 + 6);
    assert_eq!(b.get::<i64>("dr").unwrap(), dr0 + 10);
    rounds(&mut w, 5);
    said(&mut w, id, "tactic aggressive");
    monster_round(&mut w, rat, id);
    let b = last_blow(&w, "giant rat");
    assert_eq!(b.get::<i64>("dv").unwrap(), dv0 - 6);
    assert_eq!(b.get::<i64>("dr").unwrap(), dr0 - 10);
    let _ = alive(&w, rat);
    lua::stop();
}

#[test]
fn maneuvers_open_by_level_and_recover_by_rounds() {
    let mut w = setup();
    let id = armsman(&mut w, "Kasimir", 3);
    assert_eq!(
        said(&mut w, id, "kick"),
        vec!["You have not learned to kick yet."]
    );
    assert_eq!(
        said(&mut w, id, "strike"),
        vec!["You set your feet for a crushing strike."]
    );
    // the general cooldown, then the strike's own
    assert_eq!(
        said(&mut w, id, "strike"),
        vec!["You can't maneuver again for 6 rounds."]
    );
    assert_eq!(
        said(&mut w, id, "kick"),
        vec!["You have not learned to kick yet."]
    );
    rounds(&mut w, 6);
    assert_eq!(
        said(&mut w, id, "strike"),
        vec!["You can't strike for 12 more rounds."]
    );
    // a line when it's ready again, and none before
    rounds(&mut w, 11);
    assert!(lines(&mut w, id).is_empty());
    rounds(&mut w, 1);
    assert_eq!(lines(&mut w, id), vec!["You regain your footing."]);
    assert_eq!(
        said(&mut w, id, "strike"),
        vec!["You set your feet for a crushing strike."]
    );
    lua::stop();
}

#[test]
fn each_maneuver_says_when_it_is_ready_again() {
    let mut w = setup();
    let id = armsman(&mut w, "Kasimir", 10);
    let _rat = spawn(&mut w, RAT, ARENA, 1);
    execute_input(&mut w, id, "a rat", false);
    pack(&mut w, id, KNIFE);
    for (word, cooldown, ready) in [
        ("kick", 12, "You find your balance for another kick."),
        ("stomp", 12, "You catch your breath for another challenge."),
        ("throw", 12, "Your arm is ready for another throw."),
        ("sweep", 24, "Your arms recover from the sweep."),
    ] {
        said(&mut w, id, word);
        rounds(&mut w, cooldown - 1);
        let before = lines(&mut w, id);
        assert!(!before.iter().any(|l| l == ready), "{word}: {before:?}");
        rounds(&mut w, 1);
        assert!(lines(&mut w, id).iter().any(|l| l == ready), "{word}");
    }
    lua::stop();
}

#[test]
fn destroyer_gives_a_second_strike_and_holds_the_tactic() {
    let mut w = setup();
    let id = armsman(&mut w, "Kasimir", 30);
    said(&mut w, id, "tactic destroyer");
    rounds(&mut w, 5);
    assert_eq!(
        said(&mut w, id, "strike"),
        vec!["You set your feet for a crushing strike."]
    );
    rounds(&mut w, 6);
    assert_eq!(
        said(&mut w, id, "strike"),
        vec!["You set your feet for a crushing strike."]
    );
    rounds(&mut w, 6);
    assert_eq!(
        said(&mut w, id, "strike"),
        vec!["You can't strike for 6 more rounds."]
    );
    assert_eq!(
        said(&mut w, id, "tactic balanced"),
        vec!["You can't change tactics until your maneuvers recover."]
    );
    rounds(&mut w, 12);
    assert!(
        said(&mut w, id, "tactic balanced").contains(&"You take up Balanced Tactics.".to_owned())
    );
    lua::stop();
}

/// A round of the Armsman's with a full pool of `energy`, not 1000 (an auto-combat round
/// starts only with the pool full).
fn round_with(w: &mut World, id: SessionId, rat: ActiveMonsterId, energy: i64) {
    let c = w.session_mut(id).unwrap().character.as_mut().unwrap();
    c.energy = energy as u16;
    c.maxenergy = energy as u16;
    attack_user_monster(w, id, rat, Move::Attack, Move::Attack, Mode::Auto);
}

/// The damage of a strike readied before a round of `blows` blows at `cost` each; a miss is
/// tried again once the cooldowns are over.
fn strike(w: &mut World, id: SessionId, rat: ActiveMonsterId, cost: i64, blows: i64) -> i64 {
    for _ in 0..100 {
        rounds(w, 24);
        assert_eq!(
            said(w, id, "strike"),
            vec!["You set your feet for a crushing strike."]
        );
        let before = hp(w, rat);
        round_with(w, id, rat, cost * blows);
        let out = lines(w, id);
        let c = w.session(id).unwrap().player().unwrap();
        assert_eq!(c.energy, 0, "the strike was the round");
        let lost = i64::from(before - hp(w, rat));
        if let Some(l) = out.iter().find(|l| l.starts_with("Your strike lands")) {
            let said: i64 = l
                .trim_start_matches("Your strike lands with crushing force on giant rat for ")
                .trim_end_matches(" damage!")
                .parse()
                .unwrap_or_else(|_| panic!("{l}"));
            assert_eq!(said, lost, "{out:?}");
            return lost;
        }
        assert!(
            out.contains(&"Your strike misses giant rat.".to_owned()),
            "{out:?}"
        );
        assert_eq!(lost, 0, "the round's own blows don't follow: {out:?}");
    }
    panic!("no strike landed");
}

fn mean(v: &[i64]) -> f64 {
    v.iter().sum::<i64>() as f64 / v.len() as f64
}

#[test]
fn a_strike_trades_the_round_for_a_critical_hit() {
    let mut w = setup();
    let id = armsman(&mut w, "Kasimir", 10);
    let rat = spawn(&mut w, RAT, ARENA, 1);
    tough(&mut w);
    let (cost, _, _, min, max) = blow_after(&mut w, id, rat);
    let cut = last_blow(&w, "Kasimir").get::<i64>("dr").unwrap() / 10;
    lines(&mut w, id);
    // one blow: a critical hit's roll, twice the maximum to four times it
    let one: Vec<i64> = (0..150).map(|_| strike(&mut w, id, rat, cost, 1)).collect();
    for &d in &one {
        assert!(
            ((2 * max - cut).max(0)..=4 * max - cut).contains(&d),
            "{d} from {min}-{max}"
        );
    }
    // two blows: the same roll twice, the better kept
    let two: Vec<i64> = (0..150).map(|_| strike(&mut w, id, rat, cost, 2)).collect();
    for &d in &two {
        assert!(((2 * max - cut).max(0)..=4 * max - cut).contains(&d), "{d}");
    }
    // the better of two is a third of the maximum more on average
    let gain = mean(&two) - mean(&one);
    assert!(gain > max as f64 / 6.0, "{gain} for {min}-{max}");
    // four blows: the third and fourth add an ordinary roll each, without the reroll
    let four: Vec<i64> = (0..150).map(|_| strike(&mut w, id, rat, cost, 4)).collect();
    for &d in &four {
        assert!(
            ((2 * max + 2 * min - cut).max(0)..=6 * max - cut).contains(&d),
            "{d}"
        );
    }
    let added = mean(&four) - mean(&two);
    let expect = (min + max) as f64;
    assert!(
        (expect * 0.75..=expect * 1.25).contains(&added),
        "{added} for {min}-{max}"
    );
    lua::stop();
}

#[test]
fn a_kick_puts_the_monster_off_balance_for_a_round() {
    let mut w = setup();
    let id = armsman(&mut w, "Kasimir", 10);
    let rat = spawn(&mut w, RAT, ARENA, 1);
    execute_input(&mut w, id, "a rat", false);
    monster_round(&mut w, rat, id);
    let h0: i64 = last_blow(&w, "giant rat").get("hit").unwrap();
    let out = said(&mut w, id, "kick");
    assert!(out.iter().any(|l| l.contains("off balance")), "{out:?}");
    monster_round(&mut w, rat, id);
    assert_eq!(
        last_blow(&w, "giant rat").get::<i64>("hit").unwrap(),
        h0 - 20
    );
    rounds(&mut w, 1);
    monster_round(&mut w, rat, id);
    assert_eq!(last_blow(&w, "giant rat").get::<i64>("hit").unwrap(), h0);
    lua::stop();
}

#[test]
fn threatening_and_stomp_draw_attacks() {
    let mut w = setup();
    let id = armsman(&mut w, "Kasimir", 10);
    let rat = spawn(&mut w, RAT, ARENA, 1);
    let draw = |w: &mut World| silvermere_engine::lua::combat::monster_draw(w, rat, id);
    assert_eq!(draw(&mut w), 0);
    // alone in the room, every attack is the armsman's already: nothing to draw
    said(&mut w, id, "tactic threatening");
    assert_eq!(draw(&mut w), 0);
    said(&mut w, id, "stomp");
    assert_eq!(draw(&mut w), 50);
    rounds(&mut w, 1);
    assert_eq!(draw(&mut w), 0, "the stomp lasts a round");
    // beside another player, a monster's choice is either certain or the game's own
    let _other = kang(&mut w, "Brakka", MessageLevel::High);
    let draws: Vec<i32> = (0..200).map(|_| draw(&mut w)).collect();
    assert!(draws.iter().all(|&d| d == 0 || d == 1000), "{draws:?}");
    let certain = draws.iter().filter(|&&d| d == 1000).count();
    assert!(
        (70..=130).contains(&certain),
        "half certain beside one other: {certain} in 200"
    );
    lua::stop();
}

/// The armsman's share of a monster's attacks, through the game's own choice of target,
/// in a room of `n` players: (under Balanced, under Threatening).
fn shares(n: usize, rounds_each: usize) -> (f64, f64) {
    use silvermere_engine::monsters::combat_ai::do_monster_combat;
    let mut w = setup();
    let id = armsman(&mut w, "Kasimir", 10);
    let mut all = vec![id];
    for name in ["Brakka", "Corin", "Dagny", "Eluf"].iter().take(n - 1) {
        all.push(kang(&mut w, name, MessageLevel::High));
    }
    let rat = spawn(&mut w, RAT, ARENA, 1);
    let share = |w: &mut World| {
        let (mut mine, mut every) = (0, 0);
        for _ in 0..rounds_each {
            for &v in &all {
                let c = w.session_mut(v).unwrap().character.as_mut().unwrap();
                c.attackers = 0;
                c.hp = c.maxhp;
            }
            // a new session order, as the slow cycle makes
            silvermere_engine::cycles::slow::shuffle_mappings(w);
            let m = w.active_monsters.peek_mut(rat).unwrap();
            m.energy = m.maxenergy as u16;
            do_monster_combat(w);
            let n = |w: &World, v| w.session(v).unwrap().player().unwrap().attackers;
            mine += n(w, id);
            every += all.iter().map(|&v| n(w, v)).sum::<i32>();
        }
        f64::from(mine) / f64::from(every)
    };
    let even = share(&mut w);
    said(&mut w, id, "tactic threatening");
    let threat = share(&mut w);
    lua::stop();
    (even, threat)
}

/// Threatening adds 25 points to the armsman's share, whatever the number of players: 75%
/// beside one other, 45% in a room of five.
#[test]
fn threatening_takes_an_even_share_and_a_quarter_more() {
    for n in 2..=5 {
        let (even, threat) = shares(n, 1000);
        let want = 1.0 / n as f64 + 0.25;
        println!("{n} players: {even:.3} balanced, {threat:.3} threatening, {want:.3} wanted");
        assert!(
            (threat - want).abs() < 0.05,
            "{n} players: {threat:.3}, not {want:.3}"
        );
        assert!(
            (even - 1.0 / n as f64).abs() < 0.07,
            "{n} players, balanced: {even:.3}"
        );
    }
}

/// Through the game's own choice of target, with another player beside the armsman: a
/// monster picks either, but after a STOMP it turns on the armsman. (A monster takes a turn
/// for each player in its room, so two attacks a round here.)
#[test]
fn after_a_stomp_the_monster_turns_on_the_armsman() {
    use silvermere_engine::monsters::combat_ai::do_monster_combat;
    let mut w = setup();
    let other = kang(&mut w, "Brakka", MessageLevel::High);
    let id = armsman(&mut w, "Kasimir", 10);
    let rat = spawn(&mut w, RAT, ARENA, 1);
    // one monster round on a fresh room: the rat's attacks on the armsman and the other
    let attacked = |w: &mut World| -> (i32, i32) {
        for v in [id, other] {
            let c = w.session_mut(v).unwrap().character.as_mut().unwrap();
            c.attackers = 0;
            c.hp = c.maxhp;
        }
        let m = w.active_monsters.peek_mut(rat).unwrap();
        m.energy = m.maxenergy as u16;
        do_monster_combat(w);
        let n = |w: &World, v| w.session(v).unwrap().player().unwrap().attackers;
        (n(w, id), n(w, other))
    };
    let (mut mine, mut theirs) = (0, 0);
    for _ in 0..40 {
        let (a, b) = attacked(&mut w);
        assert_eq!(a + b, 2);
        mine += a;
        theirs += b;
    }
    assert!(
        mine > 10 && theirs > 10,
        "either may be picked: {mine} to {theirs}"
    );
    let (mut mine, mut theirs) = (0, 0);
    for _ in 0..20 {
        said(&mut w, id, "stomp");
        let (a, b) = attacked(&mut w);
        assert!(a >= 1, "the stomp draws the first attack");
        mine += a;
        theirs += b;
        rounds(&mut w, 12);
    }
    // the second, on an armsman already attacked once: 95 in 100
    assert!(
        theirs <= 4,
        "the stomp draws nearly every attack: {mine} to {theirs}"
    );
    lua::stop();
}

#[test]
fn duck_and_cover_sets_the_resistance() {
    let mut w = setup();
    let id = armsman(&mut w, "Kasimir", 15);
    wear_shield(&mut w, id);
    said(&mut w, id, "tactic duck");
    let userid = w.session(id).unwrap().player().unwrap().userid.clone();
    assert_eq!(w.script_mods[&userid].resist, 25);
    rounds(&mut w, 5);
    said(&mut w, id, "tactic balanced");
    assert!(!w.script_mods.contains_key(&userid));
    lua::stop();
}

#[test]
fn throw_uses_the_best_thrown_item_in_the_pack() {
    let mut w = setup();
    let id = armsman(&mut w, "Kasimir", 10);
    let _rat = spawn(&mut w, RAT, ARENA, 1);
    execute_input(&mut w, id, "a rat", false);
    assert_eq!(
        said(&mut w, id, "throw"),
        vec!["You have nothing to throw."]
    );
    // the failed throw gave its charge back
    {
        let c = w.session_mut(id).unwrap().character.as_mut().unwrap();
        c.items[1] = ItemNo(KNIFE);
        c.itemuses[1] = -1;
    }
    let out = said(&mut w, id, "throw");
    assert!(
        out.iter()
            .any(|l| l.starts_with("You throw your throwing knife at giant rat")),
        "{out:?}"
    );
    assert!(
        w.session(id)
            .unwrap()
            .player()
            .unwrap()
            .items
            .contains(&ItemNo(KNIFE)),
        "it comes back"
    );
    lua::stop();
}

#[test]
fn a_tactic_is_kept_with_the_character() {
    let mut w = setup();
    let id = armsman(&mut w, "Kasimir", 10);
    said(&mut w, id, "tactic aggressive");
    let account = w.session(id).unwrap().account.as_ref().unwrap().id;
    assert_eq!(w.script_state[&account]["tactic"], "sAggressive");
    lua::stop();
}

/// The pack: the knife in slot 1 and `extra` in slot 2.
fn pack(w: &mut World, id: SessionId, extra: i32) {
    let c = w.session_mut(id).unwrap().character.as_mut().unwrap();
    c.items[1] = ItemNo(KNIFE);
    c.itemuses[1] = -1;
    c.items[2] = ItemNo(extra);
    c.itemuses[2] = -1;
}

fn tough(w: &mut World) {
    for m in w.active_monsters.values_mut() {
        m.hp = 30000;
        m.maxhp = 30000;
    }
}

fn hp(w: &World, mon: ActiveMonsterId) -> i16 {
    w.active_monsters
        .values()
        .find(|m| m.number == mon)
        .unwrap()
        .hp
}

#[test]
fn a_throw_deals_double_its_weapons_damage() {
    let mut w = setup();
    {
        let k = w.items.get_mut(&ItemNo(KNIFE)).unwrap();
        k.mindmg = 10;
        k.maxdmg = 12;
    }
    let id = armsman(&mut w, "Kasimir", 10);
    let _rat = spawn(&mut w, RAT, ARENA, 1);
    tough(&mut w);
    execute_input(&mut w, id, "a rat", false);
    pack(&mut w, id, KNIFE);
    let mut seen = vec![];
    for _ in 0..100 {
        rounds(&mut w, 18);
        let out = said(&mut w, id, "throw");
        if let Some(l) = out
            .iter()
            .find(|l| l.starts_with("You throw your throwing knife at giant rat for "))
        {
            let d: i64 = l
                .trim_start_matches("You throw your throwing knife at giant rat for ")
                .trim_end_matches(" damage!")
                .parse()
                .unwrap();
            seen.push(d);
        }
    }
    assert!(seen.len() >= 20, "{seen:?}");
    // 10-12 doubled is 20-24, less a little armour; a critical hit is far above that, and
    // a plain blow's 10-12 would show below
    assert!(
        seen.iter().all(|d| (16..=24).contains(d) || *d >= 40),
        "{seen:?}"
    );
    assert!(seen.iter().filter(|d| (16..=24).contains(*d)).count() > seen.len() / 2);
    lua::stop();
}

#[test]
fn a_plain_throw_never_picks_mjolnir_or_the_gavel() {
    let mut w = setup();
    let id = armsman(&mut w, "Kasimir", 10);
    let _rat = spawn(&mut w, RAT, ARENA, 1);
    tough(&mut w);
    execute_input(&mut w, id, "a rat", false);
    pack(&mut w, id, MJOLNIR);
    let out = said(&mut w, id, "throw");
    assert!(
        out.iter()
            .any(|l| l.starts_with("You throw your throwing knife")),
        "{out:?}"
    );
    rounds(&mut w, 12);
    assert_eq!(
        said(&mut w, id, "throw spear"),
        vec!["You have no spear to throw."]
    );
    lua::stop();
}

#[test]
fn mjolnir_strikes_every_foe_stuns_the_target_and_recovers_slowly() {
    let mut w = setup();
    let id = armsman(&mut w, "Kasimir", 10);
    let rat = spawn(&mut w, RAT, ARENA, 1);
    let other = spawn(&mut w, RAT, ARENA, 2);
    tough(&mut w);
    execute_input(&mut w, id, "a rat", false);
    pack(&mut w, id, MJOLNIR);
    let out = said(&mut w, id, "throw mjolnir");
    assert!(
        out.contains(&"You hurl Mjolnir, and lightning cracks through the room!".to_owned()),
        "{out:?}"
    );
    let struck = out
        .iter()
        .filter(|l| l.starts_with("Lightning strikes giant rat for "))
        .count() as i16;
    assert!(struck >= 1, "{out:?}");
    // 12-28 lightning, +150%: 30 to 70 for each foe struck
    let lost = (30000 - hp(&w, rat)) + (30000 - hp(&w, other));
    assert!(
        (30 * struck..=70 * struck).contains(&lost),
        "{lost} for {struck}"
    );
    assert!(
        out.iter().any(|l| l.ends_with("reels, stunned!")),
        "{out:?}"
    );
    assert_eq!(w.script_stuns.len(), 1);
    // the general cooldown; then the throw's 12 rounds and Mjolnir's 3 more
    assert_eq!(
        said(&mut w, id, "throw"),
        vec!["You can't maneuver again for 6 rounds."]
    );
    rounds(&mut w, 6);
    assert_eq!(
        said(&mut w, id, "throw"),
        vec!["You can't throw for 9 more rounds."]
    );
    lua::stop();
}

#[test]
fn the_gavel_sets_its_target_burning_for_five_rounds() {
    let mut w = setup();
    let id = armsman(&mut w, "Kasimir", 10);
    let rat = spawn(&mut w, RAT, ARENA, 1);
    tough(&mut w);
    execute_input(&mut w, id, "a rat", false);
    pack(&mut w, id, GAVEL);
    let out = said(&mut w, id, "throw incin");
    assert!(
        out.contains(&"You hurl the Incineration Gavel at giant rat!".to_owned()),
        "{out:?}"
    );
    if out.iter().any(|l| l == "It misses.") {
        assert_eq!(hp(&w, rat), 30000);
    } else {
        // 10-24 fire, +100%
        let lost = 30000 - hp(&w, rat);
        assert!((20..=48).contains(&lost), "{lost}");
        let before = hp(&w, rat);
        rounds(&mut w, 5);
        let burned = before - hp(&w, rat);
        assert!((5 * 15..=5 * 25).contains(&burned), "{burned}");
        let after = hp(&w, rat);
        rounds(&mut w, 1);
        assert_eq!(hp(&w, rat), after, "the fire is out");
    }
    lua::stop();
}

#[test]
fn a_readied_sweep_strikes_every_foe_and_is_the_round() {
    let mut w = setup();
    let id = armsman(&mut w, "Kasimir", 10);
    let watcher = kang(&mut w, "Brakka", MessageLevel::High);
    let rat = spawn(&mut w, RAT, ARENA, 1);
    let other = spawn(&mut w, RAT, ARENA, 2);
    tough(&mut w);
    execute_input(&mut w, id, "a rat", false);
    assert_eq!(
        said(&mut w, id, "sweep"),
        vec!["You ready a sweeping blow."]
    );
    lines(&mut w, id);
    lines(&mut w, watcher);
    round(&mut w, id, rat);
    let out = lines(&mut w, id);
    let seen = lines(&mut w, watcher);
    assert_eq!(
        out[0], "You sweep your weapon through your foes!",
        "{out:?}"
    );
    let c = w.session(id).unwrap().player().unwrap();
    assert_eq!(c.energy, 0, "the sweep was the round");
    // a blow at each, hit or miss, told to the armsman and the room alike; the round's own
    // blows don't follow
    let mine: Vec<&String> = out
        .iter()
        .filter(|l| l.starts_with("Your sweep "))
        .collect();
    let theirs: Vec<&String> = seen
        .iter()
        .filter(|l| l.starts_with("Kasimir's sweep "))
        .collect();
    assert_eq!(mine.len(), 2, "{out:?}");
    assert_eq!(theirs.len(), 2, "{seen:?}");
    assert!(seen.contains(&"Kasimir sweeps his weapon through his foes!".to_owned()));
    let dealt: i32 = mine
        .iter()
        .filter_map(|l| l.strip_prefix("Your sweep hits giant rat for "))
        .map(|l| l.trim_end_matches(" damage!").parse::<i32>().unwrap())
        .sum();
    let lost = i32::from(30000 - hp(&w, rat)) + i32::from(30000 - hp(&w, other));
    assert_eq!(dealt, lost, "{out:?}");
    assert!(w.autocombat.queued(id), "the fight goes on");
    // the next round is an ordinary one
    round(&mut w, id, rat);
    assert!(
        !lines(&mut w, id).iter().any(|l| l.starts_with("You sweep")),
        "a sweep is used once"
    );
    lua::stop();
}

/// A sweep's hits are in the red of the game's own damage lines, to the armsman and the
/// room; its announcement isn't.
#[test]
fn a_sweeps_hits_are_red() {
    let mut w = setup();
    let id = armsman(&mut w, "Kasimir", 10);
    let watcher = kang(&mut w, "Brakka", MessageLevel::High);
    let rat = spawn(&mut w, RAT, ARENA, 1);
    tough(&mut w);
    execute_input(&mut w, id, "a rat", false);
    said(&mut w, id, "sweep");
    lines(&mut w, watcher);
    // sweep until one hits
    let mut seen = (String::new(), String::new());
    for _ in 0..20 {
        round(&mut w, id, rat);
        seen = (
            crate::combat_flow::raw(&mut w, id),
            crate::combat_flow::raw(&mut w, watcher),
        );
        if seen.0.contains("Your sweep hits") {
            break;
        }
        rounds(&mut w, 30);
        said(&mut w, id, "sweep");
        lines(&mut w, watcher);
    }
    let (mine, theirs) = seen;
    assert!(
        mine.contains("\x1b[1;31mYour sweep hits giant rat for "),
        "{mine:?}"
    );
    assert!(
        theirs.contains("\x1b[1;31mKasimir's sweep hits giant rat for "),
        "{theirs:?}"
    );
    assert!(
        !mine.contains("\x1b[1;31mYou sweep your weapon"),
        "the announcement keeps its colour: {mine:?}"
    );
    lua::stop();
}

#[test]
fn a_sweep_that_kills_goes_on_to_the_next_foe() {
    let mut w = setup();
    let id = armsman(&mut w, "Kasimir", 10);
    // until a sweep kills its first foe: the next still gets its blow, and the round ends
    let rat = spawn(&mut w, RAT, ARENA, 1);
    spawn(&mut w, RAT, ARENA, 2);
    tough(&mut w);
    for _ in 0..100 {
        w.active_monsters
            .values_mut()
            .find(|m| m.number == rat)
            .unwrap()
            .hp = 1;
        execute_input(&mut w, id, "a rat", false);
        execute_input(&mut w, id, "sweep", false);
        lines(&mut w, id);
        round(&mut w, id, rat);
        let out = lines(&mut w, id);
        if out
            .iter()
            .any(|l| l == "Your sweep hits giant rat for 1 damage!")
        {
            assert_eq!(
                out.iter().filter(|l| l.starts_with("Your sweep ")).count(),
                2,
                "{out:?}"
            );
            lua::stop();
            return;
        }
        rounds(&mut w, 24);
    }
    panic!("no sweep killed its foe");
}
