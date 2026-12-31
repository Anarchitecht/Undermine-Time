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

# The colours of the 15 levels, from −7 to +7: violet far below, yellow just under the surface.
const DEPTH: Array[Color] = [Color(0.69, 0.42, 0.85), Color(0.50, 0.50, 0.90), Color(0.30, 0.62, 0.86), Color(0.18, 0.74, 0.70),
	Color(0.32, 0.82, 0.48), Color(0.66, 0.87, 0.30), Color(0.99, 0.90, 0.30), Color(0.82, 0.88, 0.94), Color(0.82, 0.88, 0.94), Color(0.82, 0.88, 0.94),
	Color(0.82, 0.88, 0.94), Color(0.82, 0.88, 0.94), Color(0.82, 0.88, 0.94), Color(0.82, 0.88, 0.94), Color(0.82, 0.88, 0.94)]

static var _cache := {}
static var _mats := {}
static var _pats: Texture2DArray
static var _made: Texture2DArray
static var _cut := 1000.0


static func _pair(name: String) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.set_meta("name", name)
	if name == "":
		patterns(m)
		if _made == null:
			_made = _layers(ClassDB.class_call_static("Bridge", "surfaces", 512), 512, Image.FORMAT_R8)
		m.set_shader_parameter("made", _made)
	m.next_pass = ShaderMaterial.new()
	return m


# The shader that leaves out pixels is used only where it is needed: it is slower.
static func _choose(m: ShaderMaterial) -> void:
	if m.has_meta("name"):
		var name: String = m.get_meta("name") + ("_cut" if _cut < 999.0 or m.has_meta("thin") else "")
		m.shader = load("res://shaders/art%s.gdshader" % name)
		if m.next_pass != null:
			m.next_pass.shader = load("res://shaders/outline%s.gdshader" % name)


# Gives a material the patterns, which are computed on the first call.
static func patterns(m: ShaderMaterial) -> void:
	if _pats == null:
		_pats = _layers(ClassDB.class_call_static("Bridge", "patterns", 1024), 1024, Image.FORMAT_RGBA8)
	m.set_shader_parameter("pat", _pats)


static func _layers(bytes: Array, size: int, format: Image.Format) -> Texture2DArray:
	var list: Array[Image] = []
	for b: PackedByteArray in bytes:
		var i := Image.create_from_data(size, size, false, format, b)
		i.generate_mipmaps()
		list.append(i)
	var t := Texture2DArray.new()
	t.create_from_images(list)
	return t


static func plant_material() -> ShaderMaterial:
	if not _mats.has("plant"):
		var m := ShaderMaterial.new()
		m.shader = load("res://shaders/plant.gdshader")
		m.set_shader_parameter("cut_y", _cut)
		_mats["plant"] = m
	return _mats["plant"]


static func _keep(key: Variant, m: ShaderMaterial, thin := false) -> ShaderMaterial:
	_mats[key] = m
	if thin:
		m.set_meta("thin", true)
	_choose(m)
	m.set_shader_parameter("cut_y", _cut)
	if m.next_pass != null:
		m.next_pass.set_shader_parameter("cut_y", _cut)
	return m


# The material of structures and things: solidity, damage and built share, each from 0 to 1;
# whether its wheels turn; and its height in levels, for a share below 1.
static func material(solid := 1.0, damage := 0.0, part := 1.0, busy := false, levels := 1, edge := true) -> ShaderMaterial:
	var rise := roundi(part * 20)
	var key := Vector4i(roundi(solid * 10) + (100 if busy else 0) + (0 if edge else 1000), roundi(damage * 5), rise, levels if rise < 20 else 0)
	if _mats.has(key):
		return _mats[key]
	var m := _pair("")
	var top := 1000.0 if rise >= 20 else maxf(0.10, (levels * LH + 0.25) * rise / 20.0)
	var v := Vector4(roundi(solid * 10) / 10.0, key.y / 5.0, 1.0 if busy else 0.0, top)
	m.set_shader_parameter("look", v)
	m.next_pass.set_shader_parameter("look", v)
	if not edge:
		m.next_pass = null
	return _keep(key, m, solid < 0.99 or key.y > 0)


# The material of figures; `thin` for those that are partly seen through.
static func figure_material(thin := false) -> ShaderMaterial:
	var key := "thin" if thin else "figure"
	return _mats[key] if _mats.has(key) else _keep(key, _pair("_figure"), thin)


# The material of what lies above the cut of a level view, or below its ground: seen through (§18.5).
static func glass(figure := false) -> ShaderMaterial:
	var key := "glass_figure" if figure else "glass"
	if not _mats.has(key):
		var m := ShaderMaterial.new()
		m.shader = load("res://shaders/%s.gdshader" % key)
		m.render_priority = 2 if figure else 1
		_mats[key] = m
	return _mats[key]


# People in a tunnel: solid, and seen through the ground above them.
static func below_material() -> ShaderMaterial:
	if not _mats.has("below"):
		var m := ShaderMaterial.new()
		m.shader = load("res://shaders/art_figure_through.gdshader")
		m.render_priority = 3
		m.next_pass = ShaderMaterial.new()
		m.next_pass.shader = load("res://shaders/outline_figure_through.gdshader")
		m.next_pass.render_priority = 3
		m.next_pass.next_pass = ShaderMaterial.new()
		m.next_pass.next_pass.shader = load("res://shaders/glass_figure_behind.gdshader")
		m.next_pass.next_pass.render_priority = 3
		_mats["below"] = m
	return _mats["below"]


# Shows a mesh with its material; `look` holds the first values of `material`. The details lie in a
# child without outline and shadow, which is not drawn from far away.
static func dress(n: MeshInstance3D, mesh: ArrayMesh, look := [1.0, 0.0, 1.0, false, 1]) -> void:
	n.mesh = mesh
	var veil: bool = n.get_meta("veil", false)
	n.material_override = glass() if veil else material.callv(look)
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF if veil else GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	var f: MeshInstance3D = n.get_node_or_null("fine")
	if not mesh.has_meta("fine"):
		if f != null:
			f.free()
		return
	if f == null:
		f = MeshInstance3D.new()
		f.name = "fine"
		f.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		f.visibility_range_end = 44.0
		n.add_child(f)
	f.mesh = mesh.get_meta("fine")
	f.material_override = glass() if veil else material.callv(look + [false])


static func set_cut(y: float) -> void:
	_cut = y
	for m: ShaderMaterial in _mats.values():
		_choose(m)
		m.set_shader_parameter("cut_y", y)
		if m.next_pass != null:
			m.next_pass.set_shader_parameter("cut_y", y)


static func owner_colour(p: int) -> Color:
	return COLOURS[p] if p >= 0 and p < COLOURS.size() else Color(0.6, 0.6, 0.6)


# ---- a mesh put together from parts ----

# What a face of a structure is made of; the shader draws its joints (art.gdshader).
enum { PLAIN, STONEWORK, BOARDS, TILES, THATCH, LEVELS }
# What moves in the shader: a turning part (structures); see art.gdshaderinc for the limbs of figures.
enum { STILL = 0, TURNS = 5, WAVES = 20, WHEEL = 21, HOVERS = 22, WRIGGLES = 23 }


class Kit:
	var st := SurfaceTool.new()
	var small := SurfaceTool.new()   # details of a structure: drawn without outline and shadow
	var split := false               # whether small shapes go there by themselves
	var fine := false                # whether shapes go there now
	var coarse := false              # fewer corners, for figures seen from far
	var bits := 0
	var limb := 0
	var stuff := 0.0                 # structures: the material; figures: weapons and height
	var pivot := Vector2.ZERO        # structures: the axle of a wheel; figures: where a limb hangs
	var folds := 0.0                 # how much darker every second corner of a loft is
	var base := Transform3D.IDENTITY
	var lot := Transform3D.IDENTITY  # structures: turn and size that keep it on its cells
	var tilt := Basis.IDENTITY       # the same for normals

	func _init() -> void:
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		small.begin(Mesh.PRIMITIVE_TRIANGLES)

	func corner(p: Vector3, n: Vector3, col: Color, uv: Vector2) -> void:
		var to := st
		if fine:
			to = small
			bits += 1
		to.set_color(col)
		to.set_normal((tilt * (base.basis * n)).normalized())
		to.set_uv(uv)
		to.set_uv2(Vector2(limb, stuff))
		to.add_vertex(lot * (base * p))

	# Where a point of a flat face lies on the pattern: along the face, and up its slope.
	func _on(p: Vector3, n: Vector3) -> Vector2:
		if limb != 0 or stuff == 0.0 or stuff > 9.0:
			return pivot
		var q := base * p
		var m := (base.basis * n).normalized()
		if absf(m.y) > 0.96:
			return Vector2(q.x, q.z)
		var t := Vector3.UP.cross(m).normalized()
		return Vector2(q.dot(t), q.dot(m.cross(t)) if m.y > 0.2 else q.y)

	func tri(a: Vector3, b: Vector3, c: Vector3, n: Vector3, col: Color) -> void:
		# The front of a face is the side of its normal: back faces are not drawn.
		if (b - a).cross(c - a).dot(n) > 0.0:
			var x := b
			b = c
			c = x
		for p: Vector3 in [a, b, c]:
			corner(p, n, col, _on(p, n))

	func quad(a: Vector3, b: Vector3, c: Vector3, d: Vector3, col: Color) -> void:
		var n := (c - a).cross(b - a).normalized()
		tri(a, b, c, n, col)
		tri(a, c, d, n, col)

	# A flat piece that is seen from both sides.
	func sheet(a: Vector3, b: Vector3, c: Vector3, d: Vector3, col: Color) -> void:
		quad(a, b, c, d, col)
		quad(d, c, b, a, col)

	# p is the middle of the box; `narrow` is the size of its top as a share of its bottom.
	func box(p: Vector3, s: Vector3, col: Color, turn := 0.0, tilt := 0.0, under := true, narrow := 1.0) -> void:
		var keep := base
		var was := fine
		fine = fine or split and maxf(s.x, maxf(s.y, s.z)) < 0.62
		base = base * Transform3D(Basis(Vector3.UP, turn) * Basis(Vector3.RIGHT, tilt), p)
		var h := s * 0.5
		var v: Array[Vector3] = []
		for i in 8:
			var k := narrow if i & 2 else 1.0
			v.append(Vector3(h.x * k if i & 1 else -h.x * k, h.y if i & 2 else -h.y, h.z * k if i & 4 else -h.z * k))
		quad(v[4], v[6], v[7], v[5], col)
		quad(v[1], v[3], v[2], v[0], col)
		quad(v[5], v[7], v[3], v[1], col)
		quad(v[0], v[2], v[6], v[4], col)
		quad(v[6], v[2], v[3], v[7], col)
		if under:
			quad(v[0], v[4], v[5], v[1], col)
		base = keep
		fine = was

	# A round or angular post: radii at the bottom and the top, from height y to y + h.
	func post(p: Vector3, r0: float, r1: float, h: float, col: Color, n := 10, turn := 0.0, cap := true, foot := true) -> void:
		var was := fine
		fine = fine or split and maxf(r0, r1) < 0.24 and (h < 0.50 or maxf(r0, r1) < 0.05)
		if coarse:
			n = mini(n, 4)
			cap = false
		var smooth := n >= 9
		var lean := Vector3(0, (r0 - r1) / maxf(absf(h), 0.01), 0)
		var slope := sqrt(h * h + (r0 - r1) * (r0 - r1)) if absf(r0 - r1) > absf(h) * 0.4 else absf(h)
		var tile := limb == 0 and stuff > 0.0 and stuff < 9.0
		var wide := maxf(r0, r1) * TAU / n
		var from := (base * p).y
		for i in n:
			var a := turn + TAU * i / n
			var b := turn + TAU * (i + 1) / n
			var u := Vector3(sin(a), 0, cos(a))
			var w := Vector3(sin(b), 0, cos(b))
			var top := p + Vector3(0, h, 0)
			var m := (u + w).normalized() + lean
			var nu := (u + lean) if smooth else m
			var nw := (w + lean) if smooth else m
			var uv := [Vector2(i * wide, from), Vector2((i + 1) * wide, from), Vector2((i + 1) * wide, from + slope), Vector2(i * wide, from + slope)]
			if not tile:
				uv = [pivot, pivot, pivot, pivot]
			_tri3(p + u * r0, top + u * r1, top + w * r1, nu, nu, nw, col, uv[0], uv[3], uv[2])
			_tri3(p + u * r0, top + w * r1, p + w * r0, nu, nw, nw, col, uv[0], uv[2], uv[1])
			if cap and r1 > 0.001:
				tri(top, top + w * r1, top + u * r1, Vector3.UP, col)
			if cap and foot and r0 > 0.001:
				tri(p, p + u * r0, p + w * r0, Vector3.DOWN, col)
		fine = was

	func _tri3(a: Vector3, b: Vector3, c: Vector3, na: Vector3, nb: Vector3, nc: Vector3, col: Color, ta := Vector2.INF, tb := Vector2.INF, tc := Vector2.INF) -> void:
		# A face without area at the tip of a cone or the pole of a ball is left out.
		if (b - a).cross(c - a).length_squared() < 1e-14:
			return
		if ta == Vector2.INF:
			ta = pivot
			tb = pivot
			tc = pivot
		if (b - a).cross(c - a).dot(na + nb + nc) > 0.0:
			corner(a, na, col, ta)
			corner(c, nc, col, tc)
			corner(b, nb, col, tb)
		else:
			corner(a, na, col, ta)
			corner(b, nb, col, tb)
			corner(c, nc, col, tc)

	func ball(p: Vector3, r: float, col: Color, squash := 1.0, n := 10, rings := 0) -> void:
		var was := fine
		fine = fine or split and r < 0.24
		if rings == 0:
			rings = maxi(4, n / 2)
		if coarse:
			n = mini(n, 5)
			rings = 3
		var f := func(t: float, s: float) -> Vector3: return Vector3(sin(t) * sin(s), cos(t), sin(t) * cos(s))
		var k := Vector3(r, r * squash, r)
		for j in rings:
			var a := PI * j / rings
			var b := PI * (j + 1) / rings
			for i in n:
				var c := TAU * i / n
				var d := TAU * (i + 1) / n
				var u: Vector3 = f.call(a, c)
				var v: Vector3 = f.call(a, d)
				var w: Vector3 = f.call(b, d)
				var x: Vector3 = f.call(b, c)
				_tri3(p + u * k, p + v * k, p + w * k, u, v, w, col)
				_tri3(p + u * k, p + w * k, p + x * k, u, w, x, col)
		fine = was

	func rod(a: Vector3, b: Vector3, r: float, col: Color, n := 6, r1 := -1.0, cap := true) -> void:
		var d := b - a
		var keep := base
		var up := d.normalized()
		var side := up.cross(Vector3.FORWARD if absf(up.z) < 0.9 else Vector3.RIGHT).normalized()
		base = base * Transform3D(Basis(side, up, side.cross(up)), a)
		var s := stuff
		if s < 9.0:
			stuff = 0.0
		post(Vector3.ZERO, r, r if r1 < 0.0 else r1, d.length(), col, n, 0.0, cap)
		stuff = s
		base = keep

	# A skin over rings, each [middle, half width, half depth, colour], from the bottom up or the
	# top down. `square` 1 makes rings of 8 corners rectangles
	# with cut corners, 0 makes them round.
	func loft(rings: Array, n: int, square := 0.0, ends := true) -> void:
		var was := fine
		fine = fine or split and maxf(rings[0][1], rings[-1][1]) < 0.24
		if coarse:
			n = 4
			ends = false
			while rings.size() > 3:
				rings = rings.filter(func(q: Array) -> bool: return q == rings[0] or q == rings[-1] or rings.find(q) % 2 == 0) if rings.size() > 4 else [rings[0], rings[2], rings[3]]
		var at := func(j: int, i: int) -> Vector3:
			var a := TAU * (i + 0.5) / n
			var s := sin(a)
			var c := cos(a)
			if square > 0.5:
				# Eight corners: a rectangle whose corners are cut a little.
				if n == 4:
					s = signf(s) * 0.96
					c = signf(c)
				elif absf(s) > absf(c):
					s = signf(s)
					c = signf(c) * 0.55
				else:
					s = signf(s) * 0.78
					c = signf(c)
			return Vector3(s * rings[j][1], 0, c * rings[j][2]) + rings[j][0]
		var normal := func(j: int, i: int) -> Vector3:
			var p: Vector3 = at.call(j, i) - rings[j][0]
			var o := Vector3(p.x / maxf(0.001, rings[j][1] * rings[j][1]), 0, p.z / maxf(0.001, rings[j][2] * rings[j][2])).normalized()
			var lo := maxi(0, j - 1)
			var hi := mini(rings.size() - 1, j + 1)
			var along: Vector3 = at.call(hi, i) - at.call(lo, i)
			return (o - along * (o.dot(along) / maxf(1e-9, along.length_squared()))).normalized()
		for j in rings.size() - 1:
			for i in n:
				var a: Vector3 = at.call(j, i)
				var b: Vector3 = at.call(j, i + 1)
				var c: Vector3 = at.call(j + 1, i + 1)
				var d: Vector3 = at.call(j + 1, i)
				var na: Vector3 = normal.call(j, i)
				var nb: Vector3 = normal.call(j, i + 1)
				var nc: Vector3 = normal.call(j + 1, i + 1)
				var nd: Vector3 = normal.call(j + 1, i)
				var low: Color = rings[j][3]
				var high: Color = rings[j + 1][3]
				var f0 := folds if i % 2 == 0 else 0.0
				var f1 := folds - f0
				_loft_tri(a, d, c, na, nd, nc, low.darkened(f0), high.darkened(f0), high.darkened(f1))
				_loft_tri(a, c, b, na, nc, nb, low.darkened(f0), high.darkened(f1), low.darkened(f1))
		if ends:
			for j: int in [0, rings.size() - 1]:
				if rings[j][1] < 0.004:
					continue
				var o: Vector3 = ((rings[j][0] as Vector3) - (rings[1 if j == 0 else j - 1][0] as Vector3)).normalized()
				for i in n:
					tri(rings[j][0], at.call(j, i), at.call(j, i + 1), o, rings[j][3])
		fine = was

	func _loft_tri(a: Vector3, b: Vector3, c: Vector3, na: Vector3, nb: Vector3, nc: Vector3, ca: Color, cb: Color, cc: Color) -> void:
		var x := (b - a).cross(c - a)
		if x.length_squared() < 1e-14:
			return
		corner(a, na, ca, pivot)
		if x.dot(na + nb + nc) > 0.0:
			corner(c, nc, cc, pivot)
			corner(b, nb, cb, pivot)
		else:
			corner(b, nb, cb, pivot)
			corner(c, nc, cc, pivot)

	func done() -> ArrayMesh:
		# Shared corners are stored and moved once.
		st.index()
		var m := st.commit()
		if bits > 0:
			small.index()
			m.set_meta("fine", small.commit())
		return m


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

