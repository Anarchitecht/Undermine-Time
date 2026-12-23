//! Connections over TCP. Each message is its length in 4 bytes and its bytes. An empty message
//! says that the sender still runs; both ends send one when they have sent nothing for 3 s, and
//! give the connection up when nothing has arrived for 20 s.

use super::{HostHandle, In, Link, LinkTo, tell};
use crate::wire::Out;
use std::io::{Error, ErrorKind, Read, Write};
use std::net::{Shutdown, TcpListener, TcpStream, ToSocketAddrs};
use std::sync::Arc;
use std::sync::atomic::{AtomicUsize, Ordering};
use std::sync::mpsc::{Receiver, RecvTimeoutError, channel};
use std::thread;
use std::time::{Duration, Instant};

/// The longest message that a client may send, and that a server may send, in bytes.
const FROM_CLIENT: usize = 1 << 17;
const FROM_SERVER: usize = 1 << 26;
const ALIVE: Duration = Duration::from_secs(3);
const DEAD: Duration = Duration::from_secs(20);
/// Connections at one time.
const MOST: usize = 24;
/// Messages of one client that wait for the server. The next ones wait in the network.
const AHEAD: usize = 128;
/// How long a client tries to reach the server.
const TRY: Duration = Duration::from_secs(8);

fn write(s: &mut TcpStream, m: &[u8]) -> std::io::Result<()> {
    let mut b = Vec::with_capacity(m.len() + 4);
    b.extend_from_slice(&(m.len() as u32).to_le_bytes());
    b.extend_from_slice(m);
    s.write_all(&b)
}

/// The next message that is not empty.
fn read(s: &mut TcpStream, longest: usize) -> std::io::Result<Vec<u8>> {
    loop {
        let mut n = [0; 4];
        s.read_exact(&mut n)?;
        let n = u32::from_le_bytes(n) as usize;
        if n > longest {
            return Err(Error::new(ErrorKind::InvalidData, "the message is too long"));
        }
        // The memory grows with the bytes that arrive, not with the length that is claimed.
        let mut m = Vec::new();
        if s.take(n as u64).read_to_end(&mut m)? < n {
            return Err(ErrorKind::UnexpectedEof.into());
        }
        if n > 0 {
            return Ok(m);
        }
    }
}

fn ready(s: &TcpStream) -> std::io::Result<()> {
    s.set_nonblocking(false)?;
    s.set_nodelay(true)?;
    s.set_read_timeout(Some(DEAD))?;
    s.set_write_timeout(Some(DEAD))
}

/// Sends what comes from a channel until its other end is gone.
fn pump(from: &Receiver<Vec<u8>>, w: &mut TcpStream) {
    loop {
        let m = match from.recv_timeout(ALIVE) {
            Ok(m) => m,
            Err(RecvTimeoutError::Timeout) => Vec::new(),
            Err(RecvTimeoutError::Disconnected) => break,
        };
        if write(w, &m).is_err() {
            break;
        }
    }
    drop(w.shutdown(Shutdown::Both));
}

/// Joins a match on another computer. The connection is made while the caller goes on; if it
/// fails, the link delivers the message `tell::CLOSED` with the reason.
pub fn connect(address: &str) -> Link {
    let (tx, rx) = channel::<Vec<u8>>();
    let (inn, from) = channel();
    let address = address.to_string();
    thread::spawn(move || {
        let over = |t: &str| {
            let mut o = Out::new(tell::CLOSED);
            o.text(t);
            drop(inn.send(o.0));
        };
        let start = Instant::now();
        let s = loop {
            match reach(&address) {
                Ok(s) => break s,
                Err(e) if start.elapsed() > TRY || e.kind() == ErrorKind::InvalidInput => {
                    let why = match e.kind() {
                        ErrorKind::ConnectionRefused => "that computer has no open match".into(),
                        ErrorKind::TimedOut => "that computer does not answer".into(),
                        _ => e.to_string(),
                    };
                    over(&format!("No connection to {address}: {why}."));
                    return;
                }
                Err(_) => thread::sleep(Duration::from_millis(400)),
            }
        };
        let Ok(mut w) = ready(&s).and_then(|()| s.try_clone()) else {
            over("The connection failed.");
            return;
        };
        thread::spawn(move || pump(&rx, &mut w));
        let mut r = s;
        loop {
            match read(&mut r, FROM_SERVER) {
                Ok(m) => {
                    if inn.send(m).is_err() {
                        return;
                    }
                }
                Err(e) => {
                    over(match e.kind() {
                        ErrorKind::WouldBlock | ErrorKind::TimedOut => "The host no longer answers.",
                        _ => "The connection to the host ended.",
                    });
                    drop(r.shutdown(Shutdown::Both));
                    return;
                }
            }
        }
    });
    Link { to: LinkTo::Net(tx), from }
}

fn reach(address: &str) -> std::io::Result<TcpStream> {
    let unknown = || Error::new(ErrorKind::InvalidInput, "the address is unknown");
    let all = address.to_socket_addrs().map_err(|_| unknown())?;
    let mut last = unknown();
    for a in all {
        match TcpStream::connect_timeout(&a, Duration::from_secs(3)) {
            Ok(s) => return Ok(s),
            Err(e) => last = e,
        }
    }
    Err(last)
}

/// Accepts players until the server stops.
pub fn listen(l: &TcpListener, h: &HostHandle, writers: &Arc<AtomicUsize>) {
    let mut id = 1;
    while !h.stop.load(Ordering::Relaxed) {
        let Ok((s, _)) = l.accept() else {
            thread::sleep(Duration::from_millis(50));
            continue;
        };
        if writers.load(Ordering::Relaxed) >= MOST {
            continue;
        }
        let Ok(mut w) = ready(&s).and_then(|()| s.try_clone()) else { continue };
        id += 1;
        let Link { from, .. } = h.join(id);
        let n = writers.clone();
        n.fetch_add(1, Ordering::Relaxed);
        thread::spawn(move || {
            pump(&from, &mut w);
            n.fetch_sub(1, Ordering::Relaxed);
        });
        let (h, mut r) = (h.clone(), s);
        thread::spawn(move || {
            let ahead = Arc::new(AtomicUsize::new(0));
            while let Ok(m) = read(&mut r, FROM_CLIENT) {
                ahead.fetch_add(1, Ordering::Relaxed);
                if h.tx.send(In::Say(id, m, Some(ahead.clone()))).is_err() {
                    return;
                }
                while ahead.load(Ordering::Relaxed) >= AHEAD && !h.stop.load(Ordering::Relaxed) {
                    thread::sleep(Duration::from_millis(5));
                }
            }
            drop(h.tx.send(In::Leave(id)));
        });
    }
}
