# The window of the research (§11.3): the tree of all items. The combining center stands in the middle;
# a line leads from each item to the items that need it. Every item shows a picture of what it brings.
extends Control

const R := preload("res://scripts/rules.gd")
const Art := preload("res://scripts/art.gd")
const Look := preload("res://scripts/look.gd")

const WIDE := 156.0     # an item
const TALL := 44.0
const GAP := 18.0       # between two columns
const STEP := 48.0      # between two rows
const ROOT := Vector2(140, 164)
const ROWS := 14
const PIC := 96         # the size of a picture in pixels
const ACROSS := 8       # pictures in a row of the sheet

# Side (-1 left, 1 right), column from the middle, row.
const PLACE := {
	R.T.GRANARY: [-1, 0, 1.5], R.T.STANDARD: [-1, 1, 1.5], R.T.INTENSIVE: [-1, 2, 0], R.T.PERMACULTURE: [-1, 2, 1], R.T.IRRIGATED: [-1, 2, 2], R.T.SEED: [-1, 2, 3],
	R.T.MILL: [-1, 0, 6], R.T.PLANTING: [-1, 1, 5], R.T.FERTILIZATION: [-1, 2, 4], R.T.TREE_IRRIGATION: [-1, 2, 5], R.T.ORCHARD: [-1, 2, 6], R.T.CLONES: [-1, 3, 6], R.T.SLASH: [-1, 1, 7],
	R.T.QUARRY: [-1, 0, 8], R.T.MINE: [-1, 0, 9.5], R.T.FASTER: [-1, 1, 9], R.T.PROSPECTING: [-1, 1, 10], R.T.SUBTERRANEAN: [-1, 0, 11], R.T.SLUICE: [-1, 0, 12], R.T.PUMP: [-1, 0, 13], R.T.WOOD_PUMP: [-1, 1, 13],
	R.T.TOWER: [1, 0, 1], R.T.WALL: [1, 1, 0], R.T.GATE: [1, 1, 1], R.T.LAUNCHPAD: [1, 1, 2], R.T.MELEE: [1, 0, 3], R.T.MAGIC: [1, 0, 4], R.T.RANGED: [1, 0, 5], R.T.TUBES: [1, 0, 6], R.T.HOSPITAL: [1, 0, 7],
	R.T.TIME_TOWER: [1, 0, 8], R.T.INTELLIGENCE: [1, 0, 9],
	R.T.CLOAKING: [1, 0, 10], R.T.PHASING: [1, 1, 10], R.T.STASIS: [1, 2, 10], R.T.WARP: [1, 3, 10], R.T.SHAPED: [1, 0, 11], R.T.SABOTAGE: [1, 0, 12], R.T.MARKET: [1, 0, 13], R.T.BLACK: [1, 1, 12.5],
}
# Side, first row, rows, heading, row of the heading, colour, branch whose research places it shows or -1.
const GROUPS := [
	[-1, 0, 4, "Farming", 0, Color(0.85, 0.70, 0.25), 1], [-1, 4, 4, "Forestry", 4, Color(0.35, 0.70, 0.30), 2], [-1, 8, 6, "Ground and water", 8, Color(0.35, 0.55, 0.80), 3],
	[1, 0, 8, "Defence and army", 0, Color(0.80, 0.35, 0.30), -1], [1, 8, 2, "Time and sight", 8, Color(0.35, 0.75, 0.75), -1], [1, 10, 4, "Spies and trade", 11, Color(0.65, 0.45, 0.85), -1],
]
# What the picture of an item shows: [what, place, size, turn]. A number is a structure, [kind, soldiers] a figure.
const SHOW := {
	R.T.COMBINING: [[R.K.COMBINING, Vector3.ZERO, 1.0, 0.0]], R.T.GRANARY: [[R.K.GRANARY, Vector3.ZERO, 1.0, 0.0]], R.T.MILL: [[R.K.MILL, Vector3.ZERO, 1.0, 0.0]],
	R.T.QUARRY: [[R.K.QUARRY, Vector3.ZERO, 1.0, 0.0]], R.T.MINE: [[R.K.MINE, Vector3.ZERO, 1.0, 0.0]], R.T.TOWER: [[R.K.TOWER, Vector3.ZERO, 1.0, 0.0]],
	R.T.WALL: [[R.K.WALL, Vector3(-1, 0, 0), 1.0, 0.0], [R.K.WALL, Vector3.ZERO, 1.0, 0.0], [R.K.WALL, Vector3(1, 0, 0), 1.0, 0.0]], R.T.GATE: [[R.K.GATE, Vector3.ZERO, 1.0, 0.0]],
	R.T.MELEE: [[R.K.MELEE, Vector3.ZERO, 1.0, 0.0]], R.T.MAGIC: [[R.K.MAGIC, Vector3.ZERO, 1.0, 0.0]], R.T.RANGED: [[R.K.RANGED, Vector3.ZERO, 1.0, 0.0]],
	R.T.HOSPITAL: [[R.K.HOSPITAL, Vector3.ZERO, 1.0, 0.0]], R.T.MARKET: [[R.K.MARKET, Vector3.ZERO, 1.0, 0.0]], R.T.SLUICE: [[R.K.SLUICE, Vector3.ZERO, 1.0, 0.0]],
	R.T.PUMP: [[R.K.PUMP, Vector3.ZERO, 1.0, 0.0]], R.T.TIME_TOWER: [[R.K.TIME_TOWER, Vector3.ZERO, 1.0, 0.0]], R.T.LAUNCHPAD: [["pad", Vector3.ZERO, 1.0, 0.0]],
	R.T.SUBTERRANEAN: [["earth", Vector3(0, 0, 0), 1.0, 0.0], [R.K.MELEE, Vector3(0, 0.05, 0.2), 0.8, 0.0]],
	R.T.INTELLIGENCE: [["eye", Vector3.ZERO, 1.0, 0.0]],
	R.T.STANDARD: [["food", Vector3.ZERO, 1.0, 0.0]], R.T.INTENSIVE: [["food", Vector3(-0.3, 0, 0.1), 1.0, 0.0], ["food", Vector3(0.3, 0, 0.2), 1.0, 1.0], ["food", Vector3(0, 0, -0.4), 1.0, 2.0]],
	R.T.PERMACULTURE: [["bush", Vector3(-0.2, 0, -0.2), 1.4, 0.0], ["food", Vector3(0.2, 0, 0.3), 0.8, 0.0]], R.T.IRRIGATED: [["water", Vector3.ZERO, 0.75, 0.0], ["food", Vector3(0, 0.08, 0), 1.0, 0.0]],
	R.T.SEED: [["seed", Vector3.ZERO, 1.0, 0.0]],
	R.T.PLANTING: [["leaf", Vector3.ZERO, 0.6, 0.0], ["mound", Vector3.ZERO, 0.6, 0.0]], R.T.FERTILIZATION: [["leaf", Vector3.ZERO, 1.3, 0.0], ["mound", Vector3.ZERO, 1.0, 0.0]],
	R.T.TREE_IRRIGATION: [["water", Vector3.ZERO, 0.7, 0.0], ["leaf", Vector3.ZERO, 1.0, 0.0]], R.T.ORCHARD: [["leaf", Vector3.ZERO, 1.0, 0.0], ["apples", Vector3.ZERO, 1.0, 0.0]],
	R.T.CLONES: [["needle", Vector3(-0.38, 0, 0), 1.0, 0.0], ["needle", Vector3(0.38, 0, 0), 1.0, 0.0]], R.T.SLASH: [["needle", Vector3(0, 0, -0.1), 1.0, 0.0], ["fire", Vector3(0, 0, 0.25), 1.0, 0.0]],
	R.T.FASTER: [[[0, 0], Vector3.ZERO, 1.0, 0.5], ["metal", Vector3(0.45, 0, 0.1), 0.8, 0.0]], R.T.PROSPECTING: [["metal", Vector3(-0.3, 0, 0.1), 1.0, 0.0], ["crystal", Vector3(0.35, 0, 0), 1.0, 0.0]],
	R.T.WOOD_PUMP: [[R.K.PUMP, Vector3(-0.3, 0, 0), 1.0, 0.0], ["timber", Vector3(0.7, 0, 0.3), 1.2, 0.6]],
	R.T.CLOAKING: [["veiled", Vector3.ZERO, 1.0, 0.4]], R.T.PHASING: [[R.K.WALL, Vector3(-0.5, 0, -0.1), 0.8, 0.0], [R.K.WALL, Vector3(0.3, 0, -0.1), 0.8, 0.0], [[2, 1], Vector3(0, 0, 0.35), 1.2, 0.2]],
	R.T.STASIS: [["charge", Vector3(-0.2, 0, 0.1), 1.0, 0.0], ["crystal", Vector3(0.3, 0, -0.1), 0.9, 0.0]], R.T.WARP: [["portal", Vector3.ZERO, 1.0, 0.3]], R.T.SHAPED: [["charge", Vector3.ZERO, 1.0, 0.0]],
	R.T.SABOTAGE: [[[2, 1], Vector3(-0.2, 0, 0), 1.0, 0.4], ["fire", Vector3(0.35, 0, 0.1), 0.8, 0.0]],
	R.T.BLACK: [[[2, 1], Vector3(-0.3, 0, 0), 1.0, 0.4], ["stone", Vector3(0.3, 0, 0.1), 0.7, 0.0], ["food", Vector3(0.1, 0, 0.45), 0.6, 0.0]],
	R.T.TUBES: [[R.K.MELEE, Vector3(-1.3, 0, 0.8), 1.0, 0.0], [R.K.MAGIC, Vector3(0, 0, -1.2), 1.0, 0.0], [R.K.RANGED, Vector3(1.3, 0, 0.8), 1.0, 0.0]],
}