# The parts of a figure that move on their own (art.gdshaderinc).
enum { BODY, LEG_L, LEG_R, ARM_L, ARM_R, SHIN_L = 6, SHIN_R, FORE_L, FORE_R, HELD_R, HELD_L, TAILS, HEAD, LASH, TOOL, ROLLS, CART }


# kind: 0 worker, 1 soldier, 2 spy, 3 mutant, 4 carrier. The figure looks along +Z. Heights are
# shares of its own height (`coarse`: a figure with fewer faces, for a view from far): ground 0, knee 0.235, hip 0.45, hand 0.375, elbow 0.55, shoulder 0.715.
static func figure(kind: int, n: Array, player: int, load_kind := -1, coarse := false) -> ArrayMesh:
	var key := "f%d|%s|%d|%d|%s" % [kind, n, player, load_kind, coarse]
	if _cache.has(key):
		return _cache[key]
	var k := Kit.new()
	k.coarse = coarse
	var men: int = clampi(n[0] + n[1] + n[2], 1, 6)
	var h: float = HEIGHTS[1] * LH
	if kind == 1:
		h = HEIGHTS[men] * LH
	elif kind == 3:
		h = 6.0 * LH
	k.base = Transform3D(Basis.IDENTITY.scaled(Vector3(h, h, h)), Vector3.ZERO)
	# The shader learns the height and the weapons from every corner.
	var arms := 0
	if kind == 1:
		arms = (1 if n[0] > 0 else 0) + (2 if n[1] > 0 else 0) + (4 if n[2] > 0 else 0)
	k.stuff = 100.0 + 10.0 * arms + h
	var sleeve := owner_colour(player)
	var skin := Color(SKIN, 0.9)
	var hair := Color(0.40, 0.27, 0.17, 0.8)
	var torso := Color(0.78, 0.75, 0.69)
	var boots := Color(0.27, 0.20, 0.16)
	var belt := Color(0.33, 0.22, 0.14)
	var broad := 1.0
	if kind == 0 or kind == 4:
		torso = Color(0.70, 0.56, 0.38)
		broad = 0.95
	elif kind == 1:
		broad = 1.0 + 0.35 * n[0] / men - 0.15 * n[2] / men
		if n[1] == men:
			torso = Color(0.66, 0.62, 0.72)
		elif n[2] == men:
			torso = Color(0.66, 0.70, 0.58)
	elif kind == 2:
		torso = Color(0.24, 0.25, 0.31)
		boots = Color(0.12, 0.12, 0.15)
		belt = Color(0.10, 0.10, 0.12)
	var tw := 0.29 * broad
	var td := 0.16 * (0.8 + 0.2 * broad)
	var hand := tw * 0.5 + 0.048
	if kind == 3:
		_mutant(k, h)
		return _finish(key, k)
	var limbs := sleeve if kind != 2 else sleeve.lerp(torso, 0.45)
	_body(k, h, broad, tw, td, hand, limbs, skin, torso, boots, belt, 1.25 if kind == 1 and n[0] > 0 else 1.0, kind != 1)
	_head(k, skin, hair if kind != 1 or n[1] == 0 else Color(0.80, 0.78, 0.74, 0.8), kind == 1 and n[0] > 0, kind == 1 and n[1] > 0)
	if kind == 0:
		_worker(k, h, hand, td)
		if load_kind >= 0:
			_load(k, clampi(load_kind, 0, 5), td)
	elif kind == 1:
		k.limb = BODY
		k.pivot = Vector2.ZERO
		_symbol(k, n, 0.605, td * 0.5, minf(tw, 0.27) * 0.92)
		_soldier(k, n, h, hand, tw, td)
	elif kind == 2:
		_spy(k, h, hand, tw, td)
	else:
		_worker_hat(k)
		_cart(k, h, sleeve)
	return _finish(key, k)


static func _finish(key: String, k: Kit) -> ArrayMesh:
	var m := k.done()
	_cache[key] = m
	return m


static func _body(k: Kit, h: float, broad: float, tw: float, td: float, hand: float, sleeve: Color, skin: Color, torso: Color, boots: Color, belt: Color, strong: float, plain: bool) -> void:
	var shade := sleeve.darkened(0.22)
	for i in 2:
		var side := -1.0 if i == 0 else 1.0
		var x := side * 0.068 * broad
		k.pivot = Vector2(x * h, 0)
		k.limb = LEG_L + i
		k.loft([[Vector3(x, 0.215, 0.004), 0.048, 0.050, shade], [Vector3(x, 0.34, 0.006), 0.058, 0.060, sleeve], [Vector3(x, 0.47, 0), 0.058, 0.062, sleeve]], 6, 0.0, false)
		k.limb = SHIN_L + i
		k.loft([[Vector3(x, 0.10, -0.004), 0.040, 0.044, sleeve], [Vector3(x, 0.26, 0.004), 0.047, 0.050, shade]], 6, 0.0, false)
		k.loft([[Vector3(x, 0.02, 0.0), 0.040, 0.046, boots], [Vector3(x, 0.15, -0.004), 0.054, 0.056, boots.lightened(0.10)]], 6)
		k.box(Vector3(x + side * 0.006, 0.030, 0.045), Vector3(0.078, 0.060, 0.125), boots, side * 0.14, 0.0, false, 0.80)
	k.limb = BODY
	k.pivot = Vector2.ZERO
	var w := tw * 0.5
	var d := td * 0.5
	# A coat that ends in a skirt with folds, a belt, the chest and the neck.
	k.folds = 0.22
	k.loft([[Vector3(0, 0.365, 0), w * 1.02, d * 1.28, torso.darkened(0.30)], [Vector3(0, 0.505, 0), w * 0.86, d * 0.98, torso.darkened(0.08)]], 8, 1.0, false)
	k.folds = 0.0
	k.loft([[Vector3(0, 0.490, 0), w * 0.92, d * 1.06, belt], [Vector3(0, 0.525, 0), w * 0.92, d * 1.06, belt]], 8, 1.0, false)
	k.loft([[Vector3(0, 0.515, 0), w * 0.88, d, torso.darkened(0.14)], [Vector3(0, 0.63, 0), w, d, torso], [Vector3(0, 0.735, 0), w * 0.98, d * 0.98, torso], [Vector3(0, 0.765, -0.004), w * 0.50, d * 0.72, torso.lightened(0.10)]], 8, 1.0, false)
	k.loft([[Vector3(0, 0.755, 0), 0.050, 0.050, skin.darkened(0.12)], [Vector3(0, 0.80, 0.004), 0.046, 0.046, skin.darkened(0.12)]], 6, 0.0, false)
	if plain:
		k.box(Vector3(0, 0.508, d * 1.06), Vector3(0.045, 0.042, 0.016), Color(0.86, 0.72, 0.36), 0.0, 0.0, false)
	for i in 2:
		var x := (-1.0 if i == 0 else 1.0) * hand
		k.pivot = Vector2(x * h, 0)
		k.limb = ARM_L + i
		k.loft([[Vector3(x, 0.545, 0), 0.040, 0.042, shade], [Vector3(x, 0.69, 0), 0.052 * strong, 0.054 * strong, sleeve], [Vector3(x * 0.96, 0.755, 0), 0.026, 0.030, sleeve]], 6)
		k.limb = FORE_L + i
		k.loft([[Vector3(x, 0.415, 0), 0.042, 0.044, sleeve], [Vector3(x, 0.565, 0), 0.040, 0.042, shade]], 6)
		k.box(Vector3(x, 0.378, 0.002), Vector3(0.056, 0.075, 0.066), skin, 0.0, 0.0, true, 0.86)


static func _head(k: Kit, skin: Color, hair: Color, beard: bool, long_hair: bool) -> void:
	k.limb = HEAD
	k.pivot = Vector2.ZERO
	k.loft([[Vector3(0, 0.768, 0.026), 0.040, 0.046, skin.darkened(0.12)], [Vector3(0, 0.800, 0.016), 0.080, 0.086, skin], [Vector3(0, 0.865, 0.006), 0.106, 0.106, skin],
		[Vector3(0, 0.930, 0.0), 0.106, 0.104, skin], [Vector3(0, 0.985, -0.004), 0.060, 0.062, skin]], 8)
	if k.coarse:
		if beard:
			k.box(Vector3(0, 0.80, 0.06), Vector3(0.16, 0.07, 0.10), hair, 0.0, 0.0, false)
		return
	var dark := Color(0.05, 0.04, 0.05)
	for s: float in [-1.0, 1.0]:
		k.quad(Vector3(s * 0.041 - 0.017, 0.862, 0.110), Vector3(s * 0.041 - 0.017, 0.900, 0.108), Vector3(s * 0.041 + 0.017, 0.900, 0.108), Vector3(s * 0.041 + 0.017, 0.862, 0.110), dark)
		k.quad(Vector3(s * 0.041 - 0.024, 0.909 - 0.005 * s, 0.112), Vector3(s * 0.041 - 0.024, 0.921 - 0.005 * s, 0.110), Vector3(s * 0.041 + 0.024, 0.921 + 0.005 * s, 0.110), Vector3(s * 0.041 + 0.024, 0.909 + 0.005 * s, 0.112), hair)
	# Nose and mouth.
	k.tri(Vector3(-0.018, 0.848, 0.108), Vector3(0, 0.888, 0.108), Vector3(0, 0.846, 0.136), Vector3(-1, 0, 0.6), skin.lightened(0.06))
	k.tri(Vector3(0.018, 0.848, 0.108), Vector3(0, 0.888, 0.108), Vector3(0, 0.846, 0.136), Vector3(1, 0, 0.6), skin.darkened(0.10))
	if beard:
		k.loft([[Vector3(0, 0.742, 0.052), 0.022, 0.020, hair.darkened(0.2)], [Vector3(0, 0.795, 0.036), 0.076, 0.072, hair], [Vector3(0, 0.838, 0.010), 0.108, 0.104, hair]], 6, 0.0, false)
	else:
		k.quad(Vector3(-0.024, 0.816, 0.105), Vector3(-0.024, 0.825, 0.107), Vector3(0.024, 0.825, 0.107), Vector3(0.024, 0.816, 0.105), Color(0.50, 0.24, 0.20))
	if long_hair:
		k.loft([[Vector3(0, 0.835, -0.034), 0.104, 0.090, hair.darkened(0.15)], [Vector3(0, 0.930, -0.022), 0.118, 0.106, hair], [Vector3(0, 0.990, -0.016), 0.078, 0.076, hair], [Vector3(0, 1.0, -0.014), 0.0, 0.0, hair]], 8, 0.0, false)


static func _worker_hat(k: Kit) -> void:
	var straw := Color(0.88, 0.74, 0.40)
	k.limb = HEAD
	k.pivot = Vector2.ZERO
	k.loft([[Vector3(0, 0.925, -0.01), 0.158, 0.155, straw.darkened(0.25)], [Vector3(0, 0.945, -0.01), 0.110, 0.108, straw]], 8, 0.0, false)
	k.loft([[Vector3(0, 0.920, -0.01), 0.106, 0.104, straw.darkened(0.5)], [Vector3(0, 0.922, -0.01), 0.158, 0.155, straw.darkened(0.45)]], 8, 0.0, false)
	k.loft([[Vector3(0, 0.940, -0.01), 0.112, 0.110, belt_brown()], [Vector3(0, 0.962, -0.01), 0.108, 0.106, belt_brown()]], 8, 0.0, false)
	k.loft([[Vector3(0, 0.962, -0.01), 0.106, 0.104, straw], [Vector3(0, 1.012, -0.01), 0.078, 0.074, straw.lightened(0.12)], [Vector3(0, 1.022, -0.01), 0.0, 0.0, straw.lightened(0.12)]], 8, 0.0, false)


static func belt_brown() -> Color:
	return Color(0.35, 0.22, 0.12)


static func _worker(k: Kit, h: float, hand: float, td: float) -> void:
	_worker_hat(k)
	k.limb = BODY
	if k.coarse:
		k.quad(Vector3(-0.082, 0.35, td * 0.72), Vector3(-0.074, 0.62, td * 0.52), Vector3(0.074, 0.62, td * 0.52), Vector3(0.082, 0.35, td * 0.72), Color(0.52, 0.36, 0.22))
		k.limb = TOOL
	# Braces and an apron of leather.
	var hide := Color(0.48, 0.32, 0.19)
	var z := td * 0.5 + 0.006
	for s: float in [-1.0, 1.0]:
		for f: float in [-1.0, 1.0]:
			k.quad(Vector3(s * 0.065 - 0.013 * f, 0.525, f * z), Vector3(s * 0.065 - 0.013 * f, 0.742, f * z), Vector3(s * 0.065 + 0.013 * f, 0.742, f * z), Vector3(s * 0.065 + 0.013 * f, 0.525, f * z), hide)
	k.quad(Vector3(-0.082, 0.35, td * 0.70), Vector3(-0.074, 0.62, z + 0.002), Vector3(0.074, 0.62, z + 0.002), Vector3(0.082, 0.35, td * 0.70), hide.lightened(0.08))
	k.box(Vector3(0.115, 0.485, 0.045), Vector3(0.06, 0.075, 0.05), hide.darkened(0.2), 0.5, 0.0, false)
	# One handle, and the heads of four tools: the shader shows the one that the work needs.
	k.limb = TOOL
	k.pivot = Vector2(hand * h, 0)
	k.rod(Vector3(hand, 0.375, -0.13), Vector3(hand, 0.375, 0.33), 0.015, WOOD, 5)
	k.pivot.y = 1
	k.rod(Vector3(hand, 0.375, 0.315), Vector3(hand, 0.535, 0.265), 0.022, METAL, 4, 0.003)
	k.rod(Vector3(hand, 0.375, 0.315), Vector3(hand, 0.215, 0.265), 0.022, METAL.darkened(0.1), 4, 0.003)
	k.pivot.y = 5
	k.box(Vector3(hand, 0.435, 0.29), Vector3(0.022, 0.12, 0.13), METAL, 0.0, 0.0, true, 0.75)
	k.pivot.y = 6
	k.box(Vector3(hand, 0.375, 0.31), Vector3(0.062, 0.15, 0.062), METAL.darkened(0.15))
	k.pivot.y = 10
	k.box(Vector3(hand, 0.375, 0.40), Vector3(0.115, 0.020, 0.17), METAL, 0.0, 0.0, true, 0.9)


static func _load(k: Kit, what: int, td: float) -> void:
	k.limb = BODY
	k.pivot = Vector2.ZERO
	var z := -td * 0.5 - 0.105
	var wicker := Color(0.62, 0.44, 0.24)
	if what == 1:
		for i in 3:
			var p := Vector3(0, 0.52 + 0.105 * i, z + 0.02 - 0.02 * (i % 2))
			k.rod(p + Vector3(-0.24, 0.0, 0), p + Vector3(0.24, 0.01, 0), 0.058, WOOD.darkened(0.1 * (i % 2)), 7)
		k.box(Vector3(0, 0.62, z), Vector3(0.03, 0.36, 0.16), belt_brown())
		return
	k.loft([[Vector3(0, 0.47, z), 0.115, 0.085, wicker.darkened(0.25)], [Vector3(0, 0.70, z), 0.150, 0.110, wicker]], 8, 0.0)
	k.loft([[Vector3(0, 0.685, z), 0.160, 0.118, wicker.darkened(0.3)], [Vector3(0, 0.715, z), 0.160, 0.118, wicker.darkened(0.3)]], 8, 0.0, false)
	var c: Color = [Color(0.88, 0.26, 0.20), WOOD, Color(0.72, 0.71, 0.68), Color(0.80, 0.50, 0.30), GLOW, Color(0.42, 0.32, 0.24)][what]
	for i in 4:
		var p := Vector3(-0.075 + 0.05 * i, 0.735 + 0.03 * (i % 2), z + 0.04 * (1 - 2 * (i % 2)))
		if what == 4:
			_shard(k, p, Vector3(0.05 * (i - 1.5), 0.13, 0), 0.19, 0.036, i, false, 4)
		elif what == 2:
			k.box(p, Vector3(0.11, 0.09, 0.10), c.darkened(0.08 * i), i * 0.7)
		else:
			k.ball(p, 0.062, c.darkened(0.08 * i), 0.85, 6, 3)


