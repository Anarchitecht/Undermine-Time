# Everything that is heard: effects, surroundings and music, all computed by formulas while the
# program runs (synth.gd, music.gd). A thread computes them, so the start does not wait: a sound
# that is not ready yet is left out.
#
# For other scripts:
#   Sound.here                            the one node of this script (main.gd makes it at the start)
#   Sound.here.volume_of("effects")       0.0 to 1.0; kinds: KINDS = "effects", "surroundings", "music"
#   Sound.here.set_volume("music", 0.5)   sets a volume; keep() writes all three to FILE
#   Sound.here.keep()                     call it when a slider is released; set_volume also calls it
#                                         by itself 1 s after the last change
#   Sound.here.rows()                     three finished rows (label and slider) for a menu
#   play("click")                         a sound of the interface, always in the middle and clear
#   play("select"), play("order")         takes the sound of the kind of unit that is selected
#   at("hit_arrow", place, cam)           a sound on the map: quieter with distance to the camera,
#                                         from the left or right, dull if the ground lies between
#   at("blast", place, cam, prisms)       the last number is a size; "fall" takes a kind of structure
# The names are in synth.gd, LIST. Every button clicks by itself.
extends Node

const Synth := preload("res://scripts/synth.gd")
const Music := preload("res://scripts/music.gd")
const Look := preload("res://scripts/look.gd")
const R := preload("res://scripts/rules.gd")
const LH := preload("res://scripts/art.gd").LH
const FILE := "user://sound.cfg"
const KINDS := ["effects", "surroundings", "music"]
const START := {effects = 0.8, surroundings = 0.7, music = 0.55}
const VOICES := 20      # most sounds on the map at once
const CLICKS := 5       # most sounds of the interface at once
const SILENT := -80.0

# What a worker is heard doing, by the number of its order (rules.gd, ORDERS), with the pause in s.
const WORK := {20: ["gather", 0.8], 21: ["chop", 1.0], 22: ["mine", 0.9], 23: ["mine", 0.9], 24: ["mine", 1.1],
	25: ["gather", 1.3], 26: ["hammer", 0.7], 27: ["hammer", 0.8], 28: ["dig", 1.0], 29: ["pour", 1.3],
	30: ["mine", 1.0], 31: ["dig", 1.6], 33: ["crank", 1.1], 34: ["mine", 1.0], 35: ["gather", 1.2], 36: ["splash", 1.3]}

static var here: Node
static var made := {}   # name -> Array of streams; stays when a match ends

var game: Node          # the match on the screen, or null
var volumes := START.duplicate()
var keep_in := 0.0
var clicks: Array[AudioStreamPlayer] = []
var voices: Array[Dictionary] = []      # {p: player, name, worth}
var last := {}
var loops := {}         # name -> {p: player, now: gain, goal: gain}
var muffle: AudioEffectLowPassFilter
var thread: Thread
var quit := false
var lock := Mutex.new()
var wanted := Semaphore.new()
var ready_parts: Array = []
var held := 0.0         # ms by which the start of the program was held up
var made_in := 0        # ms after the start at which the last effect was ready
var first_in := 0       # ms after the start at which the sounds of the interface were ready
# Music: two pairs of players take turns.
var decks: Array = []
var deck := 0
var part := {}
var part_t := 0.0
var fight := 0.0        # how much is fought near the view or against the player, 0 to 1
var tense := 0.0        # follows `fight` slowly
var hush := 0.0         # the music steps back for an alarm or the end of a match
# Surroundings of the point that the camera looks at.
var look_in := 0.0
var trees := 0.0
var wet := 0.0
var below := false
var bird_in := 3.0
var drip_in := 4.0
var workers: Array = []
var workers_in := 0.0
var clock := 0.0
var fell := -1
var fell_at := 0


func _enter_tree() -> void:
	here = self


