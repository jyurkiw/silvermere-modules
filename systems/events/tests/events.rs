//! events (design/events.md): an event's stages, its clock and limit, what happens at a
//! restart, and the commands. Bands of monsters have tests of their own.

use crate::combat_flow::{kang, lines, world};

use std::sync::Arc;

use silvermere_engine::commands::input::execute_input;
use silvermere_engine::lua::{self, ScriptSetup};
use silvermere_engine::{AccountRef, SessionId, World};
use silvermere_script::mlua::IntoLuaMulti;
use silvermere_script::{IdLock, Tier};
use silvermere_types::enums::MessageLevel;
use silvermere_types::ids::AccountId;

pub const DEBUGGER: [(&str, &str); 3] = [
    (
        "packs/debugger/pack.toml",
        include_str!("../../../tools/debugger/pack.toml"),
    ),
    (
        "packs/debugger/debugger.lua",
        include_str!("../../../tools/debugger/debugger.lua"),
    ),
    (
        "packs/debugger/commands.lua",
        include_str!("../../../tools/debugger/commands.lua"),
    ),
];
pub const EVENTS: [(&str, &str); 4] = [
    ("packs/events/pack.toml", include_str!("../pack.toml")),
    ("packs/events/events.lua", include_str!("../events.lua")),
    ("packs/events/bands.lua", include_str!("../bands.lua")),
    ("packs/events/commands.lua", include_str!("../commands.lua")),
];

