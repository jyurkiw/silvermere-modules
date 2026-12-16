//! Shining Strike (warlock_weapon_enchants/shining_strike.lua): the spell and its scroll,
//! the glare on each landed blow and what fire resistance does to it, the monster's worse
//! aim while blinded, and sunbolt confusing a blinded monster.

use crate::casting::lines;
use crate::combat_flow::{monster_round, round};
use crate::wwe_flametongue::SURE_HITS;
use crate::wwe_world::{
    AIKEN, CONFUSION, NEWHAVEN, PACK, SHINING_STRIKE, cast_at_rat, enchant, item, spell,
    warlock_and_rat, world_with,
};

use silvermere_engine::lua;
use silvermere_engine::{SessionId, World};
use silvermere_types::enums::{Ability, Currency};
use silvermere_types::ids::ActiveMonsterId;

/// The rat's chance to hit as the last fighter hook sees it, after the pack's.
const AIM: &str = "
    sm.on('fighter', function(att, def, a)
      if att.class == nil then aim = a.hit_pct end
    end)";

fn with_shining_strike() -> World {
    world_with(
        PACK,
        &[("shining_strike.lua", SHINING_STRIKE)],
        &[("hits.lua", SURE_HITS), ("aim.lua", AIM)],
    )
}

fn gleaming(w: &mut World) -> (SessionId, ActiveMonsterId) {
    let (p, rat) = warlock_and_rat(w, 10);
    let gldf = spell(w, "gldf");
    enchant(w, p, gldf, 60);
    (p, rat)
}

/// The rat's chance to hit in its next round, as the hooks leave it.
fn aim(w: &mut World, rat: ActiveMonsterId, p: SessionId) -> i64 {
    monster_round(w, rat, p);
    w.session_mut(p).unwrap().character.as_mut().unwrap().hp = 48;
    lua::host().unwrap().global("aim").unwrap()
}

const BLINDS: &str = "The glare from your mirrored weapon blinds giant rat!";

fn count(said: &[String], line: &str) -> usize {
    said.iter().filter(|l| *l == line).count()
}

/// The landed blows in a round's lines.
fn hits(said: &[String]) -> usize {
    said.iter()
        .filter(|l| l.starts_with("You ") && l.ends_with(" damage!"))
        .count()
}

#[test]
fn the_spell_and_its_scroll() {
    let w = with_shining_strike();
    let gldf = spell(&w, "gldf");
    let s = &w.spells[&gldf];
    assert_eq!(s.name, "shining strike");
    assert_eq!((s.level, s.mana, s.duration), (10, 16, 60));
    let scroll = item(&w, "scroll of shining strike");
    assert_eq!(
        (w.items[&scroll].cost, w.items[&scroll].currency),
        (125, Currency::Gold)
    );
    let sells = |shop| w.shops[&shop].stock.iter().any(|s| s.item == scroll);
    assert!(!sells(AIKEN) && !sells(NEWHAVEN));
    lua::stop();
}

#[test]
fn each_landed_blow_blinds_and_the_monster_hits_less_often() {
    let mut w = with_shining_strike();
    let (p, rat) = gleaming(&mut w);
    let clear = aim(&mut w, rat, p);
    round(&mut w, p, rat);
    let said = lines(&mut w, p);
    let n = count(&said, BLINDS);
    assert_eq!(n, hits(&said), "one a blow: {said:?}");
    assert!(n >= 1);
    // 5% a blow, up to five
    assert_eq!(aim(&mut w, rat, p), clear - 5 * n.min(5) as i64);
    lua::stop();
}

#[test]
fn the_glare_stacks_to_five_blows() {
    let mut w = with_shining_strike();
    let (p, rat) = gleaming(&mut w);
    let clear = aim(&mut w, rat, p);
    for _ in 0..4 {
        round(&mut w, p, rat);
    }
    assert_eq!(aim(&mut w, rat, p), clear - 25);
    lua::stop();
}

