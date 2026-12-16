//! Helpers the definition tests share (silvermere-script's own test support).

use silvermere_script::{Limits, Vm};

/// A fresh VM with the default limits.
pub fn vm() -> Vm {
    Vm::new(Limits::default()).expect("a new VM")
}

/// The help-format library's script and where a pack requires it from.
pub const HELP_FORMAT_PATH: &str = "packs/help-format/help_format.lua";
pub const HELP_FORMAT: &str = include_str!("../tools/help-format/help_format.lua");

/// The help-format library, for loading beside a pack that requires it.
pub fn help_format() -> (String, String) {
    (HELP_FORMAT_PATH.into(), HELP_FORMAT.into())
}

/// `text` without its ANSI colour codes (`ESC [ ... m`) and the screen clear (`ESC [ 2J`).
pub fn strip_ansi(text: &str) -> String {
    let mut out = String::new();
    let mut chars = text.chars();
    while let Some(c) = chars.next() {
        if c == '\u{1b}' {
            for d in chars.by_ref() {
                if d.is_ascii_alphabetic() {
                    break;
                }
            }
        } else {
            out.push(c);
        }
    }
    out
}

/// The rows of a boxed help topic as they look on screen: colour codes gone, split at the
/// line ends, the blank line the screen clear starts with dropped.
pub fn screen_rows(text: &str) -> Vec<String> {
    strip_ansi(text)
        .split("\r\n")
        .skip_while(|l| l.is_empty())
        .filter(|l| !l.is_empty())
        .map(str::to_string)
        .collect()
}
