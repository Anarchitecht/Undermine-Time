# Figures and structures built from simple shapes by code (§18.2, §18.3). Every part of a
# figure or structure lies in one mesh with vertex colours; the shader moves the limbs.
extends RefCounted

const LH := 0.618                                    # height of a level in cell widths
const HEIGHTS := [1.28, 1.28, 1.68, 2.02, 2.37, 2.70, 3.00]   # §18.2, in levels
const COLOURS: Array[Color] = [
	Color(0.18, 0.40, 0.95), Color(0.90, 0.20, 0.16), Color(0.13, 0.68, 0.26), Color(1.0, 0.56, 0.08),
	Color(0.58, 0.28, 0.85), Color(0.95, 0.95, 0.95), Color(0.12, 0.12, 0.15), Color(0.60, 0.36, 0.14)]
const YELLOW := Color(1.0, 0.92, 0.0)
const MAGENTA := Color(1.0, 0.0, 0.85)
const CYAN := Color(0.0, 0.9, 1.0)
const STONE := Color(0.66, 0.64, 0.59)
const DARK := Color(0.36, 0.34, 0.32)
const WOOD := Color(0.55, 0.38, 0.22)
const PLANK := Color(0.68, 0.50, 0.30)
const METAL := Color(0.62, 0.65, 0.70)
const SKIN := Color(0.84, 0.62, 0.48)
const HOLE := Color(0.08, 0.075, 0.07)
const STRAW := Color(0.86, 0.74, 0.40)
const GLOW := Color(0.45, 0.95, 1.0)

static var _cache := {}
static var _mats := {}
static var _pats: Texture2DArray
static var _cut := 1000.0


static func _pair(name: String) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/art%s.gdshader" % name)
	if name == "":
		patterns(m)
	m.next_pass = ShaderMaterial.new()
	m.next_pass.shader = load("res://shaders/outline%s.gdshader" % name)
	return m


# Gives a material the patterns, which are computed on the first call.
static func patterns(m: ShaderMaterial) -> void:
	if _pats == null:
		var list: Array[Image] = []
		for b: PackedByteArray in ClassDB.class_call_static("Bridge", "patterns", 1024):
			var i := Image.create_from_data(1024, 1024, false, Image.FORMAT_RGBA8, b)
			i.generate_mipmaps()
			list.append(i)
		_pats = Texture2DArray.new()
		_pats.create_from_images(list)
	m.set_shader_parameter("pat", _pats)


static func plant_material() -> ShaderMaterial:
	if not _mats.has("plant"):
		var m := ShaderMaterial.new()
		m.shader = load("res://shaders/plant.gdshader")
		m.set_shader_parameter("cut_y", _cut)
		_mats["plant"] = m
	return _mats["plant"]


static func _keep(key: Variant, m: ShaderMaterial) -> ShaderMaterial:
	_mats[key] = m
	m.set_shader_parameter("cut_y", _cut)
	m.next_pass.set_shader_parameter("cut_y", _cut)
	return m


# The material of structures and things: solidity, damage and built height, each from 0 to 1.
static func material(solid := 1.0, damage := 0.0, part := 1.0) -> ShaderMaterial:
	var key := Vector3i(roundi(solid * 10), roundi(damage * 5), roundi(part * 20))
	if _mats.has(key):
		return _mats[key]
	var m := _pair("")
	var v := Vector4(key.x / 10.0, key.y / 5.0, 0.0, key.z / 20.0)
	m.set_shader_parameter("look", v)
	m.next_pass.set_shader_parameter("look", v)
	return _keep(key, m)


static func figure_material() -> ShaderMaterial:
	return _mats["figure"] if _mats.has("figure") else _keep("figure", _pair("_figure"))


static func set_cut(y: float) -> void:
	_cut = y
	for m: ShaderMaterial in _mats.values():
		m.set_shader_parameter("cut_y", y)
		if m.next_pass != null:
			m.next_pass.set_shader_parameter("cut_y", y)


static func owner_colour(p: int) -> Color:
	return COLOURS[p] if p >= 0 and p < COLOURS.size() else Color(0.6, 0.6, 0.6)


# ---- a mesh put together from parts ----

