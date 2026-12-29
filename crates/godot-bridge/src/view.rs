//! What a client knows: the cells and items of the frames that it received (§10.6), and the
//! meshes that Godot draws from them (§18.4, §18.5).
//!
//! World units: 1 is the width of a cell; rows lie `ROW` apart; a level is `LEVEL` tall.

use crate::solid::{CRYSTAL, Face, RUBBLE, STONE, rise};
use server::sim::game::grid::Grid;
use server::sim::game::view::Reader;
use server::sim::game::world::{OPEN, ROOF};
use std::collections::BTreeMap;

pub const ROW: f32 = 0.866_025_4;
/// Height of a level (`terrain.level.height_fraction` in `spec/params.toml`).
pub const LEVEL: f32 = 0.618;
const LEVELS: usize = 15;
/// Cells per side of a chunk: a part of the map with a mesh of its own.
pub const CHUNK: i32 = 16;
/// Corners of a cell, clockwise from the upper right, seen from above. The edge between the
/// corners i and i + 1 faces the neighbour in direction i.
const CORNER: [(f32, f32); 6] = [
    (0.5, -0.288_675),
    (0.5, 0.288_675),
    (0.0, 0.577_35),
    (-0.5, 0.288_675),
    (-0.5, -0.288_675),
    (0.0, -0.577_35),
];
/// Code of an unknown prism, and of a wall's underground part, beside the materials.
const UNKNOWN: u8 = 6;
const MASONRY: u8 = 5;

#[derive(Clone, Copy, Default, PartialEq)]
pub struct Cell {
    pub known: u16,
    pub mat: [u8; LEVELS],
    pub water: u16,
    pub uw: u16,
    pub fert: u8,
    /// Growth of the tree: 0 without one, 1 to 3.
    pub tree: u8,
    pub forage: u16,
    /// Bit 0: mud. Bit 1: bare earth, because the surface was dug, filled or blown up.
    pub mud: u16,
    pub farm: u32,
}

impl Cell {
    pub fn seen(&self) -> bool {
        self.known >> 15 & 1 == 1
    }
    pub fn top(&self) -> i32 {
        (0..LEVELS).rev().find(|i| self.mat[*i] != OPEN).map_or(0, |i| i as i32 + 1)
    }
    fn is_known(&self, l: i32) -> bool {
        l < 0 || self.known >> l & 1 == 1 || self.seen() && l >= self.top() - 1
    }
    /// The code of what the prism shows: 0 open, 1 to 4 a material, 5 masonry, 6 unknown.
    pub fn show(&self, l: i32) -> u8 {
        if l < 0 {
            return 2;
        }
        if l >= LEVELS as i32 {
            return OPEN;
        }
        if !self.is_known(l) {
            return UNKNOWN;
        }
        if self.uw >> l & 1 == 1 {
            return MASONRY;
        }
        let m = self.mat[l as usize];
        if m & 8 != 0 { 7 } else { m }
    }
    pub fn open(&self, l: i32) -> bool {
        self.show(l) == OPEN
    }
}

/// Which part of the ground is drawn.
#[derive(Clone, Copy, PartialEq, Eq, Debug)]
pub struct Cut {
    /// 0 the surface; 1 a cut with what lies below; 2 only the levels of `mask`; 3 every open
    /// underground prism.
    pub style: i32,
    /// Levels shown, as a mask of level indices. A cut lies at the highest of them.
    pub mask: u16,
}
impl Cut {
    pub fn high(self) -> i32 {
        15 - self.mask.leading_zeros() as i32
    }
}

#[derive(Default)]
pub struct Mesh {
    pub v: Vec<[f32; 3]>,
    pub n: Vec<[f32; 3]>,
    /// The cell to which a face belongs, for looking up sight and zones.
    pub cell: Vec<[f32; 2]>,
    /// The code of the material, and the level index.
    pub code: Vec<[f32; 2]>,
}

impl Mesh {
    pub fn tri(&mut self, p: [[f32; 3]; 3], cell: [f32; 2], code: [f32; 2]) {
        let d = |a: [f32; 3], b: [f32; 3]| [b[0] - a[0], b[1] - a[1], b[2] - a[2]];
        let (u, w) = (d(p[0], p[1]), d(p[0], p[2]));
        // Godot shows the side from which the corners run clockwise.
        let n = [w[1] * u[2] - w[2] * u[1], w[2] * u[0] - w[0] * u[2], w[0] * u[1] - w[1] * u[0]];
        let l = (n[0] * n[0] + n[1] * n[1] + n[2] * n[2]).sqrt();
        if l < 1e-6 {
            return;
        }
        for q in p {
            self.v.push(q);
            self.n.push([n[0] / l, n[1] / l, n[2] / l]);
            self.cell.push(cell);
            self.code.push(code);
        }
    }
    fn edge(&mut self, a: [f32; 3], b: [f32; 3], cell: [f32; 2], level: f32) {
        let d = [b[0] - a[0], b[1] - a[1], b[2] - a[2]];
        let l = (d[0] * d[0] + d[1] * d[1] + d[2] * d[2]).sqrt();
        for (p, side) in [
            (a, -1.0),
            (a, 1.0),
            (b, 1.0),
            (a, -1.0),
            (b, 1.0),
            (b, -1.0),
        ] {
            self.v.push(p);
            self.n.push([d[0] / l, d[1] / l, d[2] / l]);
            self.cell.push(cell);
            self.code.push([level, side]);
        }
    }
    fn quad(&mut self, p: [[f32; 3]; 4], cell: [f32; 2], code: [f32; 2]) {
        self.tri([p[0], p[1], p[2]], cell, code);
        self.tri([p[0], p[2], p[3]], cell, code);
    }
}

