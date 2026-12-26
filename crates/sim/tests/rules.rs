//! Tests of single rules of the GDD, sections 4 to 10, on a flat map without anything on it.
use sim::game::cmd::{Command, op, order};
use sim::game::{Seat, Setup, play::*, tune::*, world::*};

/// The floor on the ground of the flat map.
const G: u8 = 8;

/// A flat map for two players at war. Player 0 has a city center far away in a corner.
fn arena() -> Match {
    let seats = (0..2).map(|i| Seat { name: format!("P{i}"), ai: 0, team: 0 }).collect();
    let mut m = Match::new(&Setup { number: 1, w: 64, h: 64, spring: 1, speed: 10, seats });
    let w = &mut m.world;
    for c in 0..w.grid.len() as u32 {
        *w.map.at(c) = Column::ground(i32::from(G));
    }
    w.units.clear();
    w.springs.clear();
    w.lodes.clear();
    for p in 0..2u8 {
        let c = if p == 0 { at(w, 5, 5) } else { at(w, 58, 58) };
        w.players[p as usize].landed = true;
        w.players[p as usize].tech = (1 << 41) - 1;
        for q in 0..w.grid.len() as u32 {
            let column = *w.map.get(q);
            *w.players[p as usize].mem.at(q) = Memory { column, known: u16::MAX };
        }
        built(w, p, BK::Center, c, 1);
        w.players[p as usize].stock = [2000; 5];
    }
    m
}

fn at(w: &World, x: i32, y: i32) -> u32 {
    w.grid.at(x, y).unwrap()
}

/// A structure that is complete.
fn built(w: &mut World, p: u8, k: BK, c: u32, h: i32) -> u32 {
    let id = w.place(p, k, c, 0, h, 0, None, 7).expect("the place is free");
    let need = w.blds[&id].need;
    w.build_on(id, need);
    assert!(w.blds[&id].done);
    id
}

fn man(w: &mut World, p: u8, n: [u8; 3], c: u32) -> u32 {
    let f = w.map.get(c).top() as u8;
    w.new_unit(p, UK::Soldier, n, c, f)
}

fn worker(w: &mut World, p: u8, c: u32) -> u32 {
    let f = w.map.get(c).top() as u8;
    w.new_unit(p, UK::Worker, [0; 3], c, f)
}

fn run(m: &mut Match, ticks: i32) {
    for _ in 0..ticks {
        // The stores of the test hold what a rule needs, whatever room there is.
        m.update();
    }
}

fn act(m: &mut Match, p: u8, op: u8, a: Vec<i32>) {
    m.push(p, Command { op, a, ..Command::default() });
}

/// An order to one unit.
fn tell(m: &mut Match, p: u8, kind: i32, a: i32, b: i32, u: u32) {
    act(m, p, op::ORDER, vec![kind, 0, a, b, u as i32]);
}

/// §8.4: a tree on fresh land without research reaches its harvest age after 30 minutes.
#[test]
fn a_planted_tree_is_ripe_after_30_minutes() {
    let mut m = arena();
    let c = at(&m.world, 30, 30);
    m.world.map.at(c).tree = 1;
    for _ in 0..29 * 6 {
        m.world.forest_tick();
    }
    assert!(i32::from(m.world.map.get(c).tree) < RIPE);
    for _ in 0..2 * 6 {
        m.world.forest_tick();
    }
    assert!(i32::from(m.world.map.get(c).tree) >= RIPE);
}

/// §10.8: merging in the field takes 20 s for each soldier and splitting 5 s.
#[test]
fn field_merging_and_splitting_take_their_times() {
    let mut m = arena();
    let c = at(&m.world, 30, 30);
    let d = at(&m.world, 31, 30);
    let a = man(&mut m.world, 0, [1, 0, 0], c);
    let b = man(&mut m.world, 0, [1, 0, 0], d);
    act(&mut m, 0, op::MERGE, vec![a as i32, b as i32]);
    run(&mut m, 39 * TPS);
    assert_eq!(m.world.units.values().filter(|u| u.kind == UK::Soldier).count(), 2);
    run(&mut m, 2 * TPS);
    let two: Vec<u32> = m.world.units.values().filter(|u| u.n == [2, 0, 0]).map(|u| u.id).collect();
    assert_eq!(two.len(), 1);
    act(&mut m, 0, op::SPLIT, vec![two[0] as i32]);
    run(&mut m, 9 * TPS);
    assert_eq!(m.world.units.values().filter(|u| u.n == [2, 0, 0]).count(), 1);
    run(&mut m, 2 * TPS);
    assert_eq!(m.world.units.values().filter(|u| u.n == [1, 0, 0]).count(), 2);
}

/// §10.8: units in the field cannot merge into a siege brute.
#[test]
fn no_siege_brute_comes_from_the_field() {
    let mut m = arena();
    let c = at(&m.world, 30, 30);
    let ids: Vec<i32> = (0..3)
        .map(|t| {
            let mut n = [0; 3];
            n[t] = 1;
            man(&mut m.world, 0, n, c + t as u32) as i32
        })
        .collect();
    act(&mut m, 0, op::MERGE, ids);
    run(&mut m, 70 * TPS);
    assert_eq!(m.world.units.values().filter(|u| u.soldiers() == 1).count(), 3);
}

/// §6.3: one load of soil does not destroy a building; a pile higher than its roof does.
#[test]
fn soil_covers_a_building_only_from_a_higher_pile() {
    let mut m = arena();
    let w = &mut m.world;
    let c = at(w, 30, 30);
    let b = built(w, 1, BK::Granary, c, 1);
    w.put_soil(c, 0, 0);
    assert!(w.blds.contains_key(&b));
    let side = at(w, 32, 30);
    let mut loads = 0;
    while w.blds.contains_key(&b) && loads < 200 {
        w.put_soil(side, 0, 0);
        w.settle();
        loads += 1;
    }
    assert!((10..200).contains(&loads), "{loads} loads");
}

/// §5.6: a brute that alone reaches the top of the wall takes no second brute into its ladder,
/// and a unit ordered to the wall top stays there.
#[test]
fn a_ladder_takes_the_brutes_it_needs_and_leads_onto_the_wall() {
    let mut m = arena();
    let c = at(&m.world, 30, 30);
    let wall = built(&mut m.world, 1, BK::Wall, c, 4);
    let near = [at(&m.world, 28, 30), at(&m.world, 28, 31)];
    let a = man(&mut m.world, 0, [1, 1, 1], near[0]);
    let b = man(&mut m.world, 0, [1, 1, 1], near[1]);
    for u in [a, b] {
        tell(&mut m, 0, order::CROSS, wall as i32, node(c, ROOF) as i32, u);
    }
    run(&mut m, 12 * TPS);
    let ladders = [a, b].iter().filter(|u| m.world.units[u].ladder == wall).count();
    assert_eq!(ladders, 1);
    let up = [a, b].into_iter().find(|u| m.world.units[u].ladder == 0).unwrap();
    assert_eq!(m.world.units[&up].node(), node(c, ROOF));
}

/// §8.7: a worker ordered to rubble clears all the rubble of the structure.
#[test]
fn a_worker_recycles_the_rubble_around() {
    let mut m = arena();
    let c = at(&m.world, 12, 6);
    let b = built(&mut m.world, 0, BK::Quarry, c, 1);
    m.world.destroy(b);
    assert!(m.world.rubble.len() > 3);
    let near = at(&m.world, 10, 6);
    let u = worker(&mut m.world, 0, near);
    m.world.players[0].off = 0x7F;
    tell(&mut m, 0, order::RECYCLE, c as i32, 0, u);
    run(&mut m, 240 * TPS);
    assert_eq!(m.world.rubble.len(), 0);
}

/// §8.2: farm cells that need rebuilding yield nothing while there is no timber.
#[test]
fn a_worn_farm_waits_for_timber() {
    let mut m = arena();
    let c = at(&m.world, 12, 6);
    let g = built(&mut m.world, 0, BK::Granary, c, 1);
    act(&mut m, 0, op::FARM, vec![g as i32, 7, 0]);
    let near = at(&m.world, 10, 6);
    let u = worker(&mut m.world, 0, near);
    run(&mut m, 2 * TPS);
    tell(&mut m, 0, order::FARM, g as i32, 0, u);
    run(&mut m, 5 * TPS);
    m.world.blds.get_mut(&g).unwrap().farms[0].yielded = FARM_REBUILD_FOOD * 1000 * 7;
    m.world.players[0].stock[TIMBER] = 0;
    let ready = m.world.blds[&g].farms[0].ready;
    run(&mut m, 5 * TPS);
    assert_eq!(m.world.blds[&g].farms[0].ready, ready);
    m.world.players[0].stock[TIMBER] = 100;
    run(&mut m, 2 * TPS);
    assert_eq!(m.world.players[0].stock[TIMBER], 93);
    assert!(m.world.blds[&g].farms[0].ready > ready);
}

