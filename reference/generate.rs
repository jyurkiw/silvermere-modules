//! Writes the function reference twice from one source: pages of the book for people, and
//! compact files for agents. README.md beside this file has the source's format.
//!
//! Nothing here runs Lua: tests.rs does, and checks that what's in the repository is what
//! this writes.

use std::collections::BTreeMap;
use std::fmt::Write;

/// The source files, in the order the areas are listed.
pub const SOURCES: &[(&str, &str)] = &[
    ("rooms.lua", include_str!("source/rooms.lua")),
    ("hooks.lua", include_str!("source/hooks.lua")),
    (
        "commons_rooms.lua",
        include_str!("source/commons_rooms.lua"),
    ),
    (
        "quest_tracker.lua",
        include_str!("source/quest_tracker.lua"),
    ),
];

/// A parameter, a table's field or a return value.
#[derive(Debug, Clone)]
pub struct Var {
    pub name: String,
    pub kind: String,
    pub optional: bool,
    pub text: String,
}

#[derive(Debug, Clone, Default)]
pub struct Example {
    pub title: String,
    pub code: String,
    pub transcript: Vec<String>,
    pub notes: Vec<String>,
}

/// A titled piece of text, or a line of code and the error it raises.
#[derive(Debug, Clone, Default)]
pub struct Part {
    pub title: String,
    pub text: String,
}

#[derive(Debug, Clone, Default)]
pub struct Entry {
    pub name: String,
    pub area: String,
    pub summary: String,
    pub syntax: String,
    pub tier: String,
    pub about: String,
    pub params: Vec<Var>,
    pub returns: Vec<Var>,
    pub returns_text: String,
    /// The tables the entry describes, by class name, in order: a title and the fields.
    pub tables: Vec<(String, Vec<Var>)>,
    pub errors: Vec<Part>,
    pub mistakes: Vec<Part>,
    pub examples: Vec<Example>,
    pub see: Vec<String>,
}

/// A type and what follows it: up to a space outside brackets, but for the one before what a
/// function returns (`fun(p: Player): boolean`).
fn split_type(s: &str) -> (&str, &str) {
    let mut depth = 0;
    for (i, c) in s.char_indices() {
        match c {
            '(' | '{' | '<' | '[' => depth += 1,
            ')' | '}' | '>' | ']' => depth -= 1,
            ' ' if depth == 0 && !s[..i].ends_with(':') => return (&s[..i], s[i + 1..].trim()),
            _ => {}
        }
    }
    (s, "")
}

/// `name? type text`, as `---@param` and `---@field` have it.
fn var(rest: &str, at: &str) -> Var {
    let (name, rest) = rest
        .split_once(' ')
        .unwrap_or_else(|| panic!("{at}: a name, a type and what it is: {rest}"));
    let (kind, text) = split_type(rest);
    assert!(!text.is_empty(), "{at}: {name} isn't described");
    Var {
        name: name.trim_end_matches('?').to_string(),
        kind: kind.to_string(),
        optional: name.ends_with('?'),
        text: text.to_string(),
    }
}

/// `type name text`, as `---@return` has it.
fn returned(rest: &str, at: &str) -> Var {
    let (kind, rest) = split_type(rest);
    let (name, text) = rest
        .split_once(' ')
        .unwrap_or_else(|| panic!("{at}: a type, a name and what it is: {rest}"));
    Var {
        name: name.to_string(),
        kind: kind.to_string(),
        optional: false,
        text: text.to_string(),
    }
}

fn fenced(text: &str, at: &str) -> String {
    text.trim()
        .strip_prefix("```lua\n")
        .and_then(|t| t.strip_suffix("\n```"))
        .unwrap_or_else(|| panic!("{at}: an example starts with a ```lua block"))
        .to_string()
}

