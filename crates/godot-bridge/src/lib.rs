//! The bridge between the Godot project and a match server (GDD §19.3, §19.6): the library that
//! Godot loads through godot-rust. Godot finds it through the file
//! `godot/undermine_time.gdextension` and calls the entry function that `#[gdextension]`
//! defines. The class `Bridge` holds the connection to a server and what the player knows.

mod look;
mod solid;
mod view;

use godot::classes::mesh::ArrayType;
use godot::prelude::*;
use server::sim::game::view::{Reader, item};
use server::sim::game::world::{CRYSTALS, KINDS, TECHS, Tech, tech_of, tower_cost, wall_cost};
use server::sim::game::{base, grid, tune};
use server::store::Store;
use server::{Host, Link, Options, ask, lan, tell, wire};
use view::{Cut, Known, LEVEL, Mesh};

/// The extension library that Godot loads.
struct UndermineTime;

#[gdextension]
unsafe impl ExtensionLibrary for UndermineTime {}

#[derive(GodotClass)]
#[class(base=RefCounted, init)]
struct Bridge {
    host: Option<Host>,
    link: Option<Link>,
    known: Known,
    /// What the last use of a function reported as an error.
    #[var]
    error: GString,
    /// A text that stands for this program. A player who lost the connection is known by it.
    #[var]
    key: GString,
    store: Option<Store>,
    finder: Option<lan::Finder>,
    /// Why the connection ended.
    why: GString,
    base: Base<RefCounted>,
}

fn ints(v: &[i32]) -> PackedInt32Array {
    PackedInt32Array::from(v)
}

fn arrays(m: &Mesh) -> VarArray {
    let mut a = VarArray::new();
    if m.v.is_empty() {
        return a;
    }
    a.resize(ArrayType::MAX.ord() as usize, &Variant::nil());
    let v3 = |x: &[[f32; 3]]| -> PackedVector3Array {
        x.iter().map(|p| Vector3::new(p[0], p[1], p[2])).collect()
    };
    let v2 = |x: &[[f32; 2]]| -> PackedVector2Array { x.iter().map(|p| Vector2::new(p[0], p[1])).collect() };
    a.set(ArrayType::VERTEX.ord() as usize, &v3(&m.v).to_variant());
    a.set(ArrayType::NORMAL.ord() as usize, &v3(&m.n).to_variant());
    a.set(ArrayType::TEX_UV.ord() as usize, &v2(&m.cell).to_variant());
    a.set(ArrayType::TEX_UV2.ord() as usize, &v2(&m.code).to_variant());
    a
}

fn port_of(port: i32) -> Option<u16> {
    u16::try_from(port).ok().filter(|p| *p > 0)
}

fn cut(style: i32, mask: i32) -> Cut {
    Cut { style, mask: (mask & 0x7FFF).max(1) as u16 }
}

#[godot_api]
impl Bridge {
    /// Starts a match on this computer and joins it. `seats` holds 1 for each seat of the computer
    /// player (0 for a person) and the team of each seat; `port` is 0 without network players.
    #[func]
    fn host(&mut self, name: GString, number: i32, size: i32, speed: i32, seats: PackedInt32Array, port: i32) -> bool {
        let s: Vec<(u8, u8)> = seats.as_slice().chunks_exact(2).map(|x| (x[0] as u8, x[1] as u8)).collect();
        let setup = server::against(&name.to_string(), number as u32, size, speed, &s);
        self.open(setup, Options { port: port_of(port), ..Options::default() }, &name)
    }

    /// Starts a practice match on this computer: a second seat that does nothing once the match is
    /// prepared, and no automatic saves.
    #[func]
    fn practice(&mut self, name: GString, number: i32, size: i32) -> bool {
        let setup = server::against(&name.to_string(), number as u32, size, 10, &[(0, 0), (1, 0)]);
        self.open(setup, Options { practice: true, ..Options::default() }, &name)
    }

    /// Names the folder of the saved matches, into which the match saves itself every 3 minutes,
    /// and the difference of the local time from UTC in minutes.
    #[func]
    fn keep_in(&mut self, dir: GString, zone: i32) {
        self.store = Some(Store { dir: dir.to_string().into(), zone });
    }

    /// Goes on with a saved match. With several people and a port it waits for them first.
    #[func]
    fn restore(&mut self, name: GString, saved: PackedByteArray, port: i32) -> bool {
        self.saved(&name, &saved, port, false)
    }