func _ready() -> void:
	var t0 := Time.get_ticks_usec()
	process_mode = Node.PROCESS_MODE_ALWAYS
	name = "Sound"
	_buses()
	var c := ConfigFile.new()
	if c.load(FILE) == OK:
		for k: String in KINDS:
			volumes[k] = clampf(float(c.get_value("volume", k, START[k])), 0.0, 1.0)
	for k: String in KINDS:
		_apply(k)
	for i in CLICKS:
		var p := AudioStreamPlayer.new()
		p.bus = "Effects"
		add_child(p)
		clicks.append(p)
	for i in VOICES:
		voices.append({p = _flat("Map"), name = "", worth = 0.0})
	for n: String in Synth.LOOPS:
		loops[n] = {p = _flat("Surroundings" if n == "deep" else ("Surface" if n in ["wind", "leaves", "water"] else "Map")), now = 0.0, goal = 0.0}
	for i in 2:
		var pair := []
		for k in 2:
			var p := AudioStreamPlayer.new()
			p.bus = "Music"
			add_child(p)
			pair.append(p)
		decks.append(pair)
	get_tree().node_added.connect(_seen)
	thread = Thread.new()
	thread.start(_compute.bind(randi()), Thread.PRIORITY_LOW)
	held = (Time.get_ticks_usec() - t0) / 1000.0


func _exit_tree() -> void:
	keep_in = 0.0 if keep_in <= 0.0 else -1.0
	if keep_in < 0.0:
		keep()
	quit = true
	wanted.post()
	if thread != null and thread.is_started():
		thread.wait_to_finish()
	for p: Dictionary in voices + loops.values():
		p.p.stop()
	if here == self:
		here = null


# The buses. Effects holds the interface and Map; Map holds what the player hears clearly, Below
# what lies behind ground. Surroundings holds the depth and Surface, which is dull seen from below. A limiter keeps the sum of all from clipping.
func _buses() -> void:
	if AudioServer.get_bus_index("Effects") >= 0:
		muffle = AudioServer.get_bus_effect(AudioServer.get_bus_index("Surface"), 0)
		return
	for d: Array in [["Effects", "Master"], ["Map", "Effects"], ["Below", "Effects"], ["Surroundings", "Master"], ["Surface", "Surroundings"], ["Music", "Master"]]:
		AudioServer.add_bus()
		var i := AudioServer.bus_count - 1
		AudioServer.set_bus_name(i, d[0])
		AudioServer.set_bus_send(i, d[1])
	var hall := AudioEffectReverb.new()
	hall.room_size = 0.75
	hall.damping = 0.6
	hall.wet = 0.18
	hall.dry = 0.92
	hall.hipass = 0.15
	AudioServer.add_bus_effect(AudioServer.get_bus_index("Music"), hall)
	var air := AudioEffectReverb.new()
	air.room_size = 0.35
	air.damping = 0.8
	air.wet = 0.06
	air.dry = 0.97
	AudioServer.add_bus_effect(AudioServer.get_bus_index("Map"), air)
	var dull := AudioEffectLowPassFilter.new()
	dull.cutoff_hz = 480.0
	dull.resonance = 0.3
	AudioServer.add_bus_effect(AudioServer.get_bus_index("Below"), dull)
	muffle = AudioEffectLowPassFilter.new()
	muffle.cutoff_hz = 20000.0
	muffle.resonance = 0.3
	AudioServer.add_bus_effect(AudioServer.get_bus_index("Surface"), muffle)
	var limit := AudioEffectHardLimiter.new()
	limit.ceiling_db = -1.0
	limit.release = 0.15
	AudioServer.add_bus_effect(0, limit)


# A player whose place on the screen sets left and right, and nothing else.
func _flat(bus: String) -> AudioStreamPlayer2D:
	var p := AudioStreamPlayer2D.new()
	p.bus = bus
	p.max_distance = 1.0e7
	p.panning_strength = 1.8
	add_child(p)
	return p


# ---- volumes ----

func volume_of(kind: String) -> float:
	return volumes[kind]


func set_volume(kind: String, v: float) -> void:
	volumes[kind] = clampf(v, 0.0, 1.0)
	keep_in = 1.0
	_apply(kind)


func keep() -> void:
	keep_in = 0.0
	var c := ConfigFile.new()
	for k: String in KINDS:
		c.set_value("volume", k, volumes[k])
	c.save(FILE)


# The middle of a slider is about half as loud as its end.
func _apply(kind: String) -> void:
	var i := AudioServer.get_bus_index(kind.capitalize())
	var v: float = volumes[kind]
	AudioServer.set_bus_mute(i, v <= 0.001)
	AudioServer.set_bus_volume_db(i, linear_to_db(maxf(v * v, 0.0001)))


