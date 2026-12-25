//! What a client is sent: the world as one player sees it (§10.6, §19.6). A frame holds only
//! what changed since the frame before it. The same file reads frames back.

use super::base::site_need;
use super::play::Match;
use super::tune::*;
use super::world::*;
use alloc::collections::{BTreeMap, BTreeSet};
use alloc::string::String;
use alloc::vec::Vec;

/// Kinds of item in a frame. Each item is a list of whole numbers.
pub mod item {
    pub const ME: u8 = 0;
    pub const PLAYER: u8 = 1;
    pub const UNIT: u8 = 2;
    pub const BUILDING: u8 = 3;
    pub const OWN: u8 = 4;
    pub const JOB: u8 = 5;
    pub const CHARGE: u8 = 6;
    pub const DROP: u8 = 7;
    pub const RUIN: u8 = 8;
    pub const PORTAL: u8 = 9;
    pub const WORM: u8 = 10;
    pub const SCRAP: u8 = 11;
    pub const MARKET: u8 = 12;
    pub const OFFER: u8 = 13;
    pub const EMBARGO: u8 = 14;
    pub const STATUS: u8 = 15;
    pub const INTEL: u8 = 16;
}

/// The bits of a unit's flags.
pub mod flag {
    pub const WORKS: i32 = 1;
    pub const CARRIES: i32 = 2;
    pub const CLOAKED: i32 = 4;
    pub const STASIS: i32 = 8;
    pub const CAUGHT: i32 = 16;
    pub const FIGHTS: i32 = 32;
    pub const CLIMBS: i32 = 64;
    pub const LADDER: i32 = 128;
    pub const FLIES: i32 = 256;
    pub const TOP: i32 = 512;
    pub const HIDDEN: i32 = 1024;
}

pub type Items = BTreeMap<(u8, u32), Vec<i32>>;

/// The memory of what one client has been sent.
#[derive(Default)]
pub struct Viewer {
    pub player: u8,
    last: Items,
    vis: Vec<u16>,
    zone: Vec<u8>,
    epoch: u32,
    pub fresh: bool,
}

fn put(out: &mut Vec<u8>, v: i32) {
    let mut z = ((v << 1) ^ (v >> 31)) as u32;
    while z >= 0x80 {
        out.push(z as u8 | 0x80);
        z >>= 7;
    }
    out.push(z as u8);
}

fn order_code(o: &Order) -> (i32, i32) {
    let t = |t: &Target| match t {
        Target::Unit(u) => *u as i32,
        Target::Building(b, _) => *b as i32,
    };
    match o {
        Order::None => (0, 0),
        Order::Move(n) => (1, *n as i32),
        Order::Sweep(n) => (2, *n as i32),
        Order::Patrol(n, _) => (3, *n as i32),
        Order::Attack(x) => (4, t(x)),
        Order::Hold => (6, 0),
        Order::Enter(b, _) => (7, *b as i32),
        Order::Work(w) => match *w {
            Work::Gather { res, cell, .. } => (20 + i32::from(res), cell as i32),
            Work::Farm { granary, .. } => (25, granary as i32),
            Work::Build(b) => (26, b as i32),
            Work::Repair(b) => (27, b as i32),
            Work::Dig { cell, .. } => (28, cell as i32),
            Work::Fill { cell, .. } => (29, cell as i32),
            Work::Recycle { cell, .. } => (30, cell as i32),
            Work::Plant { cell, .. } => (31, cell as i32),
            Work::Burn { cell } => (32, cell as i32),
            Work::Crank(b) => (33, b as i32),
            Work::Ruin { ruin } => (34, ruin as i32),
            Work::Pick { cell } => (35, cell as i32),
            Work::Dry { cell } => (36, cell as i32),
        },
        Order::Cross(w, _) => (8, *w as i32),
        Order::Regroup(_) => (9, 0),
        Order::Convert(x, _) => (10, t(x)),
        Order::Heal(u) => (11, *u as i32),
        Order::Inspect => (12, 0),
        Order::Charge(c) => (13, *c as i32),
        Order::Phase(n) => (14, *n as i32),
        Order::Join(u) => (15, *u as i32),
        Order::Toggle(b) => (16, *b as i32),
        Order::Trade(_) => (17, 0),
    }
}

