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
