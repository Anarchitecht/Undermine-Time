# The workshop for charges: draws a shape in three dimensions, one level at a time, keeps it
# under a name, and hands it to a spy.
extends PanelContainer

const Look := preload("res://scripts/look.gd")
const Art := preload("res://scripts/art.gd")
const Designs := preload("res://scripts/designs.gd")

const LOW := -14
const HIGH := 14
const REACH := 9

signal closed
signal use(design: Dictionary, mode: int, secs: int, warp: bool)

var prisms := {}           # Vector3i(q, r, level) -> true
var level := 0
var brush := 0
var room := 343
var spy := false
var undo_list: Array = []
var name_box: LineEdit
var list: ItemList
var board: Control
var count_label: Label
var level_label: Label
var mode_pick: OptionButton
var secs_box: SpinBox
var warp_box: CheckBox
var use_button: Button
var view: SubViewport
var model: MultiMeshInstance3D
var arm: Node3D
var painting := 0          # 1 adds, 2 removes
var over := Vector2i(99, 99)
var names: Array = []


func _ready() -> void:
	theme = Look.theme()
	list = ItemList.new()
	list.custom_minimum_size = Vector2(230, 330)
	list.size_flags_vertical = Control.SIZE_EXPAND_FILL
	list.focus_mode = Control.FOCUS_NONE
	list.item_selected.connect(func(i: int) -> void: open(names[i]))
	name_box = LineEdit.new()
	name_box.placeholder_text = "Name of the design"
	name_box.max_length = 40
	name_box.text_submitted.connect(func(_t: String) -> void: save())
	var left := Look.column([
		Look.label("Designs", 17), list, name_box,
		Look.row([Look.button("Save", save, "Keeps the shape under this name. Saved designs stay for every later match."),
			Look.button("Delete", delete, "Deletes the saved design of this name."),
			Look.button("New", clear, "Empties the drawing.")])])
	board = Control.new()
	board.custom_minimum_size = Vector2(520, 460)
	board.draw.connect(_draw_board)
	board.gui_input.connect(_paint)
	board.mouse_exited.connect(func() -> void: over = Vector2i(99, 99); board.queue_redraw())
	level_label = Look.label("", 17)
	level_label.custom_minimum_size.x = 210
	var mid := Look.column([
		Look.row([Look.button("▲ Level up", func() -> void: go(1), "Draws one level higher (wheel up)."),
			Look.button("▼ Level down", func() -> void: go(-1), "Draws one level lower (wheel down)."), level_label]),
		board,
		Look.label("Left button adds prisms, right button removes them. The wheel changes the level.\nThe frame marks the prism you will click on the map. Faint cells belong to the level below.", 13, Look.DIM)])
	view = SubViewport.new()
	view.size = Vector2i(300, 240)
	view.own_world_3d = true
	view.transparent_bg = true
	view.msaa_3d = Viewport.MSAA_4X
	var frame := SubViewportContainer.new()
	frame.custom_minimum_size = Vector2(300, 240)
	frame.add_child(view)
	_scene()
	var brushes := Look.pick(["Brush: 1 cell", "Brush: 7 cells", "Brush: 19 cells"], 0, func(i: int) -> void: brush = i)
	var edit := GridContainer.new()
	edit.columns = 2
	for e: Array in [
			["Turn by 60°", func() -> void: change(func(p: Vector3i) -> Vector3i: return Vector3i(-p.y, p.x + p.y, p.z)), "Turns the whole shape."],
			["Mirror", func() -> void: change(func(p: Vector3i) -> Vector3i: return Vector3i(-p.x - p.y, p.y, p.z)), "Mirrors the shape from left to right."],
			["Shift up", func() -> void: change(func(p: Vector3i) -> Vector3i: return p + Vector3i(0, 0, 1)), "Moves the whole shape 1 level up."],
			["Shift down", func() -> void: change(func(p: Vector3i) -> Vector3i: return p - Vector3i(0, 0, 1)), "Moves the whole shape 1 level down."],
			["Copy to the level above", func() -> void: copy(1), "Copies the cells of this level one level up, and goes there."],
			["Copy to the level below", func() -> void: copy(-1), "Copies the cells of this level one level down, and goes there."],
			["Empty this level", func() -> void: empty_level(), ""],
			["Undo", undo, "Takes back the last change."]]:
		var b := Look.button(e[0], e[1], e[2], 13)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		edit.add_child(b)
	count_label = Look.label("", 15)
	mode_pick = Look.pick(["Explodes when the spy is away", "Explodes after a time", "Explodes when an enemy is near"], 0,
		func(i: int) -> void: secs_box.editable = i == 1)
	secs_box = Look.spin(30, 1, 600)
	secs_box.suffix = "s"
	secs_box.editable = false
	warp_box = CheckBox.new()
	warp_box.text = "Warp: the soil falls elsewhere"
	warp_box.focus_mode = Control.FOCUS_NONE
	use_button = Look.button("Place on the map", _use, "Then click the prism where level 0 of the shape lies.", 17)
	var right := Look.column([frame, brushes, edit, count_label, mode_pick, secs_box, warp_box, use_button])
	right.custom_minimum_size.x = 310
	var head := Look.row([Look.label("Charge designs", 20), Look.space(), Look.button("Close", func() -> void: closed.emit())])
	add_child(Look.column([head, Look.row([left, mid, right], 14)], 10))
	fill_list()
	changed()


