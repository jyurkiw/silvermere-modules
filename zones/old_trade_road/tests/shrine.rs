//! The orc shrine (old_trade_road/orc_shrine.lua): GO HOLE down to the dark entrance, the
//! shadowy shrine, the orc war-shaman's fight (war_shaman_fight.lua) and his head
//! (janus_head.lua).

use crate::combat_flow;
use crate::old_trade_road::{GATE, NORTH, SOUTH, known, monster_in, named, world};

use std::collections::BTreeSet;

use silvermere_engine::commands::input::execute_input;
use silvermere_engine::display::light::light_at;
use silvermere_engine::lua::{self, rooms};
use silvermere_engine::movement::move_user::{move_user, set_user_location};
use silvermere_engine::{SessionId, World};
use silvermere_script::Tier;
use silvermere_script::mlua::IntoLuaMulti;
use silvermere_testkit::fixtures::base::enter;
use silvermere_types::enums::{Ability, MessageLevel};
use silvermere_types::ids::{ActiveMonsterId, ItemNo, RoomKey, SpellNo};

const SHAMAN: &str = "orc war-shaman";
const GUARD: &str = "orc bodyguard";
/// What each of a chain's five hits may do.
const HITS: [(i16, i16); 5] = [(8, 14), (8, 16), (8, 18), (8, 20), (8, 22)];

/// What the player was sent since the last call, without its colours. (The usual `lines`
/// drops what follows a prompt on its line, as a script's lines do.)
pub fn lines(w: &mut World, id: SessionId) -> Vec<String> {
    let raw = combat_flow::raw(w, id);
    let mut text = String::new();
    let mut parts = raw.split('\u{1b}');
    text.push_str(parts.next().unwrap_or(""));
    for part in parts {
        // an escape ends at its first letter
        let end = part
            .find(|c: char| c.is_ascii_alphabetic())
            .map_or(0, |i| i + 1);
        text.push_str(&part[end..]);
    }
    text.split("\r\n").map(str::to_string).collect()
}

fn shrine() -> RoomKey {
    named("shadowy_shrine")
}

fn entrance() -> RoomKey {
    named("dark_entrance")
}

fn hp(w: &World, id: SessionId) -> i16 {
    w.session(id).unwrap().player().unwrap().hp
}

fn at(w: &World, id: SessionId) -> RoomKey {
    let p = w.session(id).unwrap().player().unwrap();
    RoomKey {
        map: p.map,
        room: p.room,
    }
}

/// Whole again, and never resisting: each round starts from 500.
fn heal(w: &mut World, ids: &[SessionId]) {
    for &id in ids {
        let p = w.session_mut(id).unwrap().character.as_mut().unwrap();
        (p.hp, p.maxhp, p.mr) = (500, 500, 0);
        // a death costs a life; with none left the character is deleted
        p.lives = 9;
    }
}

fn spell_no(w: &World, name: &str, monster_school: bool) -> SpellNo {
    use silvermere_types::enums::Magery;
    w.spells
        .values()
        .find(|s| s.name == name && (s.magery == Magery::Monster) == monster_school)
        .unwrap_or_else(|| panic!("{name} is defined"))
        .number
}

fn has(w: &World, id: SessionId, spell: SpellNo) -> bool {
    let p = w.session(id).unwrap().player().unwrap();
    p.spells.contains(&spell)
}

/// Who is charged: never more than one.
fn charged(w: &World, ids: &[SessionId]) -> Option<SessionId> {
    let charge = spell_no(w, "lightning charge", true);
    let on: Vec<_> = ids
        .iter()
        .copied()
        .filter(|&i| w.is_in_game(i) && has(w, i, charge))
        .collect();
    assert!(on.len() <= 1, "more than one player charged: {on:?}");
    on.first().copied()
}

fn round(w: &mut World) {
    lua::fire(w, "round_tick", Tier::Event, |_, lua| {
        ().into_lua_multi(lua)
    });
    rooms::run_queued(w);
}