static func _soldier(k: Kit, n: Array, h: float, hand: float, tw: float, td: float) -> void:
	var iron := METAL.darkened(0.04)
	var hide := belt_brown()
	k.limb = HEAD
	if n[1] > 0:
		# Magic: a pointed hat with a bent tip, a coat with long tails, a staff with an orb.
		var hat := Color(0.34, 0.24, 0.50)
		k.loft([[Vector3(0, 0.930, -0.01), 0.176, 0.172, hat.darkened(0.2)], [Vector3(0, 0.955, -0.01), 0.120, 0.116, hat]], 9, 0.0, false)
		k.loft([[Vector3(0, 0.926, -0.01), 0.105, 0.105, hat.darkened(0.5)], [Vector3(0, 0.928, -0.01), 0.176, 0.172, hat.darkened(0.5)]], 9, 0.0, false)
		k.loft([[Vector3(0, 0.950, -0.01), 0.118, 0.114, Color(0.88, 0.74, 0.36)], [Vector3(0, 0.980, -0.01), 0.108, 0.104, Color(0.88, 0.74, 0.36)]], 9, 0.0, false)
		k.loft([[Vector3(0, 0.980, -0.01), 0.106, 0.102, hat], [Vector3(0.0, 1.09, -0.03), 0.060, 0.058, hat.lightened(0.08)], [Vector3(0.03, 1.19, -0.075), 0.004, 0.004, hat.lightened(0.16)]], 7, 0.0, false)
		k.limb = TAILS
		for s: float in [-1.0, 1.0]:
			k.sheet(Vector3(s * tw * 0.04, 0.13, -td * 0.62), Vector3(s * tw * 0.04, 0.51, -td * 0.54), Vector3(s * tw * 0.47, 0.51, -td * 0.30), Vector3(s * tw * 0.58, 0.15, -td * 0.34), hat.darkened(0.12 if s < 0 else 0.0))
			k.sheet(Vector3(s * tw * 0.58, 0.15, -td * 0.34), Vector3(s * tw * 0.47, 0.51, -td * 0.30), Vector3(s * tw * 0.50, 0.51, td * 0.25), Vector3(s * tw * 0.64, 0.17, td * 0.20), hat.lightened(0.05))
		k.limb = HELD_L
		k.pivot = Vector2(-hand * h, 0)
		k.rod(Vector3(-hand, 0.02, 0.0), Vector3(-hand, 0.98, 0.0), 0.017, WOOD, 5, -1.0, false)
		for i in 3:
			var a := TAU * i / 3.0
			k.rod(Vector3(-hand, 0.96, 0), Vector3(-hand + sin(a) * 0.055, 1.045, cos(a) * 0.055), 0.013, Color(0.88, 0.74, 0.36), 3, 0.004, false)
		k.ball(Vector3(-hand, 1.055, 0.0), 0.046, Color(1.0, 0.55, 1.0, 0.5), 1.0, 7, 4)
	elif n[0] > 0:
		# Melee: a helmet with a nose guard and a crest.
		k.loft([[Vector3(0, 0.885, -0.012), 0.124, 0.118, iron.darkened(0.2)], [Vector3(0, 0.950, -0.010), 0.122, 0.118, iron], [Vector3(0, 1.005, -0.008), 0.078, 0.076, iron.lightened(0.15)], [Vector3(0, 1.022, -0.008), 0.0, 0.0, iron.lightened(0.2)]], 9, 0.0, false)
		k.box(Vector3(0, 0.900, 0.112), Vector3(0.022, 0.075, 0.016), iron.lightened(0.1), 0.0, 0.0, false)
		k.box(Vector3(0, 1.035, -0.02), Vector3(0.022, 0.055, 0.20), hide.darkened(0.2), 0.0, 0.0, false, 0.7)
	else:
		# Ranged: a hood with a feather.
		var green := Color(0.27, 0.40, 0.25)
		k.loft([[Vector3(0, 0.775, -0.030), 0.125, 0.105, green.darkened(0.25)], [Vector3(0, 0.880, -0.026), 0.126, 0.112, green], [Vector3(0, 0.965, -0.018), 0.110, 0.116, green], [Vector3(0, 1.010, -0.05), 0.050, 0.066, green.lightened(0.08)], [Vector3(0, 1.0, -0.13), 0.0, 0.0, green]], 8, 0.0, false)
		k.sheet(Vector3(0.105, 0.93, -0.02), Vector3(0.150, 1.12, -0.12), Vector3(0.158, 1.13, -0.16), Vector3(0.112, 0.93, -0.06), Color(0.95, 0.93, 0.88))
	if n[0] > 0:
		# Melee: plates on the shoulders and forearms, and a long whip.
		for i in 2:
			var x := (-1.0 if i == 0 else 1.0) * hand
			k.limb = ARM_L + i
			k.pivot = Vector2(x * h, 0)
			k.loft([[Vector3(x, 0.685, 0), 0.082, 0.082, iron.darkened(0.25)], [Vector3(x, 0.745, 0), 0.070, 0.070, iron], [Vector3(x * 0.98, 0.778, 0), 0.0, 0.0, iron.lightened(0.15)]], 7, 0.0, false)
			k.limb = FORE_L + i
			k.loft([[Vector3(x, 0.415, 0), 0.048, 0.050, hide], [Vector3(x, 0.480, 0), 0.050, 0.052, hide.lightened(0.1)]], 6, 0.0, false)
		var lash := Color(0.44, 0.25, 0.12)
		k.limb = HELD_R
		k.pivot = Vector2(hand * h, 0)
		k.rod(Vector3(hand, 0.375, -0.05), Vector3(hand, 0.375, 0.10), 0.021, lash.darkened(0.3), 5)
		k.limb = LASH
		for i in 11:
			for j in 4:
				var pt := []
				var no := []
				var at := [Vector2i(i, j), Vector2i(i + 1, j), Vector2i(i + 1, j + 1), Vector2i(i, j + 1)]
				for q: Vector2i in at:
					var a := TAU * (q.y + 0.5) / 4.0
					var r := lerpf(0.017, 0.006, q.x / 11.0)
					no.append(Vector3(sin(a), cos(a), 0))
					pt.append(Vector3(hand + sin(a) * r, 0.375 + cos(a) * r, 0))
				for t: Array in [[0, 2, 1], [0, 3, 2]]:
					for q: int in t:
						k.pivot.y = at[q].x / 11.0
						k.corner(pt[q], no[q], lash, k.pivot)
	if n[2] > 0:
		# Ranged: a bow and a quiver. A unit with a staff carries the bow on its back.
		k.pivot = Vector2(-hand * h, 0)
		k.limb = HELD_L if n[1] == 0 else BODY
		var last := Vector3.ZERO
		for i in 7:
			var a := lerpf(-1.15, 1.15, i / 6.0)
			var q := Vector3(-hand, 0.375 + sin(a) * 0.33, (cos(a) - 1.0) * 0.24 + 0.01 + (0.03 if i % 6 == 0 else 0.0))
			if n[1] > 0:
				q = Vector3(sin(a) * 0.21, 0.60 + sin(a) * 0.24, -td * 0.5 - 0.06 - (cos(a) - 0.5) * 0.10)
			if i > 0:
				k.rod(last, q, 0.013 + 0.005 * (1.0 - absf(a) / 1.15), WOOD.darkened(0.2) if i in [3, 4] else PLANK, 4, -1.0, false)
			last = q
		if n[1] == 0:
			# The middle of the string and the arrow follow the hand that draws (UV.y).
			var up := Vector3(-hand, 0.69, -0.12)
			var low := Vector3(-hand, 0.06, -0.12)
			var mid := Vector3(-hand, 0.375, -0.12)
			var white := Color(0.95, 0.93, 0.85)
			for e: Vector3 in [up, low]:
				for f: float in [-1.0, 1.0]:
					var o := Vector3(0.005, 0, 0)
					var no := Vector3(0, 0, f)
					var c := [e - o, e + o, mid + o, mid - o]
					var order := [0, 1, 2, 0, 2, 3]
					if ((c[1] - c[0]) as Vector3).cross(c[2] - c[0]).dot(no) > 0.0:
						order = [0, 2, 1, 0, 3, 2]
					for q: int in order:
						k.corner(c[q], no, white, Vector2(-hand * h, 1.0 if q > 1 else 0.0))
			k.pivot.y = 2
			k.rod(mid, mid + Vector3(0, 0, 0.44), 0.007, white, 3, -1.0, false)
			k.rod(mid + Vector3(0, 0, 0.42), mid + Vector3(0, 0, 0.50), 0.018, METAL, 4, 0.002, false)
		k.limb = BODY
		k.pivot = Vector2.ZERO
		var z := -td * 0.5 - 0.045
		k.rod(Vector3(tw * 0.34, 0.50, z), Vector3(tw * 0.50, 0.77, z), 0.036, Color(0.45, 0.28, 0.15), 6)
		for i in 3:
			var x := tw * 0.47 + 0.022 * (i - 1)
			k.sheet(Vector3(x, 0.75, z), Vector3(x + 0.012, 0.86, z), Vector3(x + 0.028, 0.86, z), Vector3(x + 0.016, 0.75, z), [Color(0.95, 0.95, 0.92), Color(0.85, 0.35, 0.25), Color(0.95, 0.95, 0.92)][i])


static func _spy(k: Kit, h: float, hand: float, tw: float, td: float) -> void:
	var cloth := Color(0.17, 0.18, 0.24)
	k.limb = HEAD
	k.pivot = Vector2.ZERO
	k.loft([[Vector3(0, 0.760, -0.024), 0.130, 0.110, cloth.darkened(0.2)], [Vector3(0, 0.880, -0.022), 0.128, 0.114, cloth], [Vector3(0, 0.965, -0.010), 0.112, 0.122, cloth], [Vector3(0, 1.020, -0.04), 0.050, 0.070, cloth.lightened(0.08)], [Vector3(0, 1.015, -0.11), 0.0, 0.0, cloth]], 9, 0.0, false)
	k.box(Vector3(0, 0.825, 0.085), Vector3(0.150, 0.066, 0.060), Color(0.07, 0.07, 0.10), 0.0, 0.0, true, 1.06)
	# A cloak with folds, open at the front.
	k.limb = TAILS
	var last: Array = []
	for i in 9:
		var a := lerpf(-2.25, 2.25, i / 8.0)
		var fold := 1.0 + 0.10 * (i % 2)
		var o := Vector3(-sin(a), 0, -cos(a))
		var col := [o * Vector3(0.055, 0, 0.055) + Vector3(0, 0.780, 0), o * Vector3(tw * 0.62, 0, td * 0.80) + Vector3(0, 0.715, 0), o * Vector3(tw * 0.78, 0, td * 1.20) * fold + Vector3(0, 0.42, 0), o * Vector3(tw * 0.92, 0, td * 1.60) * fold + Vector3(0, 0.13, 0)]
		for j in 3:
			if i > 0:
				k.sheet(last[j + 1], last[j], col[j], col[j + 1], cloth.darkened(0.22 * (i % 2)).lightened(0.05 * (2 - j)))
		last = col
	k.limb = HELD_R
	k.pivot = Vector2(hand * h, 0)
	k.rod(Vector3(hand, 0.375, 0.02), Vector3(hand, 0.375, 0.24), 0.016, METAL.lightened(0.2), 4, 0.002)
	k.box(Vector3(hand, 0.375, 0.035), Vector3(0.07, 0.02, 0.02), Color(0.80, 0.66, 0.32))


static func _cart(k: Kit, h: float, c: Color) -> void:
	k.limb = CART
	k.pivot = Vector2.ZERO
	k.box(Vector3(0, 0.27, -0.80), Vector3(0.60, 0.05, 0.92), PLANK.darkened(0.2))
	for s: float in [-1.0, 1.0]:
		k.box(Vector3(s * 0.30, 0.38, -0.80), Vector3(0.04, 0.20, 0.92), PLANK, 0.0, 0.0, false)
		k.rod(Vector3(s * 0.22, 0.28, -0.34), Vector3(s * 0.22, 0.40, 0.10), 0.02, WOOD, 5)
	k.box(Vector3(0, 0.38, -1.24), Vector3(0.60, 0.20, 0.04), PLANK, 0.0, 0.0, false)
	# A cloth over hoops, with stripes in the colour of the owner; sacks at the front.
	for i in 4:
		for j in 6:
			var a := PI * j / 6.0
			var b := PI * (j + 1) / 6.0
			var z0 := -1.24 + 0.17 * i
			var z1 := z0 + 0.17
			k.quad(Vector3(-cos(a) * 0.32, 0.46 + sin(a) * 0.30, z0), Vector3(-cos(b) * 0.32, 0.46 + sin(b) * 0.30, z0), Vector3(-cos(b) * 0.32, 0.46 + sin(b) * 0.30, z1), Vector3(-cos(a) * 0.32, 0.46 + sin(a) * 0.30, z1), c if i % 2 == 1 else Color(0.93, 0.90, 0.82))
	for j in 6:
		var a := PI * j / 6.0
		var b := PI * (j + 1) / 6.0
		k.tri(Vector3(0, 0.46, -1.24), Vector3(-cos(a) * 0.32, 0.46 + sin(a) * 0.30, -1.24), Vector3(-cos(b) * 0.32, 0.46 + sin(b) * 0.30, -1.24), Vector3(0, 0, -1), Color(0.80, 0.77, 0.70))
		k.tri(Vector3(0, 0.46, -0.60), Vector3(-cos(a) * 0.30, 0.46 + sin(a) * 0.28, -0.60), Vector3(-cos(b) * 0.30, 0.46 + sin(b) * 0.28, -0.60), Vector3(0, 0, 1), Color(0.20, 0.17, 0.15))
	k.ball(Vector3(-0.13, 0.38, -0.48), 0.13, Color(0.78, 0.68, 0.48), 0.9, 7, 4)
	k.ball(Vector3(0.14, 0.37, -0.47), 0.12, Color(0.88, 0.32, 0.22), 0.9, 7, 4)
	k.limb = ROLLS
	k.pivot = Vector2(0.20, -0.80) * h
	for s: float in [-1.0, 1.0]:
		var x := s * 0.37
		for i in 10:
			var a := TAU * i / 10.0
			var b := TAU * (i + 1) / 10.0
			k.rod(Vector3(x, 0.20 + sin(a) * 0.18, -0.80 + cos(a) * 0.18), Vector3(x, 0.20 + sin(b) * 0.18, -0.80 + cos(b) * 0.18), 0.025, WOOD.darkened(0.3), 4, -1.0, false)
			if i < 3:
				var o := Vector3(0, sin(a * 5.0 / 3.0), cos(a * 5.0 / 3.0)) * 0.18
				k.rod(Vector3(x, 0.20, -0.80) - o, Vector3(x, 0.20, -0.80) + o, 0.014, WOOD, 4, -1.0, false)


# A naked, flesh-coloured, deformed figure with lumps and veins (§10.10, §18.2).
static func _mutant(k: Kit, h: float) -> void:
	var skin := Color(0.90, 0.60, 0.52)
	var dark := skin.darkened(0.22)
	var vein := Color(0.55, 0.10, 0.20)
	var tw := 0.40
	var hand := 0.25
	for i in 2:
		var s := -1.0 if i == 0 else 1.0
		var x := s * 0.10
		var fat := 1.0 + 0.25 * i
		k.pivot = Vector2(x * h, 0)
		k.limb = LEG_L + i
		k.loft([[Vector3(x, 0.21, 0.01), 0.050 * fat, 0.055 * fat, dark], [Vector3(x, 0.36, 0.01), 0.078 * fat, 0.080 * fat, skin], [Vector3(x, 0.49, 0), 0.075, 0.08, skin]], 7, 0.0, false)
		k.limb = SHIN_L + i
		k.loft([[Vector3(x, 0.02, 0), 0.052, 0.056, dark], [Vector3(x, 0.15, -0.01), 0.060 * fat, 0.066 * fat, skin], [Vector3(x, 0.26, 0.004), 0.050, 0.054, dark]], 6)
		k.box(Vector3(x, 0.028, 0.06), Vector3(0.12, 0.056, 0.17), dark, 0.0, 0.0, false, 0.7)
		x = s * hand
		k.pivot = Vector2(x * h, 0)
		k.limb = ARM_L + i
		k.loft([[Vector3(x, 0.54, 0), 0.052 * fat, 0.055 * fat, dark], [Vector3(x, 0.67, 0), 0.082 * fat, 0.084 * fat, skin], [Vector3(x * 0.9, 0.79, -0.02), 0.045, 0.05, skin]], 7)
		k.limb = FORE_L + i
		k.loft([[Vector3(x, 0.36, 0.01), 0.052 * fat, 0.055 * fat, skin], [Vector3(x, 0.45, 0), 0.070 * fat, 0.072 * fat, skin], [Vector3(x, 0.57, 0), 0.050 * fat, 0.052 * fat, dark]], 7)
		k.rod(Vector3(x + 0.05, 0.42, 0.07 * fat), Vector3(x - 0.02, 0.55, 0.055 * fat), 0.008, vein, 3, 0.004)
		for j in 3:
			k.rod(Vector3(x - 0.035 + 0.035 * j, 0.36, 0.02), Vector3(x - 0.045 + 0.045 * j, 0.265, 0.05), 0.020, dark, 4, 0.004)
	k.limb = BODY
	k.pivot = Vector2.ZERO
	k.loft([[Vector3(0, 0.40, 0), 0.13, 0.10, dark], [Vector3(0.01, 0.52, 0.02), 0.17, 0.13, skin], [Vector3(-0.01, 0.66, 0.0), tw * 0.52, 0.13, skin], [Vector3(-0.03, 0.78, -0.05), tw * 0.44, 0.12, skin.lightened(0.05)], [Vector3(-0.02, 0.85, -0.05), 0.07, 0.07, dark]], 9)
	var r := RandomNumberGenerator.new()
	r.seed = 7
	for i in 9:
		var a := r.randf_range(0, TAU)
		var y := r.randf_range(0.48, 0.80)
		k.ball(Vector3(sin(a) * tw * 0.42, y, cos(a) * 0.11), r.randf_range(0.03, 0.065), skin.lerp(Color(0.80, 0.35, 0.38), r.randf_range(0.1, 0.6)), 0.8, 6, 3)
	for i in 6:
		var x := r.randf_range(-0.16, 0.16)
		var y := r.randf_range(0.52, 0.72)
		k.rod(Vector3(x, y, 0.128), Vector3(x + r.randf_range(-0.07, 0.07), y + r.randf_range(0.05, 0.11), 0.128), 0.009, vein, 3, 0.004)
	# Spikes along the back.
	for i in 4:
		k.rod(Vector3(-0.02, 0.55 + 0.09 * i, -0.11 - 0.02 * i), Vector3(-0.02, 0.62 + 0.09 * i, -0.24 - 0.01 * i), 0.026, Color(0.88, 0.82, 0.68), 4, 0.002)
	k.limb = HEAD
	k.loft([[Vector3(0, 0.79, 0.09), 0.06, 0.05, dark], [Vector3(0, 0.84, 0.06), 0.095, 0.10, skin], [Vector3(0.01, 0.92, 0.03), 0.10, 0.10, skin], [Vector3(0.03, 0.98, 0.0), 0.05, 0.05, skin]], 8)
	k.box(Vector3(0, 0.832, 0.150), Vector3(0.10, 0.028, 0.02), Color(0.20, 0.03, 0.05))
	for i in 4:
		k.box(Vector3(-0.036 + 0.024 * i, 0.840, 0.160), Vector3(0.012, 0.022, 0.008), Color(0.95, 0.92, 0.80), 0.0, 0.0, false)
	k.box(Vector3(-0.042, 0.905, 0.120), Vector3(0.034, 0.030, 0.02), Color(1.0, 0.85, 0.20, 0.5))
	k.box(Vector3(0.050, 0.918, 0.118), Vector3(0.022, 0.020, 0.02), Color(1.0, 0.85, 0.20, 0.5))
	k.ball(Vector3(0.085, 0.93, -0.02), 0.06, dark, 1.0, 6, 4)


# ---- structures ----

const LIT := Color(1.0, 0.80, 0.42, 0.5)          # a window with light behind it
const PLASTER := Color(0.90, 0.88, 0.82)
const ROOF := Color(0.45, 0.33, 0.28)


# A place on a wall: `turn` is the direction that the wall faces, `out` its distance from p.
static func _face(p: Vector3, turn: float, out: float) -> Transform3D:
	return Transform3D(Basis(Vector3.UP, turn), p + Vector3(sin(turn), 0, cos(turn)) * out)


