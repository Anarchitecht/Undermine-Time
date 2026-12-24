use super::*;

fn spy(m: &mut Match, p: u8, c: u32, level: u8) -> u32 {
    let u = unit(m, p, UK::Spy, c, F);
    m.world.units.get_mut(&u).unwrap().level = level;
    u
}

/// A malformed node in the order to phase ended the program.
#[test]
fn malformed_commands_do_no_harm() {
    let mut m = plain();
    let u = spy(&mut m, 0, at(20, 20), 4);
    give(&mut m, 0, order::PHASE, -2, 0, u);
    act(&mut m, 0, op::JOB, &[0, 0, -1, i32::MAX]);
    act(&mut m, 0, op::CHARGE, &[u as i32, 0, 0, -1, 0, i32::MAX]);
    m.update();
    m.update();
    assert!(m.world.jobs.is_empty() && m.world.charges.is_empty());
}

/// A unit that is named several times in one command counts once.
#[test]
fn a_soldier_does_not_merge_with_itself() {
    let mut m = plain();
    let u = unit(&mut m, 0, UK::Soldier, at(20, 20), F) as i32;
    act(&mut m, 0, op::MERGE, &[u; 6]);
    secs(&mut m, 90);
    assert_eq!(m.world.units.values().map(Unit::soldiers).sum::<i32>(), 1);
}

/// §12.5: a building that its owner converts back stays with the owner, and one that a third
/// player converts returns to the owner.
#[test]
fn a_converted_building_returns_to_its_first_owner() {
    let mut m = plain();
    stand(&mut m, 0, BK::TimeTower, at(10, 10), 1);
    stand(&mut m, 1, BK::TimeTower, at(50, 50), 1);
    let b = stand(&mut m, 0, BK::Mine, at(30, 30), 1);
    let foe = spy(&mut m, 1, at(32, 30), 4);
    give(&mut m, 1, order::CONVERT_BLD, b as i32, 100, foe);
    secs(&mut m, 42);
    assert_eq!(m.world.blds[&b].owner, 1);
    assert_eq!(m.world.blds[&b].back.unwrap().0, 0);
    m.world.units.remove(&foe);
    let own = spy(&mut m, 0, at(28, 30), 4);
    give(&mut m, 0, order::CONVERT_BLD, b as i32, 5, own);
    secs(&mut m, 42);
    assert_eq!(m.world.blds[&b].owner, 0);
    secs(&mut m, 60);
    assert_eq!(m.world.blds[&b].owner, 0, "it stays with its owner");
}

/// §12.2: the first second in each solid costs 1 crystal, and a spy with 1 crystal cannot phase.
#[test]
fn phasing_costs_from_the_first_second() {
    let mut m = plain();
    stand(&mut m, 0, BK::TimeTower, at(10, 10), 1);
    for y in 25..35 {
        stand(&mut m, 1, BK::Wall, at(30, y), 5);
        stand(&mut m, 1, BK::Wall, at(33, y), 5);
    }
    let weak = spy(&mut m, 0, at(28, 28), 1);
    let able = spy(&mut m, 0, at(28, 30), 2);
    let had = m.world.players[0].stock[CRYSTALS];
    let goal = m.world.surface(at(36, 30)) as i32;
    give(&mut m, 0, order::PHASE, goal, 0, weak);
    give(&mut m, 0, order::PHASE, goal, 0, able);
    secs(&mut m, 8);
    assert_eq!(m.world.units[&weak].cell, at(28, 28));
    assert_eq!(m.world.units[&able].cell, at(36, 30));
    assert_eq!(had - m.world.players[0].stock[CRYSTALS], 2, "1 crystal for each of the 2 walls");
}

/// §12.2: a spy that gets another order inside the ground comes out on top of it.
#[test]
fn a_spy_does_not_stay_in_the_ground() {
    let mut m = plain();
    stand(&mut m, 0, BK::TimeTower, at(10, 10), 1);
    let u = spy(&mut m, 0, at(20, 20), 2);
    give(&mut m, 0, order::PHASE, node(at(30, 20), 3) as i32, 0, u);
    secs(&mut m, 3);
    assert!(i32::from(m.world.units[&u].f) < F);
    give(&mut m, 0, order::STOP, 0, 0, u);
    secs(&mut m, 1);
    assert_eq!(i32::from(m.world.units[&u].f), F);
}

/// A spy that phases out of a tower is no longer inside it.
#[test]
fn a_spy_leaves_a_tower_when_it_phases() {
    let mut m = plain();
    let t = stand(&mut m, 0, BK::Tower, at(30, 30), 3);
    stand(&mut m, 0, BK::TimeTower, at(10, 10), 1);
    let u = spy(&mut m, 0, at(29, 30), 2);
    give(&mut m, 0, order::ENTER, t as i32, 0, u);
    secs(&mut m, 3);
    assert_eq!(m.world.units[&u].inside, t);
    let goal = m.world.surface(at(36, 30)) as i32;
    give(&mut m, 0, order::PHASE, goal, 0, u);
    secs(&mut m, 6);
    let x = &m.world.units[&u];
    assert_eq!((x.inside, x.cell), (0, at(36, 30)));
}