    /// Shows a saved match from its start.
    #[func]
    fn watch(&mut self, name: GString, saved: PackedByteArray) -> bool {
        self.saved(&name, &saved, 0, true)
    }

    fn saved(&mut self, name: &GString, saved: &PackedByteArray, port: i32, watch: bool) -> bool {
        match wire::record(saved.as_slice()) {
            Ok(rec) => {
                let o = Options { port: port_of(port), watch, ..Options::default() };
                self.open(rec.setup.clone(), Options { saved: Some(rec), ..o }, name)
            }
            Err(e) => {
                self.error = e.into();
                false
            }
        }
    }

    /// What a saved match holds: map number, size, speed, updates, people, then the names; or
    /// nothing if the file cannot be opened (`error` says why).
    #[func]
    fn about(&mut self, saved: PackedByteArray) -> VarArray {
        match wire::record(saved.as_slice()) {
            Ok(r) => {
                let x = &r.setup;
                let people = x.seats.iter().filter(|s| s.ai == 0).count() as i32;
                let v = [x.number as i32, x.w, x.speed, r.updates as i32, people];
                let mut a = varray![&ints(&v)];
                a.extend(x.seats.iter().map(|s| GString::from(&s.name).to_variant()));
                a
            }
            Err(e) => {
                self.error = e.into();
                VarArray::new()
            }
        }
    }

    fn open(&mut self, setup: server::sim::game::Setup, o: Options, name: &GString) -> bool {
        // The server that runs now must give its port back first.
        self.leave();
        match Host::start(setup, Options { store: self.store.clone(), ..o }) {
            Ok(h) => {
                self.link = Some(h.join());
                self.host = Some(h);
                self.hello(name);
                true
            }
            Err(e) => {
                self.error = GString::from(&e.to_string());
                false
            }
        }
    }

    /// Joins a match on another computer, given as address and port. The connection is made in
    /// the background; if it fails, `poll` gives `lost` with the reason.
    #[func]
    fn join(&mut self, name: GString, address: GString) -> bool {
        self.leave();
        self.link = Some(server::connect(&address.to_string()));
        self.hello(&name);
        true
    }

    /// The open matches of the own network. The first call starts to look, `find_no_more` ends
    /// it. `own` lists the addresses of this computer. For each match: address, name of the host,
    /// started, seats, free seats, map number, size, speed, and whether the versions are equal.
    #[func]
    fn find(&mut self, own: PackedStringArray) -> VarArray {
        let f = self.finder.get_or_insert_with(|| {
            let own: Vec<String> = own.as_slice().iter().map(ToString::to_string).collect();
            lan::Finder::new(&own, lan::PORT)
        });
        f.look()
            .iter()
            .map(|(a, o)| {
                let v = [i32::from(o.started), o.seats, o.free, o.number, o.size, o.speed, i32::from(lan::joinable(o))];
                varray![&GString::from(&a.to_string()), &GString::from(&o.host), &ints(&v)].to_variant()
            })
            .collect()
    }

    #[func]
    fn find_no_more(&mut self) {
        self.finder = None;
    }

    fn hello(&self, name: &GString) {
        let mut o = wire::Out::new(ask::HELLO);
        o.int(server::VERSION);
        o.text(&name.to_string());
        o.text(&self.key.to_string());
        self.say(o.0);
    }

    fn say(&self, m: Vec<u8>) {
        if let Some(l) = &self.link {
            l.send(m);
        }
    }

    #[func]
    fn leave(&mut self) {
        self.link = None;
        self.host = None;
        self.why = GString::new();
        self.known = Known::default();
    }

    #[func]
    fn begin(&self) {
        self.say(vec![ask::START]);
    }

    #[func]
    fn save(&self) {
        self.say(vec![ask::SAVE]);
    }

    #[func]
    fn pace(&self, n: i32) {
        let mut o = wire::Out::new(ask::PACE);
        o.int(n);
        self.say(o.0);
    }

    fn numbers(&self, kind: u8, v: &[i32]) {
        let mut o = wire::Out::new(kind);
        v.iter().for_each(|x| o.int(*x));
        self.say(o.0);
    }

    // Before the match starts: a text for everybody, the mark that the player is ready, another
    // seat, 1 for the computer player and team of a seat, and sending a player away.

    #[func]
    fn talk(&self, text: GString) {
        let mut o = wire::Out::new(ask::TALK);
        o.text(&text.to_string());
        self.say(o.0);
    }