class Kit:
	var st := SurfaceTool.new()
	var limb := 0
	var joint := 0.0
	var base := Transform3D.IDENTITY

	func _init() -> void:
		st.begin(Mesh.PRIMITIVE_TRIANGLES)

	func tri(a: Vector3, b: Vector3, c: Vector3, n: Vector3, col: Color) -> void:
		# The front of a face is the side of its normal: back faces are not drawn.
		if (b - a).cross(c - a).dot(n) > 0.0:
			var x := b
			b = c
			c = x
		for p: Vector3 in [a, b, c]:
			st.set_color(col)
			st.set_normal((base.basis * n).normalized())
			st.set_uv(Vector2(joint, 0))
			st.set_uv2(Vector2(limb, 0))
			st.add_vertex(base * p)

	func quad(a: Vector3, b: Vector3, c: Vector3, d: Vector3, col: Color) -> void:
		var n := (c - a).cross(b - a).normalized()
		tri(a, b, c, n, col)
		tri(a, c, d, n, col)

	func box(p: Vector3, s: Vector3, col: Color, turn := 0.0, tilt := 0.0) -> void:
		# p is the middle of the box.
		var keep := base
		base = base * Transform3D(Basis(Vector3.UP, turn) * Basis(Vector3.RIGHT, tilt), p)
		var h := s * 0.5
		var v: Array[Vector3] = []
		for i in 8:
			v.append(Vector3(h.x if i & 1 else -h.x, h.y if i & 2 else -h.y, h.z if i & 4 else -h.z))
		quad(v[4], v[6], v[7], v[5], col)
		quad(v[1], v[3], v[2], v[0], col)
		quad(v[5], v[7], v[3], v[1], col)
		quad(v[0], v[2], v[6], v[4], col)
		quad(v[6], v[2], v[3], v[7], col)
		quad(v[0], v[4], v[5], v[1], col)
		base = keep

	# A round or angular post: radii at the bottom and the top, from height y to y + h.
	func post(p: Vector3, r0: float, r1: float, h: float, col: Color, n := 10, turn := 0.0, cap := true) -> void:
		for i in n:
			var a := turn + TAU * i / n
			var b := turn + TAU * (i + 1) / n
			var u := Vector3(sin(a), 0, cos(a))
			var w := Vector3(sin(b), 0, cos(b))
			var top := p + Vector3(0, h, 0)
			var m := (u + w).normalized() + Vector3(0, (r0 - r1) / maxf(h, 0.01), 0)
			var smooth := n >= 9
			var nu := (u + Vector3(0, (r0 - r1) / maxf(h, 0.01), 0)) if smooth else m
			var nw := (w + Vector3(0, (r0 - r1) / maxf(h, 0.01), 0)) if smooth else m
			_tri3(p + u * r0, top + u * r1, top + w * r1, nu, nu, nw, col)
			_tri3(p + u * r0, top + w * r1, p + w * r0, nu, nw, nw, col)
			if cap and r1 > 0.001:
				tri(top, top + w * r1, top + u * r1, Vector3.UP, col)
			if cap and r0 > 0.001:
				tri(p, p + u * r0, p + w * r0, Vector3.DOWN, col)

	func _tri3(a: Vector3, b: Vector3, c: Vector3, na: Vector3, nb: Vector3, nc: Vector3, col: Color) -> void:
		# A face without area at the tip of a cone or the pole of a ball is left out.
		if (b - a).cross(c - a).length_squared() < 1e-14:
			return
		var v := [a, b, c]
		var m := [na, nb, nc]
		if (b - a).cross(c - a).dot(na + nb + nc) > 0.0:
			v = [a, c, b]
			m = [na, nc, nb]
		for i in 3:
			st.set_color(col)
			st.set_normal((base.basis * (m[i] as Vector3)).normalized())
			st.set_uv(Vector2(joint, 0))
			st.set_uv2(Vector2(limb, 0))
			st.add_vertex(base * (v[i] as Vector3))

	func ball(p: Vector3, r: float, col: Color, squash := 1.0, n := 10) -> void:
		var rings := maxi(4, n / 2)
		for j in rings:
			var a := PI * j / rings
			var b := PI * (j + 1) / rings
			for i in n:
				var c := TAU * i / n
				var d := TAU * (i + 1) / n
				var f := func(t: float, s: float) -> Vector3: return Vector3(sin(t) * sin(s), cos(t), sin(t) * cos(s))
				var u: Vector3 = f.call(a, c)
				var v: Vector3 = f.call(a, d)
				var w: Vector3 = f.call(b, d)
				var x: Vector3 = f.call(b, c)
				var k := Vector3(r, r * squash, r)
				_tri3(p + u * k, p + v * k, p + w * k, u, v, w, col)
				_tri3(p + u * k, p + w * k, p + x * k, u, w, x, col)

	func rod(a: Vector3, b: Vector3, r: float, col: Color, n := 6, r1 := -1.0) -> void:
		var d := b - a
		var keep := base
		var up := d.normalized()
		var side := up.cross(Vector3.FORWARD if absf(up.z) < 0.9 else Vector3.RIGHT).normalized()
		base = base * Transform3D(Basis(side, up, side.cross(up)), a)
		post(Vector3.ZERO, r, r if r1 < 0.0 else r1, d.length(), col, n)
		base = keep

	func done() -> ArrayMesh:
		# Shared corners are stored and moved once.
		st.index()
		return st.commit()


# ---- symbols ----

static func symbol_colour(m: int, g: int, r: int) -> Color:
	var big := float(maxi(1, maxi(m, maxi(g, r))))
	return Color(1.0 - r / big, 1.0 - g / big, 1.0 - m / big)


static func symbol_points(m: int, g: int, r: int, samples := 36) -> PackedVector2Array:
	var k := mini(m, mini(g, r))
	var m1 := m - k
	var g1 := g - k
	var r1 := r - k
	var total := maxi(1, m + g + r)
	var h := 3.0 * k / total
	var left := m1 + g1 + r1
	var pts := PackedVector2Array()
	var hexagon := PackedVector2Array()
	for i in 6:
		hexagon.append(Vector2.from_angle(PI * 0.5 + i * TAU / 6.0))
	var lo := Vector2(INF, INF)
	var hi := -lo
	for i in samples:
		var a := TAU * i / samples
		var shape := 0.0
		if left > 0:
			var t := float(g1) / left
			var kite := 1.0
			if m1 + r1 > 0:
				var y := float(r1) / (m1 + r1)
				kite = _ray(a, PackedVector2Array([Vector2(0, 1), Vector2(1, y), Vector2(0, -1), Vector2(-1, y)]))
			shape = (1.0 - t) * kite + t
		var p := Vector2.from_angle(a) * ((1.0 - h) * shape + h * _ray(a, hexagon))
		pts.append(p)
		lo = lo.min(p)
		hi = hi.max(p)
	var s := 1.0 / maxf(0.01, maxf(hi.x - lo.x, hi.y - lo.y))
	for i in pts.size():
		pts[i] = (pts[i] - (lo + hi) * 0.5) * s
	return pts


static func _ray(a: float, pts: PackedVector2Array) -> float:
	var d := Vector2.from_angle(a)
	var best := 0.0
	for i in pts.size():
		var p := pts[i]
		var e := pts[(i + 1) % pts.size()] - p
		var den := d.cross(e)
		if absf(den) < 1e-9:
			continue
		var s := p.cross(e) / den
		var u := p.cross(d) / den
		if s >= -1e-6 and u >= -1e-5 and u <= 1.00001:
			best = maxf(best, s)
	return best


static func _symbol(k: Kit, n: Array, y: float, z: float, size: float) -> void:
	var pts := symbol_points(n[0], n[1], n[2], 24)
	var col := symbol_colour(n[0], n[1], n[2])
	col.a = 0.5
	var edge := Color(0.03, 0.03, 0.05, 0.5)
	for side: float in [1.0, -1.0]:
		for ring in 2:
			var c := edge if ring == 0 else col
			var s := size * (1.16 if ring == 0 else 1.0)
			var dz: float = side * (z + 0.006 + 0.006 * ring)
			for i in pts.size():
				var p := pts[i] * s
				var q := pts[(i + 1) % pts.size()] * s
				k.tri(Vector3(0, y, dz), Vector3(p.x, y + p.y, dz), Vector3(q.x, y + q.y, dz), Vector3(0, 0, side), c)


# ---- figures ----