static var _sheet: Texture2D   # all pictures, made once

var game: Node
var hud: Node
var nodes := {}                # item: {b: button, pic: picture, bar: progress}
var places := {}               # branch: label
var note := Label.new()
var who := Label.new()
# Without such a structure no item of the branch is researched: each one gives a place for one item.
const HOUSES := {1: "a granary", 2: "a lumber mill", 3: "a quarry or a mine"}

var over := -1                 # the item under the mouse


func _init(g: Node, h: Node) -> void:
	game = g
	hud = h
	custom_minimum_size = Vector2(ROOT.x + 2.0 * (GAP + 4.0 * WIDE + 3.0 * GAP), ROWS * STEP)


func _ready() -> void:
	for i in game.techs.size():
		_item(i)
	for x: Array in GROUPS:
		var l := Look.label(x[3], 17, Color(x[5]).lightened(0.45))
		_heading(l, x[0], x[4] * STEP + 2.0)
		if x[6] >= 0:
			places[x[6]] = Look.label("", 14, Look.DIM)
			_heading(places[x[6]], x[0], x[4] * STEP + 24.0)
	var low := size_of().get_center().y + ROOT.y * 0.5
	for l: Label in [who, Look.label("Structures, spies:", 14, Look.DIM), Look.label("", 14, Look.DIM)]:
		l.position = Vector2(size_of().get_center().x - ROOT.x * 0.5, low + 6.0)
		l.size.x = ROOT.x
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		add_child(l)
		low += 19.0
		places[0] = l
	who.add_theme_font_size_override("font_size", 14)
	who.add_theme_color_override("font_color", Look.GOLD)
	if _sheet == null:
		_paint()
	else:
		_hang()
	mark()