pub type Item = Vec<i32>;

#[derive(Default)]
pub struct Known {
    pub grid: Grid,
    pub player: i32,
    pub tick: i32,
    pub cells: Vec<Cell>,
    pub vis: Vec<u16>,
    pub zone: Vec<u8>,
    pub items: BTreeMap<(u8, u32), Item>,
    pub changed: Vec<(u8, u32)>,
    pub gone: Vec<(u8, u32)>,
    /// Chunks whose mesh is out of date.
    pub dirty: Vec<bool>,
    pub sight_changed: bool,
    /// Chunks whose plants changed.
    pub plants: Vec<bool>,
    pub whole: bool,
    /// Stone, metal and crystals are drawn as solid shapes (solid.rs).
    pub solid: bool,
    /// Cells on which a structure stands, with the level index of its base and top.
    pub built: BTreeMap<u32, (u32, i32, i32)>,
}

impl Known {
    pub fn cols(&self) -> i32 {
        (self.grid.w + CHUNK - 1) / CHUNK
    }
    pub fn rows(&self) -> i32 {
        (self.grid.h + CHUNK - 1) / CHUNK
    }

    /// Takes in one frame.
    pub fn frame(&mut self, b: &[u8]) {
        let mut r = Reader { b, i: 0 };
        self.tick = r.int();
        let whole = r.int() == 1;
        let (w, h) = (r.int(), r.int());
        self.player = r.int();
        if !(1..=1024).contains(&w) || !(1..=1024).contains(&h) {
            return;
        }
        if whole {
            self.grid = Grid { w, h };
            let n = self.grid.len();
            self.cells = vec![Cell::default(); n];
            self.vis = vec![0; n];
            self.zone = vec![255; n];
            self.gone.extend(self.items.keys());
            self.items.clear();
            self.built.clear();
            self.dirty = vec![true; (self.cols() * self.rows()) as usize];
            self.whole = true;
            self.plants = self.dirty.clone();
        }
        self.sight_changed = true;
        let n = self.cells.len();
        for _ in 0..r.int() {
            if r.done() {
                break;
            }
            let c = r.int() as usize;
            let known = r.int() as u16;
            let (lo, hi) = (r.int() as u32, r.int() as u32);
            let x = Cell {
                known,
                mat: core::array::from_fn(|l| {
                    (if l < 8 { lo >> (4 * l) } else { hi >> (4 * (l - 8)) }) as u8 & 15
                }),
                water: r.int() as u16,
                uw: r.int() as u16,
                fert: r.int() as u8,
                tree: r.int() as u8,
                forage: r.int() as u16,
                mud: r.int() as u16,
                farm: r.int() as u32,
            };
            if c >= n || self.cells[c] == x {
                continue;
            }
            let o = self.cells[c];
            if o.tree != x.tree || (o.forage > 0) != (x.forage > 0) || o.top() != x.top() || !o.seen() {
                let (px, py) = self.grid.xy(c as u32);
                let i = (py / CHUNK * self.cols() + px / CHUNK) as usize;
                self.plants[i] = true;
            }
            self.cells[c] = x;
            if o.known != x.known || o.mat != x.mat || o.water != x.water || o.uw != x.uw {
                self.mark(c as u32);
            }
        }
        let mut c = 0usize;
        for _ in 0..r.int() {
            if r.done() {
                break;
            }
            c = c.wrapping_add(r.int() as usize);
            let v = r.int() as u16;
            if c < n {
                self.vis[c] = v;
            }
        }
        let mut c = 0usize;
        for _ in 0..r.int() {
            if r.done() {
                break;
            }
            c = c.wrapping_add(r.int() as usize);
            let v = r.int() as u8;
            if c < n {
                self.zone[c] = v;
            }
        }
        let mut build = whole;
        for _ in 0..r.int() {
            if r.done() {
                break;
            }
            let k = (r.byte(), r.int() as u32);
            let v: Item = (0..r.int().clamp(0, (b.len() - r.i.min(b.len())) as i32)).map(|_| r.int()).collect();
            build |= k.0 == 3;
            self.items.insert(k, v);
            self.changed.push(k);
        }
        for _ in 0..r.int() {
            if r.done() {
                break;
            }
            let k = (r.byte(), r.int() as u32);
            build |= k.0 == 3;
            self.items.remove(&k);
            self.gone.push(k);
        }
        if build {
            let old = std::mem::take(&mut self.built);
            for ((_, id), v) in self.items.range((3, 0)..(4, 0)).filter(|x| x.1.len() > 20) {
                for c in v.get(20..).unwrap_or(&[]) {
                    self.built.insert(*c as u32, (*id, v[3], v[3] + v[4]));
                }
            }
            // Trees beside a structure are drawn smaller, so that no branch reaches into it.
            let new: Vec<u32> = self.built.keys().filter(|c| !old.contains_key(c)).copied().collect();
            let gone = old.keys().filter(|c| !self.built.contains_key(c));
            let (g, cols) = (self.grid, self.cols());
            for q in gone.chain(&new).flat_map(|c| g.disc(*c, 1)) {
                let (x, y) = g.xy(q);
                let i = (y / CHUNK * cols + x / CHUNK) as usize;
                self.plants[i] = true;
                let k = &self.cells[q as usize];
                if self.rocky(k.show(k.top() - 1)) {
                    self.dirty[i] = true;
                }
            }
        }
    }