static func _merlons(k: Kit, r: float, y: float, sides: int, turn: float, col: Color, per := 2) -> void:
	# A low wall with teeth along the sides of a polygon.
	var stuff := k.stuff
	k.stuff = PLAIN
	for i in sides:
		var a := turn + TAU * i / sides
		var b := turn + TAU * (i + 1) / sides
		var u := Vector3(sin(a), 0, cos(a)) * r
		var w := Vector3(sin(b), 0, cos(b)) * r
		var mid := (a + b) * 0.5
		var out := Vector3(sin(mid), 0, cos(mid))
		var long := u.distance_to(w)
		k.box((u + w) * 0.5 - out * 0.06 + Vector3(0, y + 0.06, 0), Vector3(long, 0.12, 0.12), col, mid, 0.0, false)
		for j in per:
			var p := u.lerp(w, (j + 0.5) / per) - out * 0.06
			k.box(p + Vector3(0, y + 0.19, 0), Vector3(long / per * 0.52, 0.15, 0.13), col.lightened(0.06), mid, 0.0, false)
	k.stuff = stuff


# A flag that waves in the wind.
static func _flag(k: Kit, p: Vector3, col: Color, size := 1.0) -> void:
	k.stuff = PLAIN
	k.rod(p, p + Vector3(0, 1.02 * size, 0), 0.022, WOOD, 5)
	k.box(p + Vector3(0, 1.04 * size, 0), Vector3(0.06, 0.06, 0.06), Color(0.88, 0.74, 0.36), 0.8)
	k.limb = WAVES
	var keep := k.base
	k.base = keep * Transform3D(Basis.IDENTITY, p)
	for i in 5:
		var a := 0.11 * i * size
		var b := a + 0.11 * size
		var c := col if i != 2 else col.lightened(0.25)
		for f: float in [1.0, -1.0]:
			var v := [Vector3(a, 0.60 * size, 0), Vector3(b, 0.60 * size, 0), Vector3(b, 0.96 * size, 0), Vector3(a, 0.96 * size, 0)]
			for t: Array in ([[0, 2, 1], [0, 3, 2]] if f > 0 else [[0, 1, 2], [0, 2, 3]]):
				for q: int in t:
					k.corner(v[q], Vector3(0, 0, f), c, Vector2(v[q].x + p.x * 0.0, 0))
	k.base = keep
	k.limb = STILL


# An opening with an arched top and a frame of stones; `leaf` closes it with a door of boards.
static func _arch(k: Kit, at: Transform3D, w: float, h: float, frame: Color, leaf := Color.TRANSPARENT, deep := 0.07) -> void:
	var keep := k.base
	var was := k.fine
	k.fine = k.split
	var stuff := k.stuff
	k.base = keep * at
	k.stuff = PLAIN
	var line := []
	var wide := []
	var r := w * 0.5
	var f := 0.075
	line.append(Vector3(-r, 0, 0))
	wide.append(Vector3(-r - f, 0, 0))
	for i in 7:
		var a := PI * (1.0 - i / 6.0)
		line.append(Vector3(cos(a) * r, h - r + sin(a) * r, 0))
		wide.append(Vector3(cos(a) * (r + f), h - r + sin(a) * (r + f), 0))
	line.append(Vector3(r, 0, 0))
	wide.append(Vector3(r + f, 0, 0))
	var z := Vector3(0, 0, deep)
	var back := Vector3(0, 0, 0.012)
	k.stuff = BOARDS if leaf.a > 0.0 else PLAIN
	for i in line.size() - 1:
		k.tri(Vector3(0, 0, 0.012), line[i] + back, line[i + 1] + back, Vector3(0, 0, 1), leaf if leaf.a > 0.0 else HOLE)
	k.stuff = PLAIN
	for i in line.size() - 1:
		var c := frame if i % 2 == 0 else frame.darkened(0.10)
		k.quad(line[i] + z, wide[i] + z, wide[i + 1] + z, line[i + 1] + z, c)
		k.quad(wide[i], wide[i + 1], wide[i + 1] + z, wide[i] + z, c)
		k.quad(line[i] + z, line[i + 1] + z, line[i + 1], line[i], c.darkened(0.4))
	if leaf.a > 0.0:
		for y: float in [0.22, 0.62]:
			k.box(Vector3(0, h * y, 0.022), Vector3(w * 0.96, 0.035, 0.02), METAL.darkened(0.45), 0.0, 0.0, false)
		k.box(Vector3(w * 0.28, h * 0.42, 0.035), Vector3(0.04, 0.05, 0.03), Color(0.85, 0.70, 0.35), 0.0, 0.0, false)
	k.stuff = stuff
	k.base = keep
	k.fine = was


# A window: glass or light, a sill and a lintel, and a cross.
static func _window(k: Kit, at: Transform3D, w: float, h: float, frame: Color, glass := LIT) -> void:
	var keep := k.base
	var was := k.fine
	k.fine = k.split
	var stuff := k.stuff
	k.base = keep * at
	k.stuff = PLAIN
	k.quad(Vector3(-w, -h, 0.012) * 0.5, Vector3(-w * 0.5, h * 0.5, 0.012), Vector3(w * 0.5, h * 0.5, 0.012), Vector3(w * 0.5, -h * 0.5, 0.012), glass)
	k.box(Vector3(0, -h * 0.5 - 0.02, 0.025), Vector3(w + 0.10, 0.045, 0.07), frame, 0.0, 0.0, false)
	k.box(Vector3(0, h * 0.5 + 0.02, 0.020), Vector3(w + 0.08, 0.045, 0.05), frame, 0.0, 0.0, false)
	for s: float in [-0.5, 0.5]:
		k.box(Vector3(s * (w + 0.03), 0, 0.015), Vector3(0.035, h, 0.04), frame, 0.0, 0.0, false)
	k.box(Vector3(0, 0, 0.014), Vector3(0.02, h, 0.012), frame.darkened(0.4), 0.0, 0.0, false)
	k.stuff = stuff
	k.base = keep
	k.fine = was


# A slit for arrows.
static func _slit(k: Kit, at: Transform3D, h := 0.30) -> void:
	var keep := k.base
	var was := k.fine
	k.fine = k.split
	var stuff := k.stuff
	k.base = keep * at
	k.stuff = PLAIN
	k.box(Vector3(0, 0, 0.0), Vector3(0.20, h + 0.10, 0.05), STONE.lightened(0.12), 0.0, 0.0, false)
	k.quad(Vector3(-0.035, -h * 0.5, 0.028), Vector3(-0.035, h * 0.5, 0.028), Vector3(0.035, h * 0.5, 0.028), Vector3(0.035, -h * 0.5, 0.028), HOLE)
	k.quad(Vector3(-0.075, -0.03, 0.028), Vector3(-0.075, 0.03, 0.028), Vector3(0.075, 0.03, 0.028), Vector3(0.075, -0.03, 0.028), HOLE)
	k.stuff = stuff
	k.base = keep
	k.fine = was


# A long cloth in the colour of the owner that hangs on a wall.
static func _banner(k: Kit, at: Transform3D, w: float, h: float, col: Color) -> void:
	var keep := k.base
	var was := k.fine
	k.fine = k.split
	var stuff := k.stuff
	k.base = keep * at
	k.stuff = PLAIN
	var z := 0.035
	k.box(Vector3(0, 0.0, z), Vector3(w + 0.10, 0.035, 0.04), WOOD, 0.0, 0.0, false)
	k.quad(Vector3(-w * 0.5, -h, z), Vector3(-w * 0.5, 0, z), Vector3(w * 0.5, 0, z), Vector3(w * 0.5, -h, z), col)
	k.tri(Vector3(-w * 0.5, -h, z), Vector3(0, -h, z), Vector3(-w * 0.5, -h - w * 0.5, z), Vector3(0, 0, 1), col)
	k.tri(Vector3(w * 0.5, -h, z), Vector3(0, -h, z), Vector3(w * 0.5, -h - w * 0.5, z), Vector3(0, 0, 1), col)
	k.quad(Vector3(-w * 0.5, -h * 0.30, z + 0.004), Vector3(-w * 0.5, -h * 0.16, z + 0.004), Vector3(w * 0.5, -h * 0.16, z + 0.004), Vector3(w * 0.5, -h * 0.30, z + 0.004), col.lightened(0.45))
	k.stuff = stuff
	k.base = keep
	k.fine = was


static func _chimney(k: Kit, p: Vector3, h: float, col := STONE) -> void:
	k.stuff = STONEWORK
	k.box(p + Vector3(0, h * 0.5, 0), Vector3(0.20, h, 0.20), col.darkened(0.15), 0.0, 0.0, false)
	k.stuff = PLAIN
	k.box(p + Vector3(0, h + 0.02, 0), Vector3(0.27, 0.06, 0.27), col.lightened(0.05))
	k.box(p + Vector3(0, h + 0.051, 0), Vector3(0.13, 0.01, 0.13), HOLE, 0.0, 0.0, false)


# Where smoke leaves a structure that works, from the middle of its ground; INF: no smoke.
static func chimney(kind: int, h: int) -> Vector3:
	var y := h * LH
	match kind:
		0:
			return Vector3(0.42, y + 0.55, -0.42)
		4, 5, 6:
			return Vector3(-0.34, y + 0.62, -0.34)
		7:
			return Vector3(0, y + 0.42, 0)
		10:
			return Vector3(-0.75, y + 0.45, -0.32)
		12:
			return Vector3(-0.60, y + 0.45, -0.55)
	return Vector3.INF


static func _barrel(k: Kit, p: Vector3, r := 0.13, h := 0.28) -> void:
	k.stuff = PLAIN
	k.loft([[p, r * 0.82, r * 0.82, WOOD], [p + Vector3(0, h * 0.5, 0), r, r, PLANK], [p + Vector3(0, h, 0), r * 0.82, r * 0.82, WOOD]], 8)
	k.post(p + Vector3(0, h * 0.70, 0), r * 0.97, r * 0.95, 0.03, METAL.darkened(0.4), 8, 0.0, false)


static func _crate(k: Kit, p: Vector3, s := 0.26, turn := 0.0) -> void:
	k.stuff = BOARDS
	k.box(p + Vector3(0, s * 0.5, 0), Vector3(s, s, s), PLANK, turn, 0.0, false)
	k.stuff = PLAIN
	for y: float in [0.06, 0.94]:
		k.box(p + Vector3(0, s * y, 0), Vector3(s * 1.08, s * 0.12, s * 1.08), WOOD, turn, 0.0, false)


# kind: the number of the structure; h: levels; links: mask of the neighbours with wall or
# tower, and shifted by 6 bits the mask of the towers; open: 0 to 1 for gates and sluices.
# Turn in degrees and size of each kind of structure: with them no wall, step or tool reaches over
# the border of its cells, where a unit, a tree or another structure can stand (`--test spaces`).
const LOT := {
	0: [30.0, 0.98], 4: [15.0, 1.0], 5: [15.0, 0.92], 6: [30.0, 0.99], 7: [30.0, 0.99], 9: [30.0, 0.92], 10: [45.0, 0.89],
	11: [45.0, 0.91], 12: [30.0, 0.86], 13: [30.0, 1.0], 14: [15.0, 0.90], 15: [30.0, 0.87],
}


static func structure(kind: int, player: int, h: int, links := 0, open := 0.0, pad := false, uni := false, glider := false) -> ArrayMesh:
	var key := "s%d|%d|%d|%d|%.1f|%s|%s|%s" % [kind, player, h, links, open, pad, uni, glider]
	if _cache.has(key):
		return _cache[key]
	var k := Kit.new()
	k.split = kind != 2
	if LOT.has(kind):
		var s: float = LOT[kind][1]
		k.lot = Transform3D(Basis(Vector3.UP, deg_to_rad(LOT[kind][0])).scaled(Vector3(s, 1, s)), Vector3.ZERO)
		k.tilt = k.lot.basis.inverse().transposed()
	var c := owner_colour(player)
	var y := h * LH
	match kind:
		0:
			_center(k, y, c)
		1:
			_tower(k, y, h, c, pad, glider)
		2, 3, 16:
			_wall(k, kind, c, h, links, open)
		4:   # Melee barracks: a yellow diamond.
			_barracks(k, y, 4, 0.0, YELLOW, c, 0)
		5:   # Magic barracks: a magenta circle.
			_barracks(k, y, 20, 0.0, MAGENTA, c, 1)
		6:   # Ranged barracks: a cyan triangle.
			_barracks(k, y, 3, 0.0, CYAN, c, 2)
		7:
			_combining(k, y, c, uni)
		9:
			_granary(k, y, c)
		10:
			_mine(k, y, c)
		11:
			_quarry(k, y, c)
		12:
			_mill(k, y, c)
		13:
			_hospital(k, y, c)
		14:
			_market(k, y, c)
		15:
			_pump(k, c)
		17:
			_time_tower(k, roundi(open * 5.0))
		_:
			k.stuff = STONEWORK
			k.post(Vector3.ZERO, 1.0, 1.0, maxf(y, 0.4), STONE, 6)
	var m := k.done()
	_cache[key] = m
	return m


# City center: a hall inside a ring of walls with six round towers.
static func _center(k: Kit, y: float, c: Color) -> void:
	var low := y - 0.95
	k.stuff = STONEWORK
	k.post(Vector3(0, -0.2, 0), 1.46, 1.38, 0.32, STONE.darkened(0.20), 6)
	k.post(Vector3(0, 0.12, 0), 1.24, 1.18, low, STONE, 6)
	k.stuff = PLAIN
	k.post(Vector3(0, low + 0.06, 0), 1.24, 1.24, 0.07, STONE.lightened(0.10), 6)
	_merlons(k, 1.22, low + 0.12, 6, 0.0, STONE, 3)
	# The hall.
	k.stuff = STONEWORK
	k.post(Vector3(0, low, 0), 0.84, 0.80, y - low - 0.05, STONE.lightened(0.10), 6)
	k.stuff = PLAIN
	k.post(Vector3(0, y - 0.10, 0), 0.90, 0.94, 0.08, DARK, 6)
	var roof := c.lerp(ROOF, 0.28)
	k.stuff = TILES
	k.post(Vector3(0, y - 0.03, 0), 1.00, 0.30, 0.55, roof, 6)
	k.stuff = STONEWORK
	k.post(Vector3(0, y + 0.50, 0), 0.26, 0.26, 0.26, STONE.lightened(0.15), 6)
	k.stuff = TILES
	k.post(Vector3(0, y + 0.76, 0), 0.38, 0.0, 0.42, roof.lightened(0.08), 6)
	for i in 6:
		var a := TAU * i / 6.0
		var p := Vector3(sin(a) * 1.16, 0, cos(a) * 1.16)
		var tall := low + (0.42 if i % 2 == 0 else 0.30)
		k.stuff = STONEWORK
		k.post(p, 0.27, 0.22, tall, STONE.lightened(0.06), 9, 0.0, true, false)
		k.stuff = PLAIN
		k.post(p + Vector3(0, tall, 0), 0.22, 0.29, 0.07, DARK, 9, 0.0, false)
		k.stuff = TILES
		k.post(p + Vector3(0, tall + 0.07, 0), 0.32, 0.0, 0.46, c.lerp(ROOF, 0.10), 9)
		_slit(k, _face(p + Vector3(0, tall - 0.28, 0), a, 0.23), 0.22)
		var f := a + PI / 6.0
		_window(k, _face(Vector3(0, y - 0.42, 0), f, 0.71), 0.24, 0.32, PLASTER)
		if i > 0 and i < 5:
			_banner(k, _face(Vector3(0, low - 0.02, 0), f, 1.045), 0.30, 0.42, c)
	# The gate between the two towers in front, with steps.
	_arch(k, _face(Vector3(0, 0.12, 0), PI / 6.0, 1.06), 0.52, 0.78, STONE.lightened(0.18), WOOD)
	_arch(k, _face(Vector3(0, 0.12, 0), -PI / 6.0, 1.06), 0.52, 0.78, STONE.lightened(0.18), WOOD)
	for s: float in [-1.0, 1.0]:
		k.stuff = PLAIN
		var t := _face(Vector3.ZERO, s * PI / 6.0, 1.22)
		k.box(t.origin + Vector3(0, 0.03, 0), Vector3(0.70, 0.14, 0.30), STONE.lightened(0.05), s * PI / 6.0, 0.0, false)
	_chimney(k, Vector3(0.42, y + 0.05, -0.42), 0.46)
	_flag(k, Vector3(0, y + 1.10, 0), c, 1.05)


# Tower: a groove at every level, so that the height can be counted.
static func _tower(k: Kit, y: float, h: int, c: Color, pad: bool, glider: bool) -> void:
	var r := 0.74
	var t := PI / 8.0
	var flat := cos(t)
	k.stuff = STONEWORK
	k.post(Vector3(0, -0.4, 0), r * 1.06, r * 1.03, 0.52, STONE.darkened(0.16), 8, t)
	k.stuff = LEVELS
	k.post(Vector3(0, 0.10, 0), r, r * 0.93, y - 0.10, STONE, 8, t, false)
	k.stuff = PLAIN
	for i in range(1, h):
		var wide := lerpf(r, r * 0.93, i * LH / y) + 0.03
		k.post(Vector3(0, i * LH - 0.04, 0), wide, wide, 0.08, DARK, 8, t)
	# Corbels carry the platform.
	k.post(Vector3(0, y - 0.20, 0), r * 0.93, r + 0.05, 0.16, STONE.darkened(0.14), 8, t, false)
	k.stuff = BOARDS
	k.post(Vector3(0, y - 0.04, 0), r + 0.05, r + 0.05, 0.05, PLANK.darkened(0.10), 8, t, true, false)
	_merlons(k, r + 0.03, y, 8, t, STONE.lightened(0.04), 1)
	k.post(Vector3(0, y - 0.38, 0), r * 0.955, r * 0.955, 0.15, c, 8, t, false)
	_arch(k, _face(Vector3(0, 0.10, 0), 0.0, r * flat * 0.985), 0.36, 0.60, STONE.lightened(0.16), WOOD)
	k.box(Vector3(0, 0.05, r * flat + 0.03), Vector3(0.40, 0.12, 0.10), STONE.lightened(0.02), 0.0, 0.0, false)
	for i in range(1, h):
		for j in 4:
			var a := PI * 0.5 * j + (PI * 0.25 if i % 2 == 1 else 0.0)
			var deep := lerpf(r, r * 0.93, (i * LH + 0.3) / y) * flat
			_slit(k, _face(Vector3(0, i * LH + 0.29, 0), a, deep), 0.24)
	if h == 1:
		_slit(k, _face(Vector3(0, 0.36, 0), PI * 0.5, r * flat * 0.96), 0.16)
		_slit(k, _face(Vector3(0, 0.36, 0), -PI * 0.5, r * flat * 0.96), 0.16)
	if not pad:
		_flag(k, Vector3(-0.48, y, -0.48), c, 0.80)
	if pad:
		# A ramp for gliders on a frame of beams.
		k.stuff = BOARDS
		k.box(Vector3(0, y + 0.44, 0), Vector3(2.0, 0.07, 1.25), PLANK)
		k.box(Vector3(1.28, y + 0.55, 0), Vector3(0.66, 0.06, 1.05), PLANK.lightened(0.06))
		k.stuff = PLAIN
		k.box(Vector3(0, y + 0.485, 0), Vector3(2.0, 0.025, 0.10), c, 0.0, 0.0, false)
		for x: float in [-0.75, 0.75]:
			for z: float in [-0.5, 0.5]:
				k.rod(Vector3(x, y, z), Vector3(x, y + 0.42, z), 0.045, WOOD, 5)
				k.rod(Vector3(x, y + 0.05, z), Vector3(x * 0.4, y + 0.42, z), 0.03, WOOD, 4)
		k.rod(Vector3(0.95, y + 0.05, 0.45), Vector3(1.50, y + 0.50, 0.45), 0.035, WOOD, 4)
		k.rod(Vector3(0.95, y + 0.05, -0.45), Vector3(1.50, y + 0.50, -0.45), 0.035, WOOD, 4)
		if glider:
			_glider(k, Vector3(0, y + 0.74, 0), c, 1.0)


