//! Markets: the nonplayer market, offers between players, carriers and embargoes (§8.8).

use super::path::{Go, Goal, Scratch};
use super::tune::*;
use super::world::*;
use alloc::vec::Vec;

impl World {
    fn embargo_factor(&self, p: u8) -> (i64, i64) {
        let (mut n, mut d) = (1, 1);
        for e in self.embargoes.iter().filter(|e| e.ends > self.tick) {
            if e.destroyer == p || e.allies >> p.min(7) & 1 == 1 && self.friends(p, e.destroyer) {
                n *= 3;
                d *= 2;
            }
        }
        (n, d)
    }

    pub fn has_discount(&self, p: u8) -> bool {
        self.embargoes.iter().any(|e| e.ends > self.tick && e.owner == p)
    }

    /// What `n` units of one resource bring in another at the nonplayer market.
    pub fn quote(&self, p: u8, give: usize, n: i32, get: usize) -> i32 {
        let (x, y) = self.market[give];
        let half = i64::from(self.players[p as usize].half[give].min(n));
        let sold = |k: i64| y * k / (x + k).max(1);
        let n = i64::from(n);
        // Goods bought at half price sell at half price.
        let mut v = sold(n) - sold(half) / 2;
        let (a, b) = self.embargo_factor(p);
        v = v * b / a;
        if self.has_discount(p) {
            v *= 2;
        }
        let (gx, gy) = self.market[get];
        (gx * v / (gy + v).max(1)) as i32
    }

    pub fn swap(&mut self, p: u8, give: usize, n: i32, get: usize) {
        let open = self.blds.values().any(|b| b.owner == p && b.kind == BK::Market && b.works());
        let n = n.min(self.players[p as usize].stock[give]);
        if !open || give == get || give > METAL || get > METAL || n <= 0 {
            return;
        }
        let room = self.players[p as usize].room[get] - self.players[p as usize].stock[get];
        let got = self.quote(p, give, n, get);
        if got > room {
            self.note(p, "Your stores have no room for that much.");
            return;
        }
        if got <= 0 {
            return;
        }
        let (x, y) = self.market[give];
        let v = y * i64::from(n) / (x + i64::from(n)).max(1);
        self.market[give] = (x + i64::from(n), y - v);
        let (gx, gy) = self.market[get];
        self.market[get] = ((gx - i64::from(got)).max(1), gy + v);
        let cheap = self.has_discount(p);
        let pl = &mut self.players[p as usize];
        pl.stock[give] -= n;
        pl.half[give] = (pl.half[give] - n).max(0);
        pl.stock[get] += got;
        if cheap {
            pl.half[get] += got;
        }
    }

    fn market_of(&self, p: u8) -> Option<u32> {
        self.blds.values().find(|b| b.owner == p && b.kind == BK::Market && b.works()).map(|b| b.id)
    }

    pub fn make_offer(&mut self, from: u8, to: u8, give: [i32; 5], ask: [i32; 5]) {
        let (Some(a), Some(b)) = (self.market_of(from), self.market_of(to)) else {
            self.note(from, "Both players need a market.");
            return;
        };
        let bad = |g: &[i32; 5]| g.iter().any(|x| *x < 0) || g.iter().sum::<i32>() > CARRIER_LOAD;
        if from == to || bad(&give) || bad(&ask) {
            self.note(from, "A carrier holds at most 500 units.");
            return;
        }
        let locked = self.embargoes.iter().any(|e| {
            e.ends > self.tick
                && (e.owner == from && e.destroyer == to || e.owner == to && e.destroyer == from)
        });
        if locked {
            self.note(from, "A trade embargo forbids this deal.");
            return;
        }
        self.offers.retain(|o| o.from != from || o.to != to);
        let id = self.id();
        let ends = self.tick + OFFER_T;
        self.offers.push(Offer { id, from, to, market: a, other: b, give, ask, ends });
        self.note(to, "A player offers you a trade. Open your market to answer.");
    }