    fn mark(&mut self, c: u32) {
        let g = self.grid;
        for q in g.disc(c, 1) {
            let (x, y) = g.xy(q);
            let i = (y / CHUNK * self.cols() + x / CHUNK) as usize;
            self.dirty[i] = true;
        }
    }

    pub fn middle(&self, c: u32) -> (f32, f32) {
        let (x, y) = self.grid.xy(c);
        (x as f32 + 0.5 + 0.5 * (y & 1) as f32, y as f32 * ROW + 0.577_35)
    }

    /// The cell under a point.
    pub fn cell_at(&self, x: f32, z: f32) -> Option<u32> {
        let g = self.grid;
        let y0 = ((z - 0.577_35) / ROW).round() as i32;
        let mut best: Option<(f32, u32)> = None;
        for y in y0 - 1..=y0 + 1 {
            let x0 = (x - 0.5 - 0.5 * (y & 1) as f32).round() as i32;
            if let Some(c) = g.at(x0, y) {
                let (a, b) = self.middle(c);
                let d = (a - x).powi(2) + (b - z).powi(2);
                if best.is_none_or(|q| d < q.0) {
                    best = Some((d, c));
                }
            }
        }
        best.filter(|b| b.0 < 0.34).map(|b| b.1)
    }

    /// The height at which a unit on a floor is drawn: the ground, the water's surface, or the
    /// top of a structure.
    pub fn height(&self, c: u32, f: i32) -> f32 {
        let Some(x) = self.cells.get(c as usize) else { return 0.0 };
        if f == i32::from(ROOF) {
            let l = self.built.get(&c).map_or(x.top(), |b| b.2);
            return l as f32 * LEVEL;
        }
        let mut e = f;
        while e < 15 && x.water >> e & 1 == 1 {
            e += 1;
        }
        if e > f {
            return e as f32 * LEVEL - 0.3;
        }
        // On an outcrop of rock people stand on its blocks.
        let mat = x.show(f - 1);
        if self.rocky(mat) && (f < x.top() && x.open(f) || f == x.top() && !self.built.contains_key(&c)) {
            let (px, pz) = self.middle(c);
            return f as f32 * LEVEL + rise(mat, [px, pz], &|p| self.depth_in(p, mat, f));
        }
        f as f32 * LEVEL
    }

    /// Heights of the six corners of the surface of a cell: the mean with the neighbours that
    /// lie at most one level higher or lower, so that a step of one level is a slope (§3.2).
    fn corners(&self, c: u32) -> [f32; 6] {
        let x = &self.cells[c as usize];
        let t = x.top();
        let near = |d: usize| {
            self.grid.nb(c, d).and_then(|q| {
                let y = &self.cells[q as usize];
                let ok = y.seen() && (y.top() - t).abs() <= 1 && !self.built.contains_key(&q);
                ok.then(|| y.top())
            })
        };
        let fixed = self.built.contains_key(&c);
        core::array::from_fn(|i| {
            // Corner i lies between the neighbours in the directions i − 1 and i.
            if fixed {
                return t as f32 * LEVEL;
            }
            let (a, b) = (near((i + 5) % 6), near(i));
            // Two neighbours that differ by 2 levels do not meet in one point.
            let (mut s, mut n) = (t, 1);
            if let (Some(a), Some(b)) = (a, b)
                && (a - b).abs() > 1
            {
                return t as f32 * LEVEL;
            }
            for v in [a, b].into_iter().flatten() {
                s += v;
                n += 1;
            }
            s as f32 / n as f32 * LEVEL
        })
    }

    fn flat(&self, m: &mut Mesh, c: u32, y: f32, code: u8, l: i32) {
        let (x, z) = self.middle(c);
        let (cx, cy) = self.grid.xy(c);
        let (cell, code) = ([cx as f32, cy as f32], [f32::from(code), l as f32]);
        for i in 0..6 {
            let (a, b) = (CORNER[i], CORNER[(i + 1) % 6]);
            m.tri([[x, y, z], [x + a.0, y, z + a.1], [x + b.0, y, z + b.1]], cell, code);
        }
    }

    /// True for a material that is drawn as solid shapes.
    fn rocky(&self, code: u8) -> bool {
        self.solid && ((STONE..=CRYSTAL).contains(&code) || code == RUBBLE)
    }

