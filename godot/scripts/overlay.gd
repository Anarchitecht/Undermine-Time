# Drawn over the picture: bars of hit points, the selection box, the text of a tool.
extends Control

const R := preload("res://scripts/rules.gd")
const Art := preload("res://scripts/art.gd")
const Look := preload("res://scripts/look.gd")
const Settings := preload("res://scripts/settings.gd")

var game: Node
var box := Rect2()
var still := 0.0         # seconds for which the mouse has rested on the same thing
var under := 0
var numbers := {}        # id of a unit -> number of its group


func _process(delta: float) -> void:
	if game != null and game.started:
		var now: int = game.hover_unit if game.hover_unit != 0 else game.hover_bld
		if now == 0 and game.hover.size() == 3:
			now = -1 - game.hover[0]
		still = still + delta if now == under else 0.0
		under = now
	queue_redraw()


func _draw() -> void:
	if game == null or not game.started:
		return
	var cam: Camera3D = game.cam
	var all: bool = Settings.value("bars")
	numbers.clear()
	for g: int in game.groups:
		for u: int in game.groups[g].units:
			numbers[u] = g + 1
	var font := get_theme_default_font()
	var s := get_viewport_rect().size
	if game.land.style != 0:
		_arrows(cam, font, s)
	for id: int in game.units:
		var u: Dictionary = game.units[id]
		if not u.node.visible or cam.is_position_behind(u.node.position):
			continue
		var v: PackedInt32Array = u.v
		var men := clampi(v[2] + v[3] + v[4], 1, 6)
		var h: float = Art.HEIGHTS[men if v[1] == 1 else 1] * Art.LH * (2.0 if v[1] == 3 else 1.0)
		var p := cam.unproject_position(u.node.position + Vector3(0, h + 0.2, 0))
		if p.x < 0 or p.y < 0 or p.x > s.x or p.y > s.y:
			continue
		var own: bool = v[0] == game.player
		if all or v[5] < 100 or game.selection.has(id) or game.hover_unit == id:
			_bar(p, 30.0, v[5] / 100.0, own)
			if own and numbers.has(id):
				draw_string(font, p + Vector2(-26, 5), str(numbers[id]), HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Look.GOLD)
		if v[12] & R.CAUGHT:
			draw_string(font, p + Vector2(-14, -6), "SPY", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Look.BAD)
		if v[12] & R.FROZEN:
			draw_string(font, p + Vector2(-20, -6), "STASIS", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color(0.6, 1, 1))
		if own and v[12] & R.FLIES:
			draw_string(font, p + Vector2(-14, -20), "alt %d" % v[16], HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Look.INK)
	var cut: bool = game.land.style != 0
	for id: int in game.blds:
		var b: Dictionary = game.blds[id]
		var v: PackedInt32Array = b.v
		if cut and v[3] > game.land.high():
			# A level view shows what stands above the cut as an outline (§18.5).
			var q := cam.unproject_position(b.node.position)
			if get_viewport_rect().grow(60).has_point(q) and not cam.is_position_behind(b.node.position):
				_outline(v.slice(20), game.land.high() + 1, cam, Color(Art.owner_colour(v[1]).lightened(0.3), 0.45))
			continue
		var picked: bool = id == game.chosen or game.chosen_more.has(id)
		var own: bool = v[1] == game.player
		var hurt: bool = v[8] == 1 and v[6] < v[7]
		if not (all or picked or hurt or id == game.hover_bld or (own and v[8] == 0) or (v[10] + v[11] + v[12] > 0)):
			continue
		var at: Vector3 = b.node.position + Vector3(0, game.tall(v) + 0.5, 0)
		if cam.is_position_behind(at):
			continue
		var p := cam.unproject_position(at)
		if p.x < -40 or p.y < -40 or p.x > s.x + 40 or p.y > s.y + 40:
			continue
		if picked and not cut:
			_outline(v.slice(20), v[3], cam, Color(0.5, 1, 0.6))
		if v[8] == 0:
			var w: int = game.own[id][1] if game.own.has(id) else 0
			_bar(p, 44.0, w / 100.0, own, Look.GOLD)
			if game.own.has(id) and game.own[id][0] == 0 and own:
				draw_string(font, p + Vector2(-30, -6), "not paid yet", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Look.GOLD)
		elif all or hurt or picked or id == game.hover_bld:
			_bar(p, 44.0, float(v[6]) / maxf(1, v[7]), own)
		var men := v[10] + v[11] + v[12]
		if men > 0:
			var x := p.x - 15
			for t in 3:
				if v[10 + t] > 0:
					var col: Color = [Art.YELLOW, Art.MAGENTA, Art.CYAN][t]
					draw_circle(Vector2(x, p.y - 12), 7, Color(0, 0, 0, 0.8))
					draw_circle(Vector2(x, p.y - 12), 6, col)
					draw_string(font, Vector2(x - 4, p.y - 7), str(v[10 + t]), HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color.BLACK)
					x += 15
	for id: int in game.table(R.It.CHARGE):
		var c: PackedInt32Array = game.table(R.It.CHARGE)[id]
		if c[1] == 1 and c[0] >= 0:
			var at: Vector3 = game.place(c[4], game.bridge.cell(c[4])[1]) + Vector3(0, 0.8, 0)
			if not cam.is_position_behind(at):
				var left := maxf(0.0, (c[0] - game.tick) / 20.0)
				draw_string(font, cam.unproject_position(at), "%.0f s" % left, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Look.BAD)
	# Thin lines show where the selected units go.
	for id: int in (game.selection as Array).slice(0, 24):
		var v: PackedInt32Array = game.units[id].v
		if v.size() < 21 or v[19] == 0 or v[12] & R.FLIES:
			continue
		var to := Vector3.INF
		if v[19] in [1, 2, 3]:
			to = game.place(v[20] / 17, v[20] % 17)
		elif v[19] in [4, 7, 8, 25, 26, 27, 33]:
			to = game.where(v[20])
		elif v[19] >= 20 and v[19] != 34:
			to = game.place(v[20], game.bridge.cell(v[20])[1])
		var from: Vector3 = game.units[id].node.position
		if to != Vector3.INF and from.distance_to(to) > 1.0 and not cam.is_position_behind(to) and not cam.is_position_behind(from):
			var col := Color(1.0, 0.4, 0.3, 0.55) if v[19] in [2, 4] else Color(0.6, 1.0, 0.7, 0.4)
			draw_line(cam.unproject_position(from), cam.unproject_position(to), col, 1.5, true)
	# A line leads from each selected structure to its rally point.
	if game.chosen != 0:
		for id: int in [game.chosen] + game.chosen_more:
			if game.own.has(id) and game.own[id][6] >= 0 and game.blds.has(id):
				var n: int = game.own[id][6]
				var a: Vector3 = game.blds[id].node.position + Vector3(0, 0.5, 0)
				var b: Vector3 = game.place(n / 17, n % 17) + Vector3(0, 0.1, 0)
				if not cam.is_position_behind(a) and not cam.is_position_behind(b):
					draw_dashed_line(cam.unproject_position(a), cam.unproject_position(b), Color(0.5, 1, 0.6, 0.8), 2.0, 8.0)
					draw_circle(cam.unproject_position(b), 4.0, Color(0.5, 1, 0.6))
	if box.size.length() > 4:
		draw_rect(box, Color(0.5, 1, 0.6, 0.12))
		draw_rect(box, Color(0.5, 1, 0.6, 0.9), false, 1.0)
	if not game.tool.is_empty() and game.tool.get("text", "") != "":
		var m: Vector2 = game.mouse() + Vector2(20, 26)
		var t: String = game.tool.text
		var w := font.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x
		m.x = minf(m.x, s.x - w - 16)
		m.y = minf(m.y, s.y - 12)
		draw_rect(Rect2(m - Vector2(6, 16), Vector2(w + 12, 22)), Color(0.05, 0.06, 0.08, 0.88))
		draw_string(font, m, t, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Look.INK if game.tool.good else Look.BAD)


	elif still > 0.35 and under != 0 and Settings.value("facts") and get_viewport().gui_get_hovered_control() == null:
		var lines: Array = game.hud.facts()
		var does: String = game.meaning()
		if does != "":
			lines.append("Right click: " + does)
		_facts(lines, font, s)


