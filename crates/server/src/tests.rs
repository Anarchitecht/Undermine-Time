//! Tests of the server with clients that behave, that do not, and with saved matches.
use super::*;

const T: Duration = Duration::from_millis(100);

fn wait(l: &Link, kind: u8) -> Vec<u8> {
    let start = Instant::now();
    while start.elapsed() < Duration::from_secs(20) {
        if let Ok(m) = l.from.recv_timeout(T)
            && m.first() == Some(&kind)
        {
            return m;
        }
    }
    panic!("no message of kind {kind}");
}

/// Waits for the reason with which the server or the network ends a connection.
fn why(l: &Link, kind: u8) -> String {
    let m = wait(l, kind);
    text(&mut Reader { b: &m, i: 1 })
}

fn hello_as(version: i32, name: &str, key: &str) -> Vec<u8> {
    let mut o = Out::new(ask::HELLO);
    o.int(version);
    o.text(name);
    o.text(key);
    o.0
}

fn hello(name: &str) -> Vec<u8> {
    hello_as(VERSION, name, name)
}

fn msg(kind: u8, v: &[i32]) -> Vec<u8> {
    let mut o = Out::new(kind);
    v.iter().for_each(|x| o.int(*x));
    o.0
}

fn act(opcode: i32, a: &[i32], t: &str) -> Vec<u8> {
    let mut o = Out::new(ask::COMMAND);
    o.int(opcode);
    o.list(a);
    o.text(t);
    o.0
}

fn open(port: u16, seats: &[(u8, u8)]) -> Host {
    Host::start(against("A", 3, 64, 10, seats), Options { port: Some(port), ..Options::default() }).unwrap()
}

fn seat(l: &Link) -> i32 {
    let m = wait(l, tell::WELCOME);
    Reader { b: &m, i: 1 }.int()
}

/// The seats of the next lobby message that `ok` accepts: own seat, and for each seat 0 (person) or
/// 1 (computer), team, taken, ready, name.
type Seats = (i32, Vec<([i32; 4], String)>);
fn lobby(l: &Link, ok: impl Fn(&Seats) -> bool) -> Seats {
    for _ in 0..200 {
        let m = wait(l, tell::LOBBY);
        let mut r = Reader { b: &m, i: 1 };
        let h: Vec<i32> = (0..7).map(|_| r.int()).collect();
        let s = (h[4], (0..h[6]).map(|_| (std::array::from_fn(|_| r.int()), text(&mut r))).collect());
        if ok(&s) {
            return s;
        }
    }
    panic!("the lobby never looked as expected");
}

/// Two players, one on the network, get a seat, see the match start and receive frames.
#[test]
fn a_match_over_the_network() {
    let h = open(24_917, &[(0, 0), (0, 0), (1, 0)]);
    let a = h.join();
    a.send(hello("Ana"));
    wait(&a, tell::LOBBY);
    let b = connect("127.0.0.1:24917");
    b.send(hello("Ben"));
    wait(&b, tell::LOBBY);
    let c = connect("127.0.0.1:24917");
    c.send(hello("Cem"));
    assert_eq!(why(&c, tell::REFUSED), "There is no free seat in this match.");
    // Only the host starts the match.
    b.send(vec![ask::START]);
    a.send(vec![ask::START]);
    assert_eq!((seat(&a), seat(&b)), (0, 1));
    wait(&a, tell::FRAME);
    wait(&b, tell::FRAME);
    drop(h);
    assert_eq!(why(&b, tell::CLOSED), "The host closed the match.");
}

/// A program of another version is told why it cannot play.
#[test]
fn another_version_is_refused() {
    let h = open(24_918, &[(0, 0), (0, 0)]);
    let b = connect("127.0.0.1:24918");
    b.send(hello_as(VERSION ^ 1, "Ben", ""));
    assert!(why(&b, tell::REFUSED).contains("version"));
    // A program that sends the message of the first versions, without a version.
    let mut o = Out::new(ask::HELLO);
    o.text("Old");
    let c = connect("127.0.0.1:24918");
    c.send(o.0);
    assert!(why(&c, tell::REFUSED).contains("version"));
    drop(h);
}