# A label and a slider for each kind of sound.
func rows() -> Array:
	var out := []
	for k: String in KINDS:
		var s := HSlider.new()
		s.max_value = 1.0
		s.step = 0.05
		s.value = volumes[k]
		s.custom_minimum_size.x = 160
		s.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		s.focus_mode = Control.FOCUS_NONE
		s.value_changed.connect(func(v: float) -> void:
			set_volume(k, v)
			if k == "effects":
				play("select_worker"))
		var l := Look.label(k.capitalize())
		l.custom_minimum_size.x = 110
		out.append(Look.row([l, s]))
	return out


# ---- the thread ----

func _compute(seed_number: int) -> void:
	var t0 := Time.get_ticks_msec()
	Synth.prepare()
	var synth := Synth.new()
	for n: String in Synth.LIST:
		if n == "whip" and first_in == 0:
			first_in = Time.get_ticks_msec() - t0
		lock.lock()
		var done: bool = made.has(n)
		lock.unlock()
		if done:
			continue
		var list := []
		for v in Synth.LIST[n][0]:
			if quit:
				return
			list.append(synth.sound(n, v))
		lock.lock()
		made[n] = list
		lock.unlock()
	made_in = Time.get_ticks_msec() - t0
	var music := Music.new(seed_number, func() -> bool: return quit)
	while not quit:
		var p := music.next()
		if quit or p.is_empty():
			return
		lock.lock()
		ready_parts.append(p)
		var enough := ready_parts.size() >= 2
		lock.unlock()
		if enough:
			wanted.wait()


func _stream(n: String) -> AudioStream:
	lock.lock()
	var list: Array = made.get(n, [])
	lock.unlock()
	return null if list.is_empty() else list[randi() % list.size()]


# ---- single sounds ----

func _seen(n: Node) -> void:
	if n is BaseButton:
		n.pressed.connect(play.bind("click"))


# False if the same sound started a moment ago.
func _free(n: String) -> bool:
	var now := Time.get_ticks_msec()
	if now - int(last.get(n, -100000)) < Synth.LIST[n][4]:
		return false
	last[n] = now
	return true


func play(n: String, gain := 1.0) -> void:
	if n == "select" or n == "order":
		n = _own(n)
	if not Synth.LIST.has(n):
		return
	var s := _stream(n)
	if s == null or not _free(n):
		return
	if n in ["win", "lose"]:
		hush = 7.0
	elif n == "alarm":
		hush = 1.8
		fight = maxf(fight, 0.7)
	elif n == "rewind":
		hush = 3.0
	var p := clicks[0]
	for q in clicks:
		if not q.playing:
			p = q
			break
		if q.get_playback_position() > p.get_playback_position():
			p = q
	p.stream = s
	p.volume_db = linear_to_db(clampf(gain, 0.001, 1.5))
	p.pitch_scale = 1.0 if n in ["win", "lose", "alarm", "done", "rewind"] else randf_range(0.97, 1.03)
	p.play()


# The sound of the largest part of the selection.
func _own(n: String) -> String:
	if not is_instance_valid(game):
		return n
	if game.selection.is_empty():
		return "select_building" if n == "select" and game.chosen != 0 else n
	var count := {}
	for id: int in game.selection.slice(0, 60):
		if not game.units.has(id):
			continue
		var v: PackedInt32Array = game.units[id].v
		var k := "worker"
		if v[12] & R.FLIES:
			k = "glider"
		elif v[1] == 2:
			k = "spy"
		elif v[1] == 1:
			k = "brute" if mini(v[2], mini(v[3], v[4])) > 0 else ["melee", "magic", "ranged"][0 if v[2] >= v[3] and v[2] >= v[4] else (1 if v[3] >= v[4] else 2)]
		count[k] = count.get(k, 0) + 1
	var best := ""
	for k: String in count:
		if best == "" or count[k] > count[best]:
			best = k
	return n if best == "" else "%s_%s" % [n, best]


# How loud a place is heard, from 0 to 1: 1 at the point the camera looks at.
func _near(p: Vector3, cam: Camera3D) -> float:
	var t: Vector3 = cam.get("target")
	var far: float = cam.get("dist")
	var d := Vector2(p.x - t.x, p.z - t.z).length()
	return clampf(sqrt(30.0 / maxf(far, 14.0)), 0.5, 1.3) / (1.0 + pow(d / (7.0 + far * 0.45), 2.0))


