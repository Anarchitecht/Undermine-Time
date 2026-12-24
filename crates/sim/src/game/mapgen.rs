//! The map generator (§3.2, §8.5, §15.5, cards HX33).

use super::grid::{Grid, Shared};
use super::tune::*;
use super::world::*;
use alloc::vec::Vec;

/// What match setup chooses about the map.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct MapSetup {
    pub number: u32,
    pub w: i32,
    pub h: i32,
    pub players: usize,
    pub spring: i32,
}

struct Rng(u64);
impl Rng {
    fn below(&mut self, n: i32) -> i32 {
        self.0 = self.0.wrapping_add(0x9E37_79B9_7F4A_7C15);
        let mut z = self.0;
        z = (z ^ (z >> 30)).wrapping_mul(0xBF58_476D_1CE4_E5B9);
        z = (z ^ (z >> 27)).wrapping_mul(0x94D0_49BB_1331_11EB);
        ((z ^ (z >> 31)) % n.max(1) as u64) as i32
    }
}

/// The images of a cell under the symmetry of the map: one for each player.
fn images(g: Grid, players: usize, c: u32) -> Vec<u32> {
    let (x, y) = g.xy(c);
    let fold = |x: i32, y: i32| if y & 1 == 1 { (g.w - 2 - x).max(0) } else { g.w - 1 - x };
    match players {
        2 => [Some(c), g.at(g.w - 1 - x, g.h - 1 - y)].into_iter().flatten().collect(),
        4 => [
            Some(c),
            g.at(fold(x, y), y),
            g.at(fold(x, y), g.h - 1 - y),
            g.at(x, g.h - 1 - y),
        ]
        .into_iter()
        .flatten()
        .collect(),
        _ => alloc::vec![c],
    }
}

/// Smooth random heights in hundredths of a level, from a lattice of random numbers.
fn noise(g: Grid, r: &mut Rng, cell: i32, amp: i32) -> Vec<i32> {
    let (lw, lh) = (g.w / cell + 2, g.h / cell + 2);
    let l: Vec<i32> = (0..lw * lh).map(|_| r.below(2 * amp + 1) - amp).collect();
    let s = |t: i32| t * t * (3 * cell - 2 * t) / (cell * cell);
    (0..g.w * g.h)
        .map(|i| {
            let (x, y) = (i % g.w, i / g.w);
            let (a, b) = (x / cell, y / cell);
            let (u, v) = (s(x % cell), s(y % cell));
            let p = |i: i32, j: i32| l[((b + j) * lw + a + i) as usize];
            let top = p(0, 0) * (cell - u) + p(1, 0) * u;
            let bot = p(0, 1) * (cell - u) + p(1, 1) * u;
            (top * (cell - v) + bot * v) / (cell * cell)
        })
        .collect()
}

pub struct Made {
    pub map: Shared<Column>,
    pub springs: Vec<(u32, u8)>,
    pub entries: Vec<u32>,
    /// The middle of each outcropping, with its material: a lode lies under it.
    pub lodes: Vec<(u32, u8)>,
}

