use super::*;

/// §6.5: workers dig out the ground under a tower, below its roof, and it sinks. The order to dig
/// left out every cell on which a structure stands.
#[test]
fn workers_undermine_a_tower() {
    let mut m = plain();
    let c = at(30, 30);
    let t = stand(&mut m, 1, BK::Tower, c, 2);
    let w = &mut m.world;
    let (zone, _) = w.support_zone(&w.blds[&t].cells.clone());
    assert_eq!(zone.len(), 14);
    // A layer at level index 3, below the roof of 2 levels, with a gallery that leads to it.
    let mut a = vec![0, 0, -1, zone.len() as i32];
    a.extend(zone.iter().flat_map(|z| [*z as i32, 1 << 3]));
    gallery(&mut m, 33, 38);
    for i in 0..8 {
        a.push(unit(&mut m, 0, UK::Worker, at(44 + i % 4, 28 + i / 4), F) as i32);
    }
    let (base, max) = (m.world.blds[&t].base, m.world.blds[&t].max);
    act(&mut m, 0, op::JOB, &a);
    for _ in 0..600 {
        secs(&mut m, 1);
        if m.world.blds[&t].base < base {
            break;
        }
    }
    let b = &m.world.blds[&t];
    assert_eq!(b.base, base - 1, "the tower sank by the layer");
    assert_eq!(b.hp, max - max / 7);
}

/// §6.2: the prism on which a structure stands cannot be dug, nor the ground above a floor with it.
#[test]
fn the_prism_under_a_structure_stays() {
    let mut m = plain();
    let c = at(30, 30);
    stand(&mut m, 1, BK::Granary, c, 1);
    assert_eq!(m.world.diggable(c), (1 << (F - 1)) - 1);
    assert_eq!(m.world.diggable(at(20, 20)), 0x7FFF);
}

/// Digs a closed gallery from x to `to` at level index 3 with a mouth at `to`.
fn gallery(m: &mut Match, x: i32, to: i32) {
    for i in x..=to {
        m.world.map.at(at(i, 30)).mat[3] = OPEN;
    }
    // A stairway from the end up to the surface, between sides of stone that do not slide in.
    for i in to - 1..=to + 5 {
        for y in [29, 31] {
            (3..8).for_each(|l| m.world.map.at(at(i, y)).mat[l] = STONE);
        }
    }
    for (k, i) in (to + 1..=to + 4).enumerate() {
        for l in 4 + k..LEVELS {
            m.world.map.at(at(i, 30)).mat[l] = OPEN;
        }
    }
    m.world.map.at(at(to, 30)).mat[4] = OPEN;
}

/// §7.6: a unit under water drops its order and goes to air by itself.
#[test]
fn a_flooded_unit_goes_to_air() {
    let mut m = plain();
    gallery(&mut m, 20, 30);
    let u = unit(&mut m, 0, UK::Soldier, at(22, 30), 3);
    let far = unit(&mut m, 0, UK::Worker, at(21, 30), 3);
    secs(&mut m, 1);
    for i in 20..=30 {
        m.world.map.at(at(i, 30)).water = 1 << 3;
    }
    give(&mut m, 0, order::HOLD, 0, 0, u);
    m.update();
    m.update();
    assert_eq!(m.world.units[&u].order, Order::None);
    secs(&mut m, 6);
    for id in [u, far] {
        let x = &m.world.units[&id];
        assert!(!m.world.drowned(x.cell, i32::from(x.f)), "it is in air at {} floor {}", x.cell % 60, x.f);
        assert_eq!(x.hp, x.max, "it was out before the 7 seconds ended");
    }
}

/// §18.9: soil that slides into the volume of a dig is dug out again, so that the mouth of a tunnel
/// stays open.
#[test]
fn a_tunnel_dug_from_the_surface_is_open_at_its_end() {
    let mut m = plain();
    // The tunnel tool: 2 levels high, 1 level down for each cell.
    let mut a = vec![0, 0, -1, 0];
    for i in 0..12 {
        let f = (F - i).max(2);
        let g = (F - i - 1).max(2);
        let mask = (g..(g + 2 + f - g).min(F)).fold(0, |m, l| m | 1 << l);
        a.extend([at(20 + i, 30) as i32, mask]);
    }
    a[3] = 12;
    for i in 0..4 {
        a.push(unit(&mut m, 0, UK::Worker, at(16, 28 + i), F) as i32);
    }
    act(&mut m, 0, op::JOB, &a);
    for _ in 0..90 {
        secs(&mut m, 10);
        if m.world.jobs.is_empty() {
            break;
        }
    }
    assert!(m.world.jobs.is_empty(), "the tunnel is finished");
    let s = unit(&mut m, 0, UK::Soldier, at(15, 30), F);
    let goal = node(at(31, 30), 2);
    give(&mut m, 0, order::MOVE, goal as i32, 0, s);
    secs(&mut m, 25);
    assert_eq!(m.world.units[&s].node(), goal);
}

