//! What only the picture needs: patterns that repeat, computed once so that the shaders read them
//! instead of computing them for every pixel, and the lists of plants (§18.4).

use crate::view::{CHUNK, Known, LEVEL};

/// Patterns repeat after this many plates.
const PERIOD: i32 = 16;

pub fn hash(x: i32, y: i32, k: u32) -> f32 {
    let mut h = (x as u32).wrapping_mul(0x9E37_79B1) ^ (y as u32).wrapping_mul(0x85EB_CA77) ^ k.wrapping_mul(0xC2B2_AE3D);
    h = (h ^ (h >> 15)).wrapping_mul(0x2C1B_3C6D);
    h = (h ^ (h >> 12)).wrapping_mul(0x297A_2D39);
    ((h ^ (h >> 15)) & 0xFFFF) as f32 / 65535.0
}

/// Smooth noise that repeats after `n` steps.
pub fn noise(x: f32, y: f32, n: i32, k: u32) -> f32 {
    let (i, j) = (x.floor() as i32, y.floor() as i32);
    let s = |t: f32| t * t * (3.0 - 2.0 * t);
    let (u, v) = (s(x - x.floor()), s(y - y.floor()));
    let h = |a: i32, b: i32| hash(a.rem_euclid(n), b.rem_euclid(n), k);
    let (a, b) = (h(i, j) + (h(i + 1, j) - h(i, j)) * u, h(i, j + 1) + (h(i + 1, j + 1) - h(i, j + 1)) * u);
    a + (b - a) * v
}

/// Two pictures of `size` × `size` pixels with 4 bytes for each. First, soil: soft noise, fine
/// noise, and the slope in x and y, 128 being level. Second, rock: distance to the border of an
/// angular plate, number of the plate, and the slope.
pub fn patterns(size: usize) -> (Vec<u8>, Vec<u8>) {
    let n = size * size;
    let (mut soil, mut rock) = (vec![0f32; n], vec![0f32; n]);
    let (mut v, mut w) = (Vec::with_capacity(n), Vec::with_capacity(n));
    let step = PERIOD as f32 / size as f32;
    for py in 0..size {
        for px in 0..size {
            let (x, y) = (px as f32 * step, py as f32 * step);
            let mut soft = 0.0;
            for (o, w) in [(1, 0.5), (2, 0.25), (4, 0.15), (8, 0.10)] {
                soft += w * noise(x * o as f32, y * o as f32, PERIOD * o, 10 + o as u32);
            }
            let (i, j) = (x.floor() as i32, y.floor() as i32);
            let (mut d0, mut d1, mut id) = (9.0f32, 9.0f32, 0.0);
            for cy in j - 1..=j + 1 {
                for cx in i - 1..=i + 1 {
                    let (wx, wy) = (cx.rem_euclid(PERIOD), cy.rem_euclid(PERIOD));
                    let ox = cx as f32 + hash(wx, wy, 1) - x;
                    let oy = cy as f32 + hash(wx, wy, 2) - y;
                    let d = (ox * ox + oy * oy).sqrt();
                    if d < d0 {
                        (d1, d0, id) = (d0, d, hash(wx, wy, 3));
                    } else if d < d1 {
                        d1 = d;
                    }
                }
            }
            let edge = d1 - d0;
            let fine = noise(x * 6.0, y * 6.0, PERIOD * 6, 4) * 0.6 + noise(x * 14.0, y * 14.0, PERIOD * 14, 5) * 0.4;
            let at = py * size + px;
            soil[at] = soft + fine * 0.12;
            rock[at] = (edge / 0.22).min(1.0) * 0.30 + id * 0.22 + soft * 0.10;
            let byte = |v: f32| (v.clamp(0.0, 1.0) * 255.0) as u8;
            v.push([byte(soft), byte(fine)]);
            w.push([byte(edge), byte(id)]);
        }
    }
    let slope = |h: &[f32], x: usize, y: usize, k: f32| {
        let at = |x: usize, y: usize| h[(y % size) * size + x % size];
        let (dx, dy) = (at(x + 1, y) - at(x + size - 1, y), at(x, y + 1) - at(x, y + size - 1));
        [dx, dy].map(|d| (128.0 - d * k / (2.0 * step) * 127.0).clamp(0.0, 255.0) as u8)
    };
    let (mut a, mut b) = (Vec::with_capacity(4 * n), Vec::with_capacity(4 * n));
    for y in 0..size {
        for x in 0..size {
            a.extend(v[y * size + x]);
            a.extend(slope(&soil, x, y, 0.55));
            b.extend(w[y * size + x]);
            b.extend(slope(&rock, x, y, 0.42));
        }
    }
    (a, b)
}

/// The width and height, in cell widths, after which each picture of `surfaces` repeats. The
/// shader `art.gdshader` holds the same numbers.
const REPEAT: [[f32; 2]; 6] = [[4.0, 4.0], [2.0, 2.472], [2.32, 2.0], [2.04, 2.0], [2.24, 2.04], [2.0, 2.472]];

