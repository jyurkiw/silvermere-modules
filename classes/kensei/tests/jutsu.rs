//! The Kensei's jutsu (kensei/jutsu.lua) on the combat fixture: what each invoke costs and
//! arms, and what it does to the Kensei's blows, its foes' blows and the round's order.

use silvermere_engine::lua;
use silvermere_engine::{SessionId, World};
use silvermere_script::mlua::Table;
use silvermere_types::ids::ActiveMonsterId;

use crate::combat_flow::{KOBOLD, RAT, monster_round, round};
use crate::kensei_world::{foe, hp_of, kensei, mana, rounds, said, spell_no, world_with};

/// A hook after the Kensei's, recording the numbers of every blow it sees.
const PROBE: &str = r#"
seen = {}
sm.on('fighter', function(att, def, a, d, mv)
  seen[#seen + 1] = { who = tostring(att.name), energy = a.energy, crit = a.crit,
                      dv = d.dv, dr = d.dr }
end)
"#;

fn setup() -> World {
    world_with(&[("zz_probe.lua", PROBE)])
}

/// The blows the probe saw by `who` since the last call, in order.
fn blows(who: &str) -> Vec<Table> {
    let host = lua::host().unwrap();
    let seen: Table = host.global("seen").unwrap();
    let out = seen
        .sequence_values::<Table>()
        .flatten()
        .filter(|t| t.get::<String>("who").unwrap() == who)
        .collect();
    seen.clear().unwrap();
    out
}

fn num(t: &Table, k: &str) -> i64 {
    t.get::<i64>(k).unwrap()
}

/// A first round, so the next rounds' numbers are a fight's: its blows are thrown away.
fn warm_up(w: &mut World, id: SessionId, m: ActiveMonsterId) {
    round(w, id, m);
    rounds(w, 1);
    blows("Devin");
}

/// A tough kobold to fight, with `hp` of 1000 hit points.
fn kobold(w: &mut World, hp: i16) -> ActiveMonsterId {
    foe(w, KOBOLD, 40, hp, 1000)
}

fn has_line(lines: &[String], text: &str) -> bool {
    lines.iter().any(|l| l.contains(text))
}

/// Rounds of the Kensei's on `m`, and their lines, until `until` is in them (at most 40).
fn fight_until(w: &mut World, id: SessionId, m: ActiveMonsterId, until: &str) -> Vec<String> {
    let mut all = Vec::new();
    for _ in 0..40 {
        round(w, id, m);
        let l = crate::combat_flow::lines(w, id);
        all.extend(l);
        lua::on_round(w);
        all.extend(crate::combat_flow::lines(w, id));
        if has_line(&all, until) {
            return all;
        }
    }
    panic!("never saw {until:?}: {all:#?}")
}

#[test]
fn quick_draw_goes_first_with_a_keener_first_blow() {
    let mut w = setup();
    let id = kensei(&mut w, "Devin", 2, &["quic"]);
    let m = kobold(&mut w, 1000);
    // a plain round: the crit chance of each blow
    warm_up(&mut w, id, m);
    round(&mut w, id, m);
    let plain: Vec<i64> = blows("Devin").iter().map(|b| num(b, "crit")).collect();
    rounds(&mut w, 1);
    assert_eq!(lua::round_order(&mut w, id), 0);
    let lines = said(&mut w, id, "invoke quic");
    assert!(
        has_line(&lines, "You settle your hand upon the hilt of your blade."),
        "{lines:?}"
    );
    assert_eq!(mana(&w, id), 39, "1 Kai");
    assert_eq!(lua::round_order(&mut w, id), 1, "first next round");
    round(&mut w, id, m);
    let seen = blows("Devin");
    assert_eq!(num(&seen[0], "crit"), plain[0] + 20);
    assert!(seen.len() > 1 && plain.len() > 1);
    assert_eq!(num(&seen[1], "crit"), plain[1], "the first blow only");
    assert!(has_line(
        &crate::combat_flow::lines(&mut w, id),
        "You draw and strike in a single motion!"
    ));
    // spent at the round's end
    rounds(&mut w, 1);
    assert_eq!(lua::round_order(&mut w, id), 0);
    lua::stop();
}

