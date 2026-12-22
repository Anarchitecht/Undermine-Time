# Sounds made by formulas at the start, so that the game holds no recorded file.
extends Node

const RATE := 22050

var made := {}
var players: Array[AudioStreamPlayer] = []
var next := 0
var last := {}
static var volume := 0.7


func _ready() -> void:
	for i in 14:
		var p := AudioStreamPlayer.new()
		add_child(p)
		players.append(p)
	var r := RandomNumberGenerator.new()
	r.seed = 11
	var noise := func() -> float: return r.randf_range(-1.0, 1.0)
	_make("click", 0.05, func(t: float, k: float) -> float: return sin(TAU * 900 * t) * (1 - k) * 0.25)
	_make("select", 0.10, func(t: float, k: float) -> float: return sin(TAU * (520 + 260 * k) * t) * (1 - k) * 0.25)
	_make("order", 0.11, func(t: float, k: float) -> float: return sin(TAU * (420 - 120 * k) * t) * (1 - k) * 0.28)
	_make("no", 0.20, func(t: float, k: float) -> float: return signf(sin(TAU * 130 * t)) * (1 - k) * 0.15)
	_make("place", 0.22, func(t: float, k: float) -> float: return (sin(TAU * 110 * t) * 0.6 + noise.call() * 0.3) * pow(1 - k, 3))
	_make("done", 0.55, func(t: float, k: float) -> float: return (sin(TAU * 523 * t) + (sin(TAU * 784 * t) if t > 0.14 else 0.0)) * pow(1 - k, 2) * 0.18)
	_make("alarm", 0.9, func(t: float, k: float) -> float: return signf(sin(TAU * (330 if int(t * 5) % 2 == 0 else 440) * t)) * 0.10 * (1 - k * k) + sin(TAU * 220 * t) * 0.15 * (1 - k))
	_make("whip", 0.16, func(t: float, k: float) -> float: return noise.call() * pow(sin(PI * k), 6) * 0.5)
	_make("arrow", 0.18, func(t: float, k: float) -> float: return (noise.call() * 0.18 + sin(TAU * (700 - 400 * k) * t) * 0.10) * (1 - k))
	_make("spell", 0.30, func(t: float, k: float) -> float: return sin(TAU * (600 + 500 * sin(k * 9)) * t) * (1 - k) * 0.13)
	_make("death", 0.35, func(t: float, k: float) -> float: return (sin(TAU * (240 - 150 * k) * t) * 0.3 + noise.call() * 0.12) * pow(1 - k, 2))
	var low := [0.0]
	_make("blast", 1.5, func(t: float, k: float) -> float:
		low[0] += (noise.call() - low[0]) * lerpf(0.35, 0.03, minf(1.0, k * 2.5))
		return (low[0] * 1.7 + sin(TAU * (70 - 35 * k) * t) * 0.6) * pow(1 - k, 2.2))
	var low2 := [0.0]
	_make("fall", 1.1, func(t: float, k: float) -> float:
		low2[0] += (noise.call() - low2[0]) * 0.10
		return low2[0] * 1.5 * pow(1 - k, 1.4) * (0.6 + 0.4 * sin(t * 60)))
	_make("rewind", 1.4, func(t: float, k: float) -> float: return sin(TAU * (900 * pow(1 - k, 2) + 80) * t) * sin(PI * k) * 0.22 + noise.call() * 0.04 * sin(PI * k))
	_make("win", 2.0, func(t: float, k: float) -> float:
		var f: float = [262, 330, 392, 523][mini(3, int(t * 4))]
		return (sin(TAU * f * t) + 0.4 * sin(TAU * f * 2 * t)) * 0.2 * (1 - k))


func _make(name: String, length: float, f: Callable) -> void:
	var n := int(length * RATE)
	var b := PackedByteArray()
	b.resize(n * 2)
	for i in n:
		b.encode_s16(i * 2, int(clampf(f.call(float(i) / RATE, float(i) / n), -1.0, 1.0) * 32000))
	var s := AudioStreamWAV.new()
	s.format = AudioStreamWAV.FORMAT_16_BITS
	s.mix_rate = RATE
	s.data = b
	made[name] = s


func play(name: String, gain := 1.0) -> void:
	if not made.has(name) or volume <= 0.0:
		return
	var now := Time.get_ticks_msec()
	if now - last.get(name, -1000) < 45:
		return
	last[name] = now
	var p := players[next]
	next = (next + 1) % players.size()
	p.stream = made[name]
	p.volume_db = linear_to_db(clampf(gain * volume, 0.001, 1.0))
	p.pitch_scale = randf_range(0.95, 1.05)
	p.play()


# A sound on the map is quieter with distance from the point the camera looks at.
func at(name: String, p: Vector3, cam: Camera3D) -> void:
	var t: Vector3 = cam.get("target")
	var d := Vector2(p.x - t.x, p.z - t.z).length()
	var g := 1.0 / (1.0 + pow(d / (8.0 + cam.get("dist") * 0.5), 2.0))
	if g > 0.06:
		play(name, g)
