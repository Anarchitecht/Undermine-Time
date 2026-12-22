//! The match server (GDD §19.3, §19.6): the library that holds the world state of a match, has
//! the rules of `crates/sim` evaluated, receives commands and hands each player its view.
//! The headless server program and the in-process server of `crates/godot-bridge` run this one
//! library (N-SERVER.001): a player on the same computer and a player on the network pass the
//! same messages, so there is one path through the code for both.

pub mod wire;

pub use protocol;
pub use sim;

use sim::game::cmd::Command;
use sim::game::play::Match;
use sim::game::view::{Reader, Viewer};
use sim::game::world::{BK, FOOD, METAL};
use sim::game::{Seat, Setup};
use std::io::{Read, Write};
use std::net::{TcpListener, TcpStream};
use std::sync::Arc;
use std::sync::atomic::{AtomicBool, Ordering};
use std::sync::mpsc::{Receiver, Sender, SyncSender, TrySendError, channel, sync_channel};
use std::thread;
use std::time::{Duration, Instant};
use wire::{Out, text};

/// Messages that wait for a client. A client that falls further behind gets a whole frame later.
const WAITING: usize = 256;
/// The longest message that a client may send, in bytes.
const LONGEST: usize = 1 << 20;
const TICK: Duration = Duration::from_millis(50);
/// Ticks of a replay that run in one tick of real time.
const REPLAY_RATE: u32 = 8;

/// Messages from a client to the server.
pub mod ask {
    /// Name of the player.
    pub const HELLO: u8 = 0;
    pub const COMMAND: u8 = 1;
    /// Number of the question, what is asked, numbers.
    pub const QUERY: u8 = 2;
    /// The first client starts the match.
    pub const START: u8 = 3;
    /// The first client asks for the state of the match as a file.
    pub const SAVE: u8 = 4;
    /// Ticks per tick of real time, for a player alone against computer players.
    pub const PACE: u8 = 5;
}

/// Messages from the server to a client.
pub mod tell {
    /// Seats: strength of the computer player, team, taken, name.
    pub const LOBBY: u8 = 0;
    pub const FRAME: u8 = 1;
    pub const ANSWER: u8 = 2;
    pub const WELCOME: u8 = 3;
    pub const SAVED: u8 = 4;
    pub const REFUSED: u8 = 5;
}

enum In {
    Join(u32, SyncSender<Vec<u8>>),
    Say(u32, Vec<u8>),
    Leave(u32),
}

/// One end of a connection: what a client sends and what it receives.
pub struct Link {
    pub to: LinkTo,
    pub from: Receiver<Vec<u8>>,
}

pub enum LinkTo {
    Here(u32, HostHandle),
    Net(Sender<Vec<u8>>),
}

impl Link {
    pub fn send(&self, m: Vec<u8>) {
        match &self.to {
            LinkTo::Here(id, h) => drop(h.tx.send(In::Say(*id, m))),
            LinkTo::Net(tx) => drop(tx.send(m)),
        }
    }
}

#[derive(Clone)]
pub struct HostHandle {
    tx: Sender<In>,
    stop: Arc<AtomicBool>,
}

/// A running server. It ends when the value is dropped.
pub struct Host {
    pub handle: HostHandle,
    thread: Option<thread::JoinHandle<()>>,
}

impl Drop for Host {
    fn drop(&mut self) {
        self.handle.stop.store(true, Ordering::Relaxed);
        if let Some(t) = self.thread.take() {
            drop(t.join());
        }
    }
}

struct Client {
    id: u32,
    out: SyncSender<Vec<u8>>,
    seat: Option<usize>,
    view: Option<Viewer>,
    events: Vec<(Vec<i32>, String)>,
}

/// What a saved match holds: the setup and every command with the update at which it arrived.
/// Equal commands give equal worlds, so running them again restores the match (§19.4).
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct Record {
    pub setup: Setup,
    pub updates: u32,
    pub log: Vec<(u32, u8, Command)>,
}