    /// True if the ground of a cell at a floor consists of a material, with nothing built on it.
    fn floor_of(&self, c: u32, mat: u8, f: i32) -> bool {
        let y = &self.cells[c as usize];
        y.open(f) && y.show(f - 1) == mat && (f < y.top() || y.seen() && !self.built.contains_key(&c))
    }

    /// How far inside a deposit a point of the map lies: 0 outside, 1 where the same ground lies on all
    /// sides of its cell.
    fn depth_in(&self, p: [f32; 2], mat: u8, f: i32) -> f32 {
        match self.cell_at(p[0], p[1]) {
            Some(c) if self.floor_of(c, mat, f) => {
                let n = (0..6).filter(|d| self.grid.nb(c, *d).is_some_and(|q| self.floor_of(q, mat, f))).count();
                n as f32 / 6.0
            }
            _ => 0.0,
        }
    }

    /// The top of a cell as solid shapes. `h` holds the heights of the six corners and of the middle,
    /// `open` the sides across which the same ground goes on.
    fn ground(&self, m: &mut Mesh, c: u32, h: [f32; 7], open: [bool; 6], code: u8, l: i32) {
        let (x, z) = self.middle(c);
        let xy = self.grid.xy(c);
        // The face lies in the plane of the map, so that the plates go on in the next cell.
        let rim = CORNER.map(|k| [x + k.0, z + k.1]);
        let lift = |p: [f32; 2]| {
            // The height in the triangle between the middle and two corners.
            let (a, b) = (p[0] - x, p[1] - z);
            (0..6)
                .find_map(|i| {
                    let (k, q) = (CORNER[i], CORNER[(i + 1) % 6]);
                    let det = k.0 * q.1 - k.1 * q.0;
                    let (s, t) = ((a * q.1 - b * q.0) / det, (k.0 * b - k.1 * a) / det);
                    (s >= -1e-4 && t >= -1e-4).then(|| h[6] + s * (h[i] - h[6]) + t * (h[(i + 1) % 6] - h[6]))
                })
                .unwrap_or(h[6])
        };
        let face = Face {
            o: [0.0; 3],
            u: [1.0, 0.0, 0.0],
            v: [0.0, 0.0, 1.0],
            rim: &rim,
            open: &open,
            lift: &lift,
            wall: None,
            deep: &|p| if code == RUBBLE { 0.0 } else { self.depth_in(p, code, if l >= 100 { l - 99 } else { l + 1 }) },
            mat: code,
            cell: [xy.0 as f32, xy.1 as f32],
            level: l as f32,
        };
        face.build(m);
    }

    /// A side face between two cells, seen from the cell `c`, from height `lo` to `hi` at both
    /// ends. It belongs to the neighbour `q`, whose material it shows.
    #[allow(clippy::too_many_arguments)]
    fn side(&self, m: &mut Mesh, c: u32, q: (i32, i32), d: usize, lo: [f32; 2], hi: [f32; 2], code: u8, l: i32) {
        if hi[0] - lo[0] < 0.004 && hi[1] - lo[1] < 0.004 {
            return;
        }
        let (x, z) = self.middle(c);
        let (a, b) = (CORNER[d], CORNER[(d + 1) % 6]);
        let p = |k: (f32, f32), y: f32| [x + k.0, y, z + k.1];
        // Low steps stay painted: there is no room for a block.
        if self.rocky(code) && (hi[0] - lo[0]).min(hi[1] - lo[1]) > 0.25 {
            let len = ((b.0 - a.0).powi(2) + (b.1 - a.1).powi(2)).sqrt();
            let u = [(b.0 - a.0) / len, 0.0, (b.1 - a.1) / len];
            // The pattern goes on along a row of faces that look the same way.
            let s = (x + a.0) * u[0] + (z + a.1) * u[2];
            Face {
                o: [x + a.0 - s * u[0], 0.0, z + a.1 - s * u[2]],
                u,
                v: [0.0, -1.0, 0.0],
                rim: &[[s, -hi[0]], [s + len, -hi[1]], [s + len, -lo[1]], [s, -lo[0]]],
                open: &[false; 4],
                lift: &|_| 0.0,
                wall: Some(d),
                deep: &|_| 0.8,
                mat: code,
                cell: [q.0 as f32, q.1 as f32],
                level: l as f32,
            }
            .build(m);
            return;
        }
        m.quad(
            [p(a, lo[0]), p(a, hi[0].max(lo[0])), p(b, hi[1].max(lo[1])), p(b, lo[1])],
            [q.0 as f32, q.1 as f32],
            [f32::from(code), l as f32],
        );
    }