/// The places at which two lists of one length differ. Most parts are equal and are passed over
/// as a whole.
fn changes<T: PartialEq>(a: &[T], b: &[T]) -> Vec<u32> {
    let mut out = Vec::new();
    for (k, (x, y)) in a.chunks(64).zip(b.chunks(64)).enumerate() {
        if x != y {
            out.extend((0..x.len()).filter(|i| x[*i] != y[*i]).map(|i| (k * 64 + i) as u32));
        }
    }
    out
}

impl Viewer {
    pub fn new(player: u8) -> Viewer {
        Viewer { player, fresh: true, ..Viewer::default() }
    }

    /// The next frame for the client.
    pub fn frame(&mut self, m: &mut Match) -> Vec<u8> {
        let p = self.player;
        let w = &m.world;
        let full = self.fresh || self.epoch != m.epoch;
        self.fresh = false;
        self.epoch = m.epoch;
        let n = w.grid.len();
        let mut out = Vec::new();
        for v in [w.tick as i32, i32::from(full), w.grid.w, w.grid.h, i32::from(p)] {
            put(&mut out, v);
        }
        if full {
            self.vis = alloc::vec![0; n];
            self.zone = alloc::vec![NOBODY; n];
            self.last.clear();
        }
        let x = &w.players[p as usize];
        // Cells.
        let cells: Vec<u32> = if full {
            (0..n as u32).filter(|c| x.mem.get(*c).known != 0).collect()
        } else {
            let d = m.scratch.dirty.get(p as usize);
            let s: BTreeSet<u32> = d.into_iter().flatten().copied().collect();
            s.into_iter().collect()
        };
        put(&mut out, cells.len() as i32);
        for c in cells {
            let k = x.mem.get(c);
            let y = &k.column;
            put(&mut out, c as i32);
            let mut lo = 0u32;
            let mut hi = 0u32;
            for l in 0..8 {
                lo |= u32::from(y.mat[l]) << (4 * l);
                if l < 7 {
                    hi |= u32::from(y.mat[l + 8]) << (4 * l);
                }
            }
            for v in [
                i32::from(k.known),
                lo as i32,
                hi as i32,
                i32::from(y.water),
                i32::from(y.uw),
                i32::from(y.fert / 100),
                i32::from(y.tree / 500) + i32::from(y.tree > 0),
                i32::from(y.forage),
                i32::from(y.mud) | i32::from(y.bare) << 1,
                y.farm as i32,
            ] {
                put(&mut out, v);
            }
        }
        // Sight and zones.
        let new = changes(&self.vis, &x.vis);
        put(&mut out, new.len() as i32);
        let mut at = 0;
        for c in new {
            put(&mut out, (c - at) as i32);
            at = c;
            put(&mut out, i32::from(x.vis[c as usize]));
        }
        self.vis.copy_from_slice(&x.vis);
        // The zone of an enemy shows as the player last saw it.
        let show = |c: u32| {
            let (z, old) = (w.zone[c as usize], x.zones[c as usize]);
            if w.friends(z, p) || x.vis[c as usize] != 0 || w.friends(old, p) { z } else { old }
        };
        let new: Vec<(u32, u8)> =
            (0..n as u32).map(|c| (c, show(c))).filter(|(c, z)| self.zone[*c as usize] != *z).collect();
        put(&mut out, new.len() as i32);
        let mut at = 0;
        for (c, z) in new {
            put(&mut out, (c - at) as i32);
            at = c;
            put(&mut out, i32::from(z));
            self.zone[c as usize] = z;
        }
        // Items.
        let items = self.items(m);
        let changed: Vec<_> = items.iter().filter(|(k, v)| self.last.get(k) != Some(v)).collect();
        put(&mut out, changed.len() as i32);
        for (k, v) in changed {
            out.push(k.0);
            put(&mut out, k.1 as i32);
            put(&mut out, v.len() as i32);
            v.iter().for_each(|x| put(&mut out, *x));
        }
        let gone: Vec<_> = self.last.keys().filter(|k| !items.contains_key(k)).collect();
        put(&mut out, gone.len() as i32);
        for k in gone {
            out.push(k.0);
            put(&mut out, k.1 as i32);
        }
        self.last = items;
        if let Some(d) = m.scratch.dirty.get_mut(p as usize) {
            d.clear();
        }
        out
    }