# In a view of a level a filled arrow stands over every unit on the level itself. A line leads from
# each unit in the ground on another level to the cut, with the number of its level, in the colour of
# that level. For a unit at the surface the line shows only while it is selected.
func _arrows(cam: Camera3D, font: Font, s: Vector2) -> void:
	var cut: int = game.land.high()
	for id: int in game.units:
		var u: Dictionary = game.units[id]
		if u.v[12] & R.HIDDEN:
			continue
		var at: Vector3 = u.node.position
		if cam.is_position_behind(at):
			continue
		var p := cam.unproject_position(at)
		if p.x < 0 or p.y < 0 or p.x > s.x or p.y > s.y:
			continue
		var l := clampi(int(at.y / Art.LH + 0.1), 0, 14)
		if l == cut:
			var col := Art.owner_colour(u.v[0]).lightened(0.3)
			p.y -= 34
			draw_colored_polygon(PackedVector2Array([p + Vector2(-6, -8), p + Vector2(6, -8), p + Vector2(0, 2)]), col)
			continue
		if game.land.style != 1 or not (game.selection.has(id) or (u.v[7] < 15 and u.v[7] < game.bridge.cell(u.v[6])[1])):
			continue
		var on := Vector3(at.x, (cut + 1) * Art.LH, at.z)
		if cam.is_position_behind(on):
			continue
		var q := cam.unproject_position(on)
		var tint: Color = Art.DEPTH[l]
		draw_line(p, q, Color(tint, 0.85), 1.5, true)
		draw_circle(q, 2.5, tint)
		var word := "%+d" % (l - 7) if l != 7 else "0"
		var t := (q if l < cut else p) + Vector2(5, 4 if l > cut else -3)
		draw_string_outline(font, t, word, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, 4, Color(0, 0, 0, 0.8))
		draw_string(font, t, word, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, tint)