/// §10.10, §11.2: a mutant from the combining center goes back into single soldiers.
#[test]
fn a_mutant_of_the_center_is_made_of_singles() {
    let mut m = arena();
    let c = at(&m.world, 30, 30);
    let b = built(&mut m.world, 0, BK::Combining, c, 1);
    m.world.blds.get_mut(&b).unwrap().held = [4, 4, 0];
    m.world.players[0].off = 0x7F;
    act(&mut m, 0, op::PRODUCE, vec![b as i32, 3, 4, 4, 0, 1]);
    run(&mut m, 82 * TPS);
    let u = m.world.units.values().find(|u| u.kind == UK::Mutant).expect("a mutant");
    assert_eq!(u.parts.len(), 8);
    assert!(u.parts.iter().all(|n| n.iter().sum::<u8>() == 1));
}

/// §10.4: a unit that goes from one tower into another leaves the first one.
#[test]
fn a_garrison_that_moves_to_another_tower_frees_the_first() {
    let mut m = arena();
    let (c, d) = (at(&m.world, 20, 20), at(&m.world, 30, 20));
    let a = built(&mut m.world, 0, BK::Tower, c, 2);
    let b = built(&mut m.world, 0, BK::Tower, d, 2);
    let u = man(&mut m.world, 0, [1, 0, 0], c - 2);
    tell(&mut m, 0, order::ENTER, a as i32, 1, u);
    run(&mut m, 10 * TPS);
    assert_eq!(m.world.blds[&a].garrison, u);
    tell(&mut m, 0, order::ENTER, b as i32, 1, u);
    run(&mut m, 20 * TPS);
    assert_eq!(m.world.blds[&b].garrison, u);
    assert_eq!(m.world.blds[&a].garrison, 0);
    assert!(m.world.blds[&a].inside.is_empty());
}

/// §15.7: the crystals of a destroyed time tower lie in its ruins and in no stock.
#[test]
fn a_fallen_time_tower_takes_its_crystals_from_the_stock() {
    let mut m = arena();
    let c = at(&m.world, 20, 20);
    let t = built(&mut m.world, 0, BK::TimeTower, c, 1);
    m.world.blds.get_mut(&t).unwrap().crystals = 60;
    m.world.players[0].stock[CRYSTALS] = 60;
    act(&mut m, 0, op::DEMOLISH, vec![t as i32]);
    run(&mut m, 2);
    assert_eq!(m.world.players[0].stock[CRYSTALS], 0);
    assert_eq!(m.world.ruins.values().map(|r| r.goods[CRYSTALS]).sum::<i32>(), 110);
}

/// §15.7: a time tower stands on 19 cells and grows with its crystals, and an enemy who sees it sees
/// how far; who does not see it keeps the last picture.
#[test]
fn a_time_tower_grows_with_its_crystals() {
    let mut m = arena();
    let c = at(&m.world, 20, 20);
    let t = built(&mut m.world, 0, BK::TimeTower, c, 1);
    assert_eq!(m.world.blds[&t].cells.len(), 19);
    let near = at(&m.world, 24, 20);
    let u = man(&mut m.world, 1, [1, 0, 0], near);
    let stage = |m: &Match| m.world.players[1].seen[&t].open;
    for (n, s) in [(0, 0), (3, 0), (4, 1), (100, 5), (575, 11), (576, 12), (5000, 12)] {
        m.world.blds.get_mut(&t).unwrap().crystals = n;
        m.world.units.get_mut(&u).unwrap().hp = SOLDIER_HP;
        run(&mut m, 10);
        assert_eq!(stage(&m), s, "{n} crystals");
    }
    m.world.units.remove(&u);
    run(&mut m, 10);
    m.world.blds.get_mut(&t).unwrap().crystals = 0;
    run(&mut m, 40);
    assert_eq!(stage(&m), 12);
}

/// §8.1: a store that does not work holds its share of the stock and no more.
#[test]
fn a_broken_store_takes_no_more_than_there_is() {
    let mut m = arena();
    let c = at(&m.world, 20, 20);
    let g = built(&mut m.world, 0, BK::Granary, c, 1);
    m.world.blds.get_mut(&g).unwrap().broken = true;
    m.world.count_players();
    m.world.players[0].stock[FOOD] = 300;
    let mut other = m.world.clone();
    m.world.destroy(g);
    assert_eq!(m.world.players[0].stock[FOOD], 300 - 230);
    other.change_owner(g, 1);
    assert_eq!(other.players[0].stock[FOOD], 300 - 230);
}

/// §18.10: a soldier told to hold ends its step and stands on a cell.
#[test]
fn hold_ends_the_step() {
    let mut m = arena();
    let c = at(&m.world, 20, 20);
    let u = man(&mut m.world, 0, [1, 0, 0], c);
    let to = m.world.surface(c + 20) as i32;
    tell(&mut m, 0, order::MOVE, to, 0, u);
    run(&mut m, 15);
    assert!(m.world.units[&u].next.is_some());
    tell(&mut m, 0, order::HOLD, 0, 0, u);
    run(&mut m, 20);
    assert!(m.world.units[&u].next.is_none());
}

/// §18.10: units on an attack-move that cannot reach a building attack the wall before it.
#[test]
fn an_attack_move_turns_to_the_wall_that_shuts_it_out() {
    let mut m = arena();
    let c = at(&m.world, 40, 30);
    let g = built(&mut m.world, 1, BK::Tower, c, 12);
    let ring: Vec<u32> = {
        let w = &m.world;
        w.grid.disc(c, 3).into_iter().filter(|q| w.grid.dist(*q, c) == 3).collect()
    };
    for q in ring {
        built(&mut m.world, 1, BK::Wall, q, 3);
    }
    let near = c - 5;
    let u = man(&mut m.world, 0, [1, 0, 0], near);
    let to = m.world.surface(c + 2) as i32;
    tell(&mut m, 0, order::SWEEP, to, 0, u);
    run(&mut m, 40 * TPS);
    let hurt = m.world.blds.values().any(|b| b.kind == BK::Wall && b.hp < b.max);
    assert!(hurt, "a wall is damaged");
    assert!(m.world.blds.contains_key(&g));
}

/// §10.5: an order to a cell on which an enemy stands ends beside it.
#[test]
fn a_move_to_an_occupied_cell_ends() {
    let mut m = arena();
    let c = at(&m.world, 20, 20);
    let u = worker(&mut m.world, 0, c);
    worker(&mut m.world, 1, c + 6);
    m.world.players[0].off = 0x7F;
    m.world.players[1].off = 0x7F;
    let to = m.world.surface(c + 6) as i32;
    tell(&mut m, 0, order::MOVE, to, 0, u);
    run(&mut m, 8 * TPS);
    assert_eq!(m.world.units[&u].order, Order::None);
}

/// §9.4: a worker that fled with its load brings it to the store when the danger is over.
#[test]
fn a_worker_that_fled_keeps_its_load() {
    let mut m = arena();
    m.world.players[0].off = 0x7F;
    m.world.count_players();
    m.world.players[0].stock = [0; 5];
    let near = at(&m.world, 8, 5);
    let u = worker(&mut m.world, 0, near);
    let x = m.world.units.get_mut(&u).unwrap();
    x.carry = Some(Load::Res(FOOD as u8, 10));
    m.world.tick = 100;
    m.world.units.get_mut(&u).unwrap().hit_at = 100;
    run(&mut m, 4 * TPS);
    assert!(m.world.units[&u].inside != 0);
    run(&mut m, 8 * TPS);
    assert_eq!(m.world.players[0].stock[FOOD], 10);
    assert!(m.world.drops.is_empty());
}

