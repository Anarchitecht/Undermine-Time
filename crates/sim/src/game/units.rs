//! Orders of units, combat, ladders, towers from inside, and mutants (§5.6, §5.7, §10).

use super::path::{Go, Goal, Scratch};
use super::tune::*;
use super::world::*;
use alloc::collections::BTreeMap;
use alloc::vec::Vec;

/// Damage of one hit of a unit of soldiers `n` on soldiers `d`, by types (§10.2).
pub fn hit_on(n: [u8; 3], d: [u8; 3]) -> i32 {
    (0..3)
        .map(|t| i32::from(n[t]) * HIT / 100 * RESIST[(d[(t + 2) % 3] as usize).min(12)] / 100)
        .sum()
}

impl World {
    pub fn new_unit(&mut self, owner: u8, kind: UK, n: [u8; 3], cell: u32, f: u8) -> u32 {
        let id = self.id();
        let hp = match kind {
            UK::Worker | UK::Spy => SOLDIER_HP,
            UK::Carrier => CARRIER_HP,
            _ => SOLDIER_HP * n.iter().map(|x| i32::from(*x)).sum::<i32>(),
        };
        let u = Unit {
            id,
            owner,
            kind,
            n,
            hp,
            max: hp,
            cell,
            f,
            next: None,
            prog: 0,
            need: 0,
            path: Vec::new(),
            path_to: 0,
            part: false,
            wait: 0,
            inside: 0,
            fly: None,
            order: Order::None,
            queue: Vec::new(),
            assigned: false,
            carry: None,
            t: 0,
            free_since: self.tick.saturating_sub(IDLE_T),
            delivered: 0,
            target: None,
            strike: 0,
            ready: 0,
            doomed: 0,
            home: node(cell, f),
            hit_at: 0,
            last_hit: NOBODY,
            drown: 0,
            mode: 0,
            ladder: 0,
            climb: 0,
            climb_t: 0,
            level: 0,
            spies: u8::from(kind == UK::Spy),
            cloak: false,
            phase_t: 0,
            enemy_control: false,
            detect: false,
            sabotage: false,
            boom: if kind == UK::Spy { EXPLOSIVE } else { 0 },
            seen_until: 0,
            known: 0,
            made: self.tick,
            eaten: 0,
            parts: Vec::new(),
            goods: [0; 5],
            deal: 0,
            swapped: false,
            stasis: 0,
            portal: 0,
            asked: Vec::new(),
        };
        self.units.insert(id, u);
        id
    }

    pub fn hostile(&self, a: &Unit, b: &Unit) -> bool {
        a.id != b.id
            && (a.kind == UK::Mutant || b.kind == UK::Mutant || self.enemies(a.owner, b.owner))
    }

    /// The bit of a cell's sight that shows the unit: 15 for the surface, or the level of a unit
    /// under ground.
    pub fn sight_bit(&self, u: &Unit) -> u8 {
        let top = u.f == ROOF || u.fly.is_some() || u.inside != 0 || self.map.get(u.cell).sky(i32::from(u.f));
        if top { 15 } else { u.f }
    }

    /// True if player `p` sees the unit now, as what it is.
    pub fn sees(&self, p: u8, u: &Unit) -> bool {
        if p == NOBODY || self.friends(p, u.owner) {
            return true;
        }
        let Some(pl) = self.players.get(p as usize) else { return true };
        if u.kind == UK::Spy && u.cloak {
            return false;
        }
        if u.inside != 0 && self.blds.get(&u.inside).is_none_or(|b| b.garrison != u.id) {
            return self.looks_into(p, u.inside);
        }
        pl.vis[u.cell as usize] >> self.sight_bit(u) & 1 == 1
    }

    /// True if the player sees the units inside a structure: its owner, and a player with a spy in
    /// it (§12.2).
    pub fn looks_into(&self, p: u8, b: u32) -> bool {
        self.blds.get(&b).is_some_and(|b| {
            self.friends(p, b.owner)
                || b.inside.iter().filter_map(|i| self.units.get(i)).any(|v| {
                    v.kind == UK::Spy && self.friends(p, v.owner)
                })
        })
    }

    /// True if player `p` takes the spy for a worker of its own.
    pub fn fooled(&self, p: u8, u: &Unit) -> bool {
        u.kind == UK::Spy
            && !self.friends(p, u.owner)
            && u.seen_until <= self.tick
            && u.known >> p.min(7) & 1 == 0
    }

    /// Units within `r` cells of a cell.
    pub fn around(&self, s: &Scratch, c: u32, r: i32) -> Vec<u32> {
        let (x, y) = self.grid.xy(c);
        let k = s.near_w;
        let mut out = Vec::new();
        for by in (y - r).max(0) / 8..=(y + r).min(self.grid.h - 1) / 8 {
            for bx in (x - r).max(0) / 8..=(x + r).min(self.grid.w - 1) / 8 {
                for &u in &s.near[(by * k + bx) as usize] {
                    if self.units.get(&u).is_some_and(|u| self.grid.dist(u.cell, c) <= r) {
                        out.push(u);
                    }
                }
            }
        }
        out.sort_unstable();
        out
    }

    /// Fills the lists by which units find each other.
    pub fn index_units(&self, s: &mut Scratch) {
        s.near_w = self.grid.w / 8 + 1;
        let n = (s.near_w * (self.grid.h / 8 + 1)) as usize;
        s.near.resize(n, Vec::new());
        s.near.iter_mut().for_each(Vec::clear);
        s.stand.clear();
        for u in self.units.values() {
            let (x, y) = self.grid.xy(u.cell);
            s.near[(y / 8 * s.near_w + x / 8) as usize].push(u.id);
            if u.inside == 0 && u.fly.is_none() && u.next.is_none() && u.climb == 0 {
                s.stand.push((u.node(), if u.kind == UK::Mutant { NOBODY } else { u.owner }, u.id));
            }
        }
        s.stand.sort_unstable();
    }

    pub fn fight_range(&self, u: &Unit, at: u32) -> i32 {
        match self.blds.get(&u.inside) {
            Some(b) if b.garrison == u.id && b.kind == BK::Tower => {
                6 + (b.top() - self.map.get(at).top()).max(0)
            }
            _ => u.range(),
        }
    }

    /// The enemy unit whose death saves the unit the most damage (§10.11, card Q-GEN-083).
    pub fn pick(&self, s: &Scratch, u: &Unit) -> Option<u32> {
        self.pick_from(s, u, false)
    }

