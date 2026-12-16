//! commons.powers: the spellbook as the stock SPELLS and POWERS list it, under a pack's
//! name, over the engine's p:book(). The tests hold it to the stock list byte for byte.

use std::sync::Arc;

use silvermere_engine::lua::{self, ScriptSetup};
use silvermere_engine::{SessionId, World};
use silvermere_script::IdLock;
use silvermere_types::enums::{Magery, SpellTarget, SpellType};
use silvermere_types::ids::SpellNo;

use crate::casting::{DRUID, druid, plr, spell, world};
use crate::commons::{USER_PACK, sources};

const COMMANDS: &str = "
    local powers = sm.require('packs.commons.commons').powers
    sm.command{ word = 'jutsu', min = 3, run = function(p) powers.show(p, 'jutsu') end }
    sm.command{ word = 'forms', min = 3, run = function(p) powers.show(p) end }
    sm.command{ word = 'arts', min = 3, run = function(p) powers.show(p, 'arts') end }
    sm.command{ word = 'bad', min = 3, run = function(p)
      BAD = {
        (pcall(powers.show, p, string.rep('x', 21))),
        (pcall(powers.show, p, '')),
        (pcall(powers.show, p, 'a\\27b')),
        (pcall(powers.show, 5)),
      }
    end }
";

/// The casting world with commons, the commands above, and three Kai powers: two of level
/// 2, one of level 20.
fn kai_world() -> World {
    let mut w = world();
    for (n, name, short, level) in [
        (301, "way of the tiger", "tige", 2),
        (302, "way of the bull", "bull", 2),
        (303, "way of the dragon", "drag", 20),
    ] {
        let s = spell(
            n,
            name,
            short,
            SpellType::from_code(3),
            SpellTarget::from_code(1),
            Magery::Kai,
            level,
            0,
            1,
            (0, 0),
            (0, 0, 0, 0),
            0,
            0,
            0,
            &[],
        );
        w.spells.insert(SpellNo(n), s);
    }
    let mut src = sources();
    src.push(("packs/user/pack.toml".to_string(), USER_PACK.to_string()));
    src.push(("packs/user/user.lua".to_string(), COMMANDS.to_string()));
    w.script_setup = Some(Arc::new(ScriptSetup {
        sources: src,
        memory: 16 * 1024 * 1024,
        budgets: Default::default(),
        lock: IdLock::default(),
    }));
    lua::define_into_world(&mut w).expect("commons is defined");
    lua::start(&mut w).expect("the scripts start");
    w
}

/// A Kai druid (the class's magery made Kai) of level 5 who knows the two level-2 powers,
/// in an order the list sorts.
fn kai_druid(w: &mut World) -> SessionId {
    w.classes.get_mut(&DRUID).unwrap().magery = Magery::Kai;
    let id = druid(w, "Kenji", 5);
    let book = &mut plr(w, id).spellbook;
    book.iter_mut().for_each(|s| *s = SpellNo(0));
    (book[0], book[1]) = (SpellNo(301), SpellNo(302));
    id
}

/// The bytes `line` sends the player, prompt and all. A stock command's start with the
/// game's colour reset (its dispatch, not the list): left off, as a script command has none.
fn raw(w: &mut World, id: SessionId, line: &str) -> String {
    let out = |w: &mut World| {
        let prompt = silvermere_engine::tell::prompt_bytes(w, id);
        let palette = silvermere_engine::tell::palette_of(w, id);
        let s = w.session_mut(id).unwrap();
        let b = s.output.render(palette, &prompt);
        s.output.clear();
        let t = String::from_utf8(b).unwrap();
        t.strip_prefix("\x1b[0;37;40m")
            .map(str::to_owned)
            .unwrap_or(t)
    };
    out(w);
    silvermere_engine::commands::input::execute_input(w, id, line, false);
    out(w)
}

#[test]
fn the_list_under_a_packs_name_is_the_stock_list() {
    let mut w = kai_world();
    let id = kai_druid(&mut w);
    let jutsu = raw(&mut w, id, "jutsu");
    // the stock list sorts the book as it shows it: the same book for both
    let stock = raw(&mut w, id, "powers");
    assert!(
        stock.contains("way of the bull") && stock.contains("Kai "),
        "{stock:?}"
    );
    assert_eq!(jutsu.replace("jutsu", "powers"), stock);
    assert!(jutsu.contains("You have the following jutsu:"));
    // no name: the stock list itself
    assert_eq!(raw(&mut w, id, "forms"), stock);
    lua::stop();
}

#[test]
fn a_spellcasters_list_has_the_mana_column() {
    let mut w = kai_world();
    let id = druid(&mut w, "Thornwyn", 5);
    let stock = raw(&mut w, id, "spells");
    assert!(stock.contains("Mana"), "{stock:?}");
    assert_eq!(raw(&mut w, id, "arts").replace("arts", "spells"), stock);
    assert_eq!(raw(&mut w, id, "forms"), stock);
    lua::stop();
}

#[test]
fn an_empty_book_says_so() {
    let mut w = kai_world();
    let id = kai_druid(&mut w);
    plr(&mut w, id)
        .spellbook
        .iter_mut()
        .for_each(|s| *s = SpellNo(0));
    let stock = raw(&mut w, id, "powers");
    assert!(stock.contains("You have no powers."), "{stock:?}");
    assert_eq!(raw(&mut w, id, "arts").replace("arts", "powers"), stock);
    lua::stop();
}

#[test]
fn a_bad_name_is_an_error() {
    let mut w = kai_world();
    let id = kai_druid(&mut w);
    raw(&mut w, id, "bad");
    let bad: Vec<bool> = lua::host().unwrap().global("BAD").unwrap();
    assert_eq!(bad, [false; 4]);
    lua::stop();
}