    /// The floor and the walls of an open run of prisms from `lo` up to and without `hi`.
    fn run(&self, m: &mut Mesh, c: u32, lo: i32, hi: i32) {
        let g = self.grid;
        let x = &self.cells[c as usize];
        let ground = x.show(lo - 1);
        if self.rocky(ground) {
            let near = |d: usize| g.nb(c, d).map(|q| &self.cells[q as usize]);
            let open = core::array::from_fn(|d| near(d).is_some_and(|y| lo < y.top() && y.open(lo) && y.show(lo - 1) == ground));
            self.ground(m, c, [lo as f32 * LEVEL; 7], open, ground, lo - 1);
        } else {
            self.flat(m, c, lo as f32 * LEVEL, ground, lo - 1);
        }
        for d in 0..6 {
            let Some(q) = g.nb(c, d) else { continue };
            let y = &self.cells[q as usize];
            for l in lo..hi {
                let k = y.show(l);
                if k != OPEN {
                    let (a, b) = (l as f32 * LEVEL, (l + 1) as f32 * LEVEL);
                    self.side(m, c, g.xy(q), d, [a, a], [b, b], k, l);
                }
            }
        }
    }

    /// The meshes of a chunk: ground, water.
    pub fn mesh(&self, i: i32, cut: Cut) -> (Mesh, Mesh) {
        let (mut m, mut w) = (Mesh::default(), Mesh::default());
        let g = self.grid;
        let (cx, cy) = (i % self.cols() * CHUNK, i / self.cols() * CHUNK);
        for y in cy..(cy + CHUNK).min(g.h) {
            for x in cx..(cx + CHUNK).min(g.w) {
                let c = g.at(x, y).unwrap();
                match cut.style {
                    0 => self.surface(&mut m, c),
                    _ => self.level(&mut m, c, cut),
                }
                self.water(&mut w, c, cut);
            }
        }
        (m, w)
    }

    /// The edges of the open space below the surface of a chunk, as the client draws them through the
    /// ground (§18.5). Each edge is a strip of two triangles that the shader makes as wide as it
    /// needs: `n` holds the direction of the edge, `code` the level (plus 100 for the lines between
    /// the cells of a floor) and the side of the strip.
    pub fn edges(&self, i: i32) -> Mesh {
        let mut m = Mesh::default();
        let g = self.grid;
        let (cx, cy) = (i % self.cols() * CHUNK, i / self.cols() * CHUNK);
        for y in cy..(cy + CHUNK).min(g.h) {
            for x in cx..(cx + CHUNK).min(g.w) {
                let c = g.at(x, y).unwrap();
                for l in 0..self.cells[c as usize].top() {
                    if self.cells[c as usize].open(l) {
                        self.cage(&mut m, c, l);
                    }
                }
            }
        }
        m
    }

    /// The open space within 3 steps of people in tunnels, each given as a cell and a floor, up to the
    /// level `high`. The level index of a face holds 200 more for each step, and 200 at the start.
    pub fn rooms(&self, people: &[(u32, i32)], high: i32) -> Mesh {
        let mut m = Mesh::default();
        let roofed = |c: u32, l: i32| {
            let x = &self.cells[c as usize];
            (0..x.top()).contains(&l) && l <= high && x.open(l)
        };
        // Keyed by the cell and the lowest open level under the person, so that no face appears twice.
        let foot = |c: u32, mut l: i32| {
            while l > 0 && self.cells[c as usize].open(l - 1) {
                l -= 1;
            }
            (c, l)
        };
        let mut done: BTreeMap<(u32, i32), i32> = BTreeMap::new();
        let mut now: Vec<(u32, i32)> = people
            .iter()
            .filter(|p| (p.0 as usize) < self.cells.len() && roofed(p.0, p.1))
            .map(|p| foot(p.0, p.1))
            .collect();
        for step in 0..4 {
            let mut next = Vec::new();
            for (c, l) in now {
                if done.contains_key(&(c, l)) {
                    continue;
                }
                done.insert((c, l), step);
                let top = (l..=high.min(14))
                    .take_while(|k| roofed(c, *k))
                    .last()
                    .unwrap_or(l);
                for q in (0..6).filter_map(|d| self.grid.nb(c, d)) {
                    next.extend((l..=top).filter(|k| roofed(q, *k)).map(|k| foot(q, k)));
                }
            }
            now = next;
        }
        for ((c, l), step) in done {
            let top = (l..=high.min(14))
                .take_while(|k| roofed(c, *k))
                .last()
                .unwrap_or(l);
            let from = m.code.len();
            self.run(&mut m, c, l, top + 1);
            for k in &mut m.code[from..] {
                // The floor under level -7 has the level index -1.
                let l = (k[1] + 0.5).floor();
                k[1] += l.max(0.0) - l + (200 * (step + 1)) as f32;
            }
        }
        m
    }

    /// The edges of one open prism where it meets something that is not open.
    fn cage(&self, m: &mut Mesh, c: u32, l: i32) {
        let x = &self.cells[c as usize];
        let (px, pz) = self.middle(c);
        let xy = self.grid.xy(c);
        let cell = [xy.0 as f32, xy.1 as f32];
        let near = |d: usize| self.grid.nb(c, d).map(|q| &self.cells[q as usize]);
        let closed = |d: usize, l: i32| near(d).is_none_or(|y| !y.open(l));
        let floor = !x.open(l - 1);
        let (lo, hi) = (l as f32 * LEVEL, (l + 1) as f32 * LEVEL);
        for d in 0..6 {
            let j = (d + 1) % 6;
            let at = |k: usize, y: f32| [px + CORNER[k].0, y, pz + CORNER[k].1];
            if closed(d, l) {
                m.edge(at(d, hi), at(j, hi), cell, l as f32);
                if floor || !closed(d, l - 1) {
                    m.edge(at(d, lo), at(j, lo), cell, l as f32);
                }
                m.edge(at(d, lo), at(d, hi), cell, l as f32);
                if !closed(j, l) {
                    m.edge(at(j, lo), at(j, hi), cell, l as f32);
                }
            } else if floor && (d < 3 || near(d).is_some_and(|y| y.open(l - 1))) {
                m.edge(at(d, lo), at(j, lo), cell, (l + 100) as f32);
            }
        }
    }