/// A connection fails with a reason, and does not hold up the caller.
#[test]
fn a_connection_that_fails_says_why() {
    let start = Instant::now();
    let l = connect("127.0.0.1:1");
    let k = connect("no such place");
    assert!(start.elapsed() < Duration::from_secs(1));
    assert!(why(&k, tell::CLOSED).contains("address"));
    assert!(why(&l, tell::CLOSED).contains("no open match"));
}

/// Before the start, players choose seats and teams, are ready, and talk; the host changes the
/// other seats and sends players away.
#[test]
fn the_lobby_is_kept_in_step() {
    let h = open(24_919, &[(0, 0), (0, 0), (0, 0), (1, 0)]);
    let a = h.join();
    a.send(hello("Ana"));
    let b = connect("127.0.0.1:24919");
    b.send(hello("Ana"));
    let s = lobby(&b, |s| s.0 == 1);
    assert_eq!((s.1[0].1.as_str(), s.1[1].1.as_str()), ("Ana", "Ana 2"));
    b.send(msg(ask::SEAT, &[2]));
    b.send(msg(ask::READY, &[1]));
    b.send(msg(ask::SET, &[2, 3, 4]));
    let ok = |s: &Seats| s.1[2] == ([0, 4, 1, 1], "Ana 2".to_string()) && s.1[1].0[2] == 0;
    lobby(&b, |s| s.0 == 2 && ok(s));
    lobby(&a, |s| s.0 == 0 && ok(s));
    // A seat that is taken, a seat of the computer, and a seat that does not exist.
    for k in [0, 3, 4, -1, i32::MAX] {
        b.send(msg(ask::SEAT, &[k]));
    }
    // Only the host changes the seats of others.
    b.send(msg(ask::SET, &[3, 1, 1]));
    b.send(msg(ask::KICK, &[0]));
    a.send(msg(ask::SET, &[3, 3, 2]));
    a.send(msg(ask::SET, &[99, 3, 2]));
    lobby(&b, |s| s.0 == 2 && s.1[3].0 == [1, 2, 0, 0]);
    let mut o = Out::new(ask::TALK);
    o.text(" hi\n there ");
    b.send(o.0);
    let m = loop {
        let m = wait(&a, tell::TALK);
        let mut r = Reader { b: &m, i: 1 };
        let x = (text(&mut r), text(&mut r));
        if !x.0.is_empty() {
            break x;
        }
    };
    assert_eq!(m, ("Ana 2".to_string(), "hi there".to_string()));
    a.send(msg(ask::KICK, &[2]));
    assert_eq!(why(&b, tell::CLOSED), "The host sent you away.");
    lobby(&a, |s| s.1[2].0[2] == 0);
}

/// A player who lost the connection gets the same seat back, also under another name, and a
/// newcomer gets another one.
#[test]
fn a_player_returns_to_the_same_seat() {
    let h = open(24_920, &[(0, 0), (0, 0), (0, 0)]);
    let a = h.join();
    a.send(hello("Ana"));
    wait(&a, tell::LOBBY);
    let join = |v: Vec<u8>| {
        let l = connect("127.0.0.1:24920");
        l.send(v);
        l
    };
    let b = join(hello("Ben"));
    lobby(&b, |s| s.0 == 1);
    let c = join(hello("Cem"));
    lobby(&c, |s| s.0 == 2);
    a.send(vec![ask::START]);
    seat(&c);
    drop((b, c));
    // The program closes the connection when its link is gone.
    lobby(&a, |s| s.1[1].0[2] == 0 && s.1[2].0[2] == 0);
    // Nobody else gets the seat of a player who is away.
    assert!(why(&join(hello("Eve")), tell::REFUSED).contains("has started"));
    assert!(why(&join(hello_as(VERSION, "", "")), tell::REFUSED).contains("has started"));
    let c = join(hello_as(VERSION, "Cemal", "Cem"));
    assert_eq!(seat(&c), 2);
    let b = join(hello_as(VERSION, "Ben", "other key"));
    assert_eq!(seat(&b), 1);
    wait(&b, tell::FRAME);
}

