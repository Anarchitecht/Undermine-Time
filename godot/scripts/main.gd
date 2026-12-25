# The program: the main menu, the lobby, and the match.
extends Node

const Look := preload("res://scripts/look.gd")
const Game := preload("res://scripts/game.gd")
const Hud := preload("res://scripts/hud.gd")
const Help := preload("res://scripts/help.gd")
const Designer := preload("res://scripts/designer.gd")
const Art := preload("res://scripts/art.gd")
const Settings := preload("res://scripts/settings.gd")
const Backdrop := preload("res://scripts/backdrop.gd")
const Sound := preload("res://scripts/sound.gd")
const Lobby := preload("res://scripts/lobby.gd")
const Finder := preload("res://scripts/finder.gd")
const Practice := preload("res://scripts/practice.gd")
const PORT := 24710
const SAVES := "user://saves"

var bridge: Object
var ui: Control
var game: Game
var hud: Hud
var set_up := {name = "Player", number = 1, size = 96, speed = 10, seats = [[1, 0]], team = 0, online = false, address = ""}
var status: Label
var lobby: Lobby
var waiting := false
var hosting := false
var sizes := [64, 80, 96, 128, 160, 200]
var scene: Node3D
var back := Callable()       # what Escape does on the present page


func _ready() -> void:
	if not ClassDB.class_exists("Bridge"):
		OS.alert("The library of the game (godot_bridge) is missing next to the program.", "Undermine Time")
		get_tree().quit(1)
		return
	bridge = ClassDB.instantiate("Bridge")
	RenderingServer.set_default_clear_color(Color(0.05, 0.06, 0.08))
	get_window().min_size = Vector2i(1100, 680)
	DirAccess.make_dir_recursive_absolute(SAVES)
	_load_options()
	add_child(Sound.new())
	bridge.keep_in(ProjectSettings.globalize_path(SAVES), Time.get_time_zone_from_system().bias)
	var args := OS.get_cmdline_user_args()
	if not args.has("--test"):
		Settings.use(get_window())
	menu()
	if args.has("--test"):
		var t: Node = load("res://scripts/person.gd" if args.has("person") else "res://scripts/test_run.gd").new()
		t.main = self
		add_child(t)


func _load_options() -> void:
	var c := ConfigFile.new()
	if c.load("user://options.cfg") == OK:
		set_up.name = c.get_value("player", "name", "Player")
		set_up.number = c.get_value("match", "number", 1)
		set_up.size = c.get_value("match", "size", 96)
		set_up.speed = c.get_value("match", "speed", 10)
		set_up.address = c.get_value("match", "address", "")
		set_up.team = clampi(c.get_value("match", "team", 0), 0, 4)
		var seats: Variant = c.get_value("match", "seats", [[1, 0]])
		if seats is Array and seats.size() in range(1, 8) and seats.all(func(x: Variant) -> bool: return x is Array and x.size() == 2 and x[0] is int and x[1] is int):
			set_up.seats = seats.map(func(x: Array) -> Array: return [clampi(x[0], 0, 3), clampi(x[1], 0, 4)])
		bridge.key = c.get_value("player", "key", "")
	if bridge.key == "":
		# A match knows a returning player by this text.
		bridge.key = Crypto.new().generate_random_bytes(12).hex_encode()
		_save_options()


func _save_options() -> void:
	var c := ConfigFile.new()
	c.set_value("player", "name", set_up.name)
	c.set_value("player", "key", bridge.key)
	for k: String in ["number", "size", "speed", "address", "team", "seats"]:
		c.set_value("match", k, set_up[k])
	c.save("user://options.cfg")


func _clear() -> void:
	if ui != null:
		ui.queue_free()
	back = Callable()
	if scene == null:
		scene = Backdrop.new()
		add_child(scene)
	ui = Control.new()
	ui.theme = Look.theme()
	ui.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(ui)


# A page in the middle of the screen.
func _panel(items: Array, width := 520, go_back := Callable()) -> PanelContainer:
	_clear()
	back = go_back
	var shade := ColorRect.new()
	shade.color = Color(0.02, 0.03, 0.05, 0.45)
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	ui.add_child(shade)
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", Look.flat(Color(0.055, 0.068, 0.092, 0.94), Color(0.32, 0.40, 0.50), 1, 8, 20))
	var v := Look.column(items, 12)
	v.custom_minimum_size.x = width
	p.add_child(v)
	ui.add_child(p)
	Look.centre(p)
	return p


func _title(text: String) -> Label:
	return Look.label(text, 30, Look.GOLD)