# Barracks in the shape and colour of the symbol of their type (§18.3).
static func _barracks(k: Kit, y: float, n: int, turn: float, col: Color, c: Color, type: int) -> void:
	var r := 1.30 if n > 4 else (1.36 if n == 4 else 1.50)
	var paint := Color(col.r, col.g, col.b).lerp(Color(0.75, 0.72, 0.68), 0.10)
	var flat := cos(PI / n)
	k.stuff = STONEWORK
	k.post(Vector3(0, -0.2, 0), r, r, 0.38, DARK.lightened(0.06), n, turn)
	k.post(Vector3(0, 0.18, 0), r * 0.90, r * 0.87, y - 0.36, paint.darkened(0.08), n, turn, false)
	k.stuff = PLAIN
	k.post(Vector3(0, y - 0.22, 0), r * 0.92, r * 0.98, 0.10, DARK, n, turn)
	k.stuff = TILES
	k.post(Vector3(0, y - 0.12, 0), r * 1.0, r * 0.40, 0.42, paint, n, turn)
	k.stuff = PLAIN
	k.post(Vector3(0, y + 0.29, 0), r * 0.36, r * 0.36, 0.05, DARK, n, turn)
	k.stuff = TILES
	k.post(Vector3(0, y + 0.34, 0), r * 0.32, 0.03, 0.26, c, n, turn)
	k.stuff = PLAIN
	if n <= 4:
		# Posts at the corners.
		for i in n:
			var a := turn + TAU * i / n
			var p := Vector3(sin(a), 0, cos(a)) * r * 0.89
			k.post(p, 0.09, 0.08, y - 0.14, DARK.lightened(0.12), 6, 0.0, false)
	# A door and windows on the sides, and the symbol of the type above the door.
	var doors: Array = [[PI / 4.0, -PI / 4.0], [0.0], [PI / 3.0, -PI / 3.0]][type]
	var others: Array = [[PI * 0.75, -PI * 0.75], [1.05, -1.05, 2.1, -2.1, PI], [PI]][type]
	var wall := r * 0.885 * (flat if n <= 4 else 1.0)
	for a: float in doors:
		_arch(k, _face(Vector3(0, 0.10, 0), a, wall), 0.42, 0.68, STONE.lightened(0.20), WOOD)
		for s: float in [-1.0, 1.0]:
			if n <= 4:
				_window(k, _face(Vector3(cos(a) * 0.52 * s, 0.58, -sin(a) * 0.52 * s), a, wall), 0.18, 0.26, DARK)
	for a: float in others:
		_window(k, _face(Vector3(0, 0.62, 0), a, wall), 0.26, 0.28, DARK)
		_banner(k, _face(Vector3(cos(a) * 0.42 * (1.0 if n <= 4 else 0.0), y - 0.24, -sin(a) * 0.42 * (1.0 if n <= 4 else 0.0)), a, wall), 0.22, 0.30, c)
	if type == 1:
		for a: float in [0.52, -0.52]:
			_window(k, _face(Vector3(0, 0.62, 0), a, wall), 0.18, 0.30, DARK)
	_chimney(k, Vector3(-0.34, y + 0.08, -0.34), 0.50, DARK)
	_flag(k, Vector3(0, y + 0.58, 0), c, 0.85)


# Combining center: a black hexagon with sockets for the tubes; the university stands on its top.
static func _combining(k: Kit, y: float, c: Color, uni: bool) -> void:
	var black := Color(0.13, 0.13, 0.16)
	var edge := Color(0.24, 0.24, 0.30)
	k.stuff = PLAIN
	k.post(Vector3(0, -0.2, 0), 1.36, 1.33, 0.32, edge.darkened(0.2), 6)
	k.stuff = STONEWORK
	k.post(Vector3(0, 0.12, 0), 1.27, 1.22, y - 0.26, black, 6, 0.0, false)
	k.stuff = PLAIN
	k.post(Vector3(0, y - 0.16, 0), 1.29, 1.35, 0.08, edge, 6)
	k.post(Vector3(0, y - 0.08, 0), 1.35, 1.27, 0.08, black.lightened(0.05), 6)
	for i in 6:
		var a := TAU * i / 6.0
		var p := Vector3(sin(a), 0, cos(a)) * 1.30
		k.post(p, 0.10, 0.09, y - 0.10, edge, 6, a)
		k.post(p + Vector3(0, y - 0.10, 0), 0.11, 0.0, 0.18, METAL.darkened(0.3), 6, a)
		# A round socket with a light in the colour of a type.
		var f := a + PI / 6.0
		var col: Color = [YELLOW, CYAN, MAGENTA][i % 3]
		col.a = 0.5
		var out := Vector3(sin(f), 0, cos(f))
		# A dock on each side holds it: here the tube of a barracks ends. It lies nearly in the wall,
		# because the way of the tube begins right behind it.
		k.stuff = STONEWORK
		k.box(out * 1.00 + Vector3(0, y * 0.33, 0), Vector3(0.78, y * 0.72, 0.32), black.lightened(0.05), f, 0.0, false)
		k.stuff = PLAIN
		k.box(out * 1.00 + Vector3(0, y * 0.71, 0), Vector3(0.84, 0.07, 0.36), Color(col.r, col.g, col.b).darkened(0.15), f, 0.0, true)
		var t := _face(Vector3(0, y * 0.44, 0), f, 1.09)
		k.rod(t.origin, t.origin + out * 0.10, 0.27, METAL.darkened(0.35), 10, 0.24)
		k.rod(t.origin + out * 0.10, t.origin + out * 0.112, 0.17, col, 10)
	if not uni:
		# The furnace that joins soldiers into one unit.
		k.post(Vector3(0, y, 0), 0.56, 0.50, 0.12, edge, 6)
		k.post(Vector3(0, y + 0.12, 0), 0.40, 0.26, 0.24, METAL.darkened(0.25), 9)
		k.post(Vector3(0, y + 0.36, 0), 0.30, 0.30, 0.05, DARK, 9)
		k.post(Vector3(0, y + 0.411, 0), 0.22, 0.22, 0.004, Color(1.0, 0.50, 0.15, 0.5), 9)
		for i in 3:
			var a := TAU * i / 3.0 + 0.5
			var o := Vector3(sin(a), 0, cos(a))
			k.rod(o * 0.34 + Vector3(0, y + 0.22, 0), o * 0.80 + Vector3(0, y + 0.22, 0), 0.05, METAL, 6)
			k.rod(o * 0.80 + Vector3(0, y + 0.24, 0), o * 0.80 + Vector3(0, y, 0), 0.05, METAL, 6)
		_flag(k, Vector3(0.9, y, -0.4), c, 0.95)
		return
	k.base = Transform3D(Basis.IDENTITY, Vector3(0, y, 0))
	var white := Color(0.92, 0.90, 0.84)
	k.post(Vector3.ZERO, 1.10, 1.06, 0.07, STONE, 6)
	k.post(Vector3(0, 0.07, 0), 0.98, 0.94, 0.07, STONE.lightened(0.10), 6)
	for i in 12:
		var a := TAU * i / 12.0
		var rad := 0.82 if i % 2 == 0 else 0.71
		var p := Vector3(sin(a) * rad, 0.14, cos(a) * rad)
		k.post(p, 0.055, 0.045, 0.66, white, 7, 0.0, false)
		k.box(p + Vector3(0, 0.67, 0), Vector3(0.13, 0.04, 0.13), white, a, 0.0, true)
	k.stuff = STONEWORK
	k.post(Vector3(0, 0.14, 0), 0.56, 0.56, 0.68, Color(0.62, 0.58, 0.66), 6, 0.0, false)
	for i in 6:
		var a := TAU * (i + 0.5) / 6.0
		_window(k, _face(Vector3(0, 0.50, 0), a, 0.485), 0.20, 0.36, white)
	k.stuff = PLAIN
	k.post(Vector3(0, 0.82, 0), 0.94, 1.00, 0.05, white, 6)
	# The roof shows what happens below it: open books for the research, eyes for the training of spies.
	k.stuff = TILES
	k.post(Vector3(0, 0.87, 0), 1.03, 0.56, 0.20, Color(0.27, 0.29, 0.37), 6, 0.0, false)
	k.stuff = PLAIN
	var here := k.base
	for i in 6:
		var a := TAU * (i + 0.5) / 6.0
		k.base = here * Transform3D(Basis(Vector3.UP, a) * Basis(Vector3.RIGHT, atan2(0.20, 0.407)), Vector3(sin(a) * 0.70, 0.995, cos(a) * 0.70))
		if i % 3 == 2:
			_eye(k, 0.36, c.lightened(0.15))
		else:
			_book(k, 0.27)
	k.base = here
	k.post(Vector3(0, 1.02, 0), 0.54, 0.52, 0.12, white, 12)
	# The dome of an observatory: ribs, a dark slit, and a telescope that looks out of it.
	var rings := []
	for i in 6:
		var a := PI * 0.5 * i / 5.0
		rings.append([Vector3(0, 1.14 + sin(a) * 0.48, 0), maxf(0.0, cos(a)) * 0.50, maxf(0.0, cos(a)) * 0.50, c.lightened(0.05 * i)])
	k.folds = 0.14
	k.loft(rings, 16, 0.0, false)
	k.folds = 0.0
	var brass := Color(0.88, 0.70, 0.30)
	var way := Vector3(0.50, 0.80, 0.42).normalized()
	var eye := Vector3(0, 1.16, 0)
	k.rod(eye + way * 0.40, eye + way * 0.52, 0.17, HOLE, 10)
	k.rod(eye + way * 0.42, eye + way * 0.80, 0.105, brass, 10)
	k.rod(eye + way * 0.76, eye + way * 0.98, 0.135, brass.lightened(0.15), 10)
	k.rod(eye + way * 0.98, eye + way * 0.985, 0.105, Color(0.60, 0.88, 1.0, 0.5), 10)
	k.base = Transform3D.IDENTITY


# A house with walls of boards or plaster over a stone foot, posts, a door, windows and a roof.
# An eye that lies flat and looks up: the sign of the spies. `r` is half its width.
static func _eye(k: Kit, r: float, iris: Color) -> void:
	for x: Array in [[1.0, 0.0, HOLE], [0.88, 0.012, Color(0.97, 0.96, 0.92)]]:
		var w: float = r * x[0]
		var last := Vector3(-w, x[1], 0)
		for i in range(1, 9):
			var t := i / 8.0
			var p := Vector3(-w + 2.0 * w * t, x[1], sin(PI * t) * w * 0.56)
			k.tri(last, p, Vector3(last.x, x[1], -last.z), Vector3.UP, x[2])
			k.tri(p, Vector3(last.x, x[1], -last.z), Vector3(p.x, x[1], -p.z), Vector3.UP, x[2])
			last = p
	k.post(Vector3(0, 0.012, 0), r * 0.42, r * 0.42, 0.012, iris, 12)
	k.post(Vector3(0, 0.024, 0), r * 0.20, r * 0.20, 0.012, HOLE, 10)


# An open book that lies flat: the sign of the research. `r` is half its width.
static func _book(k: Kit, r: float) -> void:
	k.box(Vector3(0, 0.008, 0), Vector3(r * 2.0, 0.016, r * 1.24), Color(0.52, 0.20, 0.14))
	for s: float in [-1.0, 1.0]:
		k.box(Vector3(s * r * 0.47, 0.034, 0), Vector3(r * 0.88, 0.022, r * 1.08), Color(0.98, 0.96, 0.88), 0.0, 0.0, false)
		for i in 3:
			k.box(Vector3(s * r * 0.47, 0.048, (i - 1) * r * 0.30), Vector3(r * 0.62, 0.006, r * 0.10), Color(0.35, 0.33, 0.36), 0.0, 0.0, false)


static func _shed(k: Kit, p: Vector3, s: Vector3, col: Color, c: Color, stuff := BOARDS) -> void:
	var y := s.y
	k.stuff = STONEWORK
	k.box(p + Vector3(0, 0.02, 0), Vector3(s.x + 0.08, 0.32, s.z + 0.08), STONE.darkened(0.12), 0.0, 0.0, false)
	k.stuff = stuff
	k.box(p + Vector3(0, y * 0.5 + 0.06, 0), Vector3(s.x, y - 0.12, s.z), col, 0.0, 0.0, false)
	k.stuff = PLAIN
	for x: float in [-0.5, 0.5]:
		for z: float in [-0.5, 0.5]:
			k.box(p + Vector3(s.x * x, y * 0.5, s.z * z), Vector3(0.10, y, 0.10), WOOD.darkened(0.15), 0.0, 0.0, false)
	k.box(p + Vector3(0, y - 0.05, 0), Vector3(s.x + 0.07, 0.09, s.z + 0.07), WOOD.darkened(0.15), 0.0, 0.0, false)
	var e := Vector3(s.x * 0.5 + 0.12, 0, s.z * 0.5 + 0.17)
	var rise := s.z * 0.42
	var a := p + Vector3(-e.x, y - 0.06, -e.z)
	var b := p + Vector3(e.x, y - 0.06, -e.z)
	var d := p + Vector3(-e.x, y - 0.06, e.z)
	var f := p + Vector3(e.x, y - 0.06, e.z)
	var u := p + Vector3(-e.x, y + rise, 0)
	var v := p + Vector3(e.x, y + rise, 0)
	var roof := c.lerp(ROOF, 0.30)
	k.stuff = TILES
	k.quad(d, u, v, f, roof)
	k.quad(b, v, u, a, roof.darkened(0.05))
	k.stuff = PLAIN
	# The edges of the roof, the gables and the ridge.
	var t := Vector3(0, -0.06, 0)
	k.quad(d + t, d, f, f + t, WOOD.darkened(0.3))
	k.quad(b + t, b, a, a + t, WOOD.darkened(0.3))
	k.quad(a, d, f, b, roof.darkened(0.6))
	for q: float in [-1.0, 1.0]:
		var g := p + Vector3(q * s.x * 0.5, 0, 0)
		var n := Vector3(q, 0, 0)
		k.stuff = stuff
		k.tri(g + Vector3(0, y - 0.06, -s.z * 0.5), g + Vector3(0, y + rise * 0.86, 0), g + Vector3(0, y - 0.06, s.z * 0.5), n, col.darkened(0.08))
		k.stuff = PLAIN
		var o := p + Vector3(q * (e.x + 0.005), 0, 0)
		for z: float in [-1.0, 1.0]:
			var lo := o + Vector3(0, y - 0.06, z * e.z)
			var hi := o + Vector3(0, y + rise, 0)
			k.quad(lo + t * 1.5, lo, hi, hi + t * 1.5, WOOD.darkened(0.1))
			k.quad(hi + t * 1.5, hi, lo, lo + t * 1.5, WOOD.darkened(0.4))
	k.rod(u + Vector3(-0.03, 0.01, 0), v + Vector3(0.03, 0.01, 0), 0.045, roof.darkened(0.35), 6)


# Granary: three round stores with straw roofs on legs of stone.
static func _granary(k: Kit, y: float, c: Color) -> void:
	for p: Vector3 in [Vector3(-0.62, 0, -0.40), Vector3(0.64, 0, -0.36), Vector3(0.02, 0, 0.62)]:
		var r := 0.52
		var low := 0.16
		k.stuff = PLAIN
		for i in 5:
			var a := TAU * i / 5.0
			k.post(p + Vector3(sin(a) * 0.40, 0, cos(a) * 0.40), 0.08, 0.06, low, STONE, 6, 0.0, false)
		k.stuff = BOARDS
		k.post(p + Vector3(0, low, 0), r * 0.94, r, y - 0.45 - low, PLANK, 14)
		k.stuff = PLAIN
		for z: float in [0.12, 0.62]:
			k.post(p + Vector3(0, low + (y - 0.45 - low) * z, 0), r * 0.99, r * 1.02, 0.05, METAL.darkened(0.45), 14, 0.0, false)
		k.stuff = THATCH
		k.post(p + Vector3(0, y - 0.55, 0), r + 0.15, r * 0.50, 0.42, STRAW.darkened(0.08), 14)
		k.post(p + Vector3(0, y - 0.18, 0), r * 0.62, 0.0, 0.44, STRAW, 14)
		k.stuff = PLAIN
		k.ball(p + Vector3(0, y + 0.26, 0), 0.06, WOOD, 1.0, 6, 4)
	# A hatch and a ladder at the store in front, sacks and a basket of fruit.
	_window(k, _face(Vector3(0.02, 0.52, 0.62), 0.0, 0.50), 0.22, 0.24, WOOD, HOLE)
	for x: float in [-0.10, 0.14]:
		k.rod(Vector3(x, 0, 1.36), Vector3(x, 0.44, 1.14), 0.02, WOOD, 4)
	for i in 3:
		k.rod(Vector3(-0.10, 0.10 + 0.12 * i, 1.31 - 0.06 * i), Vector3(0.14, 0.10 + 0.12 * i, 1.31 - 0.06 * i), 0.015, WOOD, 4)
	for i in 3:
		k.ball(Vector3(0.68 + 0.17 * i, 0.12, 0.62 + 0.10 * (i % 2)), 0.15, Color(0.80, 0.70, 0.50).darkened(0.06 * i), 0.9, 7, 4)
	k.loft([[Vector3(-0.72, 0, 0.60), 0.13, 0.13, WOOD], [Vector3(-0.72, 0.16, 0.60), 0.18, 0.18, PLANK]], 8)
	for i in 5:
		var a := TAU * i / 5.0
		k.ball(Vector3(-0.72 + sin(a) * 0.09, 0.19, 0.60 + cos(a) * 0.09), 0.065, Color(0.88, 0.26, 0.20), 1.0, 5, 3)
	_flag(k, Vector3(0, 0, -0.95), c, 1.35)