    /// The same choice, with `armed` only among soldiers and mutants.
    fn pick_from(&self, s: &Scratch, u: &Unit, armed: bool) -> Option<u32> {
        let tower = u.inside != 0;
        let reach = if tower { self.blds.get(&u.inside).map_or(0, |b| 6 + b.h + 7) } else { u.range() };
        let high = u.f == ROOF || tower;
        let mut best: Option<(i64, i32, u32)> = None;
        for id in self.around(s, u.cell, reach) {
            let v = &self.units[&id];
            if !self.hostile(u, v) || v.doomed >= v.hp || v.hp <= 0 || v.kind == UK::Carrier {
                continue;
            }
            if armed && !matches!(v.kind, UK::Soldier | UK::Mutant) {
                continue;
            }
            let d = self.grid.dist(u.cell, v.cell);
            if d > self.fight_range(u, v.cell) || !self.sees(u.owner, v) || self.fooled(u.owner, v) {
                continue;
            }
            if v.inside != 0 && !high {
                continue;
            }
            if let Some(f) = v.fly {
                let top = self.blds.get(&u.inside).map_or(-99, Building::top);
                if !tower || f.alt > top {
                    continue;
                }
            }
            let mine = self.damage(u, v, tower).max(1);
            let its = self.damage(v, u, false).max(1);
            let score = i64::from(its) * i64::from(mine) * 1000 / i64::from(v.hp.max(1));
            if best.is_none_or(|(b, k, _)| (score, -d) > (b, -k)) {
                best = Some((score, d, id));
            }
        }
        best.map(|x| x.2)
    }

    /// Damage of one hit of `a` on `b`, after every rule of protection.
    pub fn damage(&self, a: &Unit, b: &Unit, tower: bool) -> i32 {
        let mut d = match a.kind {
            UK::Worker => WORKER_HIT,
            UK::Spy => HIT * i32::from(a.spies.max(1)),
            _ => hit_on(a.n, b.n),
        };
        if b.kind == UK::Spy && a.kind != UK::Spy {
            d /= 2;
        }
        if a.kind == UK::Spy && b.kind == UK::Spy {
            let z = self.zone[a.cell as usize];
            if z == a.owner {
                d *= 2;
            } else if z == b.owner {
                d /= 2;
            }
        }
        if b.is_brute() && tower {
            d = d * BRUTE_TOWER_PCT / 100;
        }
        if b.kind == UK::Mutant {
            d = d * MUTANT_PCT / 100;
        }
        d
    }

    /// Damage of one hit of `a` on a structure (§5.7).
    pub fn siege(&self, a: &Unit, b: &Building) -> i32 {
        match a.kind {
            UK::Mutant => b.max / 3 + 1,
            UK::Worker => WORKER_HIT * ORDINARY_STRUCT_PCT / 100,
            _ => {
                let full = 3 * a.sets();
                full * HIT + (a.soldiers() - full) * HIT * ORDINARY_STRUCT_PCT / 100
            }
        }
    }

    /// Strikes at a target in range. Gives false if the target is out of reach or gone.
    pub fn strike(&mut self, id: u32, t: Target) -> bool {
        let u = &self.units[&id];
        let now = self.tick;
        let tower = u.inside != 0;
        let to = match t {
            Target::Unit(v) => match self.units.get(&v) {
                Some(v) if v.hp > 0 && self.sees(u.owner, v) => {
                    if self.grid.dist(u.cell, v.cell) > self.fight_range(u, v.cell) {
                        None
                    } else {
                        Some(v.cell)
                    }
                }
                _ => None,
            },
            Target::Building(b, _) => self.blds.get(&b).and_then(|b| {
                let z = self.level_of(u.node());
                b.cells
                    .iter()
                    .copied()
                    .find(|c| self.grid.dist(*c, u.cell) <= 1)
                    .filter(|_| z >= b.base - b.depth.max(2) && z <= b.top() + 1 && !tower)
            }),
        };
        if u.strike != 0 {
            // A strike under way ends, whatever the target does.
            if u.target != Some(t) {
                self.units.get_mut(&id).unwrap().strike = 0;
            } else if now >= u.strike + STRIKE_T as u32 {
                let cell = to.unwrap_or(u.cell);
                self.launch(id, t, cell);
                return true;
            } else {
                return true;
            }
        }
        let Some(cell) = to else { return false };
        let u = self.units.get_mut(&id).unwrap();
        if now >= u.ready {
            let mut start = now;
            if u.target != Some(t) && u.kind == UK::Soldier {
                // The larger unit strikes first (card HX31-RANGE).
                let mine = u.soldiers();
                if let Target::Unit(v) = t
                    && let Some(v) = self.units.get(&v)
                    && v.kind == UK::Soldier
                {
                    start += ((v.soldiers() - mine).max(0) * HEAD_START) as u32;
                }
            }
            let u = self.units.get_mut(&id).unwrap();
            u.target = Some(t);
            u.strike = start;
            u.ready = start + if u.kind == UK::Mutant { MUTANT_HIT_T } else { HIT_T } as u32;
            if let Target::Unit(v) = t {
                let d = self.damage(&self.units[&id], &self.units[&v], tower);
                self.units.get_mut(&v).unwrap().doomed += d;
            }
        }
        let _ = cell;
        true
    }

    fn launch(&mut self, id: u32, t: Target, cell: u32) {
        let u = &self.units[&id];
        let tower = u.inside != 0;
        let d = self.grid.dist(u.cell, cell).max(0);
        let ticks = (d * TPS / HIT_SPEED).max(1);
        let (plain, doomed) = match t {
            Target::Unit(v) => match self.units.get(&v) {
                Some(v) => {
                    let d = self.damage(u, v, tower);
                    (d, d)
                }
                None => (0, 0),
            },
            Target::Building(b, _) => (self.blds.get(&b).map_or(0, |b| self.siege(u, b)), 0),
        };
        let kind = if u.kind == UK::Soldier {
            (0..3).max_by_key(|i| (u.n[*i], 2 - i)).unwrap_or(0) as u8
        } else {
            3
        };
        let shot = Shot {
            at: self.tick + ticks as u32,
            from: id,
            owner: u.owner,
            target: t,
            n: u.n,
            plain,
            tower,
            spy: u.kind == UK::Spy,
            origin: u.cell,
            doomed,
        };
        let to = match t {
            Target::Unit(v) => v,
            Target::Building(..) => 0,
        };
        let there = match t {
            Target::Unit(v) => self.units.get(&v).map_or(15, |v| self.sight_bit(v)),
            Target::Building(..) => 15,
        };
        let at = (self.sight_bit(u), there);
        let ev = Event::Shot { from: id, to, origin: u.cell, cell, kind, ticks: ticks as u8, at };
        self.event(ev);
        self.shots.push(shot);
        self.units.get_mut(&id).unwrap().strike = 0;
    }