# kind: 0 worker, 1 soldier, 2 spy, 3 mutant, 4 carrier. The figure looks along +Z.
static func figure(kind: int, n: Array, player: int, load_kind := -1) -> ArrayMesh:
	var key := "f%d|%s|%d|%d" % [kind, n, player, load_kind]
	if _cache.has(key):
		return _cache[key]
	var k := Kit.new()
	var men: int = clampi(n[0] + n[1] + n[2], 1, 6)
	var h: float = HEIGHTS[1] * LH
	if kind == 1:
		h = HEIGHTS[men] * LH
	elif kind == 3:
		h = 6.0 * LH
	k.base = Transform3D(Basis.IDENTITY.scaled(Vector3(h, h, h)), Vector3.ZERO)
	var sleeve := owner_colour(player)
	var skin := SKIN
	var torso := Color(0.74, 0.72, 0.68)
	var boots := Color(0.24, 0.21, 0.20)
	var broad := 1.0
	if kind == 0:
		torso = Color(0.60, 0.47, 0.33)
		broad = 0.95
	elif kind == 1:
		broad = 1.0 + 0.35 * n[0] / men - 0.15 * n[2] / men
	elif kind == 2:
		torso = Color(0.20, 0.21, 0.26)
		boots = Color(0.12, 0.12, 0.15)
	elif kind == 3:
		skin = Color(0.90, 0.62, 0.55)
		torso = skin
		sleeve = skin
		boots = skin
		broad = 1.4
	var tw := 0.29 * broad
	var td := 0.16 * (0.8 + 0.2 * broad)
	# Legs.
	for i in 2:
		var x := (-0.065 if i == 0 else 0.065) * broad
		k.limb = 1 + i
		k.joint = 0.45 * h
		k.post(Vector3(x, 0.05, 0), 0.043, 0.055, 0.40, sleeve if kind != 2 else torso, 7)
		k.box(Vector3(x, 0.03, 0.025), Vector3(0.075, 0.06, 0.14), boots)
	k.limb = 0
	k.joint = 0.0
	# Torso.
	k.box(Vector3(0, 0.46, 0), Vector3(tw * 0.92, 0.08, td), boots if kind != 3 else skin)
	k.box(Vector3(0, 0.605, 0), Vector3(tw, 0.27, td), torso)
	# Head.
	k.ball(Vector3(0, 0.875, 0.0), 0.115, skin, 1.08, 10)
	for x: float in [-0.042, 0.042]:
		k.box(Vector3(x, 0.885, 0.108), Vector3(0.028, 0.036, 0.02), Color(0.04, 0.04, 0.05))
	# Arms.
	for i in 2:
		var x := (-1.0 if i == 0 else 1.0) * (tw * 0.5 + 0.045)
		k.limb = 3 + i
		k.joint = 0.715 * h
		k.post(Vector3(x, 0.40, 0.0), 0.034, 0.05, 0.33, sleeve, 7)
		k.ball(Vector3(x, 0.725, 0), 0.055 * (1.25 if kind == 1 and n[0] > 0 else 1.0), sleeve, 0.9, 7)
		k.ball(Vector3(x, 0.375, 0), 0.043, skin, 1.0, 6)
	var hand := tw * 0.5 + 0.045
	if kind == 0:
		k.limb = 0
		k.post(Vector3(0, 0.955, 0), 0.125, 0.07, 0.07, Color(0.45, 0.34, 0.22), 9)
		k.box(Vector3(0, 0.955, 0.12), Vector3(0.16, 0.018, 0.10), Color(0.45, 0.34, 0.22))
		k.limb = 4
		k.joint = 0.715 * h
		k.rod(Vector3(hand, 0.375, -0.16), Vector3(hand, 0.375, 0.30), 0.014, WOOD)
		k.box(Vector3(hand, 0.375, 0.29), Vector3(0.022, 0.24, 0.035), METAL)
		if load_kind >= 0:
			k.limb = 0
			var c: Color = [Color(0.85, 0.25, 0.22), WOOD, Color(0.62, 0.62, 0.64), Color(0.72, 0.52, 0.34), GLOW, Color(0.42, 0.38, 0.33)][clampi(load_kind, 0, 5)]
			k.box(Vector3(0, 0.62, -0.20), Vector3(0.30, 0.26, 0.19), c)
			k.box(Vector3(0, 0.62, -0.20), Vector3(0.32, 0.03, 0.21), Color(0.35, 0.22, 0.12))
	elif kind == 1:
		k.limb = 0
		_symbol(k, n, 0.605, td * 0.5, minf(tw, 0.27) * 0.92)
		if n[1] > 0:
			# Magic: a pointed hat, and a staff with an orb.
			var hat := Color(0.30, 0.22, 0.42)
			k.post(Vector3(0, 0.945, 0), 0.19, 0.17, 0.018, hat, 12)
			k.post(Vector3(0, 0.96, 0), 0.115, 0.0, 0.24, hat, 10)
			k.limb = 3
			k.joint = 0.715 * h
			k.rod(Vector3(-hand, 0.02, 0.06), Vector3(-hand, 1.0, 0.06), 0.016, WOOD)
			var orb := Color(1.0, 0.55, 1.0, 0.5)
			k.ball(Vector3(-hand, 1.04, 0.06), 0.05, orb, 1.0, 8)
		elif n[0] > 0:
			k.post(Vector3(0, 0.90, 0), 0.128, 0.10, 0.075, METAL, 10)
			k.ball(Vector3(0, 0.975, 0), 0.10, METAL, 0.55, 10)
		else:
			k.post(Vector3(0, 0.92, -0.01), 0.125, 0.05, 0.10, Color(0.25, 0.36, 0.25), 9)
			k.rod(Vector3(0.09, 0.97, 0.02), Vector3(0.15, 1.12, -0.10), 0.012, Color(0.9, 0.9, 0.9), 4, 0.003)
		if n[0] > 0:
			# Melee: heavy shoulders and a long whip.
			k.limb = 4
			k.joint = 0.715 * h
			var lash := Color(0.40, 0.24, 0.12)
			k.rod(Vector3(hand, 0.375, -0.03), Vector3(hand, 0.375, 0.14), 0.020, lash)
			var p := Vector3(hand, 0.375, 0.14)
			for i in 9:
				var a := 0.5 + i * 0.42
				var q := p + Vector3(0.015 * sin(i * 1.7), sin(a) * 0.055, cos(a * 0.6) * 0.075)
				k.rod(p, q, 0.013 - 0.001 * i, lash, 5)
				p = q
			for x: float in [-1.0, 1.0]:
				k.limb = 3 if x < 0 else 4
				k.ball(Vector3(x * hand, 0.745, 0), 0.082, METAL, 0.6, 8)
		if n[2] > 0:
			# Ranged: a bow and a quiver.
			var arm := 3 if n[1] == 0 else 0
			k.limb = arm
			k.joint = 0.715 * h
			var bx := -hand if arm == 3 else 0.0
			var bz := 0.06 if arm == 3 else -td * 0.5 - 0.05
			var last := Vector3.ZERO
			for i in 9:
				var a := lerpf(-1.05, 1.05, i / 8.0)
				var q := Vector3(bx, 0.40 + sin(a) * 0.30, bz + (cos(a) - 0.5) * 0.20)
				if arm == 0:
					q = Vector3(sin(a) * 0.26, 0.60 + sin(a) * 0.20, bz - (cos(a) - 0.5) * 0.05)
				if i > 0:
					k.rod(last, q, 0.014, WOOD, 5)
				last = q
			if arm == 3:
				k.rod(Vector3(bx, 0.14, bz), Vector3(bx, 0.66, bz), 0.004, Color(0.95, 0.93, 0.85), 4)
			k.limb = 0
			k.rod(Vector3(0.08, 0.50, -td * 0.5 - 0.04), Vector3(0.14, 0.76, -td * 0.5 - 0.04), 0.036, Color(0.40, 0.26, 0.14), 7)
			for i in 3:
				k.rod(Vector3(0.12 + 0.02 * i, 0.72, -td * 0.5 - 0.04), Vector3(0.14 + 0.022 * i, 0.83, -td * 0.5 - 0.04), 0.006, Color(0.95, 0.95, 0.95), 4)
	elif kind == 2:
		k.limb = 0
		k.post(Vector3(0, 0.74, -0.012), 0.15, 0.05, 0.28, Color(0.13, 0.14, 0.18), 10)
		k.box(Vector3(0, 0.62, -td * 0.5 - 0.02), Vector3(0.30, 0.42, 0.02), Color(0.13, 0.14, 0.18), 0.0, 0.12)
		k.box(Vector3(0, 0.845, 0.10), Vector3(0.16, 0.05, 0.03), Color(0.05, 0.05, 0.07))
		k.limb = 4
		k.joint = 0.715 * h
		k.rod(Vector3(hand, 0.37, 0.0), Vector3(hand, 0.37, 0.20), 0.011, METAL, 5, 0.002)
	elif kind == 3:
		var r := RandomNumberGenerator.new()
		r.seed = 7
		k.limb = 0
		for i in 12:
			var p := Vector3(r.randf_range(-0.2, 0.2), r.randf_range(0.45, 0.78), r.randf_range(-0.09, 0.09))
			k.ball(p, r.randf_range(0.03, 0.075), skin.darkened(r.randf_range(0.0, 0.2)), 0.8, 6)
		for i in 8:
			var a := Vector3(r.randf_range(-0.2, 0.2), r.randf_range(0.5, 0.72), 0.10)
			k.rod(a, a + Vector3(r.randf_range(-0.06, 0.06), r.randf_range(-0.10, 0.10), 0.015), 0.008, Color(0.55, 0.10, 0.18), 4)
		k.ball(Vector3(0.10, 0.90, -0.04), 0.07, skin.darkened(0.1), 1.0, 7)
	elif kind == 4:
		k.limb = 0
		k.box(Vector3(0, 0.30, -0.75), Vector3(0.62, 0.34, 0.85), PLANK)
		k.box(Vector3(0, 0.52, -0.75), Vector3(0.54, 0.14, 0.74), STRAW)
		k.rod(Vector3(-0.22, 0.30, -0.35), Vector3(-0.22, 0.42, 0.10), 0.02, WOOD)
		k.rod(Vector3(0.22, 0.30, -0.35), Vector3(0.22, 0.42, 0.10), 0.02, WOOD)
		for x: float in [-0.36, 0.36]:
			k.rod(Vector3(x - 0.03, 0.20, -0.75), Vector3(x + 0.03, 0.20, -0.75), 0.20, WOOD.darkened(0.3), 12)
	var m := k.done()
	_cache[key] = m
	return m