# Mine: a frame with a wheel above a shaft, a house, and a wagon with ore on rails.
static func _mine(k: Kit, y: float, c: Color) -> void:
	_shed(k, Vector3(-0.55, 0, -0.15), Vector3(0.95, y - 0.35, 1.05), Color(0.56, 0.45, 0.36), c)
	_arch(k, _face(Vector3(-0.55, 0.0, -0.15), 0.0, 0.565), 0.32, 0.58, STONE, WOOD)
	_chimney(k, Vector3(-0.75, y - 0.20, -0.42), 0.55)
	var top := y + 0.62
	k.stuff = STONEWORK
	k.post(Vector3(0.62, -0.1, -0.05), 0.48, 0.44, 0.24, STONE.darkened(0.05), 8, PI / 8, false)
	k.stuff = PLAIN
	k.post(Vector3(0.62, 0.139, -0.05), 0.44, 0.44, 0.002, HOLE, 8, PI / 8)
	for x: float in [-1.0, 1.0]:
		for z: float in [-1.0, 1.0]:
			k.rod(Vector3(0.62 + 0.38 * x, 0, -0.05 + 0.46 * z), Vector3(0.62 + 0.09 * x, top, -0.05 + 0.10 * z), 0.042, WOOD, 5)
		k.rod(Vector3(0.62 + 0.27 * x, 0.55, -0.05 - 0.32), Vector3(0.62 + 0.27 * x, 0.55, -0.05 + 0.32), 0.03, WOOD, 4)
		k.rod(Vector3(0.62 + 0.18 * x, 1.05, -0.05 - 0.20), Vector3(0.62 + 0.18 * x, 1.05, -0.05 + 0.20), 0.03, WOOD, 4)
	k.rod(Vector3(0.36, 0.55, 0.27), Vector3(0.88, 0.55, 0.27), 0.03, WOOD, 4)
	k.rod(Vector3(0.44, 1.05, 0.14), Vector3(0.80, 1.05, 0.14), 0.03, WOOD, 4)
	k.box(Vector3(0.62, top + 0.02, -0.05), Vector3(0.34, 0.07, 0.34), WOOD)
	_wheel(k, Vector3(0.62, top + 0.12, -0.05), 0.33, METAL.darkened(0.25), 0.05)
	k.rod(Vector3(0.62, 0.14, 0.27), Vector3(0.62, top + 0.12, 0.27), 0.012, HOLE, 3)
	# Rails and a wagon.
	for x: float in [-0.10, 0.12]:
		k.box(Vector3(x, 0.03, 0.98), Vector3(0.03, 0.03, 0.80), METAL.darkened(0.2), PI * 0.5 - 0.15, 0.0, false)
	for i in 5:
		k.box(Vector3(-0.35 + 0.18 * i, 0.012, 0.98), Vector3(0.05, 0.02, 0.34), WOOD, 0.15, 0.0, false)
	k.box(Vector3(0.05, 0.22, 0.98), Vector3(0.40, 0.24, 0.28), METAL.darkened(0.45), -0.15, 0.0, true, 1.2)
	for x: float in [-0.12, 0.20]:
		k.rod(Vector3(x, 0.08, 0.82), Vector3(x + 0.03, 0.08, 1.14), 0.07, DARK, 7)
	for i in 5:
		k.ball(Vector3(-0.09 + 0.075 * i, 0.36 + 0.03 * (i % 2), 0.96 + 0.05 * (i % 3 - 1)), 0.09, Color(0.80, 0.50, 0.30).darkened(0.08 * (i % 3)), 0.85, 6, 3)
	for i in 4:
		k.ball(Vector3(0.95 + 0.13 * (i % 2), 0.07, 0.72 + 0.13 * i), 0.14, Color(0.72, 0.46, 0.30).darkened(0.1 * (i % 2)), 0.75, 6, 3)
	_flag(k, Vector3(-1.10, y - 0.25, 0.30), c, 0.85)


# A wheel with spokes that turns about an axle along X while the structure works.
static func _wheel(k: Kit, p: Vector3, r: float, col: Color, thick := 0.04) -> void:
	k.limb = WHEEL
	k.pivot = Vector2(p.y, p.z)
	for i in 12:
		var a := TAU * i / 12.0
		var b := TAU * (i + 1) / 12.0
		var u := Vector3(0, sin(a), cos(a)) * r
		var w := Vector3(0, sin(b), cos(b)) * r
		var o := Vector3(thick, 0, 0)
		k.quad(p + u - o, p + u + o, p + w + o, p + w - o, col)
		k.quad(p + u * 0.80 + o, p + u + o, p + w + o, p + w * 0.80 + o, col.lightened(0.1))
		k.quad(p + w * 0.80 - o, p + w - o, p + u - o, p + u * 0.80 - o, col.lightened(0.1))
		k.quad(p + u * 0.80 + o, p + u * 0.80 - o, p + w * 0.80 - o, p + w * 0.80 + o, col.darkened(0.2))
		if i % 3 == 0:
			k.rod(p, p + u * 0.85, thick * 0.55, col.lightened(0.05), 4, -1.0, false)
	k.rod(p - Vector3(thick * 2.0, 0, 0), p + Vector3(thick * 2.0, 0, 0), thick * 1.3, DARK, 6)
	k.limb = STILL
	k.pivot = Vector2.ZERO


# Quarry: a crane that holds a block, cut blocks, and a shelter.
static func _quarry(k: Kit, y: float, c: Color) -> void:
	_shed(k, Vector3(-0.45, 0, -0.58), Vector3(1.25, y - 0.42, 0.72), Color(0.64, 0.58, 0.50), c, STONEWORK)
	_arch(k, _face(Vector3(-0.72, 0.0, -0.58), 0.0, 0.40), 0.30, 0.54, STONE.lightened(0.1), WOOD)
	_window(k, _face(Vector3(-0.15, 0.50, -0.58), 0.0, 0.365), 0.26, 0.24, WOOD)
	k.stuff = PLAIN
	# A floor of cut stone, blocks in a stack.
	k.post(Vector3(0.05, -0.1, 0.45), 0.98, 0.95, 0.14, STONE.darkened(0.25), 7)
	for i in 6:
		var p := Vector3(-0.72 + 0.41 * (i % 3), 0.19 + 0.29 * (i / 3), 0.62 - 0.10 * (i / 3))
		k.box(p + Vector3(0.10 * (i / 3), 0, 0), Vector3(0.38, 0.28, 0.34), STONE.lightened(0.07 * (i % 3)), 0.06 * (i % 3 - 1), 0.0, false)
	k.box(Vector3(0.62, 0.15, 1.02), Vector3(0.40, 0.26, 0.32), STONE.lightened(0.12), 0.5, 0.0, false)
	k.box(Vector3(1.02, 0.12, 0.55), Vector3(0.30, 0.24, 0.30), STONE.darkened(0.05), -0.4, 0.0, false)
	# The crane.
	var m := Vector3(0.72, 0, 0.10)
	var top := y + 0.62
	k.rod(m, m + Vector3(0, top, 0), 0.075, WOOD, 6, 0.05)
	for a: float in [0.4, 2.5, 4.6]:
		k.rod(m + Vector3(sin(a) * 0.34, 0, cos(a) * 0.34), m + Vector3(0, 0.62, 0), 0.035, WOOD, 4)
	var tip := Vector3(-0.32, y + 0.85, 0.55)
	k.rod(m + Vector3(0, y * 0.62, 0), tip, 0.05, WOOD, 5, 0.035)
	k.rod(m + Vector3(0, top, 0), tip, 0.014, HOLE, 3)
	k.rod(m + Vector3(0, top, 0), m + Vector3(0.55, 0.30, -0.30), 0.014, HOLE, 3)
	k.limb = HOVERS
	k.rod(tip, Vector3(-0.32, 1.12, 0.55), 0.012, HOLE, 3)
	k.box(Vector3(-0.32, 0.98, 0.55), Vector3(0.34, 0.26, 0.30), STONE.lightened(0.15), 0.3)
	k.box(Vector3(-0.32, 0.98, 0.55), Vector3(0.05, 0.28, 0.32), HOLE, 0.3)
	k.limb = STILL
	_wheel(k, m + Vector3(0.13, 0.62, 0.0), 0.22, WOOD, 0.03)
	_flag(k, Vector3(-1.05, y - 0.35, -0.58), c, 0.85)


# Lumber mill: a saw blade in a bench, logs, and boards.
static func _mill(k: Kit, y: float, c: Color) -> void:
	_shed(k, Vector3(-0.05, 0, -0.42), Vector3(1.75, y - 0.40, 0.95), Color(0.66, 0.46, 0.28), c)
	_arch(k, _face(Vector3(0.10, 0.0, -0.42), 0.0, 0.515), 0.46, 0.66, WOOD.lightened(0.1))
	_window(k, _face(Vector3(-0.58, 0.52, -0.42), 0.0, 0.48), 0.26, 0.24, WOOD.darkened(0.2))
	_window(k, _face(Vector3(0.64, 0.52, -0.42), 0.0, 0.48), 0.22, 0.24, WOOD.darkened(0.2))
	_chimney(k, Vector3(-0.60, y - 0.15, -0.55), 0.50)
	k.stuff = PLAIN
	for i in 6:
		var row := 0 if i < 3 else (1 if i < 5 else 2)
		var j := i if i < 3 else (i - 3 if i < 5 else 0)
		var p := Vector3(-0.72, 0.13 + 0.20 * row, 0.42 + 0.25 * j + 0.125 * row)
		k.rod(p + Vector3(-0.42 + 0.03 * i, 0, 0), p + Vector3(0.42 - 0.02 * i, 0, 0), 0.12, WOOD.darkened(0.12 * (i % 2)), 8)
		for s: float in [-1.0, 1.0]:
			var e := 0.42 - (0.03 * i if s < 0 else 0.02 * i)
			k.rod(p + Vector3(s * e, 0, 0), p + Vector3(s * (e + 0.008), 0, 0), 0.095, Color(0.86, 0.70, 0.46), 8)
	# The bench with the blade, and a stack of boards.
	k.stuff = BOARDS
	k.box(Vector3(0.55, 0.30, 0.66), Vector3(0.62, 0.06, 0.95), PLANK)
	k.stuff = PLAIN
	for x: float in [0.30, 0.80]:
		for z: float in [0.26, 1.06]:
			k.box(Vector3(x, 0.14, z), Vector3(0.07, 0.28, 0.07), WOOD, 0.0, 0.0, false)
	k.limb = WHEEL
	k.pivot = Vector2(0.34, 0.66)
	var steel := METAL.lightened(0.15)
	for i in 16:
		var a := TAU * i / 16.0
		var b := TAU * (i + 1) / 16.0
		var o := Vector3(0.55, 0.34, 0.66)
		var u := Vector3(0, sin(a), cos(a)) * 0.30
		var w := Vector3(0, sin(b), cos(b)) * 0.30
		var q := (u + w).normalized() * 0.345
		for x: float in [-0.012, 0.012]:
			var d := Vector3(x, 0, 0)
			k.tri(o + d, o + u + d, o + w + d, Vector3(signf(x), 0, 0), steel if i % 4 else steel.darkened(0.25))
			k.tri(o + u + d, o + w + d, o + q + d, Vector3(signf(x), 0, 0), steel)
	k.limb = STILL
	k.pivot = Vector2.ZERO
	for i in 4:
		k.box(Vector3(1.10, 0.05 + 0.065 * i, 0.55), Vector3(0.30, 0.05, 0.90 - 0.06 * (i % 2)), PLANK.lightened(0.05 * (i % 2)), 0.04 * (i % 3 - 1), 0.0, false)
	_flag(k, Vector3(0.95, y - 0.42, -0.90), c, 0.95)


# Hospital: white walls with timber, red crosses on the walls and on the roof, a porch with beds.
static func _hospital(k: Kit, y: float, c: Color) -> void:
	_shed(k, Vector3(0, 0, -0.22), Vector3(1.95, y - 0.28, 1.15), PLASTER, c, PLAIN)
	_shed(k, Vector3(0, -0.02, 0.62), Vector3(0.70, y - 0.62, 0.62), PLASTER, c, PLAIN)
	var red := Color(0.90, 0.10, 0.12, 0.5)
	var white := Color(0.96, 0.95, 0.92)
	_arch(k, _face(Vector3(0, 0.0, 0.62), 0.0, 0.345), 0.36, 0.52, WOOD, WOOD.lightened(0.15))
	var cross := func(at: Transform3D, s: float) -> void:
		var keep := k.base
		k.base = keep * at
		k.stuff = PLAIN
		k.box(Vector3(0, 0, 0.01), Vector3(s * 1.45, s * 1.45, 0.02), white, 0.0, 0.0, false)
		k.box(Vector3(0, 0, 0.03), Vector3(s * 1.15, s * 0.36, 0.02), red, 0.0, 0.0, false)
		k.box(Vector3(0, 0, 0.03), Vector3(s * 0.36, s * 1.15, 0.022), red, 0.0, 0.0, false)
		k.base = keep
	cross.call(_face(Vector3(0, y - 0.42, 0.62), 0.0, 0.40), 0.24)
	for a: float in [PI * 0.5, -PI * 0.5]:
		cross.call(_face(Vector3(0, y * 0.52, -0.22), a, 1.0), 0.40)
	# On both slopes of the roof, for a view from above.
	for s: float in [-1.0, 1.0]:
		var slope := atan2(1.15 * 0.42 + 0.06, 1.15 * 0.5 + 0.17)
		var b := Basis(Vector3.UP, 0.0 if s > 0 else PI) * Basis(Vector3.RIGHT, -(PI * 0.5 - slope))
		for x: float in [-0.66, 0.66]:
			if s < 0 and x > 0:
				continue
			cross.call(Transform3D(b, Vector3(x if s > 0 else 0.0, y - 0.28 + 0.25, -0.22 + s * 0.37)), 0.34)
	for x: float in [-0.68, 0.68]:
		_window(k, _face(Vector3(x, 0.50, -0.22), 0.0, 0.58), 0.30, 0.30, WOOD)
	_window(k, _face(Vector3(0, 0.50, -0.22), PI, 0.58), 0.40, 0.30, WOOD)
	# A bed of herbs, a barrel of water and a bench.
	k.stuff = PLAIN
	k.box(Vector3(-0.85, 0.05, 0.72), Vector3(0.62, 0.12, 0.36), WOOD.darkened(0.2), 0.0, 0.0, false)
	for i in 6:
		k.ball(Vector3(-1.05 + 0.20 * (i % 3), 0.14, 0.63 + 0.18 * (i / 3)), 0.075, Color(0.38, 0.55, 0.30).lightened(0.12 * (i % 2)), 1.0, 5, 3)
	_barrel(k, Vector3(0.62, 0, 0.56))
	k.box(Vector3(0.95, 0.15, 0.66), Vector3(0.46, 0.05, 0.18), PLANK)
	for x: float in [0.78, 1.12]:
		k.box(Vector3(x, 0.07, 0.66), Vector3(0.05, 0.14, 0.16), WOOD, 0.0, 0.0, false)
	_flag(k, Vector3(-1.02, y - 0.35, -0.72), c, 0.95)


# Market: three stalls with striped cloths and goods around a well.
static func _market(k: Kit, y: float, c: Color) -> void:
	k.stuff = STONEWORK
	k.post(Vector3(0, -0.1, 0), 1.44, 1.40, 0.14, STONE.darkened(0.08), 6, PI / 6)
	k.post(Vector3(0, 0.04, 0), 0.27, 0.26, 0.24, STONE.lightened(0.08), 9)
	k.stuff = PLAIN
	k.post(Vector3(0, 0.281, 0), 0.19, 0.19, 0.004, Color(0.25, 0.48, 0.55), 9)
	var stripe := Color(0.95, 0.93, 0.88)
	for i in 3:
		var a := TAU * i / 3.0 + PI
		var keep := k.base
		k.base = keep * Transform3D(Basis(Vector3.UP, a), Vector3(sin(a) * 0.82, 0.04, cos(a) * 0.82))
		k.stuff = BOARDS
		k.box(Vector3(0, 0.19, 0), Vector3(0.98, 0.38, 0.42), PLANK, 0.0, 0.0, false)
		k.stuff = PLAIN
		k.box(Vector3(0, 0.40, 0), Vector3(1.06, 0.04, 0.50), WOOD, 0.0, 0.0, true)
		var hi := y - 0.02
		for x: float in [-0.50, 0.50]:
			k.rod(Vector3(x, 0, -0.24), Vector3(x, hi, -0.24), 0.026, WOOD, 5)
			k.rod(Vector3(x, 0, 0.30), Vector3(x, hi - 0.24, 0.30), 0.026, WOOD, 5)
		# The cloth: stripes that sag, with a fringe at the front.
		for s in 7:
			var x0 := -0.56 + 0.16 * s
			var x1 := x0 + 0.16
			var col := c if s % 2 == 0 else stripe
			var up := [Vector3(x0, hi + 0.02, -0.32), Vector3(x1, hi + 0.02, -0.32)]
			var mid := [Vector3(x0, hi - 0.13, 0.04), Vector3(x1, hi - 0.13, 0.04)]
			var low := [Vector3(x0, hi - 0.22, 0.42), Vector3(x1, hi - 0.22, 0.42)]
			k.sheet(mid[0], up[0], up[1], mid[1], col)
			k.sheet(low[0], mid[0], mid[1], low[1], col.darkened(0.05))
			var tip := Vector3((x0 + x1) * 0.5, hi - 0.35, 0.42)
			k.tri(low[0], low[1], tip, Vector3(0, 0, 1), col.darkened(0.08))
			k.tri(low[0], low[1], tip, Vector3(0, 0, -1), col.darkened(0.3))
		# Goods: fruit, cloth and pots, metal and crystal.
		for j in 5:
			var p := Vector3(-0.38 + 0.19 * j, 0.42, 0.04 * (j % 2))
			match i:
				0:
					k.loft([[p, 0.06, 0.06, WOOD], [p + Vector3(0, 0.08, 0), 0.085, 0.085, PLANK]], 6, 0.0, false)
					k.ball(p + Vector3(0, 0.09, 0), 0.075, [Color(0.88, 0.24, 0.20), Color(0.95, 0.72, 0.22), Color(0.45, 0.66, 0.28)][j % 3], 0.7, 6, 3)
				1:
					if j % 2 == 0:
						k.loft([[p, 0.05, 0.05, Color(0.70, 0.38, 0.26)], [p + Vector3(0, 0.09, 0), 0.085, 0.085, Color(0.78, 0.44, 0.30)], [p + Vector3(0, 0.17, 0), 0.04, 0.04, Color(0.70, 0.38, 0.26)], [p + Vector3(0, 0.20, 0), 0.055, 0.055, Color(0.70, 0.38, 0.26)]], 7, 0.0, false)
					else:
						k.box(p + Vector3(0, 0.05, 0), Vector3(0.15, 0.10, 0.24), Color(0.55, 0.35, 0.65), 0.2, 0.0, false)
				2:
					if j % 2 == 0:
						k.box(p + Vector3(0, 0.03, 0), Vector3(0.12, 0.06, 0.22), Color(0.86, 0.66, 0.40), 0.1 * j, 0.0, false, 0.8)
						k.box(p + Vector3(0, 0.09, 0), Vector3(0.12, 0.06, 0.22), Color(0.92, 0.72, 0.44), 0.4, 0.0, false, 0.8)
					else:
						_shard(k, p, Vector3.UP, 0.20, 0.045, j, false, 5)
		k.base = keep
	_crate(k, Vector3(1.05, 0.04, 0.52), 0.26, 0.4)
	_crate(k, Vector3(1.10, 0.30, 0.50), 0.18, 0.9)
	_barrel(k, Vector3(-1.10, 0.04, 0.42))
	_barrel(k, Vector3(-0.90, 0.04, 0.70))
	_flag(k, Vector3(0.0, 0.0, 0.0) + Vector3(0, 0.25, 0), c, 1.5)