func size_of() -> Rect2:
	return Rect2(Vector2.ZERO, custom_minimum_size)


func _heading(l: Label, side: int, y: float) -> void:
	l.position = Vector2(8.0 if side < 0 else custom_minimum_size.x - 178.0, y)
	l.size.x = 170.0
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT if side < 0 else HORIZONTAL_ALIGNMENT_RIGHT
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(l)


# The rectangle of an item. An item without a place in the table is a mistake that the run `interface` finds.
func rect(i: int) -> Rect2:
	var mid := size_of().get_center()
	if i == R.T.COMBINING:
		return Rect2(mid - ROOT * 0.5, ROOT)
	var p: Array = PLACE[i]
	var x: float = ROOT.x * 0.5 + GAP + p[1] * (WIDE + GAP)
	return Rect2(mid.x + x if p[0] > 0 else mid.x - x - WIDE, p[2] * STEP + 2.0, WIDE, TALL)


func _item(i: int) -> void:
	var at := rect(i)
	var root := i == R.T.COMBINING
	var b := Look.button(game.techs[i][0], hud._tech.bind(i), "", 16 if root else 14)
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	b.add_theme_constant_override("line_spacing", -4)
	b.alignment = HORIZONTAL_ALIGNMENT_CENTER if root else HORIZONTAL_ALIGNMENT_LEFT
	b.clip_text = true
	b.mouse_entered.connect(_point.bind(i))
	b.mouse_exited.connect(func() -> void: if over == i: _point(-1))
	add_child(b)
	var pic := TextureRect.new()
	pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	pic.position = Vector2(12, 4) if root else Vector2(2, 1)
	pic.size = Vector2(ROOT.x - 24, ROOT.x - 24) if root else Vector2(TALL - 2, TALL - 2)
	b.add_child(pic)
	var bar := ColorRect.new()
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar.color = Look.GOLD
	bar.position = Vector2(2, at.size.y - 4)
	bar.size = Vector2(0, 3)
	b.add_child(bar)
	nodes[i] = {b = b, pic = pic, bar = bar}