# ---- structures ----

static func _merlons(k: Kit, r: float, y: float, n: int, col: Color, size := 0.2) -> void:
	for i in n:
		var a := TAU * (i + 0.5) / n
		k.box(Vector3(sin(a) * r, y + 0.12, cos(a) * r), Vector3(size, 0.24, 0.12), col, a)


static func _roof(k: Kit, r: float, y: float, h: float, col: Color, n := 6, turn := 0.0) -> void:
	k.post(Vector3(0, y, 0), r, 0.04, h, col, n, turn)


static func _flag(k: Kit, p: Vector3, col: Color, size := 1.0) -> void:
	k.rod(p, p + Vector3(0, 0.95 * size, 0), 0.022, WOOD)
	k.box(p + Vector3(0.24 * size, 0.76 * size, 0), Vector3(0.46 * size, 0.30 * size, 0.025), col)


static func _door(k: Kit, z: float, w := 0.42, h := 0.62) -> void:
	k.box(Vector3(0, h * 0.5, z), Vector3(w, h, 0.05), HOLE)


# kind: the number of the structure; h: levels; links: mask of the neighbours with wall or
# tower; open: 0 to 1 for gates and sluices.
static func structure(kind: int, player: int, h: int, links := 0, open := 0.0, pad := false, uni := false, glider := false) -> ArrayMesh:
	var key := "s%d|%d|%d|%d|%.1f|%s|%s|%s" % [kind, player, h, links, open, pad, uni, glider]
	if _cache.has(key):
		return _cache[key]
	var k := Kit.new()
	var c := owner_colour(player)
	var y := h * LH
	match kind:
		0:   # City center: a keep with four corner turrets.
			k.post(Vector3(0, 0, 0), 1.38, 1.34, 0.30, STONE.darkened(0.12), 6)
			k.post(Vector3(0, 0.30, 0), 1.12, 1.05, y - 0.75, STONE, 6)
			k.post(Vector3(0, y - 0.50, 0), 1.20, 1.20, 0.12, DARK, 6)
			_roof(k, 1.12, y - 0.38, 0.75, c.lerp(Color(0.5, 0.4, 0.35), 0.25), 6)
			for i in 6:
				var a := TAU * i / 6.0
				k.post(Vector3(sin(a) * 1.10, 0, cos(a) * 1.10), 0.20, 0.18, y - 0.15, STONE.lightened(0.08), 8)
				k.post(Vector3(sin(a) * 1.10, y - 0.15, cos(a) * 1.10), 0.25, 0.0, 0.38, c, 8)
			_door(k, 1.0, 0.5, 0.8)
			_flag(k, Vector3(0, y + 0.3, 0), c, 1.2)
		1:   # Tower: a groove at every level, so that the height can be counted.
			var r := 0.88
			k.post(Vector3(0, -0.4, 0), r, r * 0.94, y + 0.4, STONE, 8, PI / 8)
			for i in range(1, h):
				k.post(Vector3(0, i * LH - 0.018, 0), r + 0.02, r + 0.02, 0.036, DARK, 8, PI / 8, false)
			for i in range(1, h, 2):
				for j in 4:
					var a := PI * 0.5 * j + (0.0 if i % 4 == 1 else PI * 0.25)
					k.box(Vector3(sin(a) * r * 0.90, i * LH + 0.30, cos(a) * r * 0.90), Vector3(0.12, 0.30, 0.06), HOLE, a)
			k.post(Vector3(0, y - 0.10, 0), r + 0.10, r + 0.12, 0.10, STONE.lightened(0.08), 8, PI / 8)
			_merlons(k, r + 0.03, y, 8, STONE)
			k.box(Vector3(0, 0.32, r * 0.92), Vector3(0.36, 0.64, 0.06), HOLE)
			k.post(Vector3(0, y - 0.44, 0), r + 0.035, r + 0.035, 0.20, c, 8, PI / 8, false)
			if pad:
				k.box(Vector3(0, y + 0.30, 0), Vector3(2.0, 0.08, 1.2), PLANK)
				k.box(Vector3(1.15, y + 0.42, 0), Vector3(0.7, 0.06, 0.9), PLANK, 0.0, 0.0)
				for x: float in [-0.8, 0.8]:
					k.rod(Vector3(x, y, 0), Vector3(x, y + 0.3, 0), 0.05, WOOD)
				if glider:
					_glider(k, Vector3(0, y + 0.60, 0), c, 1.0)
		2, 3, 16:
			_wall(k, kind, c, h, links, open)
		4:   # Melee barracks: a yellow diamond.
			_barracks(k, y, 4, 0.0, YELLOW, c)
		5:   # Magic barracks: a magenta circle.
			_barracks(k, y, 20, 0.0, MAGENTA, c)
		6:   # Ranged barracks: a cyan triangle.
			_barracks(k, y, 3, 0.0, CYAN, c)
		7:   # Combining center: a black hexagon, with the university on top.
			k.post(Vector3.ZERO, 1.38, 1.34, y - 0.12, Color(0.13, 0.13, 0.16), 6)
			k.post(Vector3(0, y - 0.12, 0), 1.24, 1.24, 0.12, Color(0.20, 0.20, 0.25), 6)
			for i in 6:
				var a := TAU * (i + 0.5) / 6.0
				var col: Color = [YELLOW, MAGENTA, CYAN][i % 3]
				col.a = 0.5
				k.box(Vector3(sin(a) * 1.18, y * 0.45, cos(a) * 1.18), Vector3(0.42, 0.42, 0.10), col, a)
			k.post(Vector3(0, y, 0), 0.34, 0.24, 0.26, METAL, 6)
			if uni:
				k.base = Transform3D(Basis.IDENTITY, Vector3(0, y, 0))
				k.post(Vector3.ZERO, 0.95, 0.95, 0.10, STONE, 6)
				for i in 6:
					var a := TAU * i / 6.0
					k.post(Vector3(sin(a) * 0.80, 0.1, cos(a) * 0.80), 0.08, 0.07, 0.72, Color(0.90, 0.88, 0.82), 8)
				k.post(Vector3(0, 0.1, 0), 0.55, 0.55, 0.72, Color(0.45, 0.42, 0.50), 6)
				k.post(Vector3(0, 0.82, 0), 1.0, 1.0, 0.10, Color(0.90, 0.88, 0.82), 6)
				k.ball(Vector3(0, 0.92, 0), 0.62, c, 0.75, 14)
				k.post(Vector3(0, 1.34, 0), 0.05, 0.0, 0.35, METAL, 6)
				k.base = Transform3D.IDENTITY
			else:
				_flag(k, Vector3(0.9, y, 0), c)
		9:   # Granary: round stores with straw roofs.
			for p: Vector3 in [Vector3(-0.45, 0, -0.35), Vector3(0.55, 0, -0.25), Vector3(0.0, 0, 0.55)]:
				k.post(p, 0.50, 0.54, y - 0.35, PLANK, 12)
				k.post(p + Vector3(0, y - 0.35, 0), 0.64, 0.0, 0.62, STRAW, 12)
				k.post(p + Vector3(0, 0.3, 0), 0.545, 0.55, 0.06, WOOD, 12, 0.0, false)
			_flag(k, Vector3(0, 0, -0.9), c)
		10:  # Mine: a pit frame with a turning wheel.
			_shed(k, Vector3(-0.35, 0, 0), Vector3(1.2, y - 0.4, 1.3), Color(0.50, 0.42, 0.36), c)
			for x: float in [0.35, 0.95]:
				k.rod(Vector3(x, 0, -0.55), Vector3(0.65, y + 0.6, 0), 0.05, WOOD)
				k.rod(Vector3(x, 0, 0.55), Vector3(0.65, y + 0.6, 0), 0.05, WOOD)
			k.post(Vector3(0.65, 0.0, 0), 0.32, 0.32, 0.05, HOLE, 10)
			k.rod(Vector3(0.62, y + 0.55, 0), Vector3(0.68, y + 0.55, 0), 0.32, METAL, 14)
			for i in 4:
				k.ball(Vector3(-0.3 + 0.2 * i, 0.10, 1.0 - 0.1 * (i % 2)), 0.16, Color(0.66, 0.48, 0.32), 0.8, 6)
		11:  # Quarry: a crane over cut blocks.
			for i in 5:
				k.box(Vector3(-0.8 + 0.42 * (i % 3), 0.17 + 0.33 * (i / 3), 0.55 - 0.3 * (i / 3)), Vector3(0.38, 0.32, 0.38), STONE.lightened(0.05 * (i % 3)), 0.1 * i)
			_shed(k, Vector3(-0.35, 0, -0.45), Vector3(1.2, y - 0.5, 0.8), Color(0.55, 0.50, 0.44), c)
			k.rod(Vector3(0.75, 0, 0), Vector3(0.75, y + 0.5, 0), 0.07, WOOD)
			k.rod(Vector3(0.75, y + 0.45, 0), Vector3(-0.35, y + 0.75, 0.55), 0.05, WOOD)
			k.rod(Vector3(-0.35, y + 0.75, 0.55), Vector3(-0.35, 0.95, 0.55), 0.012, HOLE)
			k.box(Vector3(-0.35, 0.80, 0.55), Vector3(0.36, 0.30, 0.36), STONE)
		12:  # Lumber mill: logs and a saw blade.
			_shed(k, Vector3(0, 0, -0.35), Vector3(1.7, y - 0.45, 1.0), Color(0.58, 0.40, 0.24), c)
			for i in 5:
				var row := 0 if i < 3 else 1
				k.rod(Vector3(-0.8, 0.13 + 0.22 * row, 0.45 + 0.25 * (i % 3) + 0.12 * row), Vector3(0.35, 0.13 + 0.22 * row, 0.45 + 0.25 * (i % 3) + 0.12 * row), 0.12, WOOD, 8)
			k.rod(Vector3(0.72, 0.30, 0.55), Vector3(0.75, 0.30, 0.55), 0.34, METAL, 16)
		13:  # Hospital: white walls with a red cross.
			_shed(k, Vector3.ZERO, Vector3(1.8, y - 0.35, 1.4), Color(0.92, 0.91, 0.88), c)
			var red := Color(0.90, 0.12, 0.12, 0.5)
			for z: float in [0.71, -0.71]:
				k.box(Vector3(0, y * 0.45, z), Vector3(0.42, 0.13, 0.03), red)
				k.box(Vector3(0, y * 0.45, z), Vector3(0.13, 0.42, 0.03), red)
		14:  # Market: stalls with striped cloths.
			for i in 3:
				var a := TAU * i / 3.0 + 0.5
				var p := Vector3(sin(a) * 0.72, 0, cos(a) * 0.72)
				k.box(p + Vector3(0, 0.22, 0), Vector3(0.8, 0.40, 0.5), PLANK, a)
				for s in 4:
					var o := Basis(Vector3.UP, a) * Vector3(-0.36 + 0.24 * s, 0, 0)
					k.box(p + o + Vector3(0, 0.98, 0), Vector3(0.24, 0.05, 0.75), c if s % 2 == 0 else Color(0.95, 0.93, 0.88), a, 0.25)
				for q: float in [-0.42, 0.42]:
					var o := Basis(Vector3.UP, a) * Vector3(q, 0, 0)
					k.rod(p + o, p + o + Vector3(0, 0.98, 0), 0.025, WOOD)
			_flag(k, Vector3.ZERO, c, 1.4)
		15:  # Pump: a wheel on a frame.
			k.box(Vector3(0, 0.12, 0), Vector3(0.8, 0.24, 0.7), DARK)
			k.post(Vector3(-0.2, 0.2, 0), 0.16, 0.16, 0.55, METAL, 10)
			k.rod(Vector3(-0.2, 0.62, 0), Vector3(0.35, 0.62, 0), 0.05, METAL)
			k.rod(Vector3(0.28, 0.42, 0), Vector3(0.34, 0.42, 0), 0.30, WOOD, 12)
			k.box(Vector3(-0.2, 0.80, 0), Vector3(0.25, 0.08, 0.25), c)
		17:  # Time tower: rings of crystal around a spire.
			k.post(Vector3.ZERO, 1.36, 1.28, 0.28, STONE.darkened(0.2), 6)
			k.post(Vector3(0, 0.28, 0), 0.62, 0.30, y - 0.6, Color(0.30, 0.32, 0.40), 6)
			var glow := GLOW
			glow.a = 0.5
			k.post(Vector3(0, y - 0.35, 0), 0.0, 0.34, 0.42, glow, 6)
			k.post(Vector3(0, y + 0.07, 0), 0.34, 0.0, 0.62, glow, 6)
			for i in 6:
				var a := TAU * i / 6.0
				k.post(Vector3(sin(a) * 1.02, 0.28, cos(a) * 1.02), 0.12, 0.06, 0.75, STONE, 5)
				k.post(Vector3(sin(a) * 1.02, 1.03, cos(a) * 1.02), 0.09, 0.0, 0.28, glow, 5)
			k.post(Vector3(0, y * 0.5, 0), 0.56, 0.56, 0.10, c, 6)
			k.limb = 5
			for i in 12:
				var a := TAU * i / 12.0
				k.box(Vector3(sin(a) * 0.82, y * 0.72, cos(a) * 0.82), Vector3(0.30, 0.09, 0.07), Color(0.80, 0.70, 0.36), a)
			k.limb = 0
		_:
			k.post(Vector3.ZERO, 1.0, 1.0, maxf(y, 0.4), STONE, 6)
	var m := k.done()
	_cache[key] = m
	return m


