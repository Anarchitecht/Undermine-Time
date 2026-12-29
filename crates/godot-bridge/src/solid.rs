//! Stone, metal ore and time crystals as solid shapes. Stone and ore are outcrops as in a quarry:
//! blocks between cracks that run in two main directions, in steps of the height of a layer, highest in
//! the middle of the deposit, with loose boulders at its border. Crystals stand up as spikes. The
//! shapes belong to the mesh of the ground, so that they cost no further call of the graphics card
//! (§18.4).

use crate::look::{hash, noise};
use crate::view::Mesh;

pub const STONE: u8 = 2;
pub const CRYSTAL: u8 = 4;
/// Loose stones of broken walls and buildings, and soil that was thrown out of a pit in rock.
pub const RUBBLE: u8 = 7;
/// How deep the ground between the shapes lies.
const BED: f32 = 0.05;
/// The highest block, and the height of a step.
const TALL: f32 = 0.44;
const STEPS: f32 = 3.0;

type P2 = [f32; 2];

/// What the code of a face holds beside the material: bit 3 marks a part of a solid shape, bit 4 a
/// part on a wall, bit 5 the ground of the joints, then 4 bits hold the tone of the piece from 0 to 15,
/// and the rest the direction from which a wall is seen: a wall that is seen from behind is not drawn.
fn code(mat: u8, wall: Option<usize>, bed: bool, tone: f32) -> f32 {
    f32::from(mat)
        + 8.0
        + if wall.is_some() { 16.0 } else { 0.0 }
        + if bed { 32.0 } else { 0.0 }
        + 64.0 * (tone * 15.99).floor()
        + 1024.0 * wall.unwrap_or(0) as f32
}

/// How many seeds of blocks lie in one cell width along the two main directions of the cracks.
const ALONG: f32 = 2.1;
const ACROSS: f32 = 3.3;
/// The main direction of the cracks on the ground, as cosine and sine of 24 degrees.
const TURN: P2 = [0.913_545_5, 0.406_736_6];

/// Rubble consists of smaller pieces than rock.
fn grain(mat: u8) -> f32 {
    if mat == RUBBLE { 1.45 } else { 1.0 }
}

/// The place of the seed (i, j), or none: a missing seed leaves room for larger neighbours.
fn seed(mat: u8, wall: bool, i: i32, j: i32) -> Option<P2> {
    if mat == CRYSTAL {
        return Some([(i as f32 + hash(i, j, 1)) / 3.4, (j as f32 + hash(i, j, 2)) / 3.4]);
    }
    if hash(i, j, 5) < 0.36 {
        return None;
    }
    let size = grain(mat);
    let (a, b) = ((i as f32 + 0.15 + 0.7 * hash(i, j, 1)) / (ALONG * size), (j as f32 + 0.15 + 0.7 * hash(i, j, 2)) / (ACROSS * size));
    Some(if wall { [a, b] } else { [a * TURN[0] - b * TURN[1], a * TURN[1] + b * TURN[0]] })
}

/// The numbers of the seeds around a point.
fn near(mat: u8, wall: bool, p: P2) -> [f32; 2] {
    let size = grain(mat);
    let (p, size) = ([p[0] * size, p[1] * size], 3.4 / size);
    if mat == CRYSTAL {
        [p[0] * size, p[1] * size]
    } else if wall {
        [p[0] * ALONG, p[1] * ACROSS]
    } else {
        [(p[0] * TURN[0] + p[1] * TURN[1]) * ALONG, (p[1] * TURN[0] - p[0] * TURN[1]) * ACROSS]
    }
}

