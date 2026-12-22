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
	get_window().size = Vector2i(1600, 900)
	run(a[i + 1])


func wait(s: float) -> void:
	await get_tree().create_timer(s).timeout


func shot(name: String) -> void:
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [out, name])


func check(ok: bool, text: String) -> void:
	print(("ok      " if ok else "FAILED  ") + text)
	failed = failed or not ok


func begin(ai: int, size: int, number := 1) -> void:
	main.hosting = true
	main.bridge.host("Tester", number, size, 10, PackedInt32Array([0, 0, 2, 0]), 0)
	main.play()
	main.bridge.begin()
	await wait(2.0)
	main.game.cam.edge = false
	if ai > 0:
		main.game.act(R.Op.AUTO, [ai])


func run(what: String) -> void:
	await wait(0.5)
	await call("run_" + what)
	print("end")
	get_tree().quit(1 if failed else 0)


func run_pages() -> void:
	await shot("menu")
	main.match_page(false)
	await wait(0.3)
	await shot("match_page")
	main.design_page()
	await wait(0.6)
	await shot("design_page")
	main.help_page()
	await wait(0.3)
	await shot("help")
	main.join_page()
	main.load_page()
	main.match_page(true)
	await wait(0.3)


# The computer plays the seat of the person too, fast; pictures at intervals.
func run_watch() -> void:
	await begin(3, 96)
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


# A quick look at a settled city.
func run_look() -> void:
	await begin(3, 96)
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
	await begin(3, 80, 2)
	var g: Node = main.game
	var h: Node = main.hud
	main.bridge.pace(64)
	for i in 25:
		await wait(1.0)
		if mine(R.K.TIME_TOWER).size() > 0 and g.blds[mine(R.K.TIME_TOWER)[0]].v[8] == 1:
			break
	main.bridge.pace(1)
	g.act(R.Op.AUTO, [0])
	await wait(0.6)
	print(R.clock(g.status[6]), " ", g.stock())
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
	var spot := -1
	for c: int in g.bridge.disc(home, 26):
		if g.bridge.dist(c, home) > 5 and Array(g.bridge.disc(c, 2)).all(func(q: int) -> bool: return g.bridge.on(q) == 0 and g.bridge.cell(q)[1] == g.bridge.cell(c)[1] and g.bridge.cell(q)[8] == 0 and g.bridge.cell(q)[5] == 0):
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
	await wait(1.5)
	await shot("play_rewind")
	check(g.tick < before - 200, "the match went back: update %d, then %d" % [before, g.tick])


# Spies, a charge drawn in three dimensions, walls, level views.
func run_spy() -> void:
	await begin(3, 80, 2)
	var g: Node = main.game
	var h: Node = main.hud
	main.bridge.pace(64)
	for i in 40:
		await wait(1.0)
		if mine(R.K.COMBINING).size() > 0:
			g.act(R.Op.UPGRADE, [mine(R.K.COMBINING)[0]])
			g.act(R.Op.RESEARCH, [R.T.SHAPED])
			var k: int = mine(R.K.COMBINING)[0]
			if g.blds[k].v[15] == 1 and men(2).is_empty() and g.own[k][31] == 0:
				g.act(R.Op.PRODUCE, [k, 2, 1, 0, 0, 1])
		if not men(2).is_empty() and g.has(R.T.SHAPED):
			break
	main.bridge.pace(1)
	g.act(R.Op.AUTO, [0])
	await wait(0.6)
	print(R.clock(g.status[6]), " ", g.stock())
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
		if g.bridge.dist(c, home) > 6 and g.bridge.cell(c)[1] > 3 and Array(g.bridge.disc(c, 5)).all(func(q: int) -> bool: return g.bridge.on(q) == 0):
			spot = c
			break
	check(spot >= 0, "a free place exists")
	var top: int = g.bridge.cell(spot)[1]
	await point(spot)
	await wait(0.3)
	await shot("spy_place")
	await click(spot)
	await wait(0.5)
	check(g.table(R.It.CHARGE).size() == 1, "the charge is ordered")
	main.bridge.pace(4)
	for i in 40:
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
	for i in 40:
		await wait(0.5)
		if main.lobby_box.get_child_count() == 2 and main.lobby_box.get_child(1).text.contains("Guest"):
			break
	check(main.lobby_box.get_child(1).text.contains("Guest"), "the guest appears on the waiting page")
	main.bridge.begin()
	await _online()


func run_guest() -> void:
	main.hosting = false
	var ok := false
	for i in 20:
		await wait(0.5)
		if main.bridge.join("Guest", "127.0.0.1:24710"):
			ok = true
			break
	check(ok, "the connection stands")
	main.lobby_page()
	await _online()


func _online() -> void:
	for i in 40:
		await wait(0.5)
		if main.game != null and main.game.status.size() > 6 and main.game.tick > 20:
			break
	check(main.game != null and main.game.tick > 20, "the match runs")
	if main.game == null:
		return
	var g: Node = main.game
	print("seat ", g.player)
	g.act(R.Op.CHAT, [-1], "hello from %d" % g.player)
	g.act(R.Op.AUTO, [2])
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
	await wait(4.0)
	var t: int = main.game.tick
	await wait(2.0)
	check(t > 2000 and main.game.tick > t, "it goes on from update %d to %d" % [t, main.game.tick])
	check(main.game.blds.size() > 5, "%d structures stand" % main.game.blds.size())
	await shot("restored")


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
	# South with the key, then east with a right click.
	key(KEY_S)
	await wait(2.0)
	var b: Vector3 = g.units[g.pilots()[0]].node.position
	check(b.z > a.z + 2.0 and absf(b.x - a.x) < 4.0, "S flies south: %s, %s" % [a, b])
	g.mouse_override = g.cam.unproject_position(b + Vector3(9, 0, 1))
	g.look_under_mouse()
	g.smart()
	await wait(2.0)
	var c: Vector3 = g.units[g.pilots()[0]].node.position
	check(c.x > b.x + 2.0, "a right click to the right flies east: %s, %s" % [b, c])
	key(KEY_E)
	await wait(1.5)
	check(g.me[16] == 1 and men(0).size() == 3, "E lands, and 3 workers stand there")
	check(h.guide_text.text.begins_with("Place a city center"), "the next step is the city center")
	check(h.slots[0].get_theme_color("font_color") != load("res://scripts/look.gd").BAD, "the first city center is shown as free")
	await shot("guide_landed")
	var seen := {}
	g.act(R.Op.AUTO, [2])
	main.bridge.pace(32)
	for i in 25:
		await wait(1.0)
		seen[h.guide_text.text] = R.clock(g.status[6])
	for t: String in seen:
		print(seen[t], "  ", t)
	check(seen.size() >= 6, "%d steps were shown one after another" % seen.size())
	h.pause_menu()
	await wait(0.4)
	await shot("guide_menu")