    fn surface(&self, m: &mut Mesh, c: u32) {
        let g = self.grid;
        let x = &self.cells[c as usize];
        let t = x.top();
        let xy = g.xy(c);
        if x.seen() {
            let (px, pz) = self.middle(c);
            let h = self.corners(c);
            let y = t as f32 * LEVEL;
            let cell = [xy.0 as f32, xy.1 as f32];
            // Level index 100 and more marks faces under the open sky.
            let code = [f32::from(x.show(t - 1)), (t - 1 + 100) as f32];
            // Structures stand on level, painted ground.
            let rock = self.rocky(x.show(t - 1)) && !self.built.contains_key(&c);
            if rock {
                let open = core::array::from_fn(|d| {
                    g.nb(c, d).is_some_and(|q| {
                        let n = &self.cells[q as usize];
                        let same = n.seen() && n.top() == t && n.show(t - 1) == x.show(t - 1) && !self.built.contains_key(&q);
                        let o = self.corners(q);
                        same && (o[(d + 4) % 6] - h[d]).abs() < 0.004 && (o[(d + 3) % 6] - h[(d + 1) % 6]).abs() < 0.004
                    })
                });
                let h = core::array::from_fn(|i| if i < 6 { h[i] } else { y });
                self.ground(m, c, h, open, x.show(t - 1), t - 1 + 100);
            }
            for i in (0..6).filter(|_| !rock) {
                let j = (i + 1) % 6;
                let (a, b) = (CORNER[i], CORNER[j]);
                m.tri([[px, y, pz], [px + a.0, h[i], pz + a.1], [px + b.0, h[j], pz + b.1]], cell, code);
            }
            for d in 0..6 {
                let j = (d + 1) % 6;
                let Some(q) = g.nb(c, d) else {
                    // The edge of the map shows its cut face.
                    for l in 0..t {
                        let (a, b) = (l as f32 * LEVEL, (l + 1) as f32 * LEVEL);
                        let last = l == t - 1;
                        let hi = if last { [h[d], h[j]] } else { [b, b] };
                        let (px2, pz2) = self.middle(c);
                        let (k0, k1) = (CORNER[d], CORNER[j]);
                        let p = |k: (f32, f32), y: f32| [px2 + k.0, y, pz2 + k.1];
                        m.quad(
                            [p(k1, a), p(k1, hi[1]), p(k0, hi[0]), p(k0, a)],
                            cell,
                            [f32::from(x.show(l)), l as f32],
                        );
                    }
                    continue;
                };
                let y = &self.cells[q as usize];
                if !y.seen() {
                    // Without this face one could look through under the rock at the edge of the known.
                    if t > 8 {
                        self.side_back(m, c, q, d, [8.0 * LEVEL; 2], [h[d], h[j]], UNKNOWN, 107);
                    }
                    continue;
                }
                let u = y.top();
                if u < t {
                    continue;
                }
                let o = self.corners(q);
                // The shared corners, as the neighbour counts them.
                let hb = [o[(d + 4) % 6], o[(d + 3) % 6]];
                if u == t {
                    self.side(m, c, g.xy(q), d, [h[d], h[j]], hb, y.show(u - 1), u - 1 + 100);
                    self.side_back(m, c, q, d, hb, [h[d], h[j]], x.show(t - 1), t - 1 + 100);
                    continue;
                }
                for l in t..u {
                    let k = y.show(l);
                    if k == OPEN {
                        continue;
                    }
                    let a = l as f32 * LEVEL;
                    let lo = if l == t { [h[d], h[j]] } else { [a, a] };
                    let hi = if l == u - 1 { hb } else { [a + LEVEL, a + LEVEL] };
                    self.side(m, c, g.xy(q), d, lo, hi, k, l + 100);
                }
            }
        } else {
            self.flat(m, c, 8.0 * LEVEL, UNKNOWN, 107);
        }
        // Open space below the surface: it shows through where the ground is see-through.
        self.hollows(m, c, 0, t.min(LEVELS as i32));
    }

    /// The opposite of `side`: the face looks from the cell `q` back to `c`.
    #[allow(clippy::too_many_arguments)]
    fn side_back(&self, m: &mut Mesh, c: u32, q: u32, d: usize, lo: [f32; 2], hi: [f32; 2], code: u8, l: i32) {
        self.side(m, q, self.grid.xy(c), (d + 3) % 6, [lo[1], lo[0]], [hi[1], hi[0]], code, l);
    }