/// The height of the block with the seed at `c`. `deep` tells how far inside the deposit it lies,
/// from 0 at the border to 1.
fn crown(mat: u8, c: P2, deep: f32, random: f32) -> f32 {
    if mat == RUBBLE {
        return 0.02 + 0.17 * random * random;
    }
    // Neighbours often lie in the same layer, but single blocks stand out or are missing.
    let n = 0.6 * noise(c[0] * 0.8, c[1] * 0.8, 4096, 90) + 0.4 * (random * 7.3).fract();
    let step = ((n * 1.9 - 0.45).clamp(0.0, 0.999) * (STEPS + 1.0)).floor() / STEPS;
    // Some blocks have broken away from their layer.
    let broken = if random < 0.22 { 0.45 } else { 1.0 };
    deep * (0.08 + (TALL - 0.14) * step * broken) + 0.04 + 0.08 * (random - 0.5)
}

/// The height at which people stand on the rock of a cell: that of the highest block at their feet.
/// `middle` is the middle of the cell, `deep` as in `Face`.
pub fn rise(mat: u8, middle: P2, deep: &dyn Fn(P2) -> f32) -> f32 {
    if mat == CRYSTAL {
        return 0.12;
    }
    let n = near(mat, false, middle);
    let (x, y) = (n[0].floor() as i32, n[1].floor() as i32);
    let seeds: Vec<(P2, f32)> = (y - 4..=y + 4)
        .flat_map(|j| (x - 4..=x + 4).map(move |i| (i, j)))
        .filter_map(|(i, j)| seed(mat, false, i, j).map(|c| (c, hash(i, j, 7))))
        .collect();
    let at = |p: P2| {
        let far = |c: &P2| (c[0] - p[0]).powi(2) + (c[1] - p[1]).powi(2);
        let best = seeds.iter().min_by(|a, b| far(&a.0).total_cmp(&far(&b.0)));
        best.map_or(0.0, |b| crown(mat, b.0, deep(b.0), b.1))
    };
    [[0.0, 0.0], [0.2, 0.0], [-0.1, 0.17], [-0.1, -0.17]]
        .into_iter()
        .map(|d| at([middle[0] + d[0], middle[1] + d[1]]))
        .fold(0.0, f32::max)
}

/// A flat part of the surface of the ground. A point (a, b) lies at `o + a * u + b * v`; seen from
/// outside, u points to the right and v down.
pub struct Face<'a> {
    pub o: [f32; 3],
    pub u: [f32; 3],
    pub v: [f32; 3],
    /// The corners, clockwise, and for the edge after each whether the same rock goes on behind it.
    pub rim: &'a [P2],
    pub open: &'a [bool],
    /// How far the ground at a point lies out of the plane.
    pub lift: &'a dyn Fn(P2) -> f32,
    /// The direction from which a wall is seen, or none for the ground.
    pub wall: Option<usize>,
    /// How far inside the deposit a point lies, from 0 to 1.
    pub deep: &'a dyn Fn(P2) -> f32,
    pub mat: u8,
    pub cell: [f32; 2],
    pub level: f32,
}

#[derive(Clone, Copy, PartialEq)]
enum Edge {
    /// The same rock goes on.
    Open,
    /// The border of the face.
    Rim,
    /// The joint to the next plate.
    Joint,
}

/// Keeps the part of a clockwise polygon with `n · p <= k`; the new edge gets the mark `e`.
fn clip(poly: &[(P2, Edge)], n: P2, k: f32, e: Edge, out: &mut Vec<(P2, Edge)>) {
    out.clear();
    let d = |p: P2| n[0] * p[0] + n[1] * p[1] - k;
    for (i, &(p, mark)) in poly.iter().enumerate() {
        let q = poly[(i + 1) % poly.len()].0;
        let (a, b) = (d(p), d(q));
        let cross = || {
            let t = a / (a - b);
            [p[0] + (q[0] - p[0]) * t, p[1] + (q[1] - p[1]) * t]
        };
        if a <= 0.0 {
            out.push((p, mark));
            if b > 0.0 {
                out.push((cross(), e));
            }
        } else if b <= 0.0 {
            out.push((cross(), mark));
        }
    }
}

