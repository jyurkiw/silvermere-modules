//! Each pack of monsters by itself: another zone can use it without the one its monsters are from.

use crate::realm_zones::Zones;
use silvermere_engine::lua;
use silvermere_types::enums::MonsterType;

fn alone(pack: &str) {
    // it doesn't load if anything they drop, cast or call for isn't here
    let z = Zones::load(&[pack]);
    assert!(!z.defs.monsters.is_empty(), "{pack} has no monsters");
    assert!(z.defs.rooms.is_empty(), "{pack} changes the world");
    for m in &z.defs.monsters {
        assert_ne!(
            m.montype,
            MonsterType::Npc,
            "{pack}: somebody to ask is the zone's: {}",
            m.name
        );
        assert_eq!(m.regenhrs, 0, "{pack}: a boss is the zone's: {}", m.name);
    }
    lua::stop();
}

#[test]
fn monster_packs_need_no_zone() {
    let dir = std::path::Path::new(env!("CARGO_MANIFEST_DIR")).join("monsters");
    let mut packs: Vec<String> = std::fs::read_dir(dir)
        .unwrap()
        .flatten()
        .filter(|e| e.path().join("pack.toml").exists())
        .map(|e| e.file_name().to_string_lossy().into_owned())
        .collect();
    packs.sort();
    assert!(packs.len() >= 7, "{packs:?}");
    for p in packs {
        alone(&p);
    }
}