    #[func]
    fn ready(&self, on: bool) {
        self.numbers(ask::READY, &[i32::from(on)]);
    }

    /// In a recording: watches the player of that seat.
    #[func]
    fn sit(&self, seat: i32) {
        self.numbers(ask::SEAT, &[seat]);
    }

    #[func]
    fn set_seat(&self, seat: i32, ai: i32, team: i32) {
        self.numbers(ask::SET, &[seat, ai, team]);
    }

    #[func]
    fn send_away(&self, seat: i32) {
        self.numbers(ask::KICK, &[seat]);
    }

    /// Goes to an update of a recording.
    #[func]
    fn go_to(&self, update: i32) {
        self.numbers(ask::GOTO, &[update]);
    }

    /// Sends a command: the number of the act (`sim::game::cmd::op`), numbers, text.
    #[func]
    fn act(&self, op: i32, a: PackedInt32Array, text: GString) {
        let mut o = wire::Out::new(ask::COMMAND);
        o.int(op);
        o.list(a.as_slice());
        o.text(&text.to_string());
        self.say(o.0);
    }

    /// Asks the server about a rule; the answer comes with `poll` under the same number.
    #[func]
    fn query(&self, id: i32, what: i32, a: PackedInt32Array) {
        let mut o = wire::Out::new(ask::QUERY);
        o.int(id);
        o.int(what);
        o.list(a.as_slice());
        self.say(o.0);
    }

    /// Takes in every message that has arrived, and returns what changed.
    #[func]
    fn poll(&mut self) -> VarDictionary {
        let mut out = VarDictionary::new();
        let mut events = VarArray::new();
        let mut answers = VarArray::new();
        let mut frames = 0;
        self.known.changed.clear();
        self.known.gone.clear();
        self.known.whole = false;
        let mut msgs = Vec::new();
        let mut lost = false;
        let mut closed = false;
        let mut talk = VarArray::new();
        if let Some(l) = &self.link {
            loop {
                match l.from.try_recv() {
                    Ok(m) => msgs.push(m),
                    Err(std::sync::mpsc::TryRecvError::Empty) => break,
                    Err(std::sync::mpsc::TryRecvError::Disconnected) => {
                        lost = true;
                        break;
                    }
                }
            }
        }
        for m in msgs {
            let mut r = Reader { b: &m, i: 0 };
            match r.byte() {
                tell::LOBBY => {
                    let v: [i32; 6] = std::array::from_fn(|_| r.int());
                    out.set("about", &ints(&v));
                    let mut seats = VarArray::new();
                    for _ in 0..r.int().clamp(0, 8) {
                        let v = [r.int(), r.int(), r.int(), r.int()];
                        let name = wire::text(&mut r);
                        seats.push(&varray![&ints(&v), &GString::from(&name)].to_variant());
                    }
                    out.set("lobby", &seats);
                }
                tell::FRAME => {
                    let n = r.int().max(0) as usize;
                    let end = r.i.saturating_add(n).min(m.len());
                    self.known.frame(&m[r.i..end]);
                    r.i = end;
                    frames += 1;
                    for _ in 0..r.int().clamp(0, 1 << 16) {
                        if r.done() {
                            break;
                        }
                        let v = wire::list(&mut r);
                        let t = wire::text(&mut r);
                        events.push(&varray![&ints(&v), &GString::from(&t)].to_variant());
                    }
                }
                tell::ANSWER => {
                    let id = r.int();
                    let v = wire::list(&mut r);
                    let t = wire::text(&mut r);
                    answers.push(&varray![id, &ints(&v), &GString::from(&t)].to_variant());
                }
                tell::WELCOME => {
                    out.set("welcome", r.int());
                    out.set("number", r.int());
                }
                tell::SAVED => {
                    out.set("saved", &PackedByteArray::from(&m[1..]));
                }
                tell::REFUSED => {
                    out.set("refused", &GString::from(&wire::text(&mut r)));
                }
                tell::CLOSED => {
                    let t = wire::text(&mut r);
                    // The first reason is the true one: the end of the connection follows it.
                    if !t.is_empty() && self.why.is_empty() {
                        self.why = GString::from(&t);
                    }
                    closed = true;
                }
                tell::TALK => {
                    let (who, t) = (wire::text(&mut r), wire::text(&mut r));
                    talk.push(&varray![&GString::from(&who), &GString::from(&t)].to_variant());
                }
                tell::LOADING => out.set("loading", r.int()),
                tell::RECORDING => {
                    let v: [i32; 4] = std::array::from_fn(|_| r.int());
                    out.set("recording", &ints(&v));
                }
                _ => {}
            }
        }
        if lost || closed {
            self.link = None;
            if self.why.is_empty() {
                self.why = "The connection to the match ended.".into();
            }
            out.set("lost", &self.why);
        }
        if !talk.is_empty() {
            out.set("talk", &talk);
        }
        let k = &self.known;
        let mut changed = VarArray::new();
        let mut last = std::collections::BTreeSet::new();
        for key in &k.changed {
            if last.insert(*key)
                && let Some(v) = k.items.get(key)
            {
                changed.push(&varray![i32::from(key.0), key.1 as i32, &ints(v)].to_variant());
            }
        }
        let mut gone = VarArray::new();
        for key in &k.gone {
            if !k.items.contains_key(key) {
                gone.push(&varray![i32::from(key.0), key.1 as i32].to_variant());
            }
        }
        out.set("frames", frames);
        out.set("whole", k.whole);
        out.set("tick", k.tick);
        out.set("player", k.player);
        out.set("changed", &changed);
        out.set("gone", &gone);
        out.set("events", &events);
        out.set("answers", &answers);
        out
    }

