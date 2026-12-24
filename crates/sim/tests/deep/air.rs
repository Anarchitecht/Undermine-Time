use super::*;

/// §13.5: a glider that hits a tower while it is over a wall falls onto the wall's top.
#[test]
fn a_glider_over_a_wall_falls_onto_it() {
    let mut m = plain();
    stand(&mut m, 1, BK::Wall, at(30, 30), 3);
    stand(&mut m, 1, BK::Tower, at(31, 30), 8);
    let u = unit(&mut m, 0, UK::Soldier, at(25, 30), F);
    m.world.take_off(u, at(25, 30), F + 5, 0, 1);
    secs(&mut m, 3);
    let x = &m.world.units[&u];
    assert_eq!((x.cell, x.f), (at(30, 30), ROOF));
    assert_eq!(x.hp, x.max - x.max / 100 * 10, "a fall of 2 levels");
}

/// §15.8: a second short rewind does not take the time worms away.
#[test]
fn a_short_rewind_does_not_end_the_worms() {
    let mut m = plain();
    let t = stand(&mut m, 0, BK::TimeTower, at(20, 20), 1);
    m.world.blds.get_mut(&t).unwrap().crystals = 5000;
    // The world of the test is younger than the snapshot of the start; a new one is made first.
    secs(&mut m, 11);
    for n in [301, 3] {
        act(&mut m, 0, op::REWIND, &[n]);
        m.update();
        while m.replay.is_some() {
            m.update();
        }
        secs(&mut m, 4);
    }
    assert!(!m.world.worms.is_empty() || !m.world.portals.is_empty());
}

/// §15.8: the worms come out of one wormhole and crawl far over the map.
#[test]
fn worms_come_out_of_one_wormhole() {
    let mut m = plain();
    m.world.tear();
    let c = m.world.worms[0].cell;
    assert!(m.world.worms.iter().all(|w| w.cell == c));
    secs(&mut m, 25);
    let far = m.world.portals.iter().map(|p| m.world.grid.dist(p.cell, c)).max().unwrap();
    assert!(far > 20, "{far}");
}

/// §15.8: a portal under a building sends the unit beside it, and a unit in a tunnel under a
/// portal stays where it is.
#[test]
fn portals_lead_to_places_to_stand() {
    let mut m = plain();
    stand(&mut m, 0, BK::Mine, at(40, 40), 1);
    m.world.map.at(at(20, 20)).mat[4] = OPEN;
    let deep = unit(&mut m, 0, UK::Worker, at(20, 20), 4);
    let u = unit(&mut m, 0, UK::Soldier, at(20, 20), F);
    m.world.portals = [at(20, 20), at(40, 40)].map(|cell| Portal { cell, opened: 0 }).to_vec();
    m.update();
    assert_eq!(m.world.units[&deep].cell, at(20, 20));
    let x = &m.world.units[&u];
    assert_eq!(m.world.grid.dist(x.cell, at(40, 40)), 2);
    assert_eq!(i32::from(x.f), F);
}

/// §13.11: a raider on the top of an enemy tower fights its garrison and then holds the tower;
/// the people of the former owner leave it.
#[test]
fn a_raider_takes_a_tower() {
    let mut m = plain();
    let t = stand(&mut m, 1, BK::Tower, at(30, 30), 4);
    let (top, low) = (unit(&mut m, 1, UK::Soldier, at(30, 30), F), unit(&mut m, 1, UK::Worker, at(30, 30), F));
    m.world.units.get_mut(&top).unwrap().hp = 10 * HP;
    m.world.enter(top, t, true);
    m.world.enter(low, t, false);
    let u = m.world.new_unit(0, UK::Soldier, [2, 2, 2], at(30, 30), ROOF);
    give(&mut m, 0, order::ENTER, t as i32, 1, u);
    secs(&mut m, 6);
    let b = &m.world.blds[&t];
    assert_eq!((b.owner, b.garrison), (0, u));
    assert!(!m.world.units.contains_key(&top));
    assert!(m.world.units.get(&low).is_none_or(|u| u.inside == 0));
}

/// §15.7: all crystals in the ruins of a time tower are mined in the time that building one takes.
#[test]
fn ruins_are_mined_in_the_time_of_a_time_tower() {
    let mut m = plain();
    stand(&mut m, 0, BK::Center, at(20, 30), 1);
    let t = stand(&mut m, 1, BK::TimeTower, at(30, 30), 1);
    m.world.blds.get_mut(&t).unwrap().crystals = 250;
    m.world.destroy(t);
    let r = *m.world.ruins.keys().next().unwrap();
    assert_eq!(m.world.ruins[&r].goods[CRYSTALS], 300);
    let us: Vec<u32> = (0..10).map(|i| unit(&mut m, 0, UK::Worker, at(24 + i % 2, 26 + i), F)).collect();
    m.world.players[0].stock[CRYSTALS] = 0;
    for u in us {
        give(&mut m, 0, order::RUIN, r as i32, 0, u);
    }
    secs(&mut m, 40);
    let left = m.world.ruins.get(&r).map_or(0, |r| r.goods[CRYSTALS]);
    assert!(left <= 60, "{left} crystals are left");
}
