# Practice: short matches with a prepared start, each with a goal that the program checks. This
# file holds the list of lessons, the page that shows them, and the file of finished lessons.
extends RefCounted

const Look := preload("res://scripts/look.gd")
const Run := preload("res://scripts/practice_run.gd")
const FILE := "user://practice.cfg"

# Every lesson that can be played, in the order in which they build on each other.
const LESSONS := [
	preload("res://scripts/practice_land.gd"),
	preload("res://scripts/practice_work.gd"),
	preload("res://scripts/practice_fight.gd"),
	preload("res://scripts/practice_wall.gd"),
	preload("res://scripts/practice_dig.gd"),
	preload("res://scripts/practice_spy.gd"),
	preload("res://scripts/practice_time.gd"),
	preload("res://scripts/practice_water.gd"),
]


static func finished(id: String) -> bool:
	var c := ConfigFile.new()
	return c.load(FILE) == OK and c.get_value("finished", id, false)


static func finish(id: String) -> void:
	var c := ConfigFile.new()
	c.load(FILE)
	c.set_value("finished", id, true)
	c.save(FILE)


# The page of the main menu.
static func page(main: Node) -> void:
	var list := Look.column([], 8)
	var next := -1
	for i in LESSONS.size():
		if next < 0 and not finished(LESSONS[i].ID):
			next = i
	for i in LESSONS.size():
		var l: GDScript = LESSONS[i]
		var done := finished(l.ID)
		var b := Look.button("%d.  %s" % [i + 1, l.NAME], start.bind(main, i), "", 18)
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.custom_minimum_size = Vector2(330, 48)
		if i == next:
			b.add_theme_color_override("font_color", Look.GOLD)
		var about := Look.label(l.ABOUT, 14, Look.DIM)
		about.custom_minimum_size.x = 380
		about.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		about.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		var state := Look.label("Finished" if done else "%d min" % l.MINUTES, 14, Look.GOOD if done else Look.DIM)
		state.custom_minimum_size.x = 70
		list.add_child(Look.row([b, about, state], 14))
	main._panel([main._title("Practice"),
		Look.label("Short matches that teach one thing each. They say what to do and show where.", 15, Look.DIM),
		list, main._back()], 830, main.menu)


static func start(main: Node, i: int) -> void:
	main.hosting = true
	main.set_up.online = false
	if not main.bridge.practice(main.set_up.name, 1, 64):
		main.menu(main.bridge.error)
		return
	main.play()
	main.bridge.begin()
	var run := Run.new()
	run.main = main
	run.number = i
	run.lesson = LESSONS[i]
	main.game.add_child(run)