    // ---- the map ----

    #[func]
    fn size(&self) -> Vector2i {
        Vector2i::new(self.known.grid.w, self.known.grid.h)
    }

    /// Chunks across and down.
    #[func]
    fn chunks(&self) -> Vector2i {
        Vector2i::new(self.known.cols(), self.known.rows())
    }

    /// The chunks whose mesh is out of date; asking clears the list.
    #[func]
    fn dirty(&mut self) -> PackedInt32Array {
        let d: Vec<i32> =
            self.known.dirty.iter().enumerate().filter(|x| *x.1).map(|x| x.0 as i32).collect();
        self.known.dirty.fill(false);
        ints(&d)
    }

    /// Whether stone, metal and crystals are solid shapes or painted. All chunks are out of date then.
    #[func]
    fn solid(&mut self, on: bool) {
        if self.known.solid != on {
            self.known.solid = on;
            self.known.dirty.fill(true);
        }
    }

    /// The arrays of the ground and of the water of a chunk.
    #[func]
    fn mesh(&self, chunk: i32, style: i32, mask: i32) -> VarArray {
        let (g, w) = self.known.mesh(chunk, cut(style, mask));
        varray![&arrays(&g), &arrays(&w)]
    }

    /// The edges of the open space below the surface of a chunk (`Known::edges`).
    #[func]
    fn edges(&self, chunk: i32) -> VarArray {
        arrays(&self.known.edges(chunk))
    }

    /// The space around people in tunnels; `people` holds a cell and a floor for each (`Known::rooms`).
    #[func]
    fn rooms(&self, people: PackedInt32Array, high: i32) -> VarArray {
        let list: Vec<(u32, i32)> =
            people.as_slice().chunks_exact(2).filter(|p| p[0] >= 0).map(|p| (p[0] as u32, p[1])).collect();
        arrays(&self.known.rooms(&list, high))
    }

    /// The bytes of the two textures of sight, or nothing if they have not changed.
    #[func]
    fn sight(&mut self) -> VarArray {
        if !self.known.sight_changed {
            return VarArray::new();
        }
        self.known.sight_changed = false;
        let (a, b) = self.known.sight();
        varray![&PackedByteArray::from(a), &PackedByteArray::from(b)]
    }

    /// The chunks whose plants changed since the last call.
    #[func]
    fn plants_dirty(&mut self) -> PackedInt32Array {
        let d: Vec<i32> =
            self.known.plants.iter().enumerate().filter(|x| *x.1).map(|x| x.0 as i32).collect();
        self.known.plants.fill(false);
        ints(&d)
    }

    /// The needle trees, leaf trees and bushes of a chunk as contents of a MultiMesh.
    #[func]
    fn forest(&self, chunk: i32) -> VarArray {
        let [a, b, c] = look::plants(&self.known, chunk).map(PackedFloat32Array::from);
        varray![&a, &b, &c]
    }

