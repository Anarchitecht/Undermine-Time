# Runs one lesson: shows one instruction at a time, marks the place or the button it means, and
# goes on when the instruction is carried out. A lesson is a script with ID, NAME, ABOUT, MINUTES,
# GOAL, a function `start(r)` with the parts of the prepared start, and a function `steps(r)`.
#
# A step is a dictionary:
#   text     the instruction
#   done     a test: the step is carried out
#   spot     the marked place: a function that gives a cell, a position, or -1 for none
#   buttons  texts with which the marked button begins; the first one that is visible counts
#   hint     a function that gives a sentence about what the player just did, or ""
#   help     what is said when nothing happens for a while
#   count    a number that changes when the player makes progress
#   start    what happens when the step begins
#   lost     a function that says why the lesson cannot go on, or ""
#   back     a function that gives the number of the step to return to, or -1
extends Node

const R := preload("res://scripts/rules.gd")
const Look := preload("res://scripts/look.gd")
const Settings := preload("res://scripts/settings.gd")
const HELP_AFTER := 25.0
const W := 64

# Parts of a prepared start, as `crates/sim/src/game/practice.rs` counts them.
enum Part { LAND, GROUND, PUT, BUILD, UNIT, STOCK, TECH, WATER, ROCK, RUIN }

var main: Node
var game: Node
var hud: Node
var number := 0
var lesson: GDScript
var steps: Array = []
var at := -1
var memory := {}          # what a lesson keeps between its steps
var time := 0.0           # seconds of the present step without progress
var last_count: Variant = null
var ready_ := false
var away := 0.0           # seconds for which the step has asked to go back
var over := false
var shut := 0.0
var layer := CanvasLayer.new()
var root := Control.new()
var panel := PanelContainer.new()
var head := Label.new()
var text := Label.new()
var more := Label.new()
var place_button: Button
var frame := Control.new()
var target: Button = null
var look_t := 0.0
var beat := 0.0
var mark := Node3D.new()
var arrow: MeshInstance3D
var spot := Vector3.INF


func _ready() -> void:
	game = main.game
	hud = main.hud
	hud.guide_on = false
	hud.guide.visible = false
	layer.layer = 3
	add_child(layer)
	root.theme = Look.theme()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(root)
	frame.set_anchors_preset(Control.PRESET_FULL_RECT)
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.draw.connect(_draw_frame)
	root.add_child(frame)
	head.add_theme_font_size_override("font_size", 13)
	head.add_theme_color_override("font_color", Look.GOLD)
	for l: Label in [text, more]:
		l.custom_minimum_size.x = 600
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text.add_theme_font_size_override("font_size", 17)
	more.add_theme_font_size_override("font_size", 15)
	place_button = Look.button("Show the place", show_place, "Moves the view to the yellow arrow.", 13)
	panel.add_theme_stylebox_override("panel", Look.flat(Color(0.06, 0.08, 0.11, 0.95), Look.GOLD, 1, 6, 10))
	panel.add_child(Look.column([Look.row([head, Look.space(), place_button,
		Look.button("Start again", func() -> void: go(number), "Starts this lesson from its beginning.", 13),
		Look.button("Leave", leave, "Back to the list of lessons.", 13)], 6), text, more], 5))
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.visible = false
	root.add_child(panel)
	_mark()
	var list := []
	for p: Array in lesson.start(self):
		list.append_array([p[0], p.size() - 1] + p.slice(1))
	if not list.is_empty():
		prepare(list)
	steps = lesson.steps(self)


# A ring on the ground and an arrow above it, which show through everything.
func _mark() -> void:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(1.0, 0.82, 0.25, 0.95)
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.no_depth_test = true
	m.render_priority = 10
	var ring := MeshInstance3D.new()
	var t := TorusMesh.new()
	t.inner_radius = 0.72
	t.outer_radius = 0.86
	ring.mesh = t
	ring.scale.y = 0.3
	arrow = MeshInstance3D.new()
	var c := CylinderMesh.new()
	c.top_radius = 0.42
	c.bottom_radius = 0.0
	c.height = 1.3
	arrow.mesh = c
	for n: MeshInstance3D in [ring, arrow]:
		n.material_override = m
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mark.add_child(n)
	mark.visible = false
	add_child(mark)


# ---- what lessons use ----

func prepare(list: Array) -> void:
	game.act(100, list)


# One more part of a prepared world, while the lesson runs.
func add(p: Array) -> void:
	prepare([p[0], p.size() - 1] + p.slice(1))


# A cell by its distance from the middle of the map: to the right, and down.
func cell(x: int, y: int) -> int:
	return (W / 2 + y) * W + W / 2 + x


# Structures of a player and kind.
func built(kind: int, finished := true, who := 0) -> Array:
	return game.blds.keys().filter(func(b: int) -> bool:
		var v: PackedInt32Array = game.blds[b].v
		return v[0] == kind and v[1] == who and (v[8] == 1 or not finished))