/// The players hurt by a round, and by how much. Everyone starts it whole.
fn round_hurts(w: &mut World, ids: &[SessionId]) -> Vec<(SessionId, i16)> {
    heal(w, ids);
    round(w);
    ids.iter()
        .filter(|&&i| hp(w, i) != 500)
        .map(|&i| (i, 500 - hp(w, i)))
        .collect()
}

fn count(w: &World, key: RoomKey, name: &str) -> usize {
    let k = known(w, name).number;
    w.room_state[&key]
        .monsters
        .iter()
        .filter(|m| m.0 != 0 && w.active_monsters.peek(**m).is_some_and(|a| a.knownnum == k))
        .count()
}

/// `n` players in the shrine with the war-shaman, no blow struck yet.
fn party(w: &mut World, n: usize) -> (Vec<SessionId>, ActiveMonsterId) {
    let names = ["Ayla", "Bern", "Cora", "Dain", "Edda"];
    let ids: Vec<_> = names[..n]
        .iter()
        .map(|name| enter(w, name, GATE.room.0, MessageLevel::Low))
        .collect();
    set_user_location(w, ids[0], entrance(), true);
    move_user(w, ids[0], NORTH, 0);
    assert_eq!(at(w, ids[0]), shrine(), "north of the entrance");
    for &id in &ids[1..] {
        set_user_location(w, id, shrine(), true);
    }
    rooms::run_queued(w);
    heal(w, &ids);
    let m = monster_in(w, shrine(), SHAMAN);
    (ids, m)
}

/// The war-shaman's first blow, at `id`, which starts the fight.
fn first_blow(w: &mut World, m: ActiveMonsterId, id: SessionId) {
    combat_flow::monster_round(w, m, id);
    rooms::run_queued(w);
}

fn all_lines(w: &mut World, ids: &[SessionId]) -> String {
    ids.iter()
        .flat_map(|&i| lines(w, i))
        .collect::<Vec<_>>()
        .join("\n")
}

fn kill(w: &mut World, by: SessionId, mon: ActiveMonsterId) {
    w.active_monsters.peek_mut(mon).unwrap().hp = 0;
    silvermere_engine::combat::kill_monster::check_kill_monster(w, mon, Some(by));
    rooms::run_queued(w);
}

// ---- the rooms ----

#[test]
fn go_hole_leads_down_to_the_dark_entrance_and_back() {
    let mut w = world();
    let ayla = enter(&mut w, "Ayla", GATE.room.0, MessageLevel::Low);
    let hole = named("orc_hole_1");
    set_user_location(&mut w, ayla, hole, true);
    execute_input(&mut w, ayla, "go hole", false);
    assert_eq!(at(&w, ayla), entrance());
    execute_input(&mut w, ayla, "go hole", false);
    assert_eq!(at(&w, ayla), hole);
    // north of the entrance is the shrine, and south of that the entrance: no other way out
    let leads = |key: RoomKey| -> Vec<(usize, u32)> {
        let r = w.room(key).unwrap();
        let ways = r.exits.iter().enumerate();
        ways.filter(|(_, e)| e.target.0 != 0)
            .map(|(d, e)| (d, e.target.0))
            .collect()
    };
    assert_eq!(
        leads(shrine()),
        [(SOUTH as usize, entrance().room.0)],
        "the collapsed tunnel is no exit"
    );
    assert!(leads(entrance()).contains(&(NORTH as usize, shrine().room.0)));
    let desc = w.room(shrine()).unwrap().desc.join(" ");
    assert!(desc.contains("northwest a tunnel"), "{desc}");
    lua::stop();
}