static func _shed(k: Kit, p: Vector3, s: Vector3, col: Color, c: Color) -> void:
	k.box(p + Vector3(0, s.y * 0.5, 0), s, col)
	var e := Vector3(s.x * 0.56, 0, s.z * 0.60)
	var y := s.y
	var top := y + 0.42
	var a := p + Vector3(-e.x, y, -e.z)
	var b := p + Vector3(e.x, y, -e.z)
	var d := p + Vector3(-e.x, y, e.z)
	var f := p + Vector3(e.x, y, e.z)
	var u := p + Vector3(-e.x, top, 0)
	var v := p + Vector3(e.x, top, 0)
	var roof := c.lerp(Color(0.45, 0.33, 0.28), 0.35)
	k.quad(d, u, v, f, roof)
	k.quad(b, v, u, a, roof)
	k.tri(a, u, d, Vector3(-1, 0, 0), col)
	k.tri(f, v, b, Vector3(1, 0, 0), col)
	k.quad(a, d, f, b, roof.darkened(0.4))
	k.box(p + Vector3(0, 0.28, s.z * 0.5 + 0.01), Vector3(0.34, 0.56, 0.04), HOLE)


static func _barracks(k: Kit, y: float, n: int, turn: float, col: Color, c: Color) -> void:
	var r := 1.30 if n > 4 else (1.36 if n == 4 else 1.46)
	var paint := Color(col.r, col.g, col.b).lerp(Color(0.75, 0.72, 0.68), 0.12)
	k.post(Vector3.ZERO, r, r, 0.16, DARK, n, turn)
	k.post(Vector3(0, 0.16, 0), r * 0.90, r * 0.86, y - 0.36, paint.darkened(0.12), n, turn)
	k.post(Vector3(0, y - 0.20, 0), r * 0.96, r * 0.96, 0.10, DARK, n, turn)
	k.post(Vector3(0, y - 0.10, 0), r * 0.90, r * 0.46, 0.32, paint, n, turn)
	k.post(Vector3(0, y + 0.22, 0), r * 0.30, r * 0.30, 0.10, c, n, turn)
	_flag(k, Vector3(0, y + 0.30, 0), c)