/// One `--: @tag` section, with what follows it.
fn section(e: &mut Entry, tag: &str, title: &str, body: &str, at: &str) {
    let body = body.trim_matches('\n').to_string();
    let one = || title.to_string();
    // the text may start on the tag's own line
    let text = || {
        [title, body.as_str()]
            .into_iter()
            .filter(|s| !s.is_empty())
            .collect::<Vec<_>>()
            .join("\n")
    };
    match tag {
        "entry" => e.name = one(),
        "area" => e.area = one(),
        "summary" => e.summary = text(),
        "syntax" => e.syntax = text(),
        "tier" => e.tier = text(),
        "about" => e.about = text(),
        "returns" => e.returns_text = text(),
        "table" => e.tables.push((one(), Vec::new())),
        "error" => e.errors.push(Part {
            title: one(),
            text: body,
        }),
        "mistake" => e.mistakes.push(Part {
            title: one(),
            text: body,
        }),
        "example" => e.examples.push(Example {
            title: one(),
            code: fenced(&body, at),
            ..Example::default()
        }),
        "transcript" | "note" => {
            let x = e
                .examples
                .last_mut()
                .unwrap_or_else(|| panic!("{at}: @{tag} belongs to an @example"));
            if tag == "note" {
                x.notes.push(text());
            } else {
                x.transcript = body.lines().map(str::to_string).collect();
            }
        }
        "see" => e.see = title.split(", ").map(str::to_string).collect(),
        _ => panic!("{at}: there's no @{tag}"),
    }
}

/// The entries of a source file.
pub fn parse(file: &str, source: &str) -> Vec<Entry> {
    let mut out: Vec<Entry> = Vec::new();
    let mut classes: BTreeMap<String, Vec<Var>> = BTreeMap::new();
    let mut class = String::new();
    let mut open: Option<(String, String, String)> = None;
    // an entry takes the ---@param lines up to its function
    let mut taking = false;
    fn close(out: &mut [Entry], open: &mut Option<(String, String, String)>, at: &str) {
        if let Some((tag, title, body)) = open.take() {
            section(out.last_mut().unwrap(), &tag, &title, &body, at);
        }
    }
    for (n, line) in source.lines().enumerate() {
        let at = format!("{file}:{}", n + 1);
        if let Some(text) = line.strip_prefix("--:") {
            let text = text.strip_prefix(' ').unwrap_or(text);
            if let Some(tag) = text.strip_prefix('@') {
                close(&mut out, &mut open, &at);
                let (tag, title) = tag.split_once(' ').unwrap_or((tag, ""));
                if tag == "entry" {
                    out.push(Entry::default());
                    taking = true;
                }
                open = Some((tag.to_string(), title.trim().to_string(), String::new()));
            } else {
                let (.., body) = open
                    .as_mut()
                    .unwrap_or_else(|| panic!("{at}: text before any @tag"));
                body.push_str(text);
                body.push('\n');
            }
            continue;
        }
        close(&mut out, &mut open, &at);
        if let Some(name) = line.strip_prefix("---@class ") {
            class = name.to_string();
            classes.insert(class.clone(), Vec::new());
        } else if let Some(f) = line.strip_prefix("---@field ") {
            classes
                .get_mut(&class)
                .unwrap_or_else(|| panic!("{at}: a field outside a class"))
                .push(var(f, &at));
        } else if let Some(p) = line.strip_prefix("---@param ").filter(|_| taking) {
            out.last_mut().unwrap().params.push(var(p, &at));
        } else if let Some(r) = line.strip_prefix("---@return ").filter(|_| taking) {
            out.last_mut().unwrap().returns.push(returned(r, &at));
        } else if let Some(f) = line
            .strip_prefix("function ")
            .or(line.strip_prefix("local function "))
            .filter(|_| taking)
        {
            let e = out.last_mut().unwrap();
            if e.syntax.is_empty() {
                e.syntax = f.trim_end_matches(" end").to_string();
            }
            taking = false;
        }
    }
    close(&mut out, &mut open, file);
    for e in &mut out {
        for (name, fields) in &mut e.tables {
            *fields = classes
                .get(name.split_whitespace().next().unwrap())
                .unwrap_or_else(|| panic!("{file}: {}: no class {name}", e.name))
                .clone();
        }
        for (what, there) in [
            ("@area", !e.area.is_empty()),
            ("@summary", !e.summary.is_empty()),
            ("@tier", !e.tier.is_empty()),
            (
                "@returns or ---@return",
                !e.returns_text.is_empty() || !e.returns.is_empty(),
            ),
            ("@example", !e.examples.is_empty()),
        ] {
            assert!(there, "{file}: {} has no {what}", e.name);
        }
    }
    out
}

