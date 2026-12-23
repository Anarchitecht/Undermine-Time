# Computes every sound effect from formulas, so that the game holds no recorded file.
# A buffer is a PackedFloat32Array of samples between −1 and 1. The functions of the first part
# add one tone or one noise to a buffer; `make` builds a named sound from them.
extends RefCounted

const RATE := 22050
const TABLE := 2048
const MASK := TABLE - 1
const NOISE := 65536
const NOISE_MASK := NOISE - 1

# name: [variants, loudness in dB, priority 0 to 9, most voices at once, shortest gap in ms]
# The loudness is the root mean square of the loudest 0.2 s, with low tones counted less.
const LIST := {
	# Interface. These are computed first.
	click = [1, -29.0, 9, 1, 45], select = [1, -26.0, 9, 1, 60], order = [1, -26.0, 9, 1, 60],
	no = [1, -26.0, 9, 1, 120], place = [1, -23.0, 9, 1, 60], alarm = [1, -17.0, 9, 1, 1500],
	done = [1, -23.0, 9, 1, 300], chat = [1, -26.0, 9, 1, 200],
	select_worker = [2, -26.0, 9, 1, 60], select_melee = [2, -25.0, 9, 1, 60], select_magic = [2, -26.0, 9, 1, 60],
	select_ranged = [2, -25.0, 9, 1, 60], select_spy = [2, -27.0, 9, 1, 60], select_brute = [2, -23.0, 9, 1, 60],
	select_building = [1, -25.0, 9, 1, 60], select_glider = [1, -26.0, 9, 1, 60],
	order_worker = [2, -26.0, 9, 1, 60], order_melee = [2, -25.0, 9, 1, 60], order_magic = [2, -26.0, 9, 1, 60],
	order_ranged = [2, -25.0, 9, 1, 60], order_spy = [2, -27.0, 9, 1, 60], order_brute = [2, -23.0, 9, 1, 60],
	order_glider = [1, -26.0, 9, 1, 60],
	# Fights.
	whip = [3, -21.0, 5, 4, 40], spell = [3, -23.0, 5, 4, 40], arrow = [3, -23.0, 5, 4, 40],
	hit_whip = [2, -23.0, 5, 4, 40], hit_spell = [2, -23.0, 5, 4, 40], hit_arrow = [2, -23.0, 5, 4, 40],
	hit_stone = [2, -22.0, 5, 3, 60],
	death = [3, -21.0, 6, 4, 50],
	blast_small = [1, -15.0, 8, 3, 60], blast_medium = [1, -13.0, 8, 3, 60], blast_large = [1, -11.0, 9, 2, 60],
	fall_small = [1, -19.0, 7, 3, 80], fall_large = [1, -15.0, 8, 3, 80],
	cave = [2, -17.0, 7, 3, 150], stasis = [1, -20.0, 7, 2, 100],
	# Work.
	dig = [4, -28.0, 2, 3, 70], mine = [4, -28.0, 2, 3, 70], chop = [4, -27.0, 2, 3, 70],
	hammer = [4, -28.0, 2, 3, 70], pour = [2, -30.0, 2, 2, 120], gather = [3, -31.0, 1, 2, 120],
	crank = [2, -29.0, 2, 2, 120], splash = [2, -27.0, 3, 2, 120],
	launch = [1, -23.0, 4, 2, 100], land = [1, -23.0, 4, 2, 100], tick = [1, -29.0, 6, 2, 200],
	# Time.
	rewind = [1, -17.0, 9, 1, 300], portal = [1, -20.0, 7, 2, 80], worm = [2, -18.0, 7, 2, 400],
	# The end of a match.
	win = [1, -18.0, 9, 1, 1000], lose = [1, -17.0, 9, 1, 1000],
	# Birds: single calls, played at random moments near trees.
	bird = [6, -31.0, 1, 2, 200], drip = [3, -31.0, 1, 2, 200],
	# Loops.
	wind = [1, -33.0, 0, 1, 0], leaves = [1, -34.0, 0, 1, 0], water = [1, -31.0, 0, 1, 0], deep = [1, -27.0, 0, 1, 0],
	fire = [1, -29.0, 0, 1, 0], glider = [1, -28.0, 0, 1, 0], hum = [1, -22.0, 0, 1, 0], crawl = [1, -24.0, 0, 1, 0],
}
const LOOPS := ["wind", "leaves", "water", "deep", "fire", "glider", "hum", "crawl"]

static var pure: PackedFloat32Array
static var warm: PackedFloat32Array
static var bright: PackedFloat32Array
static var noise: PackedFloat32Array

var r := RandomNumberGenerator.new()


