//! How a computer player deals with other players: trade, alliances, and the rewind after a loss.

use super::*;

impl Mind<'_> {
    /// Asks for a rewind when the city has just lost its last city center (§15.4). It goes back
    /// to a moment before the attack; the army then waits at home for it.
    pub(super) fn rewind(&mut self) -> bool {
        let (w, p) = (self.w, self.p);
        let now = w.tick as i32;
        let stands = |k: BK| w.blds.values().any(|b| b.owner == p && b.kind == k && b.done && (k == BK::Center || b.works()));
        if stands(BK::Center) {
            if self.since(mind::CENTER, 5) {
                self.keep(mind::CENTER, now);
            }
            return false;
        }
        let last = self.kept(mind::CENTER);
        let done = self.kept(mind::REWINDS);
        if last == 0 || now - last > 40 * TPS || !stands(BK::TimeTower) {
            return false;
        }
        let safe = self.kept(mind::SAFE).min(last);
        let back = ((now - safe) / TPS + AI_BACK).clamp(30, 240);
        let n = back.min(self.stock[CRYSTALS]).min(self.rest);
        // Too short a rewind brings back a city that falls again.
        if n * 3 < back * 2 {
            return false;
        }
        // The player remembers after the rewind what it has seen before it.
        let until = now - n * TPS + (n + 60) * TPS;
        self.say(op::REWIND, alloc::vec![n, mind::GUARD as i32, until, mind::REWINDS as i32, done + 1]);
        true
    }

    /// Surrenders when nothing can bring the city back, so that nobody has to look for its last
    /// units: no worker and nothing that makes one, or no city center for some time and no army.
    pub(super) fn give_up(&mut self) -> bool {
        let (w, p) = (self.w, self.p);
        let me = &w.players[p as usize];
        if !me.landed {
            return false;
        }
        let hands = w.units.values().filter(|u| u.owner == p && u.kind == UK::Worker).count();
        let men: i32 = w.units.values().filter(|u| u.owner == p && u.kind == UK::Soldier).map(|u| u.soldiers()).sum();
        let center = w.blds.values().any(|b| b.owner == p && b.kind == BK::Center && b.done);
        // Training a worker takes food, and room among the people.
        let train = center && (me.stock[FOOD] >= WORKER_FOOD || me.stock[TIMBER] + me.stock[ROCK] >= 200 && self.done(BK::Market).is_some());
        let waits = me.countdown >= 0 && me.countdown < (COUNTDOWN - AI_HOPE * TPS) * 10;
        let builds = hands > 0 && self.count(BK::Center) > 0;
        let end = hands == 0 && !train && men < 12 || waits && !builds && self.minute >= 8 && men < 6;
        if end {
            self.out.push(Command {
                op: op::CHAT,
                a: alloc::vec![-1],
                text: "My city is lost. I surrender: well played.".into(),
            });
            self.say(op::SURRENDER, Vec::new());
        }
        end
    }

    /// The worth of goods at the prices of the nonplayer market, in thousandths; a crystal counts
    /// as much as 3 units of metal.
    fn worth(&self, g: &[i32; 5]) -> i64 {
        let m = &self.w.market;
        let price = |i: usize| m[i.min(METAL)].1 * 1000 / m[i.min(METAL)].0.max(1) * if i == CRYSTALS { 3 } else { 1 };
        (0..5).map(|i| i64::from(g[i]) * price(i)).sum()
    }

    /// How much of the worth of its goods the player asks for from another one, as a fraction.
    fn terms(&self, q: u8) -> (i64, i64) {
        match self.w.level(self.p, q) {
            2 => (3, 4),
            1 => (1, 1),
            _ => (5, 4),
        }
    }

    /// Answers offers of trade and of alliance, and makes offers of its own.
    pub(super) fn talk(&mut self) {
        let (w, p) = (self.w, self.p);
        let me = &w.players[p as usize];
        for o in w.offers.iter().filter(|o| o.to == p) {
            // The goods arrive later, so an enemy pays more and an ally less.
            let (n, d) = self.terms(o.from);
            let spare = (0..5).all(|i| {
                o.ask[i] == 0 || me.stock[i] - o.ask[i] >= if i == CRYSTALS { TIME_TOWER_CRYSTALS * 2 } else { 100 }
            });
            let good = spare && self.worth(&o.give) * d >= self.worth(&o.ask) * n;
            self.say(if good { op::ACCEPT } else { op::REFUSE }, alloc::vec![o.id as i32]);
        }
        if !(w.tick / 20).is_multiple_of(10) {
            return;
        }
        self.stances();
        // It offers what it has too much of to a player whose market it has seen.
        let s = &me.stock;
        let (Some(low), Some(high)) =
            ((0..4).min_by_key(|i| (s[*i], *i)), (0..4).max_by_key(|i| (s[*i], *i)))
        else {
            return;
        };
        if s[low] > 250 || s[high] < 700 || !self.since(mind::OFFER, 150) || self.done(BK::Market).is_none() {
            return;
        }
        let other = me
            .seen
            .values()
            .filter(|b| b.kind == BK::Market && b.done && b.owner != p && b.owner != NOBODY)
            .filter(|b| w.players[b.owner as usize].alive)
            .max_by_key(|b| (w.level(p, b.owner), b.cell));
        let Some(b) = other else { return };
        let mut give = [0; 5];
        let mut ask = [0; 5];
        give[high] = 250;
        // An enemy with the same terms takes an offer only below its worth.
        let (n, d) = self.terms(b.owner);
        let (n, d) = (n.min(d), n.max(d));
        let one = self.worth(&core::array::from_fn(|i| i32::from(i == low))).max(1);
        ask[low] = (self.worth(&give) * n / d / one).clamp(20, 250) as i32;
        let mut a = alloc::vec![i32::from(b.owner)];
        a.extend(give);
        a.extend(ask);
        self.say(op::OFFER, a);
        self.keep(mind::OFFER, w.tick as i32);
    }

    /// Peace and alliance: the player answers the level that another player chose toward it.
    /// It has allies only while at least as many enemies are left.
    fn stances(&mut self) {
        let (w, p) = (self.w, self.p);
        let me = &w.players[p as usize];
        let n = w.players.len().min(8) as u8;
        let mut allies = (0..n).filter(|q| *q != p && w.players[*q as usize].alive && me.stance[*q as usize] == 2).count() as i32;
        for q in (0..n).filter(|q| *q != p) {
            let x = &w.players[q as usize];
            if !x.alive {
                continue;
            }
            let (his, mine) = (x.stance[p as usize], me.stance[q as usize]);
            let foes = self.alive - 1 - allies;
            if his == 2 && mine < 2 && allies < 1 && foes >= 2 {
                self.say(op::STANCE, alloc::vec![i32::from(q), 2]);
                self.out.push(Command {
                    op: op::CHAT,
                    a: alloc::vec![i32::from(q)],
                    text: "I agree to the alliance. I come when your city is attacked.".into(),
                });
                allies += 1;
            } else if his == 1 && mine == 0 && foes >= 2 {
                self.say(op::STANCE, alloc::vec![i32::from(q), 1]);
            } else if his < mine && me.lower[q as usize].1 == 0 {
                self.say(op::STANCE, alloc::vec![i32::from(q), i32::from(his)]);
            } else if mine == 1 && foes <= 1 && me.lower[q as usize].1 == 0 {
                // The last enemy is no neutral player.
                self.say(op::STANCE, alloc::vec![i32::from(q), 0]);
            }
        }
    }
}
