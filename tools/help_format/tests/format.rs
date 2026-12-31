//! The help_format library (help_format/help_format.lua): a class topic in the stock box.

use silvermere_rules::rng::SeededRng;
use silvermere_script::{Tier, Vm, load_sources, mlua};

use crate::support::{help_format, screen_rows, vm};

fn loaded() -> Vm {
    let vm = vm();
    load_sources(
        &vm,
        &[
            help_format(),
            (
                "zz_test.lua".into(),
                "H = sm.require('packs.help_format.help_format')".into(),
            ),
        ],
        &mut SeededRng::new(0),
    )
    .expect("help_format loads");
    vm
}

fn run<T: mlua::FromLuaMulti>(vm: &Vm, source: &str) -> Result<T, String> {
    let f = vm.lua().load(source).into_function().unwrap();
    vm.call::<T>(&f, (), Tier::Event.budget(), &mut SeededRng::new(0))
        .map(|r| r.value)
        .map_err(|e| e.to_string())
}

fn text(vm: &Vm, source: &str) -> String {
    run::<String>(vm, source).unwrap()
}

const KNIGHT: &str = "return H.class_help{
  name = 'Knights', exp = 150,
  text = { 'Knights ride to war on horseback and fight with lance and sword. They wear the heaviest armour there is.' },
  stats = { { 'HP/Level', '6-10' }, { 'Magic', 'None' }, { 'Combat', 'Good' },
            { 'Weapons', 'Any' }, { 'Armour', 'Plate' } },
  abilities = 'Charge.',
}";

#[test]
fn a_class_topic_is_the_stock_box() {
    let vm = loaded();
    let t = text(&vm, KNIGHT);
    let rule = "═".repeat(75);
    assert_eq!(
        screen_rows(&t),
        [
            format!("╔{rule}╗"),
            format!("║ KNIGHTS{}EXP: 150% ║", " ".repeat(57)),
            format!("╠{rule}╣"),
            "║ Knights ride to war on horseback and fight with lance and sword. They     ║"
                .to_string(),
            "║ wear the heaviest armour there is.                                        ║"
                .to_string(),
            format!("╠{rule}╣"),
            "║ HP/Level: 6-10  Magic: None  Combat: Good  Weapons: Any  Armour: Plate    ║"
                .to_string(),
            format!("╠{rule}╣"),
            "║ Abilities: Charge.                                                        ║"
                .to_string(),
            format!("╚{rule}╝"),
        ]
    );
}

// the codes are the stock topics': a cleared screen, blue lines, a yellow name, plain
// text and labels, white values; and \r\n line ends
#[test]
fn the_colours_and_line_ends_are_the_stock_ones() {
    let vm = loaded();
    let t = text(&vm, KNIGHT);
    assert!(
        t.starts_with("\u{1b}[0m\r\n\u{1b}[40m\u{1b}[2J\u{1b}[0;34m╔"),
        "{t:?}"
    );
    assert!(t.contains("║ \u{1b}[0;1;33mKNIGHTS\u{1b}[0;1m"), "{t:?}");
    assert!(t.contains("EXP: \u{1b}[0m150%"), "{t:?}");
    assert!(
        t.contains("\u{1b}[0mHP/Level:\u{1b}[0;1m 6-10\u{1b}[0m  Magic:"),
        "{t:?}"
    );
    assert!(t.contains("\u{1b}[0;34m║\r\n"), "{t:?}");
    assert!(t.ends_with("╝\r\n"), "{t:?}");
    assert!(!t.contains("\n\n") && !t.replace("\r\n", "").contains('\n'));
}

// every row is 77 columns, however much text there is, and no line passes column 75
#[test]
fn long_text_and_long_stats_wrap_inside_the_box() {
    let vm = loaded();
    let t = text(
        &vm,
        "return H.class_help{
          name = 'Wardens', exp = 140,
          text = { string.rep('word ', 40), 'A second paragraph.' },
          stats = { { 'HP/Level', '7-11' }, { 'Magic', 'None' }, { 'Combat', 'Average' },
                    { 'Weapons', 'Two-handed and ranged' },
                    { 'Armour', 'Leather; chain from level 10; scale from level 20' } },
          abilities = 'Taming. (HELP TAMING, HELP COMPANION)',
        }",
    );
    let rows = screen_rows(&t);
    for r in &rows {
        assert_eq!(r.chars().count(), 77, "{r:?}");
        assert!(
            r.starts_with('║') && r.ends_with(" ║") || !r.starts_with('║'),
            "{r:?}"
        );
    }
    let body: Vec<&String> = rows.iter().filter(|r| r.contains("word")).collect();
    assert_eq!(body.len(), 3, "{rows:#?}");
    // a blank row between the paragraphs
    let second = rows.iter().position(|r| r.contains("A second")).unwrap();
    assert_eq!(rows[second - 1], format!("║{}║", " ".repeat(75)));
    // the stats go on over a second row, breaking between words
    let row = |text: &str| format!("║ {text:<74}║");
    assert!(
        rows.contains(&row(
            "HP/Level: 7-11  Magic: None  Combat: Average  Weapons: Two-handed and"
        )),
        "{rows:#?}"
    );
    assert!(
        rows.contains(&row(
            "ranged  Armour: Leather; chain from level 10; scale from level 20"
        )),
        "{rows:#?}"
    );
}

