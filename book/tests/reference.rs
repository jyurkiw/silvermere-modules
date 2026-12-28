//! The book's function reference (book/src/docs/api): every function scripts are given has
//! an entry, every method it describes exists, and its Lua examples are valid Lua.

use std::collections::BTreeSet;
use std::sync::Arc;

use silvermere_engine::lua::{self, ScriptSetup};
use silvermere_script::IdLock;

const PAGES: &[(&str, &str)] = &[
    ("index.md", include_str!("../src/docs/api/index.md")),
    ("scripts.md", include_str!("../src/docs/api/scripts.md")),
    ("players.md", include_str!("../src/docs/api/players.md")),
    ("monsters.md", include_str!("../src/docs/api/monsters.md")),
    ("rooms.md", include_str!("../src/docs/api/rooms.md")),
    ("data.md", include_str!("../src/docs/api/data.md")),
    (
        "definitions.md",
        include_str!("../src/docs/api/definitions.md"),
    ),
    ("commons.md", include_str!("../src/docs/api/commons.md")),
    ("hooks.md", include_str!("../src/docs/hooks.md")),
];

/// Runs `source` as a script and returns its global `OUT`, a list of names.
fn names(source: &str) -> BTreeSet<String> {
    let mut w = crate::casting::world();
    let mut sources = crate::commons::sources();
    sources.push((
        "packs/user/pack.toml".into(),
        crate::commons::USER_PACK.into(),
    ));
    sources.push(("packs/user/user.lua".into(), source.into()));
    w.script_setup = Some(Arc::new(ScriptSetup {
        sources,
        memory: 16 * 1024 * 1024,
        budgets: Default::default(),
        lock: IdLock::default(),
    }));
    lua::define_into_world(&mut w).expect("the script loads");
    lua::start(&mut w).expect("the script runs");
    let out: String = lua::host().unwrap().global("OUT").unwrap();
    lua::stop();
    out.lines().map(str::to_string).collect()
}

/// The code in the headings and the first cells of tables: what has an entry.
fn entries() -> Vec<String> {
    let mut out = Vec::new();
    for (_, text) in PAGES {
        for line in text.lines() {
            let part = if line.starts_with('#') {
                line
            } else if let Some(row) = line.strip_prefix("| ") {
                row.split(" | ").next().unwrap_or("")
            } else {
                continue;
            };
            out.extend(part.split('`').skip(1).step_by(2).map(str::to_string));
        }
    }
    out
}

/// The name an entry starts with: `sm.room.spawn` of `sm.room.spawn(map, room, spec)`.
fn name_of(entry: &str) -> &str {
    let end = entry
        .find(|c: char| !(c.is_ascii_alphanumeric() || "_.:".contains(c)))
        .unwrap_or(entry.len());
    &entry[..end]
}

#[test]
fn every_function_scripts_are_given_has_an_entry() {
    // sm.id.* and sm.stock.* share an entry each: one function a kind
    let given = names(
        "local out = {}
         local function walk(t, at)
           for k, v in pairs(t) do
             if type(k) == 'string' and k:sub(1, 2) ~= '__' then
               if type(v) == 'function' then out[#out + 1] = at .. k
               elseif type(v) == 'table' and k ~= 'id' and k ~= 'stock' then walk(v, at .. k .. '.') end
             end
           end
         end
         walk(sm, 'sm.')
         local commons = sm.require('packs.commons.commons')
         for _, area in ipairs{ 'combat', 'walk', 'powers', 'spawns', 'lairs', 'races' } do
           for k, v in pairs(commons[area]) do
             if type(v) == 'function' then out[#out + 1] = area .. '.' .. k end
           end
         end
         OUT = table.concat(out, '\\n')",
    );
    assert!(given.len() > 50, "the walk found the functions: {given:?}");
    let entries = entries();
    let have: BTreeSet<&str> = entries.iter().map(|e| name_of(e)).collect();
    let missing: Vec<_> = given
        .iter()
        .filter(|n| !have.contains(n.as_str()))
        .collect();
    assert!(
        missing.is_empty(),
        "no entry in book/src/docs/api: {missing:?}"
    );
}

#[test]
fn every_method_the_reference_describes_exists() {
    let methods: BTreeSet<String> = entries()
        .iter()
        .map(|e| name_of(e))
        .filter(|n| n.starts_with("p:") || n.starts_with("m:"))
        .map(str::to_string)
        .collect();
    assert!(methods.len() > 40, "{methods:?}");
    let list: Vec<String> = methods.iter().map(|m| format!("'{m}'")).collect();
    // a handle's methods are there whether or not its player or monster is
    let have = names(&format!(
        "local out = {{}}
         -- there are no handles on the first run, which only collects definitions
         for _, name in ipairs(sm.monster and {{ {} }} or {{}}) do
           local h = name:sub(1, 1) == 'p' and sm.player(1) or sm.monster(1)
           local ok, f = pcall(function() return h[name:sub(3)] end)
           if ok and type(f) == 'function' then out[#out + 1] = name end
         end
         OUT = table.concat(out, '\\n')",
        list.join(", ")
    ));
    let gone: Vec<_> = methods.difference(&have).collect();
    assert!(gone.is_empty(), "described but not there: {gone:?}");
}

#[test]
fn the_references_examples_are_valid_lua() {
    let vm = crate::support::vm();
    let mut checked = 0;
    for (page, text) in PAGES {
        for (n, block) in text.split("```lua\n").skip(1).enumerate() {
            let code = block.split("```").next().unwrap();
            vm.lua()
                .load(code)
                .set_name(format!("{page} example {}", n + 1))
                .into_function()
                .unwrap_or_else(|e| panic!("{page}, example {}: {e}\n{code}", n + 1));
            checked += 1;
        }
    }
    assert!(checked > 50, "{checked} examples");
}