/// §9.4: a worker under attack passes over a shelter that is full.
#[test]
fn a_full_shelter_is_passed_over() {
    let mut m = arena();
    m.world.players[0].off = 0x7F;
    let (c, d) = (at(&m.world, 30, 30), at(&m.world, 38, 30));
    let a = built(&mut m.world, 0, BK::Tower, c, 1);
    let b = built(&mut m.world, 0, BK::Tower, d, 1);
    for _ in 0..2 {
        let v = worker(&mut m.world, 0, c);
        m.world.enter(v, a, false);
    }
    let u = worker(&mut m.world, 0, c - 1);
    m.world.tick = 100;
    m.world.units.get_mut(&u).unwrap().hit_at = 100;
    run(&mut m, 8 * TPS);
    assert_eq!(m.world.units[&u].inside, b);
}

/// §18.10: an order that is queued while a unit steps aside is carried out.
#[test]
fn an_order_queued_during_a_side_step_counts() {
    let mut m = arena();
    let c = at(&m.world, 20, 20);
    man(&mut m.world, 0, [1, 0, 0], c);
    let u = man(&mut m.world, 0, [1, 0, 0], c);
    for _ in 0..40 {
        m.update();
        if matches!(m.world.units[&u].order, Order::Move(_)) {
            break;
        }
    }
    let to = m.world.surface(c + 6);
    act(&mut m, 0, op::ORDER, vec![order::MOVE, 1, to as i32, 0, u as i32]);
    run(&mut m, 8 * TPS);
    assert_eq!(m.world.units[&u].node(), to);
}

/// §5.8: nothing comes back to an eliminated player.
#[test]
fn an_eliminated_player_gets_nothing_back() {
    let mut m = arena();
    let c = at(&m.world, 20, 20);
    let a = man(&mut m.world, 0, [1, 0, 0], c);
    let b = man(&mut m.world, 0, [1, 0, 0], c + 1);
    let g = built(&mut m.world, 0, BK::Granary, c + 8, 1);
    m.world.change_owner(g, 1);
    m.world.blds.get_mut(&g).unwrap().back = Some((0, 100));
    act(&mut m, 0, op::MERGE, vec![a as i32, b as i32]);
    run(&mut m, 5);
    m.world.eliminate(0, "");
    m.world.over = false;
    run(&mut m, 200);
    assert_eq!(m.world.blds[&g].owner, NOBODY);
    assert!(m.world.groups.is_empty());
}

/// §8.8: killing the carrier of an eliminated player ends no match.
#[test]
fn a_carrier_without_an_owner_can_be_destroyed() {
    let mut m = arena();
    let c = at(&m.world, 20, 20);
    let u = m.world.new_unit(NOBODY, UK::Carrier, [0; 3], c, G);
    let x = m.world.units.get_mut(&u).unwrap();
    (x.goods, x.last_hit, x.hp) = ([5; 5], 0, 0);
    m.world.reap();
    assert_eq!(m.world.drops[&c], [5; 5]);
}

/// §8.8: a deal whose market is gone takes no goods.
#[test]
fn a_deal_needs_both_markets() {
    let mut m = arena();
    let (c, d) = (at(&m.world, 20, 20), at(&m.world, 40, 40));
    let a = built(&mut m.world, 0, BK::Market, c, 1);
    built(&mut m.world, 1, BK::Market, d, 1);
    m.world.make_offer(0, 1, [100, 0, 0, 0, 0], [0, 100, 0, 0, 0]);
    let id = m.world.offers[0].id;
    m.world.destroy(a);
    let had = (m.world.players[0].stock, m.world.players[1].stock);
    m.world.accept(1, id);
    assert_eq!(had, (m.world.players[0].stock, m.world.players[1].stock));
}

/// §6.3: a worker with a load of food stores it before it fills.
#[test]
fn a_fill_leaves_no_hole_behind_a_loaded_worker() {
    let mut m = arena();
    m.world.players[0].off = 0x7F;
    m.world.count_players();
    m.world.players[0].stock = [0; 5];
    let near = at(&m.world, 9, 5);
    let u = worker(&mut m.world, 0, near);
    m.world.units.get_mut(&u).unwrap().carry = Some(Load::Res(FOOD as u8, 10));
    let c = at(&m.world, 14, 5);
    act(&mut m, 0, op::JOB, vec![1, 0, -1, 1, c as i32, 1 << G, u as i32]);
    run(&mut m, 60 * TPS);
    assert_eq!(m.world.players[0].stock[FOOD], 10);
    assert!(m.world.jobs.is_empty());
    assert_eq!(m.world.map.get(c).top(), i32::from(G) + 1);
}

/// §10.9: a worker stays in the hospital until it is healed.
#[test]
fn a_hurt_worker_stays_in_the_hospital() {
    let mut m = arena();
    let c = at(&m.world, 12, 6);
    let h = built(&mut m.world, 0, BK::Hospital, c, 1);
    m.world.map.at(c + 5).forage = 100;
    m.world.players[0].stock = [0; 5];
    let near = at(&m.world, 10, 6);
    let u = worker(&mut m.world, 0, near);
    m.world.units.get_mut(&u).unwrap().hp = SOLDIER_HP / 10;
    tell(&mut m, 0, order::ENTER, h as i32, 0, u);
    run(&mut m, 10 * TPS);
    assert_eq!(m.world.units[&u].inside, h);
}

/// §12.1: a spy that is taken off the queue gives its crystals back to the time tower.
#[test]
fn crystals_of_a_cancelled_spy_go_back() {
    let mut m = arena();
    let c = at(&m.world, 20, 20);
    let t = built(&mut m.world, 0, BK::TimeTower, c, 1);
    m.world.blds.get_mut(&t).unwrap().crystals = 60;
    m.world.players[0].stock[CRYSTALS] = 60;
    let k = built(&mut m.world, 0, BK::Combining, c + 6, 1);
    m.world.blds.get_mut(&k).unwrap().uni = true;
    act(&mut m, 0, op::PRODUCE, vec![k as i32, 2, 4, 0, 0, 1]);
    run(&mut m, 40);
    assert_eq!(m.world.blds[&t].crystals, 56);
    act(&mut m, 0, op::UNQUEUE, vec![k as i32, 0]);
    run(&mut m, 2);
    assert_eq!(m.world.blds[&t].crystals, 60);
    assert_eq!(m.world.players[0].stock[CRYSTALS], 60);
    assert_eq!(m.world.players[0].spent, 0);
}

/// §15.7: giving up a paid time tower site returns its crystals.
#[test]
fn a_cancelled_time_tower_returns_its_crystals() {
    let mut m = arena();
    m.world.players[0].stock[CRYSTALS] = 60;
    let c = at(&m.world, 20, 20);
    let t = m.world.place(0, BK::TimeTower, c, 0, 1, 0, None, 0).unwrap();
    assert!(m.world.pay_site(t));
    assert_eq!(m.world.players[0].stock[CRYSTALS], 10);
    act(&mut m, 0, op::DEMOLISH, vec![t as i32]);
    run(&mut m, 1);
    assert_eq!(m.world.players[0].stock[CRYSTALS], 60);
}

/// §5.3: a wall site made deeper before it is paid is complete with its depth.
#[test]
fn a_deeper_site_is_paid_once() {
    let mut m = arena();
    let c = at(&m.world, 20, 20);
    let b = m.world.place(0, BK::Wall, c, 0, 3, 0, None, 7).unwrap();
    act(&mut m, 0, op::RAISE, vec![3, 2, b as i32]);
    run(&mut m, 1);
    assert!(m.world.pay_site(b));
    let need = m.world.blds[&b].need;
    m.world.build_on(b, need);
    assert_eq!(m.world.blds[&b].depth, 2);
    assert!(!m.world.blds[&b].pending());
}

/// §3.3: a site clears its ground when work starts, and no site stands on another's farm.
#[test]
fn an_order_alone_clears_no_ground() {
    let mut m = arena();
    let c = at(&m.world, 20, 20);
    m.world.map.at(c).forage = 100;
    let b = m.world.place(0, BK::Quarry, c, 0, 1, 0, None, 0).unwrap();
    assert_eq!(m.world.map.get(c).forage, 100);
    m.world.build_on(b, 1);
    assert_eq!(m.world.map.get(c).forage, 0);
    let d = at(&m.world, 40, 40);
    let g = built(&mut m.world, 1, BK::Granary, d, 1);
    m.world.map.at(d + 4).farm = g;
    assert!(m.world.check_place(0, BK::Quarry, d + 5, 0, None).is_err());
}

/// §8.8: a trade with the nonplayer market that the stores have no room for does not happen.
#[test]
fn a_swap_without_room_costs_nothing() {
    let mut m = arena();
    let c = at(&m.world, 20, 20);
    built(&mut m.world, 0, BK::Market, c, 1);
    m.world.count_players();
    m.world.players[0].stock = [0, 300, 0, 295, 0];
    m.world.swap(0, TIMBER, 200, METAL);
    assert_eq!(m.world.players[0].stock, [0, 300, 0, 295, 0]);
}