func _big(text: String, act: Callable, tip := "") -> Button:
	var b := Look.button(text, act, tip, 19)
	b.custom_minimum_size.y = 46
	return b


func _back() -> Button:
	return Look.button("Back (Esc)", func() -> void: back.call())


func _unhandled_key_input(e: InputEvent) -> void:
	if e.pressed and e.keycode == KEY_ESCAPE and ui != null and back.is_valid():
		get_viewport().set_input_as_handled()
		back.call()


func menu(text := "") -> void:
	waiting = false
	_clear()
	# The left side is dark, so that the text stands out; the scene shows on the right.
	var fade := TextureRect.new()
	var g := GradientTexture2D.new()
	g.gradient = Gradient.new()
	g.gradient.set_color(0, Color(0.02, 0.03, 0.045, 0.96))
	g.gradient.set_color(1, Color(0.02, 0.03, 0.045, 0.0))
	fade.texture = g
	fade.stretch_mode = TextureRect.STRETCH_SCALE
	fade.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	fade.set_anchors_preset(Control.PRESET_FULL_RECT)
	fade.anchor_right = 0.55
	ui.add_child(fade)
	var name_box := LineEdit.new()
	name_box.text = set_up.name
	name_box.max_length = 20
	name_box.custom_minimum_size.x = 250
	name_box.text_changed.connect(func(t: String) -> void:
		set_up.name = t if t.strip_edges() != "" else "Player"
		_save_options())
	name_box.text_submitted.connect(func(_t: String) -> void: name_box.release_focus())
	var items: Array = [Look.label("Undermine Time", 54, Look.GOLD), Look.label("Dig under your enemy. Turn time back.", 17, Look.DIM)]
	if text != "":
		var l := Look.label(text, 16, Look.BAD)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size.x = 420
		items.append(l)
	var gap := Control.new()
	gap.custom_minimum_size.y = 8
	items.append(gap)
	var saves := _saves()
	if not saves.is_empty():
		items.append(_big("Continue the last match", _open_save.bind(saves[0].get_basename()), saves[0].get_basename()))
	items += [_big("Practice", Practice.page.bind(self), "Short lessons, each in a match of a few minutes."),
		_big("Play against the computer", match_page.bind(false)),
		_big("Open a match for others", match_page.bind(true), "Others join over the network."),
		_big("Join a match", join_page),
		_big("Saved matches", load_page),
		_big("Charge designs", design_page, "Draw and save shapes of charges.")]
	var last := [_big("How to play", help_page), _big("Settings", settings_page), _big("Quit", func() -> void: get_tree().quit())]
	for b: Button in last:
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	items.append(Look.row(last, 10))
	items.append(Look.row([Look.label("Your name"), name_box], 12))
	var v := Look.column(items, 9)
	v.custom_minimum_size.x = 420
	ui.add_child(v)
	v.set_anchors_and_offsets_preset(Control.PRESET_CENTER_LEFT, Control.PRESET_MODE_MINSIZE)
	v.offset_left = 70
	v.grow_vertical = Control.GROW_DIRECTION_BOTH


func settings_page() -> void:
	_panel([_title("Settings"), Settings.page(get_window()), Look.row([Look.button("Keys …", keys_page), Look.space(), _back()])], 520, menu)


func keys_page() -> void:
	_panel([_title("Keys"), Settings.keys_page(), _back()], 900, settings_page)


const TEAMS := ["No team", "Team 1", "Team 2", "Team 3", "Team 4"]
const STRENGTH := ["", "Easy: builds slowly and does not attack in the first 15 minutes.",
	"Medium: attacks, and uses spies and charges.", "Hard: grows fast, and attacks city centers and time towers with charges."]