#[test]
fn wrap_breaks_at_spaces_and_cuts_a_word_too_long_for_a_line() {
    let vm = loaded();
    let lines: Vec<String> = run(&vm, "return H.wrap('aaa bbb ccc', 7)").unwrap();
    assert_eq!(lines, ["aaa bbb", "ccc"]);
    let lines: Vec<String> = run(&vm, "return H.wrap('abcdefghij xy', 4)").unwrap();
    assert_eq!(lines, ["abcd", "efgh", "ij", "xy"]);
    let lines: Vec<String> = run(&vm, "return H.wrap('', 10)").unwrap();
    assert_eq!(lines, [""]);
    // the default width is the box's text width
    let lines: Vec<String> = run(&vm, "return H.wrap(string.rep('x', 74))").unwrap();
    assert_eq!(lines.iter().map(String::len).collect::<Vec<_>>(), [73, 1]);
}

#[test]
fn no_abilities_reads_none() {
    let vm = loaded();
    let t = text(&vm, "return H.class_help{ name = 'Pages', exp = 100 }");
    assert!(
        screen_rows(&t).contains(&format!("║ Abilities: None.{}║", " ".repeat(58))),
        "{t}"
    );
}

#[test]
fn what_cant_fit_is_refused() {
    let vm = loaded();
    let e = run::<String>(
        &vm,
        "return H.class_help{ name = string.rep('n', 70), exp = 100 }",
    )
    .unwrap_err();
    assert!(e.to_string().contains("too long for the title row"), "{e}");
    // the name keeps at least a space before EXP: 63 letters fit beside "EXP: 100%", 64 don't
    let t = text(
        &vm,
        "return H.class_help{ name = string.rep('n', 63), exp = 100 }",
    );
    assert!(screen_rows(&t)[1].ends_with("N EXP: 100% ║"), "{t}");
    let e = run::<String>(
        &vm,
        "return H.class_help{ name = string.rep('n', 64), exp = 100 }",
    )
    .unwrap_err();
    assert!(e.to_string().contains("too long for the title row"), "{e}");
    let e = run::<String>(&vm, "return H.class_help{ name = 'Pages' }").unwrap_err();
    assert!(e.to_string().contains("needs exp"), "{e}");
    let e = run::<String>(
        &vm,
        "return H.box{ { { { H.PLAIN, string.rep('x', 75) } } } }",
    )
    .unwrap_err();
    assert!(e.to_string().contains("past 74"), "{e}");
}

// a pack breaking the layout builds its own box from the parts
#[test]
fn box_takes_any_sections() {
    let vm = loaded();
    let t = text(
        &vm,
        "return H.box{ { { { H.TITLE, 'TACTICS' } } }, H.paragraphs{ 'One.', 'Two.' } }",
    );
    let rows = screen_rows(&t);
    assert_eq!(rows.len(), 7, "{rows:#?}");
    assert!(rows[1].starts_with("║ TACTICS "));
    assert!(rows[3].starts_with("║ One. ") && rows[5].starts_with("║ Two. "));
}

/// A race as its JSON has it, in Lua.
const RACE: &str = "{ name = 'Hiveborn', exp = 20, strength = '30-90', agility = '50-120',
  health = '30-90', intellect = '40-100', willpower = '50-110', charm = '30-90', hpbonus = -1,
  abilities = { { name = 'Encumbrance', value = 5 }, { name = 'UserLight', value = 50 } } }";