func _point(i: int) -> void:
	over = i
	_tell()
	queue_redraw()


# Everything that is missing before an item, the item included.
func missing(i: int, out := {}) -> Dictionary:
	if not game.has(i) and not out.has(i):
		out[i] = true
		for p: int in game.techs[i][5]:
			missing(p, out)
	return out


# How many items of a branch can be in work at once.
func room(branch: int) -> int:
	return game.me[37 + branch] if game.me.size() >= 44 else 0


func _tell() -> void:
	if over < 0:
		note.text = "A click starts an item, with everything it needs before it. A second click stops it and returns its cost.\nGreen: known.   Yellow: in work.   Blue: waits, with its number in the order.   White: can start now.   Grey: needs something else first."
		return
	var t: Array = game.techs[over]
	var need := []
	for p: int in t[5]:
		if not game.has(p):
			need.append(game.techs[p][0])
	if HOUSES.has(t[4]) and room(t[4]) == 0:
		need.append(HOUSES[t[4]])
	note.text = "%s: %s\n%s" % [t[0], t[1], "Known." if game.has(over) else "Cost: %s, %d s.%s" % [R.cost_text(t[2]), t[3], "   Needs first: " + ", ".join(need) + "." if not need.is_empty() else ""]]


func mark() -> void:
	var s: Dictionary = hud._tech_state()
	var work := [0, 0, 0, 0]
	for i: int in nodes:
		var t: Array = game.techs[i]
		var b: Button = nodes[i].b
		var words: String = t[0]
		var ready: bool = t[5].is_empty() or Array(t[5]).all(func(p: int) -> bool: return game.has(p))
		ready = ready and room(t[4]) > 0
		var ink := Look.INK
		var edge := Color(0.62, 0.72, 0.84)
		var ground := Color(0.16, 0.20, 0.27)
		var done := 0.0
		if game.has(i):
			ink = Look.GOOD
			edge = Color(0.30, 0.62, 0.38)
			ground = Color(0.09, 0.20, 0.14)
			words += "\u00a0√"
		elif s.now.has(i):
			ink = Look.GOLD
			edge = Look.GOLD
			ground = Color(0.25, 0.20, 0.09)
			words += "\u00a0%d\u00a0%%" % s.now[i]
			done = s.now[i] / 100.0
			work[t[4] % 4] += 1
		elif s.queue.has(i):
			ink = Color(0.65, 0.85, 1.0)
			edge = Color(0.40, 0.65, 0.95)
			ground = Color(0.10, 0.17, 0.28)
			words += "\u00a0(%d.)" % s.queue[i]
		elif not ready:
			ink = Color(0.60, 0.65, 0.72)
			edge = Color(0.26, 0.30, 0.36)
			ground = Color(0.10, 0.12, 0.15)
		nodes[i].pic.modulate = Color.WHITE if ready or game.has(i) else Color(0.74, 0.76, 0.80)
		nodes[i].bar.size.x = (b.size.x - 4.0) * done
		if b.text != words:
			b.text = words
		if b.get_meta("edge", Color.TRANSPARENT) != edge:
			b.set_meta("edge", edge)
			for x: String in ["normal", "hover", "pressed"]:
				var f := Look.flat(ground.lightened(0.0 if x == "normal" else 0.12), edge if x == "normal" else edge.lightened(0.35), 1, 4, 2)
				if i == R.T.COMBINING:
					f.content_margin_top = ROOT.x - 24.0
				else:
					f.content_margin_left = TALL + 3.0
				b.add_theme_stylebox_override(x, f)
			for x: String in ["font_color", "font_hover_color", "font_pressed_color"]:
				b.add_theme_color_override(x, ink)
			b.position = rect(i).position
			b.size = rect(i).size
	var me: PackedInt32Array = game.me
	if me.size() >= 44:
		var uni := (me[14] >> 31 & 1) == 1
		var stands := me[37] == 0
		who.text = "No research" if stands else "In the university" if uni else "In the city center"
		who.add_theme_color_override("font_color", Look.BAD if stands else Look.GOLD)
		for k: int in places:
			places[k].text = "%d of %d in work" % [work[k], room(k)] if room(k) > 0 or not HOUSES.has(k) else "needs " + HOUSES[k]
	_tell()
	queue_redraw()


