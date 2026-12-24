//! Finding open matches in the own network. A program that looks for matches sends a question
//! to every computer of the network (UDP broadcast); a server with an open match answers the
//! sender. A server answers only addresses of a home network, so nothing leaves it.

use super::VERSION;
use crate::wire::{Out, text};
use sim::game::view::Reader;
use std::collections::BTreeMap;
use std::net::{IpAddr, Ipv4Addr, SocketAddr, UdpSocket};
use std::sync::atomic::{AtomicBool, Ordering};
use std::sync::{Arc, Mutex};
use std::time::{Duration, Instant};

/// The port of the questions, and of the matches that the program opens.
pub const PORT: u16 = 24710;
const ASK: &[u8] = b"Undermine Time: open matches?";
const REPLY: &[u8] = b"Undermine Time: open match.";
const EVERY: Duration = Duration::from_secs(1);
const FORGET: Duration = Duration::from_secs(4);
/// Answers in one second, over all senders.
const MOST: u32 = 40;

/// What a server tells about its match.
#[derive(Clone, Debug, Default, PartialEq, Eq)]
pub struct Open {
    /// A random number of the server, so that two matches with equal settings stay two matches.
    pub id: i32,
    pub version: i32,
    pub port: u16,
    pub host: String,
    pub started: bool,
    pub seats: i32,
    /// Seats that a person can take.
    pub free: i32,
    pub number: i32,
    pub size: i32,
    pub speed: i32,
}

impl Open {
    fn bytes(&self) -> Vec<u8> {
        let mut o = Out(REPLY.to_vec());
        o.list(&[
            self.id,
            self.version,
            i32::from(self.port),
            i32::from(self.started),
            self.seats,
            self.free,
            self.number,
            self.size,
            self.speed,
        ]);
        o.text(&self.host);
        o.0
    }

    fn read(b: &[u8]) -> Option<Open> {
        let mut r = Reader { b: b.strip_prefix(REPLY)?, i: 0 };
        let v = crate::wire::list(&mut r);
        let [id, version, port, started, seats, free, number, size, speed] = v[..] else { return None };
        let host = text(&mut r).chars().filter(|c| !c.is_control()).take(24).collect();
        let port = u16::try_from(port).ok()?;
        Some(Open { id, version, port, host, started: started == 1, seats, free, number, size, speed })
    }
}

/// True for an address of a home network or of this computer.
pub fn near(a: IpAddr) -> bool {
    match a {
        IpAddr::V4(a) => a.is_private() || a.is_loopback() || a.is_link_local(),
        IpAddr::V6(_) => false,
    }
}

/// Answers questions until the server stops. `about` holds the present state of the match.
pub fn answer(s: &UdpSocket, about: &Mutex<Open>, stop: &AtomicBool) {
    drop(s.set_read_timeout(Some(Duration::from_millis(200))));
    let mut b = [0; 256];
    let (mut second, mut n) = (Instant::now(), 0);
    while !stop.load(Ordering::Relaxed) {
        let Ok((k, from)) = s.recv_from(&mut b) else {
            // Windows reports an answer that a closed program did not take as an error here.
            std::thread::sleep(Duration::from_millis(5));
            continue;
        };
        if second.elapsed() > Duration::from_secs(1) {
            (second, n) = (Instant::now(), 0);
        }
        if &b[..k] != ASK || !near(from.ip()) || n >= MOST {
            continue;
        }
        n += 1;
        let m = about.lock().map(|o| o.bytes()).unwrap_or_default();
        drop(s.send_to(&m, from));
    }
}

/// Looks for open matches as long as it exists.
pub struct Finder {
    /// One socket for each address of this computer, with the addresses that it asks.
    socks: Vec<(UdpSocket, Vec<SocketAddr>)>,
    asked: Option<Instant>,
    found: BTreeMap<SocketAddr, (Open, Instant)>,
}

impl Finder {
    /// `own` lists the addresses of this computer. A broadcast leaves the computer only through
    /// the network of the address from which it is sent.
    pub fn new(own: &[String], port: u16) -> Finder {
        let mut socks = Vec::new();
        let here = Ipv4Addr::LOCALHOST;
        let mut all: Vec<Ipv4Addr> = own.iter().filter_map(|a| a.parse().ok()).collect();
        all.retain(|a| near(IpAddr::V4(*a)) && !a.is_loopback());
        all.sort_unstable();
        all.dedup();
        all.truncate(8);
        all.push(here);
        for a in all {
            let Ok(s) = UdpSocket::bind((a, 0)) else { continue };
            if s.set_nonblocking(true).is_err() || s.set_broadcast(true).is_err() {
                continue;
            }
            let to = if a.is_loopback() {
                vec![(here, port).into()]
            } else {
                // The broadcast address of a network with 24 fixed bits is asked too, because
                // some routers drop the general one.
                let [x, y, z, _] = a.octets();
                vec![(Ipv4Addr::BROADCAST, port).into(), ([x, y, z, 255], port).into()]
            };
            socks.push((s, to));
        }
        Finder { socks, asked: None, found: BTreeMap::new() }
    }