# The tables: one period of 3 wave forms, and random numbers. Call it once before the rest.
static func prepare() -> void:
	if noise.size() == NOISE:
		return
	pure = wave([1.0])
	warm = wave([1.0, 0.42, 0.22, 0.10, 0.05])
	bright = wave([1.0, 0.55, 0.42, 0.30, 0.22, 0.17, 0.12, 0.09, 0.06, 0.04])
	var g := RandomNumberGenerator.new()
	g.seed = 5
	var n := PackedFloat32Array()
	n.resize(NOISE)
	for i in NOISE:
		n[i] = g.randf() * 2.0 - 1.0
	noise = n


static func wave(parts: Array) -> PackedFloat32Array:
	var t := PackedFloat32Array()
	t.resize(TABLE)
	for k in parts.size():
		var a: float = parts[k]
		var w := TAU * (k + 1) / TABLE
		for i in TABLE:
			t[i] += sin(w * i) * a
	return t


static func room(seconds: float) -> PackedFloat32Array:
	var b := PackedFloat32Array()
	b.resize(int(seconds * RATE))
	return b


# ---- parts of a sound ----

# A tone that starts at `at`, glides from f0 to f1 (Hz) and falls to a thousandth in `fall` s.
static func tone(b: PackedFloat32Array, at: float, length: float, f0: float, f1: float, amp: float, rise := 0.003, fall := 0.3, shape := pure) -> void:
	var first := int(at * RATE)
	var n := mini(int(length * RATE), b.size() - first)
	if n <= 0:
		return
	var step := f0 * TABLE / RATE
	var glide := pow(f1 / f0, 1.0 / n)
	var x := 0.0
	var e := amp
	var d := exp(-6.9 / (fall * RATE))
	var up := maxf(1.0, rise * RATE)
	var out := minf(300.0, n * 0.3)
	for i in n:
		var v := shape[int(x) & MASK] * e
		if i < up:
			v *= i / up
		if n - i < out:
			v *= (n - i) / out
		b[first + i] += v
		x += step
		step *= glide
		e *= d


# Noise between two frequencies. The upper one glides from top0 to top1.
static func hiss(b: PackedFloat32Array, at: float, length: float, low: float, top0: float, top1: float, amp: float, rise := 0.003, fall := 0.3, from := 0) -> void:
	var first := int(at * RATE)
	var n := mini(int(length * RATE), b.size() - first)
	if n <= 0:
		return
	var k := 1.0 - exp(-TAU * top0 / RATE)
	var k1 := 1.0 - exp(-TAU * top1 / RATE)
	var glide := pow(k1 / k, 1.0 / n)
	var h := 1.0 - exp(-TAU * low / RATE)
	var p := 0.0
	var q := 0.0
	var s := 0.0
	var e := amp
	var d := exp(-6.9 / (fall * RATE))
	var up := maxf(1.0, rise * RATE)
	var out := minf(300.0, n * 0.3)
	for i in n:
		p += (noise[(from + i) & NOISE_MASK] - p) * k
		q += (p - q) * k
		s += (q - s) * h
		var v := (q - s) * e
		if i < up:
			v *= i / up
		if n - i < out:
			v *= (n - i) / out
		b[first + i] += v
		k *= glide
		e *= d


# Noise near one frequency that glides from f0 to f1. A small `width` gives a whistle.
static func whoosh(b: PackedFloat32Array, at: float, length: float, f0: float, f1: float, width: float, amp: float, from := 0) -> void:
	var first := int(at * RATE)
	var n := mini(int(length * RATE), b.size() - first)
	var w := 2.0 * sin(PI * f0 / RATE)
	var glide := pow(sin(PI * f1 / RATE) / sin(PI * f0 / RATE), 1.0 / maxi(1, n))
	var low := 0.0
	var band := 0.0
	for i in n:
		low += w * band
		band += w * (noise[(from + i) & NOISE_MASK] - low - width * band)
		var s := sin(PI * i / n)
		b[first + i] += band * width * amp * s * s
		w *= glide


# A struck body: partials at multiples of f, the higher ones die sooner.
static func struck(b: PackedFloat32Array, at: float, f: float, ratios: Array, amp: float, fall: float) -> void:
	for i in ratios.size():
		var k: float = ratios[i]
		var t := fall / (1.0 + 0.6 * i)
		tone(b, at, minf(t * 1.1, 6.0), f * k, f * k, amp / (1.0 + 0.7 * i), 0.0008, t)


# Many short pieces that fall at random moments, fewer towards the end.
func rattle(b: PackedFloat32Array, at: float, length: float, count: int, f0: float, f1: float, amp: float) -> void:
	for i in count:
		var k := pow(r.randf(), 1.7)
		var f := lerpf(f0, f1, r.randf())
		var t := at + k * length
		hiss(b, t, 0.07, f * 0.5, f * 1.6, f, amp * (1.0 - 0.7 * k) * r.randf_range(0.4, 1.0), 0.001, 0.06, r.randi())
		if i % 3 == 0:
			tone(b, t, 0.05, f * 0.7, f * 0.6, amp * 0.25 * (1.0 - k), 0.001, 0.05)


