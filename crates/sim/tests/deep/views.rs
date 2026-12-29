use super::*;
use sim::game::view::{Viewer, item};

/// The dead of a fight in a tunnel show only to a player who sees that level (§10.6).
#[test]
fn a_death_in_a_tunnel_is_hidden_from_the_surface() {
    let mut m = plain();
    unit(&mut m, 0, UK::Worker, at(22, 20), F);
    m.world.map.at(at(20, 20)).mat[4] = OPEN;
    let foe = unit(&mut m, 1, UK::Worker, at(20, 20), 4);
    let open = unit(&mut m, 1, UK::Worker, at(24, 20), F);
    secs(&mut m, 1);
    let deaths = |m: &mut Match, u: u32, p: u8| {
        m.world.units.get_mut(&u).unwrap().hp = 0;
        let v = Viewer::new(p);
        (0..3).any(|_| {
            m.update();
            v.events(m).iter().any(|e| e.0[0] == 5 && e.0[2] == u as i32)
        })
    };
    assert!(!deaths(&mut m, foe, 0));
    assert!(deaths(&mut m, open, 0));
}

/// Goods that a player remembers stay on its map until it sees the place again, also when
/// somebody takes them, and a new view of the match still has them (§10.6, §15.2).
#[test]
fn remembered_goods_and_zones_stay_in_the_fog() {
    let mut m = plain();
    let c = at(30, 30);
    stand(&mut m, 1, BK::Center, at(36, 30), 1);
    m.world.drops.insert(c, [5, 0, 0, 0, 0]);
    let u = unit(&mut m, 0, UK::Worker, at(28, 30), F);
    secs(&mut m, 1);
    let has = |m: &Match| Viewer::new(0).items(m).contains_key(&(item::DROP, c));
    assert!(has(&m));
    let zone = (0..(W * W) as u32).find(|c| m.world.zone[*c as usize] == 1 && m.world.players[0].vis[*c as usize] != 0);
    let zone = zone.expect("a cell of the zone is in sight");
    m.world.units.get_mut(&u).unwrap().cell = at(4, 4);
    secs(&mut m, 1);
    m.world.drops.remove(&c);
    secs(&mut m, 1);
    assert!(has(&m), "the goods are out of sight");
    assert_eq!(m.world.players[0].zones[zone as usize], 1);
    m.world.units.get_mut(&u).unwrap().cell = at(28, 30);
    secs(&mut m, 1);
    assert!(!has(&m), "the place is in sight again");
}

/// §4.3, §10.6: a unit on top of a tower looks down from its edge: the tower does not hide the
/// enemies at its own foot, and they are shot.
#[test]
fn a_tower_sees_and_shoots_who_stands_at_its_foot() {
    let mut m = plain();
    let c = at(30, 30);
    let b = stand(&mut m, 0, BK::Tower, c, 4);
    let u = unit(&mut m, 0, UK::Soldier, at(26, 30), F);
    m.world.units.get_mut(&u).unwrap().n = [0, 0, 1];
    give(&mut m, 0, order::ENTER, b as i32, 1, u);
    secs(&mut m, 10);
    assert_eq!(m.world.blds[&b].garrison, u);
    let cells = m.world.blds[&b].cells.clone();
    let foot: Vec<u32> = m.world.grid.disc(c, 3).into_iter().filter(|q| !cells.contains(q)).collect();
    for q in &foot {
        assert_ne!(m.world.players[0].vis[*q as usize] >> 15, 0, "cell {} {}", q % 60, q / 60);
    }
    let foe = unit(&mut m, 1, UK::Soldier, foot[0], F);
    secs(&mut m, 60);
    assert!(!m.world.units.contains_key(&foe), "the enemy at the foot is shot");
}

/// §4.4, §4.5: when the unit in the top of a tower dies, a soldier from the lower levels takes
/// its place, and a worker does not.
#[test]
fn a_soldier_from_below_replaces_a_dead_garrison() {
    let mut m = plain();
    let b = stand(&mut m, 0, BK::Tower, at(30, 30), 4);
    let mut us = Vec::new();
    for (i, k) in [UK::Soldier, UK::Worker, UK::Soldier].into_iter().enumerate() {
        let u = unit(&mut m, 0, k, at(26, 28 + i as i32), F);
        give(&mut m, 0, order::ENTER, b as i32, i32::from(i == 0), u);
        us.push(u);
    }
    secs(&mut m, 10);
    assert_eq!(m.world.blds[&b].inside.len(), 3);
    for (dead, next) in [(us[0], us[2]), (us[2], 0)] {
        assert_eq!(m.world.blds[&b].garrison, dead);
        m.world.units.get_mut(&dead).unwrap().hp = 0;
        secs(&mut m, 1);
        assert_eq!(m.world.blds[&b].garrison, next);
    }
}
