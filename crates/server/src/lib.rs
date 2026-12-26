//! The match server (GDD §19.3, §19.6): the library that holds the world state of a match, has
//! the rules of `crates/sim` evaluated, receives commands and hands each player its view.
//! The headless server program and the in-process server of `crates/godot-bridge` run this one
//! library (N-SERVER.001): a player on the same computer and a player on the network pass the
//! same messages, so there is one path through the code for both.

pub mod lan;
mod net;
mod stats;
pub mod store;
pub mod wire;

pub use net::connect;
pub use protocol;
pub use sim;

use sim::game::cmd::{Command, op};
use sim::game::play::{Match, digest};
use sim::game::view::{Reader, Viewer};
use sim::game::world::{BK, FOOD, METAL};
use sim::game::{Seat, Setup};
use std::collections::hash_map::RandomState;
use std::hash::BuildHasher;
use std::net::TcpListener;
use std::sync::atomic::{AtomicBool, AtomicUsize, Ordering};
use std::sync::mpsc::{Receiver, Sender, SyncSender, TrySendError, channel, sync_channel};
use std::sync::{Arc, Mutex};
use std::thread;
use std::time::{Duration, Instant};
use store::Store;
use wire::{Out, text};

/// The number of this version of the rules and messages, computed by `build.rs`.
pub const VERSION: i32 = {
    let (b, mut i, mut v) = (env!("UT_VERSION").as_bytes(), 0, 0i32);
    while i < b.len() {
        v = v * 10 + (b[i] - b'0') as i32;
        i += 1;
    }
    v
};

/// Messages that wait for a client. A client that falls further behind gets a whole frame later.
const WAITING: usize = 96;
const TICK: Duration = Duration::from_millis(50);
/// Ticks of a rewind that run in one tick of real time.
const REWIND_RATE: u32 = 8;
/// Time in one tick of real time in which a saved match is computed.
const CATCH_UP: Duration = Duration::from_millis(45);
/// Automatic saves are this far apart.
const SAVE_EVERY: Duration = Duration::from_secs(180);
/// A connection has this time to say who it is.
const HELLO_T: Duration = Duration::from_secs(10);
/// A program that runs sends something every 3 s. After this time without a message the player may
/// come back over a new connection.
const SILENT: Duration = Duration::from_millis(4500);
/// Commands and questions of one client: how many at once, and how many more in each tick.
const BURST: u32 = 300;
const REFILL: u32 = 8;

/// Messages from a client to the server.
pub mod ask {
    /// Version, name of the player, key of the program of the player.
    pub const HELLO: u8 = 0;
    pub const COMMAND: u8 = 1;
    /// Number of the question, what is asked, numbers.
    pub const QUERY: u8 = 2;
    /// The first client starts the match.
    pub const START: u8 = 3;
    /// The first client asks for the state of the match as a file.
    pub const SAVE: u8 = 4;
    /// Ticks per tick of real time, for a player alone against computer players or a recording.
    pub const PACE: u8 = 5;
    /// A text for everybody, before the match starts.
    pub const TALK: u8 = 6;
    /// The player is ready (1) or not (0).
    pub const READY: u8 = 7;
    /// Take another seat before the start; watch another player in a recording.
    pub const SEAT: u8 = 8;
    /// The first client changes a seat before the start: seat, 1 for the computer player or
    /// 0, team. Every player changes the team of the own seat the same way.
    pub const SET: u8 = 9;
    /// The first client sends the player of a seat away before the start.
    pub const KICK: u8 = 10;
    /// Go to an update of a recording.
    pub const GOTO: u8 = 11;
}