/// §6.1: dug soil leaves a tunnel through its mouth. A worker under the pile site put the soil on
/// the surface above its head.
#[test]
fn soil_leaves_a_tunnel_through_its_mouth() {
    let mut m = plain();
    gallery(&mut m, 20, 30);
    let u = unit(&mut m, 0, UK::Worker, at(20, 30), 3);
    let pile = at(20, 30);
    act(&mut m, 0, op::JOB, &[0, 0, pile as i32, 1, at(19, 30) as i32, 1 << 3, u as i32]);
    for _ in 0..200 {
        m.update();
        if m.world.units[&u].carry.is_some() {
            break;
        }
    }
    assert!(m.world.units[&u].carry.is_some());
    secs(&mut m, 2);
    assert_eq!(m.world.map.get(pile).top(), F, "the soil is still on its way");
    secs(&mut m, 25);
    assert_eq!(m.world.map.get(pile).top(), F + 1);
}

/// §7.5: a bed dries from its banks inward, the centre 90 s after it drained.
#[test]
fn mud_dries_from_the_banks() {
    let mut m = plain();
    let mid = at(30, 30);
    let bed = m.world.grid.disc(mid, 2);
    for c in &bed {
        m.world.map.at(*c).mat[7] = OPEN;
        m.world.wetten(*c, 7);
        m.world.drain(*c, 7);
    }
    let rim = bed[bed.len() - 1];
    let next = bed[1];
    let mud = |m: &Match, c: u32| m.world.map.get(c).mud > 0;
    secs(&mut m, 28);
    assert!(mud(&m, rim) && mud(&m, next) && mud(&m, mid));
    secs(&mut m, 4);
    assert!(!mud(&m, rim) && mud(&m, next));
    secs(&mut m, 30);
    assert!(!mud(&m, next) && mud(&m, mid));
    secs(&mut m, 30);
    assert!(!mud(&m, mid));
}

/// §6.3: soil put on a cell with a building goes beside it; a pile that rises above the roof
/// slides onto the building and destroys it.
#[test]
fn only_sliding_soil_covers_a_building() {
    let mut m = plain();
    let c = at(30, 30);
    let b = stand(&mut m, 1, BK::Granary, c, 1);
    m.world.put_soil(c, 0, 0);
    assert!(m.world.blds.contains_key(&b));
    for _ in 0..80 {
        m.world.put_soil(at(32, 30), 0, 0);
        m.world.settle();
    }
    assert!(!m.world.blds.contains_key(&b), "the pile covers the building");
}

/// §6.2: without timber no tunnel is dug, and the player is told why.
#[test]
fn a_tunnel_needs_timber() {
    let mut m = plain();
    gallery(&mut m, 20, 30);
    m.world.players[0].stock[TIMBER] = 0;
    let u = unit(&mut m, 0, UK::Worker, at(20, 30), 3);
    act(&mut m, 0, op::JOB, &[0, 0, -1, 1, at(19, 30) as i32, 1 << 3, u as i32]);
    let mut told = false;
    for _ in 0..15 * TPS {
        m.update();
        told |= m.world.events.iter().any(|e| matches!(e, Event::Note(0, t) if t.contains("timber")));
    }
    assert!(told);
    assert!(m.world.map.get(at(19, 30)).solid(3));
}

/// §6.6: a building in dug space stands under 2 levels of soil, also after somebody digs beside it.
#[test]
fn a_building_in_dug_space_stands() {
    let mut m = plain();
    let c = at(30, 30);
    for q in m.world.grid.disc(c, 1) {
        for l in 2..5 {
            m.world.map.at(q).mat[l] = OPEN;
        }
    }
    let b = m.world.place(0, BK::Mine, c, 0, 1, 0, Some(2), 0).expect("dug space");
    m.world.build_on(b, 1_000_000);
    secs(&mut m, 2);
    m.world.put_soil(c, 0, 0);
    secs(&mut m, 2);
    assert!(m.world.blds.contains_key(&b));
    assert_eq!(m.world.map.get(c).top(), F + 1);
}