pub fn entries() -> Vec<Entry> {
    SOURCES.iter().flat_map(|(f, s)| parse(f, s)).collect()
}

/// `sm.room.on` as a file's name: `sm-room-on`.
fn slug(name: &str) -> String {
    name.replace(['.', ':'], "-").to_lowercase()
}

/// `[[name]]` in the text: a link in the book when the name has an entry, and code otherwise.
fn links(text: &str, all: &[Entry], book: bool) -> String {
    let mut out = String::new();
    let mut rest = text;
    while let Some((before, after)) = rest.split_once("[[") {
        let (name, after) = after.split_once("]]").expect("a closed [[name]]");
        out.push_str(before);
        if book && all.iter().any(|e| e.name == name) {
            write!(out, "[`{name}`]({}.md)", slug(name)).unwrap();
        } else {
            write!(out, "`{name}`").unwrap();
        }
        rest = after;
    }
    out + rest
}

/// A type for the book: `'a'|'b'` as a span each, so that a long one wraps.
fn spans(kind: &str) -> String {
    let mut depth = 0;
    let parts: Vec<&str> = kind
        .split(|c| {
            match c {
                '(' | '{' | '<' | '[' => depth += 1,
                ')' | '}' | '>' | ']' => depth -= 1,
                _ => {}
            }
            c == '|' && depth == 0
        })
        .collect();
    // what a function returns is part of its type
    if kind.starts_with("fun(") {
        return format!("`{kind}`");
    }
    format!("`{}`", parts.join("` \\| `"))
}

fn cell(text: &str) -> String {
    // a type's own are escaped already (`spans`)
    text.replace("\\|", "|").replace('|', "\\|")
}

fn table(out: &mut String, vars: &[Var], link: &impl Fn(&str) -> String) {
    writeln!(
        out,
        "| Field | Type | Needed | What it is |\n|---|---|---|---|"
    )
    .unwrap();
    for v in vars {
        let need = if v.optional { "no" } else { "yes" };
        writeln!(
            out,
            "| `{}` | {} | {need} | {} |",
            v.name,
            cell(&spans(&v.kind)),
            cell(&link(&v.text))
        )
        .unwrap();
    }
    out.push('\n');
}

/// Fields the game fills in for the script to read, which nobody "needs" to give.
fn read_table(out: &mut String, vars: &[Var], link: &impl Fn(&str) -> String) {
    out.push_str("| Field | Type | What it is |\n|---|---|---|\n");
    for v in vars {
        let nil = if v.optional { ", or `nil`" } else { "" };
        writeln!(
            out,
            "| `{}` | {}{nil} | {} |",
            v.name,
            cell(&spans(&v.kind)),
            cell(&link(&v.text))
        )
        .unwrap();
    }
    out.push('\n');
}

const MADE: &str = "<!-- Written by reference/generate.rs from reference/source. Don't edit it here: see reference/README.md. -->";

/// A `@table Class Title` whose title starts with "Given:" is one the game hands the script.
fn table_title(t: &str) -> (&str, bool) {
    let title = t.split_once(' ').map_or(t, |x| x.1);
    match title.strip_prefix("Given: ") {
        Some(t) => (t, true),
        None => (title, false),
    }
}