    pub fn accept(&mut self, p: u8, id: u32) {
        let Some(i) = self.offers.iter().position(|o| o.id == id && o.to == p) else { return };
        let o = self.offers.remove(i);
        let holds = |p: u8, g: &[i32; 5]| (0..5).all(|i| self.players[p as usize].stock[i] >= g[i]);
        if !holds(o.from, &o.give) || !holds(o.to, &o.ask) {
            self.note(p, "One side does not hold its goods.");
            return;
        }
        let gate = |who: u8, market: u32| {
            let b = self.blds.get(&market).filter(|b| b.owner == who && b.works())?;
            self.door(b, who)
        };
        let (Some(a), Some(b)) = (gate(o.from, o.market), gate(o.to, o.other)) else {
            self.note(o.from, "A market of the deal no longer works.");
            self.note(o.to, "A market of the deal no longer works.");
            return;
        };
        let mut pair = [0; 2];
        for (k, (who, goods, market, at)) in
            [(o.from, o.give, o.market, a), (o.to, o.ask, o.other, b)].into_iter().enumerate()
        {
            for i in 0..5 {
                self.players[who as usize].stock[i] -= goods[i];
            }
            self.empty_towers(who, goods[CRYSTALS]);
            let (c, f) = split(at);
            let u = self.new_unit(who, UK::Carrier, [0; 3], c, f);
            let x = self.units.get_mut(&u).unwrap();
            x.goods = goods;
            x.deal = o.id;
            x.order = Order::Trade(market);
            pair[k] = u;
        }
        self.deals.insert(o.id, pair);
    }

    pub fn carrier(&mut self, s: &mut Scratch, id: u32) {
        let u = &self.units[&id];
        let Order::Trade(market) = u.order else {
            self.units.get_mut(&id).unwrap().hp = 0;
            return;
        };
        let pair = self.deals.get(&u.deal).copied().unwrap_or([0; 2]);
        let other = if pair[0] == id { pair[1] } else { pair[0] };
        if !u.swapped
            && let Some(o) = self.units.get(&other)
        {
            let c = o.cell;
            if self.grid.dist(c, u.cell) <= 1 {
                let (a, b) = (u.goods, o.goods);
                for (i, g) in [(id, b), (other, a)] {
                    let x = self.units.get_mut(&i).unwrap();
                    x.goods = g;
                    x.swapped = true;
                    x.path.clear();
                    x.path_to = 0;
                }
                return;
            }
            // The goal moves: plan again every 2 seconds.
            if (self.tick + id).is_multiple_of(40) {
                self.units.get_mut(&id).unwrap().path_to = 0;
            }
            let u = &self.units[&id];
            if u.path_to != 0 || u.next.is_some() || self.go(s, id, Goal::Within(c, 1)) != Go::No {
                self.advance(s, id);
                return;
            }
        }
        let home = if self.blds.contains_key(&market) { Some(market) } else { self.market_of(self.units[&id].owner) };
        let Some(m) = home else { return };
        if self.go(s, id, Goal::Beside(m)) == Go::There {
            let u = self.units.remove(&id).unwrap();
            let p = &mut self.players[u.owner as usize];
            for i in 0..4 {
                p.stock[i] += u.goods[i];
            }
            self.store_crystals(u.owner, u.goods[CRYSTALS]);
            self.note(u.owner, "A trade carrier has come home.");
        }
    }

    /// A destroyed carrier brings an embargo against its destroyer (card HX34-EMBARGO).
    pub fn carrier_lost(&mut self, u: &Unit) {
        let d = u.last_hit;
        if d == NOBODY || u.owner == NOBODY || d == u.owner || u.goods.iter().all(|g| *g == 0) {
            return;
        }
        let allies: Vec<u8> =
            (0..self.players.len() as u8).filter(|p| *p != d && self.friends(*p, d)).collect();
        let mask = allies.iter().fold(0u8, |m, p| m | 1 << p.min(&7));
        let ends = self.tick + EMBARGO_T;
        self.embargoes.push(Embargo { owner: u.owner, destroyer: d, allies: mask, ends });
        let (a, b) = (self.players[u.owner as usize].name.clone(), self.players[d as usize].name.clone());
        self.note(NOBODY, &alloc::format!("{b} destroyed a carrier of {a}: a trade embargo holds for 5 minutes."));
    }

    /// Buys what saboteurs gathered, at the market price without slippage (§12.2).
    pub fn buy_black(&mut self, p: u8, pay: usize, get: usize, n: i32) {
        let n = n.min(self.players[p as usize].black[get]);
        if n <= 0 || pay == get || pay > METAL || get > METAL {
            return;
        }
        let price = |i: usize| (self.market[i].1, self.market[i].0);
        let (a, b) = (price(get), price(pay));
        let cost = (i64::from(n) * a.0 * b.1 / (a.1 * b.0).max(1)) as i32 + 1;
        let x = &mut self.players[p as usize];
        if x.stock[pay] >= cost {
            x.stock[pay] -= cost;
            x.black[get] -= n;
            x.stock[get] += n;
        }
    }
}