/// What structures are made of: six pictures of `size` × `size` bytes with the light of the
/// material, 200 being its own colour. In order: plain, coursed stone, boards, tiles, straw, and
/// coursed stone with a deep joint at every level.
pub fn surfaces(size: usize) -> Vec<Vec<u8>> {
    let smooth = |a: f32, b: f32, x: f32| {
        let t = ((x - a) / (b - a)).clamp(0.0, 1.0);
        t * t * (3.0 - 2.0 * t)
    };
    let mix = |a: f32, b: f32, t: f32| a + (b - a) * t;
    // The number of a row or column, and the place in it from 0 to 1.
    let part = |x: f32, width: f32, n: i32| ((x / width).floor() as i32 % n, (x / width).fract());
    let mut out = Vec::with_capacity(6);
    for (kind, wide) in REPEAT.iter().enumerate() {
        let mut v = Vec::with_capacity(size * size);
        for py in 0..size {
            for px in 0..size {
                let (a, b) = ((px as f32 + 0.5) / size as f32, (py as f32 + 0.5) / size as f32);
                let (x, y) = (a * wide[0], b * wide[1]);
                let grain = 0.90
                    + 0.12 * noise(a * 16.0, b * 16.0, 16, 70)
                    + 0.08 * noise(a * 64.0, b * 64.0, 64, 71)
                    + 0.04 * hash(px as i32, py as i32, 72);
                let tone = match kind {
                    0 => 1.0,
                    1 | 5 => {
                        // Three courses in a level; the stones of a course are shifted.
                        let (row, u) = part(y, 0.206, 12);
                        let shift = 0.25 * (row % 2) as f32 + 0.10 * hash(row, 0, 73);
                        let (col, w) = part(x + shift, 0.5, 4);
                        let d = (w.min(1.0 - w) * 0.5).min(u.min(1.0 - u) * 0.206);
                        let mut joint = 1.0 - smooth(0.005, 0.020, d);
                        let stone = 0.82 + 0.30 * hash(col, row, 74) + 0.10 * smooth(0.78, 0.90, u) - 0.08 * smooth(0.25, 0.1, u);
                        let mut deep = 0.50;
                        if kind == 5 {
                            let g = ((y / 0.618 + 0.5).fract() - 0.5).abs() * 0.618;
                            let line = 1.0 - smooth(0.022, 0.034, g);
                            joint = joint.max(line);
                            deep = mix(0.50, 0.30, line);
                        }
                        mix(stone, deep, joint)
                    }
                    2 => {
                        let (n, u) = part(x, 0.145, 16);
                        let grain = noise(n as f32 * 3.0 + u * 3.0, b * 12.0, 48, 75);
                        let end = ((b * 2.0 + hash(n, 0, 76)).fract() - 0.5).abs() * 2.0;
                        let joint = (1.0 - smooth(0.03, 0.10, u.min(1.0 - u))).max(1.0 - smooth(0.004, 0.012, end));
                        mix(0.80 + 0.22 * hash(n, 1, 77) + 0.16 * (grain - 0.5), 0.48, joint)
                    }
                    3 => {
                        // Each row of tiles throws a shadow on the row below it.
                        let (row, w) = part(y, 0.125, 16);
                        let (col, u) = part(x + 0.085 * (row % 2) as f32, 0.17, 12);
                        let round = 0.30 * ((u - 0.5) * 2.0).powi(2);
                        let gap = 1.0 - smooth(0.02, 0.09, u.min(1.0 - u));
                        let under = 1.0 - smooth(round, round + 0.16, w);
                        let light = 0.86 + 0.24 * hash(col, row, 78) + 0.08 * smooth(0.5, 1.0, w);
                        light * (1.0 - 0.46 * under.max(gap * 0.75))
                    }
                    _ => {
                        let (n, _) = part(x, 0.035, 64);
                        let (row, w) = part(y + 0.05 * hash(n, 0, 79), 0.17, 12);
                        (0.76 + 0.32 * hash(n, row, 80)) * (0.72 + 0.36 * smooth(0.0, 0.9, w))
                    }
                };
                v.push((tone * grain * 200.0).clamp(0.0, 255.0) as u8);
            }
        }
        out.push(v);
    }
    out
}

/// The plants of a chunk: needle trees, leaf trees and bushes, each as the numbers of a
/// MultiMesh: a 3 × 4 matrix, a tint, and the cell with a random number.
pub fn plants(k: &Known, chunk: i32) -> [Vec<f32>; 3] {
    let mut out = [Vec::new(), Vec::new(), Vec::new()];
    let g = k.grid;
    let (cx, cy) = (chunk % k.cols() * CHUNK, chunk / k.cols() * CHUNK);
    for y in cy..(cy + CHUNK).min(g.h) {
        for x in cx..(cx + CHUNK).min(g.w) {
            let c = g.at(x, y).unwrap();
            let q = &k.cells[c as usize];
            if !q.seen() || q.tree == 0 && q.forage == 0 {
                continue;
            }
            let r = |i: u32| hash(x, y, 40 + i);
            // Needle trees and leaf trees stand in groves.
            let grove = noise(x as f32 * 0.13, y as f32 * 0.13, 4096, 60) + 0.22 * (r(0) - 0.5);
            let (kind, size) = match q.tree {
                0 => (2, 0.9 + 0.3 * r(1)),
                t => (usize::from(grove > 0.52), [0.45, 0.75, 1.0][t.clamp(1, 3) as usize - 1] * (0.84 + 0.36 * r(1))),
            };
            let (px, pz) = k.middle(c);
            // Beside a structure a plant stays on its own cell.
            let beside = g.nbs(c).any(|q| k.built.contains_key(&q));
            let (size, off) = if beside { (size.min(0.9), 0.0) } else { (size, 0.34) };
            let (px, pz) = (px + off * (r(2) - 0.5), pz + off * (r(3) - 0.5));
            let (s, co) = (r(4) * std::f32::consts::TAU).sin_cos();
            let (s, co, tall) = (s * size, co * size, size * (0.9 + 0.25 * r(5)));
            let (light, warm) = (0.82 + 0.34 * r(6), 0.90 + 0.25 * r(7));
            let py = q.top() as f32 * LEVEL;
            out[kind].extend([
                co, 0.0, s, px, 0.0, tall, 0.0, py, -s, 0.0, co, pz,
                light * warm, light, light * 0.95, 1.0,
                x as f32, y as f32, r(8), 0.0,
            ]);
        }
    }
    out
}