# One cell of a wall, a gate or a sluice. Side i of the hexagon faces the neighbour i.
static func _wall(k: Kit, kind: int, c: Color, h: int, links: int, open: float) -> void:
	var y := h * LH
	var r := 0.5774
	var at := func(i: int, rad: float, z: float) -> Vector3:
		# Corner i lies between the sides i − 1 and i, clockwise from the upper right.
		var a := -PI / 6.0 + PI / 3.0 * i
		return Vector3(cos(a) * rad, z, sin(a) * rad)
	if kind == 2:
		for i in 6:
			var linked := links >> i & 1 == 1
			var a: Vector3 = at.call(i, r, -0.4)
			var b: Vector3 = at.call(i + 1, r, -0.4)
			var u := Vector3(0, y + 0.4, 0)
			k.quad(b, b + u, a + u, a, STONE)
			k.tri(Vector3(0, y, 0), a + u, b + u, Vector3.UP, STONE.lightened(0.05))
			if not linked:
				var mid := (a + b) * 0.5
				var out := Vector3(mid.x, 0, mid.z).normalized()
				var turn := atan2(out.x, out.z)
				for l in range(1, h):
					k.box(Vector3(mid.x, l * LH, mid.z), Vector3(0.58, 0.035, 0.03), DARK, turn)
				k.box(Vector3(mid.x, y + 0.10, mid.z) - out * 0.06, Vector3(0.24, 0.24, 0.11), STONE, turn)
				k.box(Vector3(mid.x, y - 0.22, mid.z), Vector3(0.58, 0.10, 0.035), c, turn)
		return
	# The way through leads across the line of the wall.
	var axis := 0
	for i in 3:
		if links >> i & 1 == 1 and links >> (i + 3) & 1 == 1:
			axis = i
	for i in 6:
		if links >> i & 1 == 1 and links >> ((i + 3) % 6) & 1 == 0 and links & (links - 1) == 0:
			axis = i % 3
	var turn := -PI / 3.0 * axis
	var keep := k.base
	k.base = keep * Transform3D(Basis(Vector3.UP, turn), Vector3.ZERO)
	var door := (0.6 + 0.8 * h) * LH
	if kind == 16:
		door = 0.85
	var top := maxf(door + 0.22, y)
	for x: float in [-0.42, 0.42]:
		k.box(Vector3(x, top * 0.5 - 0.2, 0), Vector3(0.18, top + 0.4, 0.92), STONE)
	k.box(Vector3(0, (door + top) * 0.5 + 0.06, 0), Vector3(1.02, top - door + 0.12, 0.70), STONE.darkened(0.05))
	k.box(Vector3(0, top + 0.13, 0), Vector3(1.0, 0.05, 0.74), c)
	if kind == 3:
		for x: float in [-1.0, 1.0]:
			var save := k.base
			k.base = k.base * Transform3D(Basis(Vector3.UP, x * open * 1.5), Vector3(x * 0.33, 0, 0.0))
			k.box(Vector3(-x * 0.165, door * 0.5, 0), Vector3(0.32, door, 0.07), WOOD)
			k.box(Vector3(-x * 0.165, door * 0.3, 0), Vector3(0.33, 0.05, 0.09), METAL)
			k.box(Vector3(-x * 0.165, door * 0.75, 0), Vector3(0.33, 0.05, 0.09), METAL)
			k.base = save
	else:
		k.box(Vector3(0, 0.40 + open * 0.75, 0), Vector3(0.68, 0.80, 0.08), METAL)
		for i in 3:
			k.box(Vector3(-0.2 + 0.2 * i, 0.40 + open * 0.75, 0.05), Vector3(0.04, 0.80, 0.03), DARK)
	k.base = keep