/// Messages from the server to a client.
pub mod tell {
    /// Map number, size, speed, started, seat of the client or −1, seat of the first client or
    /// −1, seats: 1 for the computer player, team, taken, ready, name.
    pub const LOBBY: u8 = 0;
    pub const FRAME: u8 = 1;
    pub const ANSWER: u8 = 2;
    pub const WELCOME: u8 = 3;
    pub const SAVED: u8 = 4;
    /// The client gets no seat: why.
    pub const REFUSED: u8 = 5;
    /// The connection ends: why.
    pub const CLOSED: u8 = 6;
    /// A text before the start of the match: who, text.
    pub const TALK: u8 = 7;
    /// A saved match is computed: percent.
    pub const LOADING: u8 = 8;
    /// A recording: update, number of updates, pace, seat that is watched.
    pub const RECORDING: u8 = 9;
}

pub(crate) enum In {
    Join(u32, SyncSender<Vec<u8>>),
    /// A message, and the count of messages of that connection that wait.
    Say(u32, Vec<u8>, Option<Arc<AtomicUsize>>),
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
            LinkTo::Here(id, h) => drop(h.tx.send(In::Say(*id, m, None))),
            LinkTo::Net(tx) => drop(tx.send(m)),
        }
    }
}

#[derive(Clone)]
pub struct HostHandle {
    pub(crate) tx: Sender<In>,
    pub(crate) stop: Arc<AtomicBool>,
}

/// A running server. It ends when the value is dropped.
pub struct Host {
    pub handle: HostHandle,
    thread: Option<thread::JoinHandle<()>>,
    /// Connections whose last messages are still being sent.
    writers: Arc<AtomicUsize>,
}

impl Drop for Host {
    fn drop(&mut self) {
        self.handle.stop.store(true, Ordering::Relaxed);
        if let Some(t) = self.thread.take() {
            drop(t.join());
        }
        // The players still get the message that the match was closed.
        let start = Instant::now();
        while self.writers.load(Ordering::Relaxed) > 0 && start.elapsed() < Duration::from_millis(500) {
            thread::sleep(Duration::from_millis(5));
        }
    }
}

/// How a server starts.
#[derive(Default)]
pub struct Options {
    /// The TCP port for players on the network, and the UDP port that answers those who look for
    /// open matches.
    pub port: Option<u16>,
    /// The match goes on from here.
    pub saved: Option<Record>,
    /// The saved match is shown from its start and does not go on.
    pub watch: bool,
    /// Where automatic saves go.
    pub store: Option<Store>,
    /// A practice match on this computer: its client may prepare the world. It is not saved by
    /// itself.
    pub practice: bool,
}

struct Client {
    id: u32,
    out: SyncSender<Vec<u8>>,
    seat: Option<usize>,
    view: Option<Viewer>,
    events: Vec<(Vec<i32>, String)>,
    ready: bool,
    name: String,
    key: String,
    since: Instant,
    /// When the last message arrived, also an empty one.
    heard: Instant,
    /// Messages that the client may still send now, and messages that were too many or wrong.
    left: u32,
    bad: u32,
    /// Turns without a frame, because the client does not take them.
    skip: u32,
}

/// What a saved match holds: the setup and every command with the update at which it arrived.
/// Equal commands give equal worlds, so running them again restores the match (§19.4).
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct Record {
    pub setup: Setup,
    pub updates: u32,
    /// The digest of the world at the last update, or 0 if it was not recorded.
    pub digest: u64,
    pub log: Vec<(u32, u8, Command)>,
}

impl Record {
    pub fn new(setup: Setup) -> Record {
        Record { setup, updates: 0, digest: 0, log: Vec::new() }
    }
}

struct Server {
    rec: Record,
    m: Option<Match>,
    /// Updates that `m` has run, and entries of the log that it has taken in.
    at: u32,
    taken: usize,
    /// The update up to which the match is computed without being shown.
    goal: u32,
    watch: bool,
    /// The match runs; before that its players gather.
    started: bool,
    clients: Vec<Client>,
    pace: u32,
    turn: u32,
    /// A key of each seat, by which a player who comes back is known.
    keys: Vec<String>,
    store: Option<Store>,
    saved_at: Instant,
    over: bool,
    practice: bool,
    about: Arc<Mutex<lan::Open>>,
    stats: stats::Stats,
}

