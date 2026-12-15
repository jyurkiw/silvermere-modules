//! Every pack's tests, as modules of one test binary: each pack keeps its tests in its own
//! `tests/` folder, and a new test file goes in the list below.
//!
//! The tests use silvermere-lua's fixture worlds under the names its engine tests give
//! them (`crate::casting`, `crate::combat_flow`), so a test moves between the two
//! repositories unchanged.

mod support;

use silvermere_testkit::fixtures::casting;
use silvermere_testkit::fixtures::combat as combat_flow;

#[path = "../armsman/tests/debug.rs"]
mod armsman_debug;
#[path = "../armsman/tests/engine.rs"]
mod armsman_engine;
#[path = "../armsman/tests/help.rs"]
mod armsman_help;
#[path = "../armsman-weapons/tests/definitions.rs"]
mod armsman_weapons_definitions;
#[path = "../commons/tests/commons.rs"]
mod commons;
#[path = "../commons/tests/combat.rs"]
mod commons_combat;
#[path = "../commons/tests/powers.rs"]
mod commons_powers;
#[path = "../commons/tests/walk.rs"]
mod commons_walk;
#[path = "../debugger/tests/commands.rs"]
mod debugger_commands;
#[path = "../debugger/tests/core.rs"]
mod debugger_core;
#[path = "../debugger/tests/markers.rs"]
mod debugger_markers;
#[path = "../debugger/tests/modes.rs"]
mod debugger_modes;
#[path = "../help-format/tests/format.rs"]
mod help_format;
#[path = "../invisibility/tests/spells.rs"]
mod invis_spells;
#[path = "../invisibility/tests/world.rs"]
mod invis_world;
#[path = "../kensei/tests/class.rs"]
mod kensei_class;
#[path = "../kensei/tests/jutsu.rs"]
mod kensei_jutsu;
#[path = "../kensei/tests/mongoose.rs"]
mod kensei_mongoose;
#[path = "../kensei/tests/world.rs"]
mod kensei_world;
#[path = "../newhaven-arena/tests/arena.rs"]
mod newhaven_arena;
#[path = "../old-trade-road/tests/road.rs"]
mod old_trade_road;
#[path = "../pets/tests/commands.rs"]
mod pets_commands;
#[path = "../pets/tests/core.rs"]
mod pets_core;
#[path = "../pets/tests/fighting.rs"]
mod pets_fighting;
#[path = "../rng_guard/tests/guard.rs"]
mod rng_guard;
#[path = "../sohei/tests/definitions.rs"]
mod sohei_definitions;
#[path = "../sohei/tests/forms.rs"]
mod sohei_forms;
#[path = "../sohei/tests/rules.rs"]
mod sohei_rules;
#[path = "../sohei/tests/world.rs"]
mod sohei_world;
#[path = "../sysop-tools/tests/room.rs"]
mod sysop_tools_room;
#[path = "../war-mage/tests/debug.rs"]
mod war_mage_debug;
#[path = "../war-mage/tests/definitions.rs"]
mod war_mage_definitions;
#[path = "../war-mage/tests/engine.rs"]
mod war_mage_engine;
#[path = "../warden/tests/definitions.rs"]
mod warden_definitions;
#[path = "../warden/tests/gear.rs"]
mod warden_gear;
#[path = "../warden/tests/rest.rs"]
mod warden_rest;
#[path = "../warden/tests/tame.rs"]
mod warden_tame;
#[path = "../warlock_weapon_enchants/tests/accretion_blade.rs"]
mod wwe_accretion_blade;
#[path = "../warlock_weapon_enchants/tests/athame.rs"]
mod wwe_athame;
#[path = "../warlock_weapon_enchants/tests/flametongue.rs"]
mod wwe_flametongue;
#[path = "../warlock_weapon_enchants/tests/grizzled_warlock.rs"]
mod wwe_grizzled_warlock;
#[path = "../warlock_weapon_enchants/tests/shining_strike.rs"]
mod wwe_shining_strike;
#[path = "../warlock_weapon_enchants/tests/shock_strike.rs"]
mod wwe_shock_strike;
#[path = "../warlock_weapon_enchants/tests/world.rs"]
mod wwe_world;
#[path = "../warlock_weapon_enchants/tests/wyrmtongue.rs"]
mod wwe_wyrmtongue;
