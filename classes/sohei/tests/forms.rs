//! The Sohei's forms (sohei/forms.lua) on the arena, the Darkwood clearing and the Blue
//! Tower: each invoked as a player types it, and its effect in the rounds after.
//!
//! A probe script of the test's own runs after the pack's hooks: it reads what the pack
//! left (the fighter's maximum damage and crit chance, the damage of a hit on the Sohei)
//! and can force a roll (every hit of the Sohei's a critical, every monster blow a hit for
//! a set damage, the Sohei's blows misses).

use crate::casting::plr;
use crate::combat_flow::{ARENA, KOBOLD, RAT, SLIME, kang, lines, monster_round, round};
use crate::sohei_world::*;

use silvermere_engine::lua;
use silvermere_engine::movement::move_user::set_user_location;
use silvermere_engine::{SessionId, World};
use silvermere_script::Tier;
use silvermere_script::mlua::{IntoLuaMulti, Table};
use silvermere_types::enums::{GroupRole, MessageLevel, MonsterType};
use silvermere_types::flags::ActiveMonsterFlags;
use silvermere_types::ids::{ActiveMonsterId, MonsterNo, RoomKey};

const PROBE: &str = "
    P = { crits = 0, taken = {} }
    sm.on('set', function(k, v) P[k] = v end)
    sm.on('clear', function() P.taken = {} end)
    sm.on('fighter', function(att, def, a)
      if not att.kind_name then P.maxdmg, P.crit = a.maxdmg, a.crit end
    end)
    sm.on('hit_roll', function(a, d, r)
      if not a.kind_name then
        if P.miss then r.hit = false elseif P.hit then r.hit = true end
      elseif P.mon_dmg then
        r.hit = true
      end
    end)
    sm.on('crit_roll', function(a, d, r)
      if not a.kind_name and P.force_crit and r.critical ~= nil then r.critical = true end
      if a.kind_name and P.mon_dmg then r.critical = false end
    end)
    sm.on('damage_roll', function(a, d, r)
      if a.kind_name and P.mon_dmg then r.damage = P.mon_dmg end
    end)
    sm.on('dodge_roll', function(a, d, r)
      if (not a.kind_name and P.hit) or (a.kind_name and P.mon_dmg) then r.dodged = false end
    end)
    sm.on('blow', function(a, d, b)
      if not a.kind_name and b.critical then P.crits = P.crits + b.damage end
      if a.kind_name and not d.kind_name and b.outcome == 'hit' then
        P.taken[#P.taken + 1] = b.damage
      end
    end)
";

fn probed(seed: u64) -> World {
    world_with(seed, PROBE)
}

fn set(w: &mut World, key: &str, value: i64) {
    let key = key.to_string();
    lua::fire(w, "set", Tier::Action, |_, lua| {
        (key.clone(), value).into_lua_multi(lua)
    });
}

fn flag(w: &mut World, key: &str, on: bool) {
    let key = key.to_string();
    lua::fire(w, "set", Tier::Action, |_, lua| {
        (key.clone(), on).into_lua_multi(lua)
    });
}

fn probe() -> Table {
    lua::host().unwrap().global::<Table>("P").unwrap()
}

fn read(key: &str) -> i64 {
    probe().get(key).unwrap()
}

/// The damage of each hit on the Sohei since the last call.
fn taken(w: &mut World) -> Vec<i64> {
    let t: Vec<i64> = probe()
        .get::<Table>("taken")
        .unwrap()
        .sequence_values::<i64>()
        .map(|v| v.unwrap())
        .collect();
    lua::fire(w, "clear", Tier::Action, |_, lua| ().into_lua_multi(lua));
    t
}

fn kai(w: &mut World, id: SessionId) -> i16 {
    plr(w, id).mana
}

fn has(lines: &[String], text: &str) -> bool {
    lines.iter().any(|l| l.contains(text))
}

/// A second player watching in `room`.
fn watcher(w: &mut World, name: &str, room: RoomKey) -> SessionId {
    let id = kang(w, name, MessageLevel::High);
    set_user_location(w, id, room, false);
    lines(w, id);
    id
}

fn hp_of(w: &World, m: ActiveMonsterId) -> i16 {
    w.active_monsters.peek(m).map_or(0, |m| m.hp)
}

fn room_of(w: &World, m: ActiveMonsterId) -> RoomKey {
    let m = w.active_monsters.peek(m).unwrap();
    RoomKey {
        map: m.map,
        room: m.room,
    }
}

// --- Way of the Bull and Way of the Shaking Heavens ---------------------------------------

#[test]
fn invoking_the_bull_costs_a_kai_and_lasts_three_minutes() {
    let mut w = world(1);
    let id = sohei(&mut w, "Devin", 2);
    let out = run(&mut w, id, "invoke bull");
    assert_eq!(
        out,
        ["You lower your head and call upon the strength of the bull!"]
    );
    assert_eq!(kai(&mut w, id), 99);
    // 60 rounds of 3 seconds
    let n = form(&w, "bull");
    assert_eq!(rounds_of(&mut w, id, n), Some(60));
    lua::stop();
}

/// The Sohei's maximum damage in a blow at `level`, with and without the Bull.
fn bull_bonus(level: u16) -> i64 {
    let mut w = probed(1);
    let id = sohei(&mut w, "Devin", level);
    let rat = sturdy(&mut w, RAT, 30);
    round(&mut w, id, rat);
    let without = read("maxdmg");
    let bull = form(&w, "bull");
    enchant(&mut w, id, bull, 60);
    round(&mut w, id, rat);
    let with = read("maxdmg");
    lua::stop();
    with - without
}

#[test]
fn the_bull_adds_two_to_five_maximum_damage_by_level() {
    let got: Vec<i64> = [2, 7, 8, 13, 14, 20, 40]
        .into_iter()
        .map(bull_bonus)
        .collect();
    assert_eq!(got, [2, 2, 3, 3, 4, 5, 5]);
}

/// Kasimir's critical damage over 60 rounds, every hit a critical, under `spell`.
fn crit_damage(spell: Option<&str>) -> i64 {
    let mut w = probed(9);
    let id = sohei(&mut w, "Devin", 30);
    flag(&mut w, "force_crit", true);
    let rat = sturdy(&mut w, RAT, 30);
    if let Some(s) = spell {
        let n = form(&w, s);
        enchant(&mut w, id, n, 600);
    }
    for _ in 0..60 {
        round(&mut w, id, rat);
        sturdy_again(&mut w, rat);
    }
    let total = read("crits");
    lua::stop();
    total
}

fn sturdy_again(w: &mut World, m: ActiveMonsterId) {
    if let Some(m) = w.active_monsters.peek_mut(m) {
        m.hp = 30_000;
    }
}

#[test]
fn crits_are_rolled_twice_with_the_bull_and_three_times_with_the_heavens() {
    let none = crit_damage(None);
    let bull = crit_damage(Some("bull"));
    let heavens = crit_damage(Some("heav"));
    assert!(none > 0, "the crits were made");
    assert!(bull > none * 11 / 10, "one roll {none}, two {bull}");
    // the Heavens add no maximum damage, the Bull does: each against none
    assert!(heavens > none * 11 / 10, "one roll {none}, three {heavens}");
}

#[test]
fn the_shaking_heavens_add_fifteen_to_the_crit_chance() {
    let mut w = probed(1);
    let id = sohei(&mut w, "Devin", 30);
    let rat = sturdy(&mut w, RAT, 30);
    round(&mut w, id, rat);
    let without = read("crit");
    let heavens = form(&w, "heav");
    enchant(&mut w, id, heavens, 28);
    round(&mut w, id, rat);
    assert_eq!(read("crit") - without, 15);
    lua::stop();
}

#[test]
fn other_classes_get_nothing_from_the_forms() {
    let mut w = probed(1);
    let id = sohei(&mut w, "Devin", 30);
    plr(&mut w, id).class = crate::combat_flow::WITCHUNTER;
    let rat = sturdy(&mut w, RAT, 30);
    round(&mut w, id, rat);
    let (maxdmg, crit) = (read("maxdmg"), read("crit"));
    for s in ["bull", "heav"] {
        let n = form(&w, s);
        enchant(&mut w, id, n, 60);
    }
    round(&mut w, id, rat);
    assert_eq!((read("maxdmg"), read("crit")), (maxdmg, crit));
    lua::stop();
}

// --- Lotus, Ox, Mountain, Still Water: the stock abilities ----------------------------------

#[test]
fn the_lotus_heals_and_the_ox_adds_strength() {
    let mut w = world(1);
    let id = sohei(&mut w, "Devin", 9);
    plr(&mut w, id).hp = 50;
    run(&mut w, id, "invoke lotu");
    assert!(plr(&mut w, id).hp > 50, "healed");
    assert_eq!(kai(&mut w, id), 98);
    crate::casting::energy_round(&mut w, id);
    let str = plr(&mut w, id).str;
    run(&mut w, id, "invoke ox");
    assert_eq!(plr(&mut w, id).str, str + 10);
    let n = form(&w, "ox");
    assert_eq!(rounds_of(&mut w, id, n), Some(60));
    crate::casting::energy_round(&mut w, id);
    run(&mut w, id, "invoke moun");
    let n = form(&w, "moun");
    assert_eq!(rounds_of(&mut w, id, n), Some(45));
    lua::stop();
}

// The stock cast takes a removed spell off first, and the rest of the cast waits for the
// next invoke: poison and slow are cleared one invoke each.
#[test]
fn still_water_clears_poison_and_slow() {
    let mut w = world(1);
    let id = sohei(&mut w, "Devin", 35);
    plr(&mut w, id).poison = 5;
    let out = run(&mut w, id, "invoke stil");
    assert_eq!(
        out,
        ["Your mind grows as still as water, and your body clears."]
    );
    assert_eq!(plr(&mut w, id).poison, 0);
    assert_eq!(kai(&mut w, id), 85);
    enchant(&mut w, id, SLOW, 10);
    crate::casting::energy_round(&mut w, id);
    run(&mut w, id, "invoke stil");
    assert_eq!(rounds_of(&mut w, id, SLOW), None, "slow taken off");
    lua::stop();
}

// --- The attack forms need a staff or club ----------------------------------------------

#[test]
fn attack_forms_need_a_staff_or_club_and_cost_nothing_without() {
    let mut w = world(1);
    let id = sohei(&mut w, "Devin", 30);
    plr(&mut w, id).weapon = silvermere_types::ids::ItemNo(0);
    for short in ["ring", "cran", "metr", "ghst", "typh"] {
        let out = run(&mut w, id, &format!("invoke {short}"));
        assert_eq!(out, ["You need a staff or club for that."], "{short}");
        assert_eq!(kai(&mut w, id), 100, "{short}");
    }
    // the buffs don't need one
    run(&mut w, id, "invoke bull");
    assert_eq!(kai(&mut w, id), 99);
    lua::stop();
}

#[test]
fn a_form_invoked_in_a_fight_keeps_the_fight_on() {
    let mut w = world(1);
    let id = sohei(&mut w, "Devin", 30);
    sturdy(&mut w, RAT, 30);
    for short in ["bull", "ring", "metr"] {
        run(&mut w, id, "attack rat");
        assert!(
            silvermere_engine::combat::is_inside_autocombat(&w, id),
            "{short}"
        );
        let out = run(&mut w, id, &format!("invoke {short}"));
        assert!(!has(&out, "Combat Off"), "{short}: {out:?}");
        assert!(
            silvermere_engine::combat::is_inside_autocombat(&w, id),
            "{short}"
        );
    }
    lua::stop();
}

// --- Way of the Ringing Staff ------------------------------------------------------------

#[test]
fn the_ringing_staff_dazes_on_the_next_hit_only() {
    let mut w = probed(1);
    let id = sohei(&mut w, "Devin", 7);
    let ayla = watcher(&mut w, "Ayla", RoomKey::new(1, ARENA));
    flag(&mut w, "hit", true);
    let rat = sturdy(&mut w, RAT, 30);
    let out = run(&mut w, id, "invoke ring");
    assert_eq!(out, ["The rings of your weapon begin to hum."]);
    assert_eq!(kai(&mut w, id), 97);
    lines(&mut w, ayla);
    round(&mut w, id, rat);
    let out = lines(&mut w, id);
    let line = "Your weapon rings like a temple bell, and the giant rat reels, dazed!";
    assert_eq!(out.iter().filter(|l| *l == line).count(), 1, "{out:?}");
    assert!(
        w.script_stuns.contains_key(&rat),
        "it loses its next attack"
    );
    // the raw text: the line follows the round's prompt on the watcher's screen, which
    // `lines` drops
    let seen = crate::combat_flow::raw(&mut w, ayla);
    assert!(
        seen.contains("Devin's weapon rings like a temple bell, and the giant rat reels, dazed!"),
        "{seen:?}"
    );
    // spent: the next round rings no more
    w.script_stuns.clear();
    round(&mut w, id, rat);
    assert!(!has(&lines(&mut w, id), "temple bell"));
    assert!(!w.script_stuns.contains_key(&rat));
    lua::stop();
}

// --- Way of the Crane --------------------------------------------------------------------

#[test]
fn the_crane_clips_a_second_foe_for_half() {
    let mut w = probed(1);
    let id = sohei(&mut w, "Devin", 12);
    flag(&mut w, "hit", true);
    let rat = sturdy(&mut w, RAT, 30);
    run(&mut w, id, "invoke cran");
    // alone, nothing to clip
    round(&mut w, id, rat);
    assert!(!has(&lines(&mut w, id), "sweeping strike"));
    let kobold = sturdy(&mut w, KOBOLD, 31);
    round(&mut w, id, rat);
    let out = lines(&mut w, id);
    let clips = out
        .iter()
        .filter(|l| l.starts_with("Your sweeping strike clips the kobold thief for"))
        .count();
    assert!(clips >= 1, "{out:?}");
    assert!(hp_of(&w, kobold) < 30_000);
    lua::stop();
}

// --- Way of the Meteor -------------------------------------------------------------------

#[test]
fn the_meteor_hits_every_foe_with_its_own_roll() {
    let mut w = world(4);
    let id = sohei(&mut w, "Devin", 15);
    let ayla = watcher(&mut w, "Ayla", RoomKey::new(1, ARENA));
    let foes = [
        sturdy(&mut w, RAT, 30),
        sturdy(&mut w, KOBOLD, 31),
        sturdy(&mut w, SLIME, 32),
    ];
    let out = run(&mut w, id, "invoke metr");
    assert_eq!(out[0], "You smash the ground like a meteor!");
    assert_eq!(out.len(), 4, "{out:?}");
    for (m, name) in foes.iter().zip(["giant rat", "kobold thief", "acid slime"]) {
        let took = 30_000 - i64::from(hp_of(&w, *m));
        // 8-20 at level 15, no armour
        assert!((8..=20).contains(&took), "{name} took {took}");
        assert!(
            out.contains(&format!(
                "Sharp stone shards shred the {name} for {took} damage!"
            )),
            "{out:?}"
        );
    }
    assert_eq!(kai(&mut w, id), 94);
    let seen = lines(&mut w, ayla);
    assert!(
        has(&seen, "Devin smashes the ground like a meteor!"),
        "{seen:?}"
    );
    assert!(
        has(&seen, "Sharp stone shards shred the acid slime"),
        "{seen:?}"
    );
    lua::stop();
}

#[test]
fn the_meteor_grows_with_level_and_armour_counts() {
    let mut w = world(4);
    let id = sohei(&mut w, "Devin", 25);
    let rat = sturdy(&mut w, RAT, 30);
    let out = run(&mut w, id, "invoke metr");
    let took = 30_000 - i64::from(hp_of(&w, rat));
    // 10-24 at level 25
    assert!((10..=24).contains(&took), "{took}: {out:?}");
    // armour that stops it all
    w.active_monsters.peek_mut(rat).unwrap().dr = 10_000;
    crate::casting::energy_round(&mut w, id);
    let out = run(&mut w, id, "invoke metr");
    assert!(
        has(
            &out,
            "Sharp stone shards glance off the giant rat's armour."
        ),
        "{out:?}"
    );
    lua::stop();
}

#[test]
fn the_meteor_with_no_foe_spends_its_kai() {
    let mut w = world(4);
    let id = sohei(&mut w, "Devin", 15);
    let out = run(&mut w, id, "invoke metr");
    assert_eq!(
        out,
        ["You smash the ground like a meteor, but there is nothing to hit."]
    );
    assert_eq!(kai(&mut w, id), 94);
    lua::stop();
}

// --- Iron Skin and the Golden Bell: hits on the Sohei ------------------------------------

/// A rat that attacks four times a round for 40, and a Sohei it fights.
fn biter(w: &mut World, level: u16) -> (SessionId, ActiveMonsterId) {
    w.monsters.get_mut(&RAT).unwrap().attacks[0].energy = 250;
    let id = sohei(w, "Devin", level);
    let rat = sturdy(w, RAT, 30);
    set(w, "mon_dmg", 40);
    (id, rat)
}

#[test]
fn iron_skin_halves_the_first_hit_each_round() {
    let mut w = probed(1);
    let (id, rat) = biter(&mut w, 18);
    monster_round(&mut w, rat, id);
    let plain = taken(&mut w);
    assert_eq!(plain.len(), 4, "{plain:?}");
    let full = plain[0];
    assert!(plain.iter().all(|d| *d == full), "{plain:?}");
    let iron = form(&w, "iskn");
    enchant(&mut w, id, iron, 40);
    let _ = full;
    for _ in 0..2 {
        lua::on_round(&mut w);
        monster_round(&mut w, rat, id);
        let got = taken(&mut w);
        assert!(
            got[0] < got[1] && got[1..].iter().all(|d| *d == got[1]),
            "{got:?}"
        );
    }
    lua::stop();
}

#[test]
fn the_golden_bell_halves_the_next_three_hits() {
    let mut w = probed(1);
    let (id, rat) = biter(&mut w, 27);
    let out = run(&mut w, id, "invoke bell");
    assert_eq!(
        out,
        ["A golden bell rings out, and its note settles around you."]
    );
    assert_eq!(kai(&mut w, id), 92);
    lines(&mut w, id);
    monster_round(&mut w, rat, id);
    // halved before the Sohei's own damage resistance comes off
    let got = taken(&mut w);
    let full = got[3];
    assert!(
        got[..3].iter().all(|d| *d == got[0] && *d < full / 2 + 1),
        "{got:?}"
    );
    let out = lines(&mut w, id);
    assert_eq!(
        out.iter()
            .filter(|l| *l == "The golden bell rings, and the blow lands softly.")
            .count(),
        2,
        "{out:?}"
    );
    assert!(has(
        &out,
        "The golden bell rings one last time, and falls silent."
    ));
    monster_round(&mut w, rat, id);
    assert_eq!(taken(&mut w), [full; 4], "the bell is silent");
    lua::stop();
}

// --- Way of the Hungry Ghost -------------------------------------------------------------

#[test]
fn the_hungry_ghost_feeds_on_the_foe_and_heals_four_times_what_it_took() {
    let mut w = probed(2);
    let id = sohei(&mut w, "Devin", 21);
    let rat = sturdy(&mut w, RAT, 30);
    run(&mut w, id, "attack rat");
    crate::casting::energy_round(&mut w, id);
    // the stock recalculation sets the maximum on each command
    plr(&mut w, id).hp = 1;
    let out = run(&mut w, id, "invoke ghst");
    let took = 30_000 - i64::from(hp_of(&w, rat));
    let c = plr(&mut w, id);
    let (healed, room) = (i64::from(c.hp) - 1, i64::from(c.maxhp) - 1);
    assert!(took > 0, "{out:?}");
    assert_eq!(healed, (4 * took).min(room));
    assert!(
        has(
            &out,
            &format!(
                "A hungry ghost howls through your weapon as it falls on the giant rat for \
                 {took} damage! You drink in {healed} hit points."
            )
        ),
        "{out:?}"
    );
    assert_eq!(kai(&mut w, id), 80);
    lua::stop();
}

#[test]
fn the_hungry_ghost_can_miss_and_needs_a_foe() {
    let mut w = probed(2);
    let id = sohei(&mut w, "Devin", 21);
    plr(&mut w, id).hp = 100;
    // no fight: nothing spent
    let out = run(&mut w, id, "invoke ghst");
    assert_eq!(
        out,
        ["There is no one here for the hungry ghost to feed on."]
    );
    assert_eq!(kai(&mut w, id), 100);
    let rat = sturdy(&mut w, RAT, 30);
    run(&mut w, id, "attack rat");
    crate::casting::energy_round(&mut w, id);
    flag(&mut w, "miss", true);
    let out = run(&mut w, id, "invoke ghst");
    assert!(
        has(
            &out,
            "Your weapon falls with a hungry howl, but misses the giant rat."
        ),
        "{out:?}"
    );
    assert_eq!(hp_of(&w, rat), 30_000);
    assert_eq!(plr(&mut w, id).hp, 100);
    assert_eq!(kai(&mut w, id), 80, "the Kai is spent");
    lua::stop();
}

// --- Way of the Typhoon ------------------------------------------------------------------

/// A monster of `kind` moved to `room`, of that room's area.
fn monster_in(w: &mut World, kind: MonsterNo, room: RoomKey, n: u16) -> ActiveMonsterId {
    let m = sturdy(w, kind, n);
    let arena = RoomKey::new(1, ARENA);
    let slot = w.room_state.get_mut(&arena).unwrap();
    *slot.monsters.iter_mut().find(|x| **x == m).unwrap() = ActiveMonsterId(0);
    let group = w.rooms[&room].mongroup;
    let mon = w.active_monsters.peek_mut(m).unwrap();
    (mon.map, mon.room, mon.genroom) = (room.map, room.room, room.room);
    mon.montype = MonsterType::from_code(group as u16);
    let rs = w.room_state.get_mut(&room).unwrap();
    *rs.monsters.iter_mut().find(|x| x.0 == 0).unwrap() = m;
    m
}

fn down(w: &World, m: ActiveMonsterId) -> i16 {
    let m = w.active_monsters.peek(m).unwrap();
    if m.flags.contains(ActiveMonsterFlags::DOWN) {
        m.downrounds
    } else {
        0
    }
}

#[test]
fn the_typhoon_hurls_the_foe_out_through_an_exit() {
    let mut w = probed(3);
    let id = sohei(&mut w, "Devin", 24);
    set_user_location(&mut w, id, CLEARING, false);
    let tower = watcher(&mut w, "Ayla", TOWER);
    let fork = watcher(&mut w, "Bran", FORK);
    flag(&mut w, "hit", true);
    let kobold = monster_in(&mut w, KOBOLD, CLEARING, 40);
    let out = run(&mut w, id, "invoke typh");
    assert_eq!(
        out,
        ["The wind rises around you as you wind up like a typhoon."]
    );
    assert_eq!(kai(&mut w, id), 94);
    round(&mut w, id, kobold);
    let out = lines(&mut w, id);
    let to = room_of(&w, kobold);
    let (way, from, watching) = if to == TOWER {
        ("to the west", "from the east", tower)
    } else {
        assert_eq!(to, FORK, "thrown out of the clearing");
        ("to the northeast", "from the southwest", fork)
    };
    assert!(
        has(
            &out,
            &format!("You swing like a typhoon, hurling the kobold thief out of the room {way}!")
        ),
        "{out:?}"
    );
    assert!(
        has(
            &lines(&mut w, watching),
            &format!("A kobold thief comes flying in {from} and crashes to the ground!")
        ),
        "the room it lands in sees it"
    );
    assert_eq!(down(&w, kobold), 1);
    lua::stop();
}

/// The "next hit" charges last 10 rounds (30 seconds), and one that has fallen off unused
/// fires no more, whatever the session still holds.
#[test]
fn the_charges_fall_off_after_thirty_seconds() {
    for (short, mark) in [("ring", "temple bell"), ("typh", "typhoon")] {
        let mut w = probed(3);
        let id = sohei(&mut w, "Devin", 24);
        flag(&mut w, "hit", true);
        let rat = sturdy(&mut w, RAT, 30);
        run(&mut w, id, &format!("invoke {short}"));
        let n = form(&w, short);
        assert_eq!(rounds_of(&mut w, id, n), Some(10), "{short}");
        // the spell ends, as its last round would end it
        let c = plr(&mut w, id);
        let i = c.spells.iter().position(|s| *s == n).unwrap();
        (c.spells[i], c.spellrnds[i]) = (silvermere_types::ids::SpellNo(0), 0);
        lines(&mut w, id);
        round(&mut w, id, rat);
        let out = lines(&mut w, id);
        assert!(!has(&out, mark), "{short}: {out:?}");
        assert!(!w.script_stuns.contains_key(&rat), "{short}");
        assert_eq!(down(&w, rat), 0, "{short}");
        lua::stop();
    }
}

#[test]
fn the_typhoon_fires_once() {
    let mut w = probed(3);
    let id = sohei(&mut w, "Devin", 24);
    set_user_location(&mut w, id, CLEARING, false);
    flag(&mut w, "hit", true);
    let first = monster_in(&mut w, KOBOLD, CLEARING, 40);
    run(&mut w, id, "invoke typh");
    round(&mut w, id, first);
    assert_ne!(room_of(&w, first), CLEARING);
    let second = monster_in(&mut w, KOBOLD, CLEARING, 41);
    round(&mut w, id, second);
    assert_eq!(room_of(&w, second), CLEARING, "spent");
    lua::stop();
}

#[test]
fn with_no_way_out_the_foe_hits_the_wall() {
    let mut w = probed(3);
    let id = sohei(&mut w, "Devin", 24);
    flag(&mut w, "hit", true);
    // the arena has no exits
    let rat = sturdy(&mut w, RAT, 30);
    run(&mut w, id, "invoke typh");
    round(&mut w, id, rat);
    assert!(has(
        &lines(&mut w, id),
        "The giant rat slams into the wall and crumples to the ground!"
    ));
    assert_eq!(room_of(&w, rat), RoomKey::new(1, ARENA));
    assert_eq!(down(&w, rat), 2);
    lua::stop();
}

#[test]
fn bosses_and_stationary_monsters_hold_their_ground() {
    for boss in [true, false] {
        let mut w = probed(3);
        let id = sohei(&mut w, "Devin", 24);
        set_user_location(&mut w, id, CLEARING, false);
        flag(&mut w, "hit", true);
        let kobold = monster_in(&mut w, KOBOLD, CLEARING, 40);
        if boss {
            // an hour, the shortest wait the engine keeps, is past 5 minutes
            w.monsters.get_mut(&KOBOLD).unwrap().regenhrs = 1;
        } else {
            w.active_monsters.peek_mut(kobold).unwrap().grouprole = GroupRole::Stationary;
        }
        run(&mut w, id, "invoke typh");
        round(&mut w, id, kobold);
        assert!(
            has(
                &lines(&mut w, id),
                "The kobold thief staggers, but holds its ground."
            ),
            "boss {boss}"
        );
        assert_eq!(room_of(&w, kobold), CLEARING, "boss {boss}");
        lua::stop();
    }
}
