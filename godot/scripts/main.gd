# The program: the main menu, the lobby, and the match.
extends Node

const Look := preload("res://scripts/look.gd")
const Game := preload("res://scripts/game.gd")
const Hud := preload("res://scripts/hud.gd")
const Help := preload("res://scripts/help.gd")
const Designer := preload("res://scripts/designer.gd")
const Art := preload("res://scripts/art.gd")
const Sound := preload("res://scripts/sound.gd")
const Lobby := preload("res://scripts/lobby.gd")
const Finder := preload("res://scripts/finder.gd")
const PORT := 24710
const SAVES := "user://saves"

var bridge: Object
var ui: Control
var game: Game
var hud: Hud
var set_up := {name = "Player", number = 1, size = 96, speed = 10, seats = [[1, 0]], online = false, address = ""}
var status: Label
var lobby: Lobby
var waiting := false
var hosting := false
var sizes := [64, 80, 96, 128, 160, 200]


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
	menu()
	var args := OS.get_cmdline_user_args()
	if args.has("--test"):
		var person: bool = Array(args).any(func(a: String) -> bool: return a.begins_with("person"))
		var t: Node = load("res://scripts/test_person.gd" if person else "res://scripts/test_run.gd").new()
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
		bridge.key = c.get_value("player", "key", "")
	if bridge.key == "":
		# A match knows a returning player by this text.
		bridge.key = Crypto.new().generate_random_bytes(12).hex_encode()
		_save_options()


func _save_options() -> void:
	var c := ConfigFile.new()
	c.set_value("player", "name", set_up.name)
	c.set_value("player", "key", bridge.key)
	for k: String in ["number", "size", "speed", "address"]:
		c.set_value("match", k, set_up[k])
	c.save("user://options.cfg")


func _clear() -> void:
	if ui != null:
		ui.queue_free()
	ui = Control.new()
	ui.theme = Look.theme()
	ui.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(ui)


func _panel(items: Array, width := 520) -> void:
	_clear()
	var back := ColorRect.new()
	back.color = Color(0.05, 0.06, 0.08)
	back.set_anchors_preset(Control.PRESET_FULL_RECT)
	ui.add_child(back)
	var p := PanelContainer.new()
	var v := Look.column(items, 10)
	v.custom_minimum_size.x = width
	p.add_child(v)
	ui.add_child(p)
	p.set_anchors_and_offsets_preset(Control.PRESET_CENTER, Control.PRESET_MODE_MINSIZE)
	p.grow_horizontal = Control.GROW_DIRECTION_BOTH
	p.grow_vertical = Control.GROW_DIRECTION_BOTH


func _title(text: String) -> Label:
	var l := Look.label(text, 34, Look.GOLD)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return l


func _big(text: String, act: Callable, tip := "") -> Button:
	var b := Look.button(text, act, tip, 19)
	b.custom_minimum_size.y = 46
	return b


func menu(text := "") -> void:
	waiting = false
	var name_box := LineEdit.new()
	name_box.text = set_up.name
	name_box.max_length = 20
	name_box.custom_minimum_size.x = 260
	name_box.text_changed.connect(func(t: String) -> void:
		set_up.name = t if t.strip_edges() != "" else "Player"
		_save_options())
	var items := [_title("Undermine Time"), Look.row([Look.label("Your name"), name_box]),
		_big("Play against the computer", func() -> void: match_page(false)),
		_big("Play with others: open a match", func() -> void: match_page(true)),
		_big("Play with others: join a match", join_page),
		_big("Go on with a saved match", load_page),
		_big("Charge designs", design_page, "Draw and save shapes of charges."),
		_big("How to play", help_page),
		_big("Quit", func() -> void: get_tree().quit())]
	if text != "":
		var l := Look.label(text, 16, Look.BAD)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		items.insert(1, l)
	_panel(items)


