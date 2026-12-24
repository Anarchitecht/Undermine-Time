use super::*;
use sim::game::grid::Grid;
use sim::game::mapgen::{MapSetup, make};

/// §3.2: every seat has the same sources at nearly the same distances, for every number of
/// players.
#[test]
fn maps_are_fair_for_every_seat() {
    for players in 2..=8usize {
        for number in 0..6 {
            let size = if players > 4 { 128 } else { 96 };
            let g = Grid { w: size, h: size };
            let m = make(&MapSetup { number, w: size, h: size, players, spring: 19 });
            // The site of a player is the free place nearest to its entry; the sources of a seat
            // are those that lie nearest to it.
            let sites = sim::game::mapgen::sites(g, players).0;
            let near = |c: u32| (0..players).min_by_key(|p| g.dist(sites[*p], c)).unwrap();
            for mat in [STONE, ORE, CRYSTAL] {
                let mut far = vec![Vec::new(); players];
                for (c, _) in m.lodes.iter().filter(|l| l.1 == mat) {
                    let p = near(*c);
                    far[p].push(g.dist(sites[p], *c));
                }
                far.iter_mut().for_each(|f| f.sort_unstable());
                for f in &far {
                    assert_eq!(f.len(), far[0].len(), "{players} players, map {number}: {far:?}");
                    assert!(!f.is_empty(), "{players} players, map {number}: no source of {mat}");
                    assert!(f[0].abs_diff(far[0][0]) <= 2, "{players} players, map {number}, {mat}: {far:?}");
                }
            }
            let mut wet = vec![0; players];
            for (c, _) in &m.springs {
                wet[near(*c)] += 1;
            }
            // A spring has 19 cells; one between two seats has cells nearer to either.
            assert!(wet.iter().all(|n: &i32| n.abs_diff(wet[0]) < 10 && *n > 0), "{players} players, map {number}: {wet:?}");
        }
    }
}