# ---- finishing ----

# The root mean square of the loudest `span` seconds. Tones below about 150 Hz count less, as in
# the ear.
static func loudness(b: PackedFloat32Array, span := 0.2) -> float:
	var n := maxi(1, int(span * RATE / 4.0))
	var k := 1.0 - exp(-TAU * 150.0 / RATE)
	var s := 0.0
	var part := 0.0
	var best := 0.0
	var parts: Array[float] = [0.0, 0.0, 0.0, 0.0]
	var c := 0
	for i in b.size():
		s += (b[i] - s) * k
		var v := b[i] - s * 0.8
		part += v * v
		if (i + 1) % n == 0 or i == b.size() - 1:
			parts[c % 4] = part
			c += 1
			best = maxf(best, parts[0] + parts[1] + parts[2] + parts[3])
			part = 0.0
	return sqrt(best / (n * 4.0))


# Brings a sound to its loudness. Peaks above 0.6 are bent so that none passes 0.9.
static func level(b: PackedFloat32Array, db: float) -> void:
	var now := loudness(b)
	if now < 0.000001:
		return
	var g := db_to_linear(db) / now
	for i in b.size():
		var v := b[i] * g
		var a := absf(v)
		if a > 0.6:
			a = 0.6 + 0.3 * (1.0 - exp((0.6 - a) / 0.3))
			v = a if v > 0.0 else -a
		b[i] = v


# Cuts silence from the end and lets the last 6 ms fall to 0.
static func trim(b: PackedFloat32Array) -> PackedFloat32Array:
	var n := b.size()
	while n > 400 and absf(b[n - 1]) < 0.0006:
		n -= 1
	b = b.slice(0, n)
	for i in mini(132, n):
		b[n - 1 - i] *= i / 132.0
	return b


# Joins the end of a buffer to its start: the last `over` seconds are blended into the first.
static func closed(b: PackedFloat32Array, over: float) -> PackedFloat32Array:
	var k := int(over * RATE)
	var n := b.size() - k
	for i in k:
		var t := (i + 0.5) / k * PI * 0.5
		b[i] = b[i] * sin(t) + b[n + i] * cos(t)
	return b.slice(0, n)


static func stream(b: PackedFloat32Array, loop := false) -> AudioStreamWAV:
	var d := PackedByteArray()
	d.resize(b.size() * 2)
	for i in b.size():
		d.encode_s16(i * 2, int(b[i] * 32767.0))
	var s := AudioStreamWAV.new()
	s.format = AudioStreamWAV.FORMAT_16_BITS
	s.mix_rate = RATE
	s.data = d
	if loop:
		s.loop_mode = AudioStreamWAV.LOOP_FORWARD
		s.loop_begin = 0
		s.loop_end = b.size()
	return s


func sound(name: String, variant: int) -> AudioStreamWAV:
	r.seed = hash(name) + variant * 977
	var b := make(name, variant)
	var loop := name in LOOPS
	if not loop:
		b = trim(b)
	level(b, LIST[name][1])
	return stream(b, loop)


# ---- the sounds ----

const WOOD := [1.0, 2.57, 4.1]
const METAL := [1.0, 2.76, 5.40, 8.93]
const STONE := [1.0, 1.83, 3.17]
const BELL := [1.0, 2.0, 3.01, 4.2]