    /// Every open run of prisms that begins at or above `lo` and lies below `hi`.
    fn hollows(&self, m: &mut Mesh, c: u32, lo: i32, hi: i32) {
        let x = &self.cells[c as usize];
        let mut l = lo;
        while l < hi {
            if x.open(l) {
                let a = l;
                while l < hi && x.open(l) {
                    l += 1;
                }
                self.run(m, c, a, l);
            } else {
                l += 1;
            }
        }
    }

    fn level(&self, m: &mut Mesh, c: u32, cut: Cut) {
        let x = &self.cells[c as usize];
        let hi = cut.high();
        match cut.style {
            1 => {
                let k = x.show(hi);
                if k != OPEN {
                    self.flat(m, c, (hi + 1) as f32 * LEVEL, k, hi);
                    return;
                }
                // Look down to the floor, and to nothing below it.
                let mut lo = hi;
                while lo > 0 && x.open(lo - 1) {
                    lo -= 1;
                }
                self.run(m, c, lo, hi + 1);
            }
            2 => {
                let mut top = true;
                for l in (0..15).rev().filter(|l| cut.mask >> l & 1 == 1) {
                    let k = x.show(l);
                    if k == OPEN {
                        // Each open prism with a floor in it shows its floor and walls.
                        let lo = if x.open(l - 1) { l } else { l - 1 + 1 };
                        self.run(m, c, lo, l + 1);
                    } else if top {
                        self.flat(m, c, (l + 1) as f32 * LEVEL, k, l);
                        return;
                    }
                    top = false;
                }
            }
            _ => self.hollows(m, c, 0, x.top()),
        }
    }

    fn water(&self, w: &mut Mesh, c: u32, cut: Cut) {
        let g = self.grid;
        let x = &self.cells[c as usize];
        let known = |x: &Cell, l: i32| x.water >> l & 1 == 1 && (x.is_known(l) || x.seen() && l >= x.top());
        let high = if cut.style == 0 || cut.style == 3 { 14 } else { cut.high() };
        for l in 0..=high {
            if !known(x, l) || cut.style == 2 && cut.mask >> l & 1 == 0 {
                continue;
            }
            let last = l == high || !known(x, l + 1);
            let sky = l >= x.top();
            let y1 = (l + 1) as f32 * LEVEL - if last { 0.13 } else { 0.0 };
            let li = l + if sky { 100 } else { 0 };
            if last {
                // The number of wet levels under the surface, plus 10, tints the water.
                let deep = (0..=l).rev().take_while(|k| x.water >> k & 1 == 1).count() as u8;
                self.flat(w, c, y1, 10 + deep, li);
            }
            let y0 = l as f32 * LEVEL;
            for d in 0..6 {
                let Some(q) = g.nb(c, d) else { continue };
                let y = &self.cells[q as usize];
                // Water that stands beside open space shows its side.
                if y.open(l) && !known(y, l) && y.seen() {
                    self.side_back(w, c, q, d, [y0, y0], [y1, y1], 1, li);
                }
            }
        }
    }

    /// Two bytes and two bytes for each cell: sight of the surface (0 black, 1 fog, 2 visible),
    /// zone, sight of the prisms; then hollows (0 none, 1 fog, 2 visible), look of the surface
    /// (1 farm, 2 mud, 4 a structure, 8 water, 16 bare earth), fertility, and the height of the surface.
    pub fn sight(&self) -> (Vec<u8>, Vec<u8>) {
        let n = self.cells.len();
        let (mut a, mut b) = (Vec::with_capacity(4 * n), Vec::with_capacity(4 * n));
        for c in 0..n {
            let (x, v) = (&self.cells[c], self.vis[c]);
            a.push(if !x.seen() {
                0
            } else if v >> 15 & 1 == 1 {
                2
            } else {
                1
            });
            a.push(self.zone[c]);
            a.push(v as u8);
            a.push((v >> 8) as u8 & 0x7F);
            let t = x.top();
            let hollow = (0..t).fold(0u8, |h, l| {
                if x.open(l) { h.max(1 + u8::from(v >> l & 1 == 1)) } else { h }
            });
            b.push(hollow);
            b.push(
                u8::from(x.farm != 0)
                    | (x.mud as u8 & 1) << 1
                    | u8::from(self.built.contains_key(&(c as u32))) << 2
                    | u8::from((x.water >> t.min(14)) & 1 == 1) << 3
                    | (x.mud as u8 >> 1 & 1) << 4,
            );
            b.push(x.fert);
            b.push(t as u8);
        }
        (a, b)
    }

