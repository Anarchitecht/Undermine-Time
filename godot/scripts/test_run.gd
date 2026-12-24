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
	for i in 24:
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
	for i in 24:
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


# Pictures of a forest, bushes, water and deposits, and the cost of a picture.
func run_nature() -> void:
	await begin(3, 80, 2)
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


# The middle time of 21 pictures, the processor time of one, and what a picture holds.
func cost(name: String) -> void:
	await wait(0.6)
	var times := []
	var used := cpu()
	for i in 21:
		var t := Time.get_ticks_usec()
		await get_tree().process_frame
		times.append((Time.get_ticks_usec() - t) / 1000.0)
	times.sort()
	print("%-12s %6.1f ms  %6.1f ms processor  %4d calls  %7d triangles" % [name, times[10], (cpu() - used) / 21.0, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)])
	await shot(name)


# The same picture of the same saved match, held still: the cost of a picture. The first run on a
# machine plays the match and keeps it, so that two versions of the game can be compared.
func run_bench() -> void:
	if not await bench_match():
		return
	var g: Node = main.game
	for d: Array in [["city", 26.0], ["wide", 60.0], ["near", 12.0]]:
		g.go_home()
		g.cam.goal_dist = d[1]
		await wait(1.5)
		await cost(d[0])
	g.cam.jump(Vector3(8, 5, 20))
	g.cam.goal_dist = 26.0
	await wait(1.5)
	await cost("forest")