func make(name: String, v: int) -> PackedFloat32Array:
	var any := r.randi() & NOISE_MASK
	var b: PackedFloat32Array
	match name:
		"click":
			b = room(0.06)
			struck(b, 0.0, 1150.0, WOOD, 0.4, 0.05)
		"select":
			b = room(0.16)
			tone(b, 0.0, 0.14, 520, 660, 0.4, 0.004, 0.14, warm)
		"order":
			b = room(0.18)
			tone(b, 0.0, 0.16, 440, 330, 0.4, 0.004, 0.16, warm)
		"no":
			b = room(0.28)
			tone(b, 0.0, 0.11, 185, 180, 0.4, 0.004, 0.25, bright)
			tone(b, 0.12, 0.15, 139, 135, 0.4, 0.004, 0.25, bright)
		"place":
			b = room(0.32)
			tone(b, 0.0, 0.28, 150, 78, 0.7, 0.002, 0.24)
			struck(b, 0.0, 430.0, WOOD, 0.25, 0.10)
			hiss(b, 0.01, 0.2, 200, 1800, 500, 0.5, 0.002, 0.18, any)
		"done":
			b = room(1.5)
			struck(b, 0.0, 523.25, BELL, 0.4, 0.9)
			struck(b, 0.13, 659.25, BELL, 0.35, 0.9)
			struck(b, 0.26, 783.99, BELL, 0.35, 1.2)
		"chat":
			b = room(0.5)
			struck(b, 0.0, 880.0, WOOD, 0.3, 0.2)
			struck(b, 0.09, 1174.7, WOOD, 0.3, 0.3)
		"alarm":
			# A horn: a rising fifth, twice.
			b = room(1.7)
			for i in 2:
				var t := i * 0.62
				for f: float in [1.0, 1.006]:
					tone(b, t, 0.24, 218 * f, 220 * f, 0.3, 0.02, 2.0, bright)
					tone(b, t + 0.21, 0.42 + 0.3 * i, 328 * f, 330 * f, 0.34, 0.03, 2.0, bright)
				tone(b, t, 0.3, 70, 50, 0.4, 0.003, 0.3)
		"select_worker", "order_worker":
			# Two taps on wood: up for a selection, down for an order.
			b = room(0.3)
			var f := 420.0 + 40 * v
			var up := name == "select_worker"
			struck(b, 0.0, f if up else f * 1.25, WOOD, 0.4, 0.12)
			struck(b, 0.085, f * 1.25 if up else f, WOOD, 0.45, 0.16)
			hiss(b, 0.0, 0.05, 800, 4000, 2000, 0.12, 0.001, 0.04, any)
		"select_melee", "order_melee":
			# A blade on a shield.
			b = room(0.55)
			var f := (640.0 if name == "select_melee" else 480.0) * (1.0 + 0.06 * v)
			struck(b, 0.0, f, METAL, 0.32, 0.4)
			hiss(b, 0.0, 0.10, 1500, 7000, 3000, 0.3, 0.001, 0.08, any)
			if name == "order_melee":
				struck(b, 0.10, f * 0.75, METAL, 0.35, 0.35)
				tone(b, 0.10, 0.14, 160, 90, 0.4, 0.002, 0.13)
		"select_magic", "order_magic":
			b = room(0.8)
			var steps := [0, 7, 12, 16] if name == "select_magic" else [16, 12, 7, 4]
			for i in 4:
				var f := 587.33 * pow(2.0, (steps[i] + 2 * v) / 12.0)
				tone(b, i * 0.045, 0.6, f, f * 1.004, 0.22, 0.006, 0.45)
				tone(b, i * 0.045, 0.5, f * 2.01, f * 2.0, 0.07, 0.006, 0.3)
		"select_ranged", "order_ranged":
			# A bow string; an order adds the wood of the bow.
			b = room(0.4)
			var f := (196.0 if name == "select_ranged" else 147.0) * (1.0 + 0.07 * v)
			tone(b, 0.0, 0.34, f * 1.06, f, 0.5, 0.001, 0.28, bright)
			tone(b, 0.0, 0.2, f * 3.02, f * 3.0, 0.2, 0.001, 0.12)
			hiss(b, 0.0, 0.03, 1500, 6000, 4000, 0.3, 0.001, 0.02, any)
			if name == "order_ranged":
				struck(b, 0.09, 520.0, WOOD, 0.35, 0.09)
		"select_spy", "order_spy":
			# Two breaths and a low tone.
			b = room(0.5)
			var up := name == "select_spy"
			whoosh(b, 0.0, 0.2, 1400 + 200 * v, 2600 if up else 900, 0.35, 0.9, any)
			whoosh(b, 0.16, 0.24, 1800 if up else 1500, 3100 if up else 700, 0.35, 0.8, any + 9000)
			tone(b, 0.05, 0.38, 233, 247 if up else 208, 0.13, 0.05, 0.6)
		"select_brute", "order_brute":
			b = room(0.7)
			var low := 82.0 - 8 * v
			tone(b, 0.0, 0.5, low * 1.3, low * 0.8, 0.8, 0.01, 0.5, bright)
			struck(b, 0.02, 310.0, METAL, 0.22, 0.4)
			if name == "order_brute":
				tone(b, 0.22, 0.4, low * 1.1, low * 0.6, 0.9, 0.004, 0.35, warm)
				hiss(b, 0.22, 0.2, 100, 900, 300, 0.7, 0.002, 0.16, any)
		"select_building":
			b = room(0.4)
			struck(b, 0.0, 260.0, STONE, 0.45, 0.18)
			struck(b, 0.02, 520.0, WOOD, 0.2, 0.12)
			tone(b, 0.0, 0.2, 130, 98, 0.4, 0.002, 0.18)
		"select_glider", "order_glider":
			# Cloth in the wind.
			b = room(0.45)
			for i in 3:
				hiss(b, i * 0.07, 0.08, 250, 2200 - 300 * i, 700, 0.6 - 0.12 * i, 0.012, 0.09, any + i * 5000)
			whoosh(b, 0.1, 0.32, 500, 1100 if name == "select_glider" else 320, 0.5, 0.5, any)
		"whip":
			b = room(0.42)
			whoosh(b, 0.0, 0.16, 500, 3800 + 500 * v, 0.5, 0.7, any)
			hiss(b, 0.145, 0.07, 1200, 9000, 5000, 1.6, 0.0006, 0.035, any + 7000)
			tone(b, 0.145, 0.05, 1900, 500, 0.5, 0.0006, 0.03)
			hiss(b, 0.17, 0.2, 500, 3000, 1200, 0.12, 0.002, 0.18, any + 9000)
		"spell":
			b = room(0.6)
			var f := 420.0 * pow(2.0, v * 3 / 12.0)
			for i in 5:
				tone(b, i * 0.035, 0.3, f * (1 + i * 0.5), f * (1.35 + i * 0.6), 0.22 / (1 + 0.4 * i), 0.012, 0.28)
			whoosh(b, 0.0, 0.5, 900, 4200, 0.25, 0.7, any)
		"arrow":
			b = room(0.4)
			tone(b, 0.0, 0.16, 250 + 25 * v, 205, 0.4, 0.001, 0.10, bright)
			hiss(b, 0.0, 0.02, 1500, 7000, 5000, 0.6, 0.0006, 0.015, any)
			whoosh(b, 0.02, 0.32, 3400 + 300 * v, 1500, 0.3, 0.8, any)
		"hit_whip":
			b = room(0.25)
			hiss(b, 0.0, 0.1, 400, 5000, 900, 1.0, 0.0008, 0.06, any)
			tone(b, 0.0, 0.14, 210 - 20 * v, 95, 0.7, 0.001, 0.12)
		"hit_spell":
			b = room(0.6)
			whoosh(b, 0.0, 0.25, 3600, 500, 0.35, 0.8, any)
			for i in 4:
				tone(b, 0.01 * i, 0.45, 300 * pow(1.41, i + v * 0.4), 210 * pow(1.41, i), 0.2, 0.002, 0.3)
		"hit_arrow":
			b = room(0.3)
			struck(b, 0.0, 300.0 + 60 * v, WOOD, 0.5, 0.10)
			hiss(b, 0.0, 0.05, 500, 4000, 900, 0.7, 0.0008, 0.035, any)
			# The shaft trembles.
			for i in 5:
				tone(b, 0.03 + i * 0.022, 0.02, 180, 170, 0.12 - 0.02 * i, 0.003, 0.05, bright)
		"hit_stone":
			b = room(0.4)
			struck(b, 0.0, 520.0 + 90 * v, STONE, 0.4, 0.10)
			tone(b, 0.0, 0.16, 140, 70, 0.7, 0.001, 0.14)
			rattle(b, 0.03, 0.25, 9, 900, 3200, 0.35)
		"death":
			# A falling voice and the body on the ground.
			b = room(0.75)
			var f := [250.0, 215.0, 185.0][v] as float
			tone(b, 0.0, 0.3, f, f * 0.52, 0.5, 0.015, 0.4, bright)
			tone(b, 0.0, 0.3, f * 3.1, f * 1.4, 0.12, 0.015, 0.3, warm)
			hiss(b, 0.0, 0.25, 600, 2600, 700, 0.3, 0.02, 0.3, any)
			tone(b, 0.27, 0.2, 105, 52, 0.8, 0.002, 0.18)
			hiss(b, 0.27, 0.22, 150, 1500, 400, 0.6, 0.002, 0.18, any + 9999)
		"blast_small":
			b = _blast(1.7, 74, 40, 0.8, 0.45, 14)
		"blast_medium":
			b = _blast(2.7, 58, 30, 1.5, 0.8, 26)
		"blast_large":
			b = _blast(4.2, 46, 23, 2.8, 1.4, 44)
		"fall_small":
			b = room(1.5)
			# Blocks that knock against each other, one after another, and little noise.
			for i in 7:
				struck(b, i * 0.10 + r.randf() * 0.07, r.randf_range(170, 420), STONE, 0.75 - 0.08 * i, 0.16)
			hiss(b, 0.0, 1.2, 200, 1400, 400, 0.35, 0.12, 1.2, any)
			rattle(b, 0.05, 1.2, 34, 600, 2600, 0.6)
			tone(b, 0.10, 0.4, 85, 48, 0.45, 0.01, 0.35)
		"fall_large":
			b = room(3.0)
			hiss(b, 0.0, 2.7, 40, 1200, 130, 2.0, 0.12, 2.0, any)
			for i in 6:
				var t := 0.12 + i * 0.21 + r.randf() * 0.12
				tone(b, t, 0.5, 82 - 6 * i, 36, 0.8 - 0.08 * i, 0.004, 0.4)
				struck(b, t, 150.0 + r.randf() * 160.0, STONE, 0.4, 0.2)
			rattle(b, 0.05, 2.4, 60, 240, 1800, 0.9)
		"cave":
			# Earth moves: low noise, dull knocks, no high tones.
			b = room(2.2)
			hiss(b, 0.0, 2.0, 30, 420, 110, 2.6, 0.18, 1.6, any)
			for i in 5:
				tone(b, 0.1 + i * 0.17 + r.randf() * 0.08, 0.4, 78 - 5 * i - 6 * v, 38, 0.6, 0.006, 0.32)
			rattle(b, 0.1, 1.6, 24, 200, 800, 0.6)
		"stasis":
			b = room(2.0)
			for i in 6:
				var f := 330.0 * (1.0 + i * 0.503)
				tone(b, 0.0, 1.9, f, f * 0.97, 0.16, 0.25, 2.2)
			whoosh(b, 0.0, 0.8, 5200, 300, 0.2, 1.0, any)
			tone(b, 0.0, 0.7, 120, 34, 0.7, 0.01, 0.6)
		"dig":
			# A spade goes into soil and throws it.
			b = room(0.45)
			hiss(b, 0.0, 0.12, 300, 2600 + 300 * v, 800, 1.0, 0.004, 0.09, any)
			tone(b, 0.0, 0.09, 170 - 10 * v, 95, 0.4, 0.002, 0.08)
			hiss(b, 0.2, 0.2, 200, 1500, 500, 0.4, 0.03, 0.2, any + 7000)
		"mine":
			b = room(0.4)
			struck(b, 0.0, 1050.0 + 120 * v, METAL, 0.3, 0.16)
			struck(b, 0.0, 480.0 + 30 * v, STONE, 0.4, 0.07)
			rattle(b, 0.04, 0.25, 6, 1200, 3600, 0.25)
		"chop":
			b = room(0.4)
			struck(b, 0.0, 240.0 + 22 * v, WOOD, 0.7, 0.13)
			hiss(b, 0.0, 0.05, 700, 5000, 1500, 0.8, 0.0008, 0.035, any)
			tone(b, 0.0, 0.12, 130, 85, 0.5, 0.001, 0.10)
			rattle(b, 0.05, 0.15, 3, 1500, 3000, 0.12)
		"hammer":
			b = room(0.35)
			struck(b, 0.0, 720.0 + 70 * v, WOOD, 0.5, 0.08)
			struck(b, 0.0, 1700.0 + 90 * v, METAL, 0.10, 0.14)
			tone(b, 0.0, 0.08, 220, 140, 0.4, 0.001, 0.07)
		"pour":
			b = room(0.8)
			hiss(b, 0.0, 0.75, 300, 1900, 700, 0.8, 0.10, 0.9, any)
			rattle(b, 0.05, 0.6, 14, 500, 1500, 0.35)
		"gather":
			b = room(0.4)
			for i in 4:
				hiss(b, i * 0.07 + r.randf() * 0.03, 0.07, 1200, 5200, 2400, 0.5 * r.randf_range(0.5, 1.0), 0.015, 0.09, any + i * 4000)
		"crank":
			b = room(0.7)
			for i in 6:
				struck(b, i * 0.09 + r.randf() * 0.012, 540.0 + 50 * v, WOOD, 0.3, 0.05)
			tone(b, 0.0, 0.6, 300, 345 + 40 * v, 0.10, 0.12, 0.9, bright)
			whoosh(b, 0.2, 0.45, 500, 900, 0.3, 0.5, any)
		"splash":
			b = room(0.7)
			hiss(b, 0.0, 0.5, 500, 3800, 900, 0.9, 0.01, 0.4, any)
			for i in 6:
				var f := r.randf_range(420, 1200)
				tone(b, 0.05 + r.randf() * 0.4, 0.07, f, f * 1.7, 0.2, 0.004, 0.08)
		"launch":
			b = room(1.1)
			struck(b, 0.0, 200.0, WOOD, 0.6, 0.2)
			tone(b, 0.0, 0.25, 110, 220, 0.4, 0.002, 0.25, bright)
			whoosh(b, 0.05, 1.0, 350, 1500, 0.4, 1.1, any)
		"land":
			b = room(0.9)
			whoosh(b, 0.0, 0.5, 1200, 350, 0.4, 0.9, any)
			tone(b, 0.38, 0.25, 120, 60, 0.7, 0.002, 0.2)
			rattle(b, 0.4, 0.4, 10, 400, 1500, 0.4)
		"tick":
			b = room(0.3)
			struck(b, 0.0, 2100.0, WOOD, 0.4, 0.03)
			struck(b, 0.14, 1650.0, WOOD, 0.35, 0.03)
		"rewind":
			# Tones that swell and stop, as if played backwards, over a falling whistle.
			b = room(2.4)
			for i in 9:
				var t := i * 0.2
				var f := 880.0 * pow(2.0, -i * 2 / 12.0)
				var c := room(0.5)
				struck(c, 0.0, f, BELL, 0.3, 0.45)
				c.reverse()
				for j in mini(c.size(), b.size() - int(t * RATE)):
					b[int(t * RATE) + j] += c[j]
			whoosh(b, 0.0, 2.3, 4000, 160, 0.18, 1.3, any)
			tone(b, 0.0, 2.3, 180, 45, 0.35, 0.5, 5.0, warm)
		"portal":
			b = room(1.4)
			for i in 5:
				tone(b, 0.0, 1.3, 110 * (1 + i * 0.99), 220 * (1 + i * 1.01), 0.24 / (1 + 0.5 * i), 0.15, 1.3)
			whoosh(b, 0.0, 1.0, 300, 3600, 0.2, 1.2, any)
			tone(b, 0.75, 0.6, 1320, 660, 0.12, 0.01, 0.5)
		"worm":
			b = room(1.8)
			for i in 14:
				var t := i * 0.1 + r.randf() * 0.04
				tone(b, t, 0.16, 95 - 3 * i + 12 * v, 60, 0.5 * sin(PI * (i + 1) / 15.0), 0.02, 0.2, bright)
			whoosh(b, 0.0, 1.7, 700, 240, 0.3, 1.4, any)
		"win":
			b = room(5.0)
			var line := [[0.0, 0], [0.22, 4], [0.44, 7], [0.66, 12], [1.1, 11], [1.32, 12], [1.54, 16]]
			for q: Array in line:
				var f := 261.63 * pow(2.0, q[1] / 12.0)
				struck(b, q[0], f, BELL, 0.34, 1.6)
				tone(b, q[0], 0.5, f, f, 0.12, 0.02, 0.8, bright)
			for n: int in [-12, 0, 4, 7, 12]:
				var f := 261.63 * pow(2.0, n / 12.0)
				tone(b, 1.76, 3.0, f, f, 0.14, 0.05, 3.2, warm)
				tone(b, 1.76, 3.0, f * 1.004, f * 1.004, 0.12, 0.05, 3.2, warm)
			tone(b, 1.76, 0.6, 80, 45, 0.6, 0.002, 0.5)
		"lose":
			b = room(5.4)
			var line := [[0.0, 7], [0.6, 3], [1.2, 2], [1.8, 0]]
			for q: Array in line:
				var f := 220.0 * pow(2.0, q[1] / 12.0)
				tone(b, q[0], 1.4, f, f * 0.995, 0.24, 0.06, 1.6, warm)
				tone(b, q[0], 1.4, f * 1.005, f, 0.20, 0.06, 1.6, warm)
			for n: int in [-24, -12, -5, 0, 3]:
				var f := 220.0 * pow(2.0, n / 12.0)
				tone(b, 1.8, 3.4, f, f * 0.99, 0.15, 0.2, 3.4, warm)
			tone(b, 1.8, 1.2, 62, 38, 0.6, 0.004, 1.0)
		"bird":
			b = _bird(v)
		"drip":
			b = room(0.5)
			var f := 900.0 + 330 * v
			tone(b, 0.0, 0.06, f, f * 1.9, 0.5, 0.002, 0.06)
			tone(b, 0.13, 0.05, f * 1.2, f * 2.1, 0.16, 0.002, 0.06)
			tone(b, 0.24, 0.05, f, f * 1.8, 0.07, 0.002, 0.06)
		"wind":
			b = _steady(9.0, 1.0, 90, 420, 0.7, [[2, 0.35], [5, 0.2]])
			_add(b, _steady(9.0, 1.0, 700, 1500, 0.16, [[3, 0.6], [7, 0.3]]))
		"leaves":
			b = _steady(7.0, 1.0, 1800, 4200, 0.6, [[2, 0.4], [9, 0.25], [13, 0.2]])
		"water":
			b = _steady(6.0, 0.6, 250, 1100, 0.6, [[3, 0.3], [8, 0.2]])
			# Bubbles. One that passes the end goes on at the start.
			for i in 70:
				var f := r.randf_range(350, 1300)
				var c := room(0.09)
				tone(c, 0.0, 0.085, f, f * r.randf_range(1.2, 1.9), r.randf_range(0.02, 0.10), 0.008, 0.12)
				_wrap(b, c, r.randi() % b.size())
		"deep":
			b = _steady(8.0, 1.0, 40, 170, 1.0, [[1, 0.3], [3, 0.2]])
			_round(b, 55.0, 0.05, 2)
			_round(b, 82.5, 0.03, 3)
		"fire":
			b = _steady(5.0, 0.5, 120, 700, 0.6, [[4, 0.3], [11, 0.3]])
			for i in 60:
				var c := room(0.05)
				hiss(c, 0.0, 0.05, 1200, 6000, 3000, r.randf_range(0.2, 1.0), 0.0006, 0.02, r.randi())
				_wrap(b, c, r.randi() % b.size())
		"glider":
			b = _steady(5.0, 0.6, 350, 1300, 0.6, [[2, 0.3], [27, 0.25]])
		"hum":
			# A portal: tones that beat against each other.
			b = room(4.0)
			_round(b, 110.0, 0.3, 0)
			_round(b, 110.5, 0.25, 0)
			_round(b, 165.25, 0.16, 3)
			_round(b, 331.0, 0.08, 5)
			_round(b, 663.5, 0.05, 7)
			_add(b, _steady(4.0, 0.5, 1500, 3500, 0.12, [[6, 0.6]]))
		"crawl":
			b = _steady(4.0, 0.5, 40, 260, 1.4, [[9, 0.5], [2, 0.3]])
			for i in 18:
				var c := room(0.14)
				tone(c, 0.0, 0.13, 90, 55, 0.3, 0.01, 0.12, bright)
				_wrap(b, c, i * b.size() / 18)
		_:
			b = room(0.05)
	return b


