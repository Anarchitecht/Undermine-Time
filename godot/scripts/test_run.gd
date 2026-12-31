# Drives the program without a person: `godot -- --test <steps> <folder>`. Each step is a word;
# pictures go into the folder. The checks of the client use it (docs/tests-client.md).
extends Node

const R := preload("res://scripts/rules.gd")
const Designs := preload("res://scripts/designs.gd")

var main: Node
var out := "/tmp"
var failed := false


func _ready() -> void:
	var a := Array(OS.get_cmdline_user_args())
	var i := a.find("--test")
	out = a[i + 2]
	get_window().mode = Window.MODE_WINDOWED
	var size := OS.get_environment("SIZE").split("x")
	get_window().size = Vector2i(int(size[0]), int(size[1])) if size.size() == 2 else Vector2i(1600, 900)
	var text := OS.get_environment("TEXT")
	if text != "":
		get_window().content_scale_factor = float(text)
	run(a[i + 1])


func wait(s: float) -> void:
	await get_tree().create_timer(s).timeout


func shot(name: String) -> void:
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [out, name])


# Waits until a test holds, at most `most` seconds: other programs can slow the server down.
func until(test: Callable, most := 6.0) -> bool:
	var end := Time.get_ticks_msec() + int(most * 1000)
	while not test.call():
		if Time.get_ticks_msec() > end:
			return false
		await get_tree().process_frame
	return true


func check(ok: bool, text: String) -> void:
	print(("ok      " if ok else "FAILED  ") + text)
	failed = failed or not ok


func begin(ai: int, size: int, number := 1, enemy := 1) -> void:
	main.hosting = true
	main.bridge.host("Tester", number, size, 10, PackedInt32Array([0, 0, enemy, 0]), 0)
	main.play()
	main.bridge.begin()
	await wait(2.0)
	main.game.cam.edge = false
	if ai > 0:
		main.game.act(R.Op.AUTO, [ai])


# The computer builds a city for the person until `done` holds, at the latest at second `most`.
# The time is that of the match, so a
# slow machine changes nothing. Then the person has the seat.
func city(number: int, done: Callable, most := 1200) -> void:
	await begin(1, 80, number)
	var g: Node = main.game
	main.bridge.pace(64)
	while not done.call() and g.status[6] < most and g.status[4] == 0:
		var now: int = g.status[6]
		# Near the end the match runs slower, because a slow machine draws few pictures.
		main.bridge.pace(64 if now < most - 120 else 16)
		while g.status[6] == now:
			await get_tree().process_frame
	main.bridge.pace(1)
	g.act(R.Op.AUTO, [0])
	await wait(0.6)
	check(not mine(R.K.CENTER).is_empty() and g.status[4] == 0, "a city stands at %s, stock %s" % [R.clock(g.status[6]), g.stock()])


func ready_made(kind: int) -> bool:
	return mine(kind).any(func(b: int) -> bool: return main.game.blds[b].v[8] == 1)


func run(what: String) -> void:
	await wait(0.5)
	await call("run_" + what)
	print("end")
	get_tree().quit(1 if failed else 0)


func run_pages() -> void:
	await wait(1.0)
	await shot("menu")
	whole("the main menu")
	for x: Array in [["Play against the computer", "match_page"], ["Open a match for others", "open_page"], ["Join a match", "join_page"],
			["Saved matches", "load_page"], ["How to play", "help"], ["Settings", "settings"], ["Charge designs", "design_page"]]:
		await press_text(x[0])
		await wait(0.5)
		await shot(x[1])
		whole(x[1])
		if x[1] == "settings":
			await press_text("Keys …")
			await wait(0.4)
			await shot("keys")
			whole("the page of the keys")
			tap(KEY_ESCAPE)
			await wait(0.3)
		tap(KEY_ESCAPE)
		await wait(0.3)
		check(find_button("Quit") != null, "Escape goes back to the main menu")
	# A key can be changed, and the change can be taken back.
	const S := preload("res://scripts/settings.gd")
	S.set_key(KEY_N, KEY_M)
	check(S.canon(KEY_M) == KEY_N and S.canon(KEY_N) == KEY_M, "two keys change places")
	S.set_key(KEY_N, KEY_N)
	check(S.canon(KEY_M) == KEY_M and S.canon(KEY_N) == KEY_N and S.keys.is_empty(), "and back")


# ---- a mouse and a keyboard, with real events ----

# From a place in the picture to the place in the window.
func in_window(p: Vector2) -> Vector2:
	return get_viewport().get_screen_transform() * p


func move_to(p: Vector2, button_mask := 0) -> void:
	if main.game != null:
		main.game.mouse_override = p
	var e := InputEventMouseMotion.new()
	e.position = in_window(p)
	e.global_position = e.position
	e.button_mask = button_mask
	Input.parse_input_event(e)


func button(p: Vector2, down: bool, which := MOUSE_BUTTON_LEFT, twice := false) -> void:
	var e := InputEventMouseButton.new()
	e.position = in_window(p)
	e.global_position = e.position
	e.button_index = which
	e.pressed = down
	e.double_click = twice
	e.button_mask = (1 << (which - 1)) if down else 0
	Input.parse_input_event(e)


# Presses at a place, holds for `hold` seconds, and lets go.
func mouse(p: Vector2, which := MOUSE_BUTTON_LEFT, hold := 0.1, twice := false) -> void:
	move_to(p)
	await wait(0.12)
	button(p, true, which, twice)
	await wait(hold)
	button(p, false, which)
	await wait(0.15)


func tap(k: Key, ctrl := false, shift := false) -> void:
	for down in [true, false]:
		var e := InputEventKey.new()
		e.keycode = k
		e.physical_keycode = k
		e.ctrl_pressed = ctrl
		e.shift_pressed = shift
		e.pressed = down
		Input.parse_input_event(e)


func find_button(text: String, from: Node = null) -> Button:
	for c in (from if from != null else main).get_children():
		if c is Button and c.is_visible_in_tree() and c.text.begins_with(text):
			return c
		if not c is SubViewport:
			var b := find_button(text, c)
			if b != null:
				return b
	return null


func press_text(text: String, hold := 0.1) -> void:
	var b := find_button(text)
	check(b != null, "the button \"%s\" is there" % text)
	if b != null:
		await mouse(b.get_global_rect().get_center(), MOUSE_BUTTON_LEFT, hold)


# Every panel and button lies inside the window, and no text of a button is cut.
func whole(what: String) -> void:
	var all := get_viewport().get_visible_rect().grow(1.0)
	var bad := []
	_whole(main, all, bad)
	check(bad.is_empty(), "%s fits into the window %s" % [what, "" if bad.is_empty() else str(bad.slice(0, 6))])


func _whole(n: Node, all: Rect2, bad: Array) -> void:
	for c in n.get_children():
		if c is Control and c.is_visible_in_tree():
			if c is ScrollContainer:
				if not all.encloses(c.get_global_rect()):
					bad.append(str(c.get_global_rect()))
				continue
			if (c is Button or c is PanelContainer or c is Label) and c.modulate.a > 0.0 and not all.encloses(c.get_global_rect()):
				bad.append("%s %s" % [c.text.left(20) if not c is PanelContainer else "panel", c.get_global_rect()])
		if not c is SubViewport and not c is Window:
			_whole(c, all, bad)


# The panels of the match do not cover each other.
func apart(what: String) -> void:
	var h: Node = main.hud
	var parts := []
	for c in h.root.get_children():
		if c is PanelContainer and c.is_visible_in_tree() and c != h.window:
			parts.append([c.name, c.get_global_rect()])
	parts.append(["notes", h.notes.get_global_rect()])
	var bad := []
	for i in parts.size():
		for j in i:
			if parts[i][1].size.x > 2.0 and parts[i][1].size.y > 2.0 and (parts[i][1] as Rect2).grow(-1.0).intersects(parts[j][1]):
				bad.append("%s covers %s" % [parts[i], parts[j]])
	check(bad.is_empty(), "%s: no panel covers another %s" % [what, "" if bad.is_empty() else str(bad)])


# Where a unit or structure shows in the picture.
func spot_of(id: int) -> Vector2:
	var g: Node = main.game
	return g.cam.unproject_position(g.where(id) + Vector3(0, 0.35, 0))


# The computer plays the seat of the person too, fast; pictures at intervals.
func run_watch() -> void:
	await begin(1, 96)
	var g: Node = main.game
	await shot("start")
	for i in 3:
		main.bridge.pace(40)
		await wait(8.0)
		main.bridge.pace(1)
		g.go_home()
		await wait(1.0)
		print(i, " ", R.clock(g.status[6]), " units ", g.units.size(), " structures ", g.blds.size(), " fps ", Engine.get_frames_per_second(), " stock ", g.stock(), " draws ", Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME), " script ms ", snappedf(g.work_ms, 0.1))
		await shot("watch%d" % i)
		if i == 2:
			g.cam.goal_dist = 60
			await wait(1.0)
			await shot("far%d" % i)
			g.cam.goal_dist = 26
			g.show_level(-1)
			await wait(0.8)
			await shot("level%d" % i)
			g.show_level(99)


# The spaces of a combining center, and that nothing solid stands in anything else.
func run_fit() -> void:
	await begin(0, 64)
	fit()


func run_spaces() -> void:
	await city(3, func() -> bool: return main.game.blds.values().filter(func(b: Dictionary) -> bool: return b.v[16] != 0 and b.v[1] == main.game.player).size() >= 3)
	var g: Node = main.game
	var hall: int = mine(R.K.COMBINING)[0]
	for id: int in mine(R.K.COMBINING):
		if g.blds.values().filter(func(b: Dictionary) -> bool: return b.v[16] == id).size() >= 2:
			hall = id
	var used := {}
	for id: int in g.blds:
		var v: PackedInt32Array = g.blds[id].v
		if v[16] != 0:
			var way: Vector3 = (g.place(g.blds[v[16]].v[2], 0) + g.place(v[2], 0)) * 0.5
			var c: int = g.bridge.cell_at(way.x, way.z)
			check(g.bridge.on(c) == 0 and not used.has(c) and g.bridge.cell(c)[5] == 0, "the way of tube %d is free" % id)
			used[c] = true
	check(not used.is_empty(), "tubes stand")
	# Every center has the ground for all six barracks: what no barracks has yet is still free.
	for id: int in mine(R.K.COMBINING):
		var left: PackedInt32Array = g.bridge.spaces(g.blds[id].v[2])
		var stand: int = g.blds.values().filter(func(b: Dictionary) -> bool: return b.v[16] == id).size()
		var good := range(0, left.size(), 5).filter(func(i: int) -> bool: return left[i + 4] == 1).size()
		if good * 5 != left.size():
			for i in range(0, left.size(), 5):
				if left[i + 4] == 0:
					var cells: Array = [left[i + 1]] + Array(g.bridge.disc(left[i + 2], 1))
					print("space %d of center %d is not free, lane and cells [top, water, structure, farm]: %s" % [i / 5, id, cells.map(func(q: int) -> Array: return [g.bridge.cell(q)[1], g.bridge.cell(q)[2], g.bridge.on(q), g.bridge.cell(q)[8]])])
		check(good + stand == 6 or good * 5 == left.size(), "center %d: %d barracks and %d free spaces" % [id, stand, good])
		var firsts := range(0, left.size(), 5).filter(func(i: int) -> bool: return left[i + 3] == 0).size()
		check(firsts <= 3, "at most 3 spaces are open at once: %d" % firsts)
	fit()
	g.cam.jump(g.where(hall))
	g.cam.goal_dist = 13
	g.chosen = hall
	await wait(1.5)
	await shot("spaces")
	g.start_tool({kind = "place", what = R.K.MELEE, h = 1, level = -1})
	await wait(0.6)
	await shot("spaces_melee")
	g.end_tool()
	g.start_tool({kind = "place", what = R.K.COMBINING, h = 1, level = -1})
	g.cam.goal_dist = 24
	await wait(1.0)
	await shot("spaces_center")
	g.end_tool()