impl Face<'_> {
    fn at(&self, p: P2, h: f32) -> [f32; 3] {
        let (u, v) = (self.u, self.v);
        // The outer direction is v × u.
        let n = [v[1] * u[2] - v[2] * u[1], v[2] * u[0] - v[0] * u[2], v[0] * u[1] - v[1] * u[0]];
        let h = h + (self.lift)(p);
        core::array::from_fn(|i| self.o[i] + p[0] * u[i] + p[1] * v[i] + h * n[i])
    }

    /// A triangle; `h` holds the height of each corner, `s` the shade from 0 (none) to 1.
    fn tri(&self, m: &mut Mesh, p: [P2; 3], h: [f32; 3], s: [f32; 3], code: f32) {
        let from = m.code.len();
        m.tri(core::array::from_fn(|i| self.at(p[i], h[i])), self.cell, [code, self.level]);
        // The shade of a corner is the fraction beside the level.
        for (k, s) in m.code[from..].iter_mut().zip(s) {
            k[1] += 0.4 * s;
        }
    }

    fn quad(&self, m: &mut Mesh, p: [P2; 4], h: [f32; 4], s: [f32; 4], code: f32) {
        self.tri(m, [p[0], p[1], p[2]], [h[0], h[1], h[2]], [s[0], s[1], s[2]], code);
        self.tri(m, [p[0], p[2], p[3]], [h[0], h[2], h[3]], [s[0], s[2], s[3]], code);
    }

    /// Puts the shapes of the material on the face, and the ground between them.
    pub fn build(&self, m: &mut Mesh) {
        let gem = self.mat == CRYSTAL;
        let n = self.rim.len();
        // The ground of the joints, and the faces from it up to the border.
        let mid = self.rim.iter().fold([0.0; 2], |a, p| [a[0] + p[0] / n as f32, a[1] + p[1] / n as f32]);
        let bed = code(self.mat, self.wall, true, 0.0);
        for i in 0..n {
            let (a, b) = (self.rim[i], self.rim[(i + 1) % n]);
            self.tri(m, [mid, a, b], [-BED; 3], [1.0; 3], bed);
            if !self.open[i] {
                self.quad(m, [a, b, b, a], [0.0, 0.0, -BED, -BED], [0.3, 0.3, 1.0, 1.0], bed);
            }
        }
        let wall = self.wall.is_some();
        let (mut lo, mut hi) = ([f32::MAX; 2], [f32::MIN; 2]);
        for p in self.rim {
            let q = near(self.mat, wall, *p);
            for i in 0..2 {
                lo[i] = lo[i].min(q[i]);
                hi[i] = hi[i].max(q[i]);
            }
        }
        let [x0, y0] = lo.map(|v| v.floor() as i32 - 2);
        let [x1, y1] = hi.map(|v| v.floor() as i32 + 2);
        // Seeds that can touch a block of this face.
        let seeds: Vec<(i32, i32, P2)> = (y0 - 2..=y1 + 2)
            .flat_map(|j| (x0 - 2..=x1 + 2).map(move |i| (i, j)))
            .filter_map(|(i, j)| seed(self.mat, wall, i, j).map(|c| (i, j, c)))
            .collect();
        let (mut poly, mut next) = (Vec::new(), Vec::new());
        {
            for &(i, j, c) in &seeds {
                let r = |x: u32| hash(i, j, x);
                let deep = if gem { 1.0 } else { (self.deep)(c) };
                poly.clear();
                // A spike belongs to one cell alone; a block goes on in the next one.
                poly.extend(self.rim.iter().zip(self.open).map(|(p, o)| (*p, if *o && !gem { Edge::Open } else { Edge::Rim })));
                // At the border of a deposit lie loose boulders.
                let gap = if gem { 0.008 } else { 0.010 + 0.055 * (1.0 - deep) * r(6) };
                for &(x, y, q) in &seeds {
                    if (x, y) == (i, j) || poly.is_empty() {
                        continue;
                    }
                    let d = [q[0] - c[0], q[1] - c[1]];
                    let l = (d[0] * d[0] + d[1] * d[1]).sqrt().max(1e-4);
                    let n = [d[0] / l, d[1] / l];
                    clip(&poly, n, n[0] * c[0] + n[1] * c[1] + 0.5 * l - gap, Edge::Joint, &mut next);
                    std::mem::swap(&mut poly, &mut next);
                }
                // Corners that lie in one point would give faces without a direction.
                let same = |a: P2, b: P2| (a[0] - b[0]).abs() + (a[1] - b[1]).abs() < 0.004;
                next.clear();
                for (i, p) in poly.iter().enumerate() {
                    if !same(p.0, poly[(i + 1) % poly.len()].0) {
                        next.push(*p);
                    }
                }
                std::mem::swap(&mut poly, &mut next);
                let area = (0..poly.len()).fold(0.0, |s, i| {
                    let (a, b) = (poly[i].0, poly[(i + 1) % poly.len()].0);
                    s + 0.5 * (a[0] * b[1] - a[1] * b[0])
                });
                // A splinter at the border is left out, but not one half of a larger block.
                if poly.len() < 3 || area < 0.0025 && poly.iter().all(|p| p.1 != Edge::Open) {
                    continue;
                }
                if gem {
                    self.spike(m, &poly, mid, r);
                } else {
                    self.block(m, &poly, c, deep, r);
                }
            }
        }
    }

    /// A block with a tilted top and broken edges. The heights and the rim of the top depend only on the
    /// point and the seed, so that the two halves of a block on both sides of a border fit together.
    fn block(&self, m: &mut Mesh, poly: &[(P2, Edge)], seed: P2, deep: f32, r: impl Fn(u32) -> f32) {
        let n = poly.len();
        let half = poly.iter().any(|p| p.1 == Edge::Open);
        // A piece without another half shrinks towards its own middle.
        let c = if half {
            seed
        } else {
            poly.iter().fold([0.0; 2], |a, p| [a[0] + p.0[0] / n as f32, a[1] + p.0[1] / n as f32])
        };
        let wall = self.wall.is_some();
        let up = if wall { 0.02 + 0.09 * r(7) } else { crown(self.mat, seed, deep, r(7)) };
        // All layers of the rock lean to the same side; a loose boulder leans anyhow.
        let loose = 0.16 + 0.35 * (1.0 - deep);
        let lean = if wall { [0.0; 2] } else { [0.07, 0.05] };
        let tilt = [lean[0] + loose * (r(8) - 0.5), lean[1] + loose * (r(9) - 0.5)];
        let h = |p: P2| (up + tilt[0] * (p[0] - seed[0]) + tilt[1] * (p[1] - seed[1])).max(-0.03);
        let cut = 0.018 + 0.03 * r(10) + 0.03 * (1.0 - deep);
        let low = |p: P2| (h(p) - 0.6 * cut - 0.02 * hash((p[0] * 50.0).round() as i32, (p[1] * 50.0).round() as i32, 11)).max(-0.04);
        // The same share for all corners, so that thin pieces do not turn inside out.
        let small = 1.0 - cut * 3.6;
        let top = |i: usize| -> P2 {
            let q = core::array::from_fn(|k| c[k] + (poly[i].0[k] - c[k]) * small);
            if half { q } else { self.within(q) }
        };
        let code = code(self.mat, self.wall, false, r(3));
        for i in 1..n - 1 {
            let p = [top(0), top(i), top(i + 1)];
            self.tri(m, p, p.map(h), [0.0; 3], code);
        }
        for i in 0..n {
            let j = (i + 1) % n;
            if poly[i].1 != Edge::Open {
                let (p, q, a, b) = (poly[i].0, poly[j].0, top(i), top(j));
                self.quad(m, [a, p, q, b], [h(a), low(p), low(q), h(b)], [0.0, 0.10, 0.10, 0.0], code);
                // Behind the plane of a wall lies the next prism.
                let foot = if wall && poly[i].1 == Edge::Rim { 0.0 } else { -BED };
                let (x, y) = (low(p).max(foot), low(q).max(foot));
                self.quad(m, [p, p, q, q], [x, foot, foot, y], [0.2, 1.0, 1.0, 0.2], code);
            }
        }
    }

    /// Moves a point that lies beyond the border of the face back to it. The middle of a plate can lie
    /// in the next cell, so that its top shrinks out of the face.
    fn within(&self, mut p: P2) -> P2 {
        let n = self.rim.len();
        for i in (0..n).filter(|i| !self.open[*i]) {
            let (a, b) = (self.rim[i], self.rim[(i + 1) % n]);
            let e = [b[0] - a[0], b[1] - a[1]];
            let l = (e[0] * e[0] + e[1] * e[1]).sqrt().max(1e-6);
            // The outer side of a clockwise border.
            let out = [e[1] / l, -e[0] / l];
            let far = (p[0] - a[0]) * out[0] + (p[1] - a[1]) * out[1];
            if far > 0.0 {
                p = [p[0] - far * out[0], p[1] - far * out[1]];
            }
        }
        p
    }

    /// A crystal with a waist and a point.
    fn spike(&self, m: &mut Mesh, poly: &[(P2, Edge)], cell: P2, r: impl Fn(u32) -> f32) {
        let n = poly.len();
        let mid = poly.iter().fold([0.0; 2], |a, p| [a[0] + p.0[0] / n as f32, a[1] + p.0[1] / n as f32]);
        let far = |a: P2, b: P2| ((a[0] - b[0]).powi(2) + (a[1] - b[1]).powi(2)).sqrt();
        let wide = poly.iter().map(|p| far(p.0, mid)).sum::<f32>() / n as f32;
        // Low in the middle of a cell, where people stand and things lie.
        let most = if self.wall.is_some() { 0.24 } else { 0.10 + 0.34 * ((far(mid, cell) - 0.16) / 0.22).clamp(0.0, 1.0) };
        let tall = (wide * (1.5 + 1.7 * r(7))).min(most * (0.7 + 0.3 * r(6)));
        let waist = 0.62 + 0.12 * r(8);
        let code = code(self.mat, self.wall, false, r(3));
        let foot = |i: usize| poly[i % n].0;
        let half = |i: usize| {
            let p = foot(i);
            [mid[0] + (p[0] - mid[0]) * waist, mid[1] + (p[1] - mid[1]) * waist]
        };
        let h = tall * 0.62;
        let base = if self.wall.is_some() { 0.0 } else { -BED };
        // The point leans towards a corner of the waist, and stays above the waist.
        let (to, lean) = (half((r(9) * n as f32) as usize), 0.7 * r(10));
        let tip = [mid[0] + (to[0] - mid[0]) * lean, mid[1] + (to[1] - mid[1]) * lean];
        for i in 0..n {
            self.quad(m, [half(i), foot(i), foot(i + 1), half(i + 1)], [h, base, base, h], [0.35, 1.0, 1.0, 0.35], code);
            self.tri(m, [tip, half(i), half(i + 1)], [tall, h, h], [0.0, 0.35, 0.35], code);
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use std::collections::BTreeSet;

    const HEX: [P2; 6] = [[0.5, -0.288_675], [0.5, 0.288_675], [0.0, 0.577_35], [-0.5, 0.288_675], [-0.5, -0.288_675], [0.0, -0.577_35]];

    fn hex(mat: u8, x: f32, open: [bool; 6]) -> Mesh {
        let mut m = Mesh::default();
        Face {
            o: [0.0; 3],
            u: [1.0, 0.0, 0.0],
            v: [0.0, 0.0, 1.0],
            rim: &HEX.map(|p| [p[0] + x, p[1] + 20.0]),
            open: &open,
            lift: &|_| 5.0,
            wall: None,
            deep: &|_| 0.7,
            mat,
            cell: [7.0, 9.0],
            level: 107.0,
        }
        .build(&mut m);
        m
    }

    /// The shapes stay on their cell and near its surface, and nothing is upside down.
    #[test]
    fn shapes_stay_on_their_face() {
        for mat in [STONE, 3, CRYSTAL, RUBBLE] {
            for k in 0..200 {
                let x = k as f32 + 0.5;
                let m = hex(mat, x, [false; 6]);
                assert!((60..1500).contains(&m.v.len()), "{} corners", m.v.len());
                for p in &m.v {
                    let (a, b) = (p[0] - x, p[2] - 20.0);
                    let far = a.abs().max((a * 0.5 + b * 0.866_025_4).abs()).max((a * 0.5 - b * 0.866_025_4).abs());
                    assert!(far < 0.501, "material {mat}, map {k}: {far}");
                    assert!(p.iter().all(|x| x.is_finite()));
                    let tall = if mat == CRYSTAL { 0.45 } else { TALL + 0.1 };
                    assert!((5.0 - BED - 0.001..5.0 + tall).contains(&p[1]), "{}", p[1]);
                }
                for (n, p) in m.n.iter().zip(&m.v) {
                    assert!(n[1] > -0.35, "material {mat}, map {k}: {n:?} at {p:?}");
                }
                assert!(m.code.iter().all(|c| c[0] as i32 & 7 == i32::from(mat) && (c[1] + 0.5).floor() == 107.0));
            }
        }
    }

    /// A block that lies on two cells has the same corners on both sides of the border.
    #[test]
    fn blocks_go_on_in_the_next_cell() {
        let (mut crossed, mut missing) = (0, 0);
        for k in 0..100 {
            let x = k as f32 + 0.5;
            let mut at = [false; 6];
            at[0] = true;
            let left = hex(STONE, x, at);
            let mut at = [false; 6];
            at[3] = true;
            let right = hex(STONE, x + 1.0, at);
            // Corners in the plane of the border, away from its two ends.
            let on = |m: &Mesh| -> BTreeSet<(i32, i32)> {
                m.v.iter()
                    .filter(|p| (p[0] - x - 0.5).abs() < 0.0005 && (p[2] - 20.0).abs() < 0.24 && p[1] > 5.0 - BED + 0.001)
                    .map(|p| ((p[1] * 500.0).round() as i32, (p[2] * 500.0).round() as i32))
                    .collect()
            };
            let (a, b) = (on(&left), on(&right));
            crossed += usize::from(!a.is_empty());
            let near = |s: &BTreeSet<(i32, i32)>, p: &(i32, i32)| s.iter().any(|q| (q.0 - p.0).abs() < 3 && (q.1 - p.1).abs() < 3);
            // A half that would be thinner than 0.004 is left out.
            let alone = a.iter().filter(|p| !near(&b, p)).count() + b.iter().filter(|p| !near(&a, p)).count();
            assert!(alone <= 2, "map {k}: {a:?} {b:?}");
            missing += alone;
        }
        assert!(crossed > 60 && missing < 12, "{crossed} {missing}");
    }

    /// A wall looks out of the ground, not into it.
    #[test]
    fn a_wall_looks_outwards() {
        for mat in [STONE, 3, CRYSTAL, RUBBLE] {
            let mut m = Mesh::default();
            Face {
                o: [0.0; 3],
                u: [0.0, 0.0, 1.0],
                v: [0.0, -1.0, 0.0],
                rim: &[[0.0, -3.6], [0.577, -3.6], [0.577, -3.0], [0.0, -3.0]],
                open: &[false; 4],
                lift: &|_| 0.0,
                wall: Some(3),
                deep: &|_| 0.7,
                mat,
                cell: [0.0; 2],
                level: 5.0,
            }
            .build(&mut m);
            assert!(m.n.iter().all(|n| n[0] < 0.35), "material {mat}");
            assert!(m.v.iter().any(|p| p[0] < -0.01) && m.v.iter().all(|p| p[0] < BED + 0.001));
            assert!(m.v.iter().all(|p| (-0.001..0.578).contains(&p[2]) && (2.999..3.601).contains(&p[1])));
        }
    }
}
