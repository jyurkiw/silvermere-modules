//! Every pack's tests, as modules of one test binary: each pack keeps its tests in its own
//! `tests/` folder, and a new test file goes in the list below.
//!
//! The tests use silvermere-lua's fixture worlds under the names its engine tests give
//! them (`crate::casting`, `crate::combat_flow`), so a test moves between the two
//! repositories unchanged.

mod support;

use silvermere_testkit::fixtures::casting;
use silvermere_testkit::fixtures::combat as combat_flow;

#[path = "../classes/armsman/tests/debug.rs"]
mod armsman_debug;
#[path = "../classes/armsman/tests/engine.rs"]
mod armsman_engine;
#[path = "../classes/armsman/tests/help.rs"]
mod armsman_help;
#[path = "../items/armsman_weapons/tests/definitions.rs"]
mod armsman_weapons_definitions;
#[path = "../book/tests/guards.rs"]
mod book_guards;
#[path = "../book/tests/random_area.rs"]
mod book_random_area;
#[path = "../book/tests/reference.rs"]
mod book_reference;
#[path = "../book/tests/world_event.rs"]
mod book_world_event;
#[path = "../systems/commons/tests/commons.rs"]
mod commons;
#[path = "../systems/commons/tests/combat.rs"]
mod commons_combat;
#[path = "../systems/commons/tests/lairs.rs"]
mod commons_lairs;
#[path = "../systems/commons/tests/monsters.rs"]
mod commons_monsters;
#[path = "../systems/commons/tests/powers.rs"]
mod commons_powers;
#[path = "../systems/commons/tests/races.rs"]
mod commons_races;
#[path = "../systems/commons/tests/rooms.rs"]
mod commons_rooms;
#[path = "../systems/commons/tests/spawns.rs"]
mod commons_spawns;
#[path = "../systems/commons/tests/walk.rs"]
mod commons_walk;
#[path = "../tools/debugger/tests/commands.rs"]
mod debugger_commands;
#[path = "../tools/debugger/tests/core.rs"]
mod debugger_core;
#[path = "../tools/debugger/tests/markers.rs"]
mod debugger_markers;
#[path = "../tools/debugger/tests/modes.rs"]
mod debugger_modes;
#[path = "../abilities/default_meditate/tests/rest.rs"]
mod default_meditate_rest;
#[path = "../systems/events/tests/events.rs"]
mod events;
#[path = "../systems/events/tests/bands.rs"]
mod events_bands;
#[path = "../tools/feedback/tests/feedback.rs"]
mod feedback;
#[path = "../races/half_dwarf/tests/race.rs"]
mod half_dwarf_race;
#[path = "../tools/help_format/tests/format.rs"]
mod help_format;
#[path = "../zones/high_fells/tests/events.rs"]
mod high_fells_events;
#[path = "../zones/high_fells/tests/mechanics.rs"]
mod high_fells_mechanics;
#[path = "../zones/high_fells/tests/story.rs"]
mod high_fells_story;
#[path = "../zones/high_fells/tests/zone.rs"]
mod high_fells_zone;
#[path = "../abilities/spells/invisibility/tests/spells.rs"]
mod invis_spells;
#[path = "../abilities/spells/invisibility/tests/world.rs"]
mod invis_world;
#[path = "../classes/kensei/tests/class.rs"]
mod kensei_class;
#[path = "../classes/kensei/tests/jutsu.rs"]
mod kensei_jutsu;
#[path = "../classes/kensei/tests/mongoose.rs"]
mod kensei_mongoose;
#[path = "../classes/kensei/tests/world.rs"]
mod kensei_world;
#[path = "../monsters/tests/packs.rs"]
mod monster_packs;
#[path = "../zones/newhaven_arena/tests/arena.rs"]
mod newhaven_arena;
#[path = "../zones/old_trade_road/tests/road.rs"]
mod old_trade_road;
#[path = "../zones/old_trade_road/tests/ambush.rs"]
mod old_trade_road_ambush;
#[path = "../zones/old_trade_road/tests/army_camp.rs"]
mod old_trade_road_army_camp;
#[path = "../zones/old_trade_road/tests/bull_yard.rs"]
mod old_trade_road_bull_yard;
#[path = "../zones/old_trade_road/tests/caravan.rs"]
mod old_trade_road_caravan;
#[path = "../zones/old_trade_road/tests/caravan_shop.rs"]
mod old_trade_road_caravan_shop;
#[path = "../zones/old_trade_road/tests/farm.rs"]
mod old_trade_road_farm;
#[path = "../zones/old_trade_road/tests/farmstead.rs"]
mod old_trade_road_farmstead;
#[path = "../zones/old_trade_road/tests/forde.rs"]
mod old_trade_road_forde;
#[path = "../zones/old_trade_road/tests/fourways.rs"]
mod old_trade_road_fourways;
#[path = "../zones/old_trade_road/tests/fourways_roads.rs"]
mod old_trade_road_fourways_roads;
#[path = "../zones/old_trade_road/tests/fourways_siege.rs"]
mod old_trade_road_fourways_siege;
#[path = "../zones/old_trade_road/tests/fourways_tower.rs"]
mod old_trade_road_fourways_tower;
#[path = "../zones/old_trade_road/tests/ghost.rs"]
mod old_trade_road_ghost;
#[path = "../zones/old_trade_road/tests/goatpath.rs"]
mod old_trade_road_goatpath;
#[path = "../zones/old_trade_road/tests/goatpath_quest.rs"]
mod old_trade_road_goatpath_quest;
#[path = "../zones/old_trade_road/tests/maze.rs"]
mod old_trade_road_maze;
#[path = "../zones/old_trade_road/tests/raid.rs"]
mod old_trade_road_raid;
#[path = "../zones/old_trade_road/tests/raid_city.rs"]
mod old_trade_road_raid_city;
#[path = "../zones/old_trade_road/tests/raid_message.rs"]
mod old_trade_road_raid_message;
#[path = "../zones/old_trade_road/tests/raid_spoils.rs"]
mod old_trade_road_raid_spoils;
#[path = "../zones/old_trade_road/tests/shrine.rs"]
mod old_trade_road_shrine;
#[path = "../zones/old_trade_road/tests/supplies.rs"]
mod old_trade_road_supplies;
#[path = "../zones/old_trade_road/tests/wagon.rs"]
mod old_trade_road_wagon;
#[path = "../systems/pets/tests/commands.rs"]
mod pets_commands;
#[path = "../systems/pets/tests/core.rs"]
mod pets_core;
#[path = "../systems/pets/tests/fighting.rs"]
mod pets_fighting;
#[path = "../systems/quest_tracker/tests/tracker.rs"]
mod quest_tracker;
#[path = "../systems/realm/tests/realm.rs"]
mod realm;
#[path = "../systems/realm/tests/together.rs"]
mod realm_together;
#[path = "../systems/realm/tests/zones.rs"]
mod realm_zones;
#[path = "../zones/red_valley/tests/events.rs"]
mod red_valley_events;
#[path = "../zones/red_valley/tests/mechanics.rs"]
mod red_valley_mechanics;
#[path = "../zones/red_valley/tests/stars.rs"]
mod red_valley_stars;
#[path = "../zones/red_valley/tests/story.rs"]
mod red_valley_story;
#[path = "../zones/red_valley/tests/zone.rs"]
mod red_valley_zone;
#[path = "../reference/tests.rs"]
mod reference;
#[path = "../reference/generate.rs"]
mod reference_generate;
#[path = "../systems/renew_buffs/tests/renew.rs"]
mod renew_buffs;
#[path = "../systems/rng_guard/tests/guard.rs"]
mod rng_guard;
#[path = "../tools/room_command/tests/room.rs"]
mod room_command_room;
#[path = "../zones/royal_city/tests/bosses.rs"]
mod royal_city_bosses;
#[path = "../zones/royal_city/tests/events.rs"]
mod royal_city_events;
#[path = "../zones/royal_city/tests/quests.rs"]
mod royal_city_quests;
#[path = "../zones/royal_city/tests/zone.rs"]
mod royal_city_zone;
#[path = "../zones/sallow_mere/tests/bosses.rs"]
mod sallow_mere_bosses;
#[path = "../zones/sallow_mere/tests/events.rs"]
mod sallow_mere_events;
#[path = "../zones/sallow_mere/tests/quests.rs"]
mod sallow_mere_quests;
#[path = "../zones/sallow_mere/tests/zone.rs"]
mod sallow_mere_zone;
#[path = "../classes/sohei/tests/definitions.rs"]
mod sohei_definitions;
#[path = "../classes/sohei/tests/forms.rs"]
mod sohei_forms;
#[path = "../classes/sohei/tests/rules.rs"]
mod sohei_rules;
#[path = "../classes/sohei/tests/world.rs"]
mod sohei_world;
#[path = "../classes/war_mage/tests/debug.rs"]
mod war_mage_debug;
#[path = "../classes/war_mage/tests/definitions.rs"]
mod war_mage_definitions;
#[path = "../classes/war_mage/tests/engine.rs"]
mod war_mage_engine;
#[path = "../classes/warden/tests/definitions.rs"]
mod warden_definitions;
#[path = "../classes/warden/tests/gear.rs"]
mod warden_gear;
#[path = "../classes/warden/tests/rest.rs"]
mod warden_rest;
#[path = "../classes/warden/tests/tame.rs"]
mod warden_tame;
#[path = "../zones/west_wood/tests/bosses.rs"]
mod west_wood_bosses;
#[path = "../zones/west_wood/tests/events.rs"]
mod west_wood_events;
#[path = "../zones/west_wood/tests/quests.rs"]
mod west_wood_quests;
#[path = "../zones/west_wood/tests/zone.rs"]
mod west_wood_zone;
#[path = "../zones/winter_march/tests/bosses.rs"]
mod winter_march_bosses;
#[path = "../zones/winter_march/tests/events.rs"]
mod winter_march_events;
#[path = "../zones/winter_march/tests/quests.rs"]
mod winter_march_quests;
#[path = "../zones/winter_march/tests/zone.rs"]
mod winter_march_zone;
#[path = "../abilities/spells/warlock_weapon_enchants/tests/accretion_blade.rs"]
mod wwe_accretion_blade;
#[path = "../abilities/spells/warlock_weapon_enchants/tests/athame.rs"]
mod wwe_athame;
#[path = "../abilities/spells/warlock_weapon_enchants/tests/flametongue.rs"]
mod wwe_flametongue;
#[path = "../abilities/spells/warlock_weapon_enchants/tests/grizzled_warlock.rs"]
mod wwe_grizzled_warlock;
#[path = "../abilities/spells/warlock_weapon_enchants/tests/shining_strike.rs"]
mod wwe_shining_strike;
#[path = "../abilities/spells/warlock_weapon_enchants/tests/shock_strike.rs"]
mod wwe_shock_strike;
#[path = "../abilities/spells/warlock_weapon_enchants/tests/world.rs"]
mod wwe_world;
#[path = "../abilities/spells/warlock_weapon_enchants/tests/wyrmtongue.rs"]
mod wwe_wyrmtongue;