func setup(for_spy: bool, explosive: int, warp: bool, shaped: bool) -> void:
	spy = for_spy
	room = explosive
	warp_box.visible = warp and for_spy
	warp_box.button_pressed = false
	use_button.visible = for_spy
	mode_pick.visible = for_spy
	secs_box.visible = for_spy
	use_button.tooltip_text = "Then click the prism where level 0 of the shape lies." + ("" if shaped else " Shapes other than blocks need the research item Shaped charges.")
	fill_list()
	changed()


func _scene() -> void:
	var e := WorldEnvironment.new()
	e.environment = Environment.new()
	e.environment.background_mode = Environment.BG_COLOR
	e.environment.background_color = Color(0.05, 0.06, 0.08)
	e.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.environment.ambient_light_color = Color.WHITE
	e.environment.ambient_light_energy = 0.45
	view.add_child(e)
	var s := DirectionalLight3D.new()
	s.rotation = Vector3(-0.9, -0.5, 0)
	view.add_child(s)
	arm = Node3D.new()
	view.add_child(arm)
	model = MultiMeshInstance3D.new()
	model.multimesh = MultiMesh.new()
	model.multimesh.transform_format = MultiMesh.TRANSFORM_3D
	model.multimesh.use_colors = true
	model.multimesh.mesh = Art.thing("hex")
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	model.material_override = m
	arm.add_child(model)
	var c := Camera3D.new()
	c.fov = 40
	view.add_child(c)
	c.name = "Cam"


func _process(delta: float) -> void:
	if visible and arm != null:
		arm.rotate_y(delta * 0.5)


func fill_list() -> void:
	if list == null:
		return
	list.clear()
	names.clear()
	for d: Dictionary in Designs.all():
		var own: bool = Designs.mine.has(d)
		names.append(d.name)
		list.add_item("%s  (%d)" % [d.name, d.prisms.size()])
		if own:
			list.set_item_custom_fg_color(list.item_count - 1, Look.GOLD)
			list.set_item_tooltip(list.item_count - 1, "Your design")


func open(name: String) -> void:
	var d := Designs.find(name)
	if d.is_empty():
		return
	remember()
	prisms.clear()
	for p: Array in d.prisms:
		prisms[Vector3i(p[0], p[1], p[2])] = true
	name_box.text = name
	Designs.last = name
	var top := LOW
	for p: Vector3i in prisms:
		top = maxi(top, p.z)
	level = clampi(top, LOW, HIGH) if not prisms.is_empty() else 0
	changed()


