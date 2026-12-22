//! The bytes of the messages. Whole numbers are written in groups of 7 bits (as in the frames
//! of `sim::game::view`), a list as its length and its numbers, a text as its length in bytes
//! and its UTF-8 bytes.

use super::Record;
use sim::game::cmd::Command;
use sim::game::view::Reader;
use sim::game::{Seat, Setup};

pub struct Out(pub Vec<u8>);

impl Out {
    pub fn new(kind: u8) -> Out {
        Out(vec![kind])
    }
    pub fn int(&mut self, v: i32) {
        let mut z = ((v << 1) ^ (v >> 31)) as u32;
        while z >= 0x80 {
            self.0.push(z as u8 | 0x80);
            z >>= 7;
        }
        self.0.push(z as u8);
    }
    pub fn bytes(&mut self, b: &[u8]) {
        self.0.extend_from_slice(b);
    }
    pub fn list(&mut self, v: &[i32]) {
        self.int(v.len() as i32);
        v.iter().for_each(|x| self.int(*x));
    }
    pub fn text(&mut self, t: &str) {
        self.int(t.len() as i32);
        self.bytes(t.as_bytes());
    }
    pub fn command(&mut self, c: &Command) {
        self.int(i32::from(c.op));
        self.list(&c.a);
        self.text(&c.text);
    }
    pub fn record(&mut self, r: &Record) {
        let s = &r.setup;
        self.list(&[FORMAT, s.number as i32, s.w, s.h, s.spring, s.speed, r.updates as i32]);
        self.int(s.seats.len() as i32);
        for x in &s.seats {
            self.int(i32::from(x.ai));
            self.int(i32::from(x.team));
            self.text(&x.name);
        }
        self.int(r.log.len() as i32);
        for (t, p, c) in &r.log {
            self.int(*t as i32);
            self.int(i32::from(*p));
            self.command(c);
        }
    }
}

/// The number of the format of saved matches. It goes up when a change of the rules makes an
/// old record give another match.
pub const FORMAT: i32 = 1;

pub fn list(r: &mut Reader) -> Vec<i32> {
    let n = r.int().max(0) as usize;
    (0..n.min(r.b.len())).map(|_| r.int()).collect()
}

pub fn text(r: &mut Reader) -> String {
    let n = r.int().max(0) as usize;
    let end = r.i.saturating_add(n).min(r.b.len());
    let t = String::from_utf8_lossy(r.b.get(r.i..end).unwrap_or(&[])).into_owned();
    r.i = end.max(r.i);
    t
}

pub fn command(r: &mut Reader) -> Command {
    Command { op: r.int() as u8, a: list(r), text: text(r) }
}

pub fn record(b: &[u8]) -> Option<Record> {
    let mut r = Reader { b, i: 0 };
    let h = list(&mut r);
    let [FORMAT, number, w, h, spring, speed, updates] = h[..] else { return None };
    let n = r.int();
    let seats: Vec<Seat> = (0..n.clamp(0, 8))
        .map(|_| Seat { ai: r.int().clamp(0, 3) as u8, team: r.int() as u8, name: text(&mut r) })
        .collect();
    let k = r.int().max(0) as usize;
    let log =
        (0..k.min(b.len())).map(|_| (r.int() as u32, r.int() as u8, command(&mut r))).collect();
    let setup = Setup { number: number as u32, w, h, spring, speed, seats };
    (r.i == b.len() && setup.seats.len() >= 2).then_some(Record { setup, updates: updates as u32, log })
}
