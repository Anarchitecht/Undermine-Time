# Composes the music. A piece has a key, a scale, a speed, two rows of chords and a short tune,
# all drawn by chance; it lasts 5 parts of 8 bars and is followed by a part without calm music.
# Each part gives two recordings of the same length and the same chords: `calm` and `tense`.
# sound.gd plays both together and changes only their volumes, so a fight never breaks the beat.
extends RefCounted

const Synth := preload("res://scripts/synth.gd")
const RATE := Synth.RATE
const TAIL := 4.5       # seconds after the last bar in which the last tones fade

const SCALES := [[0, 2, 3, 5, 7, 8, 10], [0, 2, 3, 5, 7, 9, 10], [0, 2, 4, 5, 7, 9, 10], [0, 2, 4, 6, 7, 9, 11]]
# Rows of chords as steps of the scale. Each fits the scale of the same place in SCALES.
const ROWS := [
	[[0, 5, 2, 6], [0, 3, 5, 4], [5, 6, 0, 0], [3, 0, 5, 6]],
	[[0, 3, 0, 6], [0, 2, 3, 0], [6, 3, 0, 0], [3, 6, 2, 0]],
	[[0, 6, 3, 0], [0, 4, 3, 0], [3, 0, 6, 0], [5, 3, 6, 0]],
	[[0, 1, 0, 4], [0, 4, 1, 0], [5, 1, 4, 0], [2, 1, 4, 0]]]
const FORM := ["intro", "a", "b", "a", "end", "rest"]

var r := RandomNumberGenerator.new()
var stop: Callable      # gives true when the program ends
var part := -1
var beat := 0.9
var beats := 4
var root := 50
var scale: Array = SCALES[0]
var rows: Array = []
var tune: Array = []
var pipe := false
var cache := {}
var left: PackedFloat32Array
var right: PackedFloat32Array


func _init(seed_number: int, quit := Callable()) -> void:
	r.seed = seed_number
	stop = quit


func _new_piece() -> void:
	cache.clear()
	var s := r.randi() % SCALES.size()
	scale = SCALES[s]
	root = r.randi_range(45, 52)
	beat = 60.0 / r.randf_range(58.0, 74.0)
	beats = 3 if r.randf() < 0.3 else 4
	var a := r.randi() % 2
	rows = [ROWS[s][a], ROWS[s][2 + r.randi() % 2]]
	pipe = r.randf() < 0.6
	# A tune of two bars: [beat, length in beats, step above the chord tone].
	tune.clear()
	var at := float(r.randi_range(0, 1))
	var step := r.randi_range(2, 5)
	while at < beats * 2 - 1:
		var length: float = [1.0, 1.0, 1.5, 2.0, 3.0][r.randi() % 5]
		tune.append([at, length, step])
		at += length + (1.0 if r.randf() < 0.25 else 0.0)
		step = clampi(step + [-2, -1, -1, 1, 1, 2][r.randi() % 6], 0, 8)


# The next part: {calm, tense, length, name}. It takes about 1 to 3 s to compute, so it is called
# in a thread. An empty result means that the program ends.
func next() -> Dictionary:
	part += 1
	var name: String = FORM[part % FORM.size()]
	if part % FORM.size() == 0:
		_new_piece()
	var bar := beat * beats
	var length := bar * 8
	var row: Array = rows[1] if name == "b" else rows[0]
	_clear(length + TAIL)
	if name != "rest":
		_calm(name, row, bar)
	if _quit():
		return {}
	var calm := _done()
	_clear(length + TAIL)
	_tense(row, bar)
	if _quit():
		return {}
	return {calm = calm, tense = _done(1.8), length = length, name = name}


func _quit() -> bool:
	return stop.is_valid() and stop.call()


func _clear(seconds: float) -> void:
	left = Synth.room(seconds)
	right = Synth.room(seconds)


# The tone of the scale `step` steps above the root, as a number of half tones (69 is 440 Hz).
func pitch(step: int) -> int:
	return root + 12 * floori(step / 7.0) + (scale[posmod(step, 7)] as int)


static func hertz(p: int) -> float:
	return 440.0 * pow(2.0, (p - 69) / 12.0)


# ---- the calm recording ----