/// Bytes that are no messages, messages that end too early, numbers without sense, and lengths
/// that are too long do not stop the server or the other players.
#[test]
fn hostile_messages_do_no_harm() {
    use std::io::{Read, Write};
    let h = open(24_921, &[(0, 0), (0, 0)]);
    let a = h.join();
    a.send(hello("Ana"));
    let b = connect("127.0.0.1:24921");
    b.send(hello("Ben"));
    lobby(&b, |s| s.0 == 1);
    a.send(vec![ask::START]);
    seat(&b);
    let mut x = 88_172_645_463_325_252u64;
    let mut next = move || {
        x ^= x << 13;
        x ^= x >> 7;
        x ^= x << 17;
        x
    };
    // Messages of every kind with arbitrary bytes, within the rate that a client may use.
    for i in 0..280u32 {
        let n = next() % 40;
        let mut m = vec![(i % 13) as u8];
        m.extend((0..n).map(|_| next() as u8));
        b.send(m);
    }
    std::thread::sleep(Duration::from_secs(2));
    for m in [
        act(12, &[0, 0, 0, i32::MAX, 1, 1], ""),
        act(16, &[1, 0, 0, 0, 0, i32::MAX], ""),
        act(0, &[1, 0, i32::MIN, 0, 1], ""),
        act(5, &[1, 3, i32::MAX, i32::MAX, i32::MAX, i32::MAX], ""),
        act(200, &[-1000; 8], ""),
        act(201, &[], ""),
        act(33, &[-1], &"x".repeat(5000)),
        act(0, &vec![7; 100_000], ""),
        vec![ask::COMMAND, 0, 255, 255, 255, 255, 15],
        vec![ask::QUERY, 0, 0, 255, 255, 255, 255, 15],
        vec![],
    ] {
        b.send(m);
    }
    while b.from.try_recv().is_ok() {}
    wait(&b, tell::FRAME);
    // Connections that break the frame of the messages.
    for bytes in [&b"GET / HTTP/1.1\r\n\r\n"[..], &[255; 64], &[3, 0], &[0, 0, 1, 0, 9]] {
        let mut s = std::net::TcpStream::connect("127.0.0.1:24921").unwrap();
        s.write_all(bytes).unwrap();
        s.set_read_timeout(Some(Duration::from_millis(200))).unwrap();
        drop(s.read(&mut [0; 64]));
    }
    while a.from.try_recv().is_ok() {}
    wait(&a, tell::FRAME);
}

/// A client that sends without end is sent away; the others play on.
#[test]
fn a_flood_ends_the_connection() {
    let h = open(24_922, &[(0, 0), (0, 0)]);
    let a = h.join();
    a.send(hello("Ana"));
    let b = connect("127.0.0.1:24922");
    b.send(hello("Ben"));
    lobby(&b, |s| s.0 == 1);
    a.send(vec![ask::START]);
    seat(&b);
    for _ in 0..4000 {
        b.send(act(33, &[-1], "flood"));
    }
    assert_eq!(why(&b, tell::CLOSED), "The program sent too many messages.");
    while a.from.try_recv().is_ok() {}
    wait(&a, tell::FRAME);
}

/// A client that takes no messages does not hold up the match, and gets everything again.
#[test]
fn a_client_that_stalls_gets_a_whole_frame() {
    let h = Host::start(against("A", 3, 64, 10, &[(0, 0), (1, 0)]), Options::default()).unwrap();
    let a = h.join();
    a.send(hello("Ana"));
    a.send(vec![ask::START]);
    a.send(msg(ask::PACE, &[4]));
    std::thread::sleep(Duration::from_secs(12));
    let (mut n, mut whole) = (0, 0);
    let start = Instant::now();
    while start.elapsed() < Duration::from_secs(4) {
        if let Ok(m) = a.from.recv_timeout(T)
            && m[0] == tell::FRAME
        {
            let mut r = Reader { b: &m, i: 1 };
            r.int();
            r.int();
            n += 1;
            whole += r.int();
        }
    }
    assert!(n > WAITING as i32 && whole == 2, "{n} frames, {whole} whole");
}

