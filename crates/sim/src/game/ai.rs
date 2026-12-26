//! The computer player. It gives ordinary commands and knows only what its player has seen.
//! This file holds the economy; `war` holds the army, `craft` walls, tunnels, gliders and spies,
//! and `talk` trade, alliances and rewinds.

mod craft;
mod talk;
mod war;

use super::cmd::{Command, op, order};
use super::tune::*;
use super::world::*;
use alloc::collections::BTreeSet;
use alloc::vec::Vec;

/// What a computer player keeps in mind (`Player::mind`). It changes these numbers with the act
/// `op::MIND`, so that they are part of the command log and come back with a rewind.
pub mod mind {
    /// Until this tick the army stays at home.
    pub const GUARD: usize = 0;
    /// Number of attack waves sent.
    pub const WAVES: usize = 1;
    /// Tick of the last raid, of the last scout and of the last offer of trade.
    pub const RAID: usize = 2;
    pub const SCOUT: usize = 3;
    pub const OFFER: usize = 4;
    /// Shape of the ring of walls, or 0 without one, and the tick of the last look at its place.
    pub const RING: usize = 5;
    /// Tick at which the city was last safe, and at which it last had a city center.
    pub const SAFE: usize = 6;
    pub const CENTER: usize = 7;
    /// Number of rewinds asked for.
    pub const REWINDS: usize = 8;
    /// Tunnel: entry node plus 1, exit node, and the tick at which the digging began.
    pub const TUNNEL: usize = 9;
    pub const EXIT: usize = 10;
    pub const DUG: usize = 11;
    pub const LOOK: usize = 12;
    /// The cell of the city center around which the ring was chosen.
    pub const RING_AT: usize = 13;
    pub const SLOTS: usize = 14;
}

fn cmd(op: u8, a: Vec<i32>) -> Command {
    Command { op, a, ..Command::default() }
}

struct Mind<'a> {
    w: &'a World,
    p: u8,
    /// Seconds of rewind that the player has left.
    rest: i32,
    out: Vec<Command>,
    stock: [i32; 5],
    minute: i32,
    /// Number of players still in the match.
    alive: i32,
    /// The cells of every structure that the player sees or remembers.
    blds: BTreeSet<u32>,
}

/// The commands of a computer player for the present second.
pub fn think(w: &World, p: u8, rest: i32) -> Vec<Command> {
    let x = &w.players[p as usize];
    let mut m = Mind {
        w,
        p,
        rest,
        out: Vec::new(),
        stock: x.stock,
        minute: w.tick as i32 / (60 * TPS),
        alive: w.players.iter().filter(|x| x.alive).count() as i32,
        blds: x.seen.values().flat_map(|b| b.cells.iter().copied()).collect(),
    };
    m.run();
    m.out
}