#[test]
fn both_rooms_are_pitch_black_and_one_torch_lights_them_for_everyone() {
    let mut w = world();
    let ayla = enter(&mut w, "Ayla", GATE.room.0, MessageLevel::Low);
    let bern = enter(&mut w, "Bern", GATE.room.0, MessageLevel::Low);
    for key in [entrance(), shrine()] {
        w.session_mut(ayla)
            .unwrap()
            .character
            .as_mut()
            .unwrap()
            .light = 0;
        set_user_location(&mut w, ayla, key, true);
        set_user_location(&mut w, bern, key, true);
        let (light, words) = light_at(&w, bern).unwrap();
        assert_eq!((light, words.text()), (-225, "pitch black"));
        lines(&mut w, bern);
        execute_input(&mut w, bern, "look", false);
        let seen = lines(&mut w, bern).join("\n");
        assert!(!seen.contains(&w.room(key).unwrap().name), "{seen}");
        // Ayla's torch, the stock 100
        w.session_mut(ayla)
            .unwrap()
            .character
            .as_mut()
            .unwrap()
            .light = 100;
        execute_input(&mut w, bern, "look", false);
        let seen = lines(&mut w, bern).join("\n");
        assert!(seen.contains(&w.room(key).unwrap().name), "{seen}");
    }
    lua::stop();
}

// ---- the monsters ----

#[test]
fn the_war_shaman_is_on_par_with_the_kobold_king() {
    let w = world();
    let s = known(&w, SHAMAN);
    assert_eq!(i64::from(s.exp) * i64::from(s.level), 2250);
    assert_eq!((s.maxhp, s.ac, s.dr), (250, 30, 2));
    assert_eq!((s.maxalive, s.regenhrs), (1, 1), "one, back in an hour");
    assert_eq!(s.weapon.0, 0, "the macana isn't an item");
    assert_eq!((s.spells[0].spell.0, s.spells[0].pct), (30, 35));
    assert_eq!(w.room(shrine()).unwrap().specmon, s.number);
    let g = known(&w, GUARD);
    assert_eq!(i64::from(g.exp) * i64::from(g.level), 75);
    assert_eq!((g.maxhp, g.ac, g.dr, g.maxalive), (60, 22, 1, 3));
    // nobody wields the lightning but him
    use silvermere_types::enums::Magery;
    for name in ["chain lightning", "lightning charge", "bolt venom"] {
        let n = spell_no(&w, name, true);
        assert_eq!(w.spells[&n].magery, Magery::Monster);
    }
    lua::stop();
}

#[test]
fn the_first_blow_calls_three_bodyguards_once_in_his_life() {
    let mut w = world();
    let (ids, m) = party(&mut w, 2);
    round(&mut w);
    assert_eq!(count(&w, shrine(), GUARD), 0, "no blow yet");
    assert_eq!(charged(&w, &ids), None);
    lines(&mut w, ids[1]);
    first_blow(&mut w, m, ids[0]);
    assert_eq!(count(&w, shrine(), GUARD), 3);
    let seen = lines(&mut w, ids[1]).join("\n");
    assert!(seen.contains("bellows for his guards"), "{seen}");
    assert!(
        seen.contains("An orc bodyguard shoulders out of the shadows!"),
        "{seen}"
    );
    // more blows, and guards killed: no more come
    let guard = monster_in(&w, shrine(), GUARD);
    kill(&mut w, ids[0], guard);
    for _ in 0..5 {
        heal(&mut w, &ids);
        first_blow(&mut w, m, ids[0]);
        round(&mut w);
    }
    assert_eq!(count(&w, shrine(), GUARD), 2);
    // nor for a spell at him, which would start a fight too
    spell_at_him(&mut w, ids[0], m);
    assert_eq!(count(&w, shrine(), GUARD), 2);
    lua::stop();
}

/// A player's spell at the war-shaman has gone off.
fn spell_at_him(w: &mut World, id: SessionId, m: ActiveMonsterId) {
    use silvermere_script::mlua::{IntoLua, MultiValue, Value};
    lua::fire(w, "cast_done", Tier::Action, |h, lua| {
        Ok(MultiValue::from_vec(vec![
            h.player(id)?,
            h.monster(m)?,
            1.into_lua(lua)?,
            Value::Nil,
        ]))
    });
    rooms::run_queued(w);
}