/// An entry's page of the book.
pub fn page(e: &Entry, all: &[Entry]) -> String {
    let link = |s: &str| links(s, all, true);
    let mut o = format!("{MADE}\n\n# `{}`\n\n{}\n\n", e.name, link(&e.summary));
    writeln!(o, "```lua\n{}\n```\n", e.syntax).unwrap();
    writeln!(o, "**Tier:** {}\n", link(&e.tier)).unwrap();
    let example = |o: &mut String, x: &Example| {
        writeln!(o, "### {}\n\n```lua\n{}\n```\n", x.title, x.code).unwrap();
        if !x.transcript.is_empty() {
            writeln!(
                o,
                "What Ann sees:\n\n```text\n{}\n```\n",
                x.transcript.join("\n")
            )
            .unwrap();
        }
        if !x.notes.is_empty() {
            o.push_str("<details>\n<summary>Line by line</summary>\n\n");
            for n in &x.notes {
                writeln!(o, "- {}", link(n)).unwrap();
            }
            o.push_str("\n</details>\n\n");
        }
    };
    o.push_str("## Example\n\n");
    example(&mut o, &e.examples[0]);
    if !e.params.is_empty() {
        o.push_str("## Parameters\n\n");
        for v in &e.params {
            let kind = spans(&v.kind);
            let may = if v.optional { ", may be left out" } else { "" };
            writeln!(o, "- **`{}`** ({kind}{may}): {}", v.name, link(&v.text)).unwrap();
        }
        o.push('\n');
    }
    for (name, fields) in &e.tables {
        let (title, given) = table_title(name);
        writeln!(o, "### {title}\n").unwrap();
        if given {
            read_table(&mut o, fields, &link);
        } else {
            table(&mut o, fields, &link);
        }
    }
    o.push_str("## Return value\n\n");
    for r in &e.returns {
        writeln!(o, "`{}` (`{}`): {}\n", r.name, r.kind, link(&r.text)).unwrap();
    }
    if !e.returns_text.is_empty() {
        writeln!(o, "{}\n", link(&e.returns_text)).unwrap();
    }
    if !e.about.is_empty() {
        writeln!(o, "## How it works\n\n{}\n", link(&e.about)).unwrap();
    }
    if !e.mistakes.is_empty() {
        o.push_str("## Common mistakes\n\n");
        for m in &e.mistakes {
            writeln!(o, "### {}\n\n{}\n", link(&m.title), link(&m.text)).unwrap();
        }
    }
    if !e.errors.is_empty() {
        o.push_str("## Errors\n\nEach stops the script at the line that made the call.\n\n");
        o.push_str("| Call | Error |\n|---|---|\n");
        for x in &e.errors {
            writeln!(o, "| `{}` | `{}` |", cell(&x.title), cell(&x.text)).unwrap();
        }
        o.push('\n');
    }
    if e.examples.len() > 1 {
        o.push_str("## More examples\n\n");
        for x in &e.examples[1..] {
            example(&mut o, x);
        }
    }
    if !e.see.is_empty() {
        let see: Vec<String> = e.see.iter().map(|s| link(&format!("[[{s}]]"))).collect();
        writeln!(o, "## See also\n\n{}\n", see.join(", ")).unwrap();
    }
    o.trim_end().to_string() + "\n"
}

/// An entry in its area's file for agents: the same, rules first, without layout.
pub fn compact(e: &Entry, all: &[Entry]) -> String {
    let link = |s: &str| links(s, all, false);
    let mut o = format!("## {}\n\n{}\n\n", e.name, link(&e.summary));
    writeln!(o, "```lua\n{}\n```\n", e.syntax).unwrap();
    writeln!(o, "Tier: {}\n", link(&e.tier)).unwrap();
    let vars = |o: &mut String, title: &str, vars: &[Var]| {
        writeln!(o, "{title}:").unwrap();
        for v in vars {
            let q = if v.optional { "?" } else { "" };
            writeln!(o, "- `{}{q}: {}` {}", v.name, v.kind, link(&v.text)).unwrap();
        }
        o.push('\n');
    };
    if !e.params.is_empty() {
        vars(&mut o, "Parameters (`?`: may be left out)", &e.params);
    }
    for (name, fields) in &e.tables {
        let (title, given) = table_title(name);
        let mark = if given {
            "`?`: may be nil"
        } else {
            "`?`: may be left out"
        };
        vars(&mut o, &format!("{title} ({mark})"), fields);
    }
    for r in &e.returns {
        writeln!(o, "Returns `{}: {}` {}\n", r.name, r.kind, link(&r.text)).unwrap();
    }
    if !e.returns_text.is_empty() {
        writeln!(o, "Returns: {}\n", link(&e.returns_text)).unwrap();
    }
    if !e.about.is_empty() {
        writeln!(o, "Rules:\n\n{}\n", link(&e.about)).unwrap();
    }
    if !e.mistakes.is_empty() {
        o.push_str("Mistakes to avoid:\n\n");
        for m in &e.mistakes {
            writeln!(o, "**{}** {}\n", link(&m.title), link(&m.text)).unwrap();
        }
    }
    if !e.errors.is_empty() {
        o.push_str("Errors:\n");
        for x in &e.errors {
            writeln!(o, "- `{}` -> `{}`", x.title, x.text).unwrap();
        }
        o.push('\n');
    }
    for x in &e.examples {
        writeln!(o, "Example: {}\n\n```lua\n{}\n```\n", x.title, x.code).unwrap();
        if !x.transcript.is_empty() {
            writeln!(o, "```text\n{}\n```\n", x.transcript.join("\n")).unwrap();
        }
        for n in &x.notes {
            writeln!(o, "- {}", link(n)).unwrap();
        }
        if !x.notes.is_empty() {
            o.push('\n');
        }
    }
    if !e.see.is_empty() {
        let see: Vec<String> = e.see.iter().map(|s| format!("`{s}`")).collect();
        writeln!(o, "See: {}\n", see.join(", ")).unwrap();
    }
    o
}