fn play(setup: Setup, updates: u32) -> Server {
    let mut s = Server::new(setup, Options::default());
    s.m = Some(Match::new(&s.rec.setup));
    s.started = true;
    for i in 0..updates {
        if i % 50 == 0 {
            s.command(0, Command { op: 21, a: vec![1], text: String::new() });
        }
        s.update(true);
    }
    s
}

fn state(s: &Server) -> u64 {
    digest(&s.m.as_ref().unwrap().world)
}

/// §19.4: a saved match, run again, is the same match, and goes on the same way.
#[test]
fn a_saved_match_is_restored() {
    let mut s = play(against("A", 2, 96, 10, &[(0, 0), (2, 0)]), 6000);
    let file = s.file();
    let back = wire::record(&file).unwrap();
    assert_eq!(back, s.rec);
    let o = Options { saved: Some(back.clone()), ..Options::default() };
    let mut t = Server::new(back.setup.clone(), o);
    while t.loading() {
        t.catch_up();
    }
    assert_eq!((t.at, state(&t)), (6000, state(&s)));
    for x in [&mut s, &mut t] {
        x.command(0, Command { op: 40, a: vec![2], text: String::new() });
        (0..900).for_each(|_| x.update(true));
    }
    assert_eq!(state(&t), state(&s));
    assert_eq!(t.rec.updates, 6900);
}

/// A recording runs from the start, stops at its end, and goes to any moment.
#[test]
fn a_recording_is_shown() {
    let mut s = play(against("A", 2, 64, 10, &[(0, 0), (2, 0)]), 2000);
    let back = wire::record(&s.file()).unwrap();
    let end = state(&s);
    let h = Host::start(back.setup.clone(), Options { saved: Some(back), watch: true, ..Options::default() }).unwrap();
    let a = h.join();
    a.send(hello("Ana"));
    assert_eq!(seat(&a), 0);
    let at = |ok: &dyn Fn(&[i32]) -> bool| {
        for _ in 0..500 {
            let m = wait(&a, tell::RECORDING);
            let mut r = Reader { b: &m, i: 1 };
            let v: Vec<i32> = (0..4).map(|_| r.int()).collect();
            if ok(&v) {
                return;
            }
        }
        panic!("the recording never came there");
    };
    at(&|v| v[0] < 200 && v[1] == 2000 && v[2] == 1);
    a.send(msg(ask::PACE, &[64]));
    at(&|v| v[0] == 2000 && v[2] == 0);
    a.send(msg(ask::GOTO, &[600]));
    at(&|v| v[0] == 600);
    a.send(msg(ask::SEAT, &[1]));
    at(&|v| v[3] == 1);
    a.send(msg(ask::GOTO, &[i32::MAX]));
    at(&|v| v[0] == 2000);
    assert_ne!(end, 0);
}

/// A file with one wrong byte, with missing or added bytes, or of another kind is refused.
#[test]
fn damaged_files_are_refused() {
    let mut s = play(against("A", 2, 64, 10, &[(0, 0), (2, 0)]), 300);
    let file = s.file();
    assert!(wire::record(&file).is_ok());
    for i in 0..file.len() {
        let mut f = file.clone();
        f[i] ^= 0x15;
        assert!(wire::record(&f).is_err(), "byte {i}");
        assert!(wire::record(&file[..i]).is_err(), "length {i}");
    }
    assert!(wire::record(&[&file[..], &[0]].concat()).is_err());
    assert!(wire::record(&[0; 64]).is_err());
    assert!(wire::record(&[255; 64]).is_err());
    // A match of a newer format says so.
    let mut o = Out(Vec::new());
    o.list(&[wire::FORMAT + 1, 1, 2]);
    assert!(wire::record(&o.0).unwrap_err().contains("newer"));
    // The first format has no sum: numbers that would run without end are refused by themselves.
    let old = |updates: i32, seats: i32, count: i32| {
        let mut o = Out(Vec::new());
        o.list(&[1, 5, 64, 64, 19, 10, updates]);
        o.int(seats);
        for _ in 0..seats.clamp(0, 2) {
            o.int(0);
            o.int(0);
            o.text("A");
        }
        o.int(count);
        wire::record(&o.0).is_ok()
    };
    assert!(old(100, 2, 0));
    assert!(!old(i32::MAX, 2, 0) && !old(-1, 2, 0) && !old(100, 1, 0) && !old(100, 2, i32::MAX));
}

