//! The computer player. It gives ordinary commands and knows only what its player has seen.

use super::cmd::{Command, op, order};
use super::tune::*;
use super::world::*;
use alloc::vec::Vec;

fn cmd(op: u8, a: Vec<i32>) -> Command {
    Command { op, a, ..Command::default() }
}

struct Mind<'a> {
    w: &'a World,
    p: u8,
    out: Vec<Command>,
    stock: [i32; 5],
}

/// The commands of a computer player for the present second.
pub fn think(w: &World, p: u8) -> Vec<Command> {
    let mut m = Mind { w, p, out: Vec::new(), stock: w.players[p as usize].stock };
    m.run();
    m.out
}

impl Mind<'_> {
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
        // Strength 1 decides something only every few seconds, as a person who learns the game does.
        if me.ai == 1 && !(w.tick / TPS as u32).is_multiple_of(AI_SLOW) {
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
        // Few workers gather only what the next steps cost.
        let n = w.units.values().filter(|u| u.owner == p && u.kind == UK::Worker).count();
        let off = match n {
            0..=6 => 0b111_0000,
            7..=10 => 0b110_0000,
            _ if !self.has(Tech::Ranged) => 0b100_0000,
            _ => 0,
        };
        if me.off != off {
            self.out.push(cmd(op::OFF, alloc::vec![i32::from(off)]));
        }
        self.produce();
        self.research();
        self.build(at);
        self.army(at);
        self.spies(at);
        self.claim_ruins();
        self.trade();
        self.widen(at);
    }

    /// Swaps what lies unused in the stores for what is missing (§8.8).
    fn trade(&mut self) {
        if self.done(BK::Market).is_none() || self.w.tick % 200 >= 20 {
            return;
        }
        let s = &self.w.players[self.p as usize].stock;
        let (Some(low), Some(high)) =
            ((0..4).min_by_key(|i| (s[*i], *i)), (0..4).max_by_key(|i| (s[*i], *i)))
        else {
            return;
        };
        if s[low] < 150 && s[high] > 500 {
            self.out.push(cmd(op::SWAP, alloc::vec![high as i32, 150, low as i32]));
        }
    }

    /// Looks for a missing resource, and builds a store beside a source that lies far away.
    fn widen(&mut self, at: u32) {
        let (w, p) = (self.w, self.p);
        let me = &w.players[p as usize];
        if self.done(BK::Center).is_none() || w.tick % 100 >= 20 {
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
                    let x = w.map.get(*q);
                    x.bld == 0 && (3..x.top()).any(|l| x.kind(l) == mat)
                })
            };
            let here = w.lodes.iter().any(|l| l.1 == mat && known(l.0) && near(l.0) && left(l.0));
            if here {
                continue;
            }
            let far = w
                .lodes
                .iter()
                .filter(|l| l.1 == mat && known(l.0) && left(l.0) && !near(l.0))
                .filter(|l| w.zone[l.0 as usize] == NOBODY)
                .min_by_key(|l| (w.grid.dist(l.0, at), l.0));
            let open = w.blds.values().any(|b| b.owner == p && b.pending() && b.kind == k);
            if let Some(l) = far
                && w.grid.dist(l.0, at) < 60
                && tech_of(k).is_none_or(|t| self.has(t))
            {
                if !open && self.afford(&k.data().0, 0) {
                    self.place(k, l.0, 6, 14, 1);
                }
                continue;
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

    fn fly(&mut self, u: &Unit) {
        let w = self.w;
        let c = u.cell;
        let (x, y) = w.grid.xy(c);
        let m = 11;
        let inside = x >= m && y >= m && x < w.grid.w - m && y < w.grid.h - m;
        // A flight along the edge turns into the map.
        let head = u.fly.map_or(0, |f| f.heading);
        let turn = match head % 2 {
            0 if y < m => Some(1),
            0 if y >= w.grid.h - m => Some(3),
            1 if x < m => Some(0),
            1 if x >= w.grid.w - m => Some(2),
            _ => None,
        };
        if let Some(to) = turn {
            self.out.push(cmd(op::STEER, alloc::vec![u.id as i32, to]));
        }
        let t = w.map.get(c).top();
        let flat = |r: i32| {
            w.grid.disc(c, r).iter().all(|q| {
                let z = w.map.get(*q);
                z.top() == t && !z.wet(t) && z.bld == 0
            })
        };
        let low = u.fly.is_some_and(|f| f.alt < ZERO + 9);
        // Food near the site feeds the first workers.
        let food = w
            .grid
            .disc(c, 13)
            .iter()
            .filter(|q| w.players[self.p as usize].mem.get(**q).column.forage > 0)
            .count();
        if inside && flat(4) && food > 0 || low && flat(1) {
            self.out.push(cmd(op::LAND, alloc::vec![u.id as i32]));
        }
    }

    /// Places a building at the nearest fitting place around a cell.
    fn place(&mut self, k: BK, at: u32, lo: i32, hi: i32, h: i32) -> bool {
        let w = self.w;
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
                let clear = w.grid.disc(c, 2).iter().all(|q| {
                    let x = w.map.get(*q);
                    x.bld == 0 && x.forage == 0 && (x.top() == 0 || x.kind(x.top() - 1) < STONE)
                });
                let lode = w.lodes.iter().any(|l| {
                    w.grid.dist(l.0, c) < 6 && w.players[self.p as usize].mem.get(l.0).known >> 15 & 1 == 1
                });
                let trees = w.grid.disc(c, 1).iter().filter(|q| w.map.get(**q).tree > 0).count();
                if clear && trees == 0 && (!lode || k == BK::TimeTower) {
                    self.out.push(cmd(op::PLACE, alloc::vec![k as i32, c as i32, 0, -1, h]));
                    return true;
                }
            }
        }
        false
    }

    fn produce(&mut self) {
        let (w, p) = (self.w, self.p);
        let me = &w.players[p as usize];
        let workers = w.units.values().filter(|u| u.owner == p && u.kind == UK::Worker).count() as i32;
        let want = 14 + i32::from(me.ai) * 8;
        // Soldiers who wait for a merge cost housing and do not fight: the food goes to the merge.
        let waiting: [i32; 3] = w
            .blds
            .values()
            .filter(|b| b.owner == p && b.kind == BK::Combining)
            .fold([0; 3], |s, b| core::array::from_fn(|i| s[i] + b.held[i]));
        for b in w.blds.values().filter(|b| b.owner == p && b.works()) {
            match b.kind {
                BK::Center if b.queue.is_empty() && workers < want && me.pop < me.cap => {
                    self.out.push(cmd(op::PRODUCE, alloc::vec![b.id as i32, 0, 0, 0, 0, 1]));
                }
                BK::MeleeB | BK::MagicB | BK::RangedB
                    if b.queue.is_empty()
                        && workers >= 12
                        && me.pop < me.cap
                        && b.kind.barracks().is_none_or(|t| waiting[t] < AI_WAITING) =>
                {
                    self.out.push(cmd(op::PRODUCE, alloc::vec![b.id as i32, 1, 0, 0, 0, 1]));
                }
                BK::Combining if !b.queue.iter().any(|q| matches!(q, Prod::Forge(_))) => {
                    let h = b.held;
                    let sets = h.iter().copied().min().unwrap_or(0);
                    let sum: i32 = h.iter().sum();
                    let n = if sets >= 2 && me.ai >= 2 {
                        Some([2, 2, 2])
                    } else if sets >= 1 {
                        Some([1, 1, 1])
                    } else if sum >= 4 {
                        // One type is missing: use what is there.
                        Some(core::array::from_fn(|i| h[i].min(3)))
                    } else {
                        None
                    };
                    if let Some(n) = n {
                        self.out.push(cmd(op::PRODUCE, alloc::vec![b.id as i32, 3, n[0], n[1], n[2], 1]));
                    }
                }
                _ => {}
            }
        }
    }

    fn research(&mut self) {
        const PLAN: &[Tech] = &[
            Tech::Combining,
            Tech::Granary,
            Tech::Standard,
            Tech::Mill,
            Tech::Quarry,
            Tech::Tower,
            Tech::Melee,
            Tech::Magic,
            Tech::Ranged,
            Tech::Mine,
            Tech::Intensive,
            Tech::Planting,
            Tech::Market,
            Tech::TimeTower,
            Tech::ImprovedSeed,
            Tech::Wall,
            Tech::Gate,
            Tech::FasterMining,
            Tech::Fertilization,
            Tech::Intelligence,
            Tech::Hospital,
        ];
        let me = &self.w.players[self.p as usize];
        if me.research_queue.is_empty()
            && let Some(t) = PLAN
                .iter()
                .find(|t| (**t != Tech::Intensive || me.ai >= 3) && !self.has(**t) && !me.research.iter().any(|r| r.0 == **t as u8))
        {
            self.out.push(cmd(op::RESEARCH, alloc::vec![*t as i32]));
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
        let fields = if hands >= 22 && me.stock[FOOD] < 400 { 49 } else { 28 };
        // Double yield outweighs the faster wear of the land for the first 69 minutes.
        let method = if me.ai >= 3 && self.has(Tech::Intensive) { Method::Intensive } else { Method::Standard };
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
        if w.blds.values().filter(|b| b.owner == p && b.pending()).count() >= 2 {
            return;
        }
        let one = |k: BK| (k, 1usize);
        let mut plan = alloc::vec![one(BK::Combining), one(BK::Granary), one(BK::Mill), one(BK::Quarry)];
        // A city that starts again after a defeat needs food before all else.
        if me.stock[FOOD] < 50 {
            plan.swap(0, 1);
        }
        // Housing: a tower whenever the population comes near the cap.
        let tower_h = 4 + i32::from(me.ai);
        let most = 60 + 40 * i32::from(me.ai);
        if self.has(Tech::Tower) && me.pop + 4 >= me.cap && me.cap < most {
            let c = tower_cost(tower_h);
            if self.afford(&c, 0) {
                self.place(BK::Tower, at, 6, 16, tower_h);
            }
            return;
        }
        if me.stock[CRYSTALS] >= TIME_TOWER_CRYSTALS && self.has(Tech::TimeTower) && self.count(BK::TimeTower) == 0 {
            if self.afford(&BK::TimeTower.data().0, 0) {
                self.place(BK::TimeTower, at, 4, 14, 1);
            }
            return;
        }
        plan.extend([one(BK::MeleeB), one(BK::MagicB), one(BK::RangedB), one(BK::Mine)]);
        plan.push((BK::Granary, 2));
        plan.push(one(BK::Market));
        if me.ai >= 2 {
            plan.extend([(BK::MeleeB, 2), (BK::MagicB, 2), (BK::RangedB, 2), (BK::Granary, 3), one(BK::Hospital)]);
        }
        // The combining center becomes a university, which trains spies (§12).
        let ready = self.count(BK::MagicB) > 0 && self.count(BK::RangedB) > 0 && self.count(BK::Market) > 0;
        if me.ai >= 2
            && ready
            && let Some(b) = self.done(BK::Combining).filter(|b| !b.uni && b.up == 0)
        {
            let id = b.id as i32;
            if self.afford(&BK::University.data().0, 0) {
                self.out.push(cmd(op::UPGRADE, alloc::vec![id]));
            }
            return;
        }
        for (k, n) in plan {
            if self.count(k) >= n {
                continue;
            }
            if !tech_of(k).is_none_or(|t| self.has(t)) {
                continue;
            }
            if self.afford(&k.data().0, 0) {
                let near = match k.barracks() {
                    Some(_) => self.done(BK::Combining).map_or(at, |b| b.cell),
                    None => at,
                };
                let hi = if k.barracks().is_some() { TUBE_MAX } else { 14 };
                if !self.place(k, near, 3, hi, 1) && !self.place(k, at, 4, 20, 1) {
                    // There is no room for it: the next item of the plan has its turn.
                    continue;
                }
            }
            return;
        }
    }

    fn army(&mut self, at: u32) {
        let (w, p) = (self.w, self.p);
        let me = &w.players[p as usize];
        let mut men: Vec<&Unit> =
            w.units.values().filter(|u| u.owner == p && u.kind == UK::Soldier && u.inside == 0).collect();
        // One unit in the top of each tower.
        for b in w.blds.values().filter(|b| b.owner == p && b.kind == BK::Tower && b.works()).take(3) {
            let coming = w.units.values().any(|u| matches!(u.order, Order::Enter(x, _) if x == b.id));
            if b.garrison == 0 && !coming
                && let Some(i) = men.iter().position(|u| u.order == Order::None)
            {
                let u = men.remove(i);
                self.out.push(cmd(op::ORDER, alloc::vec![order::ENTER, 0, b.id as i32, 1, u.id as i32]));
            }
        }
        let power: i32 = men.iter().map(|u| u.soldiers()).sum();
        let ids = |v: &[&Unit]| v.iter().map(|u| u.id as i32).collect::<Vec<i32>>();
        // Defend: an alarm calls every free unit to the enemy that is nearest to the base.
        let threat = w
            .units
            .values()
            .filter(|u| w.enemies(p, u.owner) && u.kind == UK::Soldier && w.sees(p, u))
            .filter(|u| w.grid.dist(u.cell, at) <= 24)
            .min_by_key(|u| (w.grid.dist(u.cell, at), u.id));
        if let Some(t) = threat {
            let free: Vec<&Unit> =
                men.iter().copied().filter(|u| matches!(u.order, Order::None)).collect();
            if !free.is_empty() {
                let mut a = alloc::vec![order::SWEEP, 0, w.surface(t.cell) as i32, 0];
                a.extend(ids(&free));
                self.out.push(cmd(op::ORDER, a));
            }
            return;
        }
        // Single soldiers at home merge before they go (§10.3).
        if me.ai >= 2 {
            let near = |u: &&Unit| {
                u.soldiers() == 1
                    && matches!(u.order, Order::None | Order::Move(_))
                    && w.grid.dist(u.cell, at) <= 26
            };
            let mut n = [0; 3];
            let mut group: Vec<&Unit> = Vec::new();
            for u in men.iter().copied().filter(near) {
                let t = (0..3).find(|t| u.n[*t] > 0).unwrap_or(0);
                // A unit of all three types comes only from the combining center (§10.8).
                let third = n[t] == 0 && n.iter().filter(|k| **k > 0).count() == 2;
                if n[t] < 3 && !third {
                    n[t] += 1;
                    group.push(u);
                }
            }
            let k = group.len() as i32;
            if k >= 3 && self.afford(&[k * MERGE_COST, k * MERGE_COST, 0, k * MERGE_COST], 0) {
                let c = group[0].cell;
                if group.iter().all(|u| w.grid.dist(u.cell, c) <= 3 && u.order == Order::None) {
                    self.out.push(cmd(op::MERGE, ids(&group)));
                } else if group.iter().all(|u| u.order == Order::None) {
                    let mut a = alloc::vec![order::MOVE, 0, group[0].node() as i32, 0];
                    a.extend(ids(&group));
                    self.out.push(cmd(op::ORDER, a));
                }
                men.retain(|u| !group.iter().any(|g| g.id == u.id));
            }
        }
        // Attack with enough soldiers; a wave grows with the length of the match.
        let minutes = (w.tick / (60 * TPS as u32)) as i32;
        if me.ai == 1 && minutes < AI_PEACE {
            return;
        }
        let need = (8 + minutes).min(AI_WAVE);
        let free: Vec<&Unit> = men.iter().copied().filter(|u| u.order == Order::None).collect();
        let free_power: i32 = free.iter().map(|u| u.soldiers()).sum();
        let away: Vec<&Unit> =
            free.iter().copied().filter(|u| w.grid.dist(u.cell, at) > 26).collect();
        let go = |v: &[&Unit], n: u32| {
            let mut a = alloc::vec![order::SWEEP, 0, n as i32, 0];
            a.extend(ids(v));
            cmd(op::ORDER, a)
        };
        // Nobody is left in sight: every unit searches another part of the map.
        let lost = !me.seen.values().any(|b| w.enemies(p, b.owner) && b.kind != BK::Wall);
        if lost && minutes >= 15 {
            let n = w.grid.len() as u32;
            for u in &free {
                let c = (w.tick / 20 * 31 + u.id * 7919) % n;
                if !w.grid.is_edge(c) {
                    let c = go(&[*u], w.surface(c));
                    self.out.push(c);
                }
            }
            return;
        }
        let goal = self.goal(away.first().map_or(at, |u| u.cell));
        if !away.is_empty() {
            // Units already on the attack go on to the next goal.
            if let Some(n) = goal {
                let c = go(&away, n);
                self.out.push(c);
            }
        } else if free_power >= need && power > 0
            && let Some(n) = goal
        {
            let c = go(&free, n);
            self.out.push(c);
        }
        let _ = power;
    }

    /// The next place to attack: a known enemy structure, or ground not seen yet.
    fn goal(&self, from: u32) -> Option<u32> {
        let (w, p) = (self.w, self.p);
        let me = &w.players[p as usize];
        let known = me
            .seen
            .values()
            .filter(|b| w.enemies(p, b.owner) && b.kind != BK::Wall)
            .min_by_key(|b| {
                let first = match b.kind {
                    BK::TimeTower => 0,
                    BK::Center => 1,
                    _ => 2,
                };
                (w.grid.dist(b.cell, from) / 12, first, b.cell)
            });
        if let Some(b) = known {
            return Some(w.surface(b.cell));
        }
        // Scout toward unseen ground, first toward the far side of the map.
        let n = w.grid.len() as u32;
        let (x, y) = w.grid.xy(me.entry);
        let far = w.grid.at(w.grid.w - 1 - x, w.grid.h - 1 - y).unwrap_or(0);
        let step = 37;
        (0..n / step)
            .map(|i| i * step)
            .filter(|c| me.mem.get(*c).known >> 15 & 1 == 0 && !w.grid.is_edge(*c))
            .min_by_key(|c| (w.grid.dist(*c, far) + w.grid.dist(*c, from), *c))
            .map(|c| w.surface(c))
            .or_else(|| {
                // Everything is known: look again at places that are out of sight.
                let k = w.tick / 200 * 7919 % n;
                Some(w.surface(k))
            })
    }

    /// Trains spies and lets each one blow up what stands in the way (§12.4). A spy without
    /// explosive looks for enemy spies at home (§12.2).
    fn spies(&mut self, at: u32) {
        let (w, p) = (self.w, self.p);
        let me = &w.players[p as usize];
        if me.ai < 2 {
            return;
        }
        let mine: Vec<&Unit> = w.units.values().filter(|u| u.owner == p && u.kind == UK::Spy).collect();
        let armed = mine.iter().filter(|u| u.boom >= SPY_BLOCK).count();
        if armed + 1 < me.ai as usize
            && mine.len() < me.ai as usize + 1
            && me.pop < me.cap
            && let Some(b) = self.done(BK::Combining).filter(|b| b.uni && b.up == 0)
            && !b.queue.iter().any(|q| matches!(q, Prod::Spy(_)))
        {
            self.out.push(cmd(op::PRODUCE, alloc::vec![b.id as i32, 2, i32::from(w.has_link(p)), 0, 0, 1]));
        }
        for u in mine.iter().filter(|u| u.order == Order::None && u.queue.is_empty()) {
            // Away from the own charge before it explodes.
            if w.charges.values().any(|c| c.owner == p && c.armed && w.grid.dist(c.cell, u.cell) <= 6) {
                self.out.push(cmd(op::ORDER, alloc::vec![order::MOVE, 0, w.surface(at) as i32, 0, u.id as i32]));
                continue;
            }
            if u.boom < SPY_BLOCK {
                if (w.tick / 20 + u.id).is_multiple_of(60) {
                    self.out.push(cmd(op::ORDER, alloc::vec![order::INSPECT, 0, 0, 0, u.id as i32]));
                }
                continue;
            }
            // Strength 2 attacks towers and production; strength 3 also what decides the match.
            let goal = me
                .seen
                .values()
                .filter(|b| w.enemies(p, b.owner) && b.done && !matches!(b.kind, BK::Wall | BK::Gate))
                .filter(|b| me.ai >= 3 || !matches!(b.kind, BK::Center | BK::TimeTower))
                .filter(|b| !w.charges.values().any(|c| c.owner == p && w.grid.dist(c.cell, b.cell) <= 1))
                .min_by_key(|b| {
                    let first = match b.kind {
                        BK::Tower => 0,
                        BK::TimeTower | BK::Combining => 6,
                        BK::Center => 10,
                        _ => 12,
                    };
                    (w.grid.dist(b.cell, u.cell) + first, b.cell)
                });
            let Some(b) = goal else { continue };
            let (x, y) = w.grid.xy(b.cell);
            let top = (b.base + b.h.max(1)).min(b.base + SPY_BLOCK / 9).min(LEVELS as i32);
            let mask = (b.base..top).fold(0, |m, l| m | 1 << l);
            let block: Vec<u32> = (y - 1..=y + 1)
                .flat_map(|j| (x - 1..=x + 1).map(move |i| (i, j)))
                .filter_map(|(i, j)| w.grid.at(i, j))
                .collect();
            if mask == 0 || block.len() < 9 {
                continue;
            }
            let mut a = alloc::vec![u.id as i32, 1, SPY_FUSE, -1, 0, 9];
            for c in block {
                a.extend([c as i32, mask]);
            }
            self.out.push(cmd(op::CHARGE, a));
        }
    }

    /// Builds a time tower on the ruins of an enemy's time tower (§5.8).
    fn claim_ruins(&mut self) {
        let (w, p) = (self.w, self.p);
        for r in w.ruins.values() {
            let foe = r.time_tower.is_some_and(|q| q != p);
            let c = r.cells[0];
            let seen = w.players[p as usize].vis[c as usize] != 0;
            if !foe || !seen {
                continue;
            }
            if w.check_place(p, BK::TimeTower, c, 0, None).is_ok() && self.afford(&BK::TimeTower.data().0, 0) {
                self.out.push(cmd(op::PLACE, alloc::vec![BK::TimeTower as i32, c as i32, 0, -1, 1]));
                return;
            }
        }
    }
}