func match_page(online: bool) -> void:
	set_up.online = online
	for s: Array in set_up.seats:
		if s[0] == 0 and not online:
			s[0] = 1
	if online and set_up.seats.all(func(s: Array) -> bool: return s[0] != 0):
		set_up.seats[0][0] = 0
	var rows := Look.column([], 6)
	rows.custom_minimum_size = Vector2(560, 308)
	var about := Look.label("", 13, Look.DIM)
	about.custom_minimum_size = Vector2(560, 58)
	about.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var go := _big("Open the match" if online else "Start the match", _start)
	var add := Button.new()
	add.text = "Add a player"
	add.focus_mode = Control.FOCUS_NONE
	var tell := func() -> void:
		var teams: Array = [set_up.team] + set_up.seats.map(func(s: Array) -> int: return s[1])
		var alone: bool = teams[0] != 0 and teams.all(func(t: int) -> bool: return t == teams[0])
		var text: Array[String] = []
		for k in [1, 2, 3]:
			if set_up.seats.any(func(s: Array) -> bool: return s[0] == k):
				text.append(STRENGTH[k])
		about.text = "Every player is on the same team, so nobody has an enemy. Choose another team." if alone else "\n".join(text)
		about.add_theme_color_override("font_color", Look.BAD if alone else Look.DIM)
		go.disabled = alone
		add.disabled = set_up.seats.size() >= 7
	var fill := func(again: Callable) -> void:
		for c in rows.get_children():
			rows.remove_child(c)
			c.queue_free()
		rows.add_child(_seat_row(0, set_up.name, Look.label("You", 15, Look.DIM), set_up.team, func(k: int) -> void: set_up.team = k; tell.call(), Look.space()))
		for i: int in set_up.seats.size():
			var s: Array = set_up.seats[i]
			var kinds := ["Computer: easy", "Computer: medium", "Computer: hard"]
			if set_up.online:
				kinds.append("Another person")
			var kind := Look.pick(kinds, 3 if s[0] == 0 else clampi(s[0] - 1, 0, 2), func(k: int) -> void:
				s[0] = 0 if k == 3 else k + 1
				tell.call())
			var away := Look.button("Remove", func() -> void:
				set_up.seats.remove_at(i)
				again.call(again))
			away.disabled = set_up.seats.size() < 2
			rows.add_child(_seat_row(i + 1, "Player %d" % (i + 2), kind, s[1], func(k: int) -> void: s[1] = k; tell.call(), away))
		tell.call()
	add.pressed.connect(func() -> void:
		set_up.seats.append([set_up.seats[-1][0], 0])
		fill.call(fill))
	fill.call(fill)
	var speeds := [7, 10, 15, 20]
	var number := Look.spin(set_up.number, 1, 99999, 1, func(v: int) -> void: set_up.number = v)
	number.custom_minimum_size.x = 110
	var left := Look.column([Look.label("Map", 19, Look.GOLD),
		Look.label("Number", 14, Look.DIM), Look.row([number, Look.button("Another map", func() -> void: number.value = randi_range(1, 99999))]),
		Look.label("The same number, size and players\nalways give the same map.", 13, Look.DIM),
		Look.label("Size", 14, Look.DIM), Look.pick(["Tiny, 64 cells wide", "Small, 80", "Medium, 96", "Large, 128", "Very large, 160", "Huge, 200"], maxi(0, sizes.find(set_up.size)), func(i: int) -> void: set_up.size = sizes[i]),
		Look.label("Small and medium maps suit 2 players,\nlarger ones 3 to 8. On a small map the\nfirst fight comes sooner.", 13, Look.DIM),
		Look.label("Speed", 14, Look.DIM), Look.pick(["Slow, × 0.7", "Normal", "Fast, × 1.5", "Faster, × 2"], maxi(0, speeds.find(set_up.speed)), func(i: int) -> void: set_up.speed = speeds[i])], 7)
	left.custom_minimum_size.x = 280
	var right := Look.column([Look.label("Players", 19, Look.GOLD), rows, add, about], 8)
	go.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_panel([_title("Open a match for others" if online else "Play against the computer"), Look.row([left, VSeparator.new(), right], 22),
		Look.row([_back(), go], 12)], 900, menu)


func _seat_row(i: int, name: String, kind: Control, team: int, then: Callable, last: Control) -> Control:
	var dot := ColorRect.new()
	dot.color = Art.owner_colour(i)
	dot.custom_minimum_size = Vector2(8, 32)
	var l := Look.label(name, 15)
	l.custom_minimum_size.x = 170
	l.clip_text = true
	kind.custom_minimum_size.x = 176
	var t := Look.pick(TEAMS, team, then)
	t.custom_minimum_size.x = 104
	return Look.row([dot, l, kind, t, last], 8)


func _start() -> void:
	_save_options()
	var seats := PackedInt32Array([0, set_up.team])
	for s: Array in set_up.seats:
		seats.append_array(PackedInt32Array(s))
	hosting = true
	if bridge.host(set_up.name, set_up.number, set_up.size, set_up.speed, seats, PORT if set_up.online else 0):
		if set_up.online:
			lobby_page()
		else:
			play()
			bridge.begin()
	else:
		menu("The match could not start: %s" % bridge.error)


func lobby_page() -> void:
	waiting = true
	lobby = Lobby.new()
	lobby.setup(bridge, hosting, PORT)
	var go := func() -> void:
		bridge.leave()
		menu()
	_panel([_title("Waiting for players"), lobby, Look.button("Leave (Esc)", go)], 640, go)