func _draw() -> void:
	for x: Array in GROUPS:
		var wide := size_of().get_center().x - ROOT.x * 0.5 - GAP + 5.0
		var r := Rect2(0.0 if x[0] < 0 else custom_minimum_size.x - wide, x[1] * STEP, wide, x[2] * STEP - 1.0)
		draw_rect(r, Color(x[5], 0.09))
		draw_rect(Rect2(r.position + Vector2(0.0 if x[0] < 0 else r.size.x - 3.0, 0), Vector2(3, r.size.y)), Color(x[5], 0.8))
	var way := missing(over) if over >= 0 else {}
	# The bright lines come last, so that they lie over the others where lines share a way.
	for pass_ in 3:
		for i: int in nodes:
			for p: int in game.techs[i][5]:
				var rank := 2 if way.has(i) else 1 if game.has(p) else 0
				if rank == pass_:
					_line(rect(p), rect(i), [Color(0.33, 0.38, 0.45), Color(0.36, 0.68, 0.44), Look.GOLD][rank], 3.0 if rank == 2 else 2.0)


func _line(a: Rect2, b: Rect2, col: Color, thick: float) -> void:
	var right := b.position.x > a.position.x
	var from := Vector2(a.end.x if right else a.position.x, a.get_center().y)
	var to := Vector2(b.position.x if right else b.end.x, b.get_center().y)
	var x := to.x - (GAP * 0.5 if right else -GAP * 0.5)
	if absf(from.y - to.y) < 0.5:
		draw_line(from, to, col, thick)
	else:
		draw_polyline([from, Vector2(x, from.y), Vector2(x, to.y), to], col, thick)


# ---- the pictures ----

func _hang() -> void:
	for i: int in nodes:
		var a := AtlasTexture.new()
		a.atlas = _sheet
		a.region = Rect2(i % ACROSS * PIC, i / ACROSS * PIC, PIC, PIC)
		nodes[i].pic.texture = a