struct Server {
    rec: Record,
    m: Option<Match>,
    clients: Vec<Client>,
    pace: u32,
    turn: u32,
}

impl Host {
    /// Starts a server for a match. With a port it also accepts players over the network.
    /// `run` restores a saved match; otherwise the match starts when the first client asks.
    pub fn start(setup: Setup, port: Option<u16>, saved: Option<Record>) -> std::io::Result<Host> {
        let (tx, rx) = channel();
        let handle = HostHandle { tx, stop: Arc::new(AtomicBool::new(false)) };
        if let Some(p) = port {
            let l = TcpListener::bind(("0.0.0.0", p))?;
            l.set_nonblocking(true)?;
            let h = handle.clone();
            thread::spawn(move || listen(&l, &h));
        }
        let stop = handle.stop.clone();
        let thread = thread::spawn(move || {
            let fresh = saved.is_none();
            let rec = saved.unwrap_or(Record { setup, updates: 0, log: Vec::new() });
            let mut s = Server { rec, m: None, clients: Vec::new(), pace: 1, turn: 0 };
            if !fresh {
                s.restore();
            }
            s.run(&rx, &stop);
        });
        Ok(Host { handle, thread: Some(thread) })
    }

    /// Joins the match from the same program.
    pub fn join(&self) -> Link {
        self.handle.join(1)
    }
}

impl HostHandle {
    fn join(&self, id: u32) -> Link {
        let (tx, from) = sync_channel(WAITING);
        drop(self.tx.send(In::Join(id, tx)));
        Link { to: LinkTo::Here(id, self.clone()), from }
    }
}

/// Joins a match on another computer.
pub fn connect(address: &str) -> std::io::Result<Link> {
    use std::net::ToSocketAddrs;
    let a = address
        .to_socket_addrs()?
        .next()
        .ok_or_else(|| std::io::Error::other("the address is unknown"))?;
    let s = TcpStream::connect_timeout(&a, Duration::from_secs(5))?;
    s.set_nodelay(true)?;
    let (tx, rx) = channel::<Vec<u8>>();
    let (inn, from) = channel();
    let mut w = s.try_clone()?;
    thread::spawn(move || {
        while let Ok(m) = rx.recv() {
            if write(&mut w, &m).is_err() {
                break;
            }
        }
        drop(w.shutdown(std::net::Shutdown::Both));
    });
    let mut r = s;
    thread::spawn(move || {
        while let Ok(m) = read(&mut r, 1 << 26) {
            if inn.send(m).is_err() {
                break;
            }
        }
    });
    Ok(Link { to: LinkTo::Net(tx), from })
}

fn write(s: &mut TcpStream, m: &[u8]) -> std::io::Result<()> {
    s.write_all(&(m.len() as u32).to_le_bytes())?;
    s.write_all(m)
}

fn read(s: &mut TcpStream, longest: usize) -> std::io::Result<Vec<u8>> {
    let mut n = [0; 4];
    s.read_exact(&mut n)?;
    let n = u32::from_le_bytes(n) as usize;
    if n > longest {
        return Err(std::io::Error::other("the message is too long"));
    }
    let mut m = vec![0; n];
    s.read_exact(&mut m)?;
    Ok(m)
}

fn listen(l: &TcpListener, h: &HostHandle) {
    let mut id = 1;
    while !h.stop.load(Ordering::Relaxed) {
        let Ok((s, _)) = l.accept() else {
            thread::sleep(Duration::from_millis(50));
            continue;
        };
        id += 1;
        let ok = s.set_nonblocking(false).and_then(|()| s.set_nodelay(true));
        let Ok(mut w) = ok.and_then(|()| s.try_clone()) else { continue };
        drop(w.set_write_timeout(Some(Duration::from_secs(10))));
        let Link { from, .. } = h.join(id);
        thread::spawn(move || {
            while let Ok(m) = from.recv() {
                if write(&mut w, &m).is_err() {
                    break;
                }
            }
            drop(w.shutdown(std::net::Shutdown::Both));
        });
        let (h, mut r) = (h.clone(), s);
        thread::spawn(move || {
            while let Ok(m) = read(&mut r, LONGEST) {
                if h.tx.send(In::Say(id, m)).is_err() {
                    return;
                }
            }
            drop(h.tx.send(In::Leave(id)));
        });
    }
}