/// A straight wall of player 1 from edge to edge along the row `y`, and the wall cell at `x`.
fn long_wall(w: &mut World, y: i32, x: i32, h: i32) -> u32 {
    let mut id = 0;
    for i in 0..64 {
        let c = at(w, i, y);
        let b = built(w, 1, BK::Wall, c, h);
        if i == x {
            id = b;
        }
    }
    id
}

/// §5.7: the largest brute that made a breach decides which units pass it.
#[test]
fn a_breach_lets_units_through_by_its_size() {
    for (n, passes) in [([3, 0, 0], true), ([4, 0, 0], true), ([6, 0, 0], false)] {
        let mut m = arena();
        let wall = long_wall(&mut m.world, 30, 32, 3);
        let c = m.world.blds[&wall].cell;
        let near = at(&m.world, 32, 29);
        let brute = man(&mut m.world, 0, [1, 1, 1], near);
        m.world.blds.get_mut(&wall).unwrap().hp = 100;
        tell(&mut m, 0, order::ATTACK_BLD, wall as i32, 0, brute);
        run(&mut m, 60);
        assert_eq!(m.world.gaps[&c].size, 3);
        m.world.units.remove(&brute);
        let from = at(&m.world, 32, 27);
        let to = at(&m.world, 32, 34);
        let u = man(&mut m.world, 0, n, from);
        let to = m.world.surface(to);
        tell(&mut m, 0, order::MOVE, to as i32, 0, u);
        run(&mut m, 20 * TPS);
        assert_eq!(m.world.units[&u].node() == to, passes, "{n:?}");
    }
}

/// §5.7: workers rebuild a breach; its rubble pays a part, and an enemy in it stops them.
#[test]
fn a_breach_is_rebuilt_from_its_rubble() {
    let mut m = arena();
    m.world.players[1].off = 0x7F;
    let wall = long_wall(&mut m.world, 30, 32, 6);
    let c = m.world.blds[&wall].cell;
    m.world.destroy(wall);
    let (s, _) = m.world.rubble[&(c, G - 1)];
    assert!(s > 0);
    let near = at(&m.world, 32, 32);
    let u = worker(&mut m.world, 1, near);
    let foe = man(&mut m.world, 0, [1, 0, 0], c);
    m.world.units.get_mut(&foe).unwrap().order = Order::Hold;
    let had = m.world.players[1].stock[ROCK];
    // A click beside the breach finds it, one far away does not.
    let far = at(&m.world, 32, 38);
    tell(&mut m, 1, order::REBUILD, far as i32, 0, u);
    assert_eq!(m.world.map.get(c).bld, 0);
    let beside = at(&m.world, 32, 32);
    tell(&mut m, 1, order::REBUILD, beside as i32, 0, u);
    m.world.units.get_mut(&foe).unwrap().stasis = u32::MAX;
    run(&mut m, 10 * TPS);
    let b = m.world.map.get(c).bld;
    assert_eq!(m.world.blds[&b].work, 0);
    let cost = wall_cost(6, 0)[ROCK] - s * RECYCLE_PM / 1000;
    assert_eq!(m.world.players[1].stock[ROCK], had - cost);
    m.world.units.remove(&foe);
    // 930 hit points for each level at 30 in a second.
    run(&mut m, 180 * TPS);
    assert!(!m.world.blds[&b].done);
    run(&mut m, 10 * TPS);
    assert!(m.world.blds[&b].done);
    assert!(m.world.gaps.is_empty());
}

/// §5.5: a gate goes into a standing wall, which stays whole until the gate is complete.
#[test]
fn a_gate_goes_into_a_wall() {
    let mut m = arena();
    m.world.players[1].off = 0x7F;
    let wall = long_wall(&mut m.world, 30, 32, 3);
    let c = m.world.blds[&wall].cell;
    let near = at(&m.world, 32, 31);
    let u = worker(&mut m.world, 1, near);
    act(&mut m, 1, op::PLACE, vec![BK::Gate as i32, c as i32, 0, -1, 2, u as i32]);
    run(&mut m, 2 * TPS);
    assert_eq!(m.world.blds[&wall].kind, BK::Wall);
    run(&mut m, 20 * TPS);
    let b = &m.world.blds[&wall];
    assert_eq!((b.kind, b.h, b.pending()), (BK::Gate, 2, false));
    // The owner's worker walks through it, and an enemy finds it shut.
    let (n, s) = (at(&m.world, 32, 27), at(&m.world, 32, 33));
    let to = m.world.surface(n);
    tell(&mut m, 1, order::MOVE, to as i32, 0, u);
    run(&mut m, 10 * TPS);
    assert_eq!(m.world.units[&u].node(), to);
    let foe = man(&mut m.world, 0, [1, 0, 0], s);
    m.world.units.remove(&u);
    run(&mut m, 5 * TPS);
    tell(&mut m, 0, order::MOVE, to as i32, 0, foe);
    run(&mut m, 10 * TPS);
    assert_ne!(m.world.units[&foe].node(), to);
}

/// §5.5: the owner's units do not hold a gate open against the order to close.
#[test]
fn own_units_leave_the_opening_of_a_closing_gate() {
    let mut m = arena();
    let c = at(&m.world, 30, 30);
    let g = built(&mut m.world, 0, BK::Gate, c, 3);
    act(&mut m, 0, op::GATE, vec![1, g as i32]);
    run(&mut m, 2 * TPS);
    assert_eq!(m.world.blds[&g].open, GATE_CLOSE_T);
    let u = man(&mut m.world, 0, [1, 0, 0], c);
    run(&mut m, TPS);
    act(&mut m, 0, op::GATE, vec![0, g as i32]);
    run(&mut m, 6 * TPS);
    assert_eq!(m.world.blds[&g].open, 0);
    assert_ne!(m.world.units[&u].cell, c);
}

/// §5.1, §10.5: a unit on an enemy wall jumps down and takes 5 % for each level.
#[test]
fn a_unit_jumps_from_a_wall_top() {
    let mut m = arena();
    let wall = long_wall(&mut m.world, 30, 32, 6);
    let c = m.world.blds[&wall].cell;
    let u = man(&mut m.world, 0, [1, 0, 0], c);
    m.world.units.get_mut(&u).unwrap().f = ROOF;
    let to = at(&m.world, 32, 33);
    let to = m.world.surface(to);
    tell(&mut m, 0, order::MOVE, to as i32, 0, u);
    run(&mut m, 10 * TPS);
    assert_eq!(m.world.units[&u].node(), to);
    assert_eq!(m.world.units[&u].hp, SOLDIER_HP * 70 / 100);
}

/// §11.2: units walk into the combining center, which merges them; their wounds stay.
#[test]
fn soldiers_walk_into_the_combining_center() {
    let mut m = arena();
    m.world.players[0].off = 0x7F;
    let c = at(&m.world, 30, 30);
    let b = built(&mut m.world, 0, BK::Combining, c, 1);
    let mut us = Vec::new();
    for t in 0..3 {
        let mut n = [0; 3];
        n[t] = 1;
        us.push(man(&mut m.world, 0, n, c + 4 + t as u32));
    }
    m.world.units.get_mut(&us[0]).unwrap().hp = SOLDIER_HP / 10;
    for u in us {
        tell(&mut m, 0, order::ENTER, b as i32, 0, u);
    }
    run(&mut m, 5 * TPS);
    assert_eq!(m.world.blds[&b].held, [1, 1, 1]);
    act(&mut m, 0, op::PRODUCE, vec![b as i32, 3, 1, 1, 1, 1]);
    run(&mut m, 31 * TPS);
    let u = m.world.units.values().find(|u| u.n == [1, 1, 1]).expect("a brute");
    assert_eq!(u.hp, SOLDIER_HP * 21 / 10);
}