/// §12.2: a spy enters an enemy tower as a worker would. Its owner sees the units inside, and the
/// enemy sees one more worker.
#[test]
fn a_spy_looks_into_an_enemy_tower() {
    let mut m = plain();
    let t = stand(&mut m, 1, BK::Tower, at(30, 30), 3);
    let man = unit(&mut m, 1, UK::Soldier, at(33, 30), F);
    give(&mut m, 1, order::ENTER, t as i32, 0, man);
    secs(&mut m, 4);
    assert_eq!(m.world.units[&man].inside, t);
    assert!(!m.world.sees(0, &m.world.units[&man]));
    let u = spy(&mut m, 0, at(27, 30), 0);
    give(&mut m, 0, order::ENTER, t as i32, 0, u);
    secs(&mut m, 4);
    assert_eq!(m.world.units[&u].inside, t);
    assert!(m.world.sees(0, &m.world.units[&man]));
    assert!(m.world.sees(1, &m.world.units[&u]) && m.world.fooled(1, &m.world.units[&u]));
    give(&mut m, 0, order::LEAVE, 0, 0, u);
    m.update();
    m.update();
    assert_eq!(i32::from(m.world.units[&u].f), F, "it comes out beside the tower");
}

/// §12.5: spies that stay inside a converted building block a conversion by as few spies, and
/// die when more of them succeed.
#[test]
fn spies_inside_hold_a_converted_building() {
    let mut m = plain();
    stand(&mut m, 0, BK::TimeTower, at(10, 10), 1);
    stand(&mut m, 1, BK::TimeTower, at(50, 50), 1);
    let b = stand(&mut m, 1, BK::Mine, at(30, 30), 1);
    let u = spy(&mut m, 0, at(32, 30), 1);
    give(&mut m, 0, order::CONVERT_BLD, b as i32, 300, u);
    secs(&mut m, 42);
    assert_eq!(m.world.blds[&b].owner, 0);
    act(&mut m, 0, op::DEMOLISH, &[b as i32]);
    give(&mut m, 0, order::ENTER, b as i32, 0, u);
    secs(&mut m, 3);
    assert_eq!(m.world.units[&u].inside, b, "a building on loan cannot be demolished");
    let one = spy(&mut m, 1, at(28, 30), 1);
    give(&mut m, 1, order::CONVERT_BLD, b as i32, 5, one);
    secs(&mut m, 42);
    assert_eq!(m.world.blds[&b].owner, 0);
    m.world.units.get_mut(&one).unwrap().spies = 2;
    give(&mut m, 1, order::CONVERT_BLD, b as i32, 5, one);
    secs(&mut m, 42);
    assert_eq!(m.world.blds[&b].owner, 1);
    assert!(!m.world.units.contains_key(&u));
}

/// §12.2: without a time tower a spy has no crystals for its abilities.
#[test]
fn spies_draw_crystals_from_a_time_tower() {
    let mut m = plain();
    let c = stand(&mut m, 0, BK::Combining, at(20, 20), 1);
    m.world.blds.get_mut(&c).unwrap().uni = true;
    let u = spy(&mut m, 0, at(30, 30), 1);
    act(&mut m, 0, op::FLAG, &[0, 1, u as i32]);
    act(&mut m, 0, op::PRODUCE, &[c as i32, 2, 2, 0, 0, 1]);
    secs(&mut m, 2);
    assert!(!m.world.units[&u].cloak);
    assert!(m.world.blds[&c].queue.is_empty());
    stand(&mut m, 0, BK::TimeTower, at(10, 10), 1);
    act(&mut m, 0, op::FLAG, &[0, 1, u as i32]);
    act(&mut m, 0, op::PRODUCE, &[c as i32, 2, 2, 0, 0, 1]);
    secs(&mut m, 2);
    assert!(m.world.units[&u].cloak);
    assert_eq!(m.world.blds[&c].queue.len(), 1);
}

/// §5.5, §12.2: an automatic gate opens for a disguised spy, and not for one that is recognised.
#[test]
fn a_disguised_spy_passes_a_gate() {
    let mut m = plain();
    let c = at(30, 30);
    let g = stand(&mut m, 1, BK::Gate, c, 1);
    let u = spy(&mut m, 0, at(28, 30), 0);
    let b = &m.world.blds[&g];
    assert!(m.world.can_open(b, &m.world.units[&u].body()));
    assert!(!m.world.can_open(b, &unit_body(0)));
    m.world.units.get_mut(&u).unwrap().known = 1 << 1;
    assert!(!m.world.can_open(&m.world.blds[&g], &m.world.units[&u].body()));
}

fn unit_body(p: u8) -> sim::game::path::Body {
    let mut m = plain();
    let u = unit(&mut m, p, UK::Soldier, at(5, 5), F);
    m.world.units[&u].body()
}