# A time tower in a city: its size, its growth with the crystals in it, and crystals in the ground.
func run_monument() -> void:
	const A := preload("res://scripts/art.gd")
	await city(3, func() -> bool: return not mine(R.K.TIME_TOWER).is_empty())
	var g: Node = main.game
	var id: int = mine(R.K.TIME_TOWER)[0]
	check(g.blds[id].v[19] == 19, "a time tower stands on %d cells" % g.blds[id].v[19])
	g.cam.edge = false
	var show := func(name: String, p: Vector3, d: float) -> void:
		g.cam.jump(p)
		g.cam.goal_dist = d
		await wait(1.5)
		await shot(name)
	await show.call("monument_site", g.blds[id].node.position, 16.0)
	main.bridge.pace(16)
	var end := Time.get_ticks_msec() + 150000
	while Time.get_ticks_msec() < end and g.blds.has(id) and g.blds[id].v[9] < 3:
		await wait(0.1)
	main.bridge.pace(1)
	check(g.blds.has(id) and g.blds[id].v[9] >= 3, "it stands and grows")
	await wait(2.0)
	var v: PackedInt32Array = g.blds[id].v
	var top: float = g.blds[id].node.position.y + g.blds[id].node.scale.y * (g.blds[id].node.mesh as Mesh).get_aabb().end.y
	check(absf(top - g.blds[id].node.position.y - A.monument(v[9])) < 0.1, "%d crystals, stage %d: %.1f cell widths high" % [g.own[id][8], v[9], top - g.blds[id].node.position.y])
	await show.call("monument_grown", g.blds[id].node.position + Vector3(0, 1.5, 0), 20.0)
	await show.call("monument_far", g.blds[id].node.position, 48.0)
	var size: Vector2i = g.bridge.size()
	var ground := range(size.x * size.y).filter(func(c: int) -> bool: return g.bridge.cell(c)[1] > 0 and g.bridge.cell(c)[10 + g.bridge.cell(c)[1]] == 4)
	print("cells with crystals on the surface: ", ground.size())
	if not ground.is_empty():
		var c: int = ground[0]
		await show.call("monument_ground", g.place(c, g.bridge.cell(c)[1]), 9.0)
	var at: Vector3 = g.blds[id].node.position
	var shards: Mesh = A.thing("shards")
	g.act(R.Op.DEMOLISH, [id])
	check(await until(func() -> bool: return g.things.values().any(func(n: Node) -> bool: return n is MeshInstance3D and n.mesh == shards), 5.0), "its ruins show the crystals")
	await show.call("monument_ruins", at, 12.0)


# How far each structure reaches beyond the cells on which it stands, in cell widths, for its solid
# parts from the ground to the height of a unit.
func fit() -> void:
	const A := preload("res://scripts/art.gd")
	var g: Node = main.game
	var c: int = g.bridge.cell_at(20.0, 20.0)
	for k in g.kinds.size():
		var foot: PackedInt32Array = g.bridge.footprint(k, c, 0)
		if foot.is_empty():
			continue
		var cells: Array = Array(foot).map(func(q: int) -> Vector2: return Vector2(g.place(q, 0).x, g.place(q, 0).z))
		var mid: Vector2 = cells.reduce(func(a: Vector2, q: Vector2) -> Vector2: return a + q, Vector2.ZERO) / cells.size()
		for uni in 2:
			var most := 0.0
			var room := INF
			for h in [1, 2, 3]:
				var m: ArrayMesh = A.structure(k, 0, h, 0, 0.0, false, uni == 1, false)
				if OS.get_environment("TURNS") != "":
					_turns(k, m, mid, cells, maxf(1.0, h * A.LH) + 0.3)
				for part: ArrayMesh in [m, m.get_meta("fine")] if m.has_meta("fine") else [m]:
					for v: Vector3 in part.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
						# What stands above the walls, such as flags, touches nobody.
						if v.y > maxf(1.0, h * A.LH) + 0.3:
							continue
						var q := Vector2(v.x, v.z)
						most = maxf(most, _beyond(mid + q, cells))
						var s := 1.0
						while _beyond(mid + q * s, cells) > 0.01:
							s -= 0.01
						room = minf(room, s)
			check(most <= 0.035, "%s stays on its cells: %.2f beyond, share that fits %.2f" % [g.kinds[k][0], most, room])
	# A time tower grows in height alone: every part of it, at any height, stays on its 19 cells.
	var tower: Array = Array(g.bridge.footprint(R.K.TIME_TOWER, c, 0)).map(func(q: int) -> Vector2: return Vector2(g.place(q, 0).x, g.place(q, 0).z))
	var middle: Vector2 = tower.reduce(func(a: Vector2, q: Vector2) -> Vector2: return a + q, Vector2.ZERO) / tower.size()
	for stage in 13:
		var m: ArrayMesh = A.structure(R.K.TIME_TOWER, 0, 5, 0, stage / 5.0)
		var beyond := -INF
		var far := 0.0
		for part: ArrayMesh in [m, m.get_meta("fine")] if m.has_meta("fine") else [m]:
			for v: Vector3 in part.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
				beyond = maxf(beyond, _beyond(middle + Vector2(v.x, v.z), tower))
				far = maxf(far, Vector2(v.x, v.z).length())
		check(tower.size() == 19 and beyond <= 0.0 and absf(far - A.REACH) < 0.01, "time tower, stage %d: %d cells, reaches %.2f from its middle, %.1f high" % [stage, tower.size(), far, m.get_aabb().end.y])


# The size at which a structure fits, for each turn: for the table LOT in art.gd.
func _turns(k: int, m: ArrayMesh, mid: Vector2, cells: Array, top: float) -> void:
	var out := []
	for t in 6:
		var s := 1.3
		for part: ArrayMesh in [m, m.get_meta("fine")] if m.has_meta("fine") else [m]:
			for v: Vector3 in part.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
				if v.y <= top:
					var q := Vector2(v.x, v.z).rotated(-deg_to_rad(t * 15.0))
					while _beyond(mid + q * s, cells) > 0.005:
						s -= 0.01
		out.append("%d: %.2f" % [t * 15, s])
	print("turns of kind %d: %s" % [k, ", ".join(out)])


func _beyond(p: Vector2, cells: Array) -> float:
	var out := INF
	for c: Vector2 in cells:
		var q := p - c
		out = minf(out, maxf(absf(q.x), maxf(absf(q.x * 0.5 + q.y * 0.8660254), absf(-q.x * 0.5 + q.y * 0.8660254))) - 0.5)
	return out


# A quick look at a settled city.
func run_look() -> void:
	await begin(1, 96)
	main.bridge.pace(60)
	await wait(8.0)
	main.bridge.pace(1)
	main.game.go_home()
	main.game.cam.goal_dist = 14
	await wait(1.0)
	print(R.clock(main.game.status[6]))
	await shot("look")


# ---- a person plays: every tool and order is used through the same functions as with a mouse ----

func point(cell: int, f := -1) -> void:
	var g: Node = main.game
	g.cam.jump(g.place(cell, g.bridge.cell(cell)[1]))
	await wait(0.3)
	g.mouse_override = g.cam.unproject_position(g.place(cell, f if f >= 0 else g.bridge.cell(cell)[1]))
	g.look_under_mouse()


func key(k: Key) -> void:
	for down in [true, false]:
		var e := InputEventKey.new()
		e.keycode = k
		e.physical_keycode = k
		e.pressed = down
		Input.parse_input_event(e)


func click(cell: int, f := -1) -> void:
	await point(cell, f)
	main.game.draw_tool()
	await wait(0.4)
	if main.game.tool.is_empty():
		main.game.click_at(main.game.mouse(), false)
	else:
		main.game.use_tool(false)


func press(slot: int) -> void:
	main.game.card_dirty = false
	main.hud._card()
	main.hud._press(slot)


func mine(kind: int) -> Array:
	var g: Node = main.game
	return g.blds.keys().filter(func(b: int) -> bool: return g.blds[b].v[0] == kind and g.blds[b].v[1] == g.player)


func men(kind: int) -> Array[int]:
	var g: Node = main.game
	var out: Array[int] = []
	for u: int in g.units:
		if g.units[u].v[0] == g.player and g.units[u].v[1] == kind:
			out.append(u)
	return out


# The computer builds a city for the person, then the person takes over.
func run_play() -> void:
	await city(2, func() -> bool:
		if main.game.has(R.T.QUARRY):
			main.game.act(R.Op.RESEARCH, [R.T.TIME_TOWER])
		return ready_made(R.K.TIME_TOWER))
	var g: Node = main.game
	var h: Node = main.hud
	check(ready_made(R.K.TIME_TOWER), "a time tower stands")
	if failed:
		return
	g.go_home()
	var home: int = g.blds[mine(R.K.CENTER)[0]].v[2]
	# Select workers with a box around everything on the screen.
	var ws := men(0)
	g.choose(ws.slice(0, 3))
	await wait(0.3)
	await shot("play_workers")
	check(h.slots[0].text.begins_with("Build"), "the card of workers is shown")
	# A tower through the build page.
	press(0)
	press(6)
	check(g.tool.get("kind", "") == "place", "the tool for a tower starts")
	# The spaces of the combining centers are kept for barracks.
	var kept := {}
	for id: int in mine(R.K.COMBINING):
		var v: PackedInt32Array = g.bridge.spaces(g.blds[id].v[2])
		for i in range(0, v.size(), 5):
			for c: int in g.bridge.disc(v[i + 2], 3):
				kept[c] = true
	var spot := -1
	for c: int in g.bridge.disc(home, 26):
		if g.bridge.dist(c, home) > 5 and not kept.has(c) and Array(g.bridge.disc(c, 2)).all(func(q: int) -> bool: return g.bridge.on(q) == 0 and g.bridge.cell(q)[1] == g.bridge.cell(c)[1] and g.bridge.cell(q)[2] == 0 and g.bridge.cell(q)[8] == 0 and g.bridge.cell(q)[5] == 0):
			spot = c
			break
	check(spot >= 0, "a free place exists")
	await point(spot)
	check(g.hover.size() == 3 and g.hover[0] == spot, "the ray meets the cell under the mouse")
	await wait(0.5)
	await shot("play_tower")
	var n := mine(R.K.TOWER).size()
	await click(spot)
	await wait(0.6)
	check(mine(R.K.TOWER).size() == n + 1, "the site of the tower stands: " + str(g.tool.get("text", "")))
	# Dig a tunnel from the surface.
	g.choose(ws.slice(0, 3))
	g.start_tool({kind = "tunnel", w = 1, h = 2, floor = 7, mine = true})
	var far: int = g.bridge.disc(spot, 6)[-1]
	await click(spot)
	g.tool.floor = clampi(g.bridge.cell(spot)[1] - 4, 0, 14)
	await point(far)
	await wait(0.3)
	await shot("play_tunnel")
	await click(far)
	g.finish_tunnel()
	await wait(0.6)
	check(g.table(R.It.JOB).size() > 0, "the tunnel is ordered")
	h.open("research")
	await wait(0.4)
	await shot("play_research")
	h.open("trade")
	await wait(0.6)
	await shot("play_trade")
	h.open("players")
	await wait(0.3)
	h.open("workers")
	await wait(0.3)
	await shot("play_windows")
	h.open("rewind")
	await wait(0.3)
	h.close()
	main.bridge.save()
	await wait(0.6)
	check(DirAccess.get_files_at(main.SAVES).size() > 0, "the match is saved")
	var before: int = g.tick
	g.act(R.Op.REWIND, [20])
	var least := [before]
	await until(func() -> bool:
		least[0] = mini(least[0], g.tick)
		return least[0] < before - 200)
	await shot("play_rewind")
	check(least[0] < before - 200, "the match went back: update %d, then %d" % [before, least[0]])


# Spies, a charge drawn in three dimensions, walls, level views.
func run_spy() -> void:
	await city(2, func() -> bool:
		var g: Node = main.game
		if g.has(R.T.QUARRY):
			g.act(R.Op.RESEARCH, [R.T.TIME_TOWER])
		if ready_made(R.K.TIME_TOWER):
			# What the city gathers from now on is for the spy, and all kinds of work are on.
			g.act(R.Op.AUTO, [0])
			g.act(R.Op.OFF, [0])
			g.act(R.Op.RESEARCH, [R.T.SHAPED])
			for k: int in mine(R.K.COMBINING):
				g.act(R.Op.UPGRADE, [k])
				if g.own.has(k) and g.blds[k].v[15] == 1 and men(2).is_empty() and g.own[k][31] == 0:
					g.act(R.Op.PRODUCE, [k, 2, 0, 0, 0, 1])
		return not men(2).is_empty() and g.has(R.T.SHAPED), 1500)
	var g: Node = main.game
	var h: Node = main.hud
	check(not men(2).is_empty(), "a spy was made")
	if men(2).is_empty():
		return
	g.go_home()
	g.choose([men(2)[0]] as Array[int])
	await wait(0.3)
	h.open_designer(men(2)[0])
	await wait(0.3)
	# Draw a shape: a hook over three levels, and save it.
	var d: Node = h.designer
	d.clear()
	for l in 3:
		d.level = -l
		d.painting = 1
		d.brush = 1
		d._dab(Vector2i(l * 2, -l))
	d.painting = 0
	d.name_box.text = "Hook"
	d.save()
	await wait(0.4)
	await shot("spy_designer")
	check(FileAccess.get_file_as_string("user://charges.json").contains("Hook"), "the design is saved")
	d._use()
	await wait(0.3)
	check(g.tool.get("kind", "") == "charge", "the charge is in the hand")
	var home: int = g.blds[mine(R.K.CENTER)[0]].v[2]
	var spot := -1
	for c: int in g.bridge.disc(home, 26):
		if g.bridge.dist(c, home) > 6 and g.bridge.cell(c)[1] > 3 and Array(g.bridge.disc(c, 5)).all(func(q: int) -> bool: return g.bridge.on(q) == 0 and g.bridge.cell(q)[2] == 0) and Array(g.bridge.disc(c, 2)).all(func(q: int) -> bool: return g.bridge.cell(q)[1] == g.bridge.cell(c)[1]):
			spot = c
			break
	check(spot >= 0, "a free place exists")
	var top: int = g.bridge.cell(spot)[1]
	await point(spot)
	await wait(0.3)
	await shot("spy_place")
	check(g.hover.size() == 3 and g.hover[0] == spot, "the ray meets the place of the charge")
	await click(spot)
	await wait(0.5)
	check(g.table(R.It.CHARGE).size() == 1, "the charge is ordered")
	main.bridge.pace(4)
	for i in 24:
		await wait(0.5)
		if g.bridge.cell(spot)[1] < top:
			break
	main.bridge.pace(1)
	print("spy ", g.units[men(2)[0]].v if not men(2).is_empty() else "is dead", "  charges ", g.table(R.It.CHARGE))
	await shot("spy_blast")
	check(g.bridge.cell(spot)[1] < top, "the ground is gone: level %d, then %d" % [top, g.bridge.cell(spot)[1]])
	# A ring of walls around the hole.
	g.choose([] as Array[int])
	g.start_tool({kind = "wall", h = 2, th = 4, depth = 1})
	var ring := [spot + 6, spot + 6 + 80 * 6, spot - 80 * 4]
	for c: int in ring:
		await click(c)
	await point(ring[0])
	g.draw_tool()
	await shot("spy_wall")
	g.finish_wall(true)
	await wait(0.6)
	print(mine(R.K.WALL).size(), " wall sites")
	g.show_level(-1)
	await wait(1.0)
	await shot("spy_level")
	g.show_level(99)