# A box beside the mouse: the first line is the name, the others are facts.
func _facts(lines: Array, font: Font, s: Vector2) -> void:
	if lines.is_empty():
		return
	var w := 0.0
	for i in lines.size():
		w = maxf(w, font.get_string_size(lines[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 15 if i == 0 else 13).x)
	var r := Rect2(game.mouse() + Vector2(18, 18), Vector2(w + 18, 12 + 18 * lines.size()))
	if r.end.x > s.x - 4:
		r.position.x = game.mouse().x - 10 - r.size.x
	if r.end.y > s.y - 4:
		r.position.y = game.mouse().y - 10 - r.size.y
	draw_rect(r, Color(0.04, 0.05, 0.07, 0.94))
	draw_rect(r, Color(0.45, 0.55, 0.66), false, 1.0)
	for i in lines.size():
		draw_string(font, r.position + Vector2(9, 20 + 18 * i), lines[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 15 if i == 0 else 13, Look.INK if i == 0 else Look.DIM.lightened(0.25))


func _bar(p: Vector2, w: float, part: float, own: bool, col := Color.TRANSPARENT) -> void:
	var r := Rect2(p - Vector2(w * 0.5, 3), Vector2(w, 5))
	draw_rect(r.grow(1), Color(0, 0, 0, 0.75))
	var c := col
	if col.a == 0.0:
		c = Color(0.35, 0.9, 0.4) if part > 0.6 else (Color(0.95, 0.8, 0.25) if part > 0.3 else Color(0.95, 0.3, 0.25))
		if not own:
			c = c.lerp(Color(0.95, 0.3, 0.3), 0.5)
	draw_rect(Rect2(r.position, Vector2(w * clampf(part, 0, 1), 5)), c)


func _outline(cells: PackedInt32Array, base: int, cam: Camera3D, col: Color) -> void:
	for c in cells:
		var p: Vector3 = game.place(c, 0)
		p.y = base * Art.LH + 0.05
		for d in 6:
			if cells.has(game.bridge.neighbour(c, d)):
				continue
			# Side d lies between two corners of the hexagon.
			var a := -PI / 6.0 + PI / 3.0 * d
			var u := p + Vector3(cos(a), 0, sin(a)) * 0.5774
			var v := p + Vector3(cos(a + PI / 3.0), 0, sin(a + PI / 3.0)) * 0.5774
			if not cam.is_position_behind(u) and not cam.is_position_behind(v):
				draw_line(cam.unproject_position(u), cam.unproject_position(v), col, 2.0, true)
