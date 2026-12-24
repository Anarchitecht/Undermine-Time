# The moving scene behind the main menu: a cut through the ground. A tower and walls stand on
# top, an army comes, and workers dig a tunnel with a charge under the tower.
extends Node3D

const Art := preload("res://scripts/art.gd")
const R := preload("res://scripts/rules.gd")
const LH := Art.LH
const WIDE := 30
const DEEP := 13

var cam := Camera3D.new()
var glider: MeshInstance3D
var walkers: Array = []      # {mm, i, from, to, speed, at, pose}
var t := 0.0


func _at(q: int, r: int, l: float) -> Vector3:
	return Vector3(q + 0.5 * (r & 1), l * LH, -r * 0.866)


# The surface of the ground in levels from the bottom of the cut.
func _top(q: int, r: int) -> int:
	var x := q + 0.5 * (r & 1)
	if absf(x) < 9.5 and r < 6:
		return 8
	var h := 8.0 + 1.9 * sin(x * 0.21 + 1.3) + 1.5 * sin(r * 0.42 + x * 0.10) + 0.14 * r
	return clampi(roundi(h), 5, 13)


# The tunnel comes from the right and ends in a chamber under the tower.
func _open(q: int, r: int, l: int) -> bool:
	if r > 2:
		return false
	if q >= -3 and q <= 3:
		return l >= 2 and l <= 5 and r <= 2
	if q > 3 and q <= 19:
		var f := 2 + maxi(0, (q - 11) / 2)
		return r <= 1 and l >= f and l < f + 3
	return false


func _ready() -> void:
	var world := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color(0.035, 0.04, 0.055)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.72, 0.80, 1.0)
	e.ambient_light_energy = 0.45
	world.environment = e
	add_child(world)
	var sun := DirectionalLight3D.new()
	sun.rotation = Vector3(deg_to_rad(-38), deg_to_rad(32), 0)
	sun.light_color = Color(1.0, 0.94, 0.82)
	sun.shadow_enabled = true
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	sun.directional_shadow_max_distance = 70.0
	add_child(sun)
	var lamp := OmniLight3D.new()
	lamp.position = _at(0, -1, 4.5)
	lamp.light_color = Color(1.0, 0.55, 0.25)
	lamp.omni_range = 7.0
	lamp.light_energy = 2.2
	add_child(lamp)
	Art.set_cut(1000.0)
	_ground()
	_plants()
	for x: Array in [[R.K.TOWER, 0, 0, 1, 7], [R.K.CENTER, -8, 4, 0, 0], [R.K.MELEE, -13, 3, 0, 0], [R.K.TOWER, 9, 3, 0, 4], [R.K.TOWER, -4, 5, 0, 4]]:
		var h: int = x[4] if x[4] > 0 else 4
		_put(Art.structure(x[0], 0, h), _at(x[1], x[2], _top(x[1], x[2])))
	for q in range(2, 8):
		_put(Art.structure(R.K.WALL, 0, 2, 0b001001), _at(q, 2, _top(q, 2)))
	_put(Art.thing("charge"), _at(0, 0, 2), 1.5)
	_put(Art.thing("charge"), _at(1, 1, 2), 1.5)
	# The army on the ground, and the workers in the tunnel.
	var army := [[1, 0, 0], [0, 1, 0], [0, 0, 1], [2, 1, 0], [1, 1, 1], [0, 2, 2]]
	for i in 12:
		var r := 1 + i % 4
		_walker(1, army[i % 6], 1, _at(24 + i / 4 * 2, r, 0), _at(11 + i / 4 * 2, r, 0), 0.7, true)
	for i in 5:
		_walker(0, [0, 0, 0], 1, _at(17 - i * 3, i % 2, 0), _at(3 - i, i % 2, 0), 0.5, false)
	for i in 3:
		_walker(0, [0, 0, 0], 0, _at(-14 + i * 4, 1, 0), _at(-3 - i, 1 + i, 0), 0.6, true)
	glider = MeshInstance3D.new()
	glider.mesh = Art.glider(1, 2)
	glider.material_override = Art.material()
	add_child(glider)
	cam.fov = 38.0
	cam.near = 0.5
	cam.far = 200.0
	add_child(cam)
	cam.make_current()
	_process(0.0)


func _put(mesh: Mesh, p: Vector3, size := 1.0) -> void:
	var n := MeshInstance3D.new()
	n.mesh = mesh
	n.material_override = Art.material()
	n.position = p
	n.scale = Vector3.ONE * size
	add_child(n)