# Units of a player and kind; a soldier kind is given by its three numbers.
func people(kind: int, n: Array = [], who := 0) -> Array[int]:
	var out: Array[int] = []
	for u: int in game.units:
		var v: PackedInt32Array = game.units[u].v
		if v[0] == who and v[1] == kind and (n.is_empty() or Array(v.slice(2, 5)) == n):
			out.append(u)
	return out


# How many of the units have one of these orders.
func busy(kind: int, orders: Array) -> int:
	return people(kind).filter(func(u: int) -> bool: return game.units[u].v.size() > 19 and orders.has(game.units[u].v[19])).size()


func selected(kind: int) -> Array[int]:
	return game.picked(func(v: PackedInt32Array) -> bool: return v[1] == kind)


func structure_on(c: int) -> int:
	return game.bridge.on(c)


func tool() -> String:
	return game.tool.get("kind", "")


func key_name(k: int) -> String:
	return Settings.key_name(k)


# The two steps that place a structure: the button, then the marked ground.
func place(kind: int, name: String, c: int, why: String, where := "Click the ground at the arrow.") -> Array:
	var stands := func() -> bool: return not built(kind, false).is_empty()
	var hint := func() -> String:
		if tool() == "" and game.chosen != 0:
			return "Press %s first: the buttons for building show when nothing is selected." % key_name(KEY_ESCAPE)
		if tool() == "place" and game.tool.what != kind:
			return "This is another structure. Press %s, then the marked button." % key_name(KEY_ESCAPE)
		if tool() == "place" and not game.tool.good and game.tool.text != "":
			return "It does not fit here: %s" % game.tool.text
		return ""
	return [
		{text = why, buttons = [name + "\n", "Build …"], hint = hint,
			help = "The buttons at the lower right show what can be built. The letter on a button is its key.",
			done = func() -> bool: return tool() == "place" and game.tool.what == kind or stands.call()},
		{text = where, spot = func() -> int: return c, hint = hint, buttons = [],
			back = func() -> int: return at - 1 if tool() == "" and not stands.call() else -1,
			done = stands},
	]


# How much of a structure that is being built is done, in percent.
func part(kind: int) -> int:
	var b := built(kind, false)
	return 0 if b.is_empty() or not game.own.has(b[-1]) else (100 if game.blds[b[-1]].v[8] == 1 else game.own[b[-1]][1])


# The step that waits until a structure stands.
func wait_for(kind: int, say: String) -> Dictionary:
	return {text = say, count = func() -> int: return part(kind),
		spot = func() -> int:
			var b := built(kind, false)
			return game.blds[b[-1]].v[2] if not b.is_empty() else -1,
		hint = func() -> String: return "%d %% are built." % part(kind) if part(kind) > 0 else "",
		help = "Drag a box around the workers with the left mouse button, then right-click the site.",
		done = func() -> bool: return not built(kind).is_empty()}


# Two lines of rock from edge to edge of the map, with a gap of a few cells: a valley with one way in.
func rocks(x: int, from: int, to: int) -> Array:
	var out := []
	for y in range(-W / 2, W / 2):
		if y < from or y > to:
			# Low in front of the gap, so that the rocks do not hide it from the view.
			out.append([Part.ROCK, cell(x, y), 10 if y > to and y < to + 8 else 14])
	return out


func enemies() -> Array:
	return game.units.keys().filter(func(u: int) -> bool: return game.units[u].v[0] == 1)


# ---- each picture ----

func _process(delta: float) -> void:
	if over:
		return
	if not ready_:
		ready_ = game.started and game.me.size() > 30 and not game.units.is_empty() and (not lesson.START_LANDED or game.me[16] == 1)
		if ready_:
			panel.visible = true
			if lesson.START_LANDED:
				game.cam.jump(game.place(lesson.view(self), 8))
			next()
		return
	beat += delta
	_show_mark()
	look_t -= delta
	if look_t <= 0.0:
		look_t = 0.2
		_think()
	_place_panel()
	frame.queue_redraw()


func _think() -> void:
	if game.status.size() > 4 and (game.status[4] == 1 or game.me[17] == 0):
		fail("The match is over, so the lesson cannot go on.")
		return
	var s: Dictionary = steps[at]
	if game.status[2] >= 0 and not s.get("rewind", false):
		return
	if s.has("lost"):
		var why: String = s.lost.call()
		if why != "":
			fail(why)
			return
	if s.has("back"):
		var k: int = s.back.call()
		# An order reaches the match a moment after its tool is put away.
		away = away + 0.2 if k >= 0 and k < at else 0.0
		if away > 1.9:
			away = 0.0
			at = k - 1
			next()
			return
	if s.done.call():
		game.sound.play("done")
		next()
		return
	if s.has("count"):
		var n: Variant = s.count.call()
		if n != last_count:
			last_count = n
			time = 0.0
	time += 0.2
	var say: String = s.hint.call() if s.has("hint") else ""
	if say == "" and time > HELP_AFTER:
		say = s.get("help", "")
	if more.text != say:
		more.text = say
		more.visible = say != ""
		panel.reset_size()
	spot = _spot(s)
	place_button.visible = spot != Vector3.INF
	target = null
	for t: String in s.get("buttons", []):
		target = _find(hud.window, t) if hud.window != null and is_instance_valid(hud.window) else null
		if target == null:
			target = _find(hud.root, t)
		if target != null:
			break