#[test]
fn a_race_page_is_the_stock_box() {
    let vm = loaded();
    let t = text(
        &vm,
        &format!(
            "return H.page{{ kind = 'race', record = {RACE}, text = {{ 'They live in hollow oaks and hum as \
             they work, and the humming tells every other Hiveborn near them what is wanted.', 'Dodge them.' }} }}"
        ),
    );
    let wide = |text: &str| format!("║ {text:<75}║");
    let beside = |left: &str, text: &str| format!("{left} {text:<38}║");
    assert_eq!(
        screen_rows(&t),
        [
            format!("╔{}╗", "═".repeat(76)),
            wide(&format!("HIVEBORN{}EXP: +20%", " ".repeat(57))),
            format!("╠{}╣", "═".repeat(76)),
            wide("They live in hollow oaks and hum as they work, and the humming tells every"),
            beside(
                &format!("╠{}╗", "═".repeat(36)),
                "other Hiveborn near them what is"
            ),
            beside("║ Statistics         Abilities       ║", "wanted."),
            beside(&format!("╠{}╦{}╣", "═".repeat(18), "═".repeat(17)), ""),
            beside("║ Strength  30-90  ║ Encumbrance+5%  ║", "Dodge them."),
            beside("║ Agility   50-120 ║ Night Vision    ║", ""),
            beside("║ Health    30-90  ║ HP/Level-1      ║", ""),
            beside("║ Intellect 40-100 ║                 ║", ""),
            beside("║ Willpower 50-110 ║                 ║", ""),
            beside("║ Charm     30-90  ║                 ║", ""),
            format!("╚{}╩{}╩{}╝", "═".repeat(18), "═".repeat(17), "═".repeat(39)),
        ]
    );
    // the least in red and the most in green
    assert!(
        t.contains("Strength  \u{1b}[0;31m30\u{1b}[0m-\u{1b}[0;32m90"),
        "{t:?}"
    );
}

#[test]
fn a_race_page_grows_and_says_what_it_cant_fit() {
    let vm = loaded();
    let page = |rest: &str| format!("return H.page{{ kind = 'race', record = {RACE}, {rest} }}");
    // a long text goes over the tables, ten abilities make them longer, and none says so
    for (rest, part) in [
        ("text = { string.rep('word ', 200) }", "word word"),
        (
            "text = {}, abilities = { 'a', 'b', 'c', 'd', 'e', 'f', 'g', 'h', 'i', 'Tenth' }",
            "║                  ║ Tenth           ║",
        ),
        ("text = { 'x' }, abilities = {}", "║ None.           ║"),
        ("text = { string.rep('w', 200) }", "wwww"),
    ] {
        let rows = screen_rows(&text(&vm, &page(rest)));
        assert!(rows.iter().any(|r| r.contains(part)), "{rows:#?}");
        for r in &rows {
            assert_eq!(r.chars().count(), 78, "{r}");
        }
    }
    let words = screen_rows(&text(&vm, &page("text = { string.rep('word ', 200) }")));
    assert_eq!(words.join(" ").matches("word").count(), 200);
    for (rest, why) in [
        (
            "text = {}, abilities = { 'Far too long for it' }",
            "too long for its column",
        ),
        ("text = {}, title = string.rep('n', 80)", "too long"),
        (
            "text = {}, stats = { { label = 'a', value = 'b' } }",
            "for a class",
        ),
    ] {
        let e = run::<String>(&vm, &page(rest)).unwrap_err();
        assert!(e.contains(why), "{e}");
    }
}

#[test]
fn a_class_page_takes_its_numbers_from_the_record() {
    let vm = loaded();
    let t = text(
        &vm,
        "return H.page{ kind = 'class', title = 'Keepers', text = { 'Bees.' },
           stats = { { label = 'weapons', value = 'Smoke' }, { label = 'Bees', value = 'Many' } },
           record = { name = 'Keeper', exp = 120, hp = '4-8', magic = 'Kai-1', fighting = 2,
             weapons = 'AnyBlunt', armour = 'Chainmail',
             abilities = { { name = 'Bash' }, { name = 'Dodge', value = 5 }, { name = 'ClassStealth' } } } }",
    );
    let rows = screen_rows(&t);
    let row = |text: &str| format!("║ {text:<74}║");
    assert_eq!(rows[1], row(&format!("KEEPERS{}EXP: 120%", " ".repeat(57))));
    for part in [
        "HP/Level: 4-8  Magic: Kai  Combat: Fair  Weapons: Smoke  Armour: Chain",
        "Bees: Many",
        "Abilities: Dodge+5, Stealth.",
    ] {
        assert!(rows.contains(&row(part)), "{part}: {rows:#?}");
    }
}
