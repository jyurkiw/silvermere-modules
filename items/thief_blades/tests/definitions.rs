//! The Thief's blades (items/thief_blades/thief_blades.lua) as definitions: twelve weapons only
//! a Thief can use, the shop that sells the plain ones, and the two boxes that hold the rest.

use silvermere_rules::rng::SeededRng;
use silvermere_script::define::{Definitions, Target, install};
use silvermere_script::{IdLock, Kind, StockNames, load_sources};
use silvermere_types::enums::Ability;

use crate::support::vm;

const SCRIPT: &str = include_str!("../thief_blades.lua");

fn defined() -> (Definitions, IdLock) {
    let mut s = StockNames::default();
    for n in [68, 69, 70] {
        s.add(Kind::Item, n, "");
    }
    s.add(Kind::Class, 8, "Thief");
    s.add(Kind::Shop, 3, "");
    for n in [868, 2921] {
        s.add(Kind::Text, n, "");
    }
    let vm = vm();
    let col = install(vm.lua(), IdLock::default(), s).unwrap();
    load_sources(
        &vm,
        &[("items/thief_blades.lua".into(), SCRIPT.into())],
        &mut SeededRng::new(0),
    )
    .expect("the blades file loads for definitions");
    col.finish().unwrap()
}

#[test]
fn a_backstab_counts_four_times_the_blades_damage() {
    let (defs, lock) = defined();
    for make in ["black", "fine", "fine_silvery", "glowing"] {
        for kind in ["knife", "dagger", "stiletto"] {
            let id = format!("{make}_{kind}");
            let n = lock.get(Kind::Item, &id).unwrap();
            let i = defs
                .items
                .iter()
                .find(|i| i.target == Target::New(n))
                .unwrap();
            let has = |a: Ability| {
                i.abilities
                    .iter()
                    .find(|x| x.0 == a)
                    .map(|x| i64::from(x.1))
            };
            let (min, max) = (i64::from(i.mindmg.unwrap()), i64::from(i.maxdmg.unwrap()));
            // the engine adds these to twice the damage: eight times is twice four times
            assert_eq!(
                2 * min + has(Ability::BackstabMin).unwrap(),
                2 * 4 * min,
                "{id}"
            );
            assert_eq!(
                2 * max + has(Ability::BackstabMax).unwrap(),
                2 * 4 * max,
                "{id}"
            );
            let magical = matches!(make, "fine_silvery" | "glowing");
            assert_eq!(has(Ability::Magical), magical.then_some(1), "{id}");
            assert_eq!(has(Ability::MinLevel), magical.then_some(10), "{id}");
            assert_eq!(i.classes.as_deref(), Some(&[8][..]), "{id}: a Thief's only");
        }
    }
}

/// The chances of a text block's lines: each runs up to the number it starts with.
fn bands(text: &str) -> Vec<(u32, String)> {
    let mut from = 0;
    text.lines()
        .map(|l| {
            let (to, what) = l.split_once(':').unwrap();
            let to: u32 = to.parse().unwrap();
            assert!(to > from, "{l}");
            let part = to - from;
            from = to;
            (part, what.to_owned())
        })
        .collect()
}

#[test]
fn the_two_boxes_hold_them_and_still_give_the_stock_gear() {
    let (defs, lock) = defined();
    let text = |t: Target| {
        let d = defs.texts.iter().find(|x| x.target == t).unwrap();
        d.text.clone()
    };
    let block = |id: &str| lock.get(Kind::Text, id).unwrap();

    let blades = bands(&text(Target::New(block("blades"))));
    assert_eq!(blades.iter().map(|b| b.0).sum::<u32>(), 100);
    for make in ["fine", "fine_silvery", "glowing"] {
        for kind in ["knife", "dagger", "stiletto"] {
            let n = lock.get(Kind::Item, &format!("{make}_{kind}")).unwrap();
            let gives = format!("message 1434:giveitem {n}");
            assert_eq!(blades.iter().filter(|b| b.1 == gives).count(), 1, "{gives}");
        }
    }
    for (id, chance, stock) in [("box_gear", 12, 874), ("chest_gear", 10, 2922)] {
        let b = bands(&text(Target::New(block(id))));
        let want = [
            (chance, format!("random {}", block("blades"))),
            (100 - chance, format!("random {stock}")),
        ];
        assert_eq!(b, want, "{id}");
    }
    let wooden = text(Target::Change(868));
    let gear = format!("random {}", block("box_gear"));
    assert_eq!(
        wooden.trim(),
        format!("message 1421:message 1422:random 871:random 871:{gear}")
    );
    // the alder chest: as many pieces of gear in each quarter as stock gives
    let gear = format!("random {}", block("chest_gear"));
    let alder = text(Target::Change(2921));
    let counts: Vec<usize> = alder.lines().map(|l| l.matches(&gear).count()).collect();
    assert_eq!(counts, [3, 4, 5, 5]);
}