#[test]
fn a_spell_at_him_starts_the_fight_too() {
    let mut w = world();
    let (ids, m) = party(&mut w, 2);
    spell_at_him(&mut w, ids[0], m);
    assert_eq!(count(&w, shrine(), GUARD), 3);
    assert_eq!(round_hurts(&mut w, &ids).len(), 1, "and the lightning");
    lua::stop();
}

// ---- chain lightning ----

#[test]
fn the_chain_leaps_five_rounds_growing_and_never_strikes_twice_in_a_row() {
    let mut w = world();
    let (ids, m) = party(&mut w, 4);
    first_blow(&mut w, m, ids[0]);
    let mut last = None;
    let mut top = [0; 5];
    let mut struck = BTreeSet::new();
    // 300 chains, back to back: every fifth round is a new cast
    for chain in 0..300 {
        for (n, (min, max)) in HITS.into_iter().enumerate() {
            let hurt = round_hurts(&mut w, &ids);
            assert_eq!(hurt.len(), 1, "chain {chain} hit {n}: {hurt:?}");
            let (who, damage) = hurt[0];
            assert!(
                (min..=max).contains(&damage),
                "chain {chain} hit {n}: {damage}"
            );
            if n > 0 {
                assert_ne!(last, Some(who), "the same player twice in a row");
            }
            assert_eq!(charged(&w, &ids), Some(who));
            top[n] = top[n].max(damage);
            struck.insert(who.0);
            last = Some(who);
        }
    }
    // the most each hit did shows it growing, and everyone is struck in time
    assert_eq!(top, HITS.map(|h| h.1));
    assert_eq!(struck.len(), 4);
    lua::stop();
}

#[test]
fn a_charged_player_who_runs_out_alone_breaks_it_until_the_five_rounds_are_up() {
    let mut w = world();
    let (ids, m) = party(&mut w, 3);
    first_blow(&mut w, m, ids[0]);
    assert_eq!(round_hurts(&mut w, &ids).len(), 1, "round 1: the cast");
    let runner = charged(&w, &ids).unwrap();
    move_user(&mut w, runner, SOUTH, 0);
    assert_eq!(at(&w, runner), entrance());
    all_lines(&mut w, &ids);
    // round 2: nobody to leap to
    assert_eq!(round_hurts(&mut w, &ids), []);
    assert_eq!(charged(&w, &ids), None);
    let seen = lines(&mut w, runner).join("\n");
    assert!(seen.contains("drains away into the ground"), "{seen}");
    // rounds 3 to 5: he can't cast again yet
    for n in 3..=5 {
        assert_eq!(round_hurts(&mut w, &ids), [], "round {n}");
    }
    // round 6: a new cast, at the two still with him
    let hurt = round_hurts(&mut w, &ids);
    assert_eq!(hurt.len(), 1);
    assert_ne!(hurt[0].0, runner);
    assert!((8..=14).contains(&hurt[0].1), "grown back to nothing");
    lua::stop();
}

#[test]
fn it_follows_those_who_run_together() {
    let mut w = world();
    let (ids, m) = party(&mut w, 3);
    first_blow(&mut w, m, ids[0]);
    round_hurts(&mut w, &ids);
    let runner = charged(&w, &ids).unwrap();
    let friend = *ids.iter().find(|&&i| i != runner).unwrap();
    for id in [runner, friend] {
        move_user(&mut w, id, SOUTH, 0);
    }
    // to and fro between the two outside, never the one who stayed
    for expected in [friend, runner, friend, runner] {
        let hurt = round_hurts(&mut w, &ids);
        assert_eq!(hurt.len(), 1);
        assert_eq!(hurt[0].0, expected);
    }
    lua::stop();
}

