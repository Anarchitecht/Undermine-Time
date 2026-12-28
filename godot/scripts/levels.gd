# The column of levels beside the small map: one block for each level from +7 to −7. It shows which
# levels the picture shows, how much is dug on each, and how many units are there. A click shows
# the level (§18.5).
extends Control

const Art := preload("res://scripts/art.gd")
const Look := preload("res://scripts/look.gd")
const R := preload("res://scripts/rules.gd")

var game: Node
var dug := PackedInt32Array()        # open prisms under the surface that the player knows, by level
var mine: Array[int] = []            # units by level: the player's, then enemies
var foes: Array[int] = []
var wait := 0.0


func _ready() -> void:
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	tooltip_text = " "


func _process(delta: float) -> void:
	wait -= delta
	if game == null or not game.started or wait > 0.0:
		return
	wait = 0.3
	dug = game.bridge.hollows()
	mine.resize(15)
	mine.fill(0)
	foes.resize(15)
	foes.fill(0)
	for id: int in game.units:
		var u: Dictionary = game.units[id]
		var v: PackedInt32Array = u.v
		if v[12] & R.HIDDEN:
			continue
		u.row = row_of(v)
		if game.hostile(v[0]):
			foes[u.row] += 1
		elif v[0] == game.player:
			mine[u.row] += 1
	queue_redraw()


# The block of a unit: 7 is the surface, whatever its height; under it the level of the floor.
func row_of(v: PackedInt32Array) -> int:
	if v[12] & R.FLIES or v[7] > 14:
		return 14 if v[12] & R.FLIES else 7
	var top: int = game.bridge.cell(v[6])[1]
	return v[7] if v[7] < top else 7


func _block(row: int) -> Rect2:
	var h := size.y / 15.0
	return Rect2(0, (14 - row) * h, size.x, h - 1.0)


func _row_at(y: float) -> int:
	return clampi(14 - int(y / (size.y / 15.0)), 0, 14)


# Whether the picture shows a level now: 0 no, 1 below the cut, 2 the cut itself.
func _seen(row: int) -> int:
	var land: Node = game.land
	if land.style == 0:
		return 2 if row == 7 else (1 if row > 7 else 0)
	if land.style == 2:
		return 2 if land.mask >> row & 1 == 1 else 0
	if row == land.high():
		return 2
	return 1 if row < land.high() or land.style == 3 else 0


func _draw() -> void:
	if game == null or not game.started or mine.is_empty():
		return
	var font := get_theme_default_font()
	for row in 15:
		var b := _block(row)
		var s := _seen(row)
		var base := Color(0.34, 0.50, 0.22) if row == 7 else (Color(0.30, 0.21, 0.14) if row < 7 else Color(0.20, 0.25, 0.32))
		draw_rect(b, base.darkened([0.72, 0.35, 0.0][s]))
		if row < 7 and dug.size() == 15 and dug[row] > 0:
			# The longer the bar, the more is dug: 1 prism is just visible, 200 fill the block.
			var part := clampf(log(1.0 + dug[row]) / log(201.0), 0.12, 1.0)
			draw_rect(Rect2(b.position + Vector2(0, b.size.y - 3.0), Vector2(b.size.x * part, 3.0)), Color(0.86, 0.62, 0.36))
		# The colour of the level in the picture (§18.5).
		if row < 7:
			draw_rect(Rect2(b.position, Vector2(3, b.size.y)), Art.DEPTH[row])
		if s == 2:
			draw_rect(b.grow(-0.5), Color(0.55, 0.92, 1.0), false, 1.5)
		var word := "0" if row == 7 else "%+d" % (row - 7)
		draw_string(font, b.position + Vector2(5, b.size.y - 3), word, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color.WHITE if s > 0 else Look.DIM)
		if mine[row] > 0:
			draw_string(font, b.position + Vector2(20, b.size.y - 3), str(mine[row]), HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Look.GOOD)
		if foes[row] > 0:
			draw_string(font, b.position + Vector2(20, b.size.y - 3), str(foes[row]), HORIZONTAL_ALIGNMENT_RIGHT, b.size.x - 23, 11, Look.BAD)


func _get_tooltip(at: Vector2) -> String:
	if mine.is_empty():
		return ""
	var row := _row_at(at.y)
	var key := "key 0" if row == 7 else ("key %d" % (7 - row) if row < 7 else "U and key %d" % (row - 7))
	var t := "The surface" if row == 7 else "Level %+d" % (row - 7)
	t += " (%s)\nYour side: %d units. Enemies in sight: %d." % [key, mine[row], foes[row]]
	if row < 7:
		t += "\nDug prisms that you know: %d." % (dug[row] if dug.size() == 15 else 0)
	return t


func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.pressed:
		match e.button_index:
			MOUSE_BUTTON_LEFT:
				var row := _row_at(e.position.y)
				game.show_level(99 if row == 7 else row - 7)
			MOUSE_BUTTON_WHEEL_UP:
				game.step_level(1)
			MOUSE_BUTTON_WHEEL_DOWN:
				game.step_level(-1)
		accept_event()