    /// The bytes of the two layers of patterns that the shaders read.
    #[func]
    fn patterns(size: i32) -> VarArray {
        let (a, b) = look::patterns(size.clamp(16, 2048) as usize);
        varray![&PackedByteArray::from(a), &PackedByteArray::from(b)]
    }

    /// The bytes of the pictures of what structures are made of.
    #[func]
    fn surfaces(size: i32) -> VarArray {
        look::surfaces(size.clamp(16, 2048) as usize).iter().map(|v| PackedByteArray::from(v.as_slice()).to_variant()).collect()
    }

    /// Positions of trees and bushes, as x, y, z and size (0 a bush, 1 to 3 a tree).
    #[func]
    fn plants(&self) -> PackedFloat32Array {
        let k = &self.known;
        let mut v = Vec::new();
        for (c, x) in k.cells.iter().enumerate() {
            if x.seen() && (x.tree > 0 || x.forage > 0) {
                let (px, pz) = k.middle(c as u32);
                let s = if x.tree > 0 { f32::from(x.tree.clamp(1, 3)) } else { 0.0 };
                v.extend([px, x.top() as f32 * LEVEL, pz, s, c as f32]);
            }
        }
        PackedFloat32Array::from(v)
    }

    /// The middle of a cell at a floor: ground, water surface, or 16 for the top of a structure.
    #[func]
    fn place(&self, cell: i32, floor: i32) -> Vector3 {
        if !self.on_map(cell) {
            return Vector3::ZERO;
        }
        let (x, z) = self.known.middle(cell.max(0) as u32);
        Vector3::new(x, self.known.height(cell.max(0) as u32, floor), z)
    }

    #[func]
    fn cell_at(&self, x: f32, z: f32) -> i32 {
        self.known.cell_at(x, z).map_or(-1, |c| c as i32)
    }

    /// Cell, floor and cell of the cut plane under a ray, or an empty list.
    #[func]
    fn pick(&self, from: Vector3, dir: Vector3, style: i32, mask: i32) -> PackedInt32Array {
        let v = |p: Vector3| [p.x, p.y, p.z];
        match self.known.pick(v(from), v(dir), cut(style, mask)) {
            Some((c, f, p)) => ints(&[c as i32, f, p as i32]),
            None => ints(&[]),
        }
    }

    /// What the player knows of a cell: known mask, top, water, masonry, fertility, tree, food,
    /// mud, farm, zone, sight, then the 15 materials as they show (6 unknown).
    #[func]
    fn cell(&self, c: i32) -> PackedInt32Array {
        let k = &self.known;
        let Some(x) = k.cells.get(c as usize) else { return ints(&[]) };
        let mut v = vec![
            i32::from(x.known),
            x.top(),
            i32::from(x.water),
            i32::from(x.uw),
            i32::from(x.fert),
            i32::from(x.tree),
            i32::from(x.forage),
            i32::from(x.mud & 1),
            x.farm as i32,
            i32::from(k.zone[c as usize]),
            i32::from(k.vis[c as usize]),
        ];
        v.extend((0..15).map(|l| i32::from(x.show(l))));
        ints(&v)
    }

    /// For each level the open prisms under the surface that the player knows.
    #[func]
    fn hollows(&self) -> PackedInt32Array {
        let mut n = [0; 15];
        for x in &self.known.cells {
            for l in 0..x.top().clamp(0, 15) {
                n[l as usize] += i32::from(x.open(l));
            }
        }
        ints(&n)
    }

    /// The structure on a cell, or 0.
    #[func]
    fn on(&self, c: i32) -> i32 {
        self.known.built.get(&(c as u32)).map_or(0, |b| b.0 as i32)
    }

    #[func]
    fn item(&self, kind: i32, id: i32) -> PackedInt32Array {
        self.known.items.get(&(kind as u8, id as u32)).map_or_else(PackedInt32Array::new, |v| ints(v))
    }