    /// The events of one tick that the player sees or hears, to be added after a frame.
    pub fn events(&self, m: &Match) -> Vec<(Vec<i32>, String)> {
        let w = &m.world;
        let p = self.player;
        let x = &w.players[p as usize];
        let see = |c: u32| x.vis[c as usize] != 0;
        let level = |c: u32, bit: u8| x.vis[c as usize] >> bit & 1 == 1;
        let none = String::new;
        let mut out = Vec::new();
        for e in &w.events {
            match e {
                Event::Note(q, t) if *q == p || *q == NOBODY => out.push((alloc::vec![0], t.clone())),
                Event::Alarm(q, c) if *q == p => out.push((alloc::vec![1, *c as i32], none())),
                Event::Shot { from, to, origin, cell, kind, ticks, at }
                    if level(*origin, at.0) || level(*cell, at.1) => out.push((
                        [*from, *to, *origin, *cell, u32::from(*kind), u32::from(*ticks)]
                            .iter()
                            .fold(alloc::vec![2], |mut v, x| {
                                v.push(*x as i32);
                                v
                            }),
                        none(),
                    )),
                // Under ground that still stands, a blast shows only to those who see its level.
                Event::Blast { cell, li, n }
                    if level(*cell, if *li < 15 && w.map.get(*cell).top() > i32::from(*li) { *li } else { 15 }) =>
                {
                    out.push((alloc::vec![3, *cell as i32, i32::from(*li), i32::from(*n)], none()));
                }
                Event::Collapse { cell, kind } if see(*cell) => {
                    out.push((alloc::vec![4, *cell as i32, i32::from(*kind)], none()));
                }
                Event::Slide { cell, n } if level(*cell, 15) => {
                    out.push((alloc::vec![10, *cell as i32, i32::from(*n)], none()));
                }
                Event::Death { cell, unit, at } if level(*cell, *at) => {
                    out.push((alloc::vec![5, *cell as i32, *unit as i32], none()));
                }
                Event::Portal { cell } if see(*cell) => out.push((alloc::vec![6, *cell as i32], none())),
                Event::Rewind { player, seconds } => {
                    out.push((alloc::vec![7, i32::from(*player), *seconds], none()));
                }
                Event::Chat { from, to, text } => {
                    let all = *to == NOBODY;
                    if all || *from == p || w.friends(*from, p) {
                        out.push((alloc::vec![8, i32::from(*from), i32::from(all)], text.clone()));
                    }
                }
                Event::End => out.push((alloc::vec![9], none())),
                _ => {}
            }
        }
        out
    }