    /// Hits that reach their targets in this tick.
    pub fn land_shots(&mut self) {
        let now = self.tick;
        let due: Vec<Shot> = {
            let (a, b) = core::mem::take(&mut self.shots).into_iter().partition(|s| s.at <= now);
            self.shots = b;
            a
        };
        for s in due {
            match s.target {
                Target::Unit(v) => {
                    let Some(u) = self.units.get_mut(&v) else { continue };
                    u.doomed = (u.doomed - s.doomed).max(0);
                    if u.fly.is_some() {
                        self.deflect(v, s.origin, s.n.iter().map(|x| i32::from(*x)).sum());
                        continue;
                    }
                    u.hp -= s.plain;
                    u.hit_at = now;
                    u.last_hit = s.owner;
                    let (o, c) = (u.owner, u.cell);
                    // A unit without a target answers the attack.
                    if u.kind == UK::Soldier && u.target.is_none() && o == NOBODY {
                        u.target = Some(Target::Unit(s.from));
                    }
                    self.alarm(o, c);
                }
                Target::Building(b, c) => {
                    let brute = s.n[0].min(s.n[1]).min(s.n[2]) > 0;
                    let size = s.n.iter().sum::<u8>();
                    let Some(b) = self.blds.get_mut(&b) else { continue };
                    b.hp -= s.plain;
                    b.last_hit = s.owner;
                    if brute || size > 6 {
                        b.breach = b.breach.max(size);
                    } else if s.n != [0; 3] {
                        b.crowd = b.crowd.max(size);
                    }
                    let hole = if b.breach > 0 { b.breach } else { b.crowd };
                    let at = b.cell;
                    let (id, o, dead, wall) = (b.id, b.owner, b.hp <= 0, b.kind == BK::Wall);
                    let seen = !wall
                        || o != NOBODY && self.players[o as usize].vis[c as usize] >> 15 & 1 == 1;
                    if seen {
                        self.alarm(o, c);
                    }
                    if dead {
                        if wall && seen && o != NOBODY {
                            self.note(o, "The enemy has made a breach in your wall.");
                        }
                        self.destroy(id);
                        if let Some(g) = self.gaps.get_mut(&at) {
                            g.size = hole;
                        }
                    }
                }
            }
        }
    }

    /// Puts a player into the under-attack state (§5.5, §18.8).
    pub fn alarm(&mut self, p: u8, c: u32) {
        if let Some(x) = self.players.get_mut(p as usize) {
            if x.under_attack == 0 || self.tick > x.under_attack + UNDER_ATTACK_T {
                self.events.push(Event::Alarm(p, c));
            }
            x.alarm_at = c;
            x.under_attack = self.tick;
        }
    }

    pub fn is_attacked(&self, p: u8) -> bool {
        self.players.get(p as usize).is_some_and(|x| {
            x.under_attack > 0 && self.tick <= x.under_attack + UNDER_ATTACK_T
        })
    }

    /// Ends the present order and starts the next one of the queue.
    pub fn finish(&mut self, id: u32) {
        let now = self.tick;
        let u = self.units.get_mut(&id).unwrap();
        u.order = if u.queue.is_empty() { Order::None } else { u.queue.remove(0) };
        u.assigned = matches!(u.order, Order::Work(_));
        u.target = None;
        u.strike = 0;
        u.t = 0;
        u.path.clear();
        u.home = u.next.map_or(u.node(), |(c, f)| node(c, f));
        u.free_since = now;
        u.path_to = 0;
        u.part = false;
    }

    /// Counts the damage on its way to each unit from the strikes and shots that exist now
    /// (`Q-GEN-083`). A strike that ends early, because its unit died or got another order, no
    /// longer counts, so its victim can be attacked again.
    fn count_doomed(&mut self) {
        let mut sum: BTreeMap<u32, i32> = BTreeMap::new();
        for s in &self.shots {
            if let Target::Unit(v) = s.target {
                *sum.entry(v).or_insert(0) += s.doomed;
            }
        }
        for u in self.units.values().filter(|u| u.strike != 0 && u.hp > 0) {
            if let Some(Target::Unit(v)) = u.target
                && let Some(v) = self.units.get(&v)
            {
                *sum.entry(v.id).or_insert(0) += self.damage(u, v, u.inside != 0);
            }
        }
        for u in self.units.values_mut() {
            u.doomed = sum.get(&u.id).copied().unwrap_or(0);
        }
    }

    /// One tick of every unit.
    pub fn units_tick(&mut self, s: &mut Scratch) {
        self.count_doomed();
        let ids: Vec<u32> = self.units.keys().copied().collect();
        // The first unit changes with every tick, so that no player is served first always.
        let k = if ids.is_empty() { 0 } else { self.tick as usize * 7 % ids.len() };
        for id in ids[k..].iter().chain(&ids[..k]).copied() {
            let Some(u) = self.units.get(&id) else { continue };
            if u.hp <= 0 || u.stasis > self.tick {
                continue;
            }
            if u.fly.is_some() {
                self.fly(id);
                continue;
            }
            if u.climb != 0 {
                self.climb(id);
                continue;
            }
            self.breathe(id);
            let u = &self.units[&id];
            if u.drown > 0 && u.phase_t == 0 && u.kind != UK::Mutant {
                self.flee_water(s, id);
                continue;
            }
            if u.owner == NOBODY && matches!(u.kind, UK::Worker | UK::Spy | UK::Carrier) {
                // The people of an eliminated player stand still until somebody converts them (§5.8).
                if u.next.is_some() {
                    self.advance(s, id);
                } else if u.order != Order::None || u.carry.is_some() || !u.queue.is_empty() {
                    let u = self.units.get_mut(&id).unwrap();
                    (u.order, u.carry) = (Order::None, None);
                    u.queue.clear();
                }
                continue;
            }
            match self.units[&id].kind {
                UK::Mutant => self.mutant(s, id),
                UK::Carrier => self.carrier(s, id),
                UK::Worker => self.worker(s, id),
                UK::Spy => self.spy(s, id),
                UK::Soldier => self.soldier(s, id),
            }
        }
    }

    /// Water over a unit that is underground (§7.6).
    fn breathe(&mut self, id: u32) {
        let u = &self.units[&id];
        if u.inside != 0 || u.f == ROOF {
            return;
        }
        let under = self.drowned(u.cell, i32::from(u.f));
        let u = self.units.get_mut(&id).unwrap();
        if under {
            u.drown += 1;
            if u.drown > FLOOD_GRACE {
                u.hp -= if u.kind == UK::Spy { FLOOD_HIT / 2 } else { FLOOD_HIT };
            }
        } else {
            u.drown = 0;
        }
    }