pub fn make(s: &MapSetup) -> Made {
    let g = Grid { w: s.w, h: s.h };
    let mut r = Rng(u64::from(s.number) * 7919 + s.players as u64);
    let (a, b) = (noise(g, &mut r, 24, 330), noise(g, &mut r, 9, 110));
    let sym = |c: u32| images(g, s.players, c).into_iter().min().unwrap_or(c) as usize;
    // Heights as floor numbers: level 0 is floor 8.
    let mut top: Vec<i32> = (0..g.len() as u32)
        .map(|c| {
            let v = a[sym(c)] + b[sym(c)];
            let v = if v > 100 { (v - 100) / 70 + 1 } else { 0 };
            ZERO + 1 + v.min(6)
        })
        .collect();

    // The base site of each player, and its entry point on the edge.
    let (sites, entries) = sites(g, s.players);
    let flat = |top: &mut Vec<i32>, c: u32, n: i32| {
        for q in g.disc(c, n) {
            top[q as usize] = ZERO + 1;
        }
    };
    for &c in &sites {
        flat(&mut top, c, 13);
    }

    // Places of the sources, for the first share or for each share by itself.
    let shares: Vec<usize> =
        if matches!(s.players, 2 | 4) { alloc::vec![0] } else { (0..s.players).collect() };
    let mut used: Vec<(u32, i32)> = sites.iter().map(|c| (*c, 7)).collect();
    let mut springs = Vec::new();
    // Kind, distance from the site, room it needs.
    // 0 spring, 1 forage, 2 forest, 3 stone, 4 ore, 5 crystal.
    let wish: &[(i32, i32, i32, i32)] = &[
        (0, 14, 17, 6),
        (1, 7, 11, 3),
        (1, 9, 14, 3),
        (2, 10, 14, 4),
        (2, 12, 18, 4),
        (3, 10, 14, 3),
        (4, 11, 15, 3),
        (5, 16, 21, 2),
        (1, 20, 30, 3),
        (2, 20, 34, 5),
        (2, 24, 40, 5),
        (3, 24, 38, 3),
        (4, 24, 38, 3),
        (5, 28, 44, 2),
        (0, 28, 44, 6),
        (2, 30, 50, 5),
    ];
    let mut put: Vec<(i32, u32)> = Vec::new();
    for &(kind, lo, hi, room) in wish {
        let before = (used.len(), put.len());
        // Shares that are placed one by one get this source at the same distance.
        let (lo, hi) = if shares.len() > 1 {
            let d = lo + r.below(hi - lo + 1);
            (d, d + 1)
        } else {
            (lo, hi)
        };
        let mut all = true;
        for &sh in &shares {
            let site = sites[sh];
            let m = room + 2;
            // The cells of a place and its images, if the source fits there.
            let fits = |c: u32, used: &[(u32, i32)]| {
                let d = g.dist(c, site);
                let (x, y) = g.xy(c);
                if x < m || y < m || x >= g.w - m || y >= g.h - m {
                    return None;
                }
                let im = images(g, s.players, c);
                let clear = im.iter().all(|i| used.iter().all(|(q, k)| g.dist(*i, *q) > k + room))
                    && im.iter().enumerate().all(|(i, p)| {
                        im.iter().skip(i + 1).all(|q| g.dist(*p, *q) > 2 * room)
                    });
                // The nearest site must be the own one, so that every share keeps its sources.
                // Shares that are placed one by one keep clearly away from the next player.
                let gap = if shares.len() > 1 { 4 } else { 0 };
                let own = sites.iter().all(|q| *q == site || g.dist(*q, c) >= d + gap);
                (clear && own).then_some(im)
            };
            let mut found = None;
            for _ in 0..400 {
                let (sx, sy) = g.xy(site);
                let (dx, dy) = (r.below(2 * hi + 1) - hi, r.below(2 * hi + 1) - hi);
                let Some(c) = g.at(sx + dx, sy + dy) else { continue };
                if (lo..=hi).contains(&g.dist(c, site)) {
                    found = fits(c, &used);
                    if found.is_some() {
                        break;
                    }
                }
            }
            if found.is_none() {
                // No luck: the place of the share whose distance is nearest to the wish.
                let far = |c: u32| {
                    let d = g.dist(c, site);
                    (lo - d).max(d - hi).max(0)
                };
                let mut near: Vec<u32> = (0..g.len() as u32).collect();
                near.sort_by_key(|c| (far(*c), *c));
                found = near.into_iter().find_map(|c| fits(c, &used));
            }
            match found {
                Some(im) => {
                    for i in im {
                        used.push((i, room));
                        put.push((kind, i));
                    }
                }
                None => all = false,
            }
        }
        if !all {
            // Every player has the same number of each source, or nobody has it.
            used.truncate(before.0);
            put.truncate(before.1);
        }
    }
    for &(kind, c) in &put {
        if kind == 0 {
            flat(&mut top, c, 7);
            for q in g.disc(c, 6) {
                let d = g.dist(q, c);
                top[q as usize] = if d <= spring_radius(s.spring) { ZERO - 1 } else { ZERO + 1 };
            }
            let n = g.disc(c, spring_radius(s.spring));
            springs.extend(n.iter().take(s.spring as usize).map(|q| (*q, 0u8)));
        } else if kind >= 3 {
            flat(&mut top, c, 3);
        }
    }
    // No slope of soil is steeper than 1 level per cell (§6.3).
    loop {
        let mut changed = false;
        for c in 0..g.len() as u32 {
            let low = g.nbs(c).map(|q| top[q as usize]).min().unwrap_or(15) + 1;
            if top[c as usize] > low {
                top[c as usize] = low;
                changed = true;
            }
        }
        if !changed {
            break;
        }
    }

    let mut map = Shared::new(g.len(), Column::ground(ZERO + 1));
    for c in 0..g.len() as u32 {
        *map.at(c) = Column::ground(top[c as usize]);
    }
    let cap = (g.len() as i32 / s.players as i32 * DEPOSIT_CAP_PM / 1000).max(20);
    let lode = |map: &mut Shared<Column>, c: u32, li: i32, mat: u8, n: i32| {
        let mut left = n;
        for q in g.disc(c, 20) {
            let x = map.at(q);
            if left > 0 && li < x.top() && x.mat[li as usize] == SOIL {
                x.mat[li as usize] = mat;
                left -= 1;
            }
            if left == 0 {
                break;
            }
        }
    };
    for &(kind, c) in &put {
        match kind {
            0 => {
                for q in g.disc(c, spring_radius(s.spring)) {
                    map.at(q).water = 1 << (ZERO - 1);
                }
            }
            1 => {
                for q in g.disc(c, 1) {
                    map.at(q).forage = FORAGE as u16;
                }
            }
            2 => {
                for q in g.disc(c, 4) {
                    let d = g.dist(q, c);
                    if map.get(q).water == 0 && (d < 4 || r.below(3) > 0) && map.get(q).forage == 0 {
                        map.at(q).tree = WILD_TREE as u16;
                    }
                }
            }
            _ => {
                let mat = [STONE, ORE, CRYSTAL][kind as usize - 3];
                let t = map.get(c).top();
                for q in g.disc(c, i32::from(kind != 5)) {
                    let x = map.at(q);
                    if x.top() == t {
                        x.mat[t as usize] = mat;
                    }
                }
                for li in 0..t {
                    let d = (ZERO - li).max(0);
                    lode(&mut map, c, li, mat, (DEPOSIT_S0 << d).min(cap) / if kind == 5 { 4 } else { 1 });
                }
            }
        }
    }
    // Pockets that lie fully underground (§15.5).
    for mat in [STONE, ORE, CRYSTAL] {
        for _ in 0..POCKETS {
            // Every share gets a pocket of this material at this level.
            let d = 3 + r.below(5);
            for sh in &shares {
                let mine = |c: u32| {
                    let own = g.dist(c, sites[*sh]);
                    own >= 8 && sites.iter().all(|q| g.dist(*q, c) >= own)
                };
                let c = (0..400).map(|_| r.below(g.len() as i32) as u32).find(|c| mine(*c)).unwrap_or(sites[*sh]);
                for i in images(g, s.players, c) {
                    lode(&mut map, i, ZERO - d, mat, (DEPOSIT_S0 << d).min(cap / 2) / if mat == CRYSTAL { 4 } else { 1 });
                }
            }
        }
    }
    // A thin wood over the wild parts of the map.
    let wood = noise(g, &mut r, 11, 100);
    for c in 0..g.len() as u32 {
        let near = sites.iter().any(|q| g.dist(*q, c) < 12) || used.iter().any(|(q, k)| g.dist(*q, c) <= k + 1);
        let x = map.at(c);
        let t = x.top() as usize;
        if wood[sym(c)] > 42 && !near && x.water == 0 && x.tree == 0 && x.mat[t - 1] == SOIL {
            x.tree = WILD_TREE as u16;
        }
    }
    springs.sort_unstable();
    springs.dedup();
    let lodes =
        put.iter().filter(|x| x.0 >= 3).map(|x| (x.1, [STONE, ORE, CRYSTAL][x.0 as usize - 3])).collect();
    Made { map, springs, entries, lodes }
}

