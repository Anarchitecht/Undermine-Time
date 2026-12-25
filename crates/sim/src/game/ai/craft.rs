//! What a computer player builds and does beside the plain economy and army: spies with charges,
//! rings of walls, tunnels under them, raids by glider, and scouts.

use super::*;
use alloc::collections::BTreeMap;

/// Workers that dig a tunnel, and seconds after which an unfinished tunnel is given up.
const DIGGERS: usize = 6;
const DIG_LIMIT: i32 = 420;
/// What one cell that takes no wall costs in the search for a ring.
const BREAK: i32 = 10_000;

impl Mind<'_> {
    /// Trains spies and lets each one blow up what stands in the way (§12.4). A spy without
    /// explosive looks for enemy spies at home (§12.2).
    pub(super) fn spies(&mut self, at: u32) {
        let (w, p) = (self.w, self.p);
        let me = &w.players[p as usize];
        let mine: Vec<&Unit> = w.units.values().filter(|u| u.owner == p && u.kind == UK::Spy).collect();
        let armed = mine.iter().filter(|u| u.boom >= SPY_BLOCK).count();
        if armed + 1 < me.ai as usize
            && mine.len() < me.ai as usize + 1
            && me.pop < me.cap
            && let Some(b) = w.blds.values().find(|b| b.owner == p && b.uni && b.works() && b.up == 0)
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

    /// A ring of walls around the city: six sides with a tower at each corner and a gate in the
    /// middle of each side (§5.2 to §5.5, §5.8). One side is laid at a time.
    pub(super) fn walls(&mut self, at: u32) {
        let (w, p) = (self.w, self.p);
        let me = &w.players[p as usize];
        let shape = self.kept(mind::RING);
        if self.done(BK::Center).is_none() || !(w.tick / 20).is_multiple_of(5) {
            return;
        }
        if shape == 0 {
            // The place of the walls is chosen early, so that no building stands in their way.
            if self.minute >= 3 && self.since(mind::LOOK, 60) {
                let s = self.shape(at);
                self.keep(mind::RING, s);
                self.keep(mind::LOOK, w.tick as i32);
            }
            return;
        }
        let people = w.units.values().filter(|u| u.owner == p && u.kind == UK::Worker).count();
        let armed = [BK::MeleeB, BK::MagicB, BK::RangedB].iter().all(|k| self.count(*k) > 0);
        if self.minute < self.plan.walls
            || people < 20
            || !armed
            || !(self.has(Tech::Wall) && self.has(Tech::Gate))
            || self.kept(mind::SAFE) + 20 * TPS < w.tick as i32
            || w.blds.values().any(|b| b.owner == p && b.pending() && matches!(b.kind, BK::Wall | BK::Gate))
        {
            return;
        }
        // Low walls close the ring early: a unit without a brute or a ladder passes none of them.
        let h = AI_WALL_H + i32::from(self.minute >= 25);
        let th = AI_CORNER_H;
        let Some(mut sides) = self.ring(at, shape) else { return };
        let seen = |c: u32| me.mem.get(c).known >> 15 & 1 == 1;
        if sides.iter().flatten().any(|c| !seen(*c)) {
            // A worker walks around the ring once, so that every cell is seen.
            let one = w.units.values().find(|u| {
                u.owner == p && u.kind == UK::Worker && matches!(u.order, Order::Work(Work::Gather { .. }))
            });
            if self.since(mind::LOOK, 90)
                && let Some(u) = one
            {
                for (i, s) in sides.iter().enumerate() {
                    let c = w.surface(s[0]) as i32;
                    self.say(op::ORDER, alloc::vec![order::MOVE, i32::from(i > 0), c, 0, u.id as i32]);
                }
                self.keep(mind::LOOK, w.tick as i32);
            }
            return;
        }
        // The side toward the middle of the map comes first.
        let mid = w.grid.at(w.grid.w / 2, w.grid.h / 2).unwrap_or(at);
        sides.sort_by_key(|s| w.grid.dist(s[s.len() / 2], mid));
        // Half a side at a time: from a corner to the gate in the middle.
        for s in sides {
            let mid = s.len() / 2;
            for part in [&s[..=mid], &s[mid..]] {
                let gap = part
                    .iter()
                    .filter(|c| w.map.get(**c).bld == 0 && w.check_place(p, BK::Wall, **c, 0, None).is_ok())
                    .count() as i32;
                if gap == 0 {
                    continue;
                }
                let one = wall_cost(h, 0);
                let mut cost: Cost = core::array::from_fn(|i| one[i] * gap);
                let mut v = alloc::vec![h, 0, th, 0, part.len() as i32];
                // Every cell is a point: a line between the ends alone can take other cells.
                for &c in part {
                    let kind = if c == s[mid] { 2 } else { i32::from(c == part[0] || c == part[part.len() - 1]) };
                    if kind > 0 && w.map.get(c).bld == 0 {
                        let x = tower_cost(if kind == 2 { h } else { th });
                        (0..4).for_each(|i| cost[i] += x[i]);
                    }
                    v.extend([c as i32, kind]);
                }
                if !self.afford(&cost, AI_WALL_SPARE) {
                    return;
                }
                v.extend(self.hands(part[part.len() / 2], 6));
                self.say(op::WALL, v);
                return;
            }
        }
    }

    /// The corner of the ring in a direction, or nothing near the map edge.
    fn corner(&self, at: u32, d: usize, r: i32) -> Option<u32> {
        let g = self.w.grid;
        let c = (0..r).try_fold(at, |c, _| g.nb(c, d))?;
        g.nbs(c).all(|q| !g.is_edge(q)).then_some(c)
    }

    /// The cells of the six sides of a ring whose corners lie at the six distances that `shape`
    /// packs in 5 bits each.
    pub(super) fn ring(&self, at: u32, shape: i32) -> Option<Vec<Vec<u32>>> {
        let corner = |d: usize| self.corner(at, d % 6, shape >> (5 * (d % 6)) & 31);
        (0..6).map(|d| Some(self.w.grid.line(corner(d)?, corner(d + 1)?))).collect()
    }

    /// The ring with the least in its way: one distance for each of the six directions. Gives 0
    /// if every ring is broken by ground or buildings that take no wall.
    fn shape(&self, at: u32) -> i32 {
        const K: usize = (RING_MAX - RING_MIN + 1) as usize;
        const FAR: i32 = 1_000_000;
        let g = self.w.grid;
        let mut known: BTreeMap<u32, i32> = BTreeMap::new();
        let kept = self.w.reserved(self.p);
        let mut side = alloc::vec![[[FAR; K]; K]; 6];
        for (d, s) in side.iter_mut().enumerate() {
            for (a, row) in s.iter_mut().enumerate() {
                for (b, x) in row.iter_mut().enumerate() {
                    let (ra, rb) = (RING_MIN + a as i32, RING_MIN + b as i32);
                    let (Some(p), Some(q)) = (self.corner(at, d, ra), self.corner(at, (d + 1) % 6, rb)) else {
                        continue;
                    };
                    let line = g.line(p, q);
                    let n = line.len();
                    *x = (ra - RING_BEST).abs();
                    for (i, c) in line.into_iter().enumerate() {
                        let o = *known.entry(c).or_insert_with(|| self.obstacle(c) + if kept.contains(&c) { BREAK } else { 0 });
                        // A tower stands at the corner and a gate in the middle.
                        *x += if i == 0 || i == n / 2 { 3 * o } else { o };
                    }
                }
            }
        }
        let mut best = (FAR, 0);
        for first in 0..K {
            let mut sum: [(i32, i32); K] =
                core::array::from_fn(|b| (side[0][first][b], first as i32 + RING_MIN | (b as i32 + RING_MIN) << 5));
            for (d, s) in side.iter().enumerate().skip(1) {
                sum = core::array::from_fn(|b| {
                    (0..K)
                        .map(|a| {
                            let bits = if d < 5 { (b as i32 + RING_MIN) << (5 * (d + 1)) } else { 0 };
                            (sum[a].0 + s[a][b], sum[a].1 | bits)
                        })
                        .min()
                        .unwrap_or((FAR, 0))
                });
            }
            best = best.min(sum[first]);
        }
        if best.0 < BREAK { best.1 } else { 0 }
    }

    /// How much stands against a wall on a cell: ground that takes none, or a source beside it.
    fn obstacle(&self, c: u32) -> i32 {
        let (w, p) = (self.w, self.p);
        let me = &w.players[p as usize];
        if me.mem.get(c).known >> 15 & 1 == 0 {
            return 1;
        }
        let x = w.map.get(c);
        let lode = w.lodes.iter().any(|l| w.grid.dist(l.0, c) <= 3 && me.mem.get(l.0).known >> 15 & 1 == 1);
        let own = x.bld != 0 && w.blds.get(&x.bld).is_some_and(|b| b.owner == p && b.kind.is_fort());
        // The ground takes a tower: no water, and no step of more than 2 levels.
        let t = x.top();
        let ground = !x.wet(t) && w.grid.nbs(c).all(|q| (w.map.get(q).top() - t).abs() <= 2);
        let z = w.zone[c as usize];
        let shut = !own && (x.bld != 0 || !ground || z != NOBODY && z != p);
        let shut = if shut { BREAK } else { 0 };
        shut + 3 * i32::from(lode) + i32::from(x.farm != 0)
    }

    /// Digs under the walls of an enemy and sends a group through (§5.3, §17.3). The tunnel is
    /// 3 levels high, so that a unit of 6 walks through it, under 2 levels of ground.
    pub(super) fn tunnel(&mut self, at: u32) {
        let (w, p) = (self.w, self.p);
        let now = w.tick as i32;
        let start = self.kept(mind::TUNNEL);
        if start < 0 || self.minute < self.plan.tunnel {
            return;
        }
        if start > 0 {
            let job = w.jobs.values().any(|j| j.owner == p && j.prisms.len() >= 2);
            let late = now - self.kept(mind::DUG) > DIG_LIMIT * TPS;
            if job && !late {
                return;
            }
            let (entry, exit) = (start as u32 - 1, self.kept(mind::EXIT));
            if !late && now - self.kept(mind::DUG) > 10 * TPS {
                // The group walks through, then attacks what stands around the exit.
                let mut k = 0;
                let party: Vec<i32> = w
                    .units
                    .values()
                    .filter(|u| u.owner == p && u.kind == UK::Soldier && u.inside == 0 && u.order == Order::None)
                    .filter(|u| u.soldiers() <= 6 && w.grid.dist(u.cell, at) <= 26)
                    .take_while(|u| {
                        k += u.soldiers();
                        k <= AI_PARTY * 2
                    })
                    .map(|u| u.id as i32)
                    .collect();
                if party.is_empty() {
                    return;
                }
                for (kind, node, flag) in
                    [(order::MOVE, entry as i32, 0), (order::MOVE, exit, 1), (order::SWEEP, exit, 1)]
                {
                    let mut a = alloc::vec![kind, flag, node, 0];
                    a.extend(&party);
                    self.say(op::ORDER, a);
                }
            }
            for j in w.jobs.values().filter(|j| j.owner == p && j.prisms.len() >= 2) {
                self.say(op::UNJOB, alloc::vec![j.id as i32]);
            }
            // The next tunnel comes some minutes later.
            self.keep(mind::TUNNEL, 0);
            self.keep(mind::DUG, now);
            return;
        }
        if !self.since(mind::DUG, 420) || !(w.tick / 20).is_multiple_of(7) {
            return;
        }
        let group = w
            .units
            .values()
            .filter(|u| u.owner == p && u.kind == UK::Soldier && u.inside == 0 && u.order == Order::None)
            .map(|u| u.soldiers())
            .filter(|n| *n <= 6)
            .sum::<i32>();
        let me = &w.players[p as usize];
        if group < 6 || self.stock[TIMBER] < 100 {
            return;
        }
        let walls: Vec<u32> = me
            .seen
            .values()
            .filter(|b| b.done && w.enemies(p, b.owner) && matches!(b.kind, BK::Wall | BK::Gate))
            .map(|b| b.cell)
            .collect();
        if walls.len() < 12 {
            return;
        }
        let mut goals: Vec<(i32, u32)> = me
            .seen
            .values()
            .filter(|b| w.enemies(p, b.owner) && !b.kind.is_fort())
            .map(|b| (w.grid.dist(b.cell, at), b.cell))
            .collect();
        goals.sort_unstable();
        let known = |c: u32| me.mem.get(c).known >> 15 & 1 == 1;
        let way = goals.iter().take(16).find_map(|g| {
            let line = w.grid.line(g.1, at);
            let i = line.iter().position(|c| walls.contains(c))?;
            // From 5 cells inside the wall to 7 cells outside, with a slope of 5 cells at each end.
            if i < 7 || line.len() < i + 9 {
                return None;
            }
            let way: Vec<u32> = line[i - 5..=i + 7].iter().rev().copied().collect();
            let top = w.map.get(way[0]).top();
            let fits = top >= 6
                && way.iter().enumerate().all(|(k, c)| {
                    let x = w.map.get(*c);
                    let slope = k < 5 || k + 5 >= way.len();
                    known(*c) && x.top() == top && !x.wet(top) && (!slope || x.bld == 0)
                });
            fits.then_some(way)
        });
        let Some(way) = way else { return };
        let n = way.len();
        let top = w.map.get(way[0]).top();
        let mut a = alloc::vec![0, 1, -1, 0];
        for (k, c) in way.iter().enumerate() {
            // An open ramp of 3 steps, then the tunnel one level lower at each of 2 more cells.
            let d = k.min(n - 1 - k) as i32;
            let mask = match d {
                0 => continue,
                1..=3 => ((1 << d) - 1) << (top - d),
                _ => 7 << (top - d.min(5)),
            };
            a.extend([*c as i32, mask]);
            a[3] += 1;
        }
        a.extend(self.hands(way[0], DIGGERS));
        self.say(op::JOB, a);
        self.keep(mind::TUNNEL, w.surface(way[0]) as i32 + 1);
        self.keep(mind::EXIT, w.surface(way[n - 1]) as i32);
        self.keep(mind::DUG, now);
    }

    /// Raids by glider (§13): a launchpad on a tower, gliders for units of 3, and a landing
    /// beside a farm or a workshop of the enemy.
    pub(super) fn air(&mut self, at: u32) {
        let (w, p) = (self.w, self.p);
        let me = &w.players[p as usize];
        for u in w.units.values().filter(|u| u.owner == p && u.fly.is_some()) {
            self.glide(u);
        }
        if self.minute < self.plan.air || !self.has(Tech::Launchpad) {
            return;
        }
        let Some(b) = w.blds.values().find(|b| b.owner == p && b.pad && b.works()) else {
            let up = w.blds.values().any(|b| b.owner == p && b.kind == BK::Tower && b.up != 0);
            let tall = w
                .blds
                .values()
                .filter(|b| b.owner == p && b.kind == BK::Tower && b.works() && !b.pending())
                .max_by_key(|b| (b.h, -w.grid.dist(b.cell, at), b.id));
            if let Some(b) = tall
                && !up
                && self.afford(&BK::Launchpad.data().0, 60)
            {
                self.say(op::UPGRADE, alloc::vec![b.id as i32]);
            }
            return;
        };
        if self.air_goal(b.cell).is_none() {
            return;
        }
        let k = 3;
        let want = if self.ai >= 3 { 3 } else { 2 };
        if b.glider == 0 && b.gliders.len() < want && self.afford(&[GLIDER_COST * k, GLIDER_COST * k, 0, GLIDER_COST * k], 80)
        {
            self.say(op::GLIDER, alloc::vec![b.id as i32, k]);
        }
        // The group starts when every glider is ready.
        let flying = w.units.values().any(|u| u.owner == p && u.fly.is_some());
        if let Some(u) = w.units.get(&b.garrison) {
            if u.soldiers() <= k && (b.gliders.len() >= want || flying) && b.glider == 0 {
                let head = self.heading(u.cell, self.air_goal(u.cell).unwrap_or(at), 9);
                self.say(op::LAUNCH, alloc::vec![u.id as i32, head]);
            }
        } else if (b.gliders.len() >= want || flying)
            && !b.gliders.is_empty()
            && !w.units.values().any(|u| matches!(u.order, Order::Enter(x, _) if x == b.id))
        {
            let next = w
                .units
                .values()
                .filter(|u| u.owner == p && u.kind == UK::Soldier && u.inside == 0 && u.order == Order::None)
                .filter(|u| u.fly.is_none() && u.soldiers() <= k && w.grid.dist(u.cell, b.cell) <= 30)
                .max_by_key(|u| (u.soldiers(), u.id));
            if let Some(u) = next {
                self.order(order::ENTER, b.id as i32, 1, &[u]);
            }
        }
        let _ = me;
    }

    /// Where a glider lands: a building of the enemy's economy with few manned towers near it.
    fn air_goal(&self, from: u32) -> Option<u32> {
        let (w, p) = (self.w, self.p);
        let me = &w.players[p as usize];
        let hot = |c: u32| {
            me.seen
                .values()
                .filter(|b| b.kind == BK::Tower && b.garrison != [0; 3] && w.enemies(p, b.owner))
                .filter(|b| w.grid.dist(b.cell, c) <= b.h + 6)
                .count() as i32
        };
        me.seen
            .values()
            .filter(|b| w.enemies(p, b.owner) && b.done && !b.kind.is_fort())
            .min_by_key(|b| {
                let soft = !matches!(b.kind, BK::Granary | BK::Mill | BK::Mine | BK::Quarry | BK::Market);
                (hot(b.cell) * 20 + i32::from(soft) * 15 + w.grid.dist(b.cell, from) / 4, b.cell)
            })
            .map(|b| b.cell)
    }

    /// The direction in which a glider comes nearer to a cell; it keeps `now` while that helps.
    fn heading(&self, from: u32, to: u32, now: i32) -> i32 {
        let ((x, y), (tx, ty)) = (self.w.grid.xy(from), self.w.grid.xy(to));
        let (dx, dy) = (tx - x, ty - y);
        let along = |h: i32| [dx, dy, -dx, -dy][h as usize & 3];
        if (0..4).contains(&now) && along(now) > 1 {
            return now;
        }
        (0..4).max_by_key(|h| (along(*h), -h)).unwrap_or(0)
    }

    /// Steers a glider to its goal and lands it there, or before it flies too low.
    fn glide(&mut self, u: &Unit) {
        let w = self.w;
        let Some(f) = u.fly else { return };
        let Some(goal) = self.air_goal(u.cell) else {
            self.say(op::LAND, alloc::vec![u.id as i32]);
            return;
        };
        let free = w.map.get(u.cell).bld == 0;
        if w.grid.dist(u.cell, goal) <= 5 && free {
            self.say(op::LAND, alloc::vec![u.id as i32]);
            return;
        }
        let head = self.heading(u.cell, goal, i32::from(f.heading));
        if head != i32::from(f.heading) {
            self.say(op::STEER, alloc::vec![u.id as i32, head]);
        }
    }

    /// Sends one unit around the map to look for enemies, and again every few minutes.
    pub(super) fn scout(&mut self, at: u32) {
        let (w, p) = (self.w, self.p);
        let first = if self.ai >= 3 { 4 } else { 6 };
        let again = if self.ai >= 3 { 240 } else { 420 };
        if self.minute < first || !self.since(mind::SCOUT, again) {
            return;
        }
        // A single soldier goes, or in the first minutes a worker.
        let one = w.units.values().find(|u| {
            u.owner == p && u.kind == UK::Soldier && u.soldiers() == 1 && u.inside == 0 && u.order == Order::None
        });
        let hands = w.units.values().filter(|u| u.owner == p && u.kind == UK::Worker).count();
        let one = one.or_else(|| {
            w.units.values().find(|u| {
                u.owner == p
                    && u.kind == UK::Worker
                    && u.carry.is_none()
                    && hands >= 12
                    && self.kept(mind::SCOUT) == 0
                    && matches!(u.order, Order::Work(Work::Gather { .. }))
            })
        });
        let Some(u) = one else { return };
        // Known enemy cities, or the places that mirror the own city.
        let g = w.grid;
        let (x, y) = g.xy(at);
        let me = &w.players[p as usize];
        let mut way: Vec<u32> = me
            .seen
            .values()
            .filter(|b| w.enemies(p, b.owner) && b.kind == BK::Center)
            .map(|b| b.cell)
            .take(4)
            .collect();
        if way.is_empty() {
            way = [(g.w - 1 - x, g.h - 1 - y), (g.w - 1 - x, y), (x, g.h - 1 - y), (g.w / 2, g.h / 2)]
                .into_iter()
                .filter_map(|(x, y)| g.at(x, y))
                .collect();
        }
        way.sort_by_key(|c| (g.dist(*c, at), *c));
        // It stays out of the range of towers.
        let near = if way.len() > 1 { 0 } else { 9 };
        for (i, c) in way.into_iter().enumerate() {
            let line = g.line(c, at);
            let c = line[near.min(line.len() - 1)];
            self.say(op::ORDER, alloc::vec![order::MOVE, i32::from(i > 0), w.surface(c) as i32, 0, u.id as i32]);
        }
        self.say(op::ORDER, alloc::vec![order::MOVE, 1, w.surface(at) as i32, 0, u.id as i32]);
        self.keep(mind::SCOUT, w.tick as i32);
    }
}