    pub fn items(&self, m: &Match) -> Items {
        let w = &m.world;
        let p = self.player;
        let x = &w.players[p as usize];
        let mut out: Items = BTreeMap::new();
        // The player.
        let mut v: Vec<i32> = Vec::new();
        v.extend(x.stock);
        v.extend(x.room);
        v.extend([
            x.pop,
            x.cap,
            x.spies,
            x.tech as u32 as i32,
            (x.tech >> 32) as i32,
            if x.countdown < 0 { -1 } else { x.countdown / 200 },
            i32::from(x.landed),
            i32::from(x.alive),
            i32::from(w.is_attacked(p)),
            REWIND_MAX - m.used[p as usize],
            i32::from(x.off),
        ]);
        v.extend(x.black);
        v.extend(x.half);
        v.extend(x.priority.map(i32::from));
        v.extend(w.all_slots(p));
        v.push(x.research.len() as i32);
        for (t, n) in &x.research {
            v.push(i32::from(*t));
            v.push(n * 10 / (TECHS[*t as usize].2 * TPS).max(1));
        }
        v.push(x.research_queue.len() as i32);
        v.extend(x.research_queue.iter().map(|t| i32::from(*t)));
        out.insert((item::ME, 0), v);
        for (i, q) in w.players.iter().enumerate() {
            let mut v = alloc::vec![
                i32::from(q.alive),
                i32::from(q.ai),
                i32::from(x.stance.get(i).copied().unwrap_or(0)),
                i32::from(q.stance.get(p as usize).copied().unwrap_or(0)),
                i32::from(w.level(p, i as u8)),
                i32::from(q.won),
            ];
            v.extend(q.name.chars().map(|c| c as i32));
            out.insert((item::PLAYER, i as u32), v);
        }
        for u in w.units.values() {
            if let Some(v) = self.unit(w, p, u) {
                out.insert((item::UNIT, u.id), v);
            }
        }
        for (id, b) in &x.seen {
            let mut v = alloc::vec![
                b.kind as i32,
                i32::from(b.owner),
                b.cell as i32,
                b.base,
                b.h,
                b.depth,
                b.hp / HP,
                b.max / HP,
                i32::from(b.done),
                b.open,
                i32::from(b.garrison[0]),
                i32::from(b.garrison[1]),
                i32::from(b.garrison[2]),
                i32::from(b.pad),
                i32::from(b.glider),
                i32::from(b.uni),
                b.tube as i32,
                i32::from(b.part),
                b.seg as i32,
                b.cells.len() as i32,
            ];
            v.extend(b.cells.iter().map(|c| *c as i32));
            out.insert((item::BUILDING, *id), v);
        }
        for b in w.blds.values().filter(|b| b.owner == p) {
            out.insert((item::OWN, b.id), own(w, b));
        }
        for j in w.jobs.values().filter(|j| w.friends(j.owner, p)) {
            let mut v = alloc::vec![i32::from(j.fill), i32::from(j.mine), j.pile as i32, j.prisms.len() as i32];
            for (c, m) in &j.prisms {
                v.extend([*c as i32, i32::from(*m)]);
            }
            out.insert((item::JOB, j.id), v);
        }
        for c in w.charges.values().filter(|c| w.friends(c.owner, p)) {
            let mut v = alloc::vec![
                if c.at == u32::MAX { -1 } else { c.at as i32 },
                i32::from(c.armed),
                c.warp.map_or(-1, |w| w as i32),
                c.stasis.map_or(-1, |s| s.0),
                c.cell as i32,
                c.prisms.len() as i32,
            ];
            for (c, m) in &c.prisms {
                v.extend([*c as i32, i32::from(*m)]);
            }
            out.insert((item::CHARGE, c.id), v);
        }
        // Things that lie on the ground stay on the map as the player last saw them.
        out.extend(x.left.iter().map(|(k, v)| (*k, v.1.clone())));
        for q in &w.portals {
            out.insert((item::PORTAL, q.cell), alloc::vec![(q.opened + PORTAL_T) as i32]);
        }
        for (i, q) in w.worms.iter().enumerate() {
            out.insert((item::WORM, i as u32), alloc::vec![q.cell as i32]);
        }
        let mut v = Vec::new();
        for (g, y) in w.market {
            v.push((y * 100 / g.max(1)) as i32);
            v.push(g as i32);
        }
        v.push(i32::from(w.has_discount(p)));
        out.insert((item::MARKET, 0), v);
        for o in w.offers.iter().filter(|o| o.from == p || o.to == p) {
            let mut v = alloc::vec![i32::from(o.from), i32::from(o.to), o.ends as i32];
            v.extend(o.give);
            v.extend(o.ask);
            out.insert((item::OFFER, o.id), v);
        }
        for (i, e) in w.embargoes.iter().enumerate() {
            out.insert(
                (item::EMBARGO, i as u32),
                alloc::vec![i32::from(e.owner), i32::from(e.destroyer), e.ends as i32],
            );
        }
        let (pp, left) = m.pause.map_or((-1, 0), |x| (i32::from(x.0), x.1 / TPS));
        out.insert(
            (item::STATUS, 0),
            alloc::vec![
                pp,
                left,
                m.replay.as_ref().map_or(-1, |r| ((r.to.saturating_sub(w.tick)) / TPS as u32) as i32),
                m.replay.as_ref().map_or(-1, |r| i32::from(r.player)),
                i32::from(w.over),
                w.speed,
                (m.clock / TPS as u32) as i32,
            ],
        );
        if w.has(p, Tech::Intelligence) {
            let mut sum: BTreeMap<[u8; 3], (i32, u32)> = BTreeMap::new();
            for (n, t) in x.intel.values() {
                let e = sum.entry(*n).or_insert((0, 0));
                e.0 += 1;
                e.1 = e.1.max(*t);
            }
            for (n, (k, t)) in sum {
                let id = u32::from(n[0]) * 49 + u32::from(n[1]) * 7 + u32::from(n[2]);
                // The time since it was seen changes in steps of 5 seconds.
                let ago = (w.tick - t) as i32 / (5 * TPS) * 5;
                out.insert(
                    (item::INTEL, id),
                    alloc::vec![i32::from(n[0]), i32::from(n[1]), i32::from(n[2]), k, ago],
                );
            }
        }
        out
    }

