//! commons.monsters: a monster built in one call has its attack, arrival and death messages,
//! its name list and its ASK greeting defined and named in its record.

use std::sync::Arc;

use silvermere_engine::World;
use silvermere_engine::lua::{self, ScriptSetup};
use silvermere_script::IdLock;
use silvermere_types::ids::{MessageNo, MonsterNo, TextBlockNo};
use silvermere_types::records::KnownMonster;

use crate::commons::{USER_PACK, sources};

const GOBLIN: &str = r#"
    local monsters = sm.require('packs.commons.commons').monsters
    NUMBER = monsters.build_monster {
      pack = 'user',
      id = 'goblin', name = 'road goblin', level = 3, exp = 25, maxhp = 45, energy = 1000,
      attacks = {
        { name = 'stab', verb = 'stabs', miss_verb = 'lunges at',
          pct = 70, accuracy = 35, min = 2, max = 9, energy = 350 },
        { name = 'throw', verb = 'throws offal at',
          hitmsg = sm.id.message('splat'),
          pct = 20, accuracy = 25, min = 1, max = 5, energy = 200 },
        { pct = 10, min = 1, max = 2, energy = 100 },
      },
      arrive = '%s scurries in from %s.',
      death = 'The road goblin falls in a heap.',
      names = { before = { 'small', 'greasy' }, keep = true },
      greeting = 'The road goblin grins at you.',
      answers = { { 'gold', 'Mine!' }, { 'road', 'It goes west.' } },
    }
    sm.define.message { id = 'splat', texts = { '%s splats you for %d!', '%s splats %s for %d!', '' } }
    -- the pack's own name for it, with no pack given
    OWN = sm.id.monster('goblin')
    STAB = sm.id.message('goblin_stab')
"#;

/// The casting world with commons and `script` in the user pack, defined and started.
fn world(script: &str) -> World {
    let mut w = crate::casting::world();
    let mut src = sources();
    src.push(("packs/user/pack.toml".to_string(), USER_PACK.to_string()));
    src.push(("packs/user/user.lua".to_string(), script.to_string()));
    w.script_setup = Some(Arc::new(ScriptSetup {
        sources: src,
        memory: 16 * 1024 * 1024,
        budgets: Default::default(),
        lock: IdLock::default(),
    }));
    lua::define_into_world(&mut w).expect("the monster is defined");
    lua::start(&mut w).expect("the scripts start");
    w
}

fn goblin(w: &World) -> &KnownMonster {
    w.monsters
        .values()
        .find(|m| m.name == "road goblin")
        .expect("the goblin is in the world")
}

fn texts(w: &World, n: MessageNo) -> [String; 3] {
    assert_ne!(n.0, 0, "a message is named");
    w.messages[&n].msgs.clone()
}

/// A text block's parts, joined.
fn block(w: &World, n: TextBlockNo) -> (String, TextBlockNo) {
    let parts: Vec<_> = w.text_blocks.values().filter(|b| b.number == n).collect();
    assert!(!parts.is_empty(), "text block {n:?} is defined");
    let text = parts
        .iter()
        .map(|b| b.text.as_str())
        .collect::<Vec<_>>()
        .join("\n");
    (text, parts[0].link)
}

#[test]
fn each_attack_with_a_verb_gets_its_three_messages() {
    let w = world(GOBLIN);
    let g = goblin(&w);
    let stab = &g.attacks[0];
    assert_eq!(
        texts(&w, stab.hitmsg),
        [
            "%s stabs you for %d damage!".to_string(),
            "%s stabs %s for %d damage!".to_string(),
            String::new()
        ]
    );
    assert_eq!(
        texts(&w, stab.defmsg),
        [
            "%s lunges at you, but your armor turns the blow!".to_string(),
            "%s lunges at %s%s, but their armor turns the blow!".to_string(),
            "%s lunges at you, but you dodge!".to_string()
        ]
    );
    assert_eq!(
        texts(&w, stab.missmsg),
        [
            "%s lunges at %s%s, who dodges!".to_string(),
            "%s lunges at you and misses!".to_string(),
            "%s lunges at %s%s, but they dodge!".to_string()
        ]
    );
    // its own hitmsg kept; no miss_verb: the verb for the other two
    let throw = &g.attacks[1];
    assert_eq!(texts(&w, throw.hitmsg)[0], "%s splats you for %d!");
    assert_eq!(
        texts(&w, throw.missmsg)[1],
        "%s throws offal at you and misses!"
    );
    // the game's own fields are passed on
    assert_eq!(
        (stab.pct, stab.accuracy, stab.min, stab.max),
        (70, 35, 2, 9)
    );
    lua::stop();
}

#[test]
fn an_attack_with_no_verb_keeps_the_games_lines() {
    let w = world(GOBLIN);
    let bite = &goblin(&w).attacks[2];
    assert_eq!(
        (bite.hitmsg.0, bite.defmsg.0, bite.missmsg.0),
        (0, 0, 0),
        "no messages of its own"
    );
    lua::stop();
}

#[test]
fn arrival_death_names_and_greeting_are_defined_and_named() {
    let w = world(GOBLIN);
    let g = goblin(&w);
    assert_eq!(texts(&w, g.arrivemsg)[0], "%s scurries in from %s.");
    assert_eq!(texts(&w, g.deathmsg)[2], "The road goblin falls in a heap.");
    let (names, _) = block(&w, TextBlockNo(g.namelist));
    assert_eq!(names, "B:small\nB:greasy\nN:");
    let (talk, greeting) = block(&w, g.talktext);
    assert_eq!(block(&w, greeting).0, "The road goblin grins at you.");
    // KEYWORD:textnumber lines, in the order given
    let lines: Vec<&str> = talk.lines().collect();
    assert_eq!(lines.len(), 2, "{talk}");
    for (line, (keyword, answer)) in lines
        .iter()
        .zip([("GOLD", "Mine!"), ("ROAD", "It goes west.")])
    {
        let (k, n) = line.split_once(':').unwrap();
        assert_eq!(k, keyword);
        assert_eq!(block(&w, TextBlockNo(n.parse().unwrap())).0, answer);
    }
    lua::stop();
}

#[test]
fn a_monster_with_no_pack_is_refused() {
    let mut w = crate::casting::world();
    let mut src = sources();
    src.push(("packs/user/pack.toml".to_string(), USER_PACK.to_string()));
    src.push((
        "packs/user/user.lua".to_string(),
        GOBLIN.replace("pack = 'user',", ""),
    ));
    w.script_setup = Some(Arc::new(ScriptSetup {
        sources: src,
        memory: 16 * 1024 * 1024,
        budgets: Default::default(),
        lock: IdLock::default(),
    }));
    let err = lua::define_into_world(&mut w).expect_err("no pack");
    assert!(err.contains("pack is the calling pack's name"), "{err}");
    assert!(err.contains("user.lua"), "the user pack's error: {err}");
    lua::stop();
}

#[test]
fn it_answers_the_monsters_number() {
    let w = world(GOBLIN);
    let host = lua::host().unwrap();
    let number: i64 = host.global("NUMBER").unwrap();
    let g = goblin(&w);
    assert_eq!(MonsterNo(number as i32), g.number);
    let own: i64 = host.global("OWN").unwrap();
    assert_eq!(
        own, number,
        "the monster is the calling pack's, not commons'"
    );
    let stab: i64 = host.global("STAB").unwrap();
    assert_eq!(
        MessageNo(stab as i32),
        g.attacks[0].hitmsg,
        "so are its messages"
    );
    lua::stop();
}