impl Server {
    fn run(&mut self, rx: &Receiver<In>, stop: &AtomicBool) {
        let mut next = Instant::now();
        while !stop.load(Ordering::Relaxed) {
            while let Ok(x) = rx.try_recv() {
                self.hear(x);
            }
            self.tick();
            next += TICK;
            let now = Instant::now();
            if next > now {
                thread::sleep(next - now);
            } else if now - next > TICK * 10 {
                // After a long stop the match goes on from now, without a burst of ticks.
                next = now;
            }
        }
    }

    /// Runs a saved match up to the moment at which it was saved.
    fn restore(&mut self) {
        let mut m = Match::new(&self.rec.setup);
        let mut log = self.rec.log.iter().peekable();
        for i in 0..self.rec.updates {
            while let Some((_, p, c)) = log.next_if(|x| x.0 <= i) {
                m.push(*p, c.clone());
            }
            m.update();
        }
        self.m = Some(m);
    }

    fn update(&mut self) {
        let Some(m) = &mut self.m else { return };
        m.update();
        self.rec.updates += 1;
        for c in &mut self.clients {
            if let Some(v) = &c.view {
                c.events.extend(v.events(m));
            }
        }
    }

    fn tick(&mut self) {
        let Some(m) = &self.m else { return };
        let n = if m.replay.is_some() { REPLAY_RATE } else { self.pace };
        for _ in 0..n {
            self.update();
        }
        self.turn += 1;
        if self.turn % 2 == 1 {
            return;
        }
        let Some(m) = &mut self.m else { return };
        for c in &mut self.clients {
            let Some(v) = &mut c.view else { continue };
            let f = v.frame(m);
            let mut o = Out::new(tell::FRAME);
            o.int(f.len() as i32);
            o.bytes(&f);
            o.int(c.events.len() as i32);
            for (n, t) in c.events.drain(..) {
                o.list(&n);
                o.text(&t);
            }
            if let Err(TrySendError::Full(_)) = c.out.try_send(o.0) {
                v.fresh = true;
            }
        }
    }

    fn lobby(&self) {
        let mut o = Out::new(tell::LOBBY);
        o.int(self.rec.setup.seats.len() as i32);
        for (i, s) in self.rec.setup.seats.iter().enumerate() {
            o.int(i32::from(s.ai));
            o.int(i32::from(s.team));
            o.int(i32::from(self.clients.iter().any(|c| c.seat == Some(i))));
            o.text(&s.name);
        }
        for c in &self.clients {
            drop(c.out.try_send(o.0.clone()));
        }
    }

    fn hear(&mut self, x: In) {
        match x {
            In::Join(id, out) => {
                self.clients.push(Client { id, out, seat: None, view: None, events: Vec::new() });
            }
            In::Leave(id) => {
                self.clients.retain(|c| c.id != id);
                self.lobby();
            }
            In::Say(id, m) => {
                if let Some(i) = self.clients.iter().position(|c| c.id == id) {
                    self.answer(i, &m);
                }
            }
        }
    }

    fn welcome(&mut self, i: usize) {
        let c = &mut self.clients[i];
        let (Some(s), true) = (c.seat, self.m.is_some()) else { return };
        c.view = Some(Viewer::new(s as u8));
        c.events.clear();
        let mut o = Out::new(tell::WELCOME);
        o.int(s as i32);
        o.int(self.rec.setup.number as i32);
        drop(c.out.try_send(o.0));
    }