func as_list() -> Array:
	var out := []
	for p: Vector3i in prisms:
		out.append([p.x, p.y, p.z])
	return out


func save() -> void:
	var n := name_box.text.strip_edges()
	if prisms.is_empty():
		return
	if n == "":
		n = "Design %d" % (Designs.mine.size() + 1)
		name_box.text = n
	for d: Dictionary in Designs.ready_made():
		if d.name == n:
			n += " (mine)"
			name_box.text = n
	Designs.save_as(n, as_list())
	Designs.last = n
	fill_list()


func delete() -> void:
	Designs.remove(name_box.text.strip_edges())
	fill_list()


func clear() -> void:
	remember()
	prisms.clear()
	name_box.text = ""
	level = 0
	changed()


func remember() -> void:
	undo_list.append(prisms.duplicate())
	if undo_list.size() > 60:
		undo_list.pop_front()


func undo() -> void:
	if not undo_list.is_empty():
		prisms = undo_list.pop_back()
		changed()


func change(f: Callable) -> void:
	remember()
	var out := {}
	for p: Vector3i in prisms:
		var q: Vector3i = f.call(p)
		q.z = clampi(q.z, LOW, HIGH)
		out[q] = true
	prisms = out
	changed()


func copy(step: int) -> void:
	if level + step < LOW or level + step > HIGH:
		return
	remember()
	for p: Vector3i in prisms.keys():
		if p.z == level:
			prisms[Vector3i(p.x, p.y, level + step)] = true
	level += step
	changed()


func empty_level() -> void:
	remember()
	for p: Vector3i in prisms.keys():
		if p.z == level:
			prisms.erase(p)
	changed()


func go(step: int) -> void:
	level = clampi(level + step, LOW, HIGH)
	changed()


func joined() -> bool:
	# A shape is one piece when every prism can be reached from the first through shared faces.
	if prisms.is_empty():
		return true
	var seen := {}
	var next: Array[Vector3i] = [prisms.keys()[0]]
	seen[next[0]] = true
	while not next.is_empty():
		var p: Vector3i = next.pop_back()
		for d: Vector3i in [Vector3i(1, 0, 0), Vector3i(0, 1, 0), Vector3i(-1, 1, 0), Vector3i(-1, 0, 0), Vector3i(0, -1, 0), Vector3i(1, -1, 0), Vector3i(0, 0, 1), Vector3i(0, 0, -1)]:
			if prisms.has(p + d) and not seen.has(p + d):
				seen[p + d] = true
				next.append(p + d)
	return seen.size() == prisms.size()


func changed() -> void:
	if board == null:
		return
	level_label.text = "Level %+d" % level if level != 0 else "Level 0 (the clicked prism)"
	var n := prisms.size()
	count_label.text = "%d of %d prisms of explosive%s" % [n, room, "" if joined() else "\nThe shape is in several pieces; it still works."]
	count_label.add_theme_color_override("font_color", Look.INK if n <= room else Look.BAD)
	use_button.disabled = n == 0 or n > room
	board.queue_redraw()
	var mm := model.multimesh
	mm.instance_count = 0
	mm.instance_count = n
	var mid := Vector3.ZERO
	var i := 0
	var far := 2.0
	for p: Vector3i in prisms:
		mid += _spot(p)
	mid /= maxf(1, n)
	for p: Vector3i in prisms:
		var s := _spot(p) - mid
		far = maxf(far, s.length())
		mm.set_instance_transform(i, Transform3D(Basis.IDENTITY.scaled(Vector3(0.96, Art.LH * 0.94, 0.96)), s))
		var col := Color(1.0, 0.42, 0.30).lerp(Color(1.0, 0.85, 0.40), clampf((p.z + 7) / 10.0, 0, 1))
		mm.set_instance_color(i, Color(0.6, 1.0, 0.7) if p.z == level else col)
		i += 1
	var c: Camera3D = view.get_node("Cam")
	c.position = Vector3(0, 0.75, 1).normalized() * (far + 1.5) * 2.9
	c.look_at(Vector3.ZERO)