func _on_screen(p: Vector3, cam: Camera3D) -> Vector2:
	var s := get_viewport().get_visible_rect().size
	if cam.is_position_behind(p):
		return s * 0.5
	return cam.unproject_position(p).clamp(Vector2.ZERO, s)


# True if a place lies under ground, for example in a tunnel.
func _under(p: Vector3) -> bool:
	if not is_instance_valid(game) or game.bridge == null:
		return false
	var c: int = game.bridge.cell_at(p.x, p.z)
	if c < 0:
		return false
	var v: PackedInt32Array = game.bridge.cell(c)
	return v.size() > 1 and p.y < (v[1] - 0.6) * LH


func at(n: String, p: Vector3, cam: Camera3D, size := 0) -> void:
	if p == Vector3.INF:
		return
	var pitch := randf_range(0.93, 1.07)
	var loud := 1.0
	match n:
		"blast":
			# Up to 11 prisms, up to 44, more. Within each, the pitch goes down with the size.
			var i := 0 if size < 12 else (1 if size < 45 else 2)
			n = ["blast_small", "blast_medium", "blast_large"][i]
			pitch = clampf(pow([5.0, 24.0, 90.0][i] / maxf(1.0, size), 0.15), 0.75, 1.25) * randf_range(0.97, 1.03)
			loud = [1.0, 1.0, 1.15][i]
			fight = minf(1.0, fight + 0.35)
		"fall":
			# Walls, gates and pumps are small.
			n = "fall_small" if size in [R.K.WALL, R.K.GATE, R.K.PUMP, R.K.SLUICE] else "fall_large"
			fight = minf(1.0, fight + 0.15)
		"whip", "spell", "arrow", "death":
			fight = minf(1.0, fight + 0.05 * _near(p, cam))
	# A blast and a cave-in are heard from farther away.
	var g := _near(p, cam)
	if Synth.LIST[n][2] >= 7:
		g = sqrt(g)
	g *= loud
	if g < 0.06:
		return
	_voice(n, g, _on_screen(p, cam), pitch, "Below" if _under(p) != below else "Map")


# A structure falls. If the ground under it gave way, the simulation tells the fall twice for the
# same cell; a tower that only sinks is told once and still stands.
func fall(cell: int, kind: int, p: Vector3, cam: Camera3D) -> void:
	var now := Time.get_ticks_msec()
	if game.bridge.on(cell) != 0 or (cell == fell and now - fell_at < 60):
		at("cave", p, cam)
	else:
		at("fall", p, cam, kind)
	fell = cell
	fell_at = now


# Soil slides: up to 3 prisms trickle, more make the sound of a cave-in.
func slide(prisms: int, p: Vector3, cam: Camera3D) -> void:
	at("cave" if prisms >= 4 else "pour", p, cam)


func _voice(n: String, gain: float, spot: Vector2, pitch: float, bus := "Map") -> void:
	var s := _stream(n)
	if s == null:
		return
	var rule: Array = Synth.LIST[n]
	var worth: float = rule[2] + gain
	var same := 0
	var weakest: Dictionary = {}
	var pick: Dictionary = {}
	for v: Dictionary in voices:
		if not v.p.playing:
			pick = v
			continue
		if v.name == n:
			same += 1
		# A sound that has played for a while gives way more easily.
		v.now = v.worth - v.p.get_playback_position() * 2.0
		if weakest.is_empty() or v.now < weakest.now:
			weakest = v
	if same >= rule[3]:
		return
	if pick.is_empty():
		if weakest.is_empty() or weakest.now >= worth:
			return
		pick = weakest
	if not _free(n):
		return
	pick.name = n
	pick.worth = worth
	var p: AudioStreamPlayer2D = pick.p
	p.stream = s
	p.bus = bus
	p.position = spot
	p.volume_db = linear_to_db(clampf(gain, 0.001, 1.5))
	p.pitch_scale = pitch
	p.play()


# ---- every picture ----

func _process(delta: float) -> void:
	delta = minf(delta, 0.25)
	clock += delta
	if keep_in > 0.0:
		keep_in -= delta
		if keep_in <= 0.0:
			keep()
	var on: bool = is_instance_valid(game) and not game.is_queued_for_deletion() and game.started and game.me.size() > 18 and game.cam != null
	if on:
		_surroundings(delta)
		_work(delta)
		if game.me[18] == 1:
			fight = maxf(fight, 0.55)
	else:
		for n: String in loops:
			loops[n].goal = 0.0
		fight = 0.0
	_fade(delta)
	_music(delta)


