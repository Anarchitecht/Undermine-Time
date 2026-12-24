//! The hexagonal cells of the map (§3.2): rows from left to right, odd rows shifted half a cell.

use alloc::sync::Arc;
use alloc::vec::Vec;

/// The six directions, clockwise from east.
pub const DIRS: usize = 6;

#[derive(Clone, Copy, Debug, PartialEq, Eq, Default)]
pub struct Grid {
    pub w: i32,
    pub h: i32,
}

impl Grid {
    pub fn len(self) -> usize {
        (self.w * self.h) as usize
    }
    pub fn is_empty(self) -> bool {
        self.w * self.h == 0
    }
    pub fn xy(self, c: u32) -> (i32, i32) {
        (c as i32 % self.w, c as i32 / self.w)
    }
    pub fn at(self, x: i32, y: i32) -> Option<u32> {
        (x >= 0 && y >= 0 && x < self.w && y < self.h).then(|| (y * self.w + x) as u32)
    }
    pub fn axial(self, c: u32) -> (i32, i32) {
        let (x, y) = self.xy(c);
        (x - (y - (y & 1)) / 2, y)
    }
    pub fn of_axial(self, q: i32, r: i32) -> Option<u32> {
        self.at(q + (r - (r & 1)) / 2, r)
    }
    /// The neighbour in direction `d`: east, southeast, southwest, west, northwest, northeast.
    pub fn nb(self, c: u32, d: usize) -> Option<u32> {
        let (x, y) = self.xy(c);
        let o = y & 1;
        let (dx, dy) = match d {
            0 => (1, 0),
            1 => (o, 1),
            2 => (o - 1, 1),
            3 => (-1, 0),
            4 => (o - 1, -1),
            _ => (o, -1),
        };
        self.at(x + dx, y + dy)
    }
    pub fn nbs(self, c: u32) -> impl Iterator<Item = u32> {
        (0..DIRS).filter_map(move |d| self.nb(c, d))
    }
    pub fn is_edge(self, c: u32) -> bool {
        self.nbs(c).count() < DIRS
    }
    /// The number of steps between two cells.
    pub fn dist(self, a: u32, b: u32) -> i32 {
        let (q, r) = self.axial(a);
        let (s, t) = self.axial(b);
        axial_len(q - s, r - t)
    }
    /// Every cell at most `n` steps from `c`, ring by ring, each ring clockwise from east.
    pub fn disc(self, c: u32, n: i32) -> Vec<u32> {
        let mut out = Vec::with_capacity((3 * n * (n + 1) + 1) as usize);
        for r in 0..=n {
            self.ring(c, r, &mut out);
        }
        out
    }
    pub fn ring(self, c: u32, r: i32, out: &mut Vec<u32>) {
        if r == 0 {
            out.push(c);
            return;
        }
        let (q0, r0) = self.axial(c);
        const V: [(i32, i32); 6] = [(1, 0), (0, 1), (-1, 1), (-1, 0), (0, -1), (1, -1)];
        let (mut q, mut s) = (q0 + r, r0);
        for k in 0..6 {
            let (dq, ds) = V[(k + 2) % 6];
            for _ in 0..r {
                if let Some(x) = self.of_axial(q, s) {
                    out.push(x);
                }
                q += dq;
                s += ds;
            }
        }
    }
    /// The straight hex line from `a` to `b`, both ends included.
    pub fn line(self, a: u32, b: u32) -> Vec<u32> {
        let n = self.dist(a, b);
        if n == 0 {
            return alloc::vec![a];
        }
        let (q, r) = self.axial(a);
        let (s, t) = self.axial(b);
        // A small shift in one direction decides every tie the same way.
        const K: i64 = 1 << 20;
        (0..=n)
            .filter_map(|i| {
                let f = |u: i32, v: i32, e: i64| {
                    (i64::from(u) * K * i64::from(n) + i64::from(v - u) * K * i64::from(i))
                        / i64::from(n)
                        + e
                };
                let (x, z) = (f(q, s, 3), f(r, t, 5));
                let y = -x - z;
                let rd = |v: i64| (v + K / 2).div_euclid(K);
                let (mut rx, ry, mut rz) = (rd(x), rd(y), rd(z));
                let (ex, ey, ez) =
                    ((rx * K - x).abs(), (ry * K - y).abs(), (rz * K - z).abs());
                if ex > ey && ex > ez {
                    rx = -ry - rz;
                } else if ez >= ey {
                    rz = -rx - ry;
                }
                self.of_axial(rx as i32, rz as i32)
            })
            .collect()
    }
    /// The direction from `a` that points most nearly to `b`.
    pub fn dir_to(self, a: u32, b: u32) -> usize {
        (0..DIRS)
            .filter_map(|d| self.nb(a, d).map(|c| (self.dist(c, b), d)))
            .min()
            .map_or(0, |x| x.1)
    }
}

pub fn axial_len(q: i32, r: i32) -> i32 {
    (q.abs() + r.abs() + (q + r).abs()) / 2
}

/// Turns an axial offset by `n` steps of 60 degrees clockwise.
pub fn turn(mut q: i32, mut r: i32, n: usize) -> (i32, i32) {
    for _ in 0..n % 6 {
        (q, r) = (-r, q + r);
    }
    (q, r)
}

/// A list whose copies share every part that has not changed since they were made, so that a
/// snapshot of the map costs only what changes after it (§19.5).
#[derive(Clone, Default)]
pub struct Shared<T: Copy> {
    parts: Vec<Arc<[T; 64]>>,
    /// How often each part was opened for a change. It is no part of the state.
    age: Vec<u32>,
}

impl<T: Copy> Shared<T> {
    pub fn new(n: usize, v: T) -> Self {
        let one = Arc::new([v; 64]);
        Shared { parts: (0..n.div_ceil(64)).map(|_| one.clone()).collect(), age: alloc::vec![1; n.div_ceil(64)] }
    }
    #[inline]
    pub fn get(&self, i: u32) -> &T {
        &self.parts[i as usize >> 6][i as usize & 63]
    }
    /// The parts of 64 values, each with a number that changes when the part may have changed.
    pub fn parts(&self) -> impl Iterator<Item = (u32, &[T; 64])> {
        self.age.iter().copied().zip(self.parts.iter().map(|p| &**p))
    }
    #[inline]
    pub fn at(&mut self, i: u32) -> &mut T {
        self.age[i as usize >> 6] = self.age[i as usize >> 6].wrapping_add(1).max(1);
        &mut Arc::make_mut(&mut self.parts[i as usize >> 6])[i as usize & 63]
    }
}