    /// Colours of a small picture of the map, 3 bytes for each cell: the surface, or for a level
    /// from 0 to 14 what is known of that level. `crystal` is the colour of time crystals now.
    #[func]
    fn picture(&self, zones: PackedColorArray, level: i32, crystal: Color) -> PackedByteArray {
        let k = &self.known;
        let shine = [crystal.r, crystal.g, crystal.b].map(|v| (v * 255.0) as i32);
        let mut out = Vec::with_capacity(k.cells.len() * 3);
        for (c, x) in k.cells.iter().enumerate() {
            let t = x.top();
            let g = 60 + t * 11;
            let mut p = if !x.seen() {
                [14, 14, 18]
            } else if (0..15).contains(&level) && level < t {
                // Under the ground: a dug prism is bright, what nobody has looked into dark.
                match x.show(level) {
                    _ if x.water >> level & 1 == 1 => [70, 140, 210],
                    _ if x.open(level) => [245, 190, 120],
                    1 => [70, 48, 32],
                    2 => [120, 120, 126],
                    3 => [150, 100, 60],
                    4 => shine,
                    5 => [150, 146, 136],
                    _ => [30, 36, 48],
                }
            } else if x.water >> t.min(14) & 1 == 1 {
                [120, 170, 205]
            } else if x.tree > 0 {
                [g * 3 / 10, g * 11 / 20, g * 3 / 10]
            } else if x.forage > 0 {
                [250, 60, 70]
            } else {
                match x.show(t - 1) {
                    2 => [g + 40, g + 40, g + 45],
                    3 => [g + 30, g, g - 30],
                    4 => shine,
                    // Grass.
                    1 if x.mud & 2 != 0 => [g * 9 / 10, g * 7 / 10, g * 9 / 20],
                    1 => [g * 7 / 10, g, g * 2 / 5],
                    _ => [g, g, g],
                }
            };
            let z = k.zone[c];
            let edge = z != 255 && k.grid.nbs(c as u32).any(|q| k.zone[q as usize] != z);
            if let Some(o) = zones.get(z as usize).filter(|_| z != 255) {
                let f = if k.built.contains_key(&(c as u32)) || edge { 0.85 } else { 0.18 };
                for (q, v) in p.iter_mut().zip([o.r, o.g, o.b]) {
                    *q = (*q as f32 * (1.0 - f) + v * 255.0 * f) as i32;
                }
            }
            if k.vis[c] >> 15 == 0 {
                p = p.map(|v| v * 3 / 5);
            }
            out.extend(p.map(|v| v.clamp(0, 255) as u8));
        }
        PackedByteArray::from(out)
    }

    // ---- shapes of cells ----

    /// True for a cell of the map. Before the first frame there is no map.
    fn on_map(&self, c: i32) -> bool {
        c >= 0 && (c as usize) < self.known.grid.len()
    }

    #[func]
    fn dist(&self, a: i32, b: i32) -> i32 {
        if !self.on_map(a) || !self.on_map(b) {
            return i32::MAX;
        }
        self.known.grid.dist(a as u32, b as u32)
    }

    #[func]
    fn disc(&self, c: i32, r: i32) -> PackedInt32Array {
        if !self.on_map(c) {
            return PackedInt32Array::new();
        }
        self.known.grid.disc(c as u32, r.clamp(0, 60)).iter().map(|c| *c as i32).collect()
    }

    #[func]
    fn line(&self, a: i32, b: i32) -> PackedInt32Array {
        if !self.on_map(a) || !self.on_map(b) {
            return PackedInt32Array::new();
        }
        self.known.grid.line(a as u32, b as u32).iter().map(|c| *c as i32).collect()
    }

    #[func]
    fn neighbour(&self, c: i32, d: i32) -> i32 {
        if !self.on_map(c) {
            return -1;
        }
        self.known.grid.nb(c as u32, d.rem_euclid(6) as usize).map_or(-1, |c| c as i32)
    }

    #[func]
    fn axial(&self, c: i32) -> Vector2i {
        if !self.on_map(c) {
            return Vector2i::ZERO;
        }
        let (q, r) = self.known.grid.axial(c as u32);
        Vector2i::new(q, r)
    }

    #[func]
    fn of_axial(&self, a: Vector2i) -> i32 {
        self.known.grid.of_axial(a.x, a.y).map_or(-1, |c| c as i32)
    }

    /// An offset of cells turned by steps of 60 degrees clockwise.
    #[func]
    fn turned(&self, a: Vector2i, n: i32) -> Vector2i {
        let (q, r) = grid::turn(a.x, a.y, n.rem_euclid(6) as usize);
        Vector2i::new(q, r)
    }

    #[func]
    fn footprint(&self, kind: i32, c: i32, turn: i32) -> PackedInt32Array {
        let k = KINDS.get(kind as usize).copied().filter(|_| self.on_map(c));
        let v = k.and_then(|k| base::footprint(self.known.grid, k, c as u32, turn.rem_euclid(6) as u8));
        v.unwrap_or_default().iter().map(|c| *c as i32).collect()
    }