# An explosion. `low0` and `low1` are the tones at the start and the end of the low part, `sub` its
# length: a larger one is lower and longer.
func _blast(length: float, low0: float, low1: float, sub: float, body: float, pieces: int) -> PackedFloat32Array:
	var any := r.randi() & NOISE_MASK
	var b := room(length)
	hiss(b, 0.0, 0.06, 900, 9000, 4000, 1.4, 0.0005, 0.04, any)
	hiss(b, 0.0, length * 0.95, 45, 2600, 90, 2.6, 0.002, body * 1.6, any + 8000)
	tone(b, 0.0, sub, low0 * 2.6, low0, 0.8, 0.001, sub * 0.3)
	tone(b, 0.01, sub, low0, low1, 1.3, 0.004, sub * 1.1)
	# The octave above, so that small loudspeakers let the low part be heard.
	tone(b, 0.01, sub, low0 * 2, low1 * 2, 0.5, 0.004, sub * 0.8, warm)
	rattle(b, 0.25, length * 0.6, pieces, 300, 2400, 0.5)
	return b


func _bird(v: int) -> PackedFloat32Array:
	var b := room(1.4)
	match v:
		0: # Three falling whistles.
			for i in 3:
				tone(b, i * 0.24, 0.17, 3300 - 180 * i, 2700 - 180 * i, 0.4, 0.02, 0.4)
		1: # A trill.
			for i in 11:
				tone(b, i * 0.055, 0.045, 3900 if i % 2 == 0 else 3500, 3700, 0.35 * sin(PI * (i + 1) / 12.0), 0.008, 0.2)
		2: # Two long tones, the second higher.
			tone(b, 0.0, 0.28, 2350, 2380, 0.35, 0.04, 0.8)
			tone(b, 0.34, 0.4, 3130, 3080, 0.35, 0.04, 0.8)
		3: # A dove.
			for i in 3:
				tone(b, [0.0, 0.28, 0.75][i], [0.2, 0.4, 0.35][i], [470, 560, 480][i], [500, 520, 450][i], 0.4, 0.05, 1.0, warm)
		4: # Quick chirps that rise.
			for i in 5:
				tone(b, i * 0.13, 0.05, 4100 + 120 * i, 5200 + 120 * i, 0.3, 0.006, 0.2)
		5: # Up and down.
			tone(b, 0.0, 0.16, 2600, 3900, 0.35, 0.02, 0.6)
			tone(b, 0.16, 0.2, 3900, 2900, 0.35, 0.005, 0.6)
			tone(b, 0.48, 0.12, 3300, 4200, 0.3, 0.02, 0.4)
	return b