# Pump: a wheel with buckets that workers crank, a trough and a pipe. It covers one cell.
static func _pump(k: Kit, c: Color) -> void:
	k.stuff = STONEWORK
	k.box(Vector3(0, 0.05, 0), Vector3(0.86, 0.22, 0.76), STONE.darkened(0.15), 0.0, 0.0, false)
	k.stuff = PLAIN
	k.loft([[Vector3(-0.22, 0.16, 0), 0.17, 0.17, METAL.darkened(0.35)], [Vector3(-0.22, 0.66, 0), 0.15, 0.15, METAL], [Vector3(-0.22, 0.78, 0), 0.07, 0.07, METAL.lightened(0.1)]], 9)
	for y: float in [0.26, 0.58]:
		k.post(Vector3(-0.22, y, 0), 0.185, 0.185, 0.045, METAL.darkened(0.5), 9)
	k.rod(Vector3(-0.22, 0.30, 0.10), Vector3(-0.22, 0.30, 0.50), 0.055, METAL.darkened(0.1), 7)
	k.rod(Vector3(-0.22, 0.31, 0.47), Vector3(-0.22, 0.13, 0.52), 0.055, METAL.darkened(0.1), 7)
	for z: float in [-0.20, 0.20]:
		k.rod(Vector3(0.24, 0.12, z), Vector3(0.24, 0.52, 0), 0.030, WOOD, 4)
	k.rod(Vector3(-0.10, 0.50, 0), Vector3(0.40, 0.50, 0), 0.028, METAL, 5)
	_wheel(k, Vector3(0.34, 0.50, 0), 0.31, WOOD, 0.035)
	k.box(Vector3(-0.22, 0.86, 0), Vector3(0.24, 0.12, 0.24), c, 0.0, 0.0, true, 0.4)


# The colour of a part of a time crystal: one of three hues, which the shader moves (crystal.gdshaderinc).
static func gem(hue: int, light: float, edge := false) -> Color:
	return Color((hue % 3) * 0.5, light, 0.0, 0.125 if edge else 0.25)


# One crystal: a prism whose sides differ in lightness, darker at the foot, wider towards its
# shoulder, and a tip that lies a little to one side.
static func _shard(k: Kit, foot: Vector3, dir: Vector3, tall: float, r: float, hue: int, edge: bool, n := 6) -> void:
	var up := dir.normalized()
	var side := up.cross(Vector3.FORWARD if absf(up.z) < 0.9 else Vector3.RIGHT).normalized()
	var top := maxf(tall - r * 2.6, tall * 0.55)
	var tip := foot + up * tall + side * r * 0.18
	for i in n:
		var a := side.rotated(up, TAU * i / n)
		var b := side.rotated(up, TAU * (i + 1) / n)
		var l: float = [0.62, 0.36, 0.80, 0.48, 0.70, 0.42][i % 6]
		var low := gem(hue, l * 0.35, edge)
		var mid := gem(hue, l, edge)
		var high := gem(hue, minf(1.0, l + 0.30), edge)
		var p := foot + a * r * 0.78
		var q := foot + b * r * 0.78
		var u := foot + up * (top + r * 0.25 * (i % 2)) + a * r
		var v := foot + up * (top + r * 0.25 * ((i + 1) % n % 2)) + b * r
		var m := a + b
		k._loft_tri(p, u, v, m, m, m, low, mid, mid)
		k._loft_tri(p, v, q, m, m, m, low, mid, low)
		m = m.normalized() + up * 0.5
		k._loft_tri(u, tip, v, m, m, m, mid, high, mid)


# A crystal out of crystals: against its sides lean six smaller ones, three tall and three short,
# in the other two hues, and each of them is built like the whole.
static func _cluster(k: Kit, foot: Vector3, dir: Vector3, tall: float, r: float, hue: int, deep: int, turn: float, out := Vector3.ZERO, lean := 1.0) -> void:
	var was := k.fine
	k.fine = was or k.split and tall < 0.60
	_shard(k, foot, dir, tall, r, hue, tall > 0.9, 6 if tall > 0.45 else 4)
	if deep > 0:
		var up := dir.normalized()
		var side := up.cross(Vector3.FORWARD if absf(up.z) < 0.9 else Vector3.RIGHT).normalized()
		for i in 6:
			var o := side.rotated(up, turn + TAU * i / 6.0)
			# Those that would stand inside the larger crystal behind are left out.
			if o.dot(out) < -0.6:
				continue
			var big := i % 2 == 0
			_cluster(k, foot + o * r * 1.05, up + o * (0.10 if big else 0.30) * lean, tall * ((0.66 if big else 0.40) - 0.03 * (i / 2)), r * (0.56 if big else 0.46), hue + (1 if big else 2), deep - 1, turn + 0.5, o, lean)
	k.fine = was


# The height of a time tower in cell widths: it grows by one stage at a time with the crystals in it.
static func monument(stage: int) -> float:
	return 6.6 + 0.65 * stage


# How far a time tower reaches from its middle, at every stage: the largest circle on its 19 cells
# has the radius 2.07.
const REACH := 2.05


# Time tower: a monument out of nothing but crystals. Every stage adds a cluster to the spire. It
# grows in height alone: the crystals of a taller tower lean less, and its width is brought to REACH.
static func _time_tower(k: Kit, stage: int) -> void:
	var first := Kit.new()
	_spire(first, stage)
	var far := 0.0
	for p: Vector3 in first.done().surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
		far = maxf(far, Vector2(p.x, p.z).length())
	k.lot = Transform3D(Basis.from_scale(Vector3(REACH / far, 1, REACH / far)), Vector3.ZERO)
	k.tilt = k.lot.basis.inverse().transposed()
	_spire(k, stage)


static func _spire(k: Kit, stage: int) -> void:
	var tall := monument(stage)
	var wide := 0.70
	var lean := monument(0) / tall
	_cluster(k, Vector3(0, -0.2, 0), Vector3.UP, tall + 0.2, wide, 0, 3, 0.0, Vector3.ZERO, lean)
	# Clusters up the spire, turned by the golden angle from one to the next.
	for i in 3 + stage:
		var t := (i + 0.5) / (3 + stage)
		var a := i * 2.39996
		var o := Vector3(sin(a), 0, cos(a))
		_cluster(k, o * wide * 0.70 + Vector3(0, lerpf(0.34, 0.60, t) * tall, 0), Vector3.UP * 2.2 + o * lean, lerpf(0.30, 0.17, t) * tall, lerpf(0.26, 0.17, t), 1 + i % 2, 1, a, o, lean)


# One cell of a wall, a gate or a sluice. Side i of the hexagon faces the neighbour i.
static func _wall(k: Kit, kind: int, c: Color, h: int, links: int, open: float) -> void:
	var y := h * LH
	var r := 0.5774
	var towers := links >> 6
	links &= 63
	var at := func(i: float, rad: float) -> Vector3:
		# Corner i lies between the sides i − 1 and i, clockwise from the upper right.
		var a := -PI / 6.0 + PI / 3.0 * i
		return Vector3(cos(a) * rad, 0, sin(a) * rad)
	var up := Vector3(0, y, 0)
	var down := Vector3(0, -0.4, 0)
	# A tower fills only the middle of its cells: the wall goes on up to it.
	for i in 6:
		if towers >> i & 1 == 1:
			var a: Vector3 = at.call(i, r)
			var b: Vector3 = at.call(i + 1, r)
			var o := ((a + b) as Vector3).normalized() * 0.76
			_course(k, a + o, a, y, h, c)
			_course(k, b, b + o, y, h, c)
			k.stuff = STONEWORK
			k.quad(a + up, a + o + up, b + o + up, b + up, STONE.lightened(0.05))
	if kind == 2:
		# The outline: between two linked sides the wall runs straight, not along the hexagon.
		var line: Array[Vector3] = []
		var bare: Array[bool] = []
		var sides: Array[int] = []
		for i in 6:
			if links >> i & 1 == 1:
				sides.append(i)
		if sides.is_empty():
			for i in 6:
				line.append(at.call(i, r))
				bare.append(true)
		for s in sides.size():
			var i := sides[s]
			var next := sides[(s + 1) % sides.size()]
			var gap := (next - i + 5) % 6 + 1
			line.append(at.call(i, r))
			bare.append(false)
			line.append(at.call(i + 1, r))
			bare.append(true)
			if gap == 1:
				line.pop_back()
				bare.pop_back()
			elif gap == 4:
				line.append(at.call(i + 2.5, 0.3333))
				bare.append(true)
			elif gap == 5:
				line.append(at.call(i + 3, r))
				bare.append(true)
			elif gap == 6:
				line.append(at.call(i + 3, r))
				bare.append(true)
				line.append(at.call(i + 4, r))
				bare.append(true)
		for i in line.size():
			var a := line[i]
			var b := line[(i + 1) % line.size()]
			k.stuff = STONEWORK
			k.tri(up, a + up, b + up, Vector3.UP, STONE.lightened(0.05))
			if bare[i]:
				_course(k, a, b, y, h, c)
			else:
				k.stuff = LEVELS
				k.quad(b + down, b + up, a + up, a + down, STONE)
		return
	# The way through leads across the line of the wall.
	var axis := 0
	for i in 3:
		if links >> i & 1 == 1 and links >> (i + 3) & 1 == 1:
			axis = i
	for i in 6:
		if links >> i & 1 == 1 and links >> ((i + 3) % 6) & 1 == 0 and links & (links - 1) == 0:
			axis = i % 3
	var keep := k.base
	k.base = keep * Transform3D(Basis(Vector3.UP, -PI / 3.0 * axis) * Basis.from_scale(Vector3(0.94, 1, 0.61)), Vector3.ZERO)
	var door := (0.6 + 0.8 * h) * LH
	if kind == 16:
		door = 0.85
	var top := maxf(door + 0.22, y)
	for x: float in [-0.42, 0.42]:
		k.stuff = STONEWORK
		k.box(Vector3(x, top * 0.5 - 0.2, 0), Vector3(0.18, top + 0.4, 0.86), STONE, 0.0, 0.0, false)
		k.stuff = PLAIN
		k.box(Vector3(x * 1.02, 0.08, 0), Vector3(0.24, 0.20, 0.94), STONE.darkened(0.15), 0.0, 0.0, false)
	k.stuff = STONEWORK
	k.box(Vector3(0, (door + top) * 0.5 + 0.06, 0), Vector3(1.02, top - door + 0.12, 0.70), STONE.darkened(0.04))
	k.stuff = PLAIN
	k.box(Vector3(0, top + 0.13, 0), Vector3(1.06, 0.09, 0.78), c, 0.0, 0.0, true)
	k.box(Vector3(0, top + 0.17, 0), Vector3(1.0, 0.03, 0.72), STONE, 0.0, 0.0, false)
	for z: float in [-0.33, 0.33]:
		for x: float in [-0.36, 0.0, 0.36]:
			k.box(Vector3(x, top + 0.25, z), Vector3(0.20, 0.16, 0.10), STONE.lightened(0.08), 0.0, 0.0, false)
		# Wedge stones over the opening.
		for i in 5:
			var x := -0.24 + 0.12 * i
			k.box(Vector3(x, door + 0.05 + 0.02 * (2 - absi(i - 2)), z * 1.075), Vector3(0.10, 0.14, 0.05), STONE.lightened(0.16 if i % 2 == 0 else 0.06), 0.0, 0.0, false)
	if kind == 3:
		for x: float in [-1.0, 1.0]:
			var save := k.base
			k.base = k.base * Transform3D(Basis(Vector3.UP, x * open * 1.5), Vector3(x * 0.33, 0, 0.0))
			k.stuff = BOARDS
			k.box(Vector3(-x * 0.165, door * 0.5, 0), Vector3(0.32, door, 0.07), WOOD)
			k.stuff = PLAIN
			for t: float in [0.18, 0.50, 0.82]:
				k.box(Vector3(-x * 0.165, door * t, 0), Vector3(0.325, 0.05, 0.10), METAL.darkened(0.35), 0.0, 0.0, true)
			k.rod(Vector3(-x * 0.28, door * 0.42, 0.045), Vector3(-x * 0.28, door * 0.42, 0.07), 0.035, Color(0.85, 0.70, 0.35), 6)
			k.base = save
	else:
		# The plate of the sluice in its frame, with a screw that lifts it.
		var up_by := open * 0.75
		k.box(Vector3(0, 0.40 + up_by, 0), Vector3(0.68, 0.80, 0.07), METAL.darkened(0.15))
		for i in 4:
			k.box(Vector3(0, 0.10 + 0.20 * i + up_by, 0), Vector3(0.68, 0.035, 0.11), METAL.darkened(0.5), 0.0, 0.0, true)
		k.rod(Vector3(0, 0.80 + up_by, 0), Vector3(0, top + 0.55 + up_by * 0.3, 0), 0.03, METAL, 6)
		k.rod(Vector3(0, top + 0.42, -0.02), Vector3(0, top + 0.47, 0.0), 0.16, WOOD, 8)
	k.base = keep


# A straight piece of the side of a wall from a to b, with a walk on its top.
static func _course(k: Kit, a: Vector3, b: Vector3, y: float, h: int, c: Color) -> void:
	var up := Vector3(0, y, 0)
	var way := b - a
	var long := way.length()
	var out := Vector3(way.z, 0, -way.x).normalized()
	if out.dot((a + b) * 0.5) < 0.0 and long > 0.3:
		out = -out
	k.stuff = LEVELS
	var foot := Vector3(0, -0.4, 0)
	k.tri(a + foot, a + up, b + up, out, STONE)
	k.tri(a + foot, b + up, b + foot, out, STONE)
	k.stuff = PLAIN
	var turn := atan2(out.x, out.z)
	var mid := (a + b) * 0.5
	k.box(mid + up + out * 0.0 + Vector3(0, -0.20, 0), Vector3(long, 0.09, 0.03), c, turn, 0.0, false)
	k.box(mid + up - out * 0.035 + Vector3(0, 0.04, 0), Vector3(long, 0.12, 0.13), STONE.lightened(0.04), turn, 0.0, false)
	for i in maxi(1, roundi(long / 0.42)):
		var n := maxi(1, roundi(long / 0.42))
		k.box(a + way * ((i + 0.5) / n) + up - out * 0.035 + Vector3(0, 0.17, 0), Vector3(0.21, 0.16, 0.13), STONE.lightened(0.10), turn, 0.0, false)


# Poles, floors of boards and a ladder around a structure that is not finished.
static func scaffold(cells: int, h: int) -> ArrayMesh:
	var key := "scaffold%d|%d" % [cells, h]
	if _cache.has(key):
		return _cache[key]
	var k := Kit.new()
	var big := cells > 3
	var r := 1.30 if cells > 4 else (0.78 if big else 0.50)
	var n := 6 if big else 4
	var top := h * LH + 0.25
	var turn := (PI / 6.0 if cells > 4 else 0.0) if big else PI / 4.0
	var pole := Color(0.72, 0.55, 0.34)
	for i in n:
		var a := turn + TAU * i / n
		var b := turn + TAU * (i + 1) / n
		var u := Vector3(sin(a), 0, cos(a)) * r
		var w := Vector3(sin(b), 0, cos(b)) * r
		k.rod(u, u + Vector3(0, top + 0.12 * (i % 2), 0), 0.032, pole, 4, -1.0, false)
		for l in h:
			var lift := Vector3(0, (l + 1) * LH - 0.10, 0)
			k.rod(u + lift, w + lift, 0.022, pole.darkened(0.12), 3, -1.0, false)
			if (i + l) % 3 == 0 and big and l < h - 1 or big and i == 1:
				# A floor of two boards on the poles.
				var mid := (u + w) * 0.5
				var f := (a + b) * 0.5
				k.box(mid + lift + Vector3(0, 0.03, 0) - Vector3(sin(f), 0, cos(f)) * 0.08, Vector3(u.distance_to(w) * 0.98, 0.03, 0.24), PLANK.lightened(0.08 * (l % 2)), f, 0.0, true)
		if i % 2 == 0:
			k.rod(u, w + Vector3(0, LH * 0.9, 0), 0.02, pole.darkened(0.2), 3, -1.0, false)
	if cells > 4:
		for x: float in [-0.12, 0.12]:
			k.rod(Vector3(x + 0.3, 0, r * 0.86), Vector3(x + 0.3, top * 0.75, r * 0.80), 0.02, WOOD, 4, -1.0, false)
		for i in int(top * 0.75 / 0.16):
			var t := (i + 0.5) * 0.16 / (top * 0.75)
			k.rod(Vector3(0.18, t * top * 0.75, r * lerpf(0.86, 0.80, t)), Vector3(0.42, t * top * 0.75, r * lerpf(0.86, 0.80, t)), 0.014, WOOD, 3, -1.0, false)
		# Material that waits.
		for i in 3:
			k.box(Vector3(-1.32 + 0.05 * i, 0.09 + 0.17 * (i / 2), -0.12 + 0.24 * (i % 2)), Vector3(0.24, 0.17, 0.20), STONE.lightened(0.05 * i), 0.2 * i, 0.0, false)
			k.box(Vector3(1.30, 0.04 + 0.05 * i, 0), Vector3(0.16, 0.04, 0.50), PLANK.lightened(0.06 * i), 0.08 * i, 0.0, false)
	var m := k.done()
	_cache[key] = m
	return m