func bench_match() -> bool:
	const FILE := "user://bench.match"
	if not FileAccess.file_exists(FILE):
		await begin(3, 80, 2)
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
	await wait(1.0)
	var g: Node = main.game
	for i in 40:
		if not g.blds.is_empty() and g.status.size() > 0:
			break
		await wait(0.5)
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
	var show := func(m: Mesh, p: Vector3, mat: Material) -> MeshInstance3D:
		var n := MeshInstance3D.new()
		n.mesh = m
		n.material_override = mat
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
		print("%-24s %5d triangles" % [what, m.surface_get_array_index_len(0) / 3])
	# Structures: every kind in two rows.
	var kinds := [[0, 3], [7, 2], [17, 5], [4, 2], [5, 2], [6, 2], [9, 2], [10, 2], [11, 2], [12, 2], [13, 2], [14, 2], [15, 1], [7, 2]]
	for i in kinds.size():
		var m: ArrayMesh = A.structure(kinds[i][0], i % 5, kinds[i][1], 0, 0.0, false, i == 13)
		count.call("structure %d" % kinds[i][0], m)
		show.call(m, Vector3(i % 5 * 3.6, 0, i / 5 * 3.8), A.material())
	for i in 3:
		await look.call("structures%d" % i, Vector3(7.2, 0.8, i * 3.8), 13.0, 0.62)
	await look.call("structures_all", Vector3(7.2, 0, 3.8), 24.0, 0.95)
	# Towers of every height, a launchpad, and a ring of walls with a gate and a sluice.
	for i in 6:
		var m: ArrayMesh = A.structure(1, i, i + 1, 0, 0.0, i == 3, false, i == 3)
		count.call("tower %d" % (i + 1), m)
		show.call(m, Vector3(i * 2.8, 0, 14), A.material())
	await look.call("towers", Vector3(7, 1.2, 14), 15.0, 0.62)
	for i in 7:
		var kind: int = [2, 2, 3, 2, 16, 2, 2][i]
		show.call(A.structure(kind, 0, 2, 9 if i > 0 else 9 | 8 << 6, 0.6 if i == 2 else 0.0), Vector3(i, 0, 18), A.material())
		show.call(A.structure(2, 1, 1 + i % 3, 9), Vector3(8 + i, 0, 18), A.material())
	show.call(A.structure(1, 0, 3), Vector3(-2, 0, 18), A.material())
	for i in 64:
		if i == 0 or (i & 3) == 3 or i in [1, 2, 9, 5, 15, 31, 63]:
			show.call(A.structure(2, 3, 1, i), Vector3(7 + (i % 16) * 0.9, 0, 21 + (i / 16) * 1.5), A.material())
	count.call("wall 2", A.structure(2, 0, 2, 9))
	count.call("gate 2", A.structure(3, 0, 2, 9))
	await look.call("walls", Vector3(3, 0.5, 18), 9.0, 0.6)
	await look.call("walls_b", Vector3(9, 0.5, 20), 17.0, 0.8)
	# Building sites, damage, things.
	for i in 5:
		var k: Array = [[0, 3], [1, 3], [4, 2], [13, 2], [17, 5]][i]
		var n: Node3D = show.call(A.structure(k[0], i, k[1]), Vector3(i * 3.6, 0, 28), A.material(1.0, 0.0, 0.2 + 0.18 * i, false, k[1]))
		if A.has_method("scaffold"):
			var s := MeshInstance3D.new()
			s.mesh = A.scaffold(7, k[1])
			s.material_override = A.material()
			n.add_child(s)
	await look.call("sites", Vector3(7, 1.0, 28), 13.0, 0.7)
	for i in 5:
		show.call(A.structure([0, 1, 4, 13, 12][i], i, [3, 3, 2, 2, 2][i]), Vector3(i * 3.6, 0, 32), A.material(1.0, 0.2 + 0.2 * i))
	await look.call("damage", Vector3(7, 1.0, 32), 13.0, 0.7)
	var names := ["food", "timber", "stone", "metal", "crystal", "ruin", "charge", "shot0", "shot1", "shot2", "portal", "worm"]
	for i in names.size():
		count.call(names[i], A.thing(names[i]))
		show.call(A.thing(names[i]), Vector3(i * 1.3 + (2.0 if i > 10 else 0.0), 0.0 if i < 7 or i > 9 else 0.6, 36), A.material(1.0, 0.0, 1.0, true))
	for i in 6:
		show.call(A.glider(i, i + 1), Vector3(i * 2.6, 1.0, 39), A.material())
	await look.call("things", Vector3(4, 0.5, 36), 9.0, 0.7)
	await look.call("things_b", Vector3(9, 0.5, 37.5), 15.0, 0.8)
	# Figures: [kind, soldiers, load], and the poses each can take.
	var put := func(kind: int, n: Array, load_kind: int, p: Vector3, turn: float, pose: Color) -> void:
		var m: ArrayMesh = A.figure(kind, n, 0 if kind != 3 else 255, load_kind)
		var c: MultiMeshInstance3D = g._crowd(m, true)
		g._room(c.multimesh, 1)
		c.multimesh.set_instance_transform(0, Transform3D(Basis(Vector3.UP, turn), root.position + p))
		c.multimesh.set_instance_custom_data(0, pose)
	var list := [[0, [0, 0, 0], -1], [0, [0, 0, 0], 0], [0, [0, 0, 0], 2], [2, [1, 0, 0], -1], [4, [0, 0, 0], -1], [1, [1, 0, 0], -1], [1, [0, 1, 0], -1], [1, [0, 0, 1], -1], [1, [1, 1, 0], -1], [1, [1, 0, 1], -1], [1, [0, 1, 1], -1], [1, [1, 1, 1], -1], [1, [4, 0, 0], -1], [1, [0, 5, 0], -1], [1, [0, 0, 6], -1], [1, [2, 2, 2], -1], [3, [2, 1, 0], -1]]
	for i in list.size():
		var l: Array = list[i]
		var x: float = i * 1.05 if i < 12 else 12.6 + (i - 12) * 2.0
		count.call("figure %d %s" % [l[0], l[1]], A.figure(l[0], l[1], 0, l[2]))
		put.call(l[0], l[1], l[2], Vector3(x, 0, 46), 0.35, Color(i, 0, 0, 1))
		put.call(l[0], l[1], l[2], Vector3(x, 0, 49), PI - 0.6, Color(i, 0.55, 0, 1))
	await look.call("figures", Vector3(2.6, 0.4, 46), 4.6, 0.3)
	await look.call("figures_b", Vector3(8.2, 0.5, 46), 5.2, 0.3)
	await look.call("figures_c", Vector3(17, 1.4, 46), 11.0, 0.3)
	await look.call("figures_back", Vector3(4.5, 0.5, 49), 7.0, 0.4)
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
