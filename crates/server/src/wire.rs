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
    /// A saved match, with a sum over its bytes at the end that shows damage.
    pub fn record(&mut self, r: &Record) {
        let from = self.0.len();
        let s = &r.setup;
        self.list(&[
            FORMAT,
            s.number as i32,
            s.w,
            s.h,
            s.spring,
            s.speed,
            r.updates as i32,
            r.digest as i32,
            (r.digest >> 32) as i32,
        ]);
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
        let h = sum(&self.0[from..]);
        self.bytes(&h.to_le_bytes());
    }
}

/// The number of the format of saved matches. Format 1 had no digest and no sum.
pub const FORMAT: i32 = 2;
/// Numbers that one command may hold.
pub const NUMBERS: usize = 1 << 14;
/// Updates that a saved match may hold: 24 hours.
const UPDATES: i32 = 24 * 3600 * 20;

fn sum(b: &[u8]) -> u64 {
    b.iter().fold(0xCBF2_9CE4_8422_2325, |h, x| (h ^ u64::from(*x)).wrapping_mul(0x100_0000_01B3))
}

/// Reads a list. A list that claims more numbers than bytes are left ends with the bytes.
pub fn list(r: &mut Reader) -> Vec<i32> {
    let n = r.int().max(0) as usize;
    (0..n.min(r.b.len().saturating_sub(r.i))).map(|_| r.int()).collect()
}

pub fn text(r: &mut Reader) -> String {
    let n = r.int().max(0) as usize;
    let end = r.i.saturating_add(n).min(r.b.len());
    let t = String::from_utf8_lossy(r.b.get(r.i..end).unwrap_or(&[])).into_owned();
    r.i = end.max(r.i);
    t
}

pub fn command(r: &mut Reader) -> Command {
    let op = u8::try_from(r.int()).unwrap_or(u8::MAX);
    Command { op, a: list(r), text: text(r) }
}

/// True if the reader has read exactly what the message holds.
pub fn whole(r: &Reader) -> bool {
    r.i == r.b.len()
}

/// Reads a saved match. Anything that a match could not have written is refused, because it
/// would make the match stop or run without end.
pub fn record(b: &[u8]) -> Result<Record, &'static str> {
    const BAD: &str = "This saved match is damaged and cannot be opened.";
    if b.is_empty() {
        return Err("This saved match is empty.");
    }
    let mut r = Reader { b, i: 0 };
    let h = list(&mut r);
    let (v, digest) = match h[..] {
        [1, number, w, h, spring, speed, updates] => ([number, w, h, spring, speed, updates], 0),
        [FORMAT, number, w, h, spring, speed, updates, lo, hi] => {
            let k = b.len().saturating_sub(8);
            if sum(&b[..k]).to_le_bytes() != b[k..] {
                return Err(BAD);
            }
            r.b = &b[..k];
            ([number, w, h, spring, speed, updates], u64::from(hi as u32) << 32 | u64::from(lo as u32))
        }
        [f, ..] if h.len() < 40 && (FORMAT + 1..1000).contains(&f) => {
            return Err("This match was saved by a newer version of the game.");
        }
        _ => return Err(BAD),
    };
    let [number, w, h, spring, speed, updates] = v;
    let n = r.int();
    let size = 40..=200;
    if !(2..=8).contains(&n) || !size.contains(&w) || !size.contains(&h) || !(0..=UPDATES).contains(&updates) {
        return Err(BAD);
    }
    let seats: Vec<Seat> = (0..n)
        .map(|_| Seat { ai: r.int().clamp(0, 3) as u8, team: r.int().clamp(0, 8) as u8, name: text(&mut r) })
        .collect();
    let k = r.int().max(0) as usize;
    let mut log = Vec::new();
    let mut last = 0;
    for _ in 0..k {
        let (t, p, c) = (r.int(), r.int(), command(&mut r));
        // Nothing can be read after the end, so a wrong count does not take long.
        if r.i > r.b.len() || t < last || t > updates || !(0..n).contains(&p) || c.op >= 200 {
            return Err(BAD);
        }
        last = t;
        log.push((t as u32, p as u8, c));
    }
    if !whole(&r) {
        return Err(BAD);
    }
    let setup = Setup { number: number as u32, w, h, spring: spring.clamp(1, 217), speed, seats };
    Ok(Record { setup, updates: updates as u32, digest, log })
}