func _spot(s: Dictionary) -> Vector3:
	if not s.has("spot"):
		return Vector3.INF
	var x: Variant = s.spot.call()
	if x is Vector3:
		return x
	if x < 0:
		return Vector3.INF
	var top: int = game.bridge.cell(x)[1]
	# In a level view the place lies on the cut.
	return game.place(x, 0) * Vector3(1, 0, 1) + Vector3(0, (top if game.land.style != 1 else mini(top, game.land.high() + 1)) * game.LH, 0)


func _find(from: Node, t: String) -> Button:
	for c in from.get_children():
		if c is Control and not c.visible:
			continue
		if c is Button and not c.disabled and c.text.to_lower().begins_with(t.to_lower()):
			return c
		if not c is SubViewportContainer:
			var b := _find(c, t)
			if b != null:
				return b
	return null


func next() -> void:
	at += 1
	time = 0.0
	last_count = null
	target = null
	if at >= steps.size():
		success()
		return
	var s: Dictionary = steps[at]
	if s.has("start"):
		s.start.call()
	head.text = "%s  –  step %d of %d" % [lesson.NAME, at + 1, steps.size()]
	text.text = s.text
	more.text = ""
	more.visible = false
	panel.reset_size()
	spot = _spot(s)
	# The view moves only if the place is not in the picture.
	if spot != Vector3.INF and game.me[16] == 1 and not _in_picture(spot):
		show_place()


func _in_picture(p: Vector3) -> bool:
	if game.cam.is_position_behind(p):
		return false
	var s := root.get_viewport_rect().size
	return Rect2(s.x * 0.05, s.y * 0.16, s.x * 0.9, s.y * 0.50).has_point(game.cam.unproject_position(p))


func show_place() -> void:
	if spot != Vector3.INF:
		game.cam.goal = spot


func _show_mark() -> void:
	mark.visible = spot != Vector3.INF
	if mark.visible:
		mark.position = spot + Vector3(0, 0.1, 0)
		# The mark keeps its size in the picture when the view is far away.
		var s: float = clampf(game.cam.dist / 24.0, 0.8, 3.0)
		mark.scale = Vector3(s, s, s)
		arrow.position.y = 1.9 + 0.35 * sin(beat * 5.0)


# The panel stands at the upper right; a window that would be under it sends it to the bottom.
func _place_panel() -> void:
	var s := root.get_viewport_rect().size
	var p := Vector2(s.x - panel.size.x - 8, 54)
	var w: Control = hud.window if hud.window != null and is_instance_valid(hud.window) else null
	if w != null and w.get_global_rect().intersects(Rect2(p, panel.size)):
		p = Vector2((s.x - panel.size.x) * 0.5, s.y - panel.size.y - 6)
	panel.position = p
	# The line in the upper middle of the picture stands below the panel.
	hud.banner.position.y = panel.size.y + 64.0


func _draw_frame() -> void:
	if target == null or not is_instance_valid(target) or not target.is_visible_in_tree():
		return
	var r := target.get_global_rect().grow(3.0 + 2.0 * sin(beat * 5.0))
	frame.draw_rect(r, Color(1.0, 0.82, 0.25), false, 3.0)


# ---- the end ----

func success() -> void:
	var Practice: GDScript = load("res://scripts/practice.gd")
	Practice.finish(lesson.ID)
	game.sound.play("win")
	var row := []
	if number + 1 < Practice.LESSONS.size():
		var b := Look.button("Next: " + Practice.LESSONS[number + 1].NAME, func() -> void: go(number + 1), "", 18)
		b.add_theme_color_override("font_color", Look.GOLD)
		row.append(b)
	row += [Look.button("List of lessons", leave, "", 18), Look.button("Stay in this match", stay, "Go on as you like.", 18)]
	_end("Goal reached", lesson.GOAL, row, Look.GOOD)


func fail(why: String) -> void:
	_end("Not this time", why, [Look.button("Start again", func() -> void: go(number), "", 18), Look.button("List of lessons", leave, "", 18)], Look.BAD)


func _end(title: String, say: String, row: Array, col: Color) -> void:
	over = true
	mark.visible = false
	target = null
	frame.queue_redraw()
	panel.visible = false
	hud.close()
	game.end_tool()
	var l := Look.label(say, 16)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size.x = 560
	var p := PanelContainer.new()
	p.name = "End"
	p.add_theme_stylebox_override("panel", Look.flat(Color(0.055, 0.068, 0.092, 0.96), col, 1, 8, 20))
	p.add_child(Look.column([Look.label(title, 30, col), l, Look.row(row, 10)], 14))
	root.add_child(p)
	Look.centre(p)


func stay() -> void:
	hud.banner.position.y = 90.0
	queue_free()


func leave() -> void:
	var m := main
	m.leave()
	load("res://scripts/practice.gd").page(m)


func go(i: int) -> void:
	var m := main
	m.leave()
	load("res://scripts/practice.gd").start(m, i)