    /// The cell that a ray meets: cell, floor on which a unit would stand, and the cell in the
    /// plane of the cut.
    pub fn pick(&self, o: [f32; 3], d: [f32; 3], cut: Cut) -> Option<(u32, i32, u32)> {
        if d[1] >= -0.01 {
            return None;
        }
        let at = |t: f32| (o[0] + d[0] * t, o[1] + d[1] * t, o[2] + d[2] * t);
        let roof = if cut.style == 0 || cut.style == 3 { 15.0 } else { (cut.high() + 1) as f32 } * LEVEL;
        let mut t = ((roof - o[1]) / d[1]).max(0.0);
        let first = {
            let p = at(t);
            self.cell_at(p.0, p.2)
        };
        if cut.style == 0 || cut.style == 3 {
            while at(t).1 > -0.1 {
                let p = at(t);
                if let Some(c) = self.cell_at(p.0, p.2) {
                    let x = &self.cells[c as usize];
                    let f = if x.seen() { x.top() } else { 8 };
                    if cut.style == 0 && p.1 <= f as f32 * LEVEL + 0.02 {
                        return Some((c, f, c));
                    }
                    let l = (p.1 / LEVEL).floor() as i32;
                    if cut.style == 3 && x.open(l) && l < f && !x.open(l - 1) && p.1 - l as f32 * LEVEL < 0.1 {
                        return Some((c, l, c));
                    }
                }
                t += 0.05;
            }
            return None;
        }
        let first = first?;
        let hi = cut.high();
        if !self.cells[first as usize].open(hi) {
            return Some((first, hi + 1, first));
        }
        while at(t).1 > -0.1 {
            let p = at(t);
            if let Some(c) = self.cell_at(p.0, p.2) {
                let x = &self.cells[c as usize];
                let l = ((p.1 - 0.001) / LEVEL).floor() as i32;
                if l <= hi && !x.open(l) {
                    // Through a wall the floor before it is meant.
                    let mut f = l + 1;
                    while f <= hi && !x.open(f) {
                        f += 1;
                    }
                    return Some((c, f.min(hi + 1), first));
                }
            }
            t += 0.05;
        }
        None
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    /// A map of `w` × `w` cells whose ground is soil up to the surface, all of it known.
    fn soil(w: i32) -> Known {
        let mut x = Cell {
            known: 0xFFFF,
            ..Cell::default()
        };
        x.mat[..8].fill(1);
        let n = (w * w) as usize;
        Known {
            grid: Grid { w, h: w },
            cells: vec![x; n],
            vis: vec![0xFFFF; n],
            ..Known::default()
        }
    }

    fn count(k: &Known) -> (usize, usize) {
        let m = k.edges(0);
        let lines = m.code.iter().filter(|c| c[0] >= 100.0).count() / 6;
        (m.v.len() / 6 - lines, lines)
    }

    #[test]
    fn edges_shows_only_space_under_a_roof() {
        let mut k = soil(8);
        assert_eq!(count(&k), (0, 0));
        let c = k.grid.at(4, 4).unwrap();
        // An open pit has no roof.
        k.cells[c as usize].mat[7] = OPEN;
        assert_eq!(count(&k), (0, 0));
        k.cells[c as usize].mat[7] = 1;
        // A closed prism has 6 edges at its roof, 6 at its floor and 6 upright ones.
        k.cells[c as usize].mat[3] = OPEN;
        assert_eq!(count(&k), (18, 0));
        // What nobody has seen is not drawn.
        k.cells[c as usize].known = 1 << 15;
        assert_eq!(count(&k), (0, 0));
    }

    #[test]
    fn rooms_reach_three_steps_from_people() {
        let mut k = soil(12);
        let mut row = vec![k.grid.at(1, 5).unwrap()];
        for _ in 0..8 {
            row.push(k.grid.nb(row[row.len() - 1], 0).unwrap());
        }
        for c in &row {
            k.cells[*c as usize].mat[2..4].fill(OPEN);
        }
        let cells = |m: &Mesh| {
            let floors =
                m.n.iter()
                    .zip(&m.cell)
                    .filter(|x| x.0[1] > 0.5)
                    .map(|x| x.1[0] as i32);
            floors
                .collect::<std::collections::BTreeSet<i32>>()
                .into_iter()
                .collect::<Vec<i32>>()
        };
        assert_eq!(cells(&k.rooms(&[(row[4], 2)], 14)), [2, 3, 4, 5, 6, 7, 8]);
        // Nobody in the ground, or the cut lies above no part of it: nothing is drawn.
        assert!(k.rooms(&[], 14).v.is_empty());
        assert!(k.rooms(&[(row[4], 8)], 14).v.is_empty());
        assert!(k.rooms(&[(row[4], 2)], 1).v.is_empty());
        // The walls end at the cut.
        let low = k.rooms(&[(row[4], 2)], 2);
        assert!(low.v.iter().all(|p| p[1] <= 3.0 * LEVEL + 0.001));
    }

    #[test]
    fn edges_joins_neighbours() {
        let mut k = soil(8);
        let c = k.grid.at(4, 4).unwrap();
        let q = k.grid.nb(c, 0).unwrap();
        k.cells[c as usize].mat[3] = OPEN;
        k.cells[q as usize].mat[3] = OPEN;
        // 5 closed sides each, 6 upright edges each, and one line on the floor between them.
        assert_eq!(count(&k), (2 * (5 + 5 + 6), 1));
        // Two levels high: the edge between the levels is drawn once for each closed side.
        k.cells[q as usize].mat[3] = 1;
        k.cells[c as usize].mat[4] = OPEN;
        assert_eq!(count(&k), (3 * 6 + 2 * 6, 0));
    }
}