func match_page(online: bool) -> void:
	set_up.online = online
	if online and set_up.seats.is_empty():
		set_up.seats = [[0, 0]]
	var rows := VBoxContainer.new()
	var fill := func(again: Callable) -> void:
		for c in rows.get_children():
			c.queue_free()
		for i: int in set_up.seats.size():
			var s: Array = set_up.seats[i]
			var dot := ColorRect.new()
			dot.color = Art.owner_colour(i + 1)
			dot.custom_minimum_size = Vector2(20, 20)
			var kinds := ["Computer: easy", "Computer: medium", "Computer: hard"]
			if set_up.online:
				kinds.append("Another person")
			rows.add_child(Look.row([dot, Look.label("Player %d" % (i + 2)),
				Look.pick(kinds, 3 if s[0] == 0 and set_up.online else clampi(s[0] - 1, 0, 2), func(k: int) -> void: s[0] = 0 if k == 3 else k + 1),
				Look.pick(["No team", "Team 1", "Team 2", "Team 3", "Team 4"], s[1], func(k: int) -> void: s[1] = k),
				Look.button("Remove", func() -> void:
					if set_up.seats.size() > 1:
						set_up.seats.remove_at(i)
						again.call(again))]))
	if not online:
		for s: Array in set_up.seats:
			if s[0] == 0:
				s[0] = 1
	elif set_up.seats.all(func(s: Array) -> bool: return s[0] != 0):
		set_up.seats[0][0] = 0
	fill.call(fill)
	var team := [0]
	var speeds := [7, 10, 15, 20]
	_panel([_title("Open a match" if online else "Play against the computer"),
		Look.row([Look.label("Map number"), Look.spin(set_up.number, 1, 99999, 1, func(v: int) -> void: set_up.number = v),
			Look.button("Another map", func() -> void: set_up.number = randi_range(1, 99999); match_page(online)),
			Look.label("The same number always gives the same map.", 13, Look.DIM)]),
		Look.row([Look.label("Size"), Look.pick(["Tiny 64", "Small 80", "Medium 96", "Large 128", "Very large 160", "Huge 200"], maxi(0, sizes.find(set_up.size)), func(i: int) -> void: set_up.size = sizes[i]),
			Look.label("   Speed"), Look.pick(["Slow", "Normal", "Fast ×1.5", "Faster ×2"], maxi(0, speeds.find(set_up.speed)), func(i: int) -> void: set_up.speed = speeds[i])]),
		Look.row([Look.label("You"), Look.pick(["No team", "Team 1", "Team 2", "Team 3", "Team 4"], 0, func(i: int) -> void: team[0] = i)]),
		rows,
		Look.button("Add a player", func() -> void:
			if set_up.seats.size() < 7:
				set_up.seats.append([2, 0])
				fill.call(fill)),
		_big("Open the match" if online else "Start", func() -> void:
			_save_options()
			var seats := PackedInt32Array([0, team[0]])
			for s: Array in set_up.seats:
				seats.append_array(PackedInt32Array(s))
			hosting = true
			if bridge.host(set_up.name, set_up.number, set_up.size, set_up.speed, seats, PORT if online else 0):
				if online:
					lobby_page()
				else:
					play()
					bridge.begin()
			else:
				menu("The match could not start: %s" % bridge.error)),
		Look.button("Back", menu)], 640)


func lobby_page() -> void:
	waiting = true
	lobby = Lobby.new()
	lobby.setup(bridge, hosting, PORT)
	_panel([_title("Waiting for players"), lobby, Look.button("Leave", func() -> void: bridge.leave(); menu())], 640)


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
	var finder := Finder.new()
	finder.bridge = bridge
	finder.chosen.connect(func(a: String) -> void: box.text = a; go.call())
	_panel([_title("Join a match"), finder, Look.row([Look.label("Address"), box]), _big("Join", go),
		Look.label("Whoever lost the connection joins again under the same name.", 14, Look.DIM), Look.button("Back", menu)])


func load_page() -> void:
	var items := [_title("Saved matches")]
	var files := Array(DirAccess.get_files_at(SAVES)).filter(func(f: String) -> bool: return f.ends_with(".match"))
	files.sort()
	files.reverse()
	if files.is_empty():
		items.append(Look.label("There is none yet. The menu inside a match saves it.", 15, Look.DIM))
	for f: String in files.slice(0, 12):
		items.append(Look.row([_big(f.get_basename(), func() -> void:
			hosting = true
			var bytes := FileAccess.get_file_as_bytes(SAVES + "/" + f)
			var about: Array = bridge.about(bytes)
			# A match of several people waits until they are back.
			var several: bool = about.size() > 0 and about[0][4] > 1
			if not bridge.restore(set_up.name, bytes, PORT if several else 0):
				menu(bridge.error)
			elif several:
				lobby_page()
			else:
				play()), Look.button("Watch", func() -> void:
				if bridge.watch(set_up.name, FileAccess.get_file_as_bytes(SAVES + "/" + f)):
					play()
				else:
					menu(bridge.error), "Shows the match from its start, at any speed."), Look.button("Delete", func() -> void:
				DirAccess.remove_absolute(SAVES + "/" + f)
				load_page())]))
	items.append(Look.button("Back", menu))
	_panel(items)


func help_page() -> void:
	_panel([_title("How to play"), Help.page(), Look.button("Back", menu)], 880)


func design_page() -> void:
	_clear()
	var d := Designer.new()
	d.closed.connect(menu)
	ui.add_child(d)
	d.set_anchors_and_offsets_preset(Control.PRESET_CENTER, Control.PRESET_MODE_MINSIZE)
	d.grow_horizontal = Control.GROW_DIRECTION_BOTH
	d.grow_vertical = Control.GROW_DIRECTION_BOTH
	d.setup(false, 343, false, true)
	d.open("Ball")


func play() -> void:
	if ui != null:
		ui.queue_free()
		ui = null
	hud = Hud.new()
	game = Game.new()
	game.setup(bridge, hud)
	add_child(game)
	add_child(hud)
	hud.attach(game)
	hud.leave.connect(leave)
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