/// §5.7: no two units attack a wall from the same cell.
#[test]
fn attackers_of_a_wall_stand_on_cells_of_their_own() {
    let mut m = arena();
    let wall = long_wall(&mut m.world, 30, 32, 6);
    let mut us = Vec::new();
    for i in 0..8 {
        let c = at(&m.world, 28 + i, 26);
        us.push(man(&mut m.world, 0, [1, 0, 0], c));
    }
    let mut a = vec![order::ATTACK_BLD, 0, wall as i32, 0];
    a.extend(us.iter().map(|u| *u as i32));
    act(&mut m, 0, op::ORDER, a);
    run(&mut m, 15 * TPS);
    let mut cells: Vec<u32> = us.iter().map(|u| m.world.units[u].cell).collect();
    cells.sort_unstable();
    cells.dedup();
    assert_eq!(cells.len(), 8);
    let hit = m.world.blds.values().filter(|b| b.hp < b.max).count();
    assert!(hit >= 3, "{hit} cells of the wall are under attack");
}

/// §10.2, §10.3: the fight results of the document.
#[test]
fn the_fight_model_matches_the_document() {
    use sim::game::cmd::kept;
    // Numbers of melee, magic and ranged soldiers.
    assert_eq!(kept([0, 0, 1], [1, 0, 0]), 330);
    assert_eq!(kept([0, 3, 0], [0, 0, 3]) / 10, 70);
    assert!(kept([4, 0, 0], [0, 6, 0]) / 10 >= 54);
    assert!(kept([0, 6, 0], [4, 0, 0]) < 0);
    assert!(kept([2, 2, 2], [0, 0, 6]) > 0);
}

/// §10.8: the best merge answers the counted enemy units.
#[test]
fn the_best_merge_beats_the_counted_units() {
    let mut m = arena();
    let c = at(&m.world, 30, 30);
    let mut us = Vec::new();
    for i in 0..6 {
        us.push(man(&mut m.world, 0, [0, 1, 0], c + i) as i32);
    }
    m.world.players[0].intel.insert(9001, ([0, 0, 3], 1));
    m.world.players[0].intel.insert(9002, ([0, 0, 1], 1));
    act(&mut m, 0, op::REGROUP, us);
    run(&mut m, 61 * TPS);
    let mut n: Vec<i32> = m.world.units.values().map(|u| u.soldiers()).collect();
    n.sort_unstable();
    assert_eq!(n, [1, 1, 1, 3]);
}

/// §9.4: the switch order sends one worker to the first kind of work of the list.
#[test]
fn the_switch_order_sends_one_worker() {
    let mut m = arena();
    m.world.players[0].off = 0x7F;
    m.world.count_players();
    m.world.players[0].stock = [0; 5];
    let (a, b) = (at(&m.world, 9, 5), at(&m.world, 9, 6));
    worker(&mut m.world, 0, a);
    worker(&mut m.world, 0, b);
    let t = at(&m.world, 12, 6);
    m.world.map.at(t).tree = WILD_TREE as u16;
    act(&mut m, 0, op::PRIORITY, vec![3, 0, 1, 2, 4, 5, 6]);
    act(&mut m, 0, op::SWITCH, vec![]);
    run(&mut m, 2);
    let at_work: Vec<&Unit> = m.world.units.values().filter(|u| u.order != Order::None).collect();
    assert_eq!(at_work.len(), 1);
    assert!(at_work[0].assigned);
    assert!(matches!(at_work[0].order, Order::Work(Work::Gather { res: 1, .. })));
}

/// §5.8: an enemy with a city center and a time tower inside the walls of a player that has
/// neither takes its buildings.
#[test]
fn a_player_without_a_center_is_captured_inside_its_walls() {
    let mut m = arena();
    let c = at(&m.world, 30, 30);
    let ring: Vec<u32> = m.world.grid.disc(c, 7).into_iter().filter(|q| m.world.grid.dist(*q, c) == 7).collect();
    for q in ring {
        built(&mut m.world, 1, BK::Wall, q, 3);
    }
    let g = built(&mut m.world, 1, BK::Granary, c, 1);
    let old: Vec<u32> =
        m.world.blds.values().filter(|b| b.owner == 1 && b.kind == BK::Center).map(|b| b.id).collect();
    m.world.destroy(old[0]);
    man(&mut m.world, 1, [1, 0, 0], c + 20);
    m.world.zones();
    let (a, b) = (at(&m.world, 27, 30), at(&m.world, 34, 30));
    built(&mut m.world, 0, BK::Center, a, 1);
    run(&mut m, 40);
    assert_eq!(m.world.blds[&g].owner, 1);
    built(&mut m.world, 0, BK::TimeTower, b, 1);
    run(&mut m, 40);
    assert_eq!(m.world.blds[&g].owner, 0);
}

/// §5.8: the crystals in a neutral time tower pass to the player who converts it.
#[test]
fn a_converted_neutral_time_tower_brings_its_crystals() {
    let mut m = arena();
    let c = at(&m.world, 20, 20);
    let t = built(&mut m.world, 1, BK::TimeTower, c, 1);
    let b = m.world.blds.get_mut(&t).unwrap();
    (b.owner, b.crystals) = (NOBODY, 100);
    m.world.players[0].stock[CRYSTALS] = 200;
    m.world.change_owner(t, 0);
    assert_eq!(m.world.players[0].stock[CRYSTALS], 300);
    m.world.destroy(t);
    assert_eq!(m.world.players[0].stock[CRYSTALS], 200);
}

/// §10.9: a hurt worker with a load is healed first and delivers afterwards.
#[test]
fn a_loaded_worker_is_healed_first() {
    let mut m = arena();
    m.world.players[0].off = 0x7F;
    m.world.count_players();
    m.world.players[0].stock = [0; 5];
    let c = at(&m.world, 12, 6);
    let h = built(&mut m.world, 0, BK::Hospital, c, 1);
    let near = at(&m.world, 10, 6);
    let u = worker(&mut m.world, 0, near);
    let x = m.world.units.get_mut(&u).unwrap();
    (x.hp, x.carry) = (SOLDIER_HP / 2, Some(Load::Res(FOOD as u8, 10)));
    tell(&mut m, 0, order::ENTER, h as i32, 0, u);
    run(&mut m, 5 * TPS);
    assert_eq!(m.world.units[&u].inside, h);
    run(&mut m, 15 * TPS);
    assert_eq!(m.world.units[&u].hp, SOLDIER_HP);
    assert_eq!(m.world.players[0].stock[FOOD], 10);
}

/// §5.6: units ordered across a gate wait for the brutes that break it, and go through.
#[test]
fn units_follow_the_brute_through_a_gate() {
    let mut m = arena();
    let wall = long_wall(&mut m.world, 30, 32, 3);
    let c = m.world.blds[&wall].cell;
    m.world.destroy(wall);
    let gate = built(&mut m.world, 1, BK::Gate, c, 3);
    m.world.blds.get_mut(&gate).unwrap().hp = 60 * HP;
    let (a, b) = (at(&m.world, 32, 27), at(&m.world, 31, 27));
    let brute = man(&mut m.world, 0, [1, 1, 1], a);
    let u = man(&mut m.world, 0, [1, 0, 0], b);
    let to = at(&m.world, 32, 34);
    let to = m.world.surface(to);
    for v in [brute, u] {
        tell(&mut m, 0, order::CROSS, gate as i32, to as i32, v);
    }
    run(&mut m, 25 * TPS);
    assert_eq!(m.world.units[&u].node(), to);
}

/// §10.5: every formation gives each unit a cell of its own, and the units reach them.
#[test]
fn units_arrive_in_formation() {
    for shape in 0..=8 {
        let mut m = arena();
        let mut us = Vec::new();
        for i in 0..9 {
            let c = at(&m.world, 20 + i % 3, 28 + i / 3);
            us.push(man(&mut m.world, 0, [1, 0, 0], c));
        }
        let to = at(&m.world, 40, 30);
        let mut a = vec![order::MOVE, shape << 1, m.world.surface(to) as i32, 0];
        a.extend(us.iter().map(|u| *u as i32));
        act(&mut m, 0, op::ORDER, a);
        run(&mut m, 25 * TPS);
        let mut cells: Vec<u32> = us.iter().map(|u| m.world.units[u].cell).collect();
        cells.sort_unstable();
        cells.dedup();
        assert_eq!(cells.len(), 9, "shape {shape}");
        assert!(us.iter().all(|u| m.world.units[u].order == Order::None), "shape {shape}");
        let g = m.world.grid;
        let far = cells.iter().map(|c| g.dist(*c, to)).max().unwrap();
        assert!(far <= if shape == 1 || shape == 6 || shape == 7 { 6 } else { 4 }, "shape {shape}: {far}");
        if shape == 4 {
            assert!(cells.iter().all(|c| g.dist(*c, to) == 2));
        }
        for y in (22..=38).filter(|_| std::env::var("SHOW").is_ok()) {
            let row: String = (30..50)
                .map(|x| if cells.contains(&g.at(x, y).unwrap()) { "# " } else { ". " })
                .collect();
            println!("{}{row}", if y % 2 == 1 { " " } else { "" });
        }
    }
}

