# The small map: ground, zones, units, structures, the part in view, alarms. A click moves the
# view there; a right click sends the selected units there.
extends Control

const Art := preload("res://scripts/art.gd")
const R := preload("res://scripts/rules.gd")

var game: Node
var tex: ImageTexture
var size_cells := Vector2i(1, 1)
var pings: Array = []


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST


func show_map(bytes: PackedByteArray, s: Vector2i) -> void:
	if s.x == 0 or s.x * s.y * 3 != bytes.size():
		return
	size_cells = s
	var img := Image.create_from_data(s.x, s.y, false, Image.FORMAT_RGB8, bytes)
	if tex == null or Vector2i(tex.get_size()) != s:
		tex = ImageTexture.create_from_image(img)
	else:
		tex.update(img)
	queue_redraw()


func ping(cell: int, col: Color) -> void:
	pings.append({cell = cell, col = col, t = 5.0})


func _process(delta: float) -> void:
	for p: Dictionary in pings:
		p.t -= delta
	pings = pings.filter(func(p: Dictionary) -> bool: return p.t > 0.0)
	queue_redraw()


func _area() -> Rect2:
	var w := size_cells.x * 1.0
	var h := size_cells.y * 0.866
	var k := minf(size.x / w, size.y / h)
	return Rect2((size - Vector2(w, h) * k) * 0.5, Vector2(w, h) * k)


func _at(p: Vector3) -> Vector2:
	var a := _area()
	return a.position + Vector2(p.x / size_cells.x, p.z / (size_cells.y * 0.866)) * a.size


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.03, 0.03, 0.04))
	if tex == null or game == null:
		return
	var a := _area()
	draw_texture_rect(tex, a, false)
	for id: int in game.units:
		var u: Dictionary = game.units[id]
		if u.v[12] & R.HIDDEN:
			continue
		var p := _at(u.node.position)
		var r := 1.5 if u.v[1] != 1 else 2.0
		draw_rect(Rect2(p - Vector2(r, r) - Vector2(0.6, 0.6), Vector2(2 * r + 1.2, 2 * r + 1.2)), Color.BLACK)
		draw_rect(Rect2(p - Vector2(r, r), Vector2(2 * r, 2 * r)), Art.owner_colour(u.v[0]).lightened(0.25))
	for p: Dictionary in pings:
		draw_arc(_at(game.place(p.cell, 0)), 4 + fmod(p.t, 1.0) * 14, 0, TAU, 20, p.col, 2.0, true)
	var cam: Camera3D = game.cam
	var pts := PackedVector2Array()
	var s := get_viewport_rect().size
	for m: Vector2 in [Vector2.ZERO, Vector2(s.x, 0), s, Vector2(0, s.y), Vector2.ZERO]:
		var o := cam.project_ray_origin(m)
		var d := cam.project_ray_normal(m)
		var t := (4.3 - o.y) / d.y if d.y < -0.02 else 300.0
		pts.append(_at(o + d * minf(t, 300.0)).clamp(a.position, a.end))
	draw_polyline(pts, Color(1, 1, 1, 0.8), 1.0)
	if not pings.is_empty() and fmod(pings[-1].t, 1.0) > 0.5:
		draw_rect(Rect2(Vector2.ONE, size - Vector2(2, 2)), pings[-1].col, false, 2.0)


func _gui_input(e: InputEvent) -> void:
	if tex == null:
		return
	var go := false
	if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT and game.tool.get("kind", "") == "target":
		# An order that waits for a target takes it from the small map too.
		var c: int = game.bridge.cell_at(_world(e.position).x, _world(e.position).z)
		if c >= 0:
			game.hover = PackedInt32Array([c, game.bridge.cell(c)[1], c])
			game.hover_unit = 0
			game.hover_bld = game.bridge.on(c)
			game.use_tool(false)
		accept_event()
		return
	if e is InputEventMouseButton and e.pressed:
		if e.button_index == MOUSE_BUTTON_RIGHT and not game.selection.is_empty():
			var c: int = game.bridge.cell_at(_world(e.position).x, _world(e.position).z)
			if c >= 0:
				game.order(R.Do.MOVE, c * 17 + game.bridge.cell(c)[1])
				game.sound.play("order")
		go = e.button_index == MOUSE_BUTTON_LEFT
	elif e is InputEventMouseMotion:
		go = e.button_mask & MOUSE_BUTTON_MASK_LEFT != 0
	if go:
		game.cam.goal = _world(e.position)
	accept_event()


func _world(m: Vector2) -> Vector3:
	var a := _area()
	var p := (m - a.position) / a.size
	return Vector3(clampf(p.x, 0, 1) * size_cells.x, 4.3, clampf(p.y, 0, 1) * size_cells.y * 0.866)