    /// A unit under water stops its order and takes the shortest way to air; the player cannot
    /// change that (§7.6).
    fn flee_water(&mut self, s: &mut Scratch, id: u32) {
        let u = self.units.get_mut(&id).unwrap();
        if u.order != Order::None || !u.queue.is_empty() || u.target.is_some() {
            (u.order, u.target, u.strike, u.t) = (Order::None, None, 0, 0);
            u.queue.clear();
            u.path_to = 0;
        }
        self.go(s, id, Goal::Air);
        let u = self.units.get_mut(&id).unwrap();
        u.home = u.node();
    }

    /// Orders that every unit carries out the same way. Gives false if the order is another.
    pub fn common(&mut self, s: &mut Scratch, id: u32) -> bool {
        let u = &self.units[&id];
        let stays = match u.order {
            Order::None | Order::Hold => true,
            Order::Enter(b, _) => b == u.inside,
            _ => false,
        };
        if u.inside != 0 && !stays {
            self.step_out(id);
        }
        let u = &self.units[&id];
        match u.order.clone() {
            Order::Move(n) => {
                if self.go(s, id, Goal::Node(n)) != Go::Going {
                    self.finish(id);
                    self.spread(s, id);
                }
            }
            Order::Enter(b, top) => {
                let Some(x) = self.blds.get(&b).filter(|b| b.done) else {
                    self.finish(id);
                    return true;
                };
                if u.inside == b {
                    self.finish(id);
                    return true;
                }
                if x.kind == BK::Combining {
                    if x.owner != u.owner || u.kind != UK::Soldier {
                        self.finish(id);
                        return true;
                    }
                    match self.go(s, id, Goal::Beside(b)) {
                        Go::There => {
                            // The center takes the soldiers in and merges them later (§11.2).
                            let u = self.units.remove(&id).unwrap();
                            let b = self.blds.get_mut(&b).unwrap();
                            for t in 0..3 {
                                b.held[t] += i32::from(u.n[t]);
                            }
                            b.hurt += u.max - u.hp;
                        }
                        Go::No => self.finish(id),
                        Go::Going => {}
                    }
                    return true;
                }
                // A spy goes in as a worker of the owner while nobody recognises it (§12.2).
                let guest = u.kind == UK::Spy && x.owner != NOBODY && !u.cloak && self.fooled(x.owner, u);
                let own = self.friends(x.owner, u.owner) || guest;
                let mid = x.cell;
                if !own && u.f == ROOF && x.cells.contains(&u.cell) && x.kind == BK::Tower {
                    // A raider on the top takes the tower once its garrison is dead (§13.11).
                    let foe = x.garrison;
                    if foe != 0 && u.kind == UK::Soldier {
                        self.strike(id, Target::Unit(foe));
                    } else if u.kind == UK::Soldier {
                        let (p, old) = (u.owner, x.owner);
                        self.change_owner(b, p);
                        self.turn_out(b);
                        self.blds.get_mut(&b).unwrap().former = old;
                        self.enter(id, b, true);
                        self.finish(id);
                    }
                    return true;
                }
                let retake = x.former == u.owner && u.kind == UK::Soldier;
                if retake && self.go(s, id, Goal::Beside(b)) == Go::There {
                    let now = self.tick;
                    let x = self.blds.get_mut(&b).unwrap();
                    x.inside.push(id);
                    x.raid_t = if x.raid_t == 0 { now + RETAKE_T as u32 } else { x.raid_t };
                    let c = x.cell;
                    let u = self.units.get_mut(&id).unwrap();
                    (u.inside, u.cell, u.f, u.next) = (b, c, ROOF, None);
                    self.finish(id);
                    return true;
                }
                if retake {
                    return true;
                }
                match self.go(s, id, Goal::Beside(b)) {
                    Go::There => {
                        if own {
                            self.enter(id, b, top);
                        }
                        self.finish(id);
                    }
                    Go::No => {
                        // A tower is also reached over its walls.
                        if self.go(s, id, Goal::Node(node(mid, ROOF))) == Go::There {
                            if own {
                                self.enter(id, b, top);
                            }
                            self.finish(id);
                        }
                    }
                    Go::Going => {}
                }
            }
            Order::Regroup(g) => {
                if !self.groups.contains_key(&g) {
                    self.finish(id);
                }
            }
            Order::Cross(w, n) => self.cross(s, id, w, n),
            _ => return false,
        }
        true
    }

    /// People a tower has room for now (§4.4).
    pub fn tower_room(&self, b: &Building) -> i32 {
        let c = b.cell;
        let x = self.map.get(c);
        let wet = (0..b.h).filter(|k| x.wet(b.base + k)).count() as i32;
        if wet >= b.h { 0 } else { b.h - wet + 1 }
    }

    /// True if a building has room for this unit beside its garrison.
    pub fn has_room(&self, b: &Building, u: &Unit) -> bool {
        let held: i32 = b
            .inside
            .iter()
            .filter(|i| **i != b.garrison)
            .filter_map(|i| self.units.get(i))
            .map(Unit::pop)
            .sum();
        let room = match b.kind {
            BK::Tower => self.tower_room(b),
            BK::Hospital => HOSPITAL_CAP as i32,
            BK::Center => CENTER_HOUSING,
            _ if u.kind == UK::Spy => SPY_MAX,
            _ => 0,
        };
        held + u.pop() <= room
    }

    pub fn enter(&mut self, id: u32, bid: u32, top: bool) {
        let b = &self.blds[&bid];
        let u = &self.units[&id];
        let man = top && b.garrison == 0 && b.kind == BK::Tower && u.kind == UK::Soldier;
        if !man && !self.has_room(b, u) {
            self.note(u.owner, "The building is full.");
            return;
        }
        let cell = b.cell;
        let b = self.blds.get_mut(&bid).unwrap();
        b.inside.push(id);
        if man {
            b.garrison = id;
        }
        let u = self.units.get_mut(&id).unwrap();
        u.inside = bid;
        u.cell = cell;
        u.f = ROOF;
        u.path.clear();
        u.next = None;
        u.target = None;
        u.strike = 0;
    }

    /// Brings a unit out of a building: onto a tower's top, or beside another building.
    pub fn step_out(&mut self, id: u32) {
        let u = &self.units[&id];
        let (bid, body) = (u.inside, u.body());
        let mut at = None;
        if let Some(b) = self.blds.get_mut(&bid) {
            b.inside.retain(|i| *i != id);
            if b.garrison == id {
                b.garrison = 0;
            }
            let b = &self.blds[&bid];
            // Only the units of the owner and its allies come out onto a tower's top.
            let top = b.kind == BK::Tower && self.friends(b.owner, body.owner);
            at = if top { Some(node(b.cell, ROOF)) } else { self.door(b, body.owner) };
        }
        let c = self.units[&id].cell;
        let at = at.unwrap_or_else(|| self.surface(c));
        let (c, f) = split(at);
        let u = self.units.get_mut(&id).unwrap();
        (u.inside, u.cell, u.f, u.next, u.home) = (0, c, f, None, at);
        u.path_to = 0;
        u.path.clear();
    }

