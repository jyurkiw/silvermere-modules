//! Invisibility and Mercy (invisibility/invisibility.lua): the spells, their scrolls and
//! lines, who can cast them, and the halved roll that makes monsters look past the caster
//! to someone else in the room.

use crate::casting::{energy_round, lines, plr, run};
use crate::combat_flow::{ARENA, RAT, spawn};
use crate::invis_world::{
    JORAH_MAGE, JORAH_PRIEST, MAGE, PACK, PRIEST, WARLOCK, caster, enchant, item, spell, unstarted,
    world_with,
};

use silvermere_engine::lua;
use silvermere_engine::monsters::combat_ai::do_monster_combat;
use silvermere_engine::{SessionId, World};
use silvermere_types::enums::{Currency, Magery};
use silvermere_types::ids::ActiveMonsterId;

#[test]
fn the_spells_and_their_scrolls() {
    let w = world_with(PACK);
    for (short, name, magery, shop, other) in [
        (
            "invi",
            "invisibility",
            Magery::Mage,
            JORAH_MAGE,
            JORAH_PRIEST,
        ),
        ("mrcy", "mercy", Magery::Priest, JORAH_PRIEST, JORAH_MAGE),
    ] {
        let s = &w.spells[&spell(&w, short)];
        assert_eq!(s.name, name);
        assert_eq!((s.level, s.mana, s.duration), (14, 8, 60), "{name}");
        assert_eq!((s.magery, s.magelvl), (magery, 3), "{name}");
        let scroll = item(&w, &format!("scroll of {name}"));
        assert_eq!(
            (w.items[&scroll].cost, w.items[&scroll].currency),
            (0, Currency::Gold),
            "free"
        );
        let sells = |shop| w.shops[&shop].stock.iter().any(|s| s.item == scroll);
        assert!(sells(shop) && !sells(other), "{name}");
    }
    lua::stop();
}

/// The player casts `short` on themselves; the lines.
fn cast(w: &mut World, p: SessionId, short: &str) -> Vec<String> {
    energy_round(w, p);
    run(w, p, &format!("cast {short}"))
}

fn on(w: &mut World, p: SessionId, short: &str) -> bool {
    let n = spell(w, short);
    plr(w, p).spells.contains(&n)
}

#[test]
fn a_mage_fades_from_view_and_a_priest_is_granted_mercy() {
    let mut w = world_with(PACK);
    let mage = caster(&mut w, "Ysolde", MAGE);
    let priest = caster(&mut w, "Odo", PRIEST);
    let said = cast(&mut w, mage, "invi");
    assert!(
        said.contains(&"You fade from view.".to_string()),
        "{said:?}"
    );
    assert!(on(&mut w, mage, "invi"));
    let said = cast(&mut w, priest, "mrcy");
    assert!(
        said.contains(&"You are granted divine mercy.".to_string()),
        "{said:?}"
    );
    assert!(on(&mut w, priest, "mrcy"));
    lua::stop();
}

#[test]
fn they_wear_off_with_their_own_lines() {
    let mut w = world_with(PACK);
    let mage = caster(&mut w, "Ysolde", MAGE);
    let priest = caster(&mut w, "Odo", PRIEST);
    for (p, short, off) in [
        (mage, "invi", "You fade back into view."),
        (priest, "mrcy", "The divine mercy leaves you."),
    ] {
        let n = spell(&w, short);
        enchant(&mut w, p, n, 1);
        silvermere_engine::spells::active::tick_player_spells(&mut w, p);
        assert!(!on(&mut w, p, short));
        let said = lines(&mut w, p);
        assert!(said.contains(&off.to_string()), "{said:?}");
    }
    lua::stop();
}

#[test]
fn only_the_mage_and_priest_classes_can_cast_them() {
    let mut w = world_with(PACK);
    let warlock = caster(&mut w, "Vesper", WARLOCK);
    let priest = caster(&mut w, "Odo", PRIEST);
    cast(&mut w, warlock, "invi");
    assert!(!on(&mut w, warlock, "invi"), "a Warlock's magic is level 2");
    cast(&mut w, priest, "invi");
    assert!(!on(&mut w, priest, "invi"), "not a Priest's school");
    lua::stop();
}

/// What the pack adds to the rat's roll to attack `p`.
fn draw(w: &mut World, rat: ActiveMonsterId, p: SessionId) -> i32 {
    silvermere_engine::lua::combat::monster_draw(w, rat, p)
}