#[test]
fn quick_draw_lapses_unused_after_a_minute() {
    let mut w = setup();
    let id = kensei(&mut w, "Devin", 2, &["quic"]);
    said(&mut w, id, "invoke quic");
    rounds(&mut w, 19);
    assert_eq!(lua::round_order(&mut w, id), 1);
    crate::combat_flow::lines(&mut w, id);
    rounds(&mut w, 1);
    assert!(has_line(
        &crate::combat_flow::lines(&mut w, id),
        "You ease your grip upon your hilt."
    ));
    assert_eq!(lua::round_order(&mut w, id), 0);
    lua::stop();
}

#[test]
fn an_invoke_in_a_fight_keeps_the_fight_on() {
    let mut w = setup();
    let id = kensei(&mut w, "Devin", 2, &["quic"]);
    let _m = kobold(&mut w, 1000);
    said(&mut w, id, "attack kobold");
    assert!(silvermere_engine::combat::is_inside_autocombat(&w, id));
    let lines = said(&mut w, id, "invoke quic");
    assert!(!has_line(&lines, "Combat Off"), "{lines:?}");
    assert!(silvermere_engine::combat::is_inside_autocombat(&w, id));
    lua::stop();
}

#[test]
fn lasting_jutsu_take_their_slot_and_their_kai() {
    let mut w = setup();
    let all = ["ling", "retu", "flow", "stea", "fore", "nomi", "peer"];
    let id = kensei(&mut w, "Devin", 35, &all);
    w.session_mut(id)
        .unwrap()
        .character
        .as_mut()
        .unwrap()
        .maxmana = 200;
    w.session_mut(id).unwrap().character.as_mut().unwrap().mana = 200;
    let mut left = 200;
    for (short, kai, lasts) in [
        ("ling", 2, 60),
        ("retu", 6, 30),
        ("flow", 3, 40),
        ("stea", 5, 10),
        ("fore", 6, 3),
        ("nomi", 12, 28),
        ("peer", 15, 60),
    ] {
        let lines = said(&mut w, id, &format!("invoke {short}"));
        left -= kai;
        assert_eq!(mana(&w, id), left, "{short}: {lines:?}");
        let n = spell_no(&w, short);
        let c = w.session(id).unwrap().player().unwrap();
        let slot = c.spells.iter().position(|s| *s == n);
        let slot = slot.unwrap_or_else(|| panic!("{short} is on: {lines:?}"));
        assert_eq!(c.spellrnds[slot], lasts, "{short}");
        // one invoke a round
        w.session_mut(id)
            .unwrap()
            .character
            .as_mut()
            .unwrap()
            .settings
            .insert(silvermere_types::flags::PlayerSettings::CANCAST);
    }
    // Peerless Blade: every round is a Quick Draw round
    assert_eq!(lua::round_order(&mut w, id), 1);
    lua::stop();
}

#[test]
fn flowing_water_and_no_mind_make_blows_cheaper() {
    let mut w = setup();
    let id = kensei(&mut w, "Devin", 30, &["flow", "nomi"]);
    let m = kobold(&mut w, 1000);
    warm_up(&mut w, id, m);
    round(&mut w, id, m);
    let plain = &blows("Devin")[0];
    let (energy, crit) = (num(plain, "energy"), num(plain, "crit"));
    rounds(&mut w, 1);
    said(&mut w, id, "invoke flow");
    round(&mut w, id, m);
    assert_eq!(num(&blows("Devin")[0], "energy"), energy * 85 / 100);
    rounds(&mut w, 1);
    w.session_mut(id)
        .unwrap()
        .character
        .as_mut()
        .unwrap()
        .settings
        .insert(silvermere_types::flags::PlayerSettings::CANCAST);
    said(&mut w, id, "invoke nomi");
    round(&mut w, id, m);
    let both = &blows("Devin")[0];
    assert_eq!(num(both, "energy"), energy * 60 / 100, "15% and 25% add up");
    assert_eq!(num(both, "crit"), crit + 10);
    lua::stop();
}