#[test]
fn it_leaps_on_from_where_a_charged_player_dies() {
    // killed by the lightning itself, and by something else
    for by_lightning in [true, false] {
        let mut w = world();
        let (ids, m) = party(&mut w, 3);
        first_blow(&mut w, m, ids[0]);
        round_hurts(&mut w, &ids);
        let first = charged(&w, &ids).unwrap();
        let dead = if by_lightning {
            // the next leap kills whoever it strikes: a hit point each, far past dead
            for &id in &ids {
                let p = w.session_mut(id).unwrap().character.as_mut().unwrap();
                p.hp = 1;
                p.maxhp = 1;
            }
            round(&mut w);
            *ids.iter()
                .find(|&&i| i != first && at(&w, i) != shrine())
                .expect("somebody died and woke elsewhere")
        } else {
            let p = w.session_mut(first).unwrap().character.as_mut().unwrap();
            p.hp = -500;
            silvermere_engine::combat::kill_user::check_kill_user(&mut w, first);
            rooms::run_queued(&mut w);
            first
        };
        assert_ne!(at(&w, dead), shrine(), "by lightning: {by_lightning}");
        assert_eq!(charged(&w, &ids), None);
        let hurt = round_hurts(&mut w, &ids);
        assert_eq!(hurt.len(), 1, "by lightning: {by_lightning}");
        assert_ne!(hurt[0].0, dead);
        assert_eq!(charged(&w, &ids), Some(hurt[0].0));
        lua::stop();
    }
}

#[test]
fn it_leaps_on_when_the_cast_itself_kills() {
    let mut w = world();
    let (ids, m) = party(&mut w, 3);
    first_blow(&mut w, m, ids[0]);
    for &id in &ids {
        let p = w.session_mut(id).unwrap().character.as_mut().unwrap();
        (p.hp, p.maxhp) = (1, 1);
    }
    w.config.death_hp = 0;
    round(&mut w);
    let dead: Vec<_> = ids.iter().filter(|&&i| at(&w, i) != shrine()).collect();
    assert_eq!(dead.len(), 1, "the cast kills one");
    let hurt = round_hurts(&mut w, &ids);
    assert_eq!(hurt.len(), 1);
    assert_ne!(hurt[0].0, *dead[0]);
    lua::stop();
}

#[test]
fn it_leaps_on_from_a_player_who_leaves_the_game() {
    let mut w = world();
    let (ids, m) = party(&mut w, 3);
    first_blow(&mut w, m, ids[0]);
    round_hurts(&mut w, &ids);
    let gone = charged(&w, &ids).unwrap();
    w.logoff(gone);
    let left: Vec<_> = ids.iter().copied().filter(|&i| i != gone).collect();
    assert_eq!(round_hurts(&mut w, &left).len(), 1);
    lua::stop();
}

#[test]
fn his_death_ends_the_chain() {
    let mut w = world();
    let (ids, m) = party(&mut w, 3);
    first_blow(&mut w, m, ids[0]);
    round_hurts(&mut w, &ids);
    assert!(charged(&w, &ids).is_some());
    all_lines(&mut w, &ids);
    kill(&mut w, ids[0], m);
    assert_eq!(charged(&w, &ids), None);
    assert!(all_lines(&mut w, &ids).contains("The lightning gutters out."));
    for _ in 0..12 {
        assert_eq!(round_hurts(&mut w, &ids), []);
    }
    lua::stop();
}

#[test]
fn lightning_resistance_cuts_the_cast_and_every_leap_alike() {
    let mut w = world();
    let (ids, m) = party(&mut w, 2);
    // everyone of this race takes half
    let race = w.session(ids[0]).unwrap().player().unwrap().race;
    for r in [
        Some(race),
        w.session(ids[1]).unwrap().player().map(|p| p.race),
    ] {
        w.races.get_mut(&r.unwrap()).unwrap().abilities[0] = (Ability::ResistLightning, 50);
    }
    first_blow(&mut w, m, ids[0]);
    for chain in 0..60 {
        for (n, (min, max)) in HITS.into_iter().enumerate() {
            let hurt = round_hurts(&mut w, &ids);
            assert_eq!(hurt.len(), 1);
            let damage = hurt[0].1;
            assert!(
                (min / 2..=max / 2).contains(&damage),
                "chain {chain} hit {n}: {damage}"
            );
        }
    }
    lua::stop();
}