#[test]
fn under_either_spell_a_monsters_roll_for_the_caster_is_halved() {
    let mut w = world_with(PACK);
    let mage = caster(&mut w, "Ysolde", MAGE);
    let priest = caster(&mut w, "Odo", PRIEST);
    let tank = caster(&mut w, "Brakka", MAGE);
    let rat = spawn(&mut w, RAT, ARENA, 1);
    assert_eq!(draw(&mut w, rat, mage), 0, "not yet");
    let (invi, mrcy) = (spell(&w, "invi"), spell(&w, "mrcy"));
    enchant(&mut w, mage, invi, 60);
    enchant(&mut w, priest, mrcy, 60);
    // 25 off a roll of under 50
    assert_eq!(draw(&mut w, rat, mage), -25);
    assert_eq!(draw(&mut w, rat, priest), -25);
    assert_eq!(draw(&mut w, rat, tank), 0, "the others' odds are their own");
    // worn off: the full odds again
    let c = plr(&mut w, mage);
    let i = c.spells.iter().position(|s| *s == invi).unwrap();
    c.spells[i] = silvermere_types::ids::SpellNo(0);
    assert_eq!(draw(&mut w, rat, mage), 0);
    lua::stop();
}

#[test]
fn the_setting_sets_how_much_less() {
    let mut w = world_with(&PACK.replace("draw = 25", "draw = 40"));
    let mage = caster(&mut w, "Ysolde", MAGE);
    let rat = spawn(&mut w, RAT, ARENA, 1);
    let n = spell(&w, "invi");
    enchant(&mut w, mage, n, 60);
    assert_eq!(draw(&mut w, rat, mage), -40);
    lua::stop();
}

#[test]
fn a_setting_out_of_range_is_refused() {
    for bad in ["-1", "1001", "2.5", "\"25\""] {
        let mut w = unstarted(&PACK.replace("draw = 25", &format!("draw = {bad}")));
        let e = lua::define_into_world(&mut w).unwrap_err();
        assert!(e.contains("settings.draw"), "{bad}: {e}");
    }
    let mut w = unstarted(&PACK.replace("draw = 25", "draw = 1000"));
    lua::define_into_world(&mut w).expect("1000 is allowed");
}

/// Through the game's own choice of target, a monster's first pick between an invisible
/// caster and a tank: the caster is picked 3 times in 8, not 1 in 2 (the halved roll, and
/// the fallback to the last player seen when no roll succeeds).
#[test]
fn a_monsters_first_pick_goes_to_the_tank_more_often() {
    use silvermere_rules::monster_ai::{Candidate, choose};
    use silvermere_types::enums::{Alignment, MonsterType};
    let mut w = world_with(PACK);
    let mage = caster(&mut w, "Ysolde", MAGE);
    let tank = caster(&mut w, "Brakka", MAGE);
    let rat = spawn(&mut w, RAT, ARENA, 1);
    let n = spell(&w, "invi");
    let mut rng = silvermere_rules::SeededRng::new(11);
    let share = |w: &mut World, rng: &mut silvermere_rules::SeededRng| -> f64 {
        let cand = |draw| Candidate {
            evil: 0,
            attackers: 0,
            fighting_me: false,
            draw,
        };
        let (dm, dt) = (draw(w, rat, mage), draw(w, rat, tank));
        let mut picked = 0;
        for i in 0..4000 {
            // either may be seen first
            let (cands, mage_at) = if i % 2 == 0 {
                ([cand(dm), cand(dt)], 0)
            } else {
                ([cand(dt), cand(dm)], 1)
            };
            if choose(MonsterType::Wanderer, Alignment::Evil, &cands, rng) == Some(mage_at) {
                picked += 1;
            }
        }
        f64::from(picked) / 4000.0
    };
    let even = share(&mut w, &mut rng);
    assert!((0.47..0.53).contains(&even), "{even}");
    enchant(&mut w, mage, n, 60);
    let less = share(&mut w, &mut rng);
    assert!((0.35..0.40).contains(&less), "{less}");
    lua::stop();
}

#[test]
fn alone_the_caster_is_still_attacked() {
    let mut w = world_with(PACK);
    let mage = caster(&mut w, "Ysolde", MAGE);
    let rat = spawn(&mut w, RAT, ARENA, 1);
    let n = spell(&w, "invi");
    enchant(&mut w, mage, n, 30000);
    for _ in 0..20 {
        let c = plr(&mut w, mage);
        c.attackers = 0;
        c.hp = c.maxhp;
        let m = w.active_monsters.peek_mut(rat).unwrap();
        m.energy = m.maxenergy as u16;
        do_monster_combat(&mut w);
        assert!(plr(&mut w, mage).attackers > 0);
    }
    lua::stop();
}
