//! Helpers the definition tests share (silvermere-script's own test support).

use silvermere_script::{Limits, Vm};

/// A fresh VM with the default limits.
pub fn vm() -> Vm {
    Vm::new(Limits::default()).expect("a new VM")
}