    fn unit(&self, w: &World, p: u8, u: &Unit) -> Option<Vec<i32>> {
        let own = u.owner == p;
        if !w.sees(p, u) || (u.kind == UK::Spy && u.cloak && !w.friends(p, u.owner)) {
            return None;
        }
        let fooled = w.fooled(p, u);
        let kind = if fooled { UK::Worker } else { u.kind };
        // The enemy sees a disguised spy as one of its own workers.
        let owner = if fooled { p } else { u.owner };
        let mut fl = 0;
        let mut set = |b: bool, f: i32| fl |= if b { f } else { 0 };
        let working = matches!(u.order, Order::Work(_)) && !u.moving();
        set(working || (u.t > 0 && !fooled && u.kind == UK::Spy), flag::WORKS);
        set(u.carry.is_some(), flag::CARRIES);
        set(u.cloak, flag::CLOAKED);
        set(u.stasis > w.tick, flag::STASIS);
        set(u.kind == UK::Spy && !own && !fooled, flag::CAUGHT);
        set(u.strike != 0, flag::FIGHTS);
        set(u.climb != 0, flag::CLIMBS);
        set(u.ladder != 0, flag::LADDER);
        set(u.fly.is_some(), flag::FLIES);
        let top = w.blds.get(&u.inside).is_some_and(|b| b.garrison == u.id);
        set(top, flag::TOP);
        set(u.inside != 0 && !top, flag::HIDDEN);
        let (nc, nf) = u.next.map_or((-1, 0), |n| (n.0 as i32, i32::from(n.1)));
        let t = match u.target {
            Some(Target::Unit(t)) => t as i32,
            Some(Target::Building(t, _)) => t as i32,
            None => 0,
        };
        let f = u.fly.unwrap_or(Flight { x: 0, y: 0, alt: 0, heading: 0, t: 0, size: 0, land: false });
        let mut v = alloc::vec![
            i32::from(owner),
            kind as i32,
            i32::from(u.n[0]),
            i32::from(u.n[1]),
            i32::from(u.n[2]),
            (i64::from(u.hp.max(0)) * 100 / i64::from(u.max.max(1))) as i32,
            u.cell as i32,
            i32::from(u.f),
            nc,
            nf,
            if u.climb != 0 {
                u.climb_t / 100
            } else {
                (i64::from(u.prog) * 1000 / i64::from(u.need.max(1))) as i32
            },
            u.inside as i32,
            fl,
            if fooled { 0 } else { t },
            f.x,
            f.y,
            f.alt,
            i32::from(f.heading),
            match u.carry {
                Some(Load::Res(r, _)) => i32::from(r),
                Some(Load::Soil(..)) => 5,
                None => -1,
            },
        ];
        if own {
            let (o, t) = order_code(&u.order);
            v.extend([
                o,
                t,
                u.queue.len() as i32,
                u.boom,
                i32::from(u.level),
                i32::from(u.spies),
                i32::from(u.enemy_control),
                i32::from(u.sabotage),
                i32::from(u.mode),
                i32::from(u.assigned),
                u.hp / HP,
                u.max / HP,
                w.fight_range(u, u.cell),
            ]);
        } else if fooled {
            // What the entry of an own worker holds, without a sign of the spy.
            let (o, t) = match u.order {
                Order::Work(_) | Order::Move(_) => order_code(&u.order),
                _ => (0, 0),
            };
            let hp = (i64::from(u.hp) * i64::from(SOLDIER_HP) / i64::from(u.max.max(1))) as i32;
            let k = i32::from(u.assigned);
            v.extend([o, t, u.queue.len() as i32, 0, 0, 0, 0, 0, 0, k, hp / HP, SOLDIER_HP / HP, u.range()]);
        }
        Some(v)
    }
}