func _surroundings(delta: float) -> void:
	var cam: Camera3D = game.cam
	var high: float = clampf(cam.dist / 60.0, 0.0, 1.0)
	below = game.land.style != 0 and game.land.high() < 7
	look_in -= delta
	if look_in <= 0.0:
		look_in = 0.7
		_look_around(cam)
	var gust := 0.75 + 0.25 * sin(clock * 0.21) * sin(clock * 0.083 + 1.0)
	loops.wind.goal = lerpf(0.5, 1.1, high) * gust
	loops.leaves.goal = trees * (1.0 - high * 0.6) * gust
	loops.water.goal = wet * (1.0 - high * 0.6)
	loops.deep.goal = 1.0 if below else 0.0
	muffle.cutoff_hz = lerpf(muffle.cutoff_hz, 350.0 if below else 20000.0, 1.0 - exp(-5.0 * delta))
	if below:
		# Wind and trees above are weak and dull; the depth and its drops are clear.
		loops.wind.goal *= 0.35
		loops.leaves.goal = 0.0
		drip_in -= delta
		if drip_in <= 0.0:
			drip_in = randf_range(2.0, 7.0)
			_voice("drip", randf_range(0.4, 1.0), _anywhere(), randf_range(0.8, 1.25), "Surroundings")
	else:
		bird_in -= delta * trees
		if bird_in <= 0.0:
			bird_in = randf_range(1.5, 7.0)
			if fight < 0.5:
				_voice("bird", randf_range(0.35, 1.0) * (1.0 - high * 0.6), _anywhere(), randf_range(0.88, 1.12), "Surface")


func _anywhere() -> Vector2:
	return get_viewport().get_visible_rect().size * Vector2(randf(), 0.5)


# Counts trees and water around the point the camera looks at, on 61 cells, and looks for things
# that sound all the time.
func _look_around(cam: Camera3D) -> void:
	var b: Object = game.bridge
	var t: Vector3 = cam.get("target")
	var n := 0
	var tree := 0.0
	var water := 0.0
	for i in 61:
		# Points on a spiral with equal shares of the area, 9 cells wide.
		var d := 9.0 * sqrt(i / 61.0)
		var c: int = b.cell_at(t.x + d * cos(i * 2.4), t.z + d * sin(i * 2.4))
		if c < 0:
			continue
		var v: PackedInt32Array = b.cell(c)
		if v.size() < 11 or v[0] == 0:
			continue
		n += 1
		tree += 1.0 if v[5] > 0 else 0.0
		if v[2] != 0 and v[2] >> mini(v[1], 14) & 1 == 1:
			water += 1.6 - d / 9.0
	trees = clampf(tree / maxf(1.0, n) * 3.5, 0.0, 1.0)
	wet = clampf(water / maxf(1.0, n) * 5.0, 0.0, 1.0)
	_nearest("hum", game.table(R.It.PORTAL), cam)
	_nearest("crawl", game.table(R.It.WORM), cam)
	if loops.crawl.goal > 0.2 and randf() < 0.12:
		_voice("worm", loops.crawl.goal, loops.crawl.p.position, randf_range(0.85, 1.1))
	for id: int in game.table(R.It.CHARGE):
		var v: PackedInt32Array = game.table(R.It.CHARGE)[id]
		if v[1] == 1:
			at("tick", game.place(v[4], b.cell(v[4])[1]), cam)


func _nearest(n: String, list: Dictionary, cam: Camera3D) -> void:
	var best := 0.0
	for id: int in list:
		var node: Node3D = game.things.get("%d:%d" % [R.It.PORTAL if n == "hum" else R.It.WORM, id])
		if node == null:
			continue
		var g := _near(node.position, cam)
		if g > best:
			best = g
			loops[n].p.position = _on_screen(node.position, cam)
	loops[n].goal = best if best > 0.08 else 0.0