#[test]
fn sundering_cut_strips_the_armour_for_one_round() {
    let mut w = setup();
    let id = kensei(&mut w, "Devin", 24, &["sund"]);
    let m = kobold(&mut w, 1000);
    warm_up(&mut w, id, m);
    round(&mut w, id, m);
    let plain = &blows("Devin")[0];
    let (crit, dv) = (num(plain, "crit"), num(plain, "dv"));
    assert!(num(plain, "dr") > 0, "the kobold has armour");
    rounds(&mut w, 1);
    said(&mut w, id, "invoke sund");
    assert_eq!(mana(&w, id), 34);
    round(&mut w, id, m);
    for b in blows("Devin") {
        assert_eq!(num(&b, "dr"), 0);
        assert_eq!(num(&b, "dv"), dv / 2);
        assert_eq!(num(&b, "crit"), crit + 25);
    }
    rounds(&mut w, 1);
    round(&mut w, id, m);
    assert_eq!(num(&blows("Devin")[0], "dr"), num(plain, "dr"), "spent");
    lua::stop();
}

#[test]
fn spirit_shout_freezes_the_foe_and_needs_one() {
    let mut w = setup();
    let id = kensei(&mut w, "Devin", 5, &["shou"]);
    let lines = said(&mut w, id, "invoke shou");
    assert!(
        has_line(&lines, "You have no foe before you to shout at."),
        "{lines:?}"
    );
    assert_eq!(mana(&w, id), 40, "nothing spent");
    let m = kobold(&mut w, 1000);
    round(&mut w, id, m);
    rounds(&mut w, 1);
    let lines = said(&mut w, id, "invoke shou");
    assert!(has_line(&lines, "the kobold thief freezes!"), "{lines:?}");
    assert_eq!(mana(&w, id), 38);
    // the kobold loses its next attack
    let before = crate::combat_flow::hp(&w, id);
    monster_round(&mut w, m, id);
    assert_eq!(crate::combat_flow::hp(&w, id), before);
    lua::stop();
}

#[test]
fn returning_blade_answers_a_dodge() {
    let mut w = setup();
    let id = kensei(&mut w, "Devin", 7, &["retu"]);
    w.session_mut(id).unwrap().character.as_mut().unwrap().hp = 30_000;
    w.session_mut(id).unwrap().character.as_mut().unwrap().maxhp = 30_000;
    let m = kobold(&mut w, 1000);
    said(&mut w, id, "invoke retu");
    let mut seen = Vec::new();
    for _ in 0..60 {
        monster_round(&mut w, m, id);
        seen.extend(crate::combat_flow::lines(&mut w, id));
        lua::on_round(&mut w);
        if has_line(&seen, "You answer with a returning cut!") {
            break;
        }
    }
    let at = seen
        .iter()
        .position(|l| l.contains("You answer with a returning cut!"))
        .unwrap_or_else(|| panic!("no counter: {seen:#?}"));
    assert!(seen[at - 1].contains("dodge"), "{seen:#?}");
    assert!(seen[at + 1].contains("kobold thief"), "{seen:#?}");
    lua::stop();
}

#[test]
fn swallows_return_follows_the_next_hit_with_a_second_cut() {
    let mut w = setup();
    let id = kensei(&mut w, "Devin", 12, &["swal"]);
    let m = kobold(&mut w, 1000);
    said(&mut w, id, "invoke swal");
    assert_eq!(mana(&w, id), 36);
    let lines = fight_until(
        &mut w,
        id,
        m,
        "Your blade turns back like a swallow in flight!",
    );
    let n = lines
        .iter()
        .filter(|l| l.contains("like a swallow"))
        .count();
    assert_eq!(n, 1, "once: {lines:#?}");
    lua::stop();
}