# Two programs in one match: run_host opens it, run_guest joins it over TCP.
func run_host() -> void:
	main.hosting = true
	check(main.bridge.host("Hostess", 1, 72, 10, PackedInt32Array([0, 0, 0, 0]), 24710), "the match is open")
	main.lobby_page()
	for i in 80:
		await wait(0.5)
		if main.lobby.seats.size() == 2 and main.lobby.seats[1][0][3] == 1:
			break
	check(main.lobby.seats[1][1] == "Guest" and main.lobby.seats[1][0][3] == 1, "the guest appears on the waiting page and is ready")
	main.bridge.talk("Welcome")
	await wait(0.5)
	await shot("lobby_host")
	main.bridge.begin()
	await _online()


func run_guest() -> void:
	main.hosting = false
	main.set_up.name = "Guest"
	main.join_page()
	# The page finds the match without an address.
	var button: Button = null
	for i in 60:
		await wait(0.5)
		for b: Node in main.ui.find_children("*", "Button", true, false):
			if b.text.begins_with("Hostess"):
				button = b
		if button != null:
			break
	check(button != null, "the open match is found")
	if button == null:
		return
	await shot("join")
	button.pressed.emit()
	for i in 20:
		await wait(0.25)
		if main.lobby.mine == 1:
			break
	check(main.lobby.mine == 1, "the guest has a seat")
	main.bridge.ready(true)
	main.bridge.talk("Hello")
	await wait(0.3)
	await shot("lobby_guest")
	await _online()


func _online() -> void:
	for i in 24:
		await wait(0.5)
		if main.game != null and main.game.status.size() > 6 and main.game.tick > 20:
			break
	check(main.game != null and main.game.tick > 20, "the match runs")
	if main.game == null:
		return
	var g: Node = main.game
	print("seat ", g.player)
	g.act(R.Op.CHAT, [-1], "hello from %d" % g.player)
	g.act(R.Op.AUTO, [1])
	await wait(12.0)
	print("update ", g.tick, "  units ", men(0).size())
	check(men(0).size() > 0, "own workers are there")
	await shot("online_%d" % g.player)


# Opens the newest saved match and goes on with it.
func run_restore() -> void:
	var files := Array(DirAccess.get_files_at(main.SAVES)).filter(func(f: String) -> bool: return f.ends_with(".match"))
	files.sort()
	check(not files.is_empty(), "a saved match exists")
	main.hosting = true
	check(main.bridge.restore("Tester", FileAccess.get_file_as_bytes(main.SAVES + "/" + files[-1]), 0), "the match opens: " + str(main.bridge.error))
	main.play()
	for i in 240:
		await wait(0.5)
		if main.game.started and main.game.tick > 0:
			break
	var t: int = main.game.tick
	await wait(2.0)
	check(t > 2000 and main.game.tick > t, "it goes on from update %d to %d" % [t, main.game.tick])
	check(main.game.blds.size() > 5, "%d structures stand" % main.game.blds.size())
	await shot("restored")


# The newest saved match as a recording: speed, a jump back, another player.
func run_watch_saved() -> void:
	var files := Array(DirAccess.get_files_at(main.SAVES)).filter(func(f: String) -> bool: return f.ends_with(".match"))
	files.sort()
	check(not files.is_empty(), "a saved match exists")
	check(main.bridge.watch("Tester", FileAccess.get_file_as_bytes(main.SAVES + "/" + files[-1])), "the recording opens: " + str(main.bridge.error))
	main.play()
	await wait(4.0)
	var g: Node = main.game
	check(g.recording != null and g.tick < 600, "it starts at the start: update %d" % g.tick)
	if g.recording == null:
		return
	main.bridge.pace(16)
	await wait(6.0)
	var t: int = g.tick
	check(t > 600, "16 times the speed: update %d" % t)
	await shot("recording")
	main.bridge.pace(0)
	main.bridge.go_to(300)
	await wait(3.0)
	check(g.tick < 320 and g.recording.last[0] == 300, "back at update %d" % g.tick)
	main.bridge.sit(1)
	await wait(2.0)
	check(g.player == 1 and g.recording.last[3] == 1, "the view of the other player")
	await shot("recording_other")


# The first minutes of a new player: the guide leads from the city center onward.
func run_guide() -> void:
	await begin(0, 80, 2)
	var g: Node = main.game
	var h: Node = main.hud
	await wait(1.5)
	check(h.guide.visible and h.guide_text.text.begins_with("Look for trees"), "the first step is the landing")
	check(g.pilots().size() == 1, "the glider is selected")
	var a: Vector3 = g.units[g.pilots()[0]].node.position
	check(Vector2(a.x - g.cam.target.x, a.z - g.cam.target.z).length() < 3.0, "the view follows the glider")
	await shot("guide_start")
	# South with the key. The glider needs a moment to turn; then it no longer moves sideways.
	key(KEY_S)
	await wait(0.8)
	a = g.units[g.pilots()[0]].node.position
	await wait(1.6)
	var b: Vector3 = g.units[g.pilots()[0]].node.position
	check(b.z > a.z + 2.0 and absf(b.x - a.x) < 1.5, "S flies south: %s, %s" % [a, b])
	# A right click towards the half of the map with more room: at the edge a glider turns back.
	var way := 1.0 if b.x < 40.0 else -1.0
	g.mouse_override = g.cam.unproject_position(b + Vector3(9 * way, 0, 1))
	g.look_under_mouse()
	g.smart()
	await wait(2.0)
	var c: Vector3 = g.units[g.pilots()[0]].node.position
	check((c.x - b.x) * way > 2.0, "a right click to the side flies there: %s, %s" % [b, c])
	key(KEY_E)
	await wait(1.5)
	check(g.me[16] == 1 and men(0).size() == 3, "E lands, and 3 workers stand there")
	check(h.guide_text.text.begins_with("Place a city center"), "the next step is the city center")
	check(h.slots[0].get_theme_color("font_color") != load("res://scripts/look.gd").BAD, "the first city center is shown as free")
	await shot("guide_landed")
	var seen := {}
	g.act(R.Op.AUTO, [1])
	main.bridge.pace(32)
	# The end is a time of the match: a slow machine reaches it later and then shows the same steps.
	for i in 90:
		await wait(1.0)
		seen[h.guide_text.text] = R.clock(g.status[6])
		if g.status[6] >= 1700 or g.status[4] != 0:
			break
	for t: String in seen:
		print(seen[t], "  ", t)
	check(seen.size() >= 6, "%d steps were shown one after another" % seen.size())
	h.pause_menu()
	await wait(0.4)
	await shot("guide_menu")


# A volume to dig that begins on the land and ends in a lake lets the water in; one beside the lake
# says how much deeper it has to be.
func _channel(g: Node) -> void:
	var size: Vector2i = g.bridge.size()
	for c in size.x * size.y:
		if g.water_level(c) < 0:
			continue
		for i in 6:
			var bank: int = g.bridge.neighbour(c, i)
			var land: int = g.bridge.neighbour(bank, i) if bank >= 0 else -1
			if land < 0 or [bank, land].any(func(q: int) -> bool: return g.water_level(q) >= 0 or g.bridge.cell(q)[1] <= g.water_level(c) or g.bridge.on(q) != 0):
				continue
			var top: int = g.bridge.cell(land)[1]
			var lake: int = g.water_level(c)
			g.start_tool({kind = "dig", deep = 1, mine = true})
			g.tool.points = [land, c]
			var d: Dictionary = g.volume()
			check(d.get(land, 0) >> lake & 1 == 1 and d.get(bank, 0) >> lake & 1 == 1, "a channel from the land into the lake is deep enough")
			check(g.tool.real == top - lake and g.water_text(d).contains("passes"), "%d levels deep:%s" % [g.tool.real, g.water_text(d)])
			g.tool.points = [land, bank]
			g.tool.deep = top - lake + 1
			check(g.water_text(g.volume()).contains("runs in"), "a pit beside the lake below its surface:" + g.water_text(g.volume()))
			if g.bridge.cell(bank)[1] - lake > 1:
				g.tool.deep = 1
				check(g.water_text(g.volume()).contains("stays out"), "a pit above it:" + g.water_text(g.volume()))
			g.end_tool()
			return
	check(false, "a lake with a bank is known")


# Pictures of a forest, bushes, water and deposits, and the cost of a picture.
func run_nature() -> void:
	await begin(1, 80, 2)
	var g: Node = main.game
	main.bridge.pace(64)
	await wait(9.0)
	main.bridge.pace(1)
	g.arriving = false
	var p: PackedFloat32Array = g.bridge.plants()
	var n := [0, 0, 0, 0]
	for i in range(0, p.size(), 5):
		n[int(p[i + 3])] += 1
	while not g.land.plants_wait.is_empty():
		await get_tree().process_frame
	p = g.bridge.plants()
	n = [0, 0, 0, 0]
	for i in range(0, p.size(), 5):
		n[int(p[i + 3])] += 1
	print("bushes and trees known: ", n)
	var drawn := [0, 0, 0]
	for list: Array in g.land.plants:
		for i in 3:
			if list[i] != null:
				drawn[i] += list[i].multimesh.instance_count
	print("drawn: ", drawn)
	check(drawn[0] + drawn[1] == n[1] + n[2] + n[3] and drawn[2] == n[0] and drawn[0] > 0 and drawn[1] > 0, "every known tree and bush is drawn")
	_channel(g)
	# The cell with the most trees around it.
	var best := Vector3.ZERO
	var most := -1
	for i in range(0, p.size(), 5):
		if p[i + 3] < 1.0:
			continue
		var k := 0
		for j in range(0, p.size(), 5):
			if absf(p[i] - p[j]) < 5.0 and absf(p[i + 2] - p[j + 2]) < 5.0 and p[j + 3] >= 1.0:
				k += 1
		if k > most:
			most = k
			best = Vector3(p[i], p[i + 1], p[i + 2])
	for d: Array in [["forest", 26.0, 0.95], ["forest_near", 11.0, 0.6], ["wide", 60.0, 0.95]]:
		g.cam.jump(best)
		g.cam.goal_dist = d[1]
		g.cam.dist = d[1]
		g.cam.pitch = d[2]
		await cost(d[0])
	g.cam.pitch = 0.95
	var wide: int = g.bridge.size().x
	var a: Image = g.land.tex_a.get_image()
	var b: Image = g.land.tex_b.get_image()
	for i in wide * g.bridge.size().y:
		if b.get_pixel(i % wide, i / wide).g8 & 8 and a.get_pixel(i % wide, i / wide).r8 == 2:
			g.cam.goal_dist = 11.0
			g.cam.jump(g.place(i, g.bridge.cell(i)[1]))
			await wait(1.0)
			await shot("water")
			break


# The processor time of this program so far in ms, on Linux: it depends less on what else runs.
func cpu() -> float:
	var f := FileAccess.open("/proc/self/stat", FileAccess.READ)
	if f == null:
		return 0.0
	var a := f.get_line().get_slice(") ", 1).split(" ")
	return (a[11].to_int() + a[12].to_int()) * 10.0