    /// The people of other players leave a structure that has changed its owner.
    pub fn turn_out(&mut self, b: u32) {
        let Some(x) = self.blds.get(&b) else { return };
        let out: Vec<u32> = x
            .inside
            .iter()
            .copied()
            .filter(|i| self.units.get(i).is_some_and(|u| !self.friends(u.owner, x.owner)))
            .collect();
        for u in out {
            self.step_out(u);
        }
    }

    /// Where a unit comes to stand on a cell: on the ground, on the top of a wall or tower, or
    /// beside another building, whose roof nobody can leave.
    pub fn foot(&self, c: u32) -> u32 {
        match self.on(c).filter(|b| !b.under()) {
            None => self.surface(c),
            Some(b) if b.kind.is_fort() => node(c, ROOF),
            Some(b) => self.door(b, NOBODY).unwrap_or(node(c, ROOF)),
        }
    }

    /// A free place beside a building.
    pub fn door(&self, b: &Building, _owner: u8) -> Option<u32> {
        let mut best = None;
        for &c in &b.cells {
            for q in self.grid.nbs(c) {
                let x = self.map.get(q);
                if x.tube || x.bld != 0 && self.on(q).is_some_and(|b| b.kind != BK::Gate) {
                    continue;
                }
                let f = if b.under() && x.floor(b.base) { b.base } else { x.top() };
                let d = (x.swim(f) - b.base).abs();
                let busy = self.units.values().any(|u| u.cell == q && u.inside == 0 && u.next.is_none());
                let k = (d + 3 * i32::from(busy), node(q, f as u8));
                if best.is_none_or(|b| k < b) {
                    best = Some(k);
                }
            }
        }
        best.map(|b| b.1)
    }

    /// A unit that stops where another unit stands goes to the nearest free place (§10.5).
    pub fn spread(&mut self, s: &mut Scratch, id: u32) {
        let u = &self.units[&id];
        if u.inside != 0 || u.next.is_some() {
            return;
        }
        let n = u.node();
        let i = s.stand.partition_point(|x| x.0 < n);
        let crowded = s.stand[i..].iter().take_while(|x| x.0 == n).any(|x| {
            x.2 < id && self.units.get(&x.2).is_some_and(|v| !v.moving())
        });
        if crowded && let Some(to) = self.free_spot(s, u.body(), n) {
            s.stand.push((to, u.owner, id));
            s.stand.sort_unstable();
            let u = self.units.get_mut(&id).unwrap();
            if u.order != Order::None {
                u.queue.insert(0, u.order.clone());
            }
            u.order = Order::Move(to);
            u.path_to = 0;
        }
    }

    // ---- soldiers ----

    fn soldier(&mut self, s: &mut Scratch, id: u32) {
        if self.units[&id].ladder != 0 {
            self.stand_ladder(id);
            return;
        }
        if self.common(s, id) {
            return;
        }
        let u = &self.units[&id];
        // Finish a strike under way.
        if u.strike != 0
            && let Some(t) = u.target
        {
            self.strike(id, t);
            return;
        }
        if let Some(b) = self.blds.get(&u.inside)
            && (b.garrison != id || b.glider != 0 || self.tower_room(b) == 0)
        {
            return;
        }
        if u.inside == 0 && !u.moving() && u.order != Order::Hold && (self.tick + id).is_multiple_of(5) {
            // Only one unit stands on a cell, also in a fight (§10.5).
            self.spread(s, id);
            if matches!(self.units[&id].order, Order::Move(_)) {
                return;
            }
        }
        let u = &self.units[&id];
        match u.order.clone() {
            Order::Attack(t) => {
                let alive = match t {
                    Target::Unit(v) => {
                        self.units.get(&v).is_some_and(|v| v.hp > 0 && self.sees(u.owner, v))
                    }
                    Target::Building(b, _) => self.blds.contains_key(&b),
                };
                if !alive {
                    let here = u.node();
                    self.finish(id);
                    // The structure fell: the unit goes on with those that stand near it.
                    let u = &self.units[&id];
                    if matches!(t, Target::Building(..)) && u.order == Order::None && self.near_structure(s, u, u.cell, false).is_some() {
                        self.units.get_mut(&id).unwrap().order = Order::Sweep(here);
                    }
                    return;
                }
                if let Target::Building(b, _) = t
                    && self.answer(s, id, b)
                {
                    return;
                }
                let u = &self.units[&id];
                let reach = u.range();
                if u.next.is_none() && self.strike(id, t) {
                    self.units.get_mut(&id).unwrap().path.clear();
                    return;
                }
                let g = match t {
                    Target::Unit(v) => {
                        let v = &self.units[&v];
                        Goal::Within(v.cell, reach)
                    }
                    Target::Building(b, _) => Goal::Beside(b),
                };
                if self.go(s, id, g) == Go::No {
                    if let Target::Building(b, c) = t
                        && self.blds[&b].kind == BK::Wall
                        && let Some(n) = self.other_wall(s, id, b, c)
                    {
                        let u = self.units.get_mut(&id).unwrap();
                        u.order = Order::Attack(Target::Building(n, self.blds[&n].cell));
                        return;
                    }
                    // Every place beside it is taken: meanwhile another structure near by.
                    if let Target::Building(b, _) = t
                        // Not in the ticks in which it looks for a cell of its own.
                        && (self.tick + id) % 10 == 3
                        && !matches!(self.blds[&b].kind, BK::Wall | BK::Gate)
                        && !self.room_beside(s, b)
                        && let Some(n) = self.near_structure(s, &self.units[&id], self.blds[&b].cell, false)
                    {
                        let next = Order::Attack(Target::Building(n, self.blds[&n].cell));
                        let u = self.units.get_mut(&id).unwrap();
                        let old = core::mem::replace(&mut u.order, next);
                        if !u.queue.contains(&old) {
                            u.queue.insert(0, old);
                        }
                        (u.path_to, u.wait) = (0, 0);
                        return;
                    }
                    // No way to it: fight what is in range.
                    self.guard(s, id, true);
                }
            }
            Order::Sweep(n) => {
                if self.guard(s, id, false) || self.raze(s, id, false) {
                    return;
                }
                if self.go(s, id, Goal::Node(n)) != Go::Going {
                    // Shut out of its goal, it attacks what shuts it out.
                    if self.units[&id].part && self.raze(s, id, true) {
                        return;
                    }
                    self.finish(id);
                    self.spread(s, id);
                }
            }
            Order::Patrol(a, b) => {
                if self.guard(s, id, false) {
                    return;
                }
                if self.go(s, id, Goal::Node(a)) != Go::Going {
                    let u = self.units.get_mut(&id).unwrap();
                    u.order = Order::Patrol(b, a);
                    u.path_to = 0;
                    u.part = false;
                }
            }
            Order::Hold => {
                // A unit that is between two cells ends its step before it stands.
                if self.units[&id].next.is_some() {
                    self.advance(s, id);
                } else {
                    self.guard(s, id, true);
                }
            }
            Order::Heal(_) | Order::None => {
                if self.guard(s, id, u.inside != 0) {
                    return;
                }
                let u = &self.units[&id];
                if u.moving() {
                    self.advance(s, id);
                } else if u.inside == 0 && u.node() != u.home && self.map.get(split(u.home).0).bld == 0 {
                    let h = u.home;
                    if self.go(s, id, Goal::Node(h)) != Go::Going {
                        let u = self.units.get_mut(&id).unwrap();
                        u.home = u.node();
                    }
                } else if (self.tick + id).is_multiple_of(10) {
                    self.spread(s, id);
                }
            }
            _ => self.finish(id),
        }
    }

