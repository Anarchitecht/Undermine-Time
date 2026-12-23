//! What only the picture needs: patterns that repeat, computed once so that the shaders read them
//! instead of computing them for every pixel, and the lists of plants (§18.4).

use crate::view::{CHUNK, Known, LEVEL};

/// Patterns repeat after this many plates.
const PERIOD: i32 = 16;

fn hash(x: i32, y: i32, k: u32) -> f32 {
    let mut h = (x as u32).wrapping_mul(0x9E37_79B1) ^ (y as u32).wrapping_mul(0x85EB_CA77) ^ k.wrapping_mul(0xC2B2_AE3D);
    h = (h ^ (h >> 15)).wrapping_mul(0x2C1B_3C6D);
    h = (h ^ (h >> 12)).wrapping_mul(0x297A_2D39);
    ((h ^ (h >> 15)) & 0xFFFF) as f32 / 65535.0
}

/// Smooth noise that repeats after `n` steps.
fn noise(x: f32, y: f32, n: i32, k: u32) -> f32 {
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
            let (px, pz) = (px + 0.34 * (r(2) - 0.5), pz + 0.34 * (r(3) - 0.5));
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