/// An event with no monsters: `bells`, which rings, then echoes for two ticks. LOG has what
/// its functions did.
const BELLS: &str = "
    LOG = {}
    local function log(s) LOG[#LOG + 1] = s end
    events = sm.require('packs.events.events')
    events.define{
      id = 'bells', name = 'The bells', limit = 5, when = WHEN or { every = { 10, 10 } },
      monsters = MONSTERS, first = 'ring',
      stages = {
        ring = {
          enter = function(ev) log('ring') ev.data.rung = 0 end,
          tick = function(ev)
            ev.data.rung = ev.data.rung + 1
            log('rung ' .. ev.data.rung)
            if DO then DO(ev) end
          end,
          leave = function(ev) log('rang') end,
        },
        echo = { enter = function(ev) log('echo') end, ticks = 2, next = 'hum' },
        hum = { no_limit = true, tick = function(ev) log('hum') end },
      },
      finish = function(ev, how) log('finish ' .. how .. ' in ' .. ev.stage) end,
      resume = function(ev) log('resume ' .. ev.stage .. ' ' .. ev.data.rung) end,
    }
    for _, name in ipairs{ 'started', 'stage', 'finished' } do
      sm.on('events:' .. name, function(...) log(name .. ' ' .. table.concat({ ... }, ' ')) end)
    end
    sm.on('do', function() CODE() end)
";

/// Starts the scripts: the library with the debugger, and `own`.
pub fn start_with(w: &mut World, own: Vec<(String, String)>) {
    let library = DEBUGGER
        .iter()
        .chain(&EVENTS)
        .map(|(p, t)| ((*p).to_string(), (*t).to_string()));
    w.script_setup = Some(Arc::new(ScriptSetup {
        sources: library.chain(own).collect(),
        memory: 32 * 1024 * 1024,
        budgets: Default::default(),
        lock: IdLock::default(),
    }));
    lua::define_into_world(w).expect("the packs' definitions apply");
    lua::start(w).expect("the packs start");
}

fn start(w: &mut World, sources: &[(&str, &str)]) {
    let own = sources
        .iter()
        .map(|(p, t)| ((*p).to_string(), (*t).to_string()));
    start_with(w, own.collect());
}

fn bells(before: &str) -> World {
    let mut w = world();
    start(
        &mut w,
        &[("packs/bells/bells.lua", &format!("{before}\n{BELLS}"))],
    );
    w
}

fn sysop(w: &mut World, name: &str) -> SessionId {
    let id = kang(w, name, MessageLevel::High);
    make_sysop(w, id, name);
    id
}

pub fn make_sysop(w: &mut World, id: SessionId, name: &str) {
    let s = w.session_mut(id).unwrap();
    s.flags.sysop = true;
    s.account = Some(AccountRef {
        id: AccountId(7),
        username: name.to_uppercase(),
        sysop: true,
        gameop: false,
        sex: b'M',
    });
    lines(w, id);
}

/// What the command answers, and what it asked for done on the next medium tick.
pub fn typed(w: &mut World, id: SessionId, text: &str) -> Vec<String> {
    execute_input(w, id, text, false);
    let told = lines(w, id);
    lua::fire(w, "medium_tick", Tier::Event, |_, lua| {
        ().into_lua_multi(lua)
    });
    told
}

/// Runs Lua in the game, as a hook would.
pub fn run(w: &mut World, code: &str) {
    lua::host()
        .unwrap()
        .eval(&format!("CODE = function() {code}\nend"))
        .unwrap();
    lua::fire(w, "do", Tier::Event, |_, lua| ().into_lua_multi(lua));
}

pub fn ticks(w: &mut World, n: usize) {
    for _ in 0..n {
        w.slow_cycle_end();
    }
}

/// What happened since the last look.
pub fn log(w: &mut World) -> Vec<String> {
    let out = lua::host().unwrap().global("LOG").unwrap();
    run(w, "for i = #LOG, 1, -1 do LOG[i] = nil end");
    out
}

#[test]
fn an_event_goes_through_its_stages() {
    let mut w = bells("");
    let id = sysop(&mut w, "Kasimir");
    ticks(&mut w, 1);
    run(&mut w, "events.start('bells')");
    assert_eq!(log(&mut w), ["started bells", "ring"]);
    ticks(&mut w, 1);
    assert_eq!(log(&mut w), ["rung 1"]);
    // asked for in its own function: done once that's over
    run(
        &mut w,
        "DO = function(ev) ev:go('echo') LOG[#LOG + 1] = ev.stage end",
    );
    ticks(&mut w, 1);
    assert_eq!(
        log(&mut w),
        ["rung 2", "ring", "rang", "stage bells echo ring", "echo"]
    );
    // two ticks, and on by itself
    ticks(&mut w, 1);
    assert!(log(&mut w).is_empty());
    ticks(&mut w, 1);
    assert_eq!(log(&mut w), ["stage bells hum echo"]);
    // past its limit of 5, in a stage with none
    ticks(&mut w, 3);
    assert_eq!(log(&mut w), ["hum", "hum", "hum"]);
    // from outside it's done at once
    run(&mut w, "events.running('bells'):finish('won')");
    assert_eq!(log(&mut w), ["finish won in hum", "finished bells won"]);
    ticks(&mut w, 1);
    assert!(log(&mut w).is_empty());
    assert_eq!(
        typed(&mut w, id, "sys events"),
        ["bells (The bells): due in 10 min"]
    );
    lua::stop();
}

#[test]
fn an_event_ends_at_its_limit() {
    let mut w = bells("");
    sysop(&mut w, "Kasimir");
    ticks(&mut w, 1);
    run(&mut w, "events.start('bells')");
    ticks(&mut w, 4);
    log(&mut w);
    ticks(&mut w, 1);
    assert_eq!(
        log(&mut w),
        ["rang", "finish time in ring", "finished bells time"]
    );
    lua::stop();
}

// An end asked for beside a stage wins, whichever came first.
#[test]
fn an_end_comes_before_a_stage() {
    let mut w = bells("");
    sysop(&mut w, "Kasimir");
    ticks(&mut w, 1);
    run(&mut w, "events.start('bells')");
    run(
        &mut w,
        "DO = function(ev) ev:go('echo') ev:finish('won') ev:go('hum') ev:finish('lost') end",
    );
    log(&mut w);
    ticks(&mut w, 1);
    assert_eq!(
        log(&mut w),
        ["rung 1", "rang", "finish won in ring", "finished bells won"]
    );
    lua::stop();
}

// A failing function doesn't keep an event from ending; nor does one that never returns, which
// the engine stops.
#[test]
fn a_broken_event_still_ends() {
    for broken in ["error('no bell')", "while true do end"] {
        let mut w = bells("");
        sysop(&mut w, "Kasimir");
        ticks(&mut w, 1);
        run(&mut w, "events.start('bells')");
        run(
            &mut w,
            &format!("local n = 0 DO = function() n = n + 1 if n < 3 then {broken} end end"),
        );
        ticks(&mut w, 5);
        let l = log(&mut w);
        assert_eq!(l.last().unwrap(), "finished bells time", "{broken}: {l:?}");
        run(&mut w, "OK = events.start('bells')");
        assert!(lua::host().unwrap().global::<bool>("OK").unwrap());
        lua::stop();
    }
}

#[test]
fn an_event_starts_when_its_due_and_somebody_is_on() {
    let mut w = bells("");
    w.wall = 1_000_000;
    // the first looks for an event to bring back, the second sets the clock
    ticks(&mut w, 2);
    w.wall += 599;
    ticks(&mut w, 1);
    w.wall += 1;
    ticks(&mut w, 1);
    assert!(log(&mut w).is_empty(), "nobody is on");
    let id = sysop(&mut w, "Kasimir");
    ticks(&mut w, 1);
    assert_eq!(log(&mut w), ["started bells", "ring"]);
    // alone again, it stands still
    w.session_mut(id).unwrap().state = silvermere_types::enums::SessionState::MainMenu;
    ticks(&mut w, 9);
    assert!(log(&mut w).is_empty());
    lua::stop();
}

fn due(w: &mut World) -> i64 {
    run(w, "NUMBER = events.due('bells')");
    lua::host().unwrap().global("NUMBER").unwrap()
}

// `first` from the server's start, whatever was due before, then `every` from its beginning.
#[test]
fn a_clock_can_begin_with_the_server_and_run_from_the_events_start() {
    let clock = "WHEN = { first = { 30, 30 }, every = { 90, 90 }, from = 'start' }";
    let source = format!("{clock}\n{BELLS}");
    let mut w = bells(clock);
    w.wall = 1_000_000;
    let id = sysop(&mut w, "Kasimir");
    ticks(&mut w, 1);
    assert_eq!(due(&mut w), 1_000_000 + 30 * 60);
    w.wall += 30 * 60;
    ticks(&mut w, 1);
    assert_eq!(log(&mut w), ["started bells", "ring"]);
    let next = w.wall + 90 * 60;
    assert_eq!(due(&mut w), next);
    // a restart in the middle of it leaves the next one alone, and so does its end
    start(&mut w, &[("packs/bells/bells.lua", &source)]);
    ticks(&mut w, 1);
    w.wall += 60;
    run(&mut w, "events.stop('bells')");
    assert_eq!(due(&mut w), next);
    // one with none going on begins the wait anew
    start(&mut w, &[("packs/bells/bells.lua", &source)]);
    ticks(&mut w, 1);
    assert_eq!(due(&mut w), w.wall + 30 * 60);
    assert_eq!(typed(&mut w, id, "sys events").len(), 1);
    lua::stop();
}

#[test]
fn the_schedule_counts_down_and_can_be_moved() {
    let mut w = world();
    let others = "
        events.define{ id = 'storm', name = 'A storm', limit = 9, first = 'rain',
          when = { every = { 430, 430 } }, stages = { rain = {} } }
        events.define{ id = 'asked', name = 'Only if asked', limit = 9, first = 'x', stages = { x = {} } }";
    start(
        &mut w,
        &[
            ("packs/bells/bells.lua", BELLS),
            ("packs/storm/storm.lua", others),
        ],
    );
    let id = sysop(&mut w, "Kasimir");
    let schedule = |w: &mut World| -> Vec<String> {
        typed(w, id, "#debug event schedule")
            .iter()
            .map(|l| l.split_whitespace().collect::<Vec<_>>().join(" "))
            .collect()
    };
    ticks(&mut w, 2);
    assert_eq!(
        schedule(&mut w),
        ["The bells 0:10", "A storm 7:10", "Only if asked -"]
    );
    run(
        &mut w,
        "events.put_off('bells', 480) events.hasten('storm', 60)",
    );
    assert_eq!(
        schedule(&mut w),
        ["A storm 6:10", "The bells 8:10", "Only if asked -"]
    );
    // never sooner than now, and nothing to move without a clock
    run(
        &mut w,
        "events.hasten('storm', 1000) assert(events.hasten('asked', 5) == nil)",
    );
    assert_eq!(schedule(&mut w)[0], "A storm 0:00");
    assert_eq!(
        typed(&mut w, id, "#debug event due bells 2"),
        ["bells is due in 2 min."]
    );
    assert_eq!(schedule(&mut w)[1], "The bells 0:02");
    assert_eq!(
        typed(&mut w, id, "#debug event due asked 2"),
        ["asked has no clock."]
    );
    typed(&mut w, id, "sys events off storm");
    assert!(schedule(&mut w).contains(&"A storm -".to_string()));
    lua::stop();
}

#[test]
fn an_event_goes_on_after_a_restart() {
    let mut w = bells("");
    let id = sysop(&mut w, "Kasimir");
    ticks(&mut w, 1);
    run(&mut w, "events.start('bells')");
    ticks(&mut w, 2);
    start(&mut w, &[("packs/bells/bells.lua", BELLS)]);
    ticks(&mut w, 1);
    assert_eq!(log(&mut w), ["resume ring 2"]);
    // a rest, so players can log in
    ticks(&mut w, 4);
    assert!(log(&mut w).is_empty());
    ticks(&mut w, 1);
    assert_eq!(log(&mut w), ["rung 3"]);
    // the stage it was in is gone
    start(
        &mut w,
        &[("packs/bells/bells.lua", &BELLS.replace("ring", "peal"))],
    );
    ticks(&mut w, 1);
    assert_eq!(
        log(&mut w),
        ["finish stopped in ring", "finished bells stopped"]
    );
    // begun by hand before the first tick after a restart: it was going on already
    run(&mut w, "events.start('bells')");
    start(
        &mut w,
        &[("packs/bells/bells.lua", &BELLS.replace("ring", "peal"))],
    );
    assert_eq!(
        typed(&mut w, id, "sys events start bells"),
        ["bells is going on already."]
    );
    lua::stop();
}

#[test]
fn a_big_event_starts_small_when_the_monster_list_is_short() {
    // the fixture's list holds fewer than twice 200
    for (monsters, small) in [(200, true), (1, false)] {
        let mut w = bells(&format!("MONSTERS = {monsters}"));
        let id = sysop(&mut w, "Kasimir");
        let player = kang(&mut w, "Bors", MessageLevel::High);
        lines(&mut w, player);
        ticks(&mut w, 1);
        run(
            &mut w,
            "events.start('bells') SMALL = events.running('bells').small",
        );
        let got: bool = lua::host().unwrap().global("SMALL").unwrap();
        assert_eq!(got, small);
        let told = lines(&mut w, id).join(" ");
        assert_eq!(told.contains("game.buffers.monsbuf"), small, "{told}");
        assert!(
            lines(&mut w, player).is_empty(),
            "only the sysops hear of it"
        );
        lua::stop();
    }
}

#[test]
fn rivals_dont_go_on_together() {
    let mut w = world();
    let rival = "
        events.define{ id = 'storm', name = 'A storm', limit = 9, first = 'rain',
          when = { chance = 100 }, not_with = { 'bells' }, stages = { rain = {} } }";
    start(
        &mut w,
        &[
            ("packs/bells/bells.lua", BELLS),
            ("packs/storm/storm.lua", rival),
        ],
    );
    let id = sysop(&mut w, "Kasimir");
    run(&mut w, "events.start('bells')");
    ticks(&mut w, 3);
    assert_eq!(
        typed(&mut w, id, "sys events start storm"),
        ["storm can't go on beside bells."]
    );
    run(&mut w, "events.stop('bells')");
    log(&mut w);
    ticks(&mut w, 1);
    assert_eq!(log(&mut w), ["started storm"], "by chance, at 100 percent");
    lua::stop();
}

#[test]
fn one_can_wait_for_another_that_doesnt_wait_for_it() {
    let mut w = world();
    let wagon = "
        events.define{ id = 'wagon', name = 'A wagon', limit = 9, first = 'on',
          when = { chance = 100 }, not_during = { 'bells' }, stages = { on = {} } }";
    start(
        &mut w,
        &[
            ("packs/bells/bells.lua", BELLS),
            ("packs/wagon/wagon.lua", wagon),
        ],
    );
    sysop(&mut w, "Kasimir");
    run(&mut w, "events.start('bells')");
    ticks(&mut w, 3);
    assert!(!log(&mut w).contains(&"started wagon".to_string()));
    run(&mut w, "events.stop('bells')");
    ticks(&mut w, 1);
    assert!(log(&mut w).contains(&"started wagon".to_string()));
    run(&mut w, "events.start('bells')");
    assert_eq!(log(&mut w), ["started bells", "ring"], "beside the wagon");
    lua::stop();
}

#[test]
fn the_sysop_starts_moves_and_ends_events() {
    let mut w = bells("");
    let id = sysop(&mut w, "Kasimir");
    ticks(&mut w, 2);
    assert_eq!(
        typed(&mut w, id, "sys events start bells"),
        ["bells begins."]
    );
    assert_eq!(
        typed(&mut w, id, "sys events"),
        ["bells (The bells): going on, in stage ring, for 0 min"]
    );
    assert_eq!(
        typed(&mut w, id, "sys events stage bells hum"),
        ["bells goes to stage hum."]
    );
    assert_eq!(
        typed(&mut w, id, "sys events stage bells dance"),
        ["bells has no stage dance."]
    );
    assert_eq!(typed(&mut w, id, "sys events stop bells"), ["bells ends."]);
    assert_eq!(
        typed(&mut w, id, "sys events stop bells"),
        ["bells isn't going on."]
    );
    assert_eq!(
        typed(&mut w, id, "sys events off bells"),
        ["bells won't start by itself."]
    );
    assert_eq!(typed(&mut w, id, "sys events"), ["bells (The bells): off"]);
    w.wall += 100_000;
    log(&mut w);
    ticks(&mut w, 2);
    assert!(log(&mut w).is_empty());
    assert_eq!(
        typed(&mut w, id, "sys events start tide"),
        ["There's no event tide."]
    );
    lua::stop();
}

#[test]
fn the_debugger_spawns_events() {
    let mut w = bells("");
    let id = sysop(&mut w, "Kasimir");
    assert_eq!(
        typed(&mut w, id, "#debug spawn event"),
        ["bells: echo, hum, ring"]
    );
    typed(&mut w, id, "#debug on events.bells");
    assert_eq!(
        typed(&mut w, id, "#debug spawn event bells hum fast small"),
        ["bells begins."]
    );
    assert_eq!(
        lines(&mut w, id),
        ["[dbg] events.bells info: started in stage hum, small"]
    );
    run(
        &mut w,
        "local ev = events.running('bells') LOG[#LOG + 1] = ev.stage .. tostring(ev.fast) .. tostring(ev.small)",
    );
    assert_eq!(log(&mut w), ["started bells", "humtruetrue"]);
    assert_eq!(typed(&mut w, id, "#debug end event bells"), ["bells ends."]);
    assert!(lines(&mut w, id)[0].contains("finished: stopped"));
    lua::stop();
}

#[test]
fn a_bad_definition_is_refused_and_says_why() {
    let mut w = bells("");
    for (def, why) in [
        ("id = 'Bad'", "`id` is lower-case"),
        ("id = 'bells'", "defined twice"),
        ("id = 'a', name = 'A'", "`limit` is"),
        ("id = 'a', name = 'A', limit = 1", "stages = {"),
        (
            "id = 'a', name = 'A', limit = 1, stages = { x = {} }",
            "`first` names",
        ),
        (
            "id = 'a', name = 'A', limit = 1, first = 'x', stages = { x = { ticks = 2 } }",
            "`ticks` and `next` go together",
        ),
        (
            "id = 'a', name = 'A', limit = 1, first = 'x', stages = { x = {} }, when = { every = { 9, 3 } }",
            "`when.every`",
        ),
    ] {
        run(
            &mut w,
            &format!("local _, e = pcall(events.define, {{ {def} }}) WHY = e"),
        );
        let got: String = lua::host().unwrap().global("WHY").unwrap();
        assert!(got.contains(why), "{def}: {got}");
    }
    lua::stop();
}

#[test]
fn credit_adds_up_and_is_ranked_and_kept() {
    let mut w = bells("");
    let ids = ["Kasimir", "Brannoch", "Aldous"].map(|name| sysop(&mut w, name));
    let ranks = |w: &mut World| {
        run(
            w,
            "for _, r in ipairs(events.running('bells'):ranks()) do
               LOG[#LOG + 1] = r.name .. ' ' .. r.points .. (r.player and '' or ' away')
             end",
        );
        log(w)
    };
    ticks(&mut w, 1);
    run(&mut w, "events.start('bells')");
    log(&mut w);
    assert!(ranks(&mut w).is_empty());
    run(
        &mut w,
        "local by = { Kasimir = 2, Brannoch = 3, Aldous = 5 }
         for _, p in ipairs(sm.players()) do events.running('bells'):credit(p, by[p.name]) end
         for _, p in ipairs(sm.players()) do
           if p.name == 'Kasimir' then events.running('bells'):credit(p, 3) end
         end",
    );
    // the same points go by name
    assert_eq!(ranks(&mut w), ["Aldous 5", "Kasimir 5", "Brannoch 3"]);
    ticks(&mut w, 1);
    w.sessions.remove(&ids[2]);
    start(&mut w, &[("packs/bells/bells.lua", BELLS)]);
    ticks(&mut w, 1);
    log(&mut w);
    assert_eq!(ranks(&mut w), ["Aldous 5 away", "Kasimir 5", "Brannoch 3"]);
    for bad in ["p, 0", "p, 1.5", "nil, 1", "sm.monsters, 1"] {
        run(
            &mut w,
            &format!(
                "local p = sm.players()[1]
                 LOG[#LOG + 1] = tostring(pcall(function() events.running('bells'):credit({bad}) end))"
            ),
        );
        assert_eq!(log(&mut w), ["false"], "{bad}");
    }
    // another run begins with none
    run(&mut w, "events.stop('bells')");
    run(&mut w, "events.start('bells')");
    log(&mut w);
    assert!(ranks(&mut w).is_empty());
    lua::stop();
}