    /// A unit that was sent at a structure and is hit strikes back at the enemy soldiers in its
    /// range, and goes on with the structure when none is left there. At a wall or a gate it does
    /// not let itself be held up, because defenders on the wall would stop every breach.
    fn answer(&mut self, s: &Scratch, id: u32, b: u32) -> bool {
        let u = &self.units[&id];
        let hit = u.hit_at > 0 && self.tick <= u.hit_at + ANSWER_T;
        if !hit || u.next.is_some() || matches!(self.blds[&b].kind, BK::Wall | BK::Gate) {
            return false;
        }
        match self.pick_from(s, u, true) {
            Some(v) if self.tick >= u.ready => self.strike(id, Target::Unit(v)),
            v => v.is_some(),
        }
    }

    /// The nearest cell of the same wall with a free place on the unit's side of it.
    fn other_wall(&self, s: &Scratch, id: u32, b: u32, c: u32) -> Option<u32> {
        let owner = self.blds[&b].owner;
        let here = self.units[&id].cell;
        self.grid.disc(c, 8).into_iter().find_map(|q| {
            let x = self.on(q).filter(|x| x.kind == BK::Wall && x.owner == owner && x.id != b)?;
            let d = self.grid.dist(q, here);
            let near = self.grid.nbs(q).any(|k| {
                let n = self.surface(k);
                self.map.get(k).bld == 0
                    && !self.map.get(k).tube
                    && self.grid.dist(k, here) < d
                    && self.at_goal(Goal::Beside(x.id), n)
                    && s.stand.get(s.stand.partition_point(|e| e.0 < n)).is_none_or(|e| e.0 != n || e.2 == id)
            });
            near.then_some(x.id)
        })
    }

    /// Attacks an enemy in range and, unless the unit holds its place, follows it (§10.11).
    fn guard(&mut self, s: &mut Scratch, id: u32, hold: bool) -> bool {
        let u = &self.units[&id];
        if u.next.is_some() && !hold {
            // A unit between two cells finishes its step before it fights.
            if u.target.is_some() || (self.tick + id).is_multiple_of(4) && self.pick(s, u).is_some() {
                self.advance(s, id);
                return true;
            }
            return false;
        }
        if u.owner == NOBODY
            && let Some(Target::Unit(v)) = u.target
            && self.strike(id, Target::Unit(v))
        {
            // A neutral unit defends itself against the one that attacked it (§5.8).
            return true;
        }
        let u = &self.units[&id];
        let due = self.tick >= u.ready;
        if due && (u.target.is_some() || (self.tick + id).is_multiple_of(4) || hold) {
            if let Some(v) = self.pick(s, u) {
                return self.strike(id, Target::Unit(v));
            }
        } else if u.target.is_some() {
            return true;
        }
        let u = &self.units[&id];
        if !due || hold {
            return false;
        }
        // Follow the last target.
        if let Some(Target::Unit(v)) = u.target {
            if let Some(v) = self.units.get(&v) {
                let own = u.owner != NOBODY && self.zone[u.cell as usize] == u.owner && self.zone[v.cell as usize] == u.owner;
                let near = self.grid.dist(split(u.home).0, v.cell) <= u.sight();
                if v.hp > 0 && self.sees(u.owner, v) && (own || near) && v.fly.is_none() {
                    let g = Goal::Within(v.cell, u.range());
                    if self.go(s, id, g) != Go::No {
                        return true;
                    }
                }
            }
            let u = self.units.get_mut(&id).unwrap();
            u.target = None;
            u.path.clear();
            u.path_to = 0;
        }
        false
    }

    /// A unit on an attack-move with no enemy unit in range attacks a structure near it, and a
    /// wall only if no way leads to its goal.
    fn raze(&mut self, s: &mut Scratch, id: u32, now: bool) -> bool {
        let u = &self.units[&id];
        let shut = u.part;
        if let Some(Target::Building(b, c)) = u.target {
            if self.blds.contains_key(&b) {
                if u.next.is_none() && self.strike(id, Target::Building(b, c)) {
                    return true;
                }
                if self.go(s, id, Goal::Beside(b)) != Go::No {
                    return true;
                }
                if !self.room_beside(s, b) {
                    self.units.get_mut(&id).unwrap().target = None;
                    return false;
                }
                // Nobody gets to it: for some time the units choose other structures.
                let k = (self.blds[&b].cell, ROOF);
                self.bad.insert(k, self.tick + RETRY_T * 3);
            }
            let u = self.units.get_mut(&id).unwrap();
            (u.target, u.wait, u.path_to) = (None, 0, 0);
            return false;
        }
        if !now && !(self.tick + id).is_multiple_of(10) {
            return false;
        }
        if let Some(b) = self.near_structure(s, &self.units[&id], self.units[&id].cell, shut) {
            let c = self.blds[&b].cell;
            let u = self.units.get_mut(&id).unwrap();
            u.target = Some(Target::Building(b, c));
            return true;
        }
        false
    }

    /// The nearest enemy structure within 6 cells of a cell that the unit sees and that has a free
    /// place beside it. Walls count only for a unit that is `shut` out of its goal.
    fn near_structure(&self, s: &Scratch, u: &Unit, at: u32, shut: bool) -> Option<u32> {
        let mut best: Option<(i32, u32)> = None;
        for c in self.grid.disc(at, 6) {
            if let Some(b) = self.on(c)
                && self.enemies(u.owner, b.owner)
                && (shut || b.kind != BK::Wall)
                && !self.bad.contains_key(&(b.cell, ROOF))
                && self.room_beside(s, b.id)
                && self.players.get(u.owner as usize).is_some_and(|p| p.vis[c as usize] >> 15 == 1)
            {
                let d = self.grid.dist(u.cell, c) + if b.kind == BK::Wall { 8 } else { 0 };
                if best.is_none_or(|x| (d, b.id) < x) {
                    best = Some((d, b.id));
                }
            }
        }
        best.map(|x| x.1)
    }