# The middle time of 30 pictures, the processor time of one, and what a picture holds. The
# processor time is the least of 6 parts, because other programs only make it larger.
func cost(name: String) -> void:
	await wait(0.6)
	var times := []
	var least := 1e9
	for part in 6:
		var used := cpu()
		for i in 5:
			var t := Time.get_ticks_usec()
			await get_tree().process_frame
			times.append((Time.get_ticks_usec() - t) / 1000.0)
		least = minf(least, (cpu() - used) / 5.0)
	times.sort()
	print("%-12s %6.1f ms  %6.1f ms processor  %4d calls  %7d triangles" % [name, times[15], least, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)])
	await shot(name)


# The same picture of the same saved match, held still: the cost of a picture. The first run on a
# machine plays the match and keeps it, so that two versions of the game can be compared.
func run_bench() -> void:
	if not await bench_match():
		return
	var g: Node = main.game
	# The place with the most stone, metal and crystals on the surface.
	var size: Vector2i = g.bridge.size()
	var rocky := func(c: int) -> int: return Array(g.bridge.disc(c, 6)).filter(func(q: int) -> bool:
		var x: PackedInt32Array = g.bridge.cell(q)
		return x[1] > 0 and x[10 + x[1]] in [2, 3, 4]).size()
	var most := 0
	var where := 0
	for c in range(0, size.x * size.y, 7):
		if rocky.call(c) > most:
			most = rocky.call(c)
			where = c
	for on: bool in [false, true]:
		g.land.solid = on
		print("stone, metal and crystals ", "as solid shapes" if on else "painted")
		for d: Array in [["city", 26.0], ["wide", 60.0], ["near", 12.0]]:
			g.go_home()
			g.cam.goal_dist = d[1]
			await wait(1.5)
			await cost(d[0])
		g.cam.jump(Vector3(8, 5, 20))
		g.cam.goal_dist = 26.0
		await wait(1.5)
		await cost("forest")
		g.cam.jump(g.place(where, 8))
		await wait(1.5)
		await cost("rocks")
	print("%d of 127 cells at \"rocks\" are stone, metal or crystals" % most)
	var t := Time.get_ticks_usec()
	for i in g.land.ground.size():
		g.bridge.mesh(i, 0, 0x7FFF)
	print("all %d chunks: %.1f ms" % [g.land.ground.size(), (Time.get_ticks_usec() - t) / 1000.0])


func bench_match() -> bool:
	const FILE := "user://bench.match"
	if not FileAccess.file_exists(FILE):
		await begin(1, 80, 2)
		main.bridge.pace(64)
		while main.game.status[6] < 780:
			await get_tree().process_frame
		main.bridge.pace(1)
		main.game.act(R.Op.PAUSE, [])
		await wait(1.0)
		main.hud.save_match.emit()
		await wait(2.0)
		var files := Array(DirAccess.get_files_at(main.SAVES)).filter(func(f: String) -> bool: return f.ends_with(".match"))
		files.sort()
		DirAccess.copy_absolute(ProjectSettings.globalize_path(main.SAVES + "/" + files[-1]), ProjectSettings.globalize_path(FILE))
		print("the match is kept: start the run again")
		return false
	main.hosting = true
	main.bridge.restore("Tester", FileAccess.get_file_as_bytes(FILE), 0)
	main.play()
	var g: Node = main.game
	for i in 240:
		await wait(0.5)
		if g.started and g.tick > 0:
			break
	if g.status[0] < 0:
		g.act(R.Op.PAUSE, [])
	await wait(3.0)
	g.cam.edge = false
	g.arriving = false
	print("tick ", g.tick, " units ", g.units.size(), " structures ", g.blds.size())
	return true


# Fire, debris, dust, water and the three levels of graphics.
func run_effects() -> void:
	await bench_match()
	var g: Node = main.game
	var c := -1
	for i in g.bridge.size().x * g.bridge.size().y:
		if g.bridge.cell(i)[1] > 3 and c < 0 and g.bridge.on(i) != 0:
			c = i
	g.cam.goal_dist = 14.0
	await point(c)
	g.event(PackedInt32Array([3, c, 200, 60]), "")
	await wait(0.05)
	check(g.bits.visible, "an explosion throws pieces")
	for i in 5:
		await wait(0.12)
		await shot("blast%d" % i)
	await wait(3.5)
	check(not g.bits.visible, "the pieces are gone after their time")
	var wet := -1
	var look: Image = g.land.tex_b.get_image()
	for i in g.bridge.size().x * g.bridge.size().y:
		if look.get_pixel(i % g.bridge.size().x, i / g.bridge.size().x).g8 & 8:
			wet = i
			break
	if wet >= 0:
		g.cam.goal_dist = 9.0
		await point(wet)
		await wait(1.0)
		await shot("water")
	g.go_home()
	g.cam.goal_dist = 14.0
	for i in 3:
		load("res://scripts/quality.gd").use(i, get_viewport(), g.sun, g.env)
		await cost("quality%d" % i)


# Every structure, thing and figure in rows above the map, and every movement of a figure.
func run_gallery() -> void:
	await begin(0, 40, 2)
	var g: Node = main.game
	g.arriving = false
	main.hud.visible = false
	main.hud.process_mode = Node.PROCESS_MODE_DISABLED
	g.set_process(false)
	var A: GDScript = load("res://scripts/art.gd")
	var root := Node3D.new()
	root.position = Vector3(5, 60, 5)
	g.add_child(root)
	var ground := MeshInstance3D.new()
	ground.mesh = PlaneMesh.new()
	ground.mesh.size = Vector2(200, 200)
	var grey := StandardMaterial3D.new()
	grey.albedo_color = Color(0.30, 0.30, 0.30)
	ground.material_override = grey
	root.add_child(ground)
	g.cam.limit = Vector2(200, 200)
	var show := func(m: Mesh, p: Vector3, mat: Array) -> MeshInstance3D:
		var n := MeshInstance3D.new()
		A.dress(n, m, mat)
		n.position = p
		root.add_child(n)
		return n
	var look := func(name: String, p: Vector3, dist: float, pitch: float) -> void:
		g.cam.jump(root.position + p)
		g.cam.goal_dist = dist
		g.cam.dist = dist
		g.cam.pitch = pitch
		g.sun.directional_shadow_max_distance = dist * 2.4
		await wait(0.3)
		await shot(name)
	var count := func(what: String, m: ArrayMesh) -> void:
		print("%-24s %5d triangles" % [what, m.surface_get_array_index_len(0) / 3] + ("  and %d in details" % (m.get_meta("fine").surface_get_array_index_len(0) / 3) if m.has_meta("fine") else ""))
	# Structures: every kind in two rows.
	var kinds := [[0, 3], [7, 2], [17, 1], [4, 2], [5, 2], [6, 2], [9, 2], [10, 2], [11, 2], [12, 2], [13, 2], [14, 2], [15, 1], [7, 2]]
	for i in kinds.size():
		var m: ArrayMesh = A.structure(kinds[i][0], i % 5, kinds[i][1], 0, 0.0, false, i == 13)
		count.call("structure %d" % kinds[i][0], m)
		show.call(m, Vector3(i % 5 * 3.6, 0, i / 5 * 3.8), [1.0, 0.0, 1.0, false, 1])
	for i in 3:
		await look.call("structures%d" % i, Vector3(7.2, 0.8, i * 3.8), 13.0, 0.62)
	await look.call("structures_all", Vector3(7.2, 0, 3.8), 24.0, 0.95)
	# The time tower at four stages, a city center beside it, and what is left of one.
	for i in 4:
		var m: ArrayMesh = A.structure(17, 0, 5, 0, [0, 4, 8, 12][i] / 5.0)
		count.call("time tower, stage %d" % [0, 4, 8, 12][i], m)
		show.call(m, Vector3(i * 6.0, 0, 70), [1.0, 0.0, 1.0, false, 1])
	show.call(A.structure(0, 0, 3), Vector3(-5, 0, 70), [1.0, 0.0, 1.0, false, 1])
	show.call(A.thing("shards"), Vector3(4.0, 0, 76), [1.0, 0.0, 1.0, false, 1])
	show.call(A.thing("crystal"), Vector3(7.0, 0, 76), [1.0, 0.0, 1.0, false, 1])
	await look.call("monuments", Vector3(7, 4.0, 70), 30.0, 0.45)
	await look.call("monument_near", Vector3(0, 2.0, 70), 11.0, 0.5)
	await look.call("shards", Vector3(5.2, 0.5, 76), 8.0, 0.7)
	# Towers of every height, a launchpad, and a ring of walls with a gate and a sluice.
	for i in 6:
		var m: ArrayMesh = A.structure(1, i, i + 1, 0, 0.0, i == 3, false, i == 3)
		count.call("tower %d" % (i + 1), m)
		show.call(m, Vector3(i * 2.8, 0, 14), [1.0, 0.0, 1.0, false, 1])
	await look.call("towers", Vector3(7, 1.2, 14), 15.0, 0.62)
	for i in 7:
		var kind: int = [2, 2, 3, 2, 16, 2, 2][i]
		show.call(A.structure(kind, 0, 2, 9 if i > 0 else 9 | 8 << 6, 0.6 if i == 2 else 0.0), Vector3(i, 0, 18), [1.0, 0.0, 1.0, false, 1])
		show.call(A.structure(2, 1, 1 + i % 3, 9), Vector3(8 + i, 0, 18), [1.0, 0.0, 1.0, false, 1])
	show.call(A.structure(1, 0, 3), Vector3(-2, 0, 18), [1.0, 0.0, 1.0, false, 1])
	for i in 64:
		if i == 0 or (i & 3) == 3 or i in [1, 2, 9, 5, 15, 31, 63]:
			show.call(A.structure(2, 3, 1, i), Vector3(7 + (i % 16) * 0.9, 0, 21 + (i / 16) * 1.5), [1.0, 0.0, 1.0, false, 1])
	count.call("wall 2", A.structure(2, 0, 2, 9))
	count.call("gate 2", A.structure(3, 0, 2, 9))
	await look.call("walls", Vector3(3, 0.5, 18), 9.0, 0.6)
	await look.call("walls_b", Vector3(9, 0.5, 20), 17.0, 0.8)
	# Building sites, damage, things.
	for i in 5:
		var k: Array = [[0, 3], [1, 3], [4, 2], [13, 2], [17, 5]][i]
		var n: Node3D = show.call(A.structure(k[0], i, k[1]), Vector3(i * 3.6, 0, 28), [1.0, 0.0, 0.2 + 0.18 * i, false, k[1]])
		if A.has_method("scaffold"):
			var s := MeshInstance3D.new()
			s.mesh = A.scaffold(7, k[1])
			s.material_override = A.material(1.0, 0.0, 1.0, false, 1, false)
			n.add_child(s)
	await look.call("sites", Vector3(7, 1.0, 28), 13.0, 0.7)
	for i in 5:
		show.call(A.structure([0, 1, 4, 13, 12][i], i, [3, 3, 2, 2, 2][i]), Vector3(i * 3.6, 0, 32), [1.0, 0.2 + 0.2 * i, 1.0, false, 1])
	await look.call("damage", Vector3(7, 1.0, 32), 13.0, 0.7)
	var names := ["food", "timber", "stone", "metal", "crystal", "ruin", "charge", "shot0", "shot1", "shot2", "portal", "worm"]
	for i in names.size():
		count.call(names[i], A.thing(names[i]))
		show.call(A.thing(names[i]), Vector3(i * 1.3 + (2.0 if i > 10 else 0.0), 0.0 if i < 7 or i > 9 else 0.6, 36), [1.0, 0.0, 1.0, true, 1])
	for i in 6:
		show.call(A.glider(i, i + 1), Vector3(i * 2.6, 1.0, 39), [1.0, 0.0, 1.0, false, 1])
	await look.call("things", Vector3(4, 0.5, 36), 9.0, 0.7)
	await look.call("things_b", Vector3(9, 0.5, 37.5), 15.0, 0.8)
	# Figures: [kind, soldiers, load], and the poses each can take.
	var far := [false]
	var put := func(kind: int, n: Array, load_kind: int, p: Vector3, turn: float, pose: Color) -> void:
		var m: ArrayMesh = A.figure(kind, n, 0 if kind != 3 else 255, load_kind, far[0])
		var c: MultiMeshInstance3D = g._crowd(m, true)
		g._room(c.multimesh, 1)
		c.multimesh.set_instance_transform(0, Transform3D(Basis(Vector3.UP, turn), root.position + p))
		c.multimesh.set_instance_custom_data(0, pose)
	var list := [[0, [0, 0, 0], -1], [0, [0, 0, 0], 0], [0, [0, 0, 0], 2], [2, [1, 0, 0], -1], [4, [0, 0, 0], -1], [1, [1, 0, 0], -1], [1, [0, 1, 0], -1], [1, [0, 0, 1], -1], [1, [1, 1, 0], -1], [1, [1, 0, 1], -1], [1, [0, 1, 1], -1], [1, [1, 1, 1], -1], [1, [4, 0, 0], -1], [1, [0, 5, 0], -1], [1, [0, 0, 6], -1], [1, [2, 2, 2], -1], [3, [2, 1, 0], -1]]
	for i in list.size():
		var l: Array = list[i]
		var x: float = i * 1.05 if i < 12 else 12.6 + (i - 12) * 2.0
		count.call("figure %d %s" % [l[0], l[1]], A.figure(l[0], l[1], 0, l[2]))
		count.call("  from far", A.figure(l[0], l[1], 0, l[2], true))
		put.call(l[0], l[1], l[2], Vector3(x, 0, 46), 0.35, Color(i, 0, 0, 1))
		far[0] = true
		put.call(l[0], l[1], l[2], Vector3(x, 0, 52.5), 0.35, Color(i, 0, 0, 1))
		put.call(l[0], l[1], l[2], Vector3(x, 0, 54), PI - 0.6, Color(i, 0.55, 0, 1))
		far[0] = false
		put.call(l[0], l[1], l[2], Vector3(x, 0, 49), PI - 0.6, Color(i, 0.55, 0, 1))
	await look.call("figures", Vector3(2.6, 0.4, 46), 4.6, 0.3)
	await look.call("figures_b", Vector3(8.2, 0.5, 46), 5.2, 0.3)
	await look.call("figures_c", Vector3(17, 1.4, 46), 11.0, 0.3)
	await look.call("figures_back", Vector3(4.5, 0.5, 49), 7.0, 0.4)
	await look.call("figures_far", Vector3(8, 0, 53), 18.0, 0.95)
	await look.call("figures_far_near", Vector3(8, 0.4, 52.5), 6.0, 0.4)
	await look.call("figures_rts", Vector3(8, 0, 47), 18.0, 0.95)
	# Movements: a row for each, the same figure at 8 moments.
	var acts := [["walk", 0, [0, 0, 0], 0], ["dig", 0, [0, 0, 0], 1], ["chop", 0, [0, 0, 0], 5], ["hammer", 0, [0, 0, 0], 6], ["shovel", 0, [0, 0, 0], 10], ["gather", 0, [0, 0, 0], 7], ["crank", 0, [0, 0, 0], 11], ["climb", 0, [0, 0, 0], 4],
		["whip", 1, [1, 0, 0], 2], ["staff", 1, [0, 1, 0], 2], ["bow", 1, [0, 0, 1], 2], ["brute", 1, [1, 1, 1], 2], ["march", 1, [1, 0, 0], 0], ["death", 1, [0, 0, 1], 9]]
	for a in acts.size():
		var t: Array = acts[a]
		for i in 8:
			var y := i / 8.0
			var walks: bool = t[3] == 0
			# A phase that spreads the figures over one turn of the movement.
			put.call(t[1], t[2], -1, Vector3(20 + i * 1.1, 0, 60 + a * 1.6), 0.9, Color(i * TAU / 8.0, 0.55 if walks else (y if t[3] in [2, 9] else 0.0), t[3], 1))
	for i in 5:
		await look.call("moves%d" % i, Vector3(24, 0.3, 61.0 + i * 4.8), 8.0, 0.55)