func _calm(name: String, row: Array, bar: float) -> void:
	for i in 8:
		var c: int = row[i % 4]
		var t := i * bar
		# A chord of long tones, in a middle position.
		var steps := [c, c + 2, c + 4] if r.randf() < 0.6 else [c, c + 4, c + 8]
		for k in 3:
			var p := pitch(steps[k])
			while p < 53:
				p += 12
			while p > 70:
				p -= 12
			_put(_note("pad", p, bar * 1.05), t + r.randf() * 0.05, 0.085, [-0.5, 0.0, 0.5][k])
		if name != "intro" or i >= 4:
			var low := pitch(c)
			while low > 47:
				low -= 12
			_put(_note("bass", low, bar * 0.95), t, 0.13, 0.0)
		# Single plucked tones of the chord, with pauses.
		var much: float = {intro = 0.22, a = 0.42, b = 0.5, end = 0.25}[name]
		for q in beats * 2:
			if r.randf() < much * (1.25 if q % 2 == 0 else 0.7):
				var p := pitch(c + [0, 2, 4, 7, 9][r.randi() % 5]) + 12
				_put(_note("pluck", p, 2.4), t + q * beat * 0.5 + r.randf() * 0.015, r.randf_range(0.05, 0.10), r.randf_range(-0.7, 0.7))
		if _quit():
			return
	if name == "a" or name == "b":
		for i in 4:
			# The second and fourth time end on a tone of the chord; one of four is left out.
			if i == 2 and r.randf() < 0.5:
				continue
			for q: Array in tune:
				var c: int = row[(i * 2 + int(q[0] / beats)) % 4]
				var last: bool = q == tune[-1]
				var step: int = c + (([0, 2, 4][q[2] % 3]) if last or q[0] == 0.0 else q[2])
				var p := pitch(step) + 12
				while p > 81:
					p -= 12
				_put(_note("pipe" if pipe != (name == "b") else "bell", p, q[1] * beat * 1.05), (i * 2 * beats + q[0]) * beat + 0.02, 0.075, 0.15 if name == "a" else -0.15)


# ---- the tense recording ----

func _tense(row: Array, bar: float) -> void:
	var kind := r.randi() % 3
	var hits: Array = [[0.0, 1.5, 2.0, 3.0, 3.5], [0.0, 0.75, 1.5, 2.0, 2.75, 3.5], [0.0, 1.0, 1.5, 2.5, 3.0]][kind]
	var run: Array = [[0, 0, 4, 0, 0, 4, 1, 0], [0, 4, 0, 2, 0, 4, 1, 2], [0, 0, 7, 0, 4, 0, 1, 0]][kind]
	for i in 8:
		var c: int = row[i % 4]
		var t := i * bar
		for h: float in hits:
			if h < beats:
				_put(_note("drum", 40 if h == 0.0 else 45, 0.7), t + h * beat, 0.34 if h == 0.0 else 0.22, -0.2 if h == 0.0 else 0.25)
		# Light strokes between the drums, more of them before a new row starts.
		for q in beats * 4:
			if q % 4 != 0 and r.randf() < (0.55 if i % 4 == 3 else 0.28):
				_put(_note("rim", 76 + r.randi() % 3, 0.1), t + q * beat * 0.25, r.randf_range(0.03, 0.07), r.randf_range(-0.6, 0.6))
		# Short low strings repeat a figure.
		for q in beats * 2:
			var p := pitch(c + run[q % 8])
			while p > 55:
				p -= 12
			_put(_note("bow", p, beat * 0.42), t + q * beat * 0.5, 0.15 if q % beats == 0 else 0.11, -0.35)
		# Two long high tones close together.
		if i % 2 == 0:
			var p := pitch(c + 4) + 12
			_put(_note("pad", p, bar * 2.0), t, 0.035, 0.6)
			_put(_note("pad", p + 1, bar * 0.9), t + bar, 0.025, -0.6)
		if _quit():
			return


# ---- tones ----