# A glider: two wings of cloth over ribs, a tail, a bar to hang from. It flies along +X.
static func _glider(k: Kit, p: Vector3, c: Color, s: float) -> void:
	var keep := k.base
	k.stuff = PLAIN
	k.base = keep * Transform3D(Basis.IDENTITY.scaled(Vector3(s, s, s)), p)
	var cloth := Color(0.95, 0.92, 0.83)
	var nose := Vector3(0.62, 0.05, 0)
	for z: float in [-1.0, 1.0]:
		# Points along the front and the back edge of a wing, from the middle to the tip.
		var front := [nose, Vector3(0.36, 0.17, z * 0.48), Vector3(0.06, 0.24, z * 0.92), Vector3(-0.26, 0.24, z * 1.32)]
		var back := [Vector3(-0.42, 0.05, 0), Vector3(-0.30, 0.12, z * 0.42), Vector3(-0.38, 0.20, z * 0.86), Vector3(-0.42, 0.22, z * 1.34)]
		for i in 3:
			var col: Color = cloth if i != 1 else c
			var m: Vector3 = (front[i] + back[i + 1]) * 0.5 + Vector3(0, 0.06, 0)
			for f: float in [1.0, -1.0]:
				var shade: Color = col if f > 0 else col.darkened(0.25)
				for q: Array in [[front[i], front[i + 1]], [front[i + 1], back[i + 1]], [back[i + 1], back[i]], [back[i], front[i]]]:
					var n := ((q[0] - m) as Vector3).cross(q[1] - m).normalized()
					if n.y * f < 0.0:
						n = -n
					k.tri(m, q[0], q[1], n, shade)
			k.rod(front[i], front[i + 1], 0.022, WOOD, 4, -1.0, false)
			k.rod(front[i + 1], back[i + 1], 0.012, WOOD, 3, -1.0, false)
		k.rod(Vector3(0.05, 0.06, 0), Vector3(0.05, -0.34, z * 0.16), 0.016, WOOD, 4, -1.0, false)
		k.rod(Vector3(0.05, -0.30, z * 0.14), front[2], 0.007, HOLE, 3, -1.0, false)
		k.sheet(Vector3(-0.92, 0.06, 0), Vector3(-0.78, 0.07, 0), Vector3(-0.92, 0.11, z * 0.30), Vector3(-1.02, 0.11, z * 0.30), c)
	k.rod(Vector3(0.05, -0.34, -0.17), Vector3(0.05, -0.34, 0.17), 0.018, WOOD, 4)
	k.rod(Vector3(0.64, 0.05, 0), Vector3(-0.98, 0.06, 0), 0.028, WOOD, 5, 0.016)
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
# A tube of a barracks through a row of points, with a ring at each bend.
static func tube(v: PackedVector3Array) -> ArrayMesh:
	var k := Kit.new()
	for i in range(1, v.size()):
		k.rod(v[i - 1], v[i], 0.16, METAL, 10)
		if i < v.size() - 1:
			k.ball(v[i], 0.19, DARK, 1.0, 10, 6)
	return k.done()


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
				k.ball(Vector3(sin(a) * 0.23, 0.27 + 0.05 * (i % 3), cos(a) * 0.21), 0.085, Color(1.0, 0.20, 0.26), 1.0, 4)
		"lump":
			_crown(k, Vector3.ZERO, 0.5, Color.WHITE, 9)
		"food":
			k.loft([[Vector3.ZERO, 0.15, 0.15, WOOD.darkened(0.1)], [Vector3(0, 0.16, 0), 0.22, 0.22, PLANK]], 9)
			k.loft([[Vector3(0, 0.15, 0), 0.235, 0.235, WOOD], [Vector3(0, 0.19, 0), 0.235, 0.235, WOOD]], 9, 0.0, false)
			for i in 7:
				var a := TAU * i / 6.0
				var o := Vector3(sin(a), 0, cos(a)) * (0.12 if i < 6 else 0.0)
				k.ball(o + Vector3(0, 0.20 if i < 6 else 0.27, 0), 0.075, [Color(0.90, 0.24, 0.20), Color(0.94, 0.62, 0.22), Color(0.90, 0.24, 0.20)][i % 3], 1.0, 6, 4)
		"timber":
			for i in 6:
				var row := 0 if i < 3 else (1 if i < 5 else 2)
				var j := i if i < 3 else (i - 3 if i < 5 else 0)
				var p := Vector3(0, 0.075 + 0.13 * row, -0.16 + 0.16 * j + 0.08 * row)
				k.rod(p + Vector3(-0.32, 0, 0), p + Vector3(0.32, 0, 0), 0.075, WOOD.darkened(0.12 * (i % 2)), 7)
				for s: float in [-1.0, 1.0]:
					k.rod(p + Vector3(s * 0.32, 0, 0), p + Vector3(s * 0.326, 0, 0), 0.058, Color(0.86, 0.70, 0.46), 7)
			for x: float in [-0.18, 0.18]:
				k.box(Vector3(x, 0.20, 0), Vector3(0.03, 0.42, 0.30), Color(0.80, 0.70, 0.48))
		"stone":
			for j in 5:
				var p := Vector3(-0.18 + 0.19 * (j % 3), 0.09 + 0.18 * (j / 3), -0.08 + 0.17 * (j % 2))
				k.box(p, Vector3(0.21, 0.17, 0.20), STONE.lightened(0.08 * (j % 3)), 0.35 * j, 0.0, true, 0.88)
		"metal":
			for j in 6:
				var row := j / 3
				k.box(Vector3(-0.15 + 0.15 * (j % 3), 0.05 + 0.10 * row, 0), Vector3(0.12, 0.09, 0.34), Color(0.78, 0.55, 0.36).lightened(0.10 * (j % 3)), 0.0 if row == 0 else PI * 0.5, 0.0, true, 0.75)
			k.ball(Vector3(0.26, 0.06, 0.20), 0.09, Color(0.66, 0.44, 0.30), 0.8, 6, 3)
			k.ball(Vector3(-0.26, 0.05, -0.18), 0.08, Color(0.72, 0.48, 0.32), 0.8, 6, 3)
		"crystal":
			_cluster(k, Vector3.ZERO, Vector3.UP, 0.62, 0.10, 0, 1, 0.0)
			for j in 3:
				var a := TAU * j / 3.0
				var o := Vector3(sin(a), 0, cos(a))
				_cluster(k, o * 0.16, Vector3.UP + o * 0.7, 0.36, 0.065, 1 + j % 2, 1, a)
		"shards":
			# What is left of a time tower: its spire in pieces, and the clusters of its foot.
			for j in 3:
				var a := TAU * j / 3.0 + 0.5
				var o := Vector3(sin(a), 0, cos(a))
				_shard(k, o * 0.5 + Vector3(0, 0.25, 0), o + Vector3(0, 0.10, 0), 1.4, 0.34, j, true)
				_shard(k, o * 0.5 + Vector3(0, 0.25, 0), -o, 0.34, 0.27, j, true)
				_cluster(k, o.rotated(Vector3.UP, 1.0) * 1.1, Vector3.UP + o * 0.4, 0.95 - 0.15 * j, 0.20, j + 1, 1, a)
		"ruin":
			# Broken walls, beams and stones.
			var r := RandomNumberGenerator.new()
			r.seed = 3
			k.stuff = STONEWORK
			for j in 3:
				var a := 0.4 + j * 2.1
				var p := Vector3(sin(a) * 0.30, 0.0, cos(a) * 0.30)
				k.box(p + Vector3(0, 0.14 + 0.07 * j, 0), Vector3(0.34, 0.34 + 0.14 * j, 0.13), STONE.darkened(0.15 + 0.05 * j), a, 0.0, false)
				k.box(p + Vector3(cos(a) * 0.09, 0.36 + 0.14 * j, -sin(a) * 0.09), Vector3(0.15, 0.16, 0.13), STONE.darkened(0.2), a, 0.0, false)
			k.stuff = PLAIN
			for j in 11:
				var p := Vector3(r.randf_range(-0.42, 0.42), 0.05, r.randf_range(-0.42, 0.42))
				k.box(p, Vector3(r.randf_range(0.10, 0.24), r.randf_range(0.10, 0.20), r.randf_range(0.10, 0.22)), STONE.darkened(r.randf_range(0.0, 0.4)), r.randf() * 3.0, r.randf_range(-0.4, 0.4), true, 0.8)
			k.rod(Vector3(-0.42, 0.03, -0.20), Vector3(0.22, 0.42, 0.10), 0.040, WOOD.darkened(0.4), 5)
			k.rod(Vector3(0.36, 0.02, -0.34), Vector3(-0.10, 0.26, 0.28), 0.034, WOOD.darkened(0.5), 5)
		"charge":
			var red := Color(0.80, 0.18, 0.12)
			for i in 3:
				var a := TAU * i / 3.0
				var p := Vector3(sin(a) * 0.095, 0.02, cos(a) * 0.095)
				k.post(p, 0.085, 0.085, 0.34, red.darkened(0.08 * i), 8)
			for y: float in [0.09, 0.26]:
				k.post(Vector3(0, y, 0), 0.185, 0.185, 0.035, HOLE, 9)
			k.box(Vector3(0, 0.40, 0), Vector3(0.14, 0.07, 0.14), METAL, 0.4)
			k.rod(Vector3(0, 0.43, 0), Vector3(0.06, 0.55, 0.03), 0.012, Color(0.85, 0.80, 0.65), 4)
			k.ball(Vector3(0.06, 0.56, 0.03), 0.035, Color(1.0, 0.75, 0.25, 0.5), 1.0, 5, 3)
		"shot0":
			var p := Vector3(0, 0, -0.60)
			for i in 8:
				var q := p + Vector3(0, 0.10 * cos(i * 1.4), 0.15)
				k.rod(p, q, 0.028 - 0.0025 * i, Color(0.48, 0.28, 0.13), 4, 0.0255 - 0.0025 * i, false)
				p = q
			k.ball(p, 0.05, Color(1.0, 0.95, 0.80, 0.5), 1.0, 5, 3)
		"shot1":
			k.ball(Vector3.ZERO, 0.13, Color(1.0, 0.78, 1.0, 0.5), 1.0, 8)
			for i in 3:
				var a := TAU * i / 3.0
				var o := Vector3(sin(a), cos(a), 0) * 0.10
				k.rod(o * 0.8 + Vector3(0, 0, -0.02), o * 0.4 + Vector3(0, 0, -0.60), 0.07, Color(1.0, 0.35, 1.0, 0.5), 5, 0.0)
		"shot2":
			k.rod(Vector3(0, 0, -0.34), Vector3(0, 0, 0.26), 0.016, PLANK, 4)
			k.rod(Vector3(0, 0, 0.24), Vector3(0, 0, 0.38), 0.042, METAL, 4, 0.0)
			for i in 3:
				var a := TAU * i / 3.0
				var o := Vector3(sin(a), cos(a), 0) * 0.06
				k.sheet(Vector3(0, 0, -0.34), o + Vector3(0, 0, -0.40), o + Vector3(0, 0, -0.26), Vector3(0, 0, -0.18), Color(0.95, 0.95, 0.92))
		# What only the pictures of the research tree show.
		"earth":
			k.box(Vector3(0, 1.0, -1.1), Vector3(2.9, 2.0, 0.3), Color(0.42, 0.29, 0.18))
			k.box(Vector3(0, -0.12, 0.1), Vector3(2.9, 0.24, 2.5), Color(0.36, 0.25, 0.16))
			for s: float in [-1.0, 1.0]:
				k.box(Vector3(s * 1.3, 1.0, 0.0), Vector3(0.3, 2.0, 2.3), Color(0.46, 0.32, 0.20))
			k.box(Vector3(0, 2.05, -0.75), Vector3(2.9, 0.22, 1.0), Color(0.36, 0.58, 0.22))
		"water":
			k.post(Vector3(0, 0, 0), 1.0, 1.0, 0.08, Color(0.20, 0.55, 0.85), 12)
			k.post(Vector3(0, 0.08, 0), 0.80, 0.80, 0.01, Color(0.45, 0.75, 0.98), 12)
		"mound":
			k.post(Vector3(0, -0.04, 0), 0.55, 0.30, 0.14, Color(0.40, 0.27, 0.17), 9)
		"seed":
			k.post(Vector3(0, -0.04, 0), 0.50, 0.30, 0.14, Color(0.40, 0.27, 0.17), 9)
			k.rod(Vector3(0, 0.05, 0), Vector3(0, 0.62, 0), 0.05, Color(0.45, 0.72, 0.28), 6)
			for s: float in [-1.0, 1.0]:
				k.base = Transform3D(Basis(Vector3(0, 0, 1), -s * 0.9), Vector3(0, 0.55, 0))
				k.ball(Vector3(0, 0.26, 0), 0.13, Color(0.50, 0.80, 0.30), 2.0, 8)
			k.base = Transform3D.IDENTITY
		"apples":
			for i in 9:
				var a := i * 2.4
				k.ball(Vector3(sin(a) * 0.36, 0.62 + 0.06 * (i % 7), 0.10 + absf(cos(a)) * 0.34), 0.075, Color(0.90, 0.16, 0.12), 1.0, 7)
		"fire":
			for i in 5:
				var a := TAU * i / 5.0
				var d := Vector3(sin(a), 0, cos(a)) * (0.18 if i > 0 else 0.0)
				k.post(d, 0.17, 0.0, 0.42 + 0.10 * (i % 3), Color(1.0, 0.42, 0.10, 0.5), 6)
				k.post(d + Vector3(0, 0, 0.10), 0.09, 0.0, 0.28, Color(1.0, 0.85, 0.30, 0.5), 6)
		"eye":
			k.base = Transform3D(Basis(Vector3.RIGHT, 0.95), Vector3.ZERO)
			_eye(k, 1.0, Color(0.30, 0.62, 0.95))
			k.base = Transform3D.IDENTITY
		"ring":
			for i in 40:
				var a := TAU * i / 40
				var b := TAU * (i + 1) / 40
				var w := Color(1, 1, 1, 0.5)
				k.quad(Vector3(sin(a), 0, cos(a)) * 1.0, Vector3(sin(a), 0, cos(a)) * 0.84, Vector3(sin(b), 0, cos(b)) * 0.84, Vector3(sin(b), 0, cos(b)) * 1.0, w)
		"portal":
			# A gate of stones that hover around a whirl of light.
			for i in 12:
				var a := TAU * i / 12.0
				k.limb = HOVERS
				k.pivot = Vector2(i * 1.3, 0)
				var keep := k.base
				k.base = Transform3D(Basis(Vector3(0, 0, 1), -a), Vector3(sin(a) * 1.02, 1.15 + cos(a) * 1.02, 0))
				k.box(Vector3.ZERO, Vector3(0.40, 0.20, 0.24), Color(0.36, 0.36, 0.44).lightened(0.06 * (i % 3)), 0.0, 0.0, true, 1.12)
				if i % 2 == 0:
					k.box(Vector3(0, 0, 0.125), Vector3(0.12, 0.08, 0.02), Color(GLOW, 0.5))
					k.box(Vector3(0, 0, -0.125), Vector3(0.12, 0.08, 0.02), Color(GLOW, 0.5))
				k.base = keep
			k.limb = STILL
			k.pivot = Vector2.ZERO
			for i in 18:
				for j in 5:
					var f := func(u: int, v: int) -> Vector3:
						var a := TAU * u / 18.0 + v * 0.42
						var d := v / 5.0 * 0.90
						return Vector3(sin(a) * d, 1.15 + cos(a) * d, 0.30 * (v / 5.0 - 1.0) * 0.5)
					var hue := Color(0.20, 0.50, 0.95, 0.5).lerp(Color(0.80, 1.0, 1.0, 0.5), (1.0 - j / 5.0) * 0.6 + (0.4 if (i + j) % 3 == 0 else 0.0))
					hue.a = 0.5
					k.sheet(f.call(i, j), f.call(i, j + 1), f.call(i + 1, j + 1), f.call(i + 1, j), hue)
		"worm":
			# The time worm rises from the ground, with rings, fins and an open mouth.
			k.limb = WRIGGLES
			var rings := []
			for i in 15:
				var t := i / 14.0
				var a := t * 3.3
				var mid := Vector3(0, sin(a) * 1.35 - 0.25 + 0.55 * t * t, -1.9 + 3.9 * t)
				var rad := (0.20 + 0.46 * sin(minf(1.0, t * 1.25) * PI * 0.62)) * (1.06 if i % 2 == 0 else 0.92)
				var hue := Color(0.22, 0.52, 0.78).lerp(Color(0.66, 0.30, 0.86), t).lightened(0.16 if i % 2 == 0 else 0.0)
				rings.append([Vector3(0, mid.z, -mid.y), rad, rad * 0.95, hue])
			var keep := k.base
			k.base = Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO)
			k.loft(rings, 11, 0.0, false)
			k.base = keep
			for i in range(1, 14):
				var m := Vector3(0, -rings[i][0].z, rings[i][0].y)
				var rad: float = rings[i][1]
				k.rod(m + Vector3(0, rad * 0.8, 0), m + Vector3(0, rad * 1.0 + 0.30, -0.18), 0.09, Color(GLOW, 0.5), 4, 0.0, false)
			var head := Vector3(0, -rings[14][0].z, rings[14][0].y)
			var wide: float = rings[14][1]
			k.rod(head, head + Vector3(0, -0.02, 0.30), wide * 0.98, Color(0.66, 0.30, 0.86), 11, wide * 1.15, false)
			k.rod(head + Vector3(0, -0.01, 0.20), head + Vector3(0, -0.02, 0.28), wide * 0.9, Color(0.20, 0.04, 0.16), 11, wide * 0.98)
			for i in 11:
				var a := TAU * i / 11.0
				var o := Vector3(sin(a), cos(a), 0) * wide
				k.rod(head + o * 1.05 + Vector3(0, -0.02, 0.28), head + o * 0.72 + Vector3(0, -0.02, 0.62), 0.07, Color(0.96, 0.94, 0.86), 4, 0.0, false)
			for s: float in [-1.0, 1.0]:
				k.ball(head + Vector3(s * wide * 0.82, wide * 0.62, 0.04), 0.13, Color(1.0, 0.92, 0.35, 0.5), 1.0, 7, 4)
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