# The interface with real events of the mouse and the keyboard, in the match of `bench`.
func run_interface() -> void:
	if not await bench_match():
		return
	var g: Node = main.game
	var h: Node = main.hud
	g.act(R.Op.RESUME, [])
	g.act(R.Op.AUTO, [0])
	await wait(0.6)
	apart("nothing selected")
	whole("the match")
	await shot("if_match")
	# Production: a button that is held over many frames of the server still works.
	var home: int = mine(R.K.CENTER)[0]
	g.cam.jump(g.where(home))
	await wait(0.4)
	await mouse(spot_of(home))
	check(g.chosen == home, "a click selects the city center")
	while g.own[home][31] > 0:
		g.act(R.Op.UNQUEUE, [home, 0])
		await wait(0.3)
	var frames: int = g.tick
	await press_text("Worker\n", 0.8)
	check(g.tick > frames + 6, "the button was held over %d updates" % (g.tick - frames))
	check(await until(func() -> bool: return g.own[home][31] == 1), "a held click on Worker orders 1 worker: %d in the queue" % g.own[home][31])
	g.act(R.Op.PRODUCE, [home, 0, 0, 0, 0, 5])
	await wait(0.6)
	await shot("if_queue")
	apart("a structure selected")
	check(h.queue_row.get_child_count() == g.own[home][31] and g.own[home][31] > 3, "the queue shows %d workers" % g.own[home][31])
	# The click falls in the first half of an item, so that no finished item is counted for it.
	await until(func() -> bool: return g.own[home][36] < 40, 20.0)
	var had: int = g.own[home][31]
	var made: int = g.own[home][36]
	await mouse((h.queue_row.get_child(-1) as Button).get_global_rect().get_center(), MOUSE_BUTTON_LEFT, 0.8)
	check(g.own[home][31] == had - 1 and g.own[home][36] >= made, "a held click takes an item off the queue, %d to %d, while the first went from %d %% to %d %%" % [had, g.own[home][31], made, g.own[home][36]])
	# The rally point.
	var c: int = g.bridge.disc(g.blds[home].v[2], 6)[-1]
	await mouse(g.cam.unproject_position(g.place(c, g.bridge.cell(c)[1])), MOUSE_BUTTON_RIGHT)
	check(await until(func() -> bool: return g.own[home][6] >= 0), "a right click sets the rally point")
	await shot("if_rally")
	# Workers: a box, a group, orders.
	tap(KEY_ESCAPE)
	await wait(0.2)
	check(g.chosen == 0 and g.chosen_more.is_empty(), "Escape selects nothing")
	var ws := men(0).filter(func(i: int) -> bool: return g.units[i].v[12] & (R.HIDDEN | R.FLIES) == 0)
	g.cam.jump(g.where(ws[0]))
	await wait(0.4)
	move_to(Vector2(400, 120))
	button(Vector2(400, 120), true)
	for i in 6:
		move_to(Vector2(400 + 150 * i, 120 + 80 * i), MOUSE_BUTTON_MASK_LEFT)
		await wait(0.05)
	button(Vector2(1150, 520), false)
	await wait(0.4)
	check(g.selection.size() > 0, "a box selects %d units" % g.selection.size())
	await shot("if_box")
	apart("units selected")
	tap(KEY_1, true)
	await wait(0.2)
	check(g.groups.has(0) and g.land.style == 0, "Ctrl with 1 sets a group and keeps the view")
	var many_: Array[int] = g.selection.duplicate()
	g.choose([many_[0]] as Array[int])
	tap(KEY_F1)
	await wait(0.2)
	check(g.selection.size() == many_.size(), "F1 selects the group")
	g.cam.goal = Vector3(5, 4, 5)
	await wait(0.2)
	tap(KEY_F1)
	await wait(0.2)
	check(g.cam.goal.distance_to(Vector3(5, 4, 5)) > 5.0, "F1 again moves the view to the group")
	await wait(0.6)
	tap(KEY_1)
	await wait(0.3)
	check(g.land.style != 0 and g.level() == -1, "1 alone shows level -1")
	tap(KEY_0)
	await wait(0.2)
	check(g.land.style == 0, "0 shows the surface")
	tap(KEY_8)
	await wait(0.2)
	check(g.land.style != 0, "8 shows the level of the unit: %d" % g.level())
	tap(KEY_8)
	await wait(0.2)
	check(g.land.style == 0, "8 again goes back")
	# The column of levels, the buttons and the wheel beside it (§18.5).
	var block: Control = h.levels
	var row := func(n: int) -> Vector2: return block.get_global_rect().position + Vector2(20, (7.5 - n) * block.size.y / 15.0)
	await mouse(row.call(-2))
	check(g.level() == -2, "a click on the block shows level -2: %d" % g.level())
	await wait(0.5)
	check(h.side.visible, "a level view shows the side view")
	apart("a view of a level")
	await shot("if_level")
	button(row.call(-2), true, MOUSE_BUTTON_WHEEL_UP)
	button(row.call(-2), false, MOUSE_BUTTON_WHEEL_UP)
	await wait(0.2)
	check(g.level() == -1, "the wheel over the column goes one level up")
	var was: int = g.view_style
	await mouse(h.mode_button.get_global_rect().get_center())
	check(g.view_style == was % 3 + 1 and g.land.style == g.view_style, "the button changes what a level view shows")
	for i in 2:
		await mouse(h.mode_button.get_global_rect().get_center())
	tap(KEY_PAGEUP)
	await wait(0.2)
	check(g.level() == 99, "Page Up from level -1 leads to the surface")
	tap(KEY_PAGEUP)
	await wait(0.2)
	check(g.level() == 1, "Page Up from the surface leads to level +1")
	await mouse(row.call(0))
	check(g.level() == 99, "a click on the block 0 shows the surface")
	var men_: int = block.mine.reduce(func(a: int, b: int) -> int: return a + b, 0)
	var all_: int = g.units.values().filter(func(u: Dictionary) -> bool: return u.v[0] == g.player and u.v[12] & R.HIDDEN == 0).size()
	check(absi(men_ - all_) <= 2, "the column counts the own units: %d of %d" % [men_, all_])
	# An order through the card keeps the selection.
	g.choose([ws[0]] as Array[int])
	await wait(0.3)
	tap(KEY_W)
	await wait(0.2)
	check(g.tool.get("kind", "") == "target", "W asks for the target of Move")
	var there: int = g.bridge.disc(g.units[ws[0]].v[6], 3)[-1]
	await mouse(g.cam.unproject_position(g.place(there, g.bridge.cell(there)[1])))
	await wait(0.3)
	check(g.selection == [ws[0]] and g.tool.is_empty(), "the unit stays selected after the order")
	tap(KEY_E)
	await wait(0.2)
	await mouse(g.cam.unproject_position(g.place(there, g.bridge.cell(there)[1])))
	check(h.notes.get_children().any(func(l: Label) -> bool: return l.text.contains("damaged")), "a wrong target says what is wanted")
	await shot("if_refused")
	tap(KEY_ESCAPE)
	await wait(0.2)
	# Escape opens the menu if nothing was left to cancel.
	h.close()
	# Double click: every worker in view.
	# A worker without a wound that does not flee. An enemy spy looks like an own worker, but the
	# player knows no order of it (short list).
	for i in 6:
		ws = men(0).filter(func(j: int) -> bool: return g.units[j].v.size() > 19 and g.units[j].v[12] & (R.HIDDEN | R.FLIES) == 0 and g.units[j].v[5] == 100 and g.units[j].v[19] != 7)
		g.choose([] as Array[int])
		g.cam.jump(g.where(ws[i]))
		await wait(0.3)
		if not g.units.has(ws[i]):
			continue
		await mouse(spot_of(ws[i]), MOUSE_BUTTON_LEFT, 0.05)
		if g.units.has(ws[i]):
			await mouse(spot_of(ws[i]), MOUSE_BUTTON_LEFT, 0.05, true)
		if g.selection.size() > 1:
			ws = [ws[i]] as Array[int]
			break
	check(g.selection.size() > 0 and g.selection.all(func(i: int) -> bool: return g.units[i].v[1] == 0), "a double click selects %d workers" % g.selection.size())
	# Facts beside the mouse.
	tap(KEY_ESCAPE)
	check(await until(func() -> bool:
		if g.units.has(ws[0]):
			move_to(spot_of(ws[0]))
		return h.facts().size() > 2), "facts of a unit: %s" % str(h.facts()))
	await wait(0.6)
	await shot("if_facts")
	# The small map.
	var before: Vector3 = g.cam.goal
	await mouse(h.mini.get_global_rect().position + h.mini.size * Vector2(0.7, 0.7))
	check(g.cam.goal.distance_to(before) > 3.0, "a click on the small map moves the view")
	# The menu, its settings, and the numbers of the match.
	tap(KEY_ESCAPE)
	await wait(0.3)
	if h.window == null:
		tap(KEY_ESCAPE)
		await wait(0.3)
	whole("the menu of the match")
	await shot("if_menu")
	await press_text("Settings")
	await wait(0.3)
	whole("the settings in the match")
	await shot("if_settings")
	h.close()
	# Giving up works in a paused match too.
	g.act(R.Op.PAUSE, [])
	check(await until(func() -> bool: return g.status[0] >= 0), "the match is paused")
	h._give_up()
	check(await until(func() -> bool: return h.window_name == "results", 40.0), "the page of the end opens")
	whole("the page of the end")
	await wait(0.4)
	await shot("if_results")
	for x: Array in [["research", "if_research"], ["trade", "if_trade"], ["players", "if_players"], ["workers", "if_workers"], ["help", "if_help"]]:
		h.open(x[0])
		await wait(0.4)
		whole("the window " + x[0])
		await shot(x[1])
	h.leave.emit()
	await wait(0.5)
	check(find_button("Quit") != null, "the main menu is back")


