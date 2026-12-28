# The ground seen from the side: a cut through the row of cells under the mouse, or along the tunnel
# that is being planned. It shows at one look how deep things lie and what lies over what (§18.5).
extends Control

const Art := preload("res://scripts/art.gd")
const Look := preload("res://scripts/look.gd")
const R := preload("res://scripts/rules.gd")

const WIDE := 45
const STEP := Vector2(9, 7)
const COLOUR := {1: Color(0.42, 0.30, 0.20), 2: Color(0.60, 0.61, 0.64), 3: Color(0.74, 0.50, 0.28), 4: Color(0.45, 0.93, 1.0),
	5: Color(0.75, 0.73, 0.68), 7: Color(0.52, 0.48, 0.45)}

var game: Node
var cells := PackedInt32Array()
var plan := {}
var wait := 0.0


func _init() -> void:
	custom_minimum_size = Vector2(WIDE, 15) * STEP
	mouse_filter = Control.MOUSE_FILTER_IGNORE


# Whether it helps now: in a view of a level, and while digging is planned.
func wanted() -> bool:
	return game.land.style != 0 or game.tool.get("kind", "") in ["tunnel", "dig", "fill", "charge"]


func _process(delta: float) -> void:
	wait -= delta
	if game == null or not game.started or not is_visible_in_tree() or wait > 0.0:
		return
	wait = 0.08
	if game.hover.size() == 3:
		_line()
	queue_redraw()


func _line() -> void:
	plan = {}
	var at: int = game.hover[0]
	var points: Array = game.tool.get("points", []) if game.tool.get("kind", "") == "tunnel" else []
	if not points.is_empty():
		var all: Array = points + [[at, game.tunnel_level()]]
		plan = game.tunnel(all).prisms
		cells = PackedInt32Array()
		for i in range(1, all.size()):
			var part: PackedInt32Array = game.bridge.line(all[i - 1][0], all[i][0])
			cells.append_array(part if i == 1 else part.slice(1))
		cells = cells.slice(maxi(0, cells.size() - WIDE))
		return
	if game.tool.get("kind", "") in ["dig", "fill"]:
		plan = game.volume()
	cells = PackedInt32Array()
	var c := at
	for i in WIDE / 2:
		var q: int = game.bridge.neighbour(c, 3)
		if q < 0:
			break
		c = q
	while c >= 0 and cells.size() < WIDE:
		cells.append(c)
		c = game.bridge.neighbour(c, 0)


func _draw() -> void:
	if game == null or not game.started or cells.is_empty():
		return
	var x0 := (size.x - cells.size() * STEP.x) * 0.5
	var on := {}
	for id: int in game.units:
		var v: PackedInt32Array = game.units[id].v
		if v[12] & (R.HIDDEN | R.FLIES) == 0:
			on[v[6]] = v
	for i in cells.size():
		var c := cells[i]
		var k: PackedInt32Array = game.bridge.cell(c)
		if k.size() < 26:
			continue
		var x := x0 + i * STEP.x
		for l in 15:
			var r := Rect2(x, (14 - l) * STEP.y, STEP.x, STEP.y)
			var m := k[11 + l]
			var col := Color(0.10, 0.12, 0.16)
			if l >= k[1] and k[0] >> 15 & 1 == 1:
				col = Color(0.16, 0.22, 0.30)
			elif m == 6 or k[0] >> l & 1 == 0:
				# Nobody has looked in: a faint grid.
				draw_rect(r.grow(-0.5), Color(0.20, 0.23, 0.29), false, 1.0)
				col = Color.TRANSPARENT
			elif COLOUR.has(m):
				col = COLOUR[m] if m != 4 else R.crystal(c + l)
				if m == 1 and l == k[1] - 1:
					col = Color(0.36, 0.58, 0.24)
			else:
				col = Color(0.02, 0.02, 0.03)
			if k[2] >> l & 1 == 1:
				col = Color(0.25, 0.50, 0.75)
			if col.a > 0.0:
				draw_rect(r, col)
			if plan.get(c, 0) >> l & 1 == 1:
				draw_rect(r.grow(-1.0), Color(1.0, 0.85, 0.3, 0.75))
		var b: int = game.bridge.on(c)
		if b != 0 and game.blds.has(b):
			var v: PackedInt32Array = game.blds[b].v
			var top := mini(15, v[3] + maxi(1, v[4]))
			draw_rect(Rect2(x + 1, (15 - top) * STEP.y, STEP.x - 2, (top - v[3]) * STEP.y), Art.owner_colour(v[1]))
		if on.has(c):
			var v: PackedInt32Array = on[c]
			var f: int = v[7] if v[7] < 15 else 14
			draw_circle(Vector2(x + STEP.x * 0.5, (14.5 - f) * STEP.y), 3.2, Color.BLACK)
			draw_circle(Vector2(x + STEP.x * 0.5, (14.5 - f) * STEP.y), 2.4, Art.owner_colour(v[0]).lightened(0.3))
		if game.hover.size() == 3 and c == game.hover[0]:
			draw_rect(Rect2(x, 0, STEP.x, size.y), Color(1, 1, 1, 0.55), false, 1.0)
	for l in 7:
		draw_rect(Rect2(x0 - 4.0, (14 - l) * STEP.y, 3.0, STEP.y - 1.0), Art.DEPTH[l])
	if game.land.style != 0:
		var y: float = (14.0 - game.land.high()) * STEP.y
		draw_rect(Rect2(0, y, size.x, STEP.y), Color(0.55, 0.92, 1.0, 0.9), false, 1.0)