impl Mind<'_> {
    fn say(&mut self, op: u8, a: Vec<i32>) {
        self.out.push(cmd(op, a));
    }
    fn keep(&mut self, slot: usize, v: i32) {
        self.say(op::MIND, alloc::vec![slot as i32, v]);
    }
    fn kept(&self, slot: usize) -> i32 {
        self.w.players[self.p as usize].mind[slot]
    }
    /// True if at least so many seconds have passed since the tick in a slot; 0 counts as never.
    fn since(&self, slot: usize, secs: i32) -> bool {
        self.kept(slot) == 0 || self.w.tick as i32 - self.kept(slot) >= secs * TPS
    }
    /// Orders units; the numbers are kind, flags, first and second argument.
    fn order(&mut self, k: i32, a: i32, b: i32, us: &[&Unit]) {
        if !us.is_empty() {
            let mut v = alloc::vec![k, 0, a, b];
            v.extend(us.iter().map(|u| u.id as i32));
            self.say(op::ORDER, v);
        }
    }
    /// Whether the player has ever seen the surface of a cell.
    fn known(&self, c: u32) -> bool {
        self.w.players[self.p as usize].mem.get(c).known >> 15 & 1 == 1
    }
    /// The ground of a cell as the player last saw it. The decisions read this and not the map, on
    /// which changes out of sight would show.
    fn ground(&self, c: u32) -> &Column {
        &self.w.players[self.p as usize].mem.get(c).column
    }
    /// Whether a structure stands on a cell, as far as the player knows.
    fn built(&self, c: u32) -> bool {
        self.blds.contains(&c)
    }
    /// An enemy that is still in the match. Everybody is told when a player is out of it.
    fn foe(&self, q: u8) -> bool {
        self.w.enemies(self.p, q) && self.w.players[q as usize].alive
    }
    fn count(&self, k: BK) -> usize {
        self.w.blds.values().filter(|b| b.owner == self.p && b.kind == k).count()
    }
    fn done(&self, k: BK) -> Option<&Building> {
        self.w.blds.values().find(|b| b.owner == self.p && b.kind == k && b.done)
    }
    fn has(&self, t: Tech) -> bool {
        self.w.has(self.p, t)
    }
    fn afford(&mut self, c: &Cost, spare: i32) -> bool {
        let ok = (0..4).all(|i| c[i] == 0 || self.stock[i] >= c[i] + spare);
        if ok {
            for i in 0..4 {
                self.stock[i] -= c[i];
            }
        }
        ok
    }

    fn run(&mut self) {
        let (w, p) = (self.w, self.p);
        let me = &w.players[p as usize];
        let flying = w.units.values().find(|u| u.owner == p && u.fly.is_some());
        if let Some(u) = flying
            && !me.landed
        {
            self.fly(u);
            return;
        }
        if self.rewind() || self.give_up() {
            return;
        }
        let home = w
            .blds
            .values()
            .filter(|b| b.owner == p && b.kind == BK::Center)
            .min_by_key(|b| b.id)
            .or_else(|| w.blds.values().find(|b| b.owner == p));
        let Some(home) = home else {
            if let Some(u) = w.units.values().find(|u| u.owner == p) {
                self.place(BK::Center, u.cell, 0, 14, 1);
            }
            return;
        };
        let at = home.cell;
        if self.count(BK::Center) == 0 {
            self.place(BK::Center, at, 1, 20, 1);
        }
        self.balance();
        self.produce();
        self.research(at);
        self.build(at);
        self.army(at);
        self.claim_ruins();
        self.trade();
        self.widen(at);
        self.man_sites();
        self.flee(at);
        self.spies(at);
        self.walls(at);
        self.tunnel(at);
        self.air(at);
        self.scout(at);
        self.talk();
    }

    /// The barracks of the player, complete or not.
    fn barracks(&self) -> i32 {
        [BK::MeleeB, BK::MagicB, BK::RangedB].iter().map(|k| self.count(*k) as i32).sum()
    }

    /// Workers that each resource needs, from what the city uses in a minute and from the reserve
    /// that its next steps take.
    fn shares(&self, hands: i32) -> [i32; 5] {
        let (w, p) = (self.w, self.p);
        let me = &w.players[p as usize];
        // A combining center forges a unit of 6 in a minute.
        let men = (self.barracks() * 60 * TPS / SOLDIER_T).min(self.count(BK::Combining) as i32 * 60 * TPS / FORGE_T);
        let grow = if hands < AI_WORKERS { 60 * TPS / WORKER_T * self.count(BK::Center) as i32 } else { 0 };
        let study = if self.has(Tech::Launchpad) { 0 } else { 60 };
        let use_ = [
            grow * WORKER_FOOD + men * (SOLDIER_FOOD + MERGE_COST) + study,
            AI_TIMBER + men * AI_TIMBER_MAN,
            if hands < 9 { 0 } else { AI_STONE + men * AI_STONE_MAN },
            if hands < 12 { 0 } else { AI_METAL + men * MERGE_COST },
            if hands < 14 { 0 } else if self.has(Tech::TimeTower) || me.stock[CRYSTALS] < 50 { AI_CRYSTAL } else { 0 },
        ];
        let want = AI_STORE;
        // What one worker brings in a minute.
        let farm = if self.has(Tech::Intensive) { 60 } else { 32 };
        let rate = [farm, 32, 90, 90, 25];
        let x: [i32; 5] = core::array::from_fn(|i| {
            if me.stock[i] >= me.room[i] - 50 || me.stock[i] > AI_PLENTY {
                return 0;
            }
            (use_[i] + if use_[i] > 0 { (want[i] - me.stock[i]).clamp(-use_[i], 300) } else { 0 }) * 100 / rate[i]
        });
        let sum = x.iter().sum::<i32>().max(1);
        x.map(|x| (x * hands + sum / 2) / sum)
    }


    /// Divides the workers among the resources: a worker without work takes up what is short, and
    /// each second some change from what is plentiful.
    fn balance(&mut self) {
        let (w, p) = (self.w, self.p);
        let me = &w.players[p as usize];
        let mut have = [0i32; 5];
        let mut idle = 0;
        let mut free: Vec<(usize, u32)> = Vec::new();
        for u in w.units.values().filter(|u| u.owner == p && u.kind == UK::Worker) {
            let r = match u.order {
                Order::Work(Work::Gather { res, .. }) => res as usize,
                Order::Work(Work::Farm { .. }) => FOOD,
                Order::None => {
                    idle += 1;
                    continue;
                }
                _ => continue,
            };
            have[r] += 1;
            if u.carry.is_none() {
                free.push((r, u.id));
            }
        }
        let hands = have.iter().sum::<i32>() + idle;
        let need = self.shares(hands);
        let lack = |i: usize| need[i] - have[i];
        let mut off = 0i32;
        // If the short resources cannot be reached, everything is allowed.
        if idle < 4 {
            for i in 0..5 {
                if need[i] == 0 || lack(i) <= 0 && (0..5).any(|j| lack(j) > 0) {
                    off |= 1 << (i + 2);
                }
            }
        }
        if i32::from(me.off) != off {
            self.say(op::OFF, alloc::vec![off]);
        }
        if idle == 0 && (w.tick / 20).is_multiple_of(3) {
            let over = (0..5).max_by_key(|i| (-lack(*i), *i)).unwrap_or(0);
            let under = (0..5).map(lack).max().unwrap_or(0);
            if lack(over) <= -2 && under >= 2 {
                let n = (-lack(over)).min(under).min(3) as usize;
                let go: Vec<&Unit> =
                    free.iter().rev().filter(|x| x.0 == over).take(n).map(|x| &w.units[&x.1]).collect();
                self.order(order::RELEASE, 0, 0, &go);
            }
        }
    }

    /// Swaps what lies unused in the stores for what is missing (§8.8).
    fn trade(&mut self) {
        if self.done(BK::Market).is_none() || self.w.tick % 60 >= 20 {
            return;
        }
        let s = &self.w.players[self.p as usize].stock;
        let (Some(low), Some(high)) =
            ((0..4).min_by_key(|i| (s[*i], *i)), (0..4).max_by_key(|i| (s[*i], *i)))
        else {
            return;
        };
        // Without workers and without the food for one, everything else waits for food.
        let (w, p) = (self.w, self.p);
        if s[FOOD] < WORKER_FOOD && !w.units.values().any(|u| u.owner == p && u.kind == UK::Worker) {
            if let Some(i) = (1..4).max_by_key(|i| (s[*i], *i)).filter(|i| s[*i] > 0) {
                self.say(op::SWAP, alloc::vec![i as i32, 100, FOOD as i32]);
            }
            return;
        }
        if s[low] < 200 && s[high] > 400 {
            self.say(op::SWAP, alloc::vec![high as i32, 100, low as i32]);
        }
    }

    /// Looks for a missing resource, and builds a store beside a source that lies far away.
    fn widen(&mut self, at: u32) {
        let (w, p) = (self.w, self.p);
        let me = &w.players[p as usize];
        let hands = w.units.values().filter(|u| u.owner == p && u.kind == UK::Worker).count();
        if self.done(BK::Center).is_none() || w.tick % 100 >= 20 || hands < 8 {
            return;
        }
        let known = |c: u32| me.mem.get(c).known >> 15 & 1 == 1;
        for (mat, res, k) in
            [(STONE, ROCK, BK::Quarry), (ORE, METAL, BK::Mine), (CRYSTAL, CRYSTALS, BK::Center)]
        {
            let low = if res == CRYSTALS { 60 } else { 150 };
            if me.stock[res] >= low || (res != ROCK && self.count(BK::Combining) == 0) {
                continue;
            }
            // Is there still something to take within reach of a store?
            let near = |c: u32| {
                w.blds.values().any(|b| {
                    b.owner == p && (b.kind == k || b.kind == BK::Center) && w.grid.dist(b.cell, c) <= 24
                })
            };
            let left = |c: u32| {
                w.grid.disc(c, 3).iter().any(|q| {
                    let m = me.mem.get(*q);
                    !self.built(*q) && (3..m.column.top()).any(|l| m.known >> l & 1 == 1 && m.column.kind(l) == mat)
                })
            };
            // Workers who still find some there are the sign that more lies under what can be seen.
            let digs = w.units.values().filter(|u| u.owner == p && u.kind == UK::Worker).any(
                |u| matches!(u.order, Order::Work(Work::Gather { res: r, cell, .. }) if r as usize == res && near(cell)),
            );
            let here = w.lodes.iter().any(|l| l.1 == mat && known(l.0) && near(l.0) && (digs || left(l.0)));
            if here {
                continue;
            }
            let far = w
                .lodes
                .iter()
                .filter(|l| l.1 == mat && known(l.0) && left(l.0) && !near(l.0))
                .filter(|l| w.shown_zone(p, l.0) == NOBODY)
                .min_by_key(|l| (w.grid.dist(l.0, at), l.0));
            let open = w.blds.values().any(|b| b.owner == p && b.pending() && b.kind == k);
            if let Some(l) = far
                && w.grid.dist(l.0, at) < 60
                && tech_of(k).is_none_or(|t| self.has(t))
            {
                if open {
                    continue;
                }
                if self.afford(&k.data().0, 0) && self.place(k, l.0, 6, 14, 1) {
                    continue;
                }
            }
            // Without the means for a store beside it, some workers carry it the long way.
            if let Some(l) = far
                && me.stock[res] < 20
                && res != CRYSTALS
            {
                let walks = |u: &&Unit| matches!(u.order, Order::Work(Work::Gather { res: r, .. }) if r as usize == res);
                let mine = |u: &&Unit| u.owner == p && u.kind == UK::Worker;
                if w.units.values().filter(mine).filter(walks).count() < 3 {
                    let go: Vec<&Unit> = w
                        .units
                        .values()
                        .filter(mine)
                        .filter(|u| u.carry.is_none() && matches!(u.order, Order::None | Order::Work(Work::Gather { .. })))
                        .take(4)
                        .collect();
                    self.order(order::GATHER, l.0 as i32, -1, &go);
                }
            }
            let scout = w
                .units
                .values()
                .filter(|u| u.owner == p && u.kind == UK::Worker)
                .find(|u| matches!(u.order, Order::Move(_)));
            let idle = w.units.values().find(|u| {
                u.owner == p && u.kind == UK::Worker && matches!(u.order, Order::None | Order::Work(Work::Gather { .. }))
            });
            if let (None, Some(u)) = (scout, idle) {
                let n = w.grid.len() as u32;
                let to = (0..n / 23)
                    .map(|i| i * 23)
                    .filter(|c| !known(*c) && !w.grid.is_edge(*c))
                    .min_by_key(|c| (w.grid.dist(*c, u.cell), *c));
                if let Some(c) = to {
                    self.out.push(cmd(
                        op::ORDER,
                        alloc::vec![order::MOVE, 0, w.surface(c) as i32, 0, u.id as i32],
                    ));
                }
                return;
            }
        }
    }

    /// The first flight: over the map until a good place for a city is seen, then to that place.
    fn fly(&mut self, u: &Unit) {
        let w = self.w;
        let Some(f) = u.fly else { return };
        let (x, y) = w.grid.xy(u.cell);
        let m = 11;
        let inside = |x: i32, y: i32| x >= m && y >= m && x < w.grid.w - m && y < w.grid.h - m;
        let flat = |c: u32, r: i32| {
            let t = w.map.get(c).top();
            w.grid.disc(c, r).iter().all(|q| {
                let z = w.map.get(*q);
                z.top() == t && !z.wet(t) && z.bld == 0
            })
        };
        let best = self.site();
        let secs = w.tick as i32 / TPS;
        let head = i32::from(f.heading);
        let mut to = None;
        // Later a worse place is good enough.
        if let Some((worth, c)) = best
            && worth >= AI_SITE - secs * AI_SITE / 60
        {
            let (dx, dy) = (w.grid.xy(c).0 - x, w.grid.xy(c).1 - y);
            if dx.abs() <= 3 && dy.abs() <= 3 && flat(u.cell, 1) || f.alt < ZERO + 9 && flat(u.cell, 1) {
                self.say(op::LAND, alloc::vec![u.id as i32]);
                return;
            }
            // First along one axis, then along the other.
            let along = [dx, dy, -dx, -dy][head as usize & 3];
            if along <= 2 {
                to = Some(match (dx, dy) {
                    _ if dx.abs() > dy.abs() => 1 - dx.signum(),
                    _ => 2 - dy.signum(),
                });
            }
        } else {
            // A flight along the edge turns into the map.
            to = match head % 2 {
                0 if y < m => Some(1),
                0 if y >= w.grid.h - m => Some(3),
                1 if x < m => Some(0),
                1 if x >= w.grid.w - m => Some(2),
                _ => None,
            };
            if f.alt < ZERO + 9 && inside(x, y) && flat(u.cell, 1) {
                self.say(op::LAND, alloc::vec![u.id as i32]);
                return;
            }
        }
        if let Some(to) = to.filter(|t| *t != head) {
            self.say(op::STEER, alloc::vec![u.id as i32, to]);
        }
    }

    /// The best place for the first city in the ground seen so far, with its worth: near berries,
    /// trees, stone, metal and crystals.
    fn site(&self) -> Option<(i32, u32)> {
        let w = self.w;
        let g = w.grid;
        let me = &w.players[self.p as usize];
        let n = g.len() as u32;
        let known = |c: u32| self.known(c);
        let food: Vec<u32> = (0..n).filter(|c| known(*c) && me.mem.get(*c).column.forage > 0).collect();
        let trees: Vec<u32> = (0..n).filter(|c| known(*c) && self.ground(*c).tree > 0).step_by(6).collect();
        let sum = |v: &[u32], c: u32, far: i32| -> i32 {
            v.iter().map(|q| g.dist(*q, c)).filter(|d| *d <= far).map(|d| 1000 / (d + 5)).sum()
        };
        (0..n)
            .step_by(7)
            .filter(|c| known(*c))
            .filter(|c| {
                let (x, y) = g.xy(*c);
                x >= 13 && y >= 13 && x < g.w - 13 && y < g.h - 13
            })
            .filter_map(|c| {
                let berries = sum(&food, c, 16);
                if berries == 0 {
                    return None;
                }
                let lodes: i32 = w
                    .lodes
                    .iter()
                    .filter(|l| known(l.0) && g.dist(l.0, c) <= 18)
                    .map(|l| if l.1 == CRYSTAL { 100 } else { 200 } * 10 / (g.dist(l.0, c) + 5))
                    .sum();
                let worth = berries + sum(&trees, c, 14).min(500) + lodes;
                let t = self.ground(c).top();
                let flat = g.disc(c, 4).iter().all(|q| {
                    let z = self.ground(*q);
                    known(*q) && z.top() == t && !z.wet(t) && !self.built(*q) && z.forage == 0 && z.tree == 0
                });
                flat.then_some((worth, c))
            })
            .max()
    }

    /// Workers run from enemy soldiers that come near, and take up their work again later.
    fn flee(&mut self, at: u32) {
        let (w, p) = (self.w, self.p);
        let foes: Vec<&Unit> = w
            .units
            .values()
            .filter(|u| u.kind == UK::Soldier && u.fly.is_none() && u.inside == 0 && w.enemies(p, u.owner) && w.sees(p, u))
            .collect();
        if foes.is_empty() {
            return;
        }
        let g = w.grid;
        let mut runs: Vec<(u32, Vec<&Unit>)> = Vec::new();
        for u in w.units.values().filter(|u| u.owner == p && u.kind == UK::Worker && u.inside == 0 && u.fly.is_none()) {
            let Some(f) = foes.iter().min_by_key(|f| (g.dist(f.cell, u.cell), f.id)) else { continue };
            if g.dist(f.cell, u.cell) > AI_FLEE || matches!(u.order, Order::Move(_)) {
                continue;
            }
            // To the other side of the city center, seen from the enemy.
            let ((x, y), (fx, fy)) = (g.xy(at), g.xy(f.cell));
            let (dx, dy) = (x - fx, y - fy);
            let n = dx.abs().max(dy.abs()).max(1);
            let c = g.at((x + dx * 12 / n).clamp(2, g.w - 3), (y + dy * 12 / n).clamp(2, g.h - 3)).unwrap_or(at);
            let c = g.disc(c, 4).into_iter().find(|c| !self.built(*c)).unwrap_or(c);
            if g.dist(c, u.cell) <= 5 {
                continue;
            }
            match runs.iter_mut().find(|r| r.0 == c) {
                Some(r) => r.1.push(u),
                None => runs.push((c, alloc::vec![u])),
            }
        }
        for (c, us) in runs {
            self.order(order::MOVE, w.surface(c) as i32, 0, &us);
        }
    }

    /// Calls workers from gathering to sites that are paid or can be paid. Without a call a site
    /// waits until a worker has nothing to do.
    fn man_sites(&mut self) {
        let (w, p) = (self.w, self.p);
        let crew = |b: u32| w.units.values().filter(|u| u.order == Order::Work(Work::Build(b))).count();
        let all = w.units.values().filter(|u| u.owner == p && u.kind == UK::Worker).count();
        // Workers who wait at a site that cannot be paid go back to other work.
        let waits = |u: &&Unit| {
            matches!(u.order, Order::Work(Work::Build(b))
                if w.blds.get(&b).is_some_and(|b| b.pending() && !b.paid && !w.can_pay(p, &w.site_cost(b))))
        };
        let back: Vec<&Unit> = w.units.values().filter(|u| u.owner == p && u.assigned).filter(waits).collect();
        self.order(order::RELEASE, 0, 0, &back);
        let mut left = w.players[p as usize].stock;
        let sites: Vec<(u32, u32, bool)> = w
            .blds
            .values()
            .filter(|b| b.owner == p && b.pending())
            .filter(|b| {
                let c = w.site_cost(b);
                let ok = b.paid || (0..4).all(|i| left[i] >= c[i]);
                if ok && !b.paid {
                    (0..4).for_each(|i| left[i] -= c[i]);
                }
                ok
            })
            .filter(|b| w.bad.get(&(b.cell, 100)).is_none_or(|t| *t <= w.tick))
            .map(|b| (b.id, b.cell, b.kind == BK::Wall))
            .collect();
        // At most a third of all workers builds.
        let mut free = (all / 3).saturating_sub(sites.iter().map(|s| crew(s.0)).sum());
        let mut called: Vec<i32> = Vec::new();
        for (b, c, wall) in sites {
            let want = if wall { 1 } else { 3 };
            let have = crew(b);
            if have >= want || free == 0 {
                continue;
            }
            let mut go = self.hands(c, called.len() + want - have);
            go.retain(|u| !called.contains(u));
            go.truncate((want - have).min(free));
            if go.is_empty() {
                continue;
            }
            free -= go.len();
            called.extend(&go);
            let mut a = alloc::vec![order::BUILD, 0, b as i32, 0];
            a.extend(go);
            self.say(op::ORDER, a);
        }
    }

    /// The nearest workers that gather and carry nothing, at most `n`.
    fn hands(&self, at: u32, n: usize) -> Vec<i32> {
        let (w, p) = (self.w, self.p);
        let mut v: Vec<(i32, i32)> = w
            .units
            .values()
            .filter(|u| u.owner == p && u.kind == UK::Worker && u.carry.is_none() && u.inside == 0)
            .filter(|u| matches!(u.order, Order::None | Order::Work(Work::Gather { .. })))
            .map(|u| (w.grid.dist(u.cell, at), u.id as i32))
            .filter(|u| u.0 <= REACH)
            .collect();
        v.sort_unstable();
        v.into_iter().take(n).map(|u| u.1).collect()
    }

    /// Places a building at the nearest fitting place around a cell.
    fn place(&mut self, k: BK, at: u32, lo: i32, hi: i32, h: i32) -> bool {
        let w = self.w;
        // No building stands in the way of the planned walls.
        let home = w.blds.values().find(|b| b.owner == self.p && b.kind == BK::Center).map_or(at, |b| b.cell);
        let walls = self.wall_cells(home);
        let wide = if k == BK::TimeTower { 2 } else { 1 };
        for d in lo..=hi {
            let mut ring = Vec::new();
            w.grid.ring(at, d, &mut ring);
            let n = ring.len();
            for i in 0..n {
                let c = ring[(i + self.p as usize * 5 + w.tick as usize / 20) % n];
                if w.check_place(self.p, k, c, 0, None).is_err() {
                    continue;
                }
                // A free way of one cell stays open around every building, and sources stay free.
                let clear = w.grid.disc(c, wide + 1).iter().all(|q| {
                    let x = self.ground(*q);
                    !self.known(*q) || !self.built(*q) && x.forage == 0 && (x.top() == 0 || x.kind(x.top() - 1) < STONE)
                });
                let lode = w.lodes.iter().any(|l| {
                    w.grid.dist(l.0, c) < 6 && self.known(l.0)
                });
                let trees = w.grid.disc(c, wide).iter().filter(|q| self.ground(**q).tree > 0).count();
                let line = !walls.is_empty() && w.grid.disc(c, wide).iter().any(|q| walls.contains(q));
                if clear && trees == 0 && !line && (!lode || k == BK::TimeTower) {
                    self.say(op::PLACE, alloc::vec![k as i32, c as i32, 0, -1, h]);
                    return true;
                }
            }
        }
        false
    }

    /// The cells of the planned ring of walls around the city center on a cell.
    fn wall_cells(&self, at: u32) -> Vec<u32> {
        match self.kept(mind::RING) {
            s @ 1.. if self.kept(mind::RING_AT) == at as i32 => self.ring(at, s).into_iter().flatten().flatten().collect(),
            _ => Vec::new(),
        }
    }

    /// The nearest cell where a combining center fits with its six barracks (§11.2): first without
    /// the loss of trees or berries, then over trees.
    fn center_cell(&self, at: u32) -> Option<u32> {
        let w = self.w;
        let g = w.grid;
        let mut kept = w.reserved(self.p);
        // No space lies across the ring of walls: nothing else can be built on it.
        kept.extend(self.wall_cells(at));
        let clear = |c: u32, trees: bool| {
            let x = self.ground(c);
            !self.built(c) && (trees || x.tree == 0) && x.forage == 0 && x.kind(x.top() - 1) < STONE && !kept.contains(&c)
        };
        for trees in [false, true] {
            for c in g.disc(at, AI_CITY).into_iter().skip(7) {
                let fits = |c: u32| g.disc(c, 1).iter().all(|q| clear(*q, trees));
                // The barracks of a center that was destroyed can join the new one.
                let old = |x: &super::base::Plot| {
                    w.on(x.cell).is_some_and(|b| b.owner == self.p && b.cell == x.cell && b.kind.barracks() == Some(x.t))
                };
                if fits(c)
                    && super::base::plots(g, c).iter().all(|x| clear(x.lane, trees) && (fits(x.cell) || old(x)))
                    && w.check_place(self.p, BK::Combining, c, 0, None).is_ok()
                {
                    return Some(c);
                }
            }
        }
        None
    }

    fn produce(&mut self) {
        let (w, p) = (self.w, self.p);
        let me = &w.players[p as usize];
        let workers = w.units.values().filter(|u| u.owner == p && u.kind == UK::Worker).count() as i32;
        let want = AI_WORKERS;
        // Single soldiers outside, who merge in the field.
        let mut ones = [0i32; 3];
        for u in w.units.values().filter(|u| u.owner == p && u.kind == UK::Soldier && u.soldiers() == 1) {
            (0..3).for_each(|i| ones[i] += i32::from(u.n[i]));
        }
        let mix = self.wanted();
        // A type that the next units do not need waits with fewer soldiers.
        let most = |t: usize| if mix[t] == 0 { 1 } else { AI_HELD };
        let first = AI_FIRST;
        let foes = self.seen_foes(AI_RECALL);
        // Without a first army the soldiers get the food before the last workers.
        let held = w.blds.values().filter(|b| b.owner == p).map(|b| b.held.iter().sum::<i32>()).sum::<i32>();
        let men: i32 = w.units.values().filter(|u| u.owner == p && u.kind == UK::Soldier).map(|u| u.soldiers()).sum();
        let few = self.barracks() > 0 && men + held < AI_FIRST_ARMY;
        // Research that waits for food comes before soldiers, unless enemies are near.
        let next = me.research_queue.first().map_or(0, |t| TECHS[*t as usize].1[FOOD]);
        let calm = self.kept(mind::SAFE) + 20 * TPS >= w.tick as i32;
        let save = if calm && next > 0 && !(few && workers >= AI_FEW) { next + SOLDIER_FOOD } else { 0 };
        for b in w.blds.values().filter(|b| b.owner == p && b.works()) {
            match b.kind {
                BK::Center if b.queue.is_empty() && workers < want && me.pop < me.cap && (workers < AI_FEW || !few || me.stock[FOOD] >= 150) => {
                    self.out.push(cmd(op::PRODUCE, alloc::vec![b.id as i32, 0, 0, 0, 0, 1]));
                }
                BK::MeleeB | BK::MagicB | BK::RangedB => {
                    let t = b.kind.barracks().unwrap_or(0);
                    // Only the combining center makes units of all three types (§10.8), so every
                    // barracks feeds it, except in the first minutes of an early attack.
                    let center = w.blds.get(&b.tube);
                    // A full center sends the next soldiers into the field, where they merge too.
                    let room = center.is_none_or(|c| c.held[t] < most(t));
                    let feed = room;
                    if b.feed != feed {
                        self.say(op::FEED, alloc::vec![b.id as i32, i32::from(feed)]);
                    }
                    let full = match center {
                        Some(c) if feed => c.held[t] >= most(t),
                        _ => ones[t] >= AI_SINGLES,
                    };
                    if b.queue.is_empty() && workers >= first && me.pop < me.cap && !full && me.stock[FOOD] >= save {
                        self.say(op::PRODUCE, alloc::vec![b.id as i32, 1, 0, 0, 0, 1]);
                    }
                }
                BK::Combining if !b.queue.iter().any(|q| matches!(q, Prod::Forge(_))) => {
                    let h = b.held;
                    let sets = h.iter().copied().min().unwrap_or(0);
                    let sum: i32 = h.iter().sum();
                    let n = if sum >= 6 && self.minute >= AI_SMALL {
                        self.answer(h, 6, &foes, false)
                    } else if sets >= 2 {
                        Some([2, 2, 2])
                    } else if sets >= 1 && self.minute < AI_SMALL {
                        Some([1, 1, 1])
                    } else if sum >= 4 && self.minute < AI_SMALL {
                        // One type is missing: use what is there.
                        Some(core::array::from_fn(|i| h[i].min(3) as u8))
                    } else {
                        None
                    };
                    if let Some(n) = n {
                        let n = n.map(i32::from);
                        self.say(op::PRODUCE, alloc::vec![b.id as i32, 3, n[0], n[1], n[2], 1]);
                    }
                }
                _ => {}
            }
        }
    }

    fn research(&mut self, at: u32) {
        const PLAN: &[Tech] = &[
            Tech::Combining,
            Tech::Tower,
            Tech::Granary,
            Tech::Standard,
            Tech::Mill,
            Tech::Quarry,
            Tech::Melee,
            Tech::Magic,
            Tech::Ranged,
            Tech::Mine,
            Tech::Market,
            Tech::Intensive,
            Tech::Planting,
            Tech::TimeTower,
            Tech::ImprovedSeed,
            Tech::Wall,
            Tech::Gate,
            Tech::FasterMining,
            Tech::Fertilization,
            Tech::Intelligence,
            Tech::Hospital,
            Tech::Launchpad,
        ];
        let w = self.w;
        let me = &w.players[self.p as usize];
        if !me.research_queue.is_empty() {
            return;
        }
        // Three barracks train more soldiers than a center forges, so a second center is worth more
        // than three more barracks at the first one. Without room for it the city takes those.
        let centers = self.count(BK::Combining);
        let tight = self.minute >= 15
            && centers < AI_GROUPS
            && self.done(BK::Combining).is_some()
            && self.barracks() >= 3 * centers as i32
            && w.can_pay(self.p, &BK::Combining.data().0)
            && !self.has(Tech::Tubes)
            && self.center_cell(at).is_none();
        let more: &[Tech] = if tight { &[Tech::Tubes] } else { &[] };
        let next = more.iter().chain(PLAN).find(|t| !self.has(**t) && !me.research.iter().any(|r| r.0 == **t as u8));
        if let Some(t) = next {
            self.say(op::RESEARCH, alloc::vec![*t as i32]);
        }
    }

    fn build(&mut self, at: u32) {
        let (w, p) = (self.w, self.p);
        let me = &w.players[p as usize];
        if self.done(BK::Center).is_none() {
            return;
        }
        // Farms as large as the workers allow: one worker farms 7 cells.
        let hands = w.units.values().filter(|u| u.owner == p && u.kind == UK::Worker).count();
        let fields = AI_FIELD;
        let cells = |b: &Building| b.farms.iter().map(|f| f.cells.len() as i32).sum::<i32>();
        let own = || w.blds.values().filter(|b| b.owner == p && b.kind == BK::Granary);
        // One worker farms 7 cells.
        let places: i32 = own().map(|b| if b.done { cells(b).max(b.farm_want.min(28)) / 7 } else { fields / 7 }).sum();
        let gather = hands as i32 * 4 / 5;
        let farms_short = self.has(Tech::Standard) && self.shares(gather)[FOOD] > places - 1;
        // Double yield outweighs the faster wear of the land for the first 69 minutes.
        let method = if self.has(Tech::Intensive) { Method::Intensive } else { Method::Standard };
        let farms = w
            .blds
            .values()
            .filter(|b| b.owner == p && b.kind == BK::Granary && b.done && (b.farm_want < fields || b.method != method))
            .map(|b| b.id)
            .next();
        if let Some(g) = farms
            && self.has(Tech::Standard)
        {
            self.out.push(cmd(op::FARM, alloc::vec![g as i32, fields, method as i32]));
        }
        // A rich city builds more at a time.
        let rich = (0..4).all(|i| me.stock[i] >= if i == 0 { 300 } else { 500 });
        let open = w.blds.values().filter(|b| b.owner == p && b.pending() && b.kind != BK::Wall).count();
        let fair = me.stock[TIMBER] >= 200 && me.stock[ROCK] >= 150;
        if open >= if rich { 4 } else if fair { 3 } else { 2 } {
            return;
        }
        let one = |k: BK| (k, 1usize);
        let mut plan = alloc::vec![one(BK::Combining), one(BK::Granary), one(BK::Mill), one(BK::Quarry)];
        // A city that starts again after a defeat needs food before all else.
        if me.stock[FOOD] < 50 {
            plan.swap(0, 1);
        }
        // Housing: a tower whenever the population comes near the cap.
        // Low towers house people at less cost, and are up sooner.
        let tower_h = if me.cap < 45 { 3 } else { 7 };
        let most = AI_PEOPLE;
        let spare = 4 + self.barracks() + if rich { 10 } else { 0 };
        if self.has(Tech::Tower) && me.pop + spare >= me.cap && me.cap < most {
            let c = tower_cost(tower_h);
            // Without room for it the rest of the plan goes on.
            if !self.afford(&c, 0) || self.place(BK::Tower, at, 6, 26, tower_h) {
                return;
            }
        }
        // The first three barracks need the same goods, and they come first.
        if self.barracks() >= 3 && me.stock[CRYSTALS] >= TIME_TOWER_CRYSTALS && self.has(Tech::TimeTower) && self.count(BK::TimeTower) == 0 {
            // Without room for it the rest of the plan goes on.
            if !self.afford(&BK::TimeTower.data().0, 0) || self.place(BK::TimeTower, at, 4, 26, 1) {
                return;
            }
        }
        plan.extend([one(BK::MeleeB), one(BK::MagicB), one(BK::RangedB), one(BK::Mine)]);
        plan.push((BK::Granary, 2));
        plan.push(one(BK::Market));
        // One combining center forges 6 soldiers a minute, and three barracks train 9: each
        // group of the four buildings makes the best units.
        for n in 2..=AI_GROUPS {
            plan.extend([(BK::Combining, n), (BK::MeleeB, n), (BK::MagicB, n), (BK::RangedB, n)]);
            if n == 2 {
                plan.push(one(BK::Hospital));
            }
        }
        // The combining center becomes a university, which trains spies (§12).
        let ready = self.count(BK::MagicB) > 0 && self.count(BK::RangedB) > 0 && self.count(BK::Market) > 0;
        if ready
            && !w.blds.values().any(|b| b.owner == p && (b.uni || b.kind == BK::Combining && b.up != 0))
            && let Some(b) = self.done(BK::Combining)
        {
            let id = b.id as i32;
            if self.afford(&BK::University.data().0, 0) {
                self.out.push(cmd(op::UPGRADE, alloc::vec![id]));
            }
            return;
        }
        // Granaries and barracks both take timber: after two granaries the first three barracks come
        // before more fields.
        let enough = self.barracks() < 3 && self.count(BK::Granary) > 1;
        if farms_short && !enough && self.count(BK::Granary) > 0 && self.count(BK::Combining) > 0 {
            plan.insert(0, (BK::Granary, self.count(BK::Granary) + 1));
        }
        // A second city center trains workers beside the first one, and the city outlives the loss of
        // one. Without a granary the city needs food first.
        if self.minute >= AI_CENTER_AT && hands >= 16 && (self.barracks() >= 1 || !self.has(Tech::Melee)) && self.done(BK::Granary).is_some() {
            plan.insert(0, (BK::Center, 2));
        }
        // A type that is not researched yet is passed over: the next centers with their spaces come
        // early, and that order won more matches than one group after the other.
        for (k, n) in plan {
            if self.count(k) >= n {
                continue;
            }
            if !tech_of(k).is_none_or(|t| self.has(t)) {
                continue;
            }
            if self.afford(&k.data().0, 0) {
                let near = if k == BK::Combining {
                    if let Some(c) = self.center_cell(at) {
                        self.say(op::PLACE, alloc::vec![BK::Combining as i32, c as i32, 0, -1, 1]);
                        return;
                    }
                    // There is no room for it: the next item of the plan has its turn.
                    continue;
                } else if let Some(t) = k.barracks() {
                    // On the space of the center that the fewest barracks of the type feed.
                    let own = |b: &&Building| b.owner == p;
                    let to = w
                        .blds
                        .values()
                        .filter(own)
                        .filter_map(|c| {
                            let x = w.open_plots(c).into_iter().find(|x| x.t == t && w.check_place(p, k, x.cell, 0, None).is_ok())?;
                            let feeds = |b: &&Building| b.kind == k && w.grid.dist(b.cell, c.cell) == PLOT;
                            Some((w.blds.values().filter(own).filter(feeds).count(), !c.done, c.id, x.cell))
                        })
                        .min();
                    if let Some(x) = to {
                        self.say(op::PLACE, alloc::vec![k as i32, x.3 as i32, 0, -1, 1]);
                        return;
                    }
                    if self.count(k) > 0 {
                        continue;
                    }
                    at
                } else {
                    at
                };
                if !self.place(k, near, 3, 14, 1) && !self.place(k, at, 4, 20, 1) {
                    // There is no room for it: the next item of the plan has its turn.
                    continue;
                }
            }
            return;
        }
    }

    /// Builds a time tower on the ruins of an enemy's time tower (§5.8).
    fn claim_ruins(&mut self) {
        let (w, p) = (self.w, self.p);
        let me = &w.players[p as usize];
        for ((k, _), (c, v)) in &me.left {
            // Its goods, its former owner or −1, and its cells: as the player last saw the ruins.
            if *k != super::view::item::RUIN || v[CRYSTALS] <= TIME_TOWER_CRYSTALS || v[5] < 0 || w.friends(v[5] as u8, p) {
                continue;
            }
            // Out of sight the ruins may be gone.
            if me.vis[*c as usize] == 0 {
                continue;
            }
            if !self.afford(&BK::TimeTower.data().0, 0) {
                return;
            }
            // Any place that touches the ruins takes them over: the nearest that fits.
            let fits = |q: &u32| {
                w.check_place(p, BK::TimeTower, *q, 0, None).is_ok_and(|x| w.ruin_at(&x.0).is_some())
            };
            if let Some(q) = w.grid.disc(*c, 4).into_iter().find(fits) {
                self.out.push(cmd(op::PLACE, alloc::vec![BK::TimeTower as i32, q as i32, 0, -1, 1]));
                return;
            }
        }
    }
}