# The workers near the camera are heard at their work, at most 6 of them, and gliders in flight.
func _work(delta: float) -> void:
	var cam: Camera3D = game.cam
	workers_in -= delta
	if workers_in <= 0.0:
		workers_in = 0.6
		var t: Vector3 = cam.get("target")
		var reach: float = 9.0 + cam.get("dist") * 0.4
		var old := {}
		for w: Array in workers:
			old[w[0]] = w[1]
		workers.clear()
		var fly := 0.0
		var burn := 0.0
		for id: int in game.units:
			var u: Dictionary = game.units[id]
			var fl: int = u.v[12]
			if fl & (R.WORKS | R.FLIES) == 0 or fl & (R.HIDDEN | R.FROZEN):
				continue
			var p: Vector3 = u.node.position
			if absf(p.x - t.x) > reach or absf(p.z - t.z) > reach:
				continue
			if fl & R.FLIES:
				var g := _near(p, cam)
				if g > fly:
					fly = g
					loops.glider.p.position = _on_screen(p, cam)
			elif u.v.size() > 19 and u.v[19] == 32:
				burn = maxf(burn, _near(p, cam))
				loops.fire.p.position = _on_screen(p, cam)
			elif u.v[1] == 0:
				workers.append([id, old.get(id, clock + randf() * 0.9)])
		loops.glider.goal = fly
		loops.fire.goal = burn
		if workers.size() > 6:
			workers.shuffle()
			workers.sort_custom(func(a: Array, b: Array) -> bool: return old.has(a[0]) and not old.has(b[0]))
			workers.resize(6)
	if game.status[0] >= 0:
		return
	for w: Array in workers:
		if clock < w[1] or not game.units.has(w[0]):
			continue
		var u: Dictionary = game.units[w[0]]
		if u.v[12] & R.WORKS == 0:
			continue
		# The order of a unit of another player is not known: it digs or builds.
		var kind: Array = WORK.get(u.v[19] if u.v.size() > 19 else (28 if w[0] % 2 == 0 else 26), WORK[28])
		w[1] = clock + kind[1] * randf_range(0.85, 1.25)
		at(kind[0], u.node.position, cam)


# Loops start and stop by themselves; their volume changes slowly.
func _fade(delta: float) -> void:
	for n: String in loops:
		var l: Dictionary = loops[n]
		var p: AudioStreamPlayer2D = l.p
		l.now = move_toward(l.now, l.goal, delta * 0.7)
		if l.now <= 0.002:
			if p.playing:
				p.stop()
			continue
		if not p.playing:
			var s := _stream(n)
			if s == null:
				continue
			p.stream = s
			if n in ["wind", "leaves", "water", "deep"]:
				p.position = get_viewport().get_visible_rect().size * 0.5
			p.play(randf() * s.get_length())
		p.volume_db = linear_to_db(clampf(l.now, 0.001, 1.5))


# ---- music ----

# The calm and the tense recording of a part run side by side. The next part starts when the bars
# of this one end, while its last tones still fade.
func _music(delta: float) -> void:
	# A fight is heard in the music after about 2 s, and fades from it in about 20 s.
	fight = maxf(0.0, fight - delta * 0.06)
	tense = move_toward(tense, smoothstep(0.12, 0.6, fight), delta * (0.4 if fight > 0.12 else 0.09))
	hush = maxf(0.0, hush - delta)
	part_t += delta
	var pair: Array = decks[deck]
	var over := part.is_empty()
	if not over:
		over = part_t >= part.length
		if pair[1].playing:
			over = pair[1].get_playback_position() + AudioServer.get_time_since_last_mix() >= part.length - 0.01
			part_t = pair[1].get_playback_position()
	if over:
		lock.lock()
		var p: Dictionary = {} if ready_parts.is_empty() else ready_parts.pop_front()
		lock.unlock()
		if not p.is_empty():
			wanted.post()
			deck = 1 - deck
			part = p
			part_t = 0.0
			decks[deck][0].stream = p.calm
			decks[deck][1].stream = p.tense
			for k in 2:
				_deck_volume(decks[deck], k)
				decks[deck][k].play()
	for d: Array in decks:
		for k in 2:
			_deck_volume(d, k)


func _deck_volume(d: Array, k: int) -> void:
	var g := cos(tense * PI * 0.5 * 0.7) if k == 0 else sin(tense * PI * 0.5)
	g *= lerpf(1.0, 0.25, smoothstep(0.0, 1.0, hush))
	var p: AudioStreamPlayer = d[k]
	p.volume_db = lerpf(p.volume_db, linear_to_db(g), 0.2) if g > 0.002 and p.volume_db > -60.0 else (linear_to_db(g) if g > 0.002 else SILENT)