impl Host {
    /// Starts a server for a match. With a port it also accepts players over the network.
    /// The match starts when the first client asks; a saved match of one person at once.
    pub fn start(setup: Setup, o: Options) -> std::io::Result<Host> {
        let (tx, rx) = channel();
        let handle = HostHandle { tx, stop: Arc::new(AtomicBool::new(false)) };
        let writers = Arc::new(AtomicUsize::new(0));
        let about = Arc::new(Mutex::new(lan::Open::default()));
        if let Some(p) = o.port {
            let l = TcpListener::bind(("0.0.0.0", p)).map_err(|e| match e.kind() {
                std::io::ErrorKind::AddrInUse => std::io::Error::other(format!(
                    "another match is already open on this computer (port {p} is in use)"
                )),
                _ => e,
            })?;
            l.set_nonblocking(true)?;
            let (h, w) = (handle.clone(), writers.clone());
            thread::spawn(move || net::listen(&l, &h, &w));
            lan::serve(p, about.clone(), handle.stop.clone());
        }
        let stop = handle.stop.clone();
        let port = o.port.unwrap_or(0);
        let thread = thread::spawn(move || {
            let mut s = Server::new(setup, o);
            s.about = about;
            if let Ok(mut a) = s.about.lock() {
                a.port = port;
                a.id = RandomState::new().hash_one(port) as i32;
            }
            s.tell_about();
            s.run(&rx, &stop);
        });
        Ok(Host { handle, thread: Some(thread), writers })
    }

    /// Joins the match from the same program.
    pub fn join(&self) -> Link {
        self.handle.join(1)
    }
}

impl HostHandle {
    pub(crate) fn join(&self, id: u32) -> Link {
        let (tx, from) = sync_channel(WAITING);
        drop(self.tx.send(In::Join(id, tx)));
        Link { to: LinkTo::Here(id, self.clone()), from }
    }
}

fn message(kind: u8, t: &str) -> Vec<u8> {
    let mut o = Out::new(kind);
    o.text(t);
    o.0
}

/// A text of a player without control characters.
fn clean(t: &str, most: usize) -> String {
    t.chars().filter(|c| !c.is_control()).take(most).collect::<String>().trim().to_string()
}