/// §5.8: a worker takes a neutral building down and brings a part of its stone.
#[test]
fn a_neutral_building_can_be_recycled() {
    let mut m = arena();
    m.world.players[0].off = 0x7F;
    m.world.count_players();
    m.world.players[0].stock = [0; 5];
    let c = at(&m.world, 12, 6);
    let b = built(&mut m.world, 1, BK::Quarry, c, 1);
    m.world.blds.get_mut(&b).unwrap().owner = NOBODY;
    let near = at(&m.world, 9, 6);
    let u = worker(&mut m.world, 0, near);
    tell(&mut m, 0, order::RECYCLE, c as i32, 0, u);
    run(&mut m, 200 * TPS);
    assert!(!m.world.blds.contains_key(&b));
    assert!(m.world.players[0].stock[ROCK] > 0);
    assert!(m.world.rubble.is_empty());
}

/// §5.8: a neutral soldier strikes back.
#[test]
fn a_neutral_soldier_defends_itself() {
    let mut m = arena();
    let c = at(&m.world, 30, 30);
    let n = man(&mut m.world, NOBODY, [1, 0, 0], c);
    let u = man(&mut m.world, 0, [1, 0, 0], c + 3);
    run(&mut m, 3 * TPS);
    assert_eq!(m.world.units[&u].hp, SOLDIER_HP);
    tell(&mut m, 0, order::ATTACK_UNIT, n as i32, 0, u);
    run(&mut m, 5 * TPS);
    assert!(m.world.units[&u].hp < SOLDIER_HP);
}

/// Soil that slides is reported once for each update, with the number of prisms (§6.3).
#[test]
fn a_slide_is_reported() {
    let mut m = arena();
    let w = &mut m.world;
    let c = at(w, 30, 30);
    *w.map.at(c) = Column::ground(i32::from(G) + 5);
    w.touch(c);
    w.events.clear();
    w.settle();
    let slides: Vec<u16> =
        w.events.iter().filter_map(|e| if let Event::Slide { n, .. } = e { Some(*n) } else { None }).collect();
    assert_eq!(slides.len(), 1);
    assert!(slides[0] >= 4, "{slides:?}");
    w.events.clear();
    w.settle();
    assert!(!w.events.iter().any(|e| matches!(e, Event::Slide { .. })), "ground at rest is silent");
}

/// §9.4: a site gets its builder although every worker gathers, as soon as one has brought its load.
#[test]
fn a_site_gets_a_builder_from_the_gatherers() {
    let mut m = arena();
    m.world.count_players();
    m.world.players[0].stock = [300, 60, 300, 300, 300];
    for i in 0..40 {
        let tree = at(&m.world, 8 + i % 8, 11 + i / 8);
        m.world.map.at(tree).tree = WILD_TREE as u16;
        let column = *m.world.map.get(tree);
        *m.world.players[0].mem.at(tree) = Memory { column, known: u16::MAX };
    }
    for i in 0..4 {
        let c = at(&m.world, 8 + i, 9);
        worker(&mut m.world, 0, c);
    }
    run(&mut m, 8 * TPS);
    let gather = |m: &Match| {
        m.world.units.values().filter(|u| matches!(u.order, Order::Work(Work::Gather { .. }))).count()
    };
    assert_eq!(gather(&m), 4);
    let c = at(&m.world, 14, 8);
    let b = m.world.place(0, BK::Granary, c, 0, 1, 0, None, 7).unwrap();
    run(&mut m, 45 * TPS);
    assert!(m.world.blds[&b].done, "nobody built it");
    let left = gather(&m);
    assert!(left >= 2, "only {left} still gather");
}

/// A soldier that was sent at a building strikes back at the enemy soldier that hits it, and goes on
/// with the building after the fight. At a wall it does not let itself be held up.
#[test]
fn a_soldier_sent_at_a_building_strikes_back() {
    for (kind, strikes) in [(BK::Quarry, true), (BK::Wall, false)] {
        let mut m = arena();
        let w = &mut m.world;
        let b = built(w, 1, kind, at(w, 30, 30), 1);
        let mine = man(w, 0, [2, 0, 0], at(w, 27, 30));
        act(&mut m, 0, op::ORDER, vec![order::ATTACK_BLD, 0, b as i32, 0, mine as i32]);
        run(&mut m, 5 * TPS);
        assert!(m.world.blds[&b].hp < m.world.blds[&b].max, "it attacks the {kind:?}");
        let c = m.world.units[&mine].cell;
        // On its own side: a structure between them would hide the enemy.
        let foe = man(&mut m.world, 1, [1, 0, 0], c - 3);
        run(&mut m, 6 * TPS);
        let hurt = m.world.units.get(&foe).is_none_or(|u| u.hp < u.max);
        assert_eq!(hurt, strikes, "{kind:?}");
        if strikes {
            run(&mut m, 14 * TPS);
        }
        let now = m.world.blds[&b].hp;
        run(&mut m, 3 * TPS);
        assert!(m.world.units.contains_key(&mine) && m.world.blds[&b].hp < now, "it goes on with the {kind:?}");
    }
}

/// More soldiers than have room beside a tower attack the building near it meanwhile; when what they
/// were sent at has fallen, they go on with what stands near.
#[test]
fn soldiers_without_a_place_attack_the_next_structure() {
    let mut m = arena();
    let w = &mut m.world;
    let t = built(w, 1, BK::Tower, at(w, 30, 30), 1);
    let q = built(w, 1, BK::Quarry, at(w, 28, 34), 1);
    let us: Vec<i32> = (0..24).map(|i| man(w, 0, [1, 0, 0], at(w, 22 + i % 2, 20 + i)) as i32).collect();
    act(&mut m, 0, op::ORDER, [vec![order::ATTACK_BLD, 0, t as i32, 0], us].concat());
    run(&mut m, 30 * TPS);
    let hurt = |m: &Match, b: u32| m.world.blds.get(&b).is_none_or(|b| b.hp < b.max);
    assert!(hurt(&m, t) && hurt(&m, q));
    run(&mut m, 300 * TPS);
    assert!(!m.world.blds.contains_key(&t) && !m.world.blds.contains_key(&q));
}

/// §11.1 and §11.2: a combining center has a space for two barracks of each type. Only a barracks of
/// the type is built there, a tube joins it, and nothing is built in the way of the tube. The first
/// three spaces form a triangle: one to the north, one to the lower right, one to the lower left.
/// The other three open with a research item (owner, 2026-12-26).
#[test]
fn barracks_stand_on_the_spaces_of_the_center() {
    let mut m = arena();
    let w = &mut m.world;
    let c = at(w, 20, 20);
    let center = built(w, 0, BK::Combining, c, 1);
    let spaces = w.open_plots(&w.blds[&center]);
    assert_eq!(spaces.len(), 6);
    let kinds = [BK::MeleeB, BK::MagicB, BK::RangedB];
    for t in 0..3 {
        assert_eq!(spaces.iter().filter(|x| x.t == t).count(), 2);
    }
    let (px, py) = w.grid.xy(c);
    let first: Vec<_> = spaces.iter().filter(|x| !x.second).collect();
    let off = |x: &sim::game::base::Plot| (w.grid.xy(x.cell).0 - px, w.grid.xy(x.cell).1 - py);
    let mut spots: Vec<_> = first.iter().map(|x| off(x)).collect();
    spots.sort();
    assert_eq!(spots, [(-3, 2), (0, -4), (3, 2)]);
    let mut types: Vec<_> = first.iter().map(|x| x.t).collect();
    types.sort();
    assert_eq!(types, [0, 1, 2]);
    for x in spaces.iter().filter(|x| x.second) {
        w.players[0].tech &= !(1 << Tech::Tubes as u8);
        assert!(w.check_place(0, kinds[x.t], x.cell, 0, None).is_err(), "closed before the research");
        assert!(w.check_place(0, BK::Granary, x.cell, 0, None).is_err(), "and kept free");
        w.players[0].tech |= 1 << Tech::Tubes as u8;
        assert!(w.check_place(0, kinds[x.t], x.cell, 0, None).is_ok());
    }
    for (i, x) in spaces.iter().enumerate() {
        assert_eq!(w.grid.dist(x.cell, c), PLOT);
        assert_eq!(w.grid.dist(x.lane, c), 2);
        // Neither another barracks nor another building, on the space or beside its middle.
        assert!(w.check_place(0, kinds[(x.t + 1) % 3], x.cell, 0, None).is_err());
        assert!(w.check_place(0, BK::Granary, x.cell, 0, None).is_err());
        assert!(w.check_place(0, BK::Wall, x.lane, 0, None).is_err());
        // The spaces do not touch each other, so that units walk between them.
        assert!(spaces[i + 1..].iter().all(|y| w.grid.dist(x.cell, y.cell) > 3));
        let b = built(w, 0, kinds[x.t], x.cell, 1);
        assert_eq!((w.blds[&b].tube, &w.blds[&b].pipe), (center, &vec![x.lane]));
        assert!(w.check_place(0, BK::Wall, x.lane, 0, None).is_err());
        assert!(w.map.get(x.lane).tube);
    }
    assert!(w.open_plots(&w.blds[&center]).is_empty());
    let alone = built(w, 0, BK::MeleeB, at(w, 40, 40), 1);
    assert_eq!(w.blds[&alone].tube, 0);
    let lane = spaces[0].lane;
    let one = w.on(spaces[0].cell).unwrap().id;
    w.destroy(one);
    assert!(!w.map.get(lane).tube && w.map.get(spaces[1].lane).tube);
    w.destroy(center);
    assert!(w.blds.values().all(|b| b.tube == 0));
    assert!(spaces.iter().all(|x| !w.map.get(x.lane).tube));
}