    // ---- ladders (§5.6) ----

    fn cross(&mut self, s: &mut Scratch, id: u32, wall: u32, to: u32) {
        let u = &self.units[&id];
        let Some(w) = self.blds.get(&wall) else {
            self.units.get_mut(&id).unwrap().order = Order::Sweep(to);
            return;
        };
        let (cell, h) = (w.cell, w.h);
        if self.friends(w.owner, u.owner) {
            self.units.get_mut(&id).unwrap().order = Order::Move(to);
            return;
        }
        let ladder = u.balanced() && u.mode != 2 && h <= 13 && w.kind == BK::Wall;
        let opens = || {
            self.units.values().any(|v| {
                v.owner == u.owner
                    && v.is_brute()
                    && matches!(v.order, Order::Cross(b, _) | Order::Attack(Target::Building(b, _)) if b == wall)
            })
        };
        if w.kind != BK::Wall && !u.is_brute() && !opens() {
            // No ladder stands against a gate, and no brute breaks it open (§5.6).
            self.finish(id);
            return;
        }
        if u.is_brute() && !ladder {
            self.units.get_mut(&id).unwrap().order = Order::Attack(Target::Building(wall, cell));
            return;
        }
        if self.go(s, id, Goal::Beside(wall)) != Go::There {
            return;
        }
        let stack: Vec<&Unit> = self.units.values().filter(|v| v.ladder == wall).collect();
        let total: i32 = stack.iter().map(|v| v.soldiers()).sum();
        let u = &self.units[&id];
        if ladder && total + u.soldiers() <= 12 && (total == 0 || total + 1 < h) {
            let u = self.units.get_mut(&id).unwrap();
            u.ladder = wall;
            u.queue.clear();
            u.home = to;
            self.look_at_ladder(id, cell);
            return;
        }
        let (small, large) = (stack.iter().any(|v| v.soldiers() == 3), stack.iter().any(|v| v.soldiers() == 6));
        let limit = match (small, large) {
            (true, true) => 5,
            (false, true) => 6,
            _ => 3,
        };
        let busy = self.units.values().any(|v| v.climb == wall);
        if total + i32::from(total > 0) >= h && total > 0 && !busy && u.soldiers() <= limit {
            let u = self.units.get_mut(&id).unwrap();
            u.climb = wall;
            u.climb_t = 0;
            u.home = u.node();
            u.order = Order::Sweep(to);
        }
    }

    fn look_at_ladder(&mut self, id: u32, cell: u32) {
        let o = self.on(cell).map_or(NOBODY, |b| b.owner);
        if o != NOBODY && self.sees(o, &self.units[&id]) {
            self.alarm(o, cell);
        }
    }

    fn stand_ladder(&mut self, id: u32) {
        let u = &self.units[&id];
        let wall = u.ladder;
        let busy = self.units.values().any(|v| v.climb == wall);
        let gone = !self.blds.contains_key(&wall);
        // The ladder goes on standing until it gets another order.
        if gone || !busy && !matches!(u.order, Order::Cross(..)) {
            self.units.get_mut(&id).unwrap().ladder = 0;
            if gone {
                self.finish(id);
            }
        } else if self.tick.is_multiple_of(20)
            && let Some(c) = self.blds.get(&wall).map(|b| b.cell)
        {
            self.look_at_ladder(id, c);
        }
    }

    fn climb(&mut self, id: u32) {
        let u = &self.units[&id];
        let wall = u.climb;
        let from = split(u.home).0;
        let ladder = self.units.values().any(|v| v.ladder == wall && v.hp > 0);
        let Some(w) = self.blds.get(&wall).filter(|_| ladder) else {
            // The ladder broke: the unit falls.
            let c = u.cell;
            let f = self.map.get(c).top() as u8;
            let w = self.map.get(split(u.home).0).top();
            // Levels above the ground on the way up, or on the way down.
            let up = u.climb_t * LADDER_UP / 100 / STEP;
            let h = if u.f == ROOF { (self.level_of(u.node()) - w).max(0) } else { up };
            let u = self.units.get_mut(&id).unwrap();
            u.climb = 0;
            u.f = f;
            u.cell = from;
            u.home = node(from, f);
            u.f = self.map.get(from).top() as u8;
            if h > 1 {
                self.hurt(id, h * FALL_PCT, None);
            }
            return;
        };
        let (h, cell) = (w.h, w.cell);
        let up = h * STEP * 100 / LADDER_UP;
        let down = h * STEP * 100 / LADDER_DOWN;
        let far = self
            .grid
            .nbs(cell)
            .filter(|q| self.map.get(*q).bld == 0 && !self.map.get(*q).tube)
            .max_by_key(|q| (self.grid.dist(*q, from), u32::MAX - q));
        let u = self.units.get_mut(&id).unwrap();
        u.climb_t += WALK;
        if u.climb_t >= up {
            u.cell = cell;
            u.f = ROOF;
            // An order to a wall top ends on the wall (§5.6).
            if matches!(u.order, Order::Sweep(n) | Order::Move(n) if split(n).1 == ROOF) {
                (u.climb, u.climb_t, u.path_to) = (0, 0, 0);
                u.home = node(cell, ROOF);
                return;
            }
        }
        if u.climb_t >= up + down {
            let to = far.unwrap_or(from);
            u.climb = 0;
            u.cell = to;
            u.f = self.map.get(to).top() as u8;
            u.home = node(to, u.f);
            u.path_to = 0;
        }
    }

    // ---- mutants (§10.10) ----

    pub fn make_mutant(&mut self, owner: u8, parts: Vec<[u8; 3]>, cell: u32, f: u8) {
        let mut n = [0u8; 3];
        for p in &parts {
            for i in 0..3 {
                n[i] = n[i].saturating_add(p[i]);
            }
        }
        let id = self.new_unit(NOBODY, UK::Mutant, n, cell, f);
        let u = self.units.get_mut(&id).unwrap();
        u.parts = parts;
        u.level = owner;
        self.note(owner, "A merge of more than 6 soldiers made a mutant. It turns against you.");
    }