/// What only the owner knows of a building.
fn own(w: &World, b: &Building) -> Vec<i32> {
    let c = w.site_cost(b);
    let mut v = alloc::vec![
        i32::from(b.paid),
        (i64::from(b.work) * 100 / i64::from(b.need.max(1))) as i32,
        b.want_h,
        b.want_depth,
        i32::from(b.up),
        i32::from(b.mode),
        b.rally.map_or(-1, |r| r.node as i32),
        i32::from(b.flooded) + 2 * i32::from(b.broken),
        b.crystals,
        b.held[0],
        b.held[1],
        b.held[2],
        b.tube as i32,
        i32::from(b.feed),
        b.farms.iter().map(|f| f.cells.len() as i32).sum(),
        b.farm_want,
        b.method as i32,
        i32::from(b.glider),
        b.glider_t / (GLIDER_T / 10 * i32::from(b.glider.max(1))),
        b.pump.0 as i32,
        b.pump.1 as i32,
        i32::from(b.burn),
        w.tower_room(b),
        b.garrison as i32,
        c[0],
        c[1],
        c[2],
        c[3],
        site_need(b) / 200,
        i32::from(b.uni),
        b.back.map_or(-1, |x| x.1 as i32),
    ];
    v.push(b.queue.len() as i32);
    for (i, q) in b.queue.iter().enumerate() {
        let t = w.prod_cost(q).1;
        let (k, n) = match q {
            Prod::Worker => (0, [0; 3]),
            Prod::Soldier => (1, [0; 3]),
            Prod::Spy(c) => (2, [*c, 0, 0]),
            Prod::Forge(n) => (3, *n),
        };
        v.extend([k, i32::from(n[0]), i32::from(n[1]), i32::from(n[2])]);
        v.push(if i == 0 { b.prog * 10 / t.max(1) } else { 0 });
    }
    v.push(b.inside.len() as i32);
    v.extend(b.inside.iter().map(|u| *u as i32));
    v.push(b.gliders.len() as i32);
    v.extend(b.gliders.iter().map(|g| i32::from(*g)));
    v
}

/// Reads whole numbers out of a frame. A frame that ends too early gives zeros.
pub struct Reader<'a> {
    pub b: &'a [u8],
    pub i: usize,
}
impl Reader<'_> {
    pub fn byte(&mut self) -> u8 {
        self.i += 1;
        self.b.get(self.i - 1).copied().unwrap_or(0)
    }
    pub fn int(&mut self) -> i32 {
        let (mut z, mut s) = (0u32, 0);
        loop {
            let b = self.byte();
            z |= u32::from(b & 0x7F).checked_shl(s).unwrap_or(0);
            s += 7;
            if b & 0x80 == 0 || s > 35 {
                break;
            }
        }
        (z >> 1) as i32 ^ -((z & 1) as i32)
    }
    pub fn done(&self) -> bool {
        self.i >= self.b.len()
    }
}
