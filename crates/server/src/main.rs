//! The headless server program, built from the library `server` (N-SERVER.001).
//! `server <port> <map number> <map size> <speed in tenths> <seat> <seat> …`, where a seat is 0
//! for a person and 1 to 3 for a computer player of rising strength. The match starts when every
//! seat for a person is taken.
use server::sim::game::view::Reader;
use server::store::Store;
use server::{Host, Options, against, ask, tell, wire};
use std::time::Duration;

fn main() -> std::io::Result<()> {
    let a: Vec<i32> = std::env::args().skip(1).filter_map(|x| x.parse().ok()).collect();
    let g = |i: usize, d: i32| a.get(i).copied().unwrap_or(d);
    let mut seats: Vec<(u8, u8)> = a.iter().skip(4).map(|s| (*s as u8 & 3, 0)).collect();
    if seats.len() < 2 {
        seats = vec![(0, 0), (0, 0)];
    }
    seats.truncate(8);
    let port = g(0, 24710) as u16;
    let host = Host::start(
        against("Player 1", g(1, 1) as u32, g(2, 128), g(3, 10), &seats),
        Options {
            port: Some(port),
            store: Some(Store { dir: "saved-matches".into(), zone: 0 }),
            ..Options::default()
        },
    )?;
    println!("The server waits for {} players on port {port}.", seats.iter().filter(|s| s.0 == 0).count());
    let me = host.join();
    loop {
        while let Ok(m) = me.from.try_recv() {
            let mut r = Reader { b: &m, i: 0 };
            if r.byte() == tell::LOBBY {
                let v: [i32; 7] = std::array::from_fn(|_| r.int());
                let full = (0..v[6]).fold(v[3] == 0, |ok, _| {
                    let (ai, _, taken, _) = (r.int(), r.int(), r.int(), r.int());
                    wire::text(&mut r);
                    ok && (ai != 0 || taken == 1)
                });
                if full {
                    println!("The match starts.");
                    me.send(vec![ask::START]);
                }
            }
        }
        std::thread::sleep(Duration::from_millis(100));
    }
}