/// The game's own combat rounds, with four players who only stand there: he starts it.
#[test]
fn a_fight_run_by_the_games_own_rounds() {
    use silvermere_engine::combat::autocombat::background_energy;
    let mut w = world();
    let (ids, _) = party(&mut w, 4);
    let mut seen = String::new();
    for _ in 0..40 {
        heal(&mut w, &ids);
        background_energy(&mut w);
        rooms::run_queued(&mut w);
        charged(&w, &ids);
        seen += &all_lines(&mut w, &ids);
    }
    assert_eq!(count(&w, shrine(), GUARD), 3);
    for line in [
        "bellows for his guards!",
        "Orc war-shaman clubs you for",
        "chain lightning tears through you for",
        "Lightning crackles over your skin, looking for a way out!",
        "Lightning leaps from",
        "Your skin stops crackling.",
        "elemental chaos",
        "Orc bodyguard slashes you for",
    ] {
        assert!(seen.contains(line), "never saw {line:?}:\n{seen}");
    }
    lua::stop();
}

// ---- the poison bolt ----

/// Casts a cure poison on the player.
pub fn cure_poison(w: &mut World, id: SessionId) {
    let mut cure = w.spells[&SpellNo(30)].clone();
    cure.number = SpellNo(900);
    cure.name = "cure poison".into();
    cure.element = silvermere_types::enums::Element::from_code(4);
    cure.abilities[0] = (Ability::CurePoison, 0);
    w.spells.insert(cure.number, cure);
    silvermere_engine::spells::room::room_cast_on_user(w, id, SpellNo(900));
}

#[test]
fn one_player_alone_gets_the_poison_bolt() {
    let mut w = world();
    let (ids, m) = party(&mut w, 1);
    let ayla = ids[0];
    let venom = spell_no(&w, "bolt venom", true);
    first_blow(&mut w, m, ayla);
    // twice over: the hit, 3 a round for five rounds, the last of them with the next hit
    let hurt = |w: &mut World| round_hurts(w, &ids).first().map_or(0, |h| h.1);
    let first = hurt(&mut w);
    assert!((10..=16).contains(&first), "{first}");
    assert!(has(&w, ayla, venom));
    assert_eq!(charged(&w, &ids), None, "no lightning");
    for n in 2..=5 {
        assert_eq!(hurt(&mut w), 3, "round {n}");
    }
    let sixth = hurt(&mut w);
    assert!((13..=19).contains(&sixth), "{sixth}");
    // cured: nothing more until the next bolt
    cure_poison(&mut w, ayla);
    assert!(!has(&w, ayla, venom));
    for n in 7..=10 {
        assert_eq!(hurt(&mut w), 0, "round {n}, cured");
    }
    // a kang takes none of it: not the hit, nor the poison
    let race = w.session(ayla).unwrap().player().unwrap().race;
    w.races.get_mut(&race).unwrap().abilities[0] = (Ability::PoisonImmune, 100);
    for n in 11..=20 {
        assert_eq!(hurt(&mut w), 0, "round {n}, immune");
        assert!(!has(&w, ayla, venom));
    }
    lua::stop();
}

#[test]
fn the_bolts_poison_outlives_him_but_runs_its_course() {
    let mut w = world();
    let (ids, m) = party(&mut w, 1);
    first_blow(&mut w, m, ids[0]);
    assert_eq!(round_hurts(&mut w, &ids).len(), 1, "the bolt");
    kill(&mut w, ids[0], m);
    let poison: Vec<_> = (0..9)
        .map(|_| round_hurts(&mut w, &ids).first().map_or(0, |h| h.1))
        .collect();
    assert_eq!(poison, [3, 3, 3, 3, 3, 0, 0, 0, 0]);
    lua::stop();
}

// ---- his head ----