# Noise without start or end. `swells` holds [periods in one loop, depth].
func _steady(length: float, over: float, low: float, top: float, amp: float, swells: Array) -> PackedFloat32Array:
	var b := room(length + over)
	hiss(b, 0.0, length + over + 1.0, low, top, top, amp, 0.0, 1e9, r.randi() & NOISE_MASK)
	b = closed(b, over)
	var n := b.size()
	for s: Array in swells:
		var w: float = TAU * s[0] / n
		var d: float = s[1]
		var p := r.randf() * TAU
		for i in n:
			b[i] *= 1.0 - d * (0.5 + 0.5 * sin(w * i + p))
	return b


# A tone with a whole number of periods in the buffer, with `swell` periods of loudness.
func _round(b: PackedFloat32Array, f: float, amp: float, swell: int) -> void:
	var n := b.size()
	var w := TAU * roundf(f * n / RATE) / n
	var s := TAU * swell / n
	for i in n:
		b[i] += sin(w * i) * amp * (0.65 + 0.35 * cos(s * i))


func _add(b: PackedFloat32Array, c: PackedFloat32Array) -> void:
	for i in mini(b.size(), c.size()):
		b[i] += c[i]


func _wrap(b: PackedFloat32Array, c: PackedFloat32Array, at: int) -> void:
	var n := b.size()
	for i in c.size():
		b[(at + i) % n] += c[i]