# ---- sound, by numbers: nobody listens ----

const Synth := preload("res://scripts/synth.gd")

func samples(s: AudioStreamWAV) -> PackedFloat32Array:
	var b := PackedFloat32Array()
	var step := 4 if s.stereo else 2
	var d := s.data
	b.resize(d.size() / step)
	for i in b.size():
		b[i] = d.decode_s16(i * step) / 32768.0
	return b


func power(b: PackedFloat32Array) -> float:
	var x := 0.0
	for v in b:
		x += v * v
	return sqrt(x / maxf(1.0, b.size()))


# The share of the power that lies below `hertz`.
func low_share(b: PackedFloat32Array, hertz: float) -> float:
	var k := 1.0 - exp(-TAU * hertz / Synth.RATE)
	var p := 0.0
	var q := 0.0
	var low := PackedFloat32Array()
	for v in b:
		p += (v - p) * k
		q += (p - q) * k
		low.append(q)
	return pow(power(low) / maxf(power(b), 0.000001), 2.0)


# What the program sends to the loudspeakers in `s` seconds: [left, right, highest peak].
func hear(s: float, before: Callable) -> Array:
	var ear := AudioEffectCapture.new()
	ear.buffer_length = s + 1.0
	AudioServer.add_bus_effect(0, ear)
	var slot := AudioServer.get_bus_effect_count(0) - 1
	await wait(0.05)
	ear.clear_buffer()
	before.call()
	await wait(s)
	var got := ear.get_buffer(ear.get_frames_available())
	AudioServer.remove_bus_effect(0, slot)
	var sum := Vector2.ZERO
	var peak := 0.0
	for v in got:
		sum += v * v
		peak = maxf(peak, maxf(absf(v.x), absf(v.y)))
	sum /= maxf(1.0, got.size())
	return [sqrt(sum.x), sqrt(sum.y), peak]


# Checks each sound and the mixture, and writes every sound into the folder as a WAV file.
func run_sound() -> void:
	var s: Node = main.Sound.here
	while s.made_in == 0:
		await wait(0.1)
	print("sounds of the interface after %d ms, all after %d ms" % [s.first_in, s.made_in])
	check(s.held < 200.0, "the start of the program is held up by %.1f ms" % s.held)
	check(s.first_in < 3000, "the sounds of the interface are ready within 3 s")
	check(s.made.size() == Synth.LIST.size(), "%d kinds of sound are computed" % s.made.size())
	var bad := []
	for n: String in Synth.LIST:
		var loop := n in Synth.LOOPS
		for i in s.made[n].size():
			var w: AudioStreamWAV = s.made[n][i]
			var b := samples(w)
			w.save_to_wav("%s/%s_%d.wav" % [out, n, i])
			var peak := 0.0
			var mean := 0.0
			var jump := 0.0
			for k in b.size():
				peak = maxf(peak, absf(b[k]))
				mean += b[k]
				if k > 0:
					jump = maxf(jump, absf(b[k] - b[k - 1]))
			mean /= b.size()
			var db := linear_to_db(maxf(0.000001, Synth.loudness(b)))
			var goal: float = Synth.LIST[n][1]
			var wrong := ""
			if peak > 0.92:
				wrong += " clips"
			if absf(db - goal) > 2.5:
				wrong += " loudness"
			if absf(mean) > 0.01:
				wrong += " offset"
			if not loop and (absf(b[0]) > 0.05 or absf(b[-1]) > 0.003):
				wrong += " ends"
			if loop:
				var a := linear_to_db(power(b.slice(0, 2205)) / maxf(0.000001, power(b.slice(-2205))))
				if absf(b[0] - b[-1]) > jump or absf(a) > 4.0:
					wrong += " joint"
			print("%-16s %d  %5.2f s  peak %4.2f  loudness %6.1f of %5.1f dB  below 120 Hz %3d %%%s" % [n, i, w.get_length(), peak, db, goal, roundi(low_share(b, 120.0) * 100), "  <-" + wrong if wrong != "" else ""])
			if wrong != "":
				bad.append("%s %d%s" % [n, i, wrong])
	check(bad.is_empty(), "peak, loudness, offset, ends and joints are right: %s" % [bad])
	# The larger the explosion, the longer it is and the deeper its low part.
	var deep := []
	for n: String in ["blast_small", "blast_medium", "blast_large"]:
		deep.append(low_share(samples(s.made[n][0]), 60.0))
	print("share below 60 Hz: ", deep)
	check(deep[0] < deep[1] and deep[1] < deep[2], "a larger explosion holds more low tones")

	# Two rounds of the form of a piece, composed at once.
	var music: Object = main.Sound.Music.new(4)
	var loud := {calm = [], tense = []}
	for i in 7:
		var t := Time.get_ticks_msec()
		var p: Dictionary = music.next()
		t = Time.get_ticks_msec() - t
		var line := "music %d %-5s %4.1f s in %4d ms" % [i, p.name, p.length, t]
		for k: String in ["calm", "tense"]:
			p[k].save_to_wav("%s/music_%d_%s.wav" % [out, i, k])
			var b := samples(p[k])
			var peak := 0.0
			for v in b:
				peak = maxf(peak, absf(v))
			var db := linear_to_db(maxf(0.00001, power(b)))
			line += "   %s %6.1f dB, peak %4.2f" % [k, db, peak]
			if p.name != "rest" or k == "tense":
				loud[k].append(db)
			if peak > 0.95 or absf(b[-1]) > 0.003:
				bad.append("music %d %s" % [i, k])
		print(line)
	check(bad.is_empty(), "the music does not clip and ends in silence: %s" % [bad])
	check(loud.calm.max() - loud.calm.min() < 7.0 and loud.tense.max() - loud.tense.min() < 7.0, "the parts are about equally loud")


# The sounds of a match: what is heard near and far, how many at once, the music in a fight.
func run_sound_match() -> void:
	var s: Node = main.Sound.here
	# No picture is drawn, so that the mixture is measured on an even clock.
	RenderingServer.render_loop_enabled = false
	while s.made_in == 0:
		await wait(0.1)
	# The arrival: a glider that already flies is heard in flight, and makes no sound of a take-off.
	await begin(0, 80, 2)
	var g: Node = main.game
	await wait(2.0)
	check(s.loops.glider.p.playing and s.loops.glider.now > 0.3, "the glider of the arrival is heard: %.2f" % s.loops.glider.now)
	check(not s.last.has("launch"), "a glider that is already in the air makes no sound of a take-off")
	g.act(R.Op.LAND, [g.pilots()[0]])
	await wait(2.5)
	check(s.last.has("land") and s.loops.glider.goal == 0.0, "its landing is heard, and its flight no more")
	g.act(R.Op.AUTO, [1])
	main.bridge.pace(16)
	# Until the player knows a piece of water, at most 15 minutes.
	while g.status[6] < 420 or (g.status[6] < 900 and water_cell(g) < 0):
		await wait(0.2)
	print("clock ", R.clock(g.status[6]))
	main.bridge.pace(1)
	g.arriving = false
	g.go_home()
	g.cam.goal_dist = 20.0
	await wait(2.0)
	print("trees %.2f  water %.2f  workers heard %d  loops %s" % [s.trees, s.wet, s.workers.size(), s.loops.keys().filter(func(n: String) -> bool: return s.loops[n].p.playing)])
	check(s.loops.wind.p.playing, "the wind is heard")
	check(not s.workers.is_empty(), "workers near the camera are heard")
	g.act(R.Op.PAUSE, [])
	await wait(1.5)
	for k: String in ["surroundings", "music"]:
		s.set_volume(k, 0.0)
	await wait(1.0)
	var c: Vector3 = g.cam.target
	var none: Array = await hear(1.0, func() -> void: pass)
	var mid: Array = await hear(1.0, func() -> void: s.at("chop", c, g.cam))
	var far: Array = await hear(1.0, func() -> void: s.at("chop", c + Vector3(14, 0, 0), g.cam))
	print("nothing %s  near %s  far %s" % [none, mid, far])
	check(none[2] < 0.001, "it is silent with the other volumes at 0")
	check(mid[0] > 2.0 * far[0], "a sound is quieter with distance")
	var l: Array = await hear(1.0, func() -> void: s.at("chop", c - Vector3(9, 0, 0), g.cam))
	var r: Array = await hear(1.0, func() -> void: s.at("chop", c + Vector3(9, 0, 0), g.cam))
	print("left %s  right %s" % [l, r])
	check(l[0] > l[1] * 1.3 and r[1] > r[0] * 1.3, "left and right follow the place on the screen")
	var most := [0]
	var crowd: Array = await hear(4.0, func() -> void:
		for i in 25:
			for n: String in ["blast", "fall", "arrow", "spell", "whip", "death", "hit_arrow", "hit_stone", "dig", "chop", "cave", "portal"]:
				s.at(n, c + Vector3(randf() * 4, 0, randf() * 4), g.cam, 90)
			s.play("alarm")
			most[0] = maxi(most[0], s.voices.filter(func(v: Dictionary) -> bool: return v.p.playing).size())
			await wait(0.1))
	print("a crowd of 300 sounds: %d voices, %s" % [most[0], crowd])
	check(most[0] <= s.VOICES and most[0] >= 10, "at most %d sounds at once" % s.VOICES)
	check(crowd[2] < 1.0 and crowd[2] > 0.3, "the sum of many sounds does not clip: %.2f" % crowd[2])
	# Below the ground the surroundings are dull.
	await wait(2.0)
	s.set_volume("surroundings", 1.0)
	g.show_level(-2)
	await wait(1.5)
	check(s.below and s.muffle.cutoff_hz < 1000.0, "below the ground the surroundings are dull")
	g.show_level(99)
	await wait(1.5)
	check(not s.below and s.muffle.cutoff_hz > 10000.0, "and clear above it")
	await _loops(g, s, c)
	g.cam.jump(c)
	# The music follows a fight.
	s.set_volume("music", 1.0)
	s.fight = 0.0
	s.tense = 0.0
	await wait(1.0)
	var calm: Array = [s.decks[s.deck][0].volume_db, s.decks[s.deck][1].volume_db]
	for i in 30:
		s.at("blast", c, g.cam, 20)
		await wait(0.1)
	var hot: Array = [s.decks[s.deck][0].volume_db, s.decks[s.deck][1].volume_db]
	print("music, volumes of calm and tense in dB: in peace %s, in a fight %s" % [calm, hot])
	check(calm[1] < -40.0 and hot[1] > -6.0, "the music becomes tense in a fight")
	var from: int = s.deck
	s.decks[s.deck][0].seek(s.part.length - 1.0)
	s.decks[s.deck][1].seek(s.part.length - 1.0)
	await wait(2.0)
	check(s.deck != from and s.decks[s.deck][1].playing and s.decks[from][1].playing, "the next part starts while the last tones of this one fade")
	# The choice is kept, and the menu shows it.
	s.set_volume("effects", 0.35)
	s.keep()
	var f := ConfigFile.new()
	f.load(s.FILE)
	check(is_equal_approx(f.get_value("volume", "effects"), 0.35), "the volumes are kept in a file")
	main.hud.pause_menu()
	await wait(0.4)
	RenderingServer.render_loop_enabled = true
	await shot("sound_menu")
	# The cost for each picture, with the look around every 0.7 s as in play.
	var t := Time.get_ticks_usec()
	var worst := 0
	for i in 300:
		var u := Time.get_ticks_usec()
		s._process(0.016)
		worst = maxi(worst, Time.get_ticks_usec() - u)
	t = (Time.get_ticks_usec() - t) / 300
	print("script time for each picture: %d µs, at most %d µs, with %d units" % [t, worst, g.units.size()])
	check(t < 500, "the sounds need less than 0.5 ms of a picture")
	for v: Array in [["worker", men(0)], ["soldier", men(1)], ["spy", men(2)]]:
		if not v[1].is_empty():
			g.choose([v[1][0]] as Array[int])
			print(v[0], " -> ", s._own("select"), ", ", s._own("order"))
			check(s._own("select") != "select", "a selected %s has its own sound" % v[0])
	for k: String in s.KINDS:
		s.set_volume(k, s.START[k])
	s.keep()


