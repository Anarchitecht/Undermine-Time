# Curves of a match: one line for each player over time. The mouse shows the numbers of a moment.
extends Control

const Look := preload("res://scripts/look.gd")
const R := preload("res://scripts/rules.gd")
const LEFT := 58.0
const BELOW := 24.0
const RIGHT := 128.0

var times: Array = []        # seconds
var lines: Array = []        # {name, col, v: Array of numbers}
var over := -1


func _init() -> void:
	custom_minimum_size = Vector2(760, 260)
	mouse_exited.connect(func() -> void: over = -1; queue_redraw())


func show_lines(t: Array, l: Array) -> void:
	times = t
	lines = l
	queue_redraw()


func _field() -> Rect2:
	return Rect2(LEFT, 10, size.x - LEFT - RIGHT, size.y - 10 - BELOW)


# A round number for the distance of two lines of the grid.
static func step_of(most: float, parts: int) -> float:
	var raw := maxf(1.0, most / parts)
	var ten := pow(10.0, floorf(log(raw) / log(10.0)))
	for k in [1.0, 2.0, 5.0, 10.0]:
		if k * ten >= raw - 0.001:
			return k * ten
	return raw


func _x(i: int) -> float:
	var f := _field()
	return f.position.x + f.size.x * float(times[i]) / maxf(1.0, times[-1])


func _draw() -> void:
	var font := get_theme_default_font()
	var f := _field()
	if times.size() < 2:
		draw_string(font, f.get_center() - Vector2(90, 0), "The match was too short for curves.", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Look.DIM)
		return
	var most := 1.0
	for l: Dictionary in lines:
		for v: int in l.v:
			most = maxf(most, v)
	var step: float = step_of(most, 4)
	var top := ceilf(most / step) * step
	var y := func(v: float) -> float: return f.end.y - f.size.y * v / top
	var k := 0.0
	while k <= top + 0.001:
		draw_line(Vector2(f.position.x, y.call(k)), Vector2(f.end.x, y.call(k)), Color(0.25, 0.30, 0.37, 0.9 if k == 0.0 else 0.45), 1.0)
		var s := str(int(k)) if k < 10000 else "%.0f k" % (k / 1000.0)
		draw_string(font, Vector2(0, y.call(k) + 5), s, HORIZONTAL_ALIGNMENT_RIGHT, LEFT - 8, 13, Look.DIM)
		k += step
	var minutes := step_of(times[-1] / 60.0, 6)
	var m := 0.0
	while m * 60.0 <= times[-1]:
		var x: float = f.position.x + f.size.x * m * 60.0 / times[-1]
		draw_string(font, Vector2(x - 30, size.y - 5), "%d min" % int(m), HORIZONTAL_ALIGNMENT_CENTER, 60, 13, Look.DIM)
		m += minutes
	var ends := []
	for l: Dictionary in lines:
		var pts := PackedVector2Array()
		for i in times.size():
			pts.append(Vector2(_x(i), y.call(l.v[i])))
		draw_polyline(pts, l.col, 2.0, true)
		draw_circle(pts[-1], 4.0, l.col)
		ends.append({y = pts[-1].y, name = l.name, col = l.col})
	# The names stand at the ends of the lines, moved apart where they would cover each other.
	ends.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.y < b.y)
	var low := f.position.y + 6
	for i in ends.size():
		low = maxf(low, minf(ends[i].y, f.end.y - 16.0 * (ends.size() - 1 - i)))
		draw_rect(Rect2(f.end.x + 12, low - 4, 8, 8), ends[i].col)
		draw_string(font, Vector2(f.end.x + 25, low + 5), ends[i].name, HORIZONTAL_ALIGNMENT_LEFT, RIGHT - 28, 13, Look.INK)
		low += 16.0
	if over >= 0 and over < times.size():
		var x := _x(over)
		draw_line(Vector2(x, f.position.y), Vector2(x, f.end.y), Color(1, 1, 1, 0.35), 1.0)
		var rows := lines.duplicate()
		rows.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.v[over] > b.v[over])
		var box := Rect2(x + 10, f.position.y + 4, 176, 24 + 18 * rows.size())
		if box.end.x > size.x:
			box.position.x = x - 10 - box.size.x
		draw_rect(box, Color(0.04, 0.05, 0.07, 0.96))
		draw_rect(box, Color(0.45, 0.55, 0.66), false, 1.0)
		draw_string(font, box.position + Vector2(8, 17), R.clock(int(times[over])), HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Look.DIM)
		for i in rows.size():
			var at := box.position + Vector2(8, 35 + 18 * i)
			draw_circle(Vector2(x, y.call(rows[i].v[over])), 4.0, rows[i].col)
			draw_rect(Rect2(at.x, at.y - 9, 8, 8), rows[i].col)
			draw_string(font, at + Vector2(14, 0), rows[i].name, HORIZONTAL_ALIGNMENT_LEFT, 96, 13, Look.INK)
			draw_string(font, at + Vector2(104, 0), str(rows[i].v[over]), HORIZONTAL_ALIGNMENT_RIGHT, 56, 13, Look.INK)


func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseMotion and times.size() > 1:
		over = 0
		for i in times.size():
			if absf(_x(i) - e.position.x) < absf(_x(over) - e.position.x):
				over = i
		queue_redraw()
