//! The army of a computer player: merges against what was seen, defence, waves, raids, retreat.

use super::super::units::hit_on;
use super::*;
use alloc::collections::BTreeMap;

/// Cells from the middle of the city within which a unit counts as at home.
const HOME: i32 = 26;

/// Damage of all units of `a` in one round of hits on the average unit of `b`, times their hit
/// points: the measure of a fight between two groups.
fn force(a: &[&Unit], b: &[[u8; 3]]) -> i64 {
    let hp: i64 = a.iter().map(|u| i64::from(u.hp)).sum();
    let hits: i64 = a.iter().flat_map(|u| b.iter().map(|n| i64::from(hit_on(u.n, *n)))).sum();
    hits / (b.len().max(1) as i64) * hp / 1000
}

impl<'a> Mind<'a> {
    /// Enemy soldiers in sight.
    fn foes(&self) -> Vec<&'a Unit> {
        let (w, p) = (self.w, self.p);
        w.units
            .values()
            .filter(|u| u.kind == UK::Soldier && u.fly.is_none() && w.enemies(p, u.owner) && w.sees(p, u))
            .collect()
    }

    /// The share in percent that `mine` have in the strength of both sides; enemy towers that
    /// are known to be manned count when they reach the place.
    fn odds(&self, mine: &[&Unit], foes: &[&Unit], c: u32) -> i32 {
        let (w, p) = (self.w, self.p);
        let ours: Vec<[u8; 3]> = mine.iter().map(|u| u.n).collect();
        let mut theirs: Vec<[u8; 3]> = foes.iter().map(|u| u.n).collect();
        let towers: Vec<[u8; 3]> = w.players[p as usize]
            .seen
            .values()
            .filter(|b| b.kind == BK::Tower && b.garrison != [0; 3] && w.enemies(p, b.owner))
            .filter(|b| w.grid.dist(b.cell, c) <= 7 + b.h)
            .map(|b| b.garrison)
            .collect();
        if theirs.is_empty() && towers.is_empty() {
            return 100;
        }
        theirs.extend(&towers);
        let a = force(mine, &theirs);
        let mut b = force(foes, &ours);
        // A tower hurts and is not hurt; brutes take a tenth of its damage.
        for n in towers {
            for u in mine {
                let hit = i64::from(hit_on(n, u.n)) * if u.is_brute() { 1 } else { 10 } / 10;
                b += hit * i64::from(SOLDIER_HP) * 4 / 1000 / mine.len().max(1) as i64;
            }
        }
        (a * 100 / (a + b).max(1)) as i32
    }

    /// Compositions of the enemy units seen in the last `back` ticks, with their numbers.
    pub(super) fn seen_foes(&self, back: u32) -> Vec<([u8; 3], i32)> {
        let (w, p) = (self.w, self.p);
        let x = &w.players[p as usize];
        let mut v: BTreeMap<[u8; 3], i32> = BTreeMap::new();
        for (n, t) in x.intel.values() {
            if w.tick - *t < back {
                *v.entry(*n).or_insert(0) += 1;
            }
        }
        for b in x.seen.values().filter(|b| b.garrison != [0; 3] && w.enemies(p, b.owner)) {
            *v.entry(b.garrison).or_insert(0) += 1;
        }
        v.into_iter().collect()
    }

    /// The best unit of `size` soldiers out of those at hand against the expected enemies
    /// (§10.2). Complete sets count more, because only they harm structures in full (§5.7).
    /// `field` leaves out units of all three types, which only the combining center makes (§10.8).
    pub(super) fn answer(
        &self,
        have: [i32; 3],
        size: i32,
        foes: &[([u8; 3], i32)],
        field: bool,
    ) -> Option<[u8; 3]> {
        let mut best: Option<(i32, [u8; 3])> = None;
        for a in 0..=size.min(have[0]) {
            for b in 0..=(size - a).min(have[1]) {
                let c = size - a - b;
                if c > have[2] {
                    continue;
                }
                let n = [a as u8, b as u8, c as u8];
                let sets = a.min(b).min(c);
                if field && sets > 0 {
                    continue;
                }
                let (mut sum, mut k) = (0, 0);
                for (f, m) in foes {
                    let fs: i32 = f.iter().map(|x| i32::from(*x)).sum();
                    // Both sides with equal numbers of soldiers.
                    let (x, y) = (hit_on(n, *f) * fs, hit_on(*f, n) * size);
                    sum += x * 100 / (x + y).max(1) * m;
                    k += m;
                }
                let score = if k > 0 { sum * 4 / k } else { 0 } + sets * AI_SET;
                if best.is_none_or(|x| score > x.0) {
                    best = Some((score, n));
                }
            }
        }
        best.map(|x| x.1)
    }

    /// The numbers of the three types that the barracks should make for the next unit of 6.
    pub(super) fn wanted(&self) -> [i32; 3] {
        if self.ai < 2 {
            return [2; 3];
        }
        self.answer([6; 3], 6, &self.seen_foes(AI_RECALL), false).map_or([2; 3], |n| n.map(i32::from))
    }

    /// A free cell beside the middle of the city.
    fn yard(&self, at: u32) -> u32 {
        let w = self.w;
        let ok = |c: &u32| w.map.get(*c).bld == 0 && !w.map.get(*c).wet(w.map.get(*c).top());
        w.surface(w.grid.disc(at, 9).into_iter().skip(60).find(ok).unwrap_or(at))
    }

    pub(super) fn army(&mut self, at: u32) {
        let (w, p) = (self.w, self.p);
        let me = &w.players[p as usize];
        let mut men: Vec<&Unit> = w
            .units
            .values()
            .filter(|u| u.owner == p && u.kind == UK::Soldier && u.inside == 0 && u.fly.is_none())
            .filter(|u| !matches!(u.order, Order::Regroup(_)))
            .collect();
        self.man_towers(at, &mut men);
        let foes = self.foes();
        let dist = |a: u32, b: u32| w.grid.dist(a, b);
        let idle = |u: &Unit| u.order == Order::None;
        // Enemies near the city or beside any own building.
        let own: Vec<u32> = w
            .blds
            .values()
            .filter(|b| b.owner == p && b.done && b.kind != BK::Wall)
            .map(|b| b.cell)
            .collect();
        let near_own = |c: u32| dist(c, at) <= 24 || self.ai >= 2 && own.iter().any(|b| dist(*b, c) <= 9);
        let danger: Vec<&Unit> = foes.iter().copied().filter(|u| near_own(u.cell)).collect();
        if danger.is_empty() {
            // Once in a while is enough: a rewind goes back to about this tick.
            if self.since(mind::SAFE, 5) {
                self.keep(mind::SAFE, w.tick as i32);
            }
        }
        let guard = self.kept(mind::GUARD) > w.tick as i32;
        self.away(at, &men, &foes, &danger);
        if let Some(t) = danger.iter().min_by_key(|u| (dist(u.cell, at), u.id)) {
            // The nearest units come first, and no more than the attack needs.
            let mut can: Vec<&Unit> = men
                .iter()
                .copied()
                .filter(|u| matches!(u.order, Order::None | Order::Sweep(_) | Order::Move(_)))
                .filter(|u| dist(u.cell, at) <= HOME || dist(u.cell, t.cell) <= HOME)
                .collect();
            can.sort_by_key(|u| (dist(u.cell, t.cell), u.id));
            let close: Vec<&Unit> = danger.iter().copied().filter(|u| dist(u.cell, t.cell) <= 14).collect();
            let all = self.odds(&can, &close, t.cell);
            let must = dist(t.cell, at) <= 14 || self.ai < 3;
            if all >= AI_STAND || must {
                let mut n = can.len();
                if self.ai >= 3 {
                    n = (1..=can.len()).find(|n| self.odds(&can[..*n], &close, t.cell) >= AI_SURE).unwrap_or(n);
                }
                let go: Vec<&Unit> = can[..n]
                    .iter()
                    .copied()
                    .filter(|u| match u.order {
                        Order::Sweep(g) => dist(split(g).0, t.cell) > 10 && u.target.is_none(),
                        _ => true,
                    })
                    .collect();
                self.order(order::SWEEP, w.surface(t.cell) as i32, 0, &go);
            } else {
                // Too few: they wait beside the city center and its towers.
                let yard = self.yard(at);
                let back: Vec<&Unit> = can
                    .into_iter()
                    .filter(|u| !matches!(u.order, Order::Move(_)) && dist(u.cell, at) > 11)
                    .collect();
                self.order(order::MOVE, yard as i32, 0, &back);
            }
            return;
        }
        if self.ai >= 2 {
            self.heal(at, &mut men);
            self.merge(at, &mut men);
            self.help_ally(at, &men);
        }
        if self.ai == 1 && self.minute < AI_PEACE || guard {
            return;
        }
        // Nobody is left in sight: every unit searches another part of the map.
        let free: Vec<&Unit> = men.iter().copied().filter(|u| idle(u)).collect();
        let lost = !me.seen.values().any(|b| w.enemies(p, b.owner) && b.kind != BK::Wall);
        if lost && self.minute >= 15 {
            let n = w.grid.len() as u32;
            // Strength 1 sends one unit to look, and the next one when that has not come back: more
            // of them together kill every worker of a player who has no soldiers yet.
            let out = men.iter().any(|u| dist(u.cell, at) > HOME || !idle(u));
            let send = if self.ai >= 2 { free.len() } else { usize::from(!out) };
            for u in free.iter().take(send) {
                let c = (w.tick / 20 * 31 + u.id * 7919) % n;
                if !w.grid.is_edge(c) {
                    self.order(order::SWEEP, w.surface(c) as i32, 0, &[*u]);
                }
            }
            return;
        }
        let home: Vec<&Unit> = free.into_iter().filter(|u| dist(u.cell, at) <= HOME).collect();
        let power: i32 = home.iter().map(|u| u.soldiers()).sum();
        if self.ai >= 2 && self.raid(at, &home, power) || self.ai == 1 && self.visit(&home) {
            return;
        }
        // A wave grows with the length of the match and with the enemies seen.
        let waves = self.kept(mind::WAVES);
        let mut need = if self.ai >= 2 {
            (self.plan.first + waves * 4).max(self.minute).min(AI_WAVE * i32::from(self.ai) / 2)
        } else {
            // Strength 1 attacks in earnest late, and with few.
            if self.minute < AI_EASY_WAR {
                return;
            }
            (6 + waves * 2).min(12)
        };
        if self.ai >= 3 {
            // More enemies seen lately call for a larger wave, within limits.
            let seen: i32 = self
                .seen_foes(AI_RECALL / 3)
                .iter()
                .map(|(n, k)| k * n.iter().map(|x| i32::from(*x)).sum::<i32>())
                .sum();
            need = need.max((seen / (self.alive - 1).max(1)).min(AI_WAVE)).min(AI_WAVE + self.minute / 3);
        }
        if self.ai >= 2 && waves > 0 {
            // An enemy known to be weak gets no time to recover.
            let known: i32 = self
                .seen_foes(AI_RECALL)
                .iter()
                .map(|(n, k)| k * n.iter().map(|x| i32::from(*x)).sum::<i32>())
                .sum();
            if known > 0 && power >= 12 && power >= known * 3 / 2 {
                need = need.min(power);
            }
        }
        // A full city gains nothing by waiting.
        let full = me.pop + 3 >= me.cap && power >= need * 2 / 3;
        if (power >= need || full && power >= 8)
            && let Some(n) = self.goal(at, self.ai >= 3 && waves % 3 == 1)
        {
            self.order(order::SWEEP, n as i32, 0, &home);
            self.keep(mind::WAVES, waves + 1);
        }
    }

    /// One unit in the top of each tower, the smallest that is at hand.
    fn man_towers(&mut self, at: u32, men: &mut Vec<&'a Unit>) {
        let (w, p) = (self.w, self.p);
        let mut towers: Vec<&Building> =
            w.blds.values().filter(|b| b.owner == p && b.kind == BK::Tower && b.works()).collect();
        // Strength 3 mans the tallest towers, the others the first ones. Strength 1 mans one tower,
        // and that late: one soldier in a tower stops an army of single soldiers.
        if self.ai >= 3 {
            towers.sort_by_key(|b| (-b.h, b.id));
        }
        let most = if self.ai >= 2 { 2 + self.ai as usize } else { usize::from(self.minute >= AI_EASY_GUARD) };
        for (n, b) in towers.into_iter().take(most).enumerate() {
            if b.garrison != 0 || b.pad {
                continue;
            }
            if w.units.values().any(|u| matches!(u.order, Order::Enter(x, _) if x == b.id)) {
                continue;
            }
            let best = (0..men.len())
                .filter(|i| men[*i].order == Order::None && w.grid.dist(men[*i].cell, at) <= HOME)
                // Large units are worth more in the field: only the first tower takes one.
                .filter(|i| men[*i].soldiers() <= 3 || n == 0)
                .min_by_key(|i| (men[*i].soldiers(), men[*i].id));
            if let Some(i) = best {
                let u = men.remove(i);
                self.order(order::ENTER, b.id as i32, 1, &[u]);
            }
        }
    }

    /// Units far from home: they go on to the next goal, or withdraw from a fight they lose.
    fn away(&mut self, at: u32, men: &[&'a Unit], foes: &[&'a Unit], danger: &[&'a Unit]) {
        let w = self.w;
        let dist = |a: u32, b: u32| w.grid.dist(a, b);
        let mut rest: Vec<&Unit> = men
            .iter()
            .copied()
            .filter(|u| dist(u.cell, at) > HOME && matches!(u.order, Order::None | Order::Sweep(_)))
            .collect();
        // A strong attack on the city calls back units that are closer to home than to a goal.
        let siege = danger.iter().map(|u| u.soldiers()).sum::<i32>() >= 6;
        while let Some(&u) = rest.first() {
            let (group, left): (Vec<&Unit>, Vec<&Unit>) = rest.into_iter().partition(|v| dist(v.cell, u.cell) <= 10);
            rest = left;
            let against: Vec<&Unit> = foes.iter().copied().filter(|f| dist(f.cell, u.cell) <= 12).collect();
            let limit = [0, 0, AI_YIELD, AI_YIELD + 8][self.ai.min(3) as usize];
            let odds = if self.ai >= 2 { self.odds(&group, &against, u.cell) } else { 100 };
            // Next to its goal and with only structures against it, a group stays.
            if odds < limit && !against.is_empty() {
                let yard = self.yard(at);
                self.order(order::MOVE, yard as i32, 0, &group);
                self.keep(mind::GUARD, w.tick as i32 + AI_REST * TPS);
                continue;
            }
            if siege && self.ai >= 3 && against.is_empty() && dist(u.cell, at) < 45 {
                let yard = self.yard(at);
                self.order(order::SWEEP, yard as i32, 0, &group);
                continue;
            }
            let idle: Vec<&Unit> = group.into_iter().filter(|v| v.order == Order::None).collect();
            if !idle.is_empty()
                && let Some(n) = self.goal(u.cell, false)
            {
                self.order(order::SWEEP, n as i32, 0, &idle);
            }
        }
    }

    /// Badly hurt units at home go into a hospital.
    fn heal(&mut self, at: u32, men: &mut Vec<&'a Unit>) {
        let w = self.w;
        let Some(h) = self.done(BK::Hospital).filter(|b| b.works()) else { return };
        let mut room = HOSPITAL_CAP as i32 - h.inside.len() as i32 * 3;
        let id = h.id as i32;
        let hurt = |u: &&Unit| {
            u.order == Order::None && u.hp * 100 / u.max.max(1) < AI_HURT && w.grid.dist(u.cell, at) <= HOME
        };
        let go: Vec<&Unit> = men
            .iter()
            .copied()
            .filter(hurt)
            .take_while(|u| {
                room -= u.soldiers();
                room >= 0
            })
            .collect();
        self.order(order::ENTER, id, 0, &go);
        men.retain(|u| !go.iter().any(|g| g.id == u.id));
    }

    /// Small units at home meet at one place and merge there before they go (§10.3), into the
    /// answer to the enemies seen.
    fn merge(&mut self, at: u32, men: &mut Vec<&'a Unit>) {
        let w = self.w;
        let yard = self.yard(at);
        let near = |u: &&Unit| {
            u.soldiers() <= 3 && matches!(u.order, Order::None | Order::Move(_)) && w.grid.dist(u.cell, at) <= HOME
        };
        let small: Vec<&Unit> = men.iter().copied().filter(near).collect();
        let foes = self.seen_foes(AI_RECALL);
        let mut used: Vec<u32> = Vec::new();
        for &first in small.iter().filter(|u| u.order == Order::None) {
            if used.contains(&first.id) || used.len() >= 24 {
                continue;
            }
            // Units that stand together: single soldiers in the best mix, or units of 3.
            let mut here: Vec<&Unit> = small
                .iter()
                .copied()
                .filter(|u| u.order == Order::None && !used.contains(&u.id))
                .filter(|u| w.grid.dist(u.cell, first.cell) <= 3)
                .collect();
            let mut have = [0; 3];
            for u in here.iter().filter(|u| u.soldiers() == 1) {
                (0..3).for_each(|t| have[t] += i32::from(u.n[t]));
            }
            let sum: i32 = have.iter().sum();
            let mut group: Vec<&Unit> = Vec::new();
            let size = if sum >= 6 { 6 } else { 3 };
            if sum >= 6 || sum >= 3 && self.minute < AI_SMALL {
                let Some(mut left) = self.answer(have, size, &foes, true) else { continue };
                for u in here.iter().filter(|u| u.soldiers() == 1) {
                    if let Some(t) = (0..3).find(|t| u.n[*t] > 0)
                        && left[t] > 0
                    {
                        left[t] -= 1;
                        group.push(u);
                    }
                }
            } else {
                here.sort_by_key(|u| (-u.soldiers(), u.id));
                let (mut k, mut sum3) = (0, [0u8; 3]);
                for u in here {
                    let n: [u8; 3] = core::array::from_fn(|t| sum3[t] + u.n[t]);
                    if k + u.soldiers() <= 6 && n.contains(&0) {
                        k += u.soldiers();
                        sum3 = n;
                        group.push(u);
                    }
                }
                if k < 6 {
                    continue;
                }
            }
            // The first unit of the order is the middle of the merge.
            if group.iter().any(|u| w.grid.dist(u.cell, group[0].cell) > 3) {
                continue;
            }
            let k: i32 = group.iter().map(|u| u.soldiers()).sum();
            if !self.afford(&[k * MERGE_COST, k * MERGE_COST, 0, k * MERGE_COST], 0) {
                break;
            }
            self.say(op::MERGE, group.iter().map(|u| u.id as i32).collect());
            used.extend(group.iter().map(|u| u.id));
        }
        // The others gather, so that they stand together.
        let c = split(yard).0;
        let come: Vec<&Unit> = small
            .iter()
            .copied()
            .filter(|u| u.soldiers() < 3 && u.order == Order::None && !used.contains(&u.id))
            .filter(|u| w.grid.dist(u.cell, c) > 3)
            .collect();
        self.order(order::MOVE, yard as i32, 0, &come);
        // Single soldiers stay at home until they are merged, unless there are only few.
        men.retain(|u| !used.contains(&u.id) && (u.soldiers() > 1 || !near(u) || self.minute < AI_SMALL));
    }

    /// A few units attack a soft place far from the towers: farms, mines, mills.
    fn raid(&mut self, at: u32, home: &[&'a Unit], power: i32) -> bool {
        let (w, p) = (self.w, self.p);
        if self.kept(mind::RAID) == 0 {
            // The first raid comes after the first wave could have gone.
            if power >= 6 {
                self.keep(mind::RAID, w.tick as i32);
            }
            return false;
        }
        if !self.since(mind::RAID, self.plan.raid * 60) || power < 6 {
            return false;
        }
        let me = &w.players[p as usize];
        let towers: Vec<(u32, i32)> = me
            .seen
            .values()
            .filter(|b| b.kind == BK::Tower && b.garrison != [0; 3] && w.enemies(p, b.owner))
            .map(|b| (b.cell, b.h + 6))
            .collect();
        let goal = me
            .seen
            .values()
            .filter(|b| w.enemies(p, b.owner))
            .filter(|b| matches!(b.kind, BK::Granary | BK::Mine | BK::Quarry | BK::Mill | BK::Market))
            .filter(|b| towers.iter().filter(|t| w.grid.dist(t.0, b.cell) <= t.1).count() <= 1)
            .min_by_key(|b| (w.grid.dist(b.cell, at), b.cell));
        let Some(b) = goal else { return false };
        let mut party: Vec<&Unit> = Vec::new();
        let mut k = 0;
        for u in home {
            if k + u.soldiers() <= AI_PARTY {
                k += u.soldiers();
                party.push(u);
            }
        }
        if k < 5 {
            return false;
        }
        self.order(order::SWEEP, w.surface(b.cell) as i32, 0, &party);
        self.keep(mind::RAID, w.tick as i32);
        true
    }

    /// The raids of strength 1: it names the time beforehand and sends a few soldiers, so that a
    /// new player learns to defend.
    fn visit(&mut self, home: &[&'a Unit]) -> bool {
        let (w, p) = (self.w, self.p);
        let last = self.kept(mind::RAID);
        let now = w.tick as i32;
        let goal = w.players[p as usize]
            .seen
            .values()
            .filter(|b| w.enemies(p, b.owner) && b.kind != BK::Wall)
            .min_by_key(|b| (!matches!(b.kind, BK::Granary | BK::Mill | BK::Quarry | BK::Mine), b.cell));
        let Some(b) = goal else { return false };
        // A negative number: the raid is announced and starts at that tick.
        if last >= 0 {
            if self.since(mind::RAID, AI_VISIT) && !home.is_empty() {
                self.keep(mind::RAID, -(now + AI_NOTICE * TPS));
                self.out.push(Command {
                    op: op::CHAT,
                    a: alloc::vec![i32::from(b.owner)],
                    text: "My soldiers visit you in one minute. Are your towers manned?".into(),
                });
            }
            return false;
        }
        if now < -last {
            return false;
        }
        let mut k = 0;
        let party: Vec<&Unit> = home
            .iter()
            .copied()
            .take_while(|u| {
                k += u.soldiers();
                k <= 3 || k == u.soldiers()
            })
            .collect();
        self.order(order::SWEEP, w.surface(b.cell) as i32, 0, &party);
        self.keep(mind::RAID, now);
        true
    }

    /// Units go to an ally whose city is attacked.
    fn help_ally(&mut self, at: u32, men: &[&'a Unit]) {
        let (w, p) = (self.w, self.p);
        if (0..w.players.len() as u8).all(|q| q == p || !w.friends(p, q)) {
            return;
        }
        let foe = w
            .units
            .values()
            .filter(|u| u.kind == UK::Soldier && w.enemies(p, u.owner) && w.sees(p, u))
            .find(|u| {
                w.blds.values().any(|b| {
                    b.owner != p && w.friends(p, b.owner) && b.kind != BK::Wall && w.grid.dist(b.cell, u.cell) <= 10
                })
            });
        let Some(t) = foe else { return };
        let go: Vec<&Unit> = men
            .iter()
            .copied()
            .filter(|u| u.order == Order::None && w.grid.dist(u.cell, at) <= HOME && u.soldiers() >= 3)
            .take(5)
            .collect();
        if go.len() >= 2 {
            self.order(order::SWEEP, w.surface(t.cell) as i32, 0, &go);
        }
    }

    /// The next place to attack: a known enemy structure, or ground not seen yet. A soft goal is
    /// a building that feeds the enemy.
    fn goal(&self, from: u32, soft: bool) -> Option<u32> {
        let (w, p) = (self.w, self.p);
        let me = &w.players[p as usize];
        let known = me
            .seen
            .values()
            .filter(|b| w.enemies(p, b.owner) && b.kind != BK::Wall)
            .min_by_key(|b| {
                let first = match b.kind {
                    BK::Granary | BK::Mine | BK::Market if soft => 0,
                    BK::TimeTower => 0,
                    BK::Center => 1,
                    _ => 2,
                };
                let d = w.grid.dist(b.cell, from) / 12;
                (if soft { first * 4 + d } else { d }, first, b.cell)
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
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::game::{Seat, Setup};

    /// §10.2: the answer to one type is the type that resists it, and without a one-sided enemy
    /// it is the unit of two complete sets.
    #[test]
    fn units_answer_what_was_seen() {
        let seats = alloc::vec![Seat { name: "A".into(), ai: 3, team: 0 }, Seat { name: "B".into(), ai: 3, team: 0 }];
        let w = World::new(&Setup { number: 1, w: 64, h: 64, spring: 19, speed: 10, seats });
        let m = Mind { w: &w, p: 0, out: Vec::new(), stock: [0; 5], ai: 3, plan: PLANS[0], minute: 0, alive: 2 };
        let most = |n: [u8; 3]| (0..3).max_by_key(|t| n[*t]).unwrap();
        for t in 0..3 {
            let mut foe = [0; 3];
            foe[t] = 3;
            let n = m.answer([6; 3], 6, &[(foe, 4)], false).unwrap();
            // The types are melee, magic, ranged: each is beaten by the one two places on.
            assert_eq!(most(n), (t + 2) % 3, "{n:?} against {foe:?}");
        }
        assert_eq!(m.answer([6; 3], 6, &[], false), Some([2; 3]));
        assert_eq!(m.answer([6; 3], 6, &[([2; 3], 3)], false), Some([2; 3]));
        assert_eq!(m.answer([1, 0, 0], 3, &[], false), None);
    }
}