/// A combining center is built only where all six barracks and their tubes fit around it.
#[test]
fn a_center_needs_room_for_six_barracks() {
    let mut m = arena();
    let w = &mut m.world;
    let c = at(w, 20, 20);
    let ok = |w: &World, c: u32| w.check_place(0, BK::Combining, c, 0, None).is_ok();
    assert!(ok(w, c));
    // The map edge.
    assert!(!ok(w, at(w, 20, 5)) && !ok(w, at(w, 4, 20)));
    assert!(ok(w, at(w, 20, 6)));
    for x in sim::game::base::plots(w.grid, c) {
        // A wall on the way of a tube or on a border cell of a space.
        for q in [x.lane, w.grid.disc(x.cell, 1)[1 + x.face as usize]] {
            let b = built(w, 0, BK::Wall, q, 1);
            assert!(!ok(w, c), "face {}", x.face);
            w.destroy(b);
            w.ruins.clear();
            assert!(ok(w, c));
        }
        // Ground that is not flat, and ground that nobody has seen.
        let top = w.map.get(x.cell).top();
        w.map.at(x.cell).mat[top as usize - 1] = OPEN;
        assert!(!ok(w, c));
        w.map.at(x.cell).mat[top as usize - 1] = SOIL;
        let known = w.players[0].mem.get(x.lane).known;
        w.players[0].mem.at(x.lane).known = 0;
        assert!(!ok(w, c));
        w.players[0].mem.at(x.lane).known = known;
        assert!(ok(w, c));
    }
    // The groups of two centers do not share a space.
    built(w, 0, BK::Combining, c, 1);
    let near = w.grid.disc(c, 14).into_iter().filter(|q| ok(w, *q));
    let mine: Vec<u32> = w.reserved(0).into_iter().collect();
    assert_eq!(mine.len(), 6 * 8);
    for q in near {
        for x in sim::game::base::plots(w.grid, q) {
            assert!(!mine.contains(&x.lane) && w.grid.disc(x.cell, 1).iter().all(|q| !mine.contains(q)));
        }
    }
}

/// The barracks of a center that was destroyed get their tubes back from a new center in its place.
#[test]
fn a_center_is_built_again_among_its_barracks() {
    let mut m = arena();
    let w = &mut m.world;
    let c = at(w, 20, 20);
    let kinds = [BK::MeleeB, BK::MagicB, BK::RangedB];
    let center = built(w, 0, BK::Combining, c, 1);
    let ids: Vec<u32> = sim::game::base::plots(w.grid, c).iter().map(|x| built(w, 0, kinds[x.t], x.cell, 1)).collect();
    w.destroy(center);
    w.ruins.clear();
    assert!(ids.iter().all(|b| w.blds[b].tube == 0));
    assert!(w.check_place(1, BK::Combining, c, 0, None).is_err(), "the barracks of another player are in the way");
    assert!(w.check_place(0, BK::Combining, c, 0, None).is_ok());
    let new = built(w, 0, BK::Combining, c, 1);
    assert!(ids.iter().all(|b| w.blds[b].tube == new));
}

/// Barracks that stand on the other three spaces before the research get their tubes with it.
#[test]
fn the_research_joins_barracks_that_stand() {
    let mut m = arena();
    let w = &mut m.world;
    let c = at(w, 20, 20);
    built(w, 0, BK::Combining, c, 1);
    let x = sim::game::base::plots(w.grid, c).into_iter().find(|x| x.second && x.t == 1).unwrap();
    let b = built(w, 0, BK::MagicB, x.cell, 1);
    w.players[0].tech &= !(1 << Tech::Tubes as u8);
    w.link_tubes();
    assert_eq!(w.blds[&b].tube, 0);
    assert!(w.check_place(0, BK::Wall, x.lane, 0, None).is_err(), "the way of the tube stays free");
    act(&mut m, 0, op::RESEARCH, vec![Tech::Tubes as i32]);
    run(&mut m, 31 * TPS);
    assert!(m.world.has(0, Tech::Tubes));
    assert_ne!(m.world.blds[&b].tube, 0);
}

/// Nothing takes the ground from a space or a tube: neither a building in dug space below it, nor
/// one on the way of the tube while the barracks is not complete.
#[test]
fn the_spaces_stay_free() {
    let mut m = arena();
    let w = &mut m.world;
    let c = at(w, 20, 20);
    let x = sim::game::base::plots(w.grid, c).remove(0);
    let top = w.map.get(c).top();
    // A hall 3 levels high under 2 levels of ground.
    for q in w.grid.disc(x.cell, 1) {
        (top - 5..top - 2).for_each(|l| w.map.at(q).mat[l as usize] = OPEN);
    }
    let low = |w: &World| w.check_place(0, BK::Quarry, x.cell, 0, Some(top - 5)).is_ok();
    assert!(low(w));
    built(w, 0, BK::Combining, c, 1);
    assert!(!low(w));
    w.place(0, BK::MeleeB, x.cell, 0, 1, 0, None, 7).expect("the space is free");
    assert!(w.check_place(0, BK::Wall, x.lane, 0, None).is_err());
}

/// A unit walks around a tube, not through it.
#[test]
fn units_walk_around_a_tube() {
    let mut m = arena();
    let w = &mut m.world;
    let c = at(w, 20, 20);
    let center = built(w, 0, BK::Combining, c, 1);
    let x = w.open_plots(&w.blds[&center])[0];
    built(w, 0, [BK::MeleeB, BK::MagicB, BK::RangedB][x.t], x.cell, 1);
    let sides: Vec<u32> = w.grid.nbs(x.lane).filter(|q| w.map.get(*q).bld == 0).collect();
    // The center and the barracks take the other four cells beside the tube.
    assert_eq!(sides.len(), 2);
    let over = *sides.iter().find(|q| w.grid.dist(**q, sides[0]) == 2).unwrap();
    let u = man(w, 0, [1, 0, 0], sides[0]);
    let to = w.surface(over);
    tell(&mut m, 0, order::MOVE, to as i32, 0, u);
    let mut there = false;
    for _ in 0..40 * TPS {
        run(&mut m, 1);
        let q = m.world.units[&u].cell;
        assert_ne!(q, x.lane, "a unit stands in a tube");
        there |= q == over;
    }
    assert!(there);
}

/// A field does not grow over the spaces of a combining center.
#[test]
fn fields_leave_the_spaces_free() {
    let mut m = arena();
    let w = &mut m.world;
    let center = built(w, 0, BK::Combining, at(w, 20, 20), 1);
    let g = built(w, 0, BK::Granary, at(w, 20, 27), 1);
    act(&mut m, 0, op::FARM, vec![g as i32, 70, 0]);
    run(&mut m, 40 * TPS);
    let w = &m.world;
    assert!(w.blds[&g].farms.iter().map(|f| f.cells.len()).sum::<usize>() > 40);
    assert_eq!(w.open_plots(&w.blds[&center]).len(), 6);
    let kept = w.reserved(0);
    assert!(kept.iter().all(|c| w.map.get(*c).farm == 0));
}