/// The radius of the pool of a spring of `n` cells.
fn spring_radius(n: i32) -> i32 {
    (0..9).find(|r| 3 * r * (r + 1) + 1 >= n).unwrap_or(8).min(6)
}

/// The base sites and the entry points of the players, evenly spread.
pub fn sites(g: Grid, players: usize) -> (Vec<u32>, Vec<u32>) {
    let at = |x: i32, y: i32| g.at(x.clamp(0, g.w - 1), y.clamp(0, g.h - 1)).unwrap_or(0);
    match players {
        2 => {
            let a = at(g.w / 4, g.h / 4);
            let e = at(0, g.h / 4);
            (images(g, 2, a), images(g, 2, e))
        }
        4 => {
            let a = at(g.w / 4, g.h / 4);
            let e = at(0, g.h / 4);
            (images(g, 4, a), images(g, 4, e))
        }
        n => {
            // Points at equal steps along a rectangle inside the map, and on its edge.
            let walk = |m: i32, k: usize| {
                let (w, h) = (g.w - 2 * m - 1, g.h - 2 * m - 1);
                let t = 2 * (w + h) * k as i32 / n as i32 + w / 2;
                let t = t % (2 * (w + h));
                let (x, y) = if t < w {
                    (t, 0)
                } else if t < w + h {
                    (w, t - w)
                } else if t < 2 * w + h {
                    (2 * w + h - t, h)
                } else {
                    (0, 2 * (w + h) - t)
                };
                at(m + x, m + y)
            };
            let m = g.w.min(g.h) / 6;
            ((0..n).map(|k| walk(m, k)).collect(), (0..n).map(|k| walk(0, k)).collect())
        }
    }
}