impl Server {
    fn new(setup: Setup, o: Options) -> Server {
        let loaded = o.saved.is_some();
        let rec = o.saved.unwrap_or_else(|| Record::new(setup));
        let people = rec.setup.seats.iter().filter(|s| s.ai == 0).count();
        let mut s = Server {
            m: loaded.then(|| Match::new(&rec.setup)),
            at: 0,
            taken: 0,
            goal: if loaded && !o.watch { rec.updates } else { 0 },
            watch: loaded && o.watch,
            // With several people a saved match waits until they are back.
            started: loaded && (o.watch || people <= 1 || o.port.is_none()),
            clients: Vec::new(),
            pace: 1,
            turn: 0,
            keys: vec![String::new(); rec.setup.seats.len()],
            store: o.store.filter(|_| !o.watch && !o.practice),
            practice: o.practice && o.port.is_none(),
            saved_at: Instant::now(),
            over: false,
            about: Arc::default(),
            stats: stats::Stats::default(),
            rec,
        };
        s.tell_about();
        s
    }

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
        // What was played since the last automatic save is kept.
        if self.at > 0 && self.saved_at.elapsed() > Duration::from_secs(20) {
            self.keep();
        }
        let m = message(tell::CLOSED, "The host closed the match.");
        for c in self.clients.iter().filter(|c| c.id != 1) {
            drop(c.out.try_send(m.clone()));
        }
    }

    /// True while a saved match is computed up to the moment that was asked for.
    fn loading(&self) -> bool {
        self.m.is_some() && self.at < self.goal
    }

    /// Writes an automatic save.
    fn keep(&mut self) {
        self.saved_at = Instant::now();
        if self.loading() || self.watch || self.over || !self.started {
            return;
        }
        self.write(store::AUTOMATIC, store::KEEP);
    }

    fn write(&mut self, end: &str, most: usize) {
        let Some(s) = self.store.clone() else { return };
        let b = self.file();
        if let Err(e) = s.keep(&b, self.rec.setup.number, end, most) {
            let t = format!("The automatic save failed: {e}");
            self.note(&t);
            // The next saves would fail the same way.
            self.store = None;
        }
    }

    /// The match as a file.
    fn file(&mut self) -> Vec<u8> {
        self.rec.digest = self.m.as_ref().map_or(0, |m| digest(&m.world));
        let mut o = Out(Vec::new());
        o.record(&self.rec);
        o.0
    }

    /// A line for the first client among the reports of the match.
    fn note(&mut self, t: &str) {
        if let Some(c) = self.clients.iter_mut().find(|c| c.id == 1) {
            c.events.push((vec![0], t.into()));
        }
    }

    /// One update. A saved match takes its commands from the log.
    fn update(&mut self, show: bool) {
        let Some(m) = &mut self.m else { return };
        while let Some((_, p, c)) = self.rec.log.get(self.taken).filter(|x| x.0 <= self.at) {
            m.push(*p, c.clone());
            self.taken += 1;
        }
        m.update();
        self.stats.take(m);
        self.at += 1;
        if !self.watch && self.at > self.goal {
            self.rec.updates = self.at;
        }
        if show {
            for c in &mut self.clients {
                if let Some(v) = &c.view {
                    c.events.extend(v.events(m));
                }
            }
        }
    }

    /// Computes a saved match for the time of one tick, up to the update that was asked for.
    fn catch_up(&mut self) {
        let start = Instant::now();
        while self.at < self.goal && start.elapsed() < CATCH_UP {
            self.update(false);
        }
        self.turn += 1;
        if self.turn.is_multiple_of(4) || !self.loading() {
            let mut o = Out::new(tell::LOADING);
            o.int((u64::from(self.at) * 100 / u64::from(self.goal.max(1))) as i32);
            for i in (0..self.clients.len()).rev() {
                self.tell(i, o.0.clone());
            }
        }
        if self.loading() {
            return;
        }
        self.saved_at = Instant::now();
        if !self.watch && self.m.as_ref().is_some_and(|m| m.world.over) {
            // The match ended before it was saved: it has its file.
            self.over = true;
            self.tell_about();
        }
        if self.started {
            (0..self.clients.len()).rev().for_each(|i| self.welcome(i));
        }
        let now = self.m.as_ref().map_or(0, |m| digest(&m.world));
        if !self.watch && self.rec.digest != 0 && self.rec.digest != now {
            self.note("The rules have changed since this match was saved: it does not stand exactly as you left it.");
        }
    }

    fn tick(&mut self) {
        for c in &mut self.clients {
            c.left = (c.left + REFILL).min(BURST);
        }
        for i in (0..self.clients.len()).rev() {
            let c = &self.clients[i];
            if c.seat.is_none() && c.id != 1 && c.since.elapsed() > HELLO_T {
                self.dismiss(i, "The program did not say who it is.");
            }
        }
        if self.loading() {
            return self.catch_up();
        }
        if !self.started {
            return;
        }
        let Some(m) = &self.m else { return };
        let n = if m.replay.is_some() { self.pace.min(1) * REWIND_RATE.max(self.pace) } else { self.pace };
        let start = Instant::now();
        for _ in 0..n {
            if self.watch && self.at >= self.rec.updates {
                self.pace = 0;
                break;
            }
            self.update(true);
            // A pace that the computer cannot keep must not hold up the messages.
            if start.elapsed() > TICK * 2 {
                break;
            }
        }
        if !self.over && self.m.as_ref().is_some_and(|m| m.world.over) {
            // The last update of a recording is the end of the match.
            if !self.watch {
                self.write(store::FINISHED, store::KEEP_FINISHED);
            }
            self.over = true;
            self.tell_about();
        }
        if self.saved_at.elapsed() >= SAVE_EVERY {
            self.keep();
        }
        self.turn += 1;
        if self.turn % 2 == 1 {
            return;
        }
        if self.watch && self.turn.is_multiple_of(4) {
            self.tell_recording();
        }
        let Some(m) = &mut self.m else { return };
        for c in &mut self.clients {
            let Some(v) = &mut c.view else { continue };
            if c.skip > 0 {
                c.skip -= 1;
                c.events.clear();
                continue;
            }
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
                c.skip = 10;
            }
        }
        // The list of changed cells of a player without a client would grow without end.
        for (p, d) in m.scratch.dirty.iter_mut().enumerate() {
            if !self.clients.iter().any(|c| c.view.is_some() && c.seat == Some(p)) {
                d.clear();
            }
        }
    }

    /// Sends a message that must arrive. A client that has not taken anything for so long that
    /// its queue is full is sent away.
    fn tell(&mut self, i: usize, m: Vec<u8>) {
        if let Err(TrySendError::Full(_)) = self.clients[i].out.try_send(m)
            && self.clients[i].id != 1
        {
            self.dismiss(i, "");
        }
    }

    /// Ends a connection and says why.
    fn dismiss(&mut self, i: usize, why: &str) {
        let c = self.clients.remove(i);
        drop(c.out.try_send(message(tell::CLOSED, why)));
        if c.seat.is_some() {
            self.lobby();
        }
    }

    fn lobby(&mut self) {
        self.tell_about();
        let s = &self.rec.setup;
        let of = |k: usize| self.clients.iter().find(|c| c.seat == Some(k));
        let host = self.clients.iter().find(|c| c.id == 1).and_then(|c| c.seat);
        let code = |x: Option<usize>| x.map_or(-1, |x| x as i32);
        let all: Vec<Vec<u8>> = self
            .clients
            .iter()
            .map(|c| {
                let mut o = Out::new(tell::LOBBY);
                for v in [s.number as i32, s.w, s.speed, i32::from(self.started), code(c.seat), code(host)] {
                    o.int(v);
                }
                o.int(s.seats.len() as i32);
                for (k, x) in s.seats.iter().enumerate() {
                    o.int(i32::from(sim::game::played_by(x.ai)));
                    o.int(i32::from(x.team));
                    o.int(i32::from(of(k).is_some()));
                    o.int(i32::from(of(k).is_some_and(|c| c.ready)));
                    o.text(&x.name);
                }
                o.0
            })
            .collect();
        // Not `tell`: a client that is sent away here would start another round.
        for (c, m) in self.clients.iter().zip(all) {
            drop(c.out.try_send(m));
        }
    }

    /// What those who look for a match on the own network are told.
    fn tell_about(&mut self) {
        let s = &self.rec.setup;
        let used = |k: usize| self.clients.iter().any(|c| c.seat == Some(k));
        if let Ok(mut a) = self.about.lock() {
            a.version = VERSION;
            a.host = self.clients.iter().find(|c| c.id == 1 && !c.name.is_empty()).map_or("Server".into(), |c| c.name.clone());
            a.started = self.started;
            a.seats = s.seats.len() as i32;
            a.free = if self.over {
                0
            } else {
                (0..s.seats.len()).filter(|k| s.seats[*k].ai == 0 && !used(*k)).count() as i32
            };
            (a.number, a.size, a.speed) = (s.number as i32, s.w, s.speed);
        }
    }

    fn tell_recording(&mut self) {
        for i in (0..self.clients.len()).rev() {
            let mut o = Out::new(tell::RECORDING);
            let seat = self.clients[i].seat.map_or(-1, |s| s as i32);
            for v in [self.at as i32, self.rec.updates as i32, self.pace as i32, seat] {
                o.int(v);
            }
            self.tell(i, o.0);
        }
    }

    fn hear(&mut self, x: In) {
        match x {
            In::Join(id, out) => {
                self.clients.push(Client {
                    id,
                    out,
                    seat: None,
                    view: None,
                    events: Vec::new(),
                    ready: false,
                    name: String::new(),
                    key: String::new(),
                    since: Instant::now(),
                    heard: Instant::now(),
                    left: BURST,
                    bad: 0,
                    skip: 0,
                });
            }
            In::Leave(id) => {
                let Some(i) = self.clients.iter().position(|c| c.id == id) else { return };
                let c = self.clients.remove(i);
                if c.seat.is_some() {
                    let t = format!("{} has left.", c.name);
                    self.report(&t);
                    self.lobby();
                }
            }
            In::Say(id, m, n) => {
                if let Some(n) = n {
                    n.fetch_sub(1, Ordering::Relaxed);
                }
                let Some(i) = self.clients.iter().position(|c| c.id == id) else { return };
                let c = &mut self.clients[i];
                c.heard = Instant::now();
                if m.is_empty() {
                    // It only says that the client still runs.
                } else if c.left == 0 {
                    c.bad += 1;
                } else {
                    // A long message is as much work as several short ones.
                    c.left = c.left.saturating_sub(1 + m.len() as u32 / 512);
                    let known = m.first().is_some_and(|k| *k <= ask::GOTO);
                    c.bad += u32::from(!known);
                    if known {
                        self.answer(i, &m);
                    }
                }
                // Sending too much or nonsense ends a connection, but never the host's own.
                if let Some(i) = self.clients.iter().position(|c| c.id == id && id != 1 && c.bad > 1000) {
                    self.dismiss(i, "The program sent too many messages.");
                }
            }
        }
    }

    /// Tells every player that somebody came or left.
    fn report(&mut self, t: &str) {
        if self.started {
            self.clients.iter_mut().for_each(|c| c.events.push((vec![0], t.into())));
        } else {
            self.talk("", t);
        }
    }

    fn talk(&mut self, who: &str, t: &str) {
        let mut o = Out::new(tell::TALK);
        o.text(who);
        o.text(t);
        // Not `tell`: many messages of one player must not send the others away.
        for c in &self.clients {
            drop(c.out.try_send(o.0.clone()));
        }
    }

    fn welcome(&mut self, i: usize) {
        if !self.started || self.m.is_none() || self.loading() {
            return;
        }
        let c = &mut self.clients[i];
        let Some(s) = c.seat else { return };
        c.view = Some(Viewer::new(s as u8));
        c.skip = 0;
        let mut o = Out::new(tell::WELCOME);
        o.int(s as i32);
        o.int(self.rec.setup.number as i32);
        self.tell(i, o.0);
    }

    fn hello(&mut self, mut i: usize, r: &mut Reader) {
        let (version, name, key) = (r.int(), clean(&text(r), 24), clean(&text(r), 40));
        if self.clients[i].seat.is_some() {
            return;
        }
        let refuse = |s: &mut Server, i: usize, why: &str| {
            let c = s.clients.remove(i);
            drop(c.out.try_send(message(tell::REFUSED, why)));
        };
        if version != VERSION {
            return refuse(self, i, "The host plays another version of the game. Both need the same version.");
        }
        // A connection that broke without an end holds the seat until it is given up. The player
        // who comes back does not wait for that.
        if self.started && !key.is_empty() {
            let same = |c: &Client| c.id != 1 && c.seat.is_some() && c.key == key;
            if let Some(k) = self.clients.iter().position(|c| same(c) && c.heard.elapsed() > SILENT) {
                let c = self.clients.remove(k);
                drop(c.out.try_send(message(tell::CLOSED, "You came back over another connection.")));
                i -= usize::from(k < i);
            }
        }
        let name = if name.is_empty() { "Player".to_string() } else { name };
        let used = |k: usize| self.clients.iter().any(|c| c.seat == Some(k));
        let seats = &self.rec.setup.seats;
        let free: Vec<usize> = (0..seats.len()).filter(|k| (seats[*k].ai == 0 || self.watch) && !used(*k)).collect();
        // A player who lost the connection gets the seat back by the key, or by the name.
        let find = |f: &dyn Fn(usize) -> bool| free.iter().copied().find(|k| f(*k));
        let old = find(&|k| !key.is_empty() && self.keys[k] == key).or(find(&|k| seats[k].name == name));
        // Others get a seat that nobody has had yet, before the seat of a player who may return.
        let new = find(&|k| self.keys[k].is_empty()).or(free.first().copied());
        // In a running match the seat of a player who is away belongs to that player alone.
        let new = new.filter(|_| !self.started || self.watch || self.clients[i].id == 1);
        let Some(k) = old.or(new) else {
            let back = !key.is_empty() && self.clients.iter().any(|c| c.seat.is_some() && c.key == key);
            return refuse(self, i, if self.started && back {
                "Your earlier connection is still open. Try again in a few seconds."
            } else if self.started && !free.is_empty() {
                "This match has started. Only a player who was in it can come back, under the same name."
            } else {
                "There is no free seat in this match."
            });
        };
        let mut name = name;
        if self.m.is_none() {
            // Two players with one name could not be told apart.
            let same = |n: &str| self.rec.setup.seats.iter().enumerate().any(|(q, s)| q != k && s.name == n);
            let first = name.clone();
            let mut n = 2;
            while same(&name) {
                name = format!("{first} {n}");
                n += 1;
            }
            self.rec.setup.seats[k].name = name.clone();
        } else if !self.watch {
            name = self.rec.setup.seats[k].name.clone();
        }
        self.keys[k] = key.clone();
        let c = &mut self.clients[i];
        (c.seat, c.name, c.key) = (Some(k), name, key);
        c.ready = c.id == 1;
        if c.id != 1 {
            let t = format!("{} is here.", c.name);
            self.report(&t);
        }
        self.lobby();
        if let Some(i) = self.clients.iter().position(|c| c.seat == Some(k)) {
            self.welcome(i);
        }
    }

    fn answer(&mut self, i: usize, m: &[u8]) {
        let mut r = Reader { b: m, i: 0 };
        let host = self.clients[i].id == 1;
        let gather = !self.started;
        match r.byte() {
            ask::HELLO => self.hello(i, &mut r),
            ask::START if host && gather && !self.loading() => self.begin(),
            ask::COMMAND if !self.watch && self.started && !self.loading() => {
                let c = wire::command(&mut r);
                let may = c.op != op::PREPARE || self.practice;
                let fits = may && wire::whole(&r) && c.op < 200 && c.a.len() <= wire::NUMBERS && c.text.len() <= 1000;
                if !fits {
                    self.clients[i].bad += 10;
                } else if let Some(s) = self.clients[i].seat {
                    self.command(s, c);
                }
            }
            ask::QUERY => self.query(i, &mut r),
            ask::PACE if host => {
                let people = self.rec.setup.seats.iter().filter(|s| s.ai == 0).count();
                let n = r.int();
                self.pace = match (self.watch, people) {
                    (true, _) => n.clamp(0, 64) as u32,
                    (_, 0..=1) => n.clamp(1, 64) as u32,
                    _ => 1,
                };
            }
            ask::SAVE if host && self.m.is_some() && !self.watch && !self.loading() => {
                let mut o = Out::new(tell::SAVED);
                o.bytes(&self.file());
                self.tell(i, o.0);
            }
            ask::TALK if gather && self.clients[i].seat.is_some() => {
                let t = clean(&text(&mut r), 200);
                let who = self.clients[i].name.clone();
                if !t.is_empty() {
                    self.talk(&who, &t);
                }
            }
            ask::READY if gather => {
                self.clients[i].ready = r.int() == 1;
                self.lobby();
            }
            ask::SEAT => self.change_seat(i, r.int()),
            ask::SET if gather && self.m.is_none() => {
                let (k, ai, team) = (r.int() as usize, r.int(), r.int());
                let own = self.clients[i].seat == Some(k);
                let taken = self.clients.iter().any(|c| c.seat == Some(k));
                let Some(s) = self.rec.setup.seats.get_mut(k).filter(|_| host || own) else { return };
                if !taken {
                    s.ai = sim::game::played_by(ai.clamp(0, 3) as u8);
                }
                s.team = team.clamp(0, 8) as u8;
                self.lobby();
            }
            ask::KICK if gather && host => {
                let k = r.int();
                let who = self.clients.iter().position(|c| c.id != 1 && c.seat.is_some_and(|s| s as i32 == k));
                if let Some(q) = who {
                    self.dismiss(q, "The host sent you away.");
                }
            }
            ask::GOTO if self.watch && host => {
                let to = r.int().clamp(0, self.rec.updates as i32) as u32;
                if to < self.at {
                    self.m = Some(Match::new(&self.rec.setup));
                    self.stats = stats::Stats::default();
                    (self.at, self.taken, self.over) = (0, 0, false);
                }
                self.goal = to;
                self.clients.iter_mut().for_each(|c| c.view = None);
                if !self.loading() {
                    (0..self.clients.len()).rev().for_each(|i| self.welcome(i));
                }
            }
            _ => {}
        }
    }

    fn command(&mut self, s: usize, c: Command) {
        if let Some(m) = &mut self.m {
            self.rec.log.push((self.at, s as u8, c.clone()));
            self.taken = self.rec.log.len();
            m.push(s as u8, c);
        }
    }

    /// The match begins. A seat without a person goes to a computer player.
    fn begin(&mut self) {
        let empty: Vec<usize> = (0..self.rec.setup.seats.len())
            .filter(|k| self.rec.setup.seats[*k].ai == 0 && !self.clients.iter().any(|c| c.seat == Some(*k)))
            .collect();
        if self.m.is_none() {
            for k in &empty {
                self.rec.setup.seats[*k].ai = 1;
            }
            self.m = Some(Match::new(&self.rec.setup));
        } else {
            for k in &empty {
                self.command(*k, Command { op: op::AUTO, a: vec![1], text: String::new() });
            }
        }
        self.started = true;
        self.saved_at = Instant::now();
        self.lobby();
        (0..self.clients.len()).rev().for_each(|i| self.welcome(i));
    }

    fn change_seat(&mut self, i: usize, to: i32) {
        let n = self.rec.setup.seats.len();
        let Some(to) = usize::try_from(to).ok().filter(|k| *k < n) else { return };
        let Some(old) = self.clients[i].seat else { return };
        if self.watch {
            self.clients[i].seat = Some(to);
            self.welcome(i);
            return;
        }
        let taken = self.clients.iter().any(|c| c.seat == Some(to));
        if self.started || taken || self.rec.setup.seats[to].ai != 0 {
            return;
        }
        if self.m.is_none() {
            // The names go with the players; the teams stay with the seats.
            let name = std::mem::take(&mut self.rec.setup.seats[old].name);
            self.rec.setup.seats[old].name = std::mem::replace(&mut self.rec.setup.seats[to].name, name);
        }
        self.keys.swap(old, to);
        self.clients[i].seat = Some(to);
        self.lobby();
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
            // The numbers of the match for the page at its end.
            2 => {
                o.list(&self.stats.list(s, w.over || self.watch));
                o.text("");
            }
            _ => return,
        }
        self.tell(i, o.0);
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
mod tests;