static func _glider(k: Kit, p: Vector3, c: Color, s: float) -> void:
	var keep := k.base
	k.base = keep * Transform3D(Basis.IDENTITY.scaled(Vector3(s, s, s)), p)
	var cloth := Color(0.94, 0.90, 0.80)
	for z: float in [-1.0, 1.0]:
		var a := Vector3(0.45, 0.05, 0)
		var b := Vector3(-0.25, 0.22, z * 1.15)
		var d := Vector3(-0.50, 0.05, 0)
		var n := Vector3(0, 1, 0)
		k.tri(a, b, d, n, cloth)
		k.tri(a, d, b, -n, cloth)
		k.tri(a * 0.6 + b * 0.4, b, d * 0.4 + b * 0.6, n, c)
		k.rod(a, b, 0.02, WOOD, 4)
		k.rod(d, b, 0.015, WOOD, 4)
	k.rod(Vector3(0.5, 0.05, 0), Vector3(-0.6, 0.05, 0), 0.03, WOOD, 5)
	k.rod(Vector3(0.05, 0.05, 0), Vector3(0.05, -0.35, 0), 0.02, WOOD, 4)
	k.base = keep


static func glider(player: int, size: int) -> ArrayMesh:
	var key := "g%d|%d" % [player, size]
	if not _cache.has(key):
		var k := Kit.new()
		_glider(k, Vector3.ZERO, owner_colour(player), 0.8 + 0.18 * size)
		_cache[key] = k.done()
	return _cache[key]


# A ring of branches: a cone whose lower rim is notched.
static func _skirt(k: Kit, y: float, r: float, h: float, col: Color, turn: float) -> void:
	var top := Vector3(0, y + h, 0)
	for i in 6:
		var a := turn + TAU * i / 6.0
		var b := a + TAU / 12.0
		var c := a + TAU / 6.0
		var p := Vector3(sin(a) * r, y - 0.05, cos(a) * r)
		var q := Vector3(sin(b) * r * 0.70, y + 0.05, cos(b) * r * 0.70)
		var s := Vector3(sin(c) * r, y - 0.05, cos(c) * r)
		k.tri(p, top, q, (top - p).cross(q - p).normalized() * -1.0, col)
		k.tri(q, top, s, (top - q).cross(s - q).normalized() * -1.0, col.darkened(0.06))


# A lump of leaves: a ball with few faces and uneven corners.
static func _crown(k: Kit, p: Vector3, r: float, col: Color, seed_: int) -> void:
	var rnd := RandomNumberGenerator.new()
	rnd.seed = seed_
	var rows := []
	for j in 3:
		var t := PI * (j + 1) / 4.0
		var row: Array[Vector3] = []
		for i in 6:
			var a := TAU * (i + 0.5 * (j % 2)) / 6.0
			row.append(Vector3(sin(t) * sin(a), cos(t), sin(t) * cos(a)) * r * rnd.randf_range(0.88, 1.14))
		rows.append(row)
	var face := func(a: Vector3, b: Vector3, c: Vector3) -> void:
		var n := (b - a).cross(c - a).normalized()
		var mid := (a + b + c) / 3.0
		if n.dot(mid) < 0.0:
			n = -n
		k.tri(p + a, p + b, p + c, (n + mid / r * 0.7).normalized(), col)
	for i in 6:
		var m := (i + 1) % 6
		face.call(Vector3(0, r, 0), rows[0][i], rows[0][m])
		face.call(Vector3(0, -r * 0.9, 0), rows[2][i], rows[2][m])
		for j in 2:
			var u: Array = rows[j]
			var w: Array = rows[j + 1]
			if j == 0:
				face.call(u[i], w[i], u[m])
				face.call(u[m], w[i], w[m])
			else:
				face.call(u[i], w[i], w[m])
				face.call(u[i], w[m], u[m])