/// §7.1: a bed 1 level lower than the surface of the water leads the water to lower ground, and
/// open land does not.
#[test]
fn a_shallow_bed_leads_water_to_lower_ground() {
    let mut m = arena();
    let w = &mut m.world;
    let g = w.grid;
    let dig = |w: &mut World, c: u32, top: i32| (top..i32::from(G)).for_each(|l| w.map.at(c).mat[l as usize] = OPEN);
    // The surface of the water lies 1 level lower than the land.
    let zero = i32::from(G) - 1;
    // A pond 2 levels deep without a spring, a bed 1 level deep, and a pit 3 levels deep behind it.
    let (pond, pit) = (at(w, 20, 20), at(w, 34, 20));
    for q in g.disc(pond, 3) {
        dig(w, q, zero - 2);
        w.wetten(q, zero - 1);
        w.wetten(q, zero - 2);
    }
    g.disc(pit, 1).iter().for_each(|q| dig(w, *q, zero - 3));
    w.water_on = true;
    let wet = |w: &World| (0..g.len() as u32).map(|c| w.map.get(c).water.count_ones()).sum::<u32>();
    let all = wet(w);
    let full = |w: &World| g.disc(pit, 1).iter().map(|c| w.map.get(*c).water.count_ones()).sum::<u32>();
    for _ in 0..200 {
        w.flow();
    }
    assert_eq!(full(w), 0, "open land keeps the water back");
    (24..33).for_each(|x| dig(w, at(w, x, 20), zero - 1));
    w.water_on = true;
    for _ in 0..200 {
        w.flow();
    }
    assert_eq!(full(w), 14, "the pit is full up to the bed");
    assert_eq!(wet(w), all, "no water is made or lost");
    assert!((0..g.len() as u32).all(|c| w.map.get(c).water >> zero == 0), "no water on the land");
}

/// §7.1: water that stands on open land does not run over it to a pit far away.
#[test]
fn water_on_the_land_stays_there() {
    let mut m = arena();
    let w = &mut m.world;
    let g = w.grid;
    let zero = i32::from(G) - 1;
    let pit = at(w, 34, 20);
    for q in g.disc(pit, 1) {
        (zero - 2..=zero).for_each(|l| w.map.at(q).mat[l as usize] = OPEN);
    }
    let c = at(w, 26, 20);
    w.wetten(c, zero + 1);
    w.water_on = true;
    (0..50).for_each(|_| w.flow());
    assert!(w.map.get(c).wet(zero + 1));
    assert!(g.disc(pit, 1).iter().all(|q| w.map.get(*q).water == 0));
}

/// A site that was paid for by a player who is gone can be finished by an ally's worker.
#[test]
fn the_site_of_an_eliminated_player_is_finished() {
    let mut m = arena();
    let w = &mut m.world;
    for k in [BK::Hospital, BK::TimeTower] {
        let c = at(w, 30, if k == BK::Hospital { 20 } else { 30 });
        let b = w.place(1, k, c, 0, 1, 0, None, 7).unwrap();
        w.blds.get_mut(&b).unwrap().paid = true;
        w.blds.get_mut(&b).unwrap().owner = NOBODY;
        let need = w.blds[&b].need;
        w.build_on(b, need);
        assert!(w.blds[&b].done && w.blds[&b].owner == NOBODY);
    }
}

/// Clicks that reach the server together all count.
#[test]
fn farms_grow_by_every_click() {
    let mut m = arena();
    let c = at(&m.world, 20, 20);
    let b = built(&mut m.world, 0, BK::Granary, c, 1) as i32;
    for _ in 0..3 {
        act(&mut m, 0, op::FARM, vec![b, 7, -1, 1]);
    }
    act(&mut m, 0, op::FARM, vec![b, 0, 1, 1]);
    act(&mut m, 0, op::FARM, vec![b, -7, -1, 1]);
    run(&mut m, 2);
    let x = &m.world.blds[&(b as u32)];
    assert_eq!((x.farm_want, x.method), (14, Method::Intensive));
}

/// No ordinary building locks up time crystals that the player sees (§6.2, §15.5).
#[test]
fn no_building_stands_on_crystals() {
    let mut m = arena();
    let w = &mut m.world;
    let c = at(w, 20, 20);
    let top = w.map.get(c).top() as usize;
    let near = |w: &World, d: i32, k: BK| w.check_place(0, k, at(w, 20 + d, 20), 0, None).is_ok();
    assert!(near(w, 0, BK::Hospital));
    w.map.at(c).mat[top - 1] = CRYSTAL;
    for p in 0..2 {
        w.players[p].mem.at(c).column.mat[top - 1] = CRYSTAL;
    }
    assert!(!near(w, 0, BK::Hospital) && !near(w, 3, BK::Hospital) && !near(w, 3, BK::Center));
    assert!(near(w, 4, BK::Hospital) && near(w, 1, BK::Wall));
    // A pump stands at the rim, but not on the crystals; rubble on them changes nothing.
    assert!(near(w, 1, BK::Pump) && !near(w, 0, BK::Pump));
    w.players[0].mem.at(c).column.mat[top - 1] = CRYSTAL | RUBBLE;
    assert!(!near(w, 3, BK::Hospital));
    // Ground that the player does not know gives no answer away.
    w.players[0].mem.at(c).column.mat[top - 1] = SOIL;
    assert!(near(w, 3, BK::Hospital));
}

/// §5.8: a time tower on the ruins of a neutral tower takes the crystals and ends nobody.
#[test]
fn ruins_of_a_neutral_time_tower_end_nobody() {
    let mut m = arena();
    let w = &mut m.world;
    let c = at(w, 30, 30);
    let old = built(w, 1, BK::TimeTower, c, 1);
    w.blds.get_mut(&old).unwrap().crystals = 80;
    w.change_owner(old, NOBODY);
    w.destroy(old);
    assert!(w.ruins.values().any(|r| r.time_tower == Some(NOBODY) && r.goods[CRYSTALS] > 50));
    built(w, 0, BK::TimeTower, c, 1);
    assert!(w.players.iter().all(|p| p.alive));
}

/// §5.8: a time tower beside the middle of the ruins takes them over too, when a cell at their edge
/// lies lower.
#[test]
fn ruins_are_claimed_from_their_side() {
    let mut m = arena();
    let w = &mut m.world;
    let c = at(w, 30, 30);
    let t = built(w, 1, BK::TimeTower, c, 1);
    w.blds.get_mut(&t).unwrap().crystals = 100;
    w.destroy(t);
    let edge = w.grid.disc(c, 2).into_iter().find(|q| w.grid.dist(*q, c) == 2 && *q < c).unwrap();
    let top = w.map.get(edge).top();
    w.map.at(edge).mat[top as usize - 1] = OPEN;
    for q in w.grid.disc(c, 9) {
        let k = *w.map.get(q);
        let x = w.players[0].mem.at(q);
        (x.column, x.known) = (k, u16::MAX);
    }
    w.players[0].tech |= 1 << Tech::TimeTower as u32;
    w.zones();
    assert!(w.check_place(0, BK::TimeTower, c, 0, None).is_err());
    let side = w.grid.disc(c, 4).into_iter().find(|q| w.check_place(0, BK::TimeTower, *q, 0, None).is_ok());
    let (cells, _) = w.check_place(0, BK::TimeTower, side.expect("a place beside it"), 0, None).unwrap();
    assert!(w.ruin_at(&cells).is_some());
}

/// §11.2: workers without an order open no pit in the spaces of a combining center.
#[test]
fn no_pit_opens_in_the_spaces_of_a_center() {
    for center in [false, true] {
        let mut m = arena();
        let w = &mut m.world;
        let c = at(w, 16, 12);
        let x = sim::game::base::plots(w.grid, c).remove(0);
        let top = w.map.get(c).top();
        w.map.at(x.cell).mat[top as usize - 2] = ORE;
        w.players[0].mem.at(x.cell).column.mat[top as usize - 2] = ORE;
        if center {
            built(w, 0, BK::Combining, c, 1);
        }
        w.players[0].stock[METAL] = 0;
        let hall = at(w, 5, 5);
        (0..3).for_each(|i| drop(worker(w, 0, hall + 4 + i)));
        run(&mut m, 60 * TPS);
        assert_eq!(m.world.map.get(x.cell).top() == top, center, "with a center: {center}");
    }
}
