# Drawn over the picture: bars of hit points, the selection box, the text of a tool.
extends Control

const R := preload("res://scripts/rules.gd")
const Art := preload("res://scripts/art.gd")
const Look := preload("res://scripts/look.gd")

var game: Node
var box := Rect2()
var bars := true


func _process(_d: float) -> void:
	queue_redraw()


func _draw() -> void:
	if game == null or not game.started:
		return
	var cam: Camera3D = game.cam
	var font := get_theme_default_font()
	var s := get_viewport_rect().size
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
		if v[5] < 100 or game.selection.has(id) or game.hover_unit == id:
			_bar(p, 30.0, v[5] / 100.0, own)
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
				_outline(v.slice(20), game.land.high() + 1, cam, Art.owner_colour(v[1]).lightened(0.3))
			continue
		var picked: bool = id == game.chosen or game.chosen_more.has(id)
		var own: bool = v[1] == game.player
		var hurt: bool = v[8] == 1 and v[6] < v[7]
		if not (picked or hurt or id == game.hover_bld or (own and v[8] == 0) or (v[10] + v[11] + v[12] > 0)):
			continue
		var at: Vector3 = b.node.position + Vector3(0, maxi(1, v[4]) * Art.LH + 0.5, 0)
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
		elif hurt or picked or id == game.hover_bld:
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
	if box.size.length() > 4:
		draw_rect(box, Color(0.5, 1, 0.6, 0.12))
		draw_rect(box, Color(0.5, 1, 0.6, 0.9), false, 1.0)
	if not game.tool.is_empty() and game.tool.get("text", "") != "":
		var m: Vector2 = game.mouse() + Vector2(20, 26)
		var t: String = game.tool.text
		var w := font.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x
		m.x = minf(m.x, s.x - w - 16)
		draw_rect(Rect2(m - Vector2(6, 16), Vector2(w + 12, 22)), Color(0.05, 0.06, 0.08, 0.88))
		draw_string(font, m, t, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Look.INK if game.tool.good else Look.BAD)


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