# Takes a picture of every model once, all in one small world of their own.
func _paint() -> void:
	var rows := ceili(game.techs.size() / float(ACROSS))
	var v := SubViewport.new()
	v.size = Vector2i(ACROSS, rows) * PIC
	v.own_world_3d = true
	v.transparent_bg = true
	v.msaa_3d = Viewport.MSAA_4X
	v.render_target_update_mode = SubViewport.UPDATE_ONCE
	var cam := Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = rows
	cam.rotation = Vector3(-0.62, 0, 0)
	# Far below the map: there no cut of a level view leaves out a part.
	var o := Vector3(0, -600, 0)
	cam.position = o + cam.basis.z * 20.0
	cam.near = 0.1
	cam.far = 60.0
	var env := Environment.new()
	env.background_mode = Environment.BG_CLEAR_COLOR
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.85, 0.90, 1.0)
	env.ambient_light_energy = 0.55
	cam.environment = env
	v.add_child(cam)
	var sun := DirectionalLight3D.new()
	sun.rotation = Vector3(deg_to_rad(-48), deg_to_rad(-35), 0)
	v.add_child(sun)
	for i in game.techs.size():
		var holder := Node3D.new()
		v.add_child(holder)
		var box := AABB()
		for x: Array in SHOW[i]:
			var m := _model(x[0])
			var n: Node3D
			var at := Transform3D(Basis(Vector3.UP, x[3]).scaled(Vector3.ONE * x[2]), x[1])
			if x[0] is Array or x[0] is String and x[0] == "veiled":
				n = _figure(m, x[0] is String)
			else:
				n = MeshInstance3D.new()
				Art.dress(n, m)
			n.transform = at
			holder.add_child(n)
			var part: AABB = at * m.get_aabb()
			box = part if box.size == Vector3.ZERO else box.merge(part)
		# The size of the models as the camera sees them.
		var flat: AABB = Transform3D(cam.basis.inverse(), Vector3.ZERO) * box
		var s := 0.94 / maxf(flat.size.x, flat.size.y)
		var mid: Vector3 = cam.basis * flat.get_center()
		var cell := Vector2(i % ACROSS + 0.5 - ACROSS * 0.5, rows * 0.5 - i / ACROSS - 0.5)
		holder.transform = Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * s), o + cam.basis.x * cell.x + cam.basis.y * cell.y - mid * s)
	add_child(v)
	for i in 2:
		await RenderingServer.frame_post_draw
	if not is_instance_valid(v) or not is_inside_tree():
		return
	var image := v.get_texture().get_image()
	v.queue_free()
	if image != null:
		image.generate_mipmaps()
		_sheet = ImageTexture.create_from_image(image)
		_hang()


func _figure(m: ArrayMesh, veiled: bool) -> MultiMeshInstance3D:
	var c := MultiMeshInstance3D.new()
	c.multimesh = MultiMesh.new()
	c.multimesh.transform_format = MultiMesh.TRANSFORM_3D
	c.multimesh.use_custom_data = true
	c.multimesh.use_colors = true
	c.multimesh.mesh = m
	c.multimesh.instance_count = 1
	c.multimesh.set_instance_color(0, Color(3.5, 3.5, 3.5) if veiled else Color.WHITE)
	c.multimesh.set_instance_transform(0, Transform3D.IDENTITY)
	c.multimesh.set_instance_custom_data(0, Color(1, 0, 0, 0.55 if veiled else 1.0))
	c.material_override = Art.figure_material(veiled)
	return c


func _model(what: Variant) -> ArrayMesh:
	var p: int = game.player
	if what is Array:
		return Art.figure(what[0], [what[1], 0, 0], p)
	if what is String:
		if what == "veiled":
			return Art.figure(2, [1, 0, 0], p)
		return Art.structure(R.K.TOWER, p, 3, 0, 0.0, true, false, true) if what == "pad" else Art.thing(what)
	if what in [R.K.WALL, R.K.GATE, R.K.SLUICE]:
		return Art.structure(what, p, 2, 9)
	return Art.structure(what, p, {R.K.TOWER: 3, R.K.TIME_TOWER: 5, R.K.PUMP: 1}.get(what, 2), 0, 1.0 if what == R.K.TIME_TOWER else 0.0)