func _ground() -> void:
	var list := []
	for r in DEEP:
		for q in range(-WIDE, WIDE + 1):
			var top := _top(q, r)
			var l := 0
			while l < top:
				if _open(q, r, l):
					l += 1
					continue
				var a := l
				# The first rows show each level of the cut; behind them a column is one prism.
				l += 1
				if r > 2:
					l = top
				var k := (l - 1) / 14.0
				var g := lerpf(0.20, 0.66, k) + 0.02 * sin(q * 12.9 + r * 78.2 + a * 37.7)
				var c := Color(g, g * 0.985, g * 0.95)
				if r <= 2 and l < top:
					var n := absi((q * 73 + r * 31 + a * 17 + (q / 3) * 41) % 23)
					if n == 0:
						c = Color(0.62, 0.40, 0.24)
					elif n == 1 and a < 4:
						c = Color(0.28, 0.72, 0.80)
				list.append([_at(q, r, a), l - a, c])
	var m := MultiMeshInstance3D.new()
	m.multimesh = MultiMesh.new()
	m.multimesh.transform_format = MultiMesh.TRANSFORM_3D
	m.multimesh.use_colors = true
	m.multimesh.mesh = Art.thing("hex")
	m.multimesh.instance_count = list.size()
	for i in list.size():
		m.multimesh.set_instance_transform(i, Transform3D(Basis.IDENTITY.scaled(Vector3(0.985, list[i][1] * LH - 0.02, 0.985)), list[i][0]))
		m.multimesh.set_instance_color(i, list[i][2])
	var s := StandardMaterial3D.new()
	s.vertex_color_use_as_albedo = true
	s.vertex_color_is_srgb = true
	s.roughness = 1.0
	s.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.material_override = s
	add_child(m)


func _plants() -> void:
	var s := StandardMaterial3D.new()
	s.vertex_color_use_as_albedo = true
	s.vertex_color_is_srgb = true
	s.roughness = 1.0
	s.cull_mode = BaseMaterial3D.CULL_DISABLED
	var rnd := RandomNumberGenerator.new()
	rnd.seed = 5
	for name: String in ["needle", "leaf"]:
		var m := MultiMeshInstance3D.new()
		m.multimesh = MultiMesh.new()
		m.multimesh.transform_format = MultiMesh.TRANSFORM_3D
		m.multimesh.mesh = Art.thing(name)
		m.multimesh.instance_count = 60
		for i in 60:
			var r := rnd.randi_range(6, DEEP - 1)
			var q := rnd.randi_range(-WIDE, WIDE)
			if i < 14:
				q = rnd.randi_range(14, WIDE) * (1 if name == "leaf" else -1)
				r = rnd.randi_range(5, 8)
			m.multimesh.set_instance_transform(i, Transform3D(Basis.from_euler(Vector3(0, rnd.randf() * 6.0, 0)).scaled(Vector3.ONE * rnd.randf_range(1.0, 1.5)), _at(q, r, _top(q, r))))
		m.material_override = s
		add_child(m)


func _walker(kind: int, n: Array, who: int, from: Vector3, to: Vector3, speed: float, above: bool) -> void:
	var m := MultiMeshInstance3D.new()
	m.multimesh = MultiMesh.new()
	m.multimesh.transform_format = MultiMesh.TRANSFORM_3D
	m.multimesh.use_custom_data = true
	m.multimesh.use_colors = true
	m.multimesh.mesh = Art.figure(kind, n, who, -1)
	m.multimesh.instance_count = 1
	m.multimesh.set_instance_color(0, Color.WHITE)
	m.material_override = Art.figure_material()
	add_child(m)
	walkers.append({m = m, from = from, to = to, speed = speed, above = above, i = walkers.size()})


func _floor(p: Vector3, above: bool) -> float:
	var r := roundi(-p.z / 0.866)
	var q := roundi(p.x - 0.5 * (r & 1))
	if above:
		return _top(q, r) * LH
	for l in 14:
		if _open(q, r, l):
			return l * LH
	return 2 * LH


func _process(delta: float) -> void:
	t += delta
	for w: Dictionary in walkers:
		var way: Vector3 = w.to - w.from
		var d := way.length()
		var s := minf(d, t * w.speed + 2.0)
		var p: Vector3 = w.from + way.normalized() * s
		var here := _floor(p, w.above)
		var ahead := _floor(p + way.normalized() * 0.5, w.above)
		p.y = lerpf(here, ahead, 0.3)
		w.y = lerpf(w.get("y", p.y), p.y, minf(1.0, delta * 8.0) if delta > 0.0 else 1.0)
		p.y = w.y
		var walks := s < d
		w.m.multimesh.set_instance_transform(0, Transform3D(Basis.from_euler(Vector3(0, atan2(way.x, way.z), 0)), p))
		w.m.multimesh.set_instance_custom_data(0, Color(w.i * 1.7, 0.55 if walks else 0.0, 0 if walks else (1 if not w.above or w.i > 16 else 0), 1.0))
	var a := t * 0.16 + 0.8
	glider.position = Vector3(cos(a) * 11.0, 13.0 + sin(t * 0.5) * 0.4, -5.0 + sin(a) * 6.0)
	glider.rotation = Vector3(0, -a - PI, 0.18)
	var sway := sin(t * 0.07)
	cam.position = Vector3(1.5 + sway * 5.0, 11.2 + 0.7 * sin(t * 0.05), 17.5)
	cam.look_at(Vector3(1.5 + sway * 1.5, 4.7, -2.0))