    /// The spaces for barracks around a combining center on a cell, except those that have a
    /// structure. For each: its type, the cell of the tube, the middle of the barracks, 1 if it opens
    /// only with the research of three more barracks, and 1 if a barracks fits there as far as the
    /// player knows. A center in dug space has none.
    #[func]
    fn spaces(&self, c: i32) -> PackedInt32Array {
        let k = &self.known;
        if !self.on_map(c) {
            return PackedInt32Array::new();
        }
        let stands = k.built.get(&(c as u32));
        let base = stands.map_or(k.cells[c as usize].top(), |b| b.1);
        let top = |c: u32| k.cells[c as usize].top();
        if stands.is_some() && base < top(c as u32) {
            return PackedInt32Array::new();
        }
        let item = |kind: u8, id: u32| k.items.get(&(kind, id));
        // The player or an ally: the fifth number of a player is the level of the alliance.
        let friend = |p: i32| p == k.player || item(item::PLAYER, p as u32).is_some_and(|v| v.get(4) == Some(&2));
        let free = |c: u32| {
            let x = &k.cells[c as usize];
            let zone = i32::from(k.zone[c as usize]);
            x.seen() && !k.built.contains_key(&c) && x.water >> x.top().min(14) & 1 == 0 && (zone == 255 || friend(zone))
        };
        // The fields of other players, and ruins with crystals.
        let field = |c: u32| item(item::BUILDING, k.cells[c as usize].farm).is_some_and(|v| v[1] != k.player && v[1] != 255);
        let ruins = k.items.range((item::RUIN, 0)..=(item::RUIN, u32::MAX)).map(|x| x.1);
        let ruin = |c: u32| ruins.clone().any(|v| v[CRYSTALS] > 0 && v[5] >= 0 && v[6..].contains(&(c as i32)));
        // The barracks of a center that was destroyed join a new one.
        let old = |x: &base::Plot| {
            k.built.get(&x.cell).and_then(|b| item(item::BUILDING, b.0)).is_some_and(|v| {
                let kind = KINDS.get(v[0] as usize).and_then(|k| k.barracks());
                kind == Some(x.t) && v[1] == k.player && v[2] == x.cell as i32 && v[16] == 0
            })
        };
        let mut out = PackedInt32Array::new();
        for x in base::plots(k.grid, c as u32) {
            // The space of a barracks that stands is no longer shown.
            if stands.is_some() && k.built.contains_key(&x.cell) {
                continue;
            }
            let t = top(x.cell);
            let ground = |c: &u32| free(*c) && !field(*c) && !ruin(*c) && !k.grid.is_edge(*c) && top(*c) == t;
            let fits = (t - base).abs() <= 1
                && free(x.lane)
                && top(x.lane) <= t.max(base)
                && (old(&x) || k.grid.disc(x.cell, 1).iter().all(ground));
            out.extend([x.t as i32, x.lane as i32, x.cell as i32, i32::from(x.second), i32::from(fits)]);
        }
        out
    }

    // ---- tables of the rules ----

    /// Research items: name, text, cost, seconds, branch, items needed before.
    #[func]
    fn techs(&self) -> VarArray {
        TECHS
            .iter()
            .map(|t| {
                let pre: Vec<i32> = t.4.iter().map(|x| *x as i32).collect();
                varray![&GString::from(t.0), &GString::from(t.5), &ints(&t.1), t.2, i32::from(t.3), &ints(&pre)]
                    .to_variant()
            })
            .collect()
    }

    /// Structures: name, cost, seconds of work, height, research item or −1.
    #[func]
    fn kinds(&self) -> VarArray {
        KINDS
            .iter()
            .map(|k| {
                let (c, t, h) = k.data();
                let need = tech_of(*k).map_or(-1, |t: Tech| t as i32);
                varray![&GString::from(&base::kind_name(*k)), &ints(&c), t, h, need].to_variant()
            })
            .collect()
    }

    #[func]
    fn tower_cost(&self, h: i32) -> PackedInt32Array {
        ints(&tower_cost(h.clamp(0, tune::TOWER_H_MAX)))
    }

    #[func]
    fn wall_cost(&self, h: i32, d: i32) -> PackedInt32Array {
        ints(&wall_cost(h.clamp(0, tune::TOWER_H_MAX), d.clamp(0, 15)))
    }
}