#[test]
fn his_head_drops_a_quarter_of_the_time() {
    let w = world();
    let s = known(&w, SHAMAN);
    let head = &s.items[0];
    assert_eq!(
        w.items[&head.item].name, "head of the orc war-shaman",
        "the head, and nothing else"
    );
    assert_eq!(head.pct, 25);
    assert!(s.items[1..].iter().all(|i| i.item.0 == 0));
    lua::stop();
}

#[test]
fn turn_in_head_pays_in_full_once_and_less_after() {
    let mut w = world();
    let head: ItemNo = known(&w, SHAMAN).items[0].item;
    let tent = named("command_tent");
    let id = combat_flow::kang(&mut w, "Ayla", MessageLevel::Low);
    let account = w.session(id).unwrap().account.as_ref().unwrap().id;
    w.pack_stores.load_character(account, Vec::new());
    set_user_location(&mut w, id, tent, true);
    rooms::tick(&mut w);
    w.session_mut(id)
        .unwrap()
        .character
        .as_mut()
        .unwrap()
        .maxwgt = 20000;
    let say = |w: &mut World, line: &str| {
        lines(w, id);
        execute_input(w, id, line, false);
        lines(w, id).join("\n")
    };
    let me = |w: &World| {
        let p = w.session(id).unwrap().player().unwrap();
        let heads = p.items.iter().filter(|i| **i == head).count();
        (p.coins.gold, heads)
    };
    let seen = say(&mut w, "ask janus shaman");
    assert!(seen.contains("TURN IN HEAD"), "{seen}");
    assert!(
        seen.contains("Quest started: The war-shaman's head"),
        "{seen}"
    );
    let seen = say(&mut w, "turn in head");
    assert!(seen.contains("I don't see a head"), "{seen}");
    for _ in 0..3 {
        assert!(silvermere_engine::items::inventory::add_item_to_inventory(
            &mut w, id, head, -2
        ));
    }
    let gold = me(&w).0;
    // one head a time: 5000 and 250 for the first, then 500 and 50
    for (left, exp, paid) in [(2, 5000, 250), (1, 500, 300), (0, 500, 350)] {
        let seen = say(&mut w, "turn in head");
        assert!(
            seen.contains(&format!("You gain {exp} experience")),
            "{seen}"
        );
        assert_eq!(me(&w), (gold + paid, left));
    }
    // the emblems still answer to the same words
    assert!(say(&mut w, "turn in emblems").contains("You've no emblems on you"));
    // and only in the tent
    set_user_location(&mut w, id, named("warmage_camp"), true);
    assert!(!say(&mut w, "turn in head").contains("Janus"));
    lua::stop();
}

// what tools that show monsters are told: his record has only the elemental chaos
#[test]
fn both_war_shamans_scripted_spells_are_declared() {
    let w = world();
    let defs = crate::support::definitions(&w);
    assert_eq!(
        defs.maps[&named("trade_road_1").map.0],
        "The Old Trade Road"
    );
    let casts = defs.casts;
    let of = |name: &str| -> Vec<(String, String)> {
        let m = w.monsters.values().find(|m| m.name == name).unwrap();
        casts
            .iter()
            .filter(|c| c.monster == i64::from(m.number.0))
            .map(|c| {
                let spell = &w.spells[&SpellNo(c.spell as _)];
                (spell.name.clone(), c.when.clone())
            })
            .collect()
    };
    let orc = of(SHAMAN);
    let names: Vec<&str> = orc.iter().map(|(n, _)| n.as_str()).collect();
    assert_eq!(
        names,
        [
            "chain lightning",
            "lightning charge",
            "poison bolt",
            "bolt venom"
        ]
    );
    assert!(orc[0].1.starts_with("every 5 rounds"), "{}", orc[0].1);
    let goblin = of("goblin war-shaman");
    let names: Vec<&str> = goblin.iter().map(|(n, _)| n.as_str()).collect();
    assert_eq!(names, ["poison bolt", "bolt venom"]);
    lua::stop();
}