    fn answer(&mut self, i: usize, m: &[u8]) {
        let mut r = Reader { b: m, i: 0 };
        let kind = r.byte();
        match kind {
            ask::HELLO => {
                let name: String = text(&mut r).chars().filter(|c| !c.is_control()).take(24).collect();
                let used = |s: &Server, k: usize| s.clients.iter().any(|c| c.seat == Some(k));
                let seats = &self.rec.setup.seats;
                // A player who lost the connection gets the seat back by its name.
                let free: Vec<usize> =
                    (0..seats.len()).filter(|k| seats[*k].ai == 0 && !used(self, *k)).collect();
                let k = free.iter().copied().find(|k| seats[*k].name == name).or(free.first().copied());
                let Some(k) = k.filter(|_| self.clients[i].seat.is_none()) else {
                    let o = Out::new(tell::REFUSED);
                    drop(self.clients[i].out.try_send(o.0));
                    return;
                };
                self.clients[i].seat = Some(k);
                if self.m.is_none() && !name.is_empty() {
                    self.rec.setup.seats[k].name = name;
                }
                self.lobby();
                self.welcome(i);
            }
            ask::START if self.clients[i].id == 1 && self.m.is_none() => {
                // A seat without a person goes to a computer player.
                for k in 0..self.rec.setup.seats.len() {
                    if self.rec.setup.seats[k].ai == 0 && !self.clients.iter().any(|c| c.seat == Some(k)) {
                        self.rec.setup.seats[k].ai = 2;
                    }
                }
                self.m = Some(Match::new(&self.rec.setup));
                (0..self.clients.len()).for_each(|i| self.welcome(i));
            }
            ask::COMMAND => {
                let c = wire::command(&mut r);
                if let (Some(s), Some(m)) = (self.clients[i].seat, &mut self.m)
                    && c.op < 200
                {
                    self.rec.log.push((self.rec.updates, s as u8, c.clone()));
                    m.push(s as u8, c);
                }
            }
            ask::QUERY => self.query(i, &mut r),
            ask::PACE if self.clients[i].id == 1 => {
                let people = self.rec.setup.seats.iter().filter(|s| s.ai == 0).count();
                self.pace = if people <= 1 { r.int().clamp(1, 64) as u32 } else { 1 };
            }
            ask::SAVE if self.clients[i].id == 1 && self.m.is_some() => {
                let mut o = Out::new(tell::SAVED);
                o.record(&self.rec);
                drop(self.clients[i].out.try_send(o.0));
            }
            _ => {}
        }
    }

    /// Questions about the rules that only the server can answer.
    fn query(&mut self, i: usize, r: &mut Reader) {
        let (Some(s), Some(m)) = (self.clients[i].seat, &self.m) else { return };
        let w = &m.world;
        let (id, what) = (r.int(), r.int());
        let a = wire::list(r);
        let g = |i: usize| a.get(i).copied().unwrap_or(-1);
        let mut o = Out::new(tell::ANSWER);
        o.int(id);
        match what {
            // Does a structure fit here? Kind, cell, turn, level or −1.
            0 => {
                let cell = u32::try_from(g(1)).ok().filter(|c| (*c as usize) < w.grid.len());
                let r = match (BK::of(g(0) as u8), cell) {
                    (Some(k), Some(c)) => {
                        w.check_place(s as u8, k, c, g(2).clamp(0, 5) as u8, (g(3) >= 0).then_some(g(3)))
                    }
                    _ => Err("There is no such place."),
                };
                match r {
                    Ok((cells, base)) => {
                        let mut v = vec![base];
                        v.extend(cells.iter().map(|c| *c as i32));
                        o.list(&v);
                        o.text("");
                    }
                    Err(e) => {
                        o.list(&[]);
                        o.text(e);
                    }
                }
            }
            // What a swap at the nonplayer market brings: give, amount, get.
            1 => {
                let ok = |v: i32| (FOOD as i32..=METAL as i32).contains(&v);
                let n = if ok(g(0)) && ok(g(2)) && g(0) != g(2) && g(1) > 0 {
                    w.quote(s as u8, g(0) as usize, g(1), g(2) as usize)
                } else {
                    0
                };
                o.list(&[n]);
                o.text("");
            }
            _ => return,
        }
        drop(self.clients[i].out.try_send(o.0));
    }
}