    /// Asks again if it is time, takes in the answers, and lists the open matches with their
    /// addresses. A match that no longer answers leaves the list after 4 s.
    pub fn look(&mut self) -> Vec<(SocketAddr, Open)> {
        let now = Instant::now();
        if self.asked.is_none_or(|t| now - t >= EVERY) {
            self.asked = Some(now);
            for (s, to) in &self.socks {
                for t in to {
                    drop(s.send_to(ASK, t));
                }
            }
        }
        let mut b = [0; 512];
        for (s, _) in &self.socks {
            for _ in 0..64 {
                let Ok((k, from)) = s.recv_from(&mut b) else { break };
                if let Some(o) = Open::read(&b[..k]).filter(|_| near(from.ip())) {
                    let at = SocketAddr::new(from.ip(), o.port);
                    if self.found.len() < 64 || self.found.contains_key(&at) {
                        self.found.insert(at, (o, now));
                    }
                }
            }
        }
        self.found.retain(|_, x| now - x.1 < FORGET);
        // A match on this computer answers under several addresses: one line is enough.
        let mut out: Vec<(SocketAddr, Open)> = Vec::new();
        for (a, (o, _)) in self.found.iter().rev() {
            if !out.iter().any(|(_, p)| p == o) {
                out.push((*a, o.clone()));
            }
        }
        out.reverse();
        out
    }
}

/// Starts to answer questions on a port. Gives nothing if another program holds the port.
pub fn serve(port: u16, about: Arc<Mutex<Open>>, stop: Arc<AtomicBool>) -> Option<std::thread::JoinHandle<()>> {
    let s = UdpSocket::bind(("0.0.0.0", port)).ok()?;
    Some(std::thread::spawn(move || answer(&s, &about, &stop)))
}

/// The matches of this version can be joined; others are listed with a remark.
pub fn joinable(o: &Open) -> bool {
    o.version == VERSION
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn an_open_match_is_found_and_forgotten() {
        let about = Arc::new(Mutex::new(Open { version: VERSION, port: 24_930, host: "Ana".into(), seats: 3, free: 1, ..Open::default() }));
        let stop = Arc::new(AtomicBool::new(false));
        let t = serve(24_930, about.clone(), stop.clone()).unwrap();
        // Questions of another program get no answer.
        let odd = UdpSocket::bind("127.0.0.1:0").unwrap();
        odd.set_read_timeout(Some(Duration::from_millis(400))).unwrap();
        odd.send_to(b"hello", "127.0.0.1:24930").unwrap();
        assert!(odd.recv_from(&mut [0; 64]).is_err());
        let mut f = Finder::new(&["8.8.8.8".into(), "x".into()], 24_930);
        let wait = |f: &mut Finder, n: usize| {
            let start = Instant::now();
            while f.look().len() != n {
                assert!(start.elapsed() < Duration::from_secs(10));
                std::thread::sleep(Duration::from_millis(50));
            }
        };
        wait(&mut f, 1);
        assert_eq!(f.look()[0].1, *about.lock().unwrap());
        // A second match with equal settings has a line of its own; the same match under two
        // addresses has one.
        let other = Open { id: 7, ..about.lock().unwrap().clone() };
        let at = |k: &str| k.parse::<SocketAddr>().unwrap();
        let now = Instant::now() + Duration::from_secs(1);
        f.found.insert(at("192.168.1.9:24710"), (other.clone(), now));
        f.found.insert(at("10.0.0.9:24710"), (other, now));
        assert_eq!(f.look().len(), 2);
        stop.store(true, Ordering::Relaxed);
        t.join().unwrap();
        wait(&mut f, 0);
        // Answers that are no answers are left out.
        for b in [&b"x"[..], REPLY, &[REPLY, &[200, 1]].concat(), &[REPLY, &[255; 90]].concat()] {
            assert!(Open::read(b).is_none());
        }
        assert!(!near("8.8.8.8".parse().unwrap()) && near("192.168.1.4".parse().unwrap()));
    }
}