/// The server writes automatic saves that can be opened, also when the match is closed.
#[test]
fn a_closed_match_is_saved() {
    let dir = std::env::temp_dir().join(format!("ut-auto-{}", std::process::id()));
    let store = Some(Store { dir: dir.clone(), zone: 0 });
    let mut s = play(against("A", 2, 64, 10, &[(0, 0), (2, 0)]), 100);
    s.store = store;
    s.keep();
    let f = std::fs::read_dir(&dir).unwrap().next().unwrap().unwrap().path();
    assert!(f.to_string_lossy().ends_with(store::AUTOMATIC));
    assert_eq!(wire::record(&std::fs::read(f).unwrap()).unwrap(), s.rec);
    std::fs::remove_dir_all(dir).unwrap();
}

/// A connection that breaks without an end does not keep its player away until it is given up.
#[test]
fn a_player_returns_while_the_old_connection_hangs() {
    let h = open(24_923, &[(0, 0), (0, 0)]);
    let a = h.join();
    a.send(hello("Ana"));
    // A client on the network that falls silent, but whose connection never ends.
    let raw = |m: Vec<u8>| {
        use std::io::Write;
        let mut s = std::net::TcpStream::connect("127.0.0.1:24923").unwrap();
        s.write_all(&(m.len() as u32).to_le_bytes()).unwrap();
        s.write_all(&m).unwrap();
        s
    };
    let old = raw(hello("Ben"));
    lobby(&a, |s| s.1[1].0[2] == 1);
    a.send(vec![ask::START]);
    seat(&a);
    let join = || {
        let l = connect("127.0.0.1:24923");
        l.send(hello("Ben"));
        l
    };
    // As long as the old connection may be alive, nobody pushes it out.
    assert!(why(&join(), tell::REFUSED).contains("still open"));
    std::thread::sleep(SILENT + Duration::from_millis(300));
    assert_eq!(seat(&join()), 1);
    drop(old);
}

/// Many texts of one player before the start do not send the others away.
#[test]
fn a_flood_of_texts_sends_nobody_away() {
    let mut s = Server::new(against("A", 3, 64, 10, &[(0, 0), (0, 0), (0, 0)]), Options::default());
    let mut ends = Vec::new();
    for id in 1..=3 {
        let (tx, rx) = sync_channel(WAITING);
        s.hear(In::Join(id, tx));
        s.hear(In::Say(id, hello(&format!("P{id}")), None));
        ends.push(rx);
    }
    let mut o = Out::new(ask::TALK);
    o.text("x");
    for _ in 0..290 {
        s.hear(In::Say(3, o.0.clone(), None));
    }
    assert_eq!(s.clients.len(), 3);
}

/// A finished match that is opened again is not written a second time.
#[test]
fn a_finished_match_is_kept_once() {
    let dir = std::env::temp_dir().join(format!("ut-end-{}", std::process::id()));
    let files = || std::fs::read_dir(&dir).map_or(0, Iterator::count);
    let store = Some(Store { dir: dir.clone(), zone: 0 });
    let mut s = play(against("A", 2, 64, 10, &[(0, 0), (2, 0)]), 100);
    s.store = store.clone();
    s.command(0, Command { op: op::SURRENDER, a: Vec::new(), text: String::new() });
    (0..60).for_each(|_| s.tick());
    assert!(s.over && files() == 1);
    let rec = wire::record(&s.file()).unwrap();
    let mut t = Server::new(rec.setup.clone(), Options { saved: Some(rec), store, ..Options::default() });
    std::thread::sleep(Duration::from_millis(1100));
    (0..60).for_each(|_| t.tick());
    assert!(t.over && !t.loading() && files() == 1);
    std::fs::remove_dir_all(&dir).unwrap();
}