/// A match of one person against computer players.
pub fn against(name: &str, number: u32, size: i32, speed: i32, seats: &[(u8, u8)]) -> Setup {
    Setup {
        number,
        w: size,
        h: size,
        spring: 19,
        speed,
        seats: seats
            .iter()
            .enumerate()
            .map(|(i, (ai, team))| Seat {
                name: if i == 0 { name.into() } else { format!("Player {}", i + 1) },
                ai: *ai,
                team: *team,
            })
            .collect(),
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use sim::game::play::digest;

    fn wait(l: &Link, kind: u8) -> Vec<u8> {
        for _ in 0..200 {
            if let Ok(m) = l.from.recv_timeout(Duration::from_millis(100))
                && m[0] == kind
            {
                return m;
            }
        }
        panic!("no message of kind {kind}");
    }

    fn hello(name: &str) -> Vec<u8> {
        let mut o = Out::new(ask::HELLO);
        o.text(name);
        o.0
    }

    /// Two players, one on the network, get a seat, see the match start and receive frames.
    #[test]
    fn a_match_over_the_network() {
        let port = 24_917;
        let h = Host::start(against("A", 3, 64, 10, &[(0, 0), (0, 0), (1, 0)]), Some(port), None).unwrap();
        let a = h.join();
        a.send(hello("Ana"));
        wait(&a, tell::LOBBY);
        let b = connect(&format!("127.0.0.1:{port}")).unwrap();
        b.send(hello("Ben"));
        wait(&b, tell::LOBBY);
        let c = connect(&format!("127.0.0.1:{port}")).unwrap();
        c.send(hello("Cem"));
        wait(&c, tell::REFUSED);
        b.send(vec![ask::START]);
        a.send(vec![ask::START]);
        for (l, seat) in [(&a, 0), (&b, 1)] {
            let m = wait(l, tell::WELCOME);
            assert_eq!(Reader { b: &m, i: 1 }.int(), seat);
            wait(l, tell::FRAME);
        }
        // A message of random bytes does not stop the server.
        b.send(vec![ask::COMMAND, 255, 255, 255, 255, 255, 1, 7, 200]);
        b.send(vec![]);
        wait(&b, tell::FRAME);
    }

    /// §19.4: a saved match, run again, is the same match.
    #[test]
    fn a_saved_match_is_restored() {
        let setup = against("A", 2, 96, 10, &[(0, 0), (2, 0)]);
        let rec = Record { setup, updates: 0, log: Vec::new() };
        let mut s = Server { rec, m: None, clients: Vec::new(), pace: 1, turn: 0 };
        s.m = Some(Match::new(&s.rec.setup));
        for i in 0..6000u32 {
            if i % 50 == 0 {
                let c = Command { op: 21, a: vec![1], text: String::new() };
                s.rec.log.push((s.rec.updates, 0, c.clone()));
                s.m.as_mut().unwrap().push(0, c);
            }
            s.update();
        }
        let mut o = Out(Vec::new());
        o.record(&s.rec);
        let back = wire::record(&o.0).unwrap();
        assert_eq!(back, s.rec);
        let mut t = Server { rec: back, m: None, clients: Vec::new(), pace: 1, turn: 0 };
        t.restore();
        assert_eq!(digest(&t.m.unwrap().world), digest(&s.m.unwrap().world));
        assert!(wire::record(&o.0[..o.0.len() - 3]).is_none());
    }
}
