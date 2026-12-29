//! The guard tutorial's Lua (book/src/tutorials/guards.md), run as it's printed there: the
//! same guard and the same lines as the game's own `Guarded`, and the longer rule's numbers.

use std::sync::Arc;

use silvermere_engine::SessionId;
use silvermere_engine::World;
use silvermere_engine::combat::AutoTarget;
use silvermere_engine::lua::{self, ScriptSetup};
use silvermere_script::IdLock;
use silvermere_types::enums::Ability;
use silvermere_types::ids::{ActiveMonsterId, MonsterNo};

use crate::casting::{KOBOLD, RAT, druid, lines, plr, run, spawn, world};

const CHAPTER: &str = include_str!("../src/tutorials/guards.md");
const HUNTSMAN: MonsterNo = MonsterNo(8);

/// The chapter's Lua block with `marker` in it. Its goblins are the fixture's monsters here:
/// the rat is the warlock, the kobold the tribesman.
fn block(marker: &str) -> String {
    let text = CHAPTER.replace("\r\n", "\n");
    let mut found = text
        .split("```lua\n")
        .skip(1)
        .map(|b| b.split("```").next().unwrap())
        .filter(|b| b.contains(marker));
    let code = found.next().expect("the block is there").to_owned();
    assert!(found.next().is_none(), "one block has {marker}");
    let line = "local G = sm.require('packs.old_trade_road_monsters.monsters.maze_goblins')";
    assert!(code.contains(line));
    let ours = format!(
        "local G = {{ WARLOCK = {}, TRIBESMAN = {}, HUNTSMAN = {} }}",
        RAT.0, KOBOLD.0, HUNTSMAN.0
    );
    code.replace(line, &ours)
}

fn scripted(source: String) -> World {
    let mut w = world();
    let mut huntsman = w.monsters[&KOBOLD].clone();
    huntsman.number = HUNTSMAN;
    w.monsters.insert(HUNTSMAN, huntsman);
    w.script_setup = Some(Arc::new(ScriptSetup {
        sources: vec![("guards.lua".into(), source)],
        memory: 16 * 1024 * 1024,
        budgets: Default::default(),
        lock: IdLock::default(),
    }));
    lua::start(&mut w).expect("the chapter's code loads");
    w
}

fn ayla(w: &mut World) -> SessionId {
    let id = druid(w, "Ayla", 5);
    plr(w, id).mana = 20;
    id
}

/// What she reads, and which monster she ends up fighting.
fn attack(w: &mut World, id: SessionId, line: &str) -> (Vec<String>, Option<i32>) {
    lines(w, id);
    let said = run(w, id, line);
    let at = match w.autocombat.entry(id).target {
        Some(AutoTarget::Monster(m)) => Some(m.0),
        _ => None,
    };
    (said, at)
}

#[test]
fn the_lua_does_what_guarded_does() {
    for line in ["attack rat", "vine rat"] {
        for guards in 0..=2 {
            let mut told = Vec::new();
            for own in [true, false] {
                let mut w = if own {
                    let mut w = world();
                    w.monsters.get_mut(&RAT).unwrap().abilities[0] =
                        (Ability::Guarded, KOBOLD.0 as i16);
                    w
                } else {
                    scripted(block("then guard = m end"))
                };
                let id = ayla(&mut w);
                spawn(&mut w, RAT, 1);
                for n in 0..guards {
                    spawn(&mut w, KOBOLD, 2 + n);
                }
                told.push(attack(&mut w, id, line));
                lua::stop();
            }
            assert_eq!(told[0], told[1], "{line} with {guards}");
            let at = if guards == 0 { 1 } else { 1 + guards };
            assert_eq!(told[1].1, Some(at), "{line}: the last one, or the rat");
            if guards > 0 && line == "attack rat" {
                // the screen at the top of the chapter
                let shown = told[1].0.join("\n");
                let shown = shown
                    .replace("kobold thief", "goblin tribesman")
                    .replace("giant rat", "goblin warlock");
                assert!(CHAPTER.replace("\r\n", "\n").contains(&shown), "{shown}");
            }
        }
    }
}

#[test]
fn the_longer_rule_has_a_chance_a_limit_and_the_healthiest_first() {
    let (mut met, mut order) = (0, Vec::new());
    for _ in 0..400 {
        let mut w = scripted(block("local CHANCE = 75"));
        // each world's dice are its own
        w.rng = silvermere_rules::rng::SeededRng::new(met * 7919 + order.len() as u64 + 1);
        let id = ayla(&mut w);
        spawn(&mut w, RAT, 1);
        spawn(&mut w, KOBOLD, 2);
        spawn(&mut w, HUNTSMAN, 3);
        w.active_monsters.peek_mut(ActiveMonsterId(3)).unwrap().hp += 5;
        let (said, at) = attack(&mut w, id, "attack rat");
        order.push(at.unwrap());
        if at != Some(1) {
            met += 1;
            assert!(said.iter().any(|l| l.contains("snaps its fingers")));
            assert!(said.iter().any(|l| l.contains("to protect")), "{said:?}");
        }
        lua::stop();
    }
    assert!((260..=340).contains(&met), "three in four: {met} of 400");
    assert!(!order.contains(&2), "the huntsman has more hit points");

    // twice each, and then the rat is on its own
    let mut w = scripted(block("local CHANCE = 75").replace("CHANCE = 75", "CHANCE = 100"));
    let id = ayla(&mut w);
    spawn(&mut w, RAT, 1);
    spawn(&mut w, KOBOLD, 2);
    spawn(&mut w, HUNTSMAN, 3);
    w.active_monsters.peek_mut(ActiveMonsterId(3)).unwrap().hp += 5;
    let mut seen = Vec::new();
    for _ in 0..5 {
        seen.push(attack(&mut w, id, "attack rat").1.unwrap());
        run(&mut w, id, "break");
    }
    assert_eq!(seen, [3, 3, 2, 2, 1]);
    lua::stop();
}

#[test]
fn a_crowd_keeps_her_off() {
    for (others, refused) in [(2, false), (3, true)] {
        let mut w = scripted(block("near it for goblins"));
        let id = ayla(&mut w);
        spawn(&mut w, RAT, 1);
        for n in 0..others {
            spawn(&mut w, KOBOLD, 2 + n);
        }
        let (said, at) = attack(&mut w, id, "attack rat");
        assert_eq!(at.is_none(), refused, "{said:?}");
        if refused {
            assert_eq!(said, ["You can't get near it for goblins."]);
        }
        lua::stop();
    }
}