#[test]
fn the_glare_lasts_to_the_end_of_the_next_round() {
    let mut w = with_shining_strike();
    let (p, rat) = gleaming(&mut w);
    let clear = aim(&mut w, rat, p);
    round(&mut w, p, rat);
    lines(&mut w, p);
    lua::on_round(&mut w);
    assert!(lines(&mut w, p).is_empty());
    assert!(aim(&mut w, rat, p) < clear, "still blinded");
    lines(&mut w, p);
    lua::on_round(&mut w);
    assert_eq!(
        lines(&mut w, p),
        vec!["giant rat recovers from their blindness."]
    );
    assert_eq!(aim(&mut w, rat, p), clear);
    lua::stop();
}

#[test]
fn fire_immunity_stops_the_glare_and_resistance_may_resist_it() {
    let mut w = with_shining_strike();
    let (p, rat) = gleaming(&mut w);
    let resist = |w: &mut World, pct| {
        w.monsters
            .get_mut(&crate::combat_flow::RAT)
            .unwrap()
            .abilities[0] = (Ability::HotDefence, pct);
    };
    resist(&mut w, 100);
    let clear = aim(&mut w, rat, p);
    round(&mut w, p, rat);
    let said = lines(&mut w, p);
    let nothing = "The glare from your mirrored weapon does nothing!";
    assert_eq!(count(&said, nothing), hits(&said), "{said:?}");
    assert_eq!(count(&said, BLINDS), 0);
    assert_eq!(aim(&mut w, rat, p), clear);
    // half: some resisted, some not, every blow one or the other
    resist(&mut w, 50);
    let resisted = "The glare from your mirrored weapon is resisted!";
    let (mut r, mut b, mut h) = (0, 0, 0);
    for _ in 0..10 {
        round(&mut w, p, rat);
        let said = lines(&mut w, p);
        r += count(&said, resisted);
        b += count(&said, BLINDS);
        h += hits(&said);
        lua::on_round(&mut w);
        lua::on_round(&mut w);
        w.active_monsters.peek_mut(rat).unwrap().hp = 200;
    }
    assert!(r > 0 && b > 0, "{r} resisted, {b} blinded");
    assert_eq!(r + b, h);
    lua::stop();
}

fn confusion(w: &World, rat: ActiveMonsterId) -> Option<i16> {
    w.active_monsters
        .peek(rat)?
        .spells
        .iter()
        .find(|s| s.spell == CONFUSION)
        .map(|s| s.rounds)
}

const STUMBLES: &str = "Your Sunbolt blinds giant rat and they stumble around blind!";

#[test]
fn a_sunbolt_at_a_blinded_monster_confuses_it_for_three_rounds() {
    let mut w = with_shining_strike();
    let (p, rat) = gleaming(&mut w);
    // not blinded: a plain sunbolt
    let said = cast_at_rat(&mut w, p, "sbol");
    assert!(!said.contains(&STUMBLES.to_string()), "{said:?}");
    assert_eq!(confusion(&w, rat), None);
    round(&mut w, p, rat);
    lines(&mut w, p);
    let said = cast_at_rat(&mut w, p, "sbol");
    let at = |l: &str| said.iter().position(|x| x.starts_with(l)).unwrap();
    assert!(at(STUMBLES) > at("You cast sunbolt"), "{said:?}");
    assert_eq!(confusion(&w, rat), Some(3));
    // the glare is used up: it doesn't wear off later
    lua::on_round(&mut w);
    lua::on_round(&mut w);
    assert!(lines(&mut w, p).is_empty());
    lua::stop();
}

#[test]
fn a_failed_sunbolt_leaves_the_glare() {
    let mut w = with_shining_strike();
    let (p, rat) = gleaming(&mut w);
    round(&mut w, p, rat);
    lines(&mut w, p);
    crate::casting::plr(&mut w, p).spellcast = -200;
    let said = cast_at_rat(&mut w, p, "sbol");
    assert!(!said.contains(&STUMBLES.to_string()), "{said:?}");
    assert_eq!(confusion(&w, rat), None);
    crate::casting::plr(&mut w, p).spellcast = 200;
    let said = cast_at_rat(&mut w, p, "sbol");
    assert!(said.contains(&STUMBLES.to_string()), "{said:?}");
    lua::stop();
}