/// A server without a player of its own is announced with everything a player needs to join.
#[test]
fn a_server_without_a_host_is_announced() {
    let h = open(24_924, &[(0, 0), (0, 0), (1, 0)]);
    let _me = h.join();
    let mut f = lan::Finder::new(&[], 24_924);
    let find = |f: &mut lan::Finder, free: i32| {
        for _ in 0..100 {
            std::thread::sleep(T);
            if let Some((_, o)) = f.look().iter().find(|x| x.1.free == free) {
                return o.clone();
            }
        }
        panic!("the match is not found");
    };
    let o = find(&mut f, 2);
    assert_eq!((o.version, o.host.as_str(), o.seats, o.free, o.port), (VERSION, "Server", 3, 2, 24_924));
    let b = connect("127.0.0.1:24924");
    b.send(hello("Ben"));
    lobby(&b, |s| s.0 == 0);
    assert_eq!(find(&mut f, 1).host, "Server");
}

/// Many commands that claim more than they hold, and many that ask for as much work as a message
/// can, hold up the match for less than the time in which a client gives the host up.
#[test]
fn a_burst_of_costly_commands_does_not_stop_the_match() {
    let mut s = play(against("A", 2, 96, 10, &[(0, 0), (2, 0)]), 3000);
    let (tx, rx) = sync_channel(WAITING);
    s.hear(In::Join(2, tx));
    s.hear(In::Say(2, hello("A"), None));
    assert_eq!(s.clients[0].seat, Some(0));
    let ids: Vec<i32> =
        s.m.as_ref().unwrap().world.units.values().filter(|u| u.owner == 0).map(|u| u.id as i32).collect();
    assert!(!ids.is_empty());
    let mut wide = vec![0, 0, -1, 7000];
    wide.extend((0..7000).flat_map(|c| [c, 0x7FFF]));
    wide.extend(&ids);
    let again: Vec<i32> = [1, 0, 4000 * 17, 0].into_iter().chain((0..16000).map(|i| ids[i % ids.len()])).collect();
    for m in [
        act(12, &[0, 0, 0, i32::MAX, 1, 1], ""),
        act(16, &[ids[0], 0, 0, 0, 0, i32::MAX], ""),
        act(12, &wide, ""),
        act(0, &again, ""),
        act(14, &again[4..], ""),
        act(21, &[ids[0]], ""),
    ] {
        let start = Instant::now();
        for _ in 0..BURST {
            s.clients[0].left = BURST;
            s.hear(In::Say(2, m.clone(), None));
        }
        for _ in 0..40 {
            s.tick();
            while rx.try_recv().is_ok() {}
        }
        let t = start.elapsed();
        println!("command {} of {} bytes, {BURST} times: {t:?}", m[1] >> 1, m.len());
        assert!(t < Duration::from_secs(8), "command {}: {t:?}", m[1] >> 1);
    }
}

/// Only a practice match on this computer takes a prepared start.
#[test]
fn only_a_practice_match_is_prepared() {
    let started = |practice: bool, port: Option<u16>| {
        let o = Options { practice, port, ..Options::default() };
        let mut s = Server::new(against("A", 1, 64, 10, &[(0, 0), (1, 0)]), o);
        let (out, _from) = sync_channel(WAITING);
        s.hear(In::Join(1, out));
        let mut hello = Out::new(ask::HELLO);
        hello.int(VERSION);
        hello.text("A");
        hello.text("key");
        s.hear(In::Say(1, hello.0, None));
        s.hear(In::Say(1, vec![ask::START], None));
        let mut o = Out::new(ask::COMMAND);
        o.command(&Command { op: op::PREPARE, a: vec![0, 3, 0, 2080, 4], text: String::new() });
        s.hear(In::Say(1, o.0, None));
        s.update(false);
        s.m.as_ref().unwrap().world.players[0].landed
    };
    assert!(started(true, None));
    assert!(!started(false, None));
    assert!(!started(true, Some(1)));
}