#[test]
fn eight_directions_is_a_blow_at_every_foe() {
    let mut w = setup();
    let id = kensei(&mut w, "Devin", 15, &["eigh"]);
    let lines = said(&mut w, id, "invoke eigh");
    assert!(
        has_line(&lines, "There is no foe here to cut."),
        "{lines:?}"
    );
    assert_eq!(mana(&w, id), 40);
    let k = kobold(&mut w, 1000);
    let _r = foe(&mut w, RAT, 41, 1000, 1000);
    said(&mut w, id, "invoke eigh");
    assert_eq!(mana(&w, id), 34);
    round(&mut w, id, k);
    let lines = crate::combat_flow::lines(&mut w, id);
    assert!(
        has_line(&lines, "You cut in all eight directions!"),
        "{lines:?}"
    );
    let at = |name: &str| {
        lines
            .iter()
            .filter(|l| l.contains(name) && (l.contains("cut") || l.contains("blade")))
            .count()
    };
    assert_eq!((at("kobold thief"), at("giant rat")), (1, 1), "{lines:#?}");
    lua::stop();
}

#[test]
fn finishing_stroke_kills_a_weak_foe_and_spares_the_rest() {
    let mut w = setup();
    let id = kensei(&mut w, "Devin", 27, &["fini"]);
    let m = kobold(&mut w, 900);
    round(&mut w, id, m);
    rounds(&mut w, 1);
    let lines = said(&mut w, id, "invoke fini");
    assert!(
        has_line(
            &lines,
            "The kobold thief isn't weak enough for a finishing stroke."
        ),
        "{lines:?}"
    );
    assert_eq!(mana(&w, id), 40, "nothing spent");
    // a boss is never weak enough
    w.monsters.get_mut(&KOBOLD).unwrap().regenhrs = 2;
    w.active_monsters.peek_mut(m).unwrap().hp = 100;
    let lines = said(&mut w, id, "invoke fini");
    assert!(
        has_line(
            &lines,
            "The kobold thief is too mighty to fall to a single stroke."
        ),
        "{lines:?}"
    );
    assert_eq!(mana(&w, id), 40);
    w.monsters.get_mut(&KOBOLD).unwrap().regenhrs = 0;
    let lines = said(&mut w, id, "invoke fini");
    assert!(
        has_line(
            &lines,
            "You step through the kobold thief with a single finishing stroke!"
        ),
        "{lines:?}"
    );
    assert_eq!(mana(&w, id), 32);
    assert_eq!(hp_of(&w, m), None, "dead");
    lua::stop();
}

#[test]
fn the_kensei_is_told_once_when_a_foe_can_be_finished() {
    let mut w = setup();
    let id = kensei(&mut w, "Devin", 27, &["fini"]);
    let m = kobold(&mut w, 190);
    let lines = fight_until(&mut w, id, m, "open to a finishing stroke!");
    let more = fight_until_n(&mut w, id, m, 3);
    let all: Vec<&String> = lines.iter().chain(more.iter()).collect();
    assert_eq!(
        all.iter()
            .filter(|l| l.contains("open to a finishing stroke"))
            .count(),
        1,
        "{all:#?}"
    );
    // a Kensei who hasn't the jutsu isn't told
    let other = kensei(&mut w, "Ayla", 27, &[]);
    let k2 = foe(&mut w, KOBOLD, 42, 100, 1000);
    let lines = fight_until_n(&mut w, other, k2, 3);
    assert!(!has_line(&lines, "finishing stroke"), "{lines:#?}");
    lua::stop();
}

fn fight_until_n(w: &mut World, id: SessionId, m: ActiveMonsterId, n: usize) -> Vec<String> {
    let mut all = Vec::new();
    for _ in 0..n {
        round(w, id, m);
        all.extend(crate::combat_flow::lines(w, id));
        lua::on_round(w);
    }
    all
}