# What stays from one match to the next, the time before the first picture, a rewind, and the
# selection of structures.
func run_again() -> void:
	if not await bench_match():
		return
	var g: Node = main.game
	var h: Node = main.hud
	const Art := preload("res://scripts/art.gd")
	g.show_level(-1)
	check(Art._cut < 100.0, "a level view cuts the figures")
	h.leave.emit()
	await wait(0.5)
	main.bridge.restore("Tester", FileAccess.get_file_as_bytes("user://bench.match"), 0)
	main.play()
	h = main.hud
	g = main.game
	check(Art._cut >= 1000.0, "the next match starts without a cut")
	# Nothing has arrived yet: the menu opens, and the way out works.
	await get_tree().process_frame
	check(not g.started, "the match is still being computed")
	tap(KEY_ESCAPE)
	check(await until(func() -> bool: return h.window_name == "menu"), "Escape opens the menu before the match has started")
	h.close()
	for n: String in ["workers", "rewind", "research", "results"]:
		h.open(n)
	check(h.window == null, "windows that need the match stay closed")
	h.pause_menu()
	await press_text("Main menu")
	check(await until(func() -> bool: return find_button("Quit") != null), "the main menu is back at once")
	if not await bench_match():
		return
	g = main.game
	h = main.hud
	g.act(R.Op.RESUME, [])
	await wait(0.5)
	# The chosen speed stays in the menu.
	h.pause_menu()
	h.pace = 2
	main.bridge.pace(4)
	h.close()
	h.pause_menu()
	check(find_button("× 4") != null, "the menu shows the speed that runs")
	h.close()
	# Shift with a click on the same structure twice does not select it twice.
	var home: int = mine(R.K.CENTER)[0]
	g.chosen = home
	g.chosen_more.assign([mine(R.K.TOWER)[0]])
	tap(KEY_ESCAPE)
	await wait(0.3)
	check(g.chosen == 0 and g.chosen_more.is_empty(), "Escape forgets every selected structure")
	# A rewind leaves the view where it is.
	g.act(R.Op.AUTO, [1])
	main.bridge.pace(16)
	check(await until(func() -> bool: return g.me[4] >= 3 and g.me[19] >= 3 and ready_made(R.K.TIME_TOWER), 120.0), "a time tower and crystals are there: %d" % g.me[4])
	main.bridge.pace(1)
	g.act(R.Op.AUTO, [0])
	var p := Vector3(30, 4, 30)
	g.cam.jump(p)
	await wait(0.3)
	var t: int = g.tick
	g.act(R.Op.REWIND, [3])
	check(await until(func() -> bool: return g.status[2] >= 0 or g.tick < t, 20.0), "the match goes back")
	await wait(1.0)
	check(g.cam.goal.distance_to(p) < 1.0, "the view stays where it was")
	await shot("again_rewind")
	# The end of a match that the player wins or loses is heard and seen.
	check(await until(func() -> bool: return g.status[2] < 0, 30.0), "the match goes on")
	h.finished = true
	h.banner.text = "You have lost the match."
	await wait(0.5)
	check(not h.finished and h.banner.text == "", "a player who is alive again is not shown as beaten")

# Sounds that go on: the camera goes to real water; a portal, a worm and a burning forest are put
# into the picture of a paused match, as if a frame had brought them.
func _loops(g: Node, s: Node, c: Vector3) -> void:
	var wet := water_cell(g)
	check(wet >= 0, "the map shows water")
	var heard := {}
	if wet >= 0:
		g.cam.jump(g.place(wet, g.bridge.cell(wet)[1]))
		await wait(3.0)
		heard.water = await _alone(s, "water")
	g.cam.jump(c)
	await wait(1.5)
	var cell: int = g.bridge.cell_at(c.x, c.z)
	var now := Time.get_ticks_msec()
	g.changed(R.It.PORTAL, cell, PackedInt32Array([99999]))
	check(s.last.get("portal", -1) >= now, "the opening of a portal is heard")
	await wait(2.5)
	heard.hum = await _alone(s, "hum")
	now = Time.get_ticks_msec()
	await wait(0.2)
	g.gone(R.It.PORTAL, cell)
	g.whole = true
	g.changed(R.It.PORTAL, cell, PackedInt32Array([99999]))
	g.whole = false
	check(s.last.get("portal", -1) < now, "a portal that was open before a whole frame is not heard to open")
	g.gone(R.It.PORTAL, cell)
	g.changed(R.It.WORM, 0, PackedInt32Array([cell]))
	await wait(2.5)
	heard.crawl = await _alone(s, "crawl")
	g.gone(R.It.WORM, 0)
	for id: int in g.units:
		var v: PackedInt32Array = g.units[id].v
		if v.size() > 19 and v[1] == 0 and v[12] & R.WORKS:
			g.cam.jump(g.units[id].node.position)
			var before := v[19]
			g.units[id].v[19] = 32
			await wait(2.5)
			heard.fire = await _alone(s, "fire")
			g.units[id].v[19] = before
			break
	print("loops alone, [left, right, peak]: ", heard)
	check(heard.size() == 4 and heard.values().all(func(x: Array) -> bool: return x[0] + x[1] > 0.004 and x[2] < 0.95), "water, a portal, a worm and a fire are heard in the match")
	await wait(3.0)
	check(not s.loops.hum.p.playing and not s.loops.crawl.p.playing and not s.loops.fire.p.playing, "they end when their cause is gone")


# What one loop alone sends to the loudspeakers.
func _alone(s: Node, name: String) -> Array:
	if not s.loops[name].p.playing:
		return [0.0, 0.0, 0.0]
	s.bird_in = 9.0
	for n: String in s.loops:
		s.loops[n].p.stream_paused = n != name
	var out: Array = await hear(1.0, func() -> void: pass)
	for n: String in s.loops:
		s.loops[n].p.stream_paused = false
	return out


# A cell whose ground lies under water, as far as the player knows, or −1.
func water_cell(g: Node) -> int:
	for i in g.bridge.size().x * g.bridge.size().y:
		var v: PackedInt32Array = g.bridge.cell(i)
		if v[2] != 0 and v[2] >> mini(v[1], 14) & 1 == 1:
			return i
	return -1


# The lessons of the practice, solved with real events. LESSON chooses one of them.
# Two tunnels that cross under a city at the levels -2 and -5, seen from the surface and in every
# view of a level.
func run_levels() -> void:
	await city(2, func() -> bool: return mine(R.K.TOWER).size() + mine(R.K.MELEE).size() + mine(R.K.RANGED).size() + mine(R.K.MAGIC).size() >= 3 and main.game.stock()[1] >= 220)
	var g: Node = main.game
	const A := preload("res://scripts/art.gd")
	var home: int = g.blds[mine(R.K.CENTER)[0]].v[2]
	var line := func(mid: int, d: int, n: int, low: int) -> Array:
		var a := mid
		var b := mid
		for i in n:
			a = g.bridge.neighbour(a, d) if a >= 0 else -1
			b = g.bridge.neighbour(b, (d + 3) % 6) if b >= 0 else -1
		if a < 0 or b < 0:
			return []
		for c: int in g.bridge.line(a, b):
			var x: PackedInt32Array = g.bridge.cell(c)
			if x[0] >> 15 & 1 == 0 or x[1] < 7 or x[1] > 9 or x[2] != 0:
				return []
		if g.bridge.on(a) != 0 or g.bridge.on(b) != 0:
			return []
		var tops := [g.bridge.cell(a)[1], g.bridge.cell(b)[1]]
		var cells: PackedInt32Array = g.bridge.line(a, b)
		return [[a, tops[0]], [cells[tops[0] - low], low], [cells[cells.size() - 1 - (tops[1] - low)], low], [b, tops[1]]]
	var ways := []
	for c: int in g.bridge.disc(home, 12):
		for d in 6:
			var one: Array = line.call(c, d, 6, 5)
			var two: Array = line.call(c, (d + 1) % 6, 9, 2)
			if not one.is_empty() and not two.is_empty():
				ways = [c, one, two]
				break
		if not ways.is_empty():
			break
	check(not ways.is_empty(), "there is ground for two tunnels")
	if ways.is_empty():
		return
	var mid: int = ways[0]
	var plans := []
	for i in 2:
		g.tool = {kind = "tunnel", w = 1 + i, h = 2, mine = true, points = ways[1 + i], text = "", good = true}
		var p: Dictionary = g.tunnel(ways[1 + i])
		plans.append(p.prisms)
		var ws: Array = g.units.keys().filter(func(u: int) -> bool: return g.units[u].v[0] == g.player and g.units[u].v[1] == 0)
		g.choose([] as Array[int])
		g.act(R.Op.JOB, [0, 1, -1, p.prisms.size()] + g.flat_prisms(p.prisms) + ws.filter(func(u: int) -> bool: return ws.find(u) % 2 == i))
		g.end_tool()
	var left := func() -> int:
		var n := 0
		for p: Dictionary in plans:
			for c: int in p:
				for l in 15:
					if p[c] >> l & 1 == 1 and g.bridge.cell(c)[11 + l] != 0:
						n += 1
		return n
	var all: int = left.call()
	main.bridge.pace(32)
	var end := Time.get_ticks_msec() + 60000
	while Time.get_ticks_msec() < end and left.call() > all / 4:
		await wait(0.2)
	main.bridge.pace(1)
	check(left.call() <= all / 4, "the tunnels are dug: %d of %d prisms are left" % [left.call(), all])
	g.cam.edge = false
	g.cam.jump(g.place(mid, 8))
	g.cam.goal_dist = 17
	await wait(1.5)
	mouse_at(mid)
	await shot("levels_surface")
	# People go into both tunnels: soldiers and workers.
	for i in 2:
		var free: Array = g.units.keys().filter(func(u: int) -> bool: return g.units[u].v[0] == g.player and g.units[u].v[1] < 2)
		free = free.filter(func(u: int) -> bool: return free.find(u) % 2 == i).slice(0, 7)
		var way: PackedInt32Array = g.bridge.line(ways[1 + i][1][0], ways[1 + i][2][0])
		var open := Array(way).filter(func(c: int) -> bool: return g.bridge.cell(c)[11 + [5, 2][i]] == 0)
		for k in free.size():
			if not open.is_empty():
				g.order(R.Do.MOVE, open[(k * 2) % open.size()] * 17 + [5, 2][i], 0, [free[k]] as Array[int])
	main.bridge.pace(8)
	await until(func() -> bool: return g.units.values().filter(func(u: Dictionary) -> bool: return g.in_tunnel(u)).size() >= 8, 20.0)
	main.bridge.pace(1)
	await wait(1.0)
	var inside: Array = g.units.values().filter(func(u: Dictionary) -> bool: return g.in_tunnel(u))
	check(g.land.room.mesh != null and not inside.is_empty(), "%d people are in the tunnels, and the space around them is lit" % inside.size())
	if not inside.is_empty():
		for l: int in [99, inside[0].v[7] - 7]:
			if l != 99:
				g.show_level(l)
			g.cam.jump(inside[0].node.position)
			g.cam.goal_dist = 8
			await wait(1.0)
			await shot("levels_people_%d" % l)
		g.show_level(99)
		g.cam.goal_dist = 17
		g.cam.jump(g.place(mid, 8))
		await wait(1.0)
	check(g.land.frames.any(func(m: MeshInstance3D) -> bool: return m.mesh != null), "the edges of the tunnels are drawn")
	var above: int = mine(R.K.CENTER)[0]
	for l: int in [-1, -2, -5]:
		g.show_level(l)
		await wait(0.8)
		mouse_at(mid)
		await wait(0.3)
		await shot("levels%d" % l)
		check(g.blds[above].node.material_override == A.glass(), "level %+d: the city above is seen through" % l)
		check(g.lattice.visible, "the grid stands around the mouse")
	# A unit in the lower tunnel is drawn through the ground from the levels above, one on the cut is solid.
	for id: int in g.units:
		var u: Dictionary = g.units[id]
		var top: int = g.bridge.cell(u.v[6])[1]
		if u.v[12] & (R.HIDDEN | R.FLIES) == 0 and u.v[7] < 15:
			check(g.veiled(u) == (u.v[7] > g.land.high() or range(u.v[7], g.land.high() + 1).any(func(k: int) -> bool: return g.bridge.cell(u.v[6])[11 + k] != 0)), "unit %d at floor %d of %d" % [id, u.v[7], top])
			break
	g.next_style()
	await wait(0.6)
	await shot("levels_alone")
	g.next_style()
	await wait(0.6)
	await shot("levels_all")
	g.next_style()
	g.show_level(99)
	await wait(0.6)
	check(g.blds[above].node.material_override != A.glass(), "at the surface the city is solid again")


# Puts the mouse over a cell and leaves it there.
func mouse_at(cell: int) -> void:
	await point(cell)


# The lesson "Soldiers" as a prepared world, to which a run adds parts.
func prepared() -> Node:
	await press_text("Practice")
	await wait(0.4)
	await press_text("3.  Soldiers")
	var runner := func() -> Node:
		for c in (main.game.get_children() if main.game != null else []):
			if c.get_script() == load("res://scripts/practice.gd").Run:
				return c
		return null
	await until(func() -> bool: return runner.call() != null and runner.call().at >= 0, 20.0)
	check(runner.call() != null, "the prepared world is there")
	return runner.call()