func _spot(p: Vector3i) -> Vector3:
	return Vector3(p.x + p.y * 0.5, p.z * Art.LH, p.y * 0.866)


func _size() -> float:
	return minf(board.size.x / (2 * REACH + 2), board.size.y / ((2 * REACH + 1.5) * 0.866))


func _cell(m: Vector2) -> Vector2i:
	var s := _size()
	var p := (m - board.size * 0.5) / s
	var r := p.y / 0.8660254
	var q := p.x - r * 0.5
	var y := -q - r
	var a := roundf(q)
	var b := roundf(r)
	var c := roundf(y)
	if absf(a - q) > absf(b - r) and absf(a - q) > absf(c - y):
		a = -b - c
	elif absf(b - r) > absf(c - y):
		b = -a - c
	return Vector2i(int(a), int(b))


func _paint(e: InputEvent) -> void:
	if e is InputEventMouseButton:
		if e.button_index == MOUSE_BUTTON_WHEEL_UP and e.pressed:
			go(1)
		elif e.button_index == MOUSE_BUTTON_WHEEL_DOWN and e.pressed:
			go(-1)
		elif e.button_index == MOUSE_BUTTON_LEFT or e.button_index == MOUSE_BUTTON_RIGHT:
			painting = 0
			if e.pressed:
				remember()
				painting = 1 if e.button_index == MOUSE_BUTTON_LEFT else 2
				_dab(_cell(e.position))
	elif e is InputEventMouseMotion:
		var c := _cell(e.position)
		if c != over:
			over = c
			board.queue_redraw()
			if painting != 0:
				_dab(c)
	board.accept_event()


func _dab(c: Vector2i) -> void:
	for d: Array in Designs._disc(brush):
		var p := Vector3i(c.x + d[0], c.y + d[1], level)
		if Designs._len(p.x, p.y) > REACH:
			continue
		if painting == 1:
			prisms[p] = true
		else:
			prisms.erase(p)
	changed()


func _draw_board() -> void:
	var s := _size()
	var mid := board.size * 0.5
	board.draw_rect(Rect2(Vector2.ZERO, board.size), Color(0.05, 0.06, 0.08))
	for c: Array in Designs._disc(REACH):
		var at := mid + Vector2(c[0] + c[1] * 0.5, c[1] * 0.8660254) * s
		var pts := PackedVector2Array()
		for i in 7:
			var a := -PI / 6.0 + PI / 3.0 * i
			pts.append(at + Vector2(cos(a), sin(a)) * s * 0.5774 * 0.96)
		var here := prisms.has(Vector3i(c[0], c[1], level))
		var below := prisms.has(Vector3i(c[0], c[1], level - 1))
		var above := prisms.has(Vector3i(c[0], c[1], level + 1))
		var col := Color(0.12, 0.14, 0.18)
		if here:
			col = Color(1.0, 0.45, 0.30)
		elif below:
			col = Color(0.36, 0.24, 0.20)
		var hot := Designs._len(c[0] - over.x, c[1] - over.y) <= brush
		if hot:
			col = col.lightened(0.18)
		board.draw_colored_polygon(pts.slice(0, 6), col)
		if above:
			board.draw_circle(at, s * 0.10, Color(1, 0.9, 0.5, 0.9))
		if c[0] == 0 and c[1] == 0:
			board.draw_polyline(pts, Color(0.6, 1, 1) if level == 0 else Color(0.35, 0.55, 0.6), 2.5, true)


func _use() -> void:
	if name_box.text.strip_edges() == "":
		save()
	else:
		Designs.last = name_box.text.strip_edges()
	use.emit({name = name_box.text, prisms = as_list()}, mode_pick.selected, int(secs_box.value), warp_box.visible and warp_box.button_pressed)