/// §7.1: a spring that ran empty goes on giving water, and each spring gives its own share.
#[test]
fn every_spring_gives_its_own_water() {
    let mut m = plain();
    // Two pools of 7 cells, each beside a pit that is deeper than its pool.
    let pools = [at(20, 15), at(40, 45)];
    for (i, c) in pools.into_iter().enumerate() {
        for q in m.world.grid.disc(c, 1) {
            m.world.map.at(q).mat[7] = OPEN;
            m.world.map.at(q).mat[6] = OPEN;
            m.world.map.at(q).water = 1 << 6;
            m.world.springs.push((q, i as u8));
        }
        for q in m.world.grid.disc(c + 3, 1) {
            for l in 3..15 {
                m.world.map.at(q).mat[l] = OPEN;
            }
        }
        m.world.map.at(c + 3).water = 0;
    }
    m.world.springs.sort_unstable();
    m.world.slide.clear();
    let wet = |m: &Match, c: u32| -> u32 {
        m.world.grid.disc(c, 6).iter().map(|q| m.world.map.get(*q).water.count_ones()).sum()
    };
    let start = wet(&m, pools[0]);
    m.world.water_on = true;
    secs(&mut m, 100);
    let gain = pools.map(|c| wet(&m, c) - start);
    // 7 cells of 0.02 prisms a second give 14 prisms in 100 seconds.
    for g in gain {
        assert!((13..=15).contains(&g), "{gain:?}");
    }
}

/// §10.6: an empty building in its zone sees 5 cells around it.
#[test]
fn an_empty_building_sees_its_surroundings() {
    let mut m = plain();
    let c = at(30, 30);
    stand(&mut m, 0, BK::Center, c, 1);
    secs(&mut m, 2);
    for q in m.world.grid.disc(c, 5) {
        assert_ne!(m.world.players[0].vis[q as usize] >> 15, 0, "cell {} {}", q % 60, q / 60);
    }
}

/// §10.6: an observer in a tunnel mouth does not see through a wall.
#[test]
fn a_wall_hides_from_a_tunnel_mouth() {
    let mut m = plain();
    m.world.map.at(at(20, 30)).mat[9] = STONE;
    for y in 20..40 {
        stand(&mut m, 1, BK::Wall, at(23, y), 4);
    }
    unit(&mut m, 0, UK::Spy, at(20, 30), F);
    secs(&mut m, 2);
    let see = |x: i32| m.world.players[0].vis[at(x, 30) as usize] >> 15;
    assert_eq!((see(22), see(23), see(24), see(26)), (1, 1, 0, 0));
}

/// §10.5: a unit that arrives where soil was put down during its step stands on the soil.
#[test]
fn a_unit_does_not_arrive_inside_the_ground() {
    let mut m = plain();
    let u = unit(&mut m, 0, UK::Soldier, at(20, 20), F);
    let goal = m.world.surface(at(25, 20)) as i32;
    give(&mut m, 0, order::MOVE, goal, 0, u);
    for _ in 0..4 {
        m.update();
    }
    let (c, _) = m.world.units[&u].next.expect("a step is under way");
    m.world.put_soil(c, 0, 0);
    while m.world.units[&u].cell != c {
        m.update();
    }
    let x = &m.world.units[&u];
    assert_eq!(i32::from(x.f), m.world.map.get(c).top());
}

/// §7.1: soil that is put into water displaces it, and no water is lost.
#[test]
fn soil_displaces_water() {
    let mut m = plain();
    let c = at(30, 30);
    for q in m.world.grid.disc(c, 2) {
        for l in 5..8 {
            m.world.map.at(q).mat[l] = OPEN;
        }
        m.world.map.at(q).water = 1 << 5;
    }
    let wet = |m: &Match| (0..(W * W) as u32).map(|c| m.world.map.get(c).water.count_ones()).sum::<u32>();
    assert_eq!(wet(&m), 19);
    m.world.put_soil(c, 0, 0);
    assert_eq!(wet(&m), 19);
    assert!(!m.world.map.get(c).wet(5));
}

/// §11.2: the soil of the spaces that a combining center keeps for its barracks does not slide
/// into a pit beside it, so the spaces stay open.
#[test]
fn a_space_for_a_barracks_does_not_slide_into_a_pit() {
    let mut m = plain();
    let c = at(30, 30);
    let b = stand(&mut m, 0, BK::Combining, c, 1);
    let spaces = |m: &Match| m.world.open_plots(&m.world.blds[&b]).iter().map(|p| p.cell).collect::<Vec<_>>();
    let before = spaces(&m);
    assert_eq!(before.len(), 6);
    let mut kept: Vec<u32> = before.iter().flat_map(|q| m.world.grid.disc(*q, 1)).collect();
    kept.extend(m.world.open_plots(&m.world.blds[&b]).iter().map(|p| p.lane));
    for q in m.world.grid.disc(c, 7) {
        if !kept.contains(&q) && m.world.map.get(q).bld == 0 {
            for _ in 0..3 {
                let top = m.world.map.get(q).top();
                m.world.take_prism(q, top - 1);
            }
        }
    }
    secs(&mut m, 5);
    assert_eq!(spaces(&m), before);
}