# Small things that lie on the map.
static func thing(name: String) -> ArrayMesh:
	if _cache.has(name):
		return _cache[name]
	var k := Kit.new()
	match name:
		"needle":
			k.post(Vector3(0, -0.05, 0), 0.075, 0.05, 0.42, WOOD.darkened(0.25), 5, 0.0, false)
			k.limb = 1
			for i in 4:
				var g := Color(0.17, 0.36, 0.27).lerp(Color(0.32, 0.50, 0.34), i / 3.0)
				_skirt(k, 0.24 + 0.31 * i, 0.46 - 0.095 * i, 0.52 - 0.02 * i, g, i)
		"leaf":
			k.post(Vector3(0, -0.05, 0), 0.075, 0.045, 0.62, WOOD.darkened(0.15), 5, 0.0, false)
			k.limb = 1
			_crown(k, Vector3(0.02, 0.86, 0), 0.40, Color(0.37, 0.52, 0.25), 1)
			_crown(k, Vector3(0.23, 0.68, 0.10), 0.25, Color(0.30, 0.45, 0.22), 2)
			_crown(k, Vector3(-0.21, 0.72, -0.13), 0.26, Color(0.34, 0.49, 0.23), 3)
			_crown(k, Vector3(-0.05, 1.10, 0.10), 0.24, Color(0.47, 0.60, 0.30), 4)
		"bush":
			k.limb = 1
			_crown(k, Vector3(0, 0.17, 0), 0.27, Color(0.42, 0.56, 0.30), 5)
			_crown(k, Vector3(0.19, 0.12, 0.10), 0.19, Color(0.36, 0.51, 0.26), 6)
			_crown(k, Vector3(-0.17, 0.12, 0.08), 0.18, Color(0.46, 0.60, 0.33), 7)
			for i in 9:
				var a := i * 2.4
				k.ball(Vector3(sin(a) * 0.23, 0.24 + 0.05 * (i % 3), cos(a) * 0.21), 0.048, Color(1.0, 0.20, 0.26), 1.0, 4)
		"lump":
			_crown(k, Vector3.ZERO, 0.5, Color.WHITE, 9)
		"food", "timber", "stone", "metal", "crystal":
			var i := ["food", "timber", "stone", "metal", "crystal"].find(name)
			var col: Color = [Color(0.86, 0.36, 0.26), WOOD, STONE, Color(0.72, 0.52, 0.34), GLOW][i]
			if i == 4:
				col.a = 0.5
			for j in 4:
				if i == 1:
					k.rod(Vector3(-0.25, 0.08 + 0.13 * (j / 3), -0.18 + 0.15 * (j % 3)), Vector3(0.25, 0.08 + 0.13 * (j / 3), -0.18 + 0.15 * (j % 3)), 0.07, col, 7)
				elif i == 4:
					k.post(Vector3(-0.15 + 0.1 * j, 0, 0.1 * (j % 2)), 0.08, 0.0, 0.30 + 0.1 * (j % 2), col, 5)
				else:
					k.box(Vector3(-0.14 + 0.28 * (j % 2), 0.10, -0.12 + 0.26 * (j / 2)), Vector3(0.22, 0.20, 0.20), col.lightened(0.06 * j), 0.3 * j)
		"ruin":
			var r := RandomNumberGenerator.new()
			r.seed = 3
			for j in 9:
				var p := Vector3(r.randf_range(-0.36, 0.36), 0.07, r.randf_range(-0.36, 0.36))
				k.box(p, Vector3(r.randf_range(0.12, 0.3), r.randf_range(0.1, 0.25), r.randf_range(0.12, 0.3)), STONE.darkened(r.randf_range(0.0, 0.4)), r.randf() * 3.0, r.randf_range(-0.4, 0.4))
		"charge":
			k.box(Vector3(0, 0.14, 0), Vector3(0.34, 0.26, 0.26), Color(0.75, 0.16, 0.12))
			k.post(Vector3(0, 0.26, 0), 0.05, 0.05, 0.10, HOLE, 6)
		"shot0":
			k.rod(Vector3(0, 0, -0.35), Vector3(0, 0, 0.35), 0.03, Color(0.45, 0.26, 0.12), 5)
		"shot1":
			var q := Color(1.0, 0.45, 1.0, 0.5)
			k.ball(Vector3.ZERO, 0.14, q, 1.0, 8)
		"shot2":
			k.rod(Vector3(0, 0, -0.30), Vector3(0, 0, 0.26), 0.014, WOOD, 4)
			k.rod(Vector3(0, 0, 0.22), Vector3(0, 0, 0.34), 0.035, METAL, 4, 0.0)
		"ring":
			for i in 40:
				var a := TAU * i / 40
				var b := TAU * (i + 1) / 40
				var w := Color(1, 1, 1, 0.5)
				k.quad(Vector3(sin(a), 0, cos(a)) * 1.0, Vector3(sin(a), 0, cos(a)) * 0.84, Vector3(sin(b), 0, cos(b)) * 0.84, Vector3(sin(b), 0, cos(b)) * 1.0, w)
		"portal":
			var q := Color(0.5, 0.9, 1.0, 0.5)
			k.limb = 5
			for i in 24:
				var a := TAU * i / 24.0
				var u := Vector3(cos(a), sin(a) + 1.1, 0) * 0.9
				var b := TAU * (i + 1) / 24.0
				k.rod(u, Vector3(cos(b), sin(b) + 1.1, 0) * 0.9, 0.07 + 0.04 * (i % 3), q, 5)
		"worm":
			var p := Vector3(0, 0, 0)
			for i in 10:
				var a := i * 0.35
				var q := Vector3(0, sin(a) * 1.4, -1.6 + i * 0.36)
				k.ball(q, 0.62 - 0.03 * absi(i - 5), Color(0.35, 0.65, 0.85).lerp(Color(0.75, 0.35, 0.9), i / 10.0), 1.0, 10)
				p = q
			for i in 8:
				var a := TAU * i / 8.0
				k.post(p + Vector3(sin(a) * 0.3, cos(a) * 0.3, 0.3), 0.08, 0.0, 0.3, Color(0.95, 0.95, 0.9), 4)
		"tube":
			k.rod(Vector3(0, 0, 0), Vector3(0, 0, 1), 0.16, METAL, 10)
			k.rod(Vector3(0, 0, 0.0), Vector3(0, 0, 0.04), 0.20, DARK, 10)
		"hex":
			for i in 6:
				var f := func(j: int, yy: float) -> Vector3:
					var a := -PI / 6.0 + PI / 3.0 * j
					return Vector3(cos(a) * 0.5774, yy, sin(a) * 0.5774)
				k.tri(Vector3(0, 1, 0), f.call(i, 1.0), f.call(i + 1, 1.0), Vector3.UP, Color.WHITE)
				k.quad(f.call(i + 1, 0.0), f.call(i + 1, 1.0), f.call(i, 1.0), f.call(i, 0.0), Color.WHITE)
	var m := k.done()
	_cache[name] = m
	return m