# The research tree: its order on the page, what it says under the mouse, and its clicks.
func run_research() -> void:
	await begin(0, 40, 2)
	var g: Node = main.game
	var h: Node = main.hud
	h.open("research")
	await wait(1.0)
	var t: Control = h.tree
	whole("the research tree")
	check(t.nodes.size() == g.techs.size(), "all %d items are in the tree" % g.techs.size())
	var bad := []
	for i: int in t.nodes:
		var a: Rect2 = t.nodes[i].b.get_rect()
		if a != t.rect(i):
			bad.append("%s is as large as its text: %s" % [g.techs[i][0], a])
		for j: int in t.nodes:
			if j > i and a.intersects(t.rect(j)):
				bad.append("%s lies on %s" % [g.techs[i][0], g.techs[j][0]])
		if t.nodes[i].pic.texture == null:
			bad.append("%s has no picture" % g.techs[i][0])
		for p: int in g.techs[i][5]:
			if p != R.T.COMBINING and signf(t.rect(i).get_center().x - t.size_of().get_center().x) * (t.rect(i).position.x - t.rect(p).position.x) < 100.0:
				bad.append("%s does not lie behind %s" % [g.techs[i][0], g.techs[p][0]])
	check(bad.is_empty(), "every item has its own place, a picture, and what it needs before it %s" % [bad])
	await shot("research_new")
	if t._sheet != null:
		t._sheet.get_image().save_png(out + "/research_pictures.png")
	var warp: Button = t.nodes[R.T.WARP].b
	move_to(warp.get_global_rect().get_center())
	await wait(0.4)
	check(t.over == R.T.WARP and "Needs first: Stasis bombs" in t.note.text, "the line below tells what the item under the mouse needs")
	check(t.missing(R.T.WARP).size() == 5, "5 items are missing for warp explosions")
	await shot("research_mouse")
	await mouse(warp.get_global_rect().get_center(), MOUSE_BUTTON_LEFT)
	var state := func() -> Dictionary: return main.hud._tech_state()
	check(await until(func() -> bool: return state.call().queue.has(R.T.COMBINING) and state.call().queue.has(R.T.WARP), 10.0), "a click puts the item and all that it needs in order")
	await wait(0.7)
	await shot("research_order")
	await mouse(warp.get_global_rect().get_center(), MOUSE_BUTTON_LEFT)
	check(await until(func() -> bool: return not state.call().queue.has(R.T.WARP), 10.0), "a second click takes the item out")
	# A city with a university: what is known, in work and waiting; and the building itself.
	h.leave.emit()
	await wait(0.6)
	var r: Node = await prepared()
	if r == null:
		return
	g = main.game
	h = main.hud
	g.cam.edge = false
	r.layer.visible = false
	var spot: int = r.cell(0, 18)
	r.add([r.Part.GROUND, spot, 7, 8])
	r.add([r.Part.BUILD, 0, R.K.UNIVERSITY, spot, 0, 1, 0])
	r.add([r.Part.STOCK, 0, 900, 900, 900, 900, 200])
	r.add([r.Part.TECH, 0, R.T.COMBINING, R.T.TOWER, R.T.GRANARY, R.T.STANDARD])
	await wait(1.5)
	var id := -1
	for b: int in g.own:
		if g.blds.has(b) and g.blds[b].v[0] == R.K.COMBINING and g.blds[b].v[15] == 1:
			id = b
	check(id > 0, "a university stands")
	if id < 0:
		return
	g.cam.jump(g.where(id))
	g.cam.goal_dist = 13.0
	g.choose([] as Array[int])
	g.chosen = id
	g.card_dirty = true
	h.open("research")
	h._tech(R.T.PHASING)
	h._tech(R.T.WALL)
	check(await until(func() -> bool: return state.call().now.has(R.T.CLOAKING), 10.0), "the first item is in work")
	await wait(4.0)
	check(h.tree.nodes[R.T.CLOAKING].bar.size.x > 0.0, "a bar shows the progress")
	check(h.tree.who.text == "In the university", "the window tells who does the research")
	await shot("research_city")
	h.close()
	await wait(0.5)
	await shot("university")


# Stone, metal and crystals on the surface, as a cliff and in a pit, painted and as solid shapes.
func run_rocks() -> void:
	var r: Node = await prepared()
	if r == null:
		return
	var g: Node = main.game
	g.cam.edge = false
	r.layer.visible = false
	var spots := [r.cell(-5, 17), r.cell(1, 17), r.cell(7, 17)]
	for i in 3:
		r.add([r.Part.PUT, spots[i], 2, 2 + i, 4])
	# Stone two levels high, and a pit with walls of stone and metal.
	for c: int in g.bridge.disc(r.cell(-3, 23), 2):
		r.add([r.Part.ROCK, c, 10])
	r.add([r.Part.PUT, r.cell(5, 23), 3, 3, 5])
	for c: int in g.bridge.disc(r.cell(5, 23), 1):
		r.add([r.Part.ROCK, c, 6])
	for i in 6:
		r.add([r.Part.UNIT, 0, 0, r.cell(-6 + 3 * i, 20), 0, 0, 0, -1])
	r.add([r.Part.UNIT, 0, 0, spots[0], 0, 0, 0, -1])
	await wait(2.0)
	g.choose([] as Array[int])
	for on: bool in [false, true]:
		g.land.solid = on
		await wait(1.0)
		var name: String = "solid" if on else "painted"
		for d: Array in [["all", r.cell(1, 20), 17.0], ["stone", spots[0], 6.5], ["metal", spots[1], 6.5], ["crystal", spots[2], 6.5], ["cliff", r.cell(-3, 23), 9.0], ["pit", r.cell(5, 23), 8.0], ["wide", r.cell(1, 18), 45.0]]:
			g.cam.jump(g.place(d[1], 8))
			g.cam.goal_dist = d[2]
			await wait(0.8)
			await shot("rocks_%s_%s" % [d[0], name])
		var n := RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)
		print("%s: %d triangles in the wide view" % [name, n])
	# People on the rocks, with the rings of a selection.
	g.show_level(99)
	for i in 9:
		r.add([r.Part.UNIT, 0, 1, g.bridge.disc(spots[i % 3], 1)[i / 3 * 2], 1, 0, 0, -1])
	await wait(1.0)
	var team: Array[int] = r.people(1)
	g.choose(team)
	for i in 3:
		g.cam.jump(g.place(spots[i], 8))
		g.cam.goal_dist = 7.5
		await wait(0.8)
		await shot("rocks_people_%d" % i)
	g.choose([] as Array[int])
	# The rubble of two towers.
	for x in [12, 14]:
		r.add([r.Part.BUILD, 0, R.K.TOWER, r.cell(x, 13), 0, 4, 0])
		r.add([r.Part.RUIN, r.cell(x, 13)])
	await wait(1.5)
	g.cam.jump(g.place(r.cell(13, 13), 8))
	await wait(0.8)
	await shot("rocks_rubble")
	# A tunnel through all three, with people in it.
	for i in 3:
		r.add([r.Part.PUT, spots[i], 2, 2 + i, 8])
	await wait(0.5)
	var way := [[r.cell(-9, 17), 8], [r.cell(-7, 17), 5], [r.cell(8, 17), 5], [r.cell(10, 17), 8]]
	g.tool = {kind = "tunnel", w = 1, h = 2, mine = true, points = way, text = "", good = true}
	var plan: Dictionary = g.tunnel(way).prisms
	g.end_tool()
	var ws: Array[int] = r.people(0)
	g.act(R.Op.JOB, [0, 1, -1, plan.size()] + g.flat_prisms(plan) + ws)
	var left := func() -> int:
		var n := 0
		for c: int in plan:
			for l in 15:
				n += int(plan[c] >> l & 1 == 1 and g.bridge.cell(c)[11 + l] != 0)
		return n
	main.bridge.pace(32)
	await until(func() -> bool: return left.call() <= 2, 60.0)
	main.bridge.pace(8)
	check(left.call() <= 2, "the tunnel is dug: %d prisms are left" % left.call())
	for i in ws.size():
		g.order(R.Do.MOVE, r.cell(-5 + 13 * i / ws.size(), 17) * 17 + 5, 0, [ws[i]] as Array[int])
	await until(func() -> bool: return g.units.values().filter(func(u: Dictionary) -> bool: return g.in_tunnel(u)).size() >= 6, 15.0)
	main.bridge.pace(1)
	for on: bool in [false, true]:
		g.land.solid = on
		for l: int in [99, -2]:
			g.show_level(l)
			g.cam.jump(g.place(r.cell(1, 17), 8))
			g.cam.goal_dist = 14
			await wait(1.0)
			await shot("rocks_tunnel_%d_%s" % [l, "solid" if on else "painted"])
			g.cam.goal_dist = 6.5
			g.cam.jump(g.place(r.cell(4, 17), 6))
			await wait(1.0)
			await shot("rocks_tunnel_near_%d_%s" % [l, "solid" if on else "painted"])


# The formations and the button "Best merge", in the prepared world of the lesson "Soldiers".
func run_army() -> void:
	var r: Node = await prepared()
	if r == null:
		return
	var g: Node = main.game
	g.cam.edge = false
	for i in 9:
		r.add([r.Part.UNIT, 0, 1, r.cell(-1 + i % 3, 14 + i / 3), 0, 1, 0, -1])
	r.add([r.Part.TECH, 0, R.T.INTELLIGENCE])
	await until(func() -> bool: return r.people(1, [0, 1, 0]).size() >= 10)
	var near := func(u: int) -> bool: return g.bridge.dist(g.units[u].v[6], r.cell(0, 15)) <= 6
	var us: Array[int] = []
	us.assign(r.people(1, [0, 1, 0]).filter(near))
	check(us.size() == 9, "9 soldiers stand together")
	r.layer.visible = false
	for k: String in ["L", "cross"]:
		g.choose(us)
		await wait(0.3)
		while g.formation != g.hud.FORMS.find(k):
			await press_text("Formation: ")
			await wait(0.15)
		var goal: int = r.cell(0, 18 if k == "L" else 20)
		g.cam.goal_dist = 16
		g.cam.jump(g.place(goal, 8))
		await wait(1.0)
		var p: Vector2 = g.cam.unproject_position(g.place(goal, 8))
		await move_to(p)
		await wait(0.3)
		goal = g.hover[0]
		await mouse(p, MOUSE_BUTTON_RIGHT)
		main.bridge.pace(4)
		await until(func() -> bool: return us.any(func(u: int) -> bool: return g.units[u].v[19] != 0), 3.0)
		await until(func() -> bool: return us.all(func(u: int) -> bool: return g.units[u].v[19] == 0), 20.0)
		main.bridge.pace(1)
		await wait(0.5)
		await shot("army_" + k)
		# Offsets in rows and columns of cells: every arm of the shape is one straight line of cells.
		var at := us.map(func(u: int) -> int: return g.units[u].v[6])
		var arms := {}
		for c: int in at:
			for d in 6:
				var q := goal
				for i in 9:
					if q == c and i > 0:
						arms[d] = arms.get(d, 0) + 1
					q = g.bridge.neighbour(q, d) if q >= 0 else -1
		var want := [4, 4] if k == "L" else [2, 2, 2, 2]
		var got := arms.values()
		got.sort()
		check(at.has(goal) and got == want, "formation %s: one soldier in the middle and arms of %s; %s" % [k, got, at.map(func(c: int) -> Vector2i: return g.bridge.axial(c) - g.bridge.axial(goal))])
	# The intelligence counts what the player sees; then the button joins soldiers against it.
	check(g.has(R.T.INTELLIGENCE), "the intelligence is researched")
	r.add([r.Part.UNIT, 1, 1, r.cell(8, 20), 0, 0, 3, -1])
	await until(func() -> bool: return not r.enemies().is_empty(), 5.0)
	check(not r.enemies().is_empty(), "an enemy unit of 3 ranged soldiers is in sight")
	g.choose(us.filter(func(u: int) -> bool: return g.units.has(u)))
	await wait(0.3)
	await press_text("Best merge")
	main.bridge.pace(8)
	var big := func() -> Array: return g.units.values().filter(func(u: Dictionary) -> bool: return u.v[0] == 0 and u.v[1] == 1 and u.v[2] + u.v[3] + u.v[4] > 1)
	await until(func() -> bool: return not big.call().is_empty(), 25.0)
	main.bridge.pace(1)
	await wait(0.5)
	await shot("army_merged")
	check(not big.call().is_empty(), "\"Best merge\" makes a unit of %s soldiers" % str(big.call().map(func(u: Dictionary) -> Array: return Array(u.v.slice(2, 5)))))


func run_practice() -> void:
	await load("res://scripts/practice_test.gd").new().all(self)
