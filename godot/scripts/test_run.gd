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
