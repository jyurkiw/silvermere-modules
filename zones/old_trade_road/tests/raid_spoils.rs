//! What the warchief leaves (raid/spoils.lua): his chest, the banner two captains pay for, and the horn.

use crate::old_trade_road::{GATE, kill, named};
use crate::old_trade_road_bull_yard::{player, put};
use crate::old_trade_road_maze::say;
use crate::old_trade_road_raid::{ask, raid, run, warchief};
use crate::old_trade_road_shrine::lines;

use silvermere_engine::lua::{self, rooms};
use silvermere_engine::player_session::AccountRef;
use silvermere_engine::{SessionId, World};
use silvermere_types::ids::AccountId;

const SPOILS: &str = "local S = sm.require('packs.old_trade_road.raid.spoils')";

fn exp(w: &World, id: SessionId) -> i64 {
    w.session(id).unwrap().player().unwrap().exp as i64
}

fn give(w: &mut World, item: &str) {
    run(
        w,
        &format!(
            "{SPOILS} for _, p in ipairs(sm.players()) do
               if p.name == 'Ayla' then assert(p:give(S.{item}) == 'pack') end
             end"
        ),
    );
}

/// Ayla and Bryn, one group, both far enough on to be paid.
fn two() -> (World, SessionId, SessionId) {
    let (mut w, id) = raid(GATE);
    let bryn = player(&mut w, "Bryn", GATE);
    for p in [id, bryn] {
        crate::casting::plr(&mut w, p).level = 30;
        // strong enough for all a chest holds, now and once it's worked out again
        let plr = crate::casting::plr(&mut w, p);
        (plr.basstr, plr.str, plr.maxwgt) = (250, 250, 17_000);
    }
    // with an account, what's saved with her is kept
    w.session_mut(id).unwrap().account = Some(AccountRef {
        id: AccountId(7),
        username: "AYLA".into(),
        sysop: false,
        gameop: false,
        sex: b'F',
    });
    say(&mut w, id, "invite bryn");
    say(&mut w, bryn, "join ayla");
    (w, id, bryn)
}

#[test]
fn he_leaves_his_chest_only_when_hes_killed() {
    for dies in [true, false] {
        let (mut w, id, _) = two();
        let banner = named("raiders_banner");
        put(&mut w, id, banner);
        let boss = warchief(&w).unwrap();
        if dies {
            kill(&mut w, id, boss);
        } else {
            run(&mut w, "EVENTS.stop('raid')");
        }
        let seen = say(&mut w, id, "look");
        assert_eq!(seen.contains("iron-bound war chest"), dies, "{seen}");
        lua::stop();
    }
}

#[test]
fn a_chest_holds_what_the_design_says() {
    let (mut w, ..) = two();
    let bad: String = ask(
        &mut w,
        "(function()
           local S = sm.require('packs.old_trade_road.raid.spoils')
           local lists, kind, had = { 'SMALL_GEMS', 'LARGE_GEMS', 'GEAR', 'MAGICAL', 'PRIZES' }, {}, {}
           for _, l in ipairs(lists) do for _, t in ipairs(S[l]) do kind[t[1]] = l end end
           kind[S.BANNER], kind[S.HORN] = 'BANNER', 'HORN'
           for _ = 1, 1000 do
             local gold, things = S.fill()
             if gold < 50 or gold > 100 then return 'gold ' .. gold end
             local n, seen = {}, {}
             for _, t in ipairs(things) do
               local k = kind[t[1]] or 'unknown'
               n[k] = (n[k] or 0) + 1
               if k == 'GEAR' and seen[t[1]] then return 'the same gear twice' end
               seen[t[1]] = true
             end
             if n.BANNER ~= 1 or n.GEAR ~= 2 or n.LARGE_GEMS ~= 1 or n.unknown then return 'wrong lists' end
             if n.SMALL_GEMS < 4 or n.SMALL_GEMS > 6 then return 'small gems' end
             for _, k in ipairs{ 'MAGICAL', 'PRIZES', 'HORN' } do had[k] = (had[k] or 0) + (n[k] or 0) end
           end
           if had.MAGICAL < 420 or had.MAGICAL > 580 then return 'magical ' .. had.MAGICAL end
           if had.PRIZES < 60 or had.PRIZES > 145 then return 'prizes ' .. had.PRIZES end
           if had.HORN < 60 or had.HORN > 145 then return 'horns ' .. had.HORN end
           return 'none'
         end)()",
    );
    assert_eq!(bad, "none");
    lua::stop();
}

#[test]
fn use_chest_opens_one() {
    let (mut w, id, _) = two();
    let seen = say(&mut w, id, "use chest");
    assert!(!seen.contains("The lid comes off"), "she has none: {seen}");
    give(&mut w, "CHEST");
    let seen = say(&mut w, id, "use chest");
    assert!(seen.contains("The lid comes off"), "{seen}");
    assert!(seen.contains("You find the black horse banner."), "{seen}");
    let seen = say(&mut w, id, "inventory");
    assert!(
        seen.contains("black horse banner") && !seen.contains("war chest"),
        "{seen}"
    );
    lua::stop();
}

#[test]
fn either_captain_pays_the_group_for_a_banner() {
    for tent in ["command_tent", "army_camp_pavilion"] {
        let (mut w, id, bryn) = two();
        give(&mut w, "BANNER");
        put(&mut w, id, named(tent));
        rooms::tick(&mut w);
        let before = [id, bryn].map(|p| exp(&w, p));
        let seen = say(&mut w, id, "turn in banner");
        assert!(seen.contains("\"He's dead, then,\""), "{tent}: {seen}");
        for (p, was) in [id, bryn].into_iter().zip(before) {
            assert_eq!(exp(&w, p) - was, 25_000, "{tent}");
        }
        let seen = say(&mut w, id, "turn in banner");
        assert!(seen.contains("What banner?"), "{tent}: {seen}");
        assert_eq!(exp(&w, id) - before[0], 25_000, "once");
        lua::stop();
    }
}

#[test]
fn the_horn_is_heard_by_everyone_once_a_day() {
    let (mut w, id, bryn) = two();
    run(&mut w, "EVENTS.stop('raid')");
    put(&mut w, bryn, named("trade_road_5"));
    give(&mut w, "HORN");
    lines(&mut w, bryn);
    let heard = "a war-horn sounds. Another answers it";
    say(&mut w, id, "use horn");
    assert!(lines(&mut w, bryn).join(" ").contains(heard));
    let seen = say(&mut w, id, "use horn");
    assert!(seen.contains("sick goat"), "{seen}");
    assert!(!lines(&mut w, bryn).join(" ").contains(heard));
    w.wall += 24 * 60 * 60;
    say(&mut w, id, "use horn");
    assert!(lines(&mut w, bryn).join(" ").contains(heard));
    let going: bool = ask(&mut w, "EVENTS.running('raid') ~= nil");
    assert!(!going, "it only sounds like one");
    lua::stop();
}