    fn mutant(&mut self, s: &mut Scratch, id: u32) {
        let u = &self.units[&id];
        let maker = u.level;
        if u.strike != 0
            && let Some(t) = u.target
        {
            self.strike(id, t);
            return;
        }
        let near = |k: BK, own: bool| {
            self.blds
                .values()
                .filter(|b| b.done && b.kind == k && (b.owner == maker) == own && b.owner != NOBODY)
                .min_by_key(|b| (self.grid.dist(b.cell, u.cell), b.id))
                .map(|b| b.id)
        };
        let goal = near(BK::Center, true)
            .or_else(|| near(BK::TimeTower, true))
            .or_else(|| {
                self.blds
                    .values()
                    .filter(|b| b.owner == maker)
                    .min_by_key(|b| (self.grid.dist(b.cell, u.cell), b.id))
                    .map(|b| b.id)
            })
            .or_else(|| near(BK::TimeTower, false));
        if u.next.is_some() {
            self.advance(s, id);
            return;
        }
        if let Some(v) = self.pick(s, u) {
            self.strike(id, Target::Unit(v));
            return;
        }
        let Some(goal) = goal else { return };
        // It smashes what stands in its way.
        let to = self.blds[&goal].cell;
        let here = u.cell;
        let ahead = self
            .grid
            .nbs(here)
            .filter(|q| self.grid.dist(*q, to) < self.grid.dist(here, to))
            .find_map(|q| self.on(q).map(|b| (b.id, q)));
        if let Some((b, q)) = ahead {
            let x = &self.blds[&b];
            let spare = x.owner != maker && matches!(x.kind, BK::Center | BK::TimeTower) && b != goal;
            if !spare {
                if x.hp <= x.max / 3 + 1 && self.tick >= u.ready {
                    // One crystal for each second until it arrives at its time tower.
                    let way = if x.kind == BK::Center {
                        let t = near(BK::TimeTower, true).map_or(0, |t| self.grid.dist(self.blds[&t].cell, here));
                        t * 2 * STEP / WALK / TPS
                    } else {
                        0
                    };
                    let need = ((self.tick - u.made) / TPS as u32) as i32 + way;
                    let (o, c) = (x.owner, x.crystals);
                    let eat = if x.kind == BK::Center && o != NOBODY {
                        self.players[o as usize].stock[CRYSTALS]
                    } else {
                        c
                    };
                    let u = self.units.get_mut(&id).unwrap();
                    let eat = eat.min((need - u.eaten).max(0));
                    u.eaten += eat;
                    let full = u.eaten >= need && eat > 0;
                    if o != NOBODY {
                        self.players[o as usize].stock[CRYSTALS] -= eat;
                    }
                    if let Some(b) = self.blds.get_mut(&b) {
                        b.crystals = (b.crystals - eat).max(0);
                    }
                    if full {
                        let u = self.units.remove(&id).unwrap();
                        for p in u.parts {
                            self.new_unit(maker, UK::Soldier, p, u.cell, u.f);
                        }
                        self.destroy(b);
                        return;
                    }
                }
                self.strike(id, Target::Building(b, q));
                return;
            }
        }
        let step = self
            .grid
            .nbs(here)
            .filter(|q| self.map.get(*q).bld == 0 && !self.map.get(*q).tube)
            .min_by_key(|q| (self.grid.dist(*q, to), *q));
        if let Some(q) = step {
            let f = self.map.get(q).top() as u8;
            let u = self.units.get_mut(&id).unwrap();
            u.next = Some((q, f));
            u.need = STEP * 2;
            u.prog = 0;
        }
    }

    // ---- merging and splitting (§10.8) ----

    pub fn regroup_tick(&mut self) {
        let ids: Vec<u32> = self.groups.keys().copied().collect();
        for g in ids {
            let r = self.groups.get_mut(&g).unwrap();
            r.left -= 1;
            let alive = r.units.iter().all(|u| self.units.get(u).is_some_and(|u| u.hp > 0));
            if !alive {
                self.groups.remove(&g);
                continue;
            }
            if r.left > 0 {
                continue;
            }
            let r = self.groups.remove(&g).unwrap();
            let old: Vec<Unit> = r.units.iter().filter_map(|u| self.units.remove(u)).collect();
            let (hp, max) = old.iter().fold((0i64, 0i64), |a, u| (a.0 + i64::from(u.hp), a.1 + i64::from(u.max)));
            for (i, n) in r.into.iter().enumerate() {
                let at = &old[i.min(old.len() - 1)];
                if n.iter().map(|x| i32::from(*x)).sum::<i32>() > 6 {
                    let parts = old.iter().map(|u| u.n).collect();
                    self.make_mutant(r.owner, parts, at.cell, at.f);
                    continue;
                }
                let id = self.new_unit(r.owner, UK::Soldier, *n, at.cell, at.f);
                let u = self.units.get_mut(&id).unwrap();
                u.hp = (i64::from(u.max) * hp / max.max(1)) as i32;
                u.order = Order::Move(u.node());
            }
        }
    }

    /// The unit in the top of a tower died: a soldier from the lower levels takes its place, unless
    /// an enemy stands on the tower and takes it (§13.11).
    fn relieve(&mut self, bid: u32) {
        let b = &self.blds[&bid];
        let raided = self.units.values().any(|u| {
            u.hp > 0 && u.inside == 0 && u.f == ROOF && b.cells.contains(&u.cell) && self.enemies(b.owner, u.owner)
        });
        let next = b.inside.iter().copied().find(|i| {
            self.units.get(i).is_some_and(|u| u.kind == UK::Soldier && u.hp > 0 && self.friends(b.owner, u.owner))
        });
        if let Some(n) = next.filter(|_| b.kind == BK::Tower && !raided) {
            self.blds.get_mut(&bid).unwrap().garrison = n;
        }
    }

    /// Removes the dead and leaves what they carried.
    pub fn reap(&mut self) {
        let dead: Vec<u32> =
            self.units.values().filter(|u| u.hp <= 0).map(|u| u.id).collect();
        for id in dead {
            let at = self.sight_bit(&self.units[&id]);
            let u = self.units.remove(&id).unwrap();
            if let Some(b) = self.blds.get_mut(&u.inside) {
                b.inside.retain(|i| *i != id);
                if b.garrison == id {
                    b.garrison = 0;
                    self.relieve(u.inside);
                }
            }
            let mut drop = [0; 5];
            if u.kind == UK::Spy {
                drop[CRYSTALS] = i32::from(u.level) + u.goods[CRYSTALS];
            }
            if u.kind == UK::Carrier {
                drop = u.goods;
                self.carrier_lost(&u);
            }
            if drop.iter().any(|x| *x > 0) {
                let d = self.drops.entry(u.cell).or_insert([0; 5]);
                for i in 0..5 {
                    d[i] += drop[i];
                }
            }
            for p in 0..self.players.len() {
                if self.players[p].vis[u.cell as usize] >> 15 & 1 == 1 {
                    self.players[p].intel.remove(&id);
                }
            }
            self.event(Event::Death { cell: u.cell, unit: id, at });
        }
    }
}