func _note(kind: String, p: int, length: float) -> PackedFloat32Array:
	var key := "%s%d_%d" % [kind, p, int(length * 20)]
	if cache.has(key):
		return cache[key]
	var f := hertz(p)
	var b: PackedFloat32Array
	match kind:
		"pad":
			b = _held(f, length, minf(1.1, length * 0.35), 1.9, Synth.warm, 0.0025)
		"bass":
			b = _held(f, length, 0.10, 0.9, Synth.pure, 0.0)
			Synth.tone(b, 0.0, length, f * 2, f * 2, 0.25, 0.06, length * 2.0)
		"pipe":
			b = _held(f, length, 0.09, 0.35, Synth.pure, 0.0, 0.006)
			Synth.tone(b, 0.0, length, f * 2, f * 2, 0.14, 0.08, 6.0)
			Synth.tone(b, 0.0, length, f * 3, f * 3, 0.06, 0.05, 2.0)
			Synth.hiss(b, 0.0, length, 1500, 3500, 3000, 0.05, 0.04, 4.0, p * 700)
		"pluck":
			b = Synth.room(length)
			Synth.tone(b, 0.0, length, f, f, 0.7, 0.002, 2.2)
			Synth.tone(b, 0.0, 1.2, f * 2.0, f * 2.0, 0.28, 0.002, 1.1)
			Synth.tone(b, 0.0, 0.5, f * 3.0, f * 3.0, 0.14, 0.001, 0.4)
			Synth.tone(b, 0.0, 0.1, f * 5.4, f * 5.4, 0.08, 0.001, 0.08)
		"bell":
			b = Synth.room(maxf(length, 2.2))
			Synth.tone(b, 0.0, 2.2, f, f, 0.6, 0.004, 2.6)
			Synth.tone(b, 0.0, 1.4, f * 2.0, f * 2.004, 0.25, 0.004, 1.4)
			Synth.tone(b, 0.0, 0.5, f * 4.0, f * 4.0, 0.10, 0.003, 0.5)
		"bow":
			b = Synth.room(length + 0.1)
			Synth.tone(b, 0.0, length, f, f, 0.5, 0.018, 0.55, Synth.bright)
			Synth.tone(b, 0.0, length, f * 1.005, f * 1.005, 0.4, 0.022, 0.5, Synth.bright)
		"drum":
			b = Synth.room(length)
			Synth.tone(b, 0.0, length, f * 1.7, f * 0.82, 1.0, 0.002, 0.55)
			Synth.tone(b, 0.0, 0.25, f * 3.6, f * 2.2, 0.3, 0.001, 0.2)
			Synth.hiss(b, 0.0, 0.08, 200, 2500, 700, 0.35, 0.001, 0.06, p * 900)
		"rim":
			b = Synth.room(length)
			Synth.hiss(b, 0.0, 0.07, 1800, 6000, 4000, 1.0, 0.001, 0.05, p * 500)
			Synth.tone(b, 0.0, 0.05, f, f, 0.4, 0.001, 0.04)
	cache[key] = b
	return b


# A tone that is held for `length` seconds and then fades in `fade` seconds. `apart` sets a second
# tone beside it; `shake` is the depth of a slow change of its pitch.
func _held(f: float, length: float, rise: float, fade: float, shape: PackedFloat32Array, apart: float, shake := 0.0) -> PackedFloat32Array:
	var b := Synth.room(length + fade)
	var n := b.size()
	var k := int(length * RATE)
	var up := rise * RATE
	var down := fade * RATE
	var step := f * Synth.TABLE / RATE
	var step2 := step * (1.0 + apart)
	var x := 0.0
	var y := 700.0
	var w := TAU * 4.8 / RATE
	for i in n:
		var e := 1.0
		if i < up:
			e = i / up
			e = e * e * (3.0 - 2.0 * e)
		if i > k:
			var q := 1.0 - (i - k) / down
			e *= q * q
		if apart > 0.0:
			b[i] = (shape[int(x) & Synth.MASK] + shape[int(y) & Synth.MASK]) * 0.5 * e
			x += step
			y += step2
		else:
			b[i] = shape[int(x) & Synth.MASK] * e
			x += step
			if shake > 0.0:
				x += step * shake * sin(w * i) * minf(1.0, i / 9000.0)
	return b


func _put(b: PackedFloat32Array, at: float, amp: float, side: float) -> void:
	var first := int(at * RATE)
	var n := mini(b.size(), left.size() - first)
	var a := amp * cos((side + 1.0) * PI * 0.25)
	var c := amp * sin((side + 1.0) * PI * 0.25)
	for i in n:
		var v := b[i]
		left[first + i] += v * a
		right[first + i] += v * c


func _done(gain := 1.0) -> AudioStreamWAV:
	var d := PackedByteArray()
	var n := left.size()
	d.resize(n * 4)
	var out := int(0.4 * RATE)
	for i in n:
		var a := left[i] * gain
		var b := right[i] * gain
		if n - i < out:
			var k := float(n - i) / out
			a *= k
			b *= k
		d.encode_s16(i * 4, int(a / (1.0 + absf(a) * 0.25) * 32767.0))
		d.encode_s16(i * 4 + 2, int(b / (1.0 + absf(b) * 0.25) * 32767.0))
	var s := AudioStreamWAV.new()
	s.format = AudioStreamWAV.FORMAT_16_BITS
	s.stereo = true
	s.mix_rate = RATE
	s.data = d
	return s