/// §12.4: the soil of a blast lands on the cells of the rings around the footprint.
#[test]
fn a_blast_throws_its_soil_around() {
    let mut m = plain();
    let u = spy(&mut m, 0, at(20, 30), 0);
    let mut a = vec![u as i32, 0, 0, -1, 0, 9];
    for y in 29..32 {
        for x in 24..27 {
            a.extend([at(x, y) as i32, 1 << 7]);
        }
    }
    act(&mut m, 0, op::CHARGE, &a);
    let soil = |m: &Match| (0..(W * W) as u32).map(|c| m.world.map.get(c).top()).sum::<i32>();
    let before = soil(&m);
    for _ in 0..20 * TPS {
        m.update();
        if m.world.map.get(at(25, 30)).top() < F {
            break;
        }
    }
    assert_eq!(m.world.map.get(at(25, 30)).top(), F - 1);
    assert_eq!(soil(&m), before, "no soil is lost");
    let up = (0..(W * W) as u32).filter(|c| m.world.map.get(*c).top() > F).collect::<Vec<_>>();
    // What lands beside the hole may slide back into it.
    assert!(!up.is_empty() && up.iter().all(|c| m.world.grid.dist(*c, at(25, 30)) <= 3));
}

/// §7.8: a spy opens a sluice in the zone of its owner, and none is converted.
#[test]
fn a_spy_opens_a_sluice() {
    let mut m = plain();
    stand(&mut m, 1, BK::Center, at(30, 26), 1);
    for x in 25..36 {
        m.world.map.at(at(x, 30)).mat[7] = OPEN;
    }
    let s = stand(&mut m, 1, BK::Sluice, at(30, 30), 1);
    m.world.zones();
    let u = spy(&mut m, 0, at(30, 32), 1);
    give(&mut m, 0, order::CONVERT_BLD, s as i32, 5, u);
    secs(&mut m, 2);
    assert_eq!(m.world.units[&u].order, Order::None);
    give(&mut m, 0, order::TOGGLE, s as i32, 0, u);
    secs(&mut m, 3);
    assert_eq!(m.world.blds[&s].mode, 1);
    m.world.units.get_mut(&u).unwrap().known = 1 << 1;
    give(&mut m, 0, order::TOGGLE, s as i32, 0, u);
    secs(&mut m, 3);
    assert_eq!(m.world.blds[&s].mode, 1, "a recognised spy cannot work it");
}

/// §12.2: the entry that the enemy gets for a disguised spy is as long as that of its own worker.
#[test]
fn the_entry_of_a_spy_looks_like_that_of_a_worker() {
    use sim::game::view::{Viewer, item};
    let mut m = plain();
    stand(&mut m, 1, BK::Center, at(30, 30), 1);
    let own = unit(&mut m, 1, UK::Worker, at(34, 30), F);
    let foe = spy(&mut m, 0, at(34, 32), 3);
    m.world.units.get_mut(&foe).unwrap().spies = 2;
    m.world.units.get_mut(&foe).unwrap().max = 200 * HP;
    m.world.units.get_mut(&foe).unwrap().hp = 200 * HP;
    for u in [own, foe] {
        m.world.units.get_mut(&u).unwrap().free_since = u32::MAX - 1000;
    }
    secs(&mut m, 1);
    let v = Viewer::new(1);
    let list = v.items(&m);
    let get = |u: u32| list[&(item::UNIT, u)].clone();
    let (a, mut b) = (get(own), get(foe));
    assert_eq!(a.len(), b.len());
    b[6] = a[6];
    assert_eq!(a, b);
}

/// §12.2: with enemy control on, the enemy gives the spy the orders of a worker and no others.
#[test]
fn the_enemy_cannot_use_the_abilities_of_a_spy() {
    let mut m = plain();
    stand(&mut m, 0, BK::TimeTower, at(10, 10), 1);
    stand(&mut m, 1, BK::Center, at(30, 30), 1);
    let u = spy(&mut m, 0, at(34, 30), 4);
    act(&mut m, 0, op::FLAG, &[1, 1, u as i32]);
    secs(&mut m, 1);
    let had = m.world.players[0].stock[CRYSTALS];
    act(&mut m, 1, op::CHARGE, &[u as i32, 0, 0, -1, 0, 1, at(40, 30) as i32, 1 << 7]);
    act(&mut m, 1, op::STASIS, &[u as i32, at(40, 30) as i32, 1, 5, 0]);
    let goal = m.world.surface(at(40, 34)) as i32;
    give(&mut m, 1, order::PHASE, goal, 0, u);
    secs(&mut m, 4);
    assert!(m.world.charges.is_empty());
    assert_eq!(m.world.players[0].stock[CRYSTALS], had);
    assert_eq!(m.world.units[&u].cell, at(34, 30));
    give(&mut m, 1, order::MOVE, goal, 0, u);
    secs(&mut m, 8);
    assert_eq!(m.world.units[&u].cell, at(40, 34));
}