/// The areas, in the order the sources have them, each with its entries.
fn areas(all: &[Entry]) -> Vec<(&str, Vec<&Entry>)> {
    let mut out: Vec<(&str, Vec<&Entry>)> = Vec::new();
    for e in all {
        match out.iter_mut().find(|a| a.0 == e.area) {
            Some(a) => a.1.push(e),
            None => out.push((&e.area, vec![e])),
        }
    }
    out
}

const TRANSCRIPTS: &str = "Each example is a pack's whole script. It runs in a small practice world ([`reference/practice/practice.lua`](https://github.com/jyurkiw/silvermere-modules/blob/main/reference/practice/practice.lua)): Ann stands in a yard, and north of it is a den that holds two monsters. In what she sees, `> north` is a line she types, and `[a round passes]` is a combat round going by. A test runs every example and compares every line, and makes every listed error happen.";

/// Every file, by its path in the repository.
pub fn files() -> BTreeMap<String, String> {
    let all = entries();
    let mut out = BTreeMap::new();
    let mut people = format!(
        "{MADE}\n\n# Full reference (sample)\n\nOne page a function or hook: every parameter, what it returns, what goes wrong, and examples that are run by the tests. These are the first {}. Everything else is still in the [function reference](../docs/api/index.md) and [Hooks](../docs/hooks.md).\n\n{TRANSCRIPTS}\n\n",
        all.len()
    );
    let mut index = format!(
        "{MADE}\n\n# Reference index\n\nFull entries, for agents. Open the file named for the one you need. A name that isn't here has no full entry yet: look in `book/src/docs/api/` and `book/src/docs/hooks.md`, and check the code.\n\n{TRANSCRIPTS}\n\n"
    );
    for (area, list) in areas(&all) {
        let file = format!("{}.md", area.replace(' ', "_"));
        writeln!(people, "## {area}\n").unwrap();
        writeln!(index, "## {area}: [{file}]({file})\n").unwrap();
        let mut text = format!("{MADE}\n\n# {area}\n\n");
        for e in list {
            out.insert(
                format!("book/src/reference/{}.md", slug(&e.name)),
                page(e, &all),
            );
            text += &compact(e, &all);
            writeln!(
                people,
                "- [`{}`]({}.md): {}",
                e.name,
                slug(&e.name),
                links(&e.summary, &all, true)
            )
            .unwrap();
            writeln!(index, "- `{}`: {}", e.name, links(&e.summary, &all, false)).unwrap();
        }
        people.push('\n');
        index.push('\n');
        out.insert(
            format!("reference/agent/{file}"),
            text.trim_end().to_string() + "\n",
        );
    }
    out.insert(
        "book/src/reference/index.md".into(),
        people.trim_end().to_string() + "\n",
    );
    out.insert(
        "reference/agent/INDEX.md".into(),
        index.trim_end().to_string() + "\n",
    );
    out
}