func _process(_d: float) -> void:
	if not waiting:
		return
	var m: Dictionary = bridge.poll()
	lobby.take(m)
	if m.has("refused"):
		bridge.leave()
		menu(m.refused)
	elif m.has("lost"):
		bridge.leave()
		menu(m.lost)
	elif m.has("welcome"):
		waiting = false
		play()
		game.player = m.welcome
		game.number = m.number
		game.started = true
		game.take(m)


func join_page() -> void:
	var box := LineEdit.new()
	box.text = set_up.address
	box.placeholder_text = "Address, for example 192.168.1.20"
	box.custom_minimum_size.x = 340
	var go := func(_t := "") -> void:
		set_up.address = box.text.strip_edges()
		_save_options()
		hosting = false
		var a: String = set_up.address
		if not a.contains(":"):
			a += ":%d" % PORT
		bridge.join(set_up.name, a)
		lobby_page()
	box.text_submitted.connect(go)
	box.gui_input.connect(func(e: InputEvent) -> void:
		if e is InputEventKey and e.pressed and e.keycode == KEY_ESCAPE:
			box.accept_event()
			menu())
	var finder := Finder.new()
	finder.bridge = bridge
	finder.chosen.connect(func(a: String) -> void: box.text = a; go.call())
	_panel([_title("Join a match"), finder, Look.row([Look.label("Address"), box]), _big("Join", go),
		Look.label("Whoever lost the connection joins again under the same name.", 14, Look.DIM), _back()], 520, menu)


func _saves() -> Array:
	var files := Array(DirAccess.get_files_at(SAVES)).filter(func(f: String) -> bool: return f.ends_with(".match"))
	files.sort()
	files.reverse()
	return files


func _open_save(name: String) -> void:
	hosting = true
	set_up.online = false
	var bytes := FileAccess.get_file_as_bytes(SAVES + "/" + name + ".match")
	var about: Array = bridge.about(bytes)
	# A match of several people waits until they are back.
	var several: bool = about.size() > 0 and about[0][4] > 1
	if not bridge.restore(set_up.name, bytes, PORT if several else 0):
		menu(bridge.error)
	elif several:
		lobby_page()
	else:
		play()


func load_page() -> void:
	var files := _saves()
	var list := Look.column([], 6)
	if files.is_empty():
		list.add_child(Look.label("There is none yet. The menu inside a match saves it.", 15, Look.DIM))
	for f: String in files:
		var b := _big(f.get_basename(), _open_save.bind(f.get_basename()))
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		list.add_child(Look.row([b, Look.button("Watch", func() -> void:
			if bridge.watch(set_up.name, FileAccess.get_file_as_bytes(SAVES + "/" + f)):
				play()
			else:
				menu(bridge.error), "Shows the match from its start, at any speed."),
			Look.button("Delete", func() -> void:
				DirAccess.remove_absolute(SAVES + "/" + f)
				load_page())]))
	var s := ScrollContainer.new()
	s.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	s.custom_minimum_size = Vector2(620, minf(420, 54 * maxi(1, files.size())))
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	s.add_child(list)
	_panel([_title("Saved matches"), s, Look.label("The program computes a saved match again up to its moment, so a long one takes a while to open.", 13, Look.DIM), _back()], 620, menu)


func help_page() -> void:
	_panel([_title("How to play"), Help.page(minf(560.0, get_viewport().get_visible_rect().size.y - 190.0)), _back()], 880, menu)


func design_page() -> void:
	_clear()
	back = menu
	var d := Designer.new()
	d.closed.connect(menu)
	ui.add_child(d)
	Look.centre(d)
	d.setup(false, 343, false, true)
	d.open("Ball")


func play() -> void:
	if ui != null:
		ui.queue_free()
		ui = null
	if scene != null:
		scene.queue_free()
		scene = null
	hud = Hud.new()
	hud.hosting = hosting
	game = Game.new()
	game.setup(bridge, hud)
	add_child(game)
	add_child(hud)
	hud.attach(game)
	hud.leave.connect(leave)
	hud.again.connect(func() -> void:
		leave()
		if set_up.online:
			match_page(true)
		else:
			_start())
	hud.save_match.connect(func() -> void: bridge.save())
	game.saved.connect(func(b: PackedByteArray) -> void:
		var t := Time.get_datetime_string_from_system(false, true).replace(":", "-")
		var name := "%s  map %d" % [t, game.number]
		var f := FileAccess.open(SAVES + "/" + name + ".match", FileAccess.WRITE)
		if f != null:
			f.store_buffer(b)
			hud.note("Saved: " + name))


func leave() -> void:
	game.queue_free()
	hud.queue_free()
	game = null
	hud = null
	bridge.leave()
	menu()
