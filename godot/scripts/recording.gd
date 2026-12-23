# The bar under a recording of a saved match: time, speed, a jump to any moment, and whose view is
# shown. It is made when the first message of a recording arrives.
extends PanelContainer

const Look := preload("res://scripts/look.gd")
const PACES := [0, 1, 2, 4, 8, 16, 32, 64]

var bridge: Object
var hud: Node
var slide := HSlider.new()
var time := Look.label("", 15)
var pace: OptionButton
var seat: OptionButton
var drag := false
var last := PackedInt32Array([0, 1, 1, 0])


func setup(b: Object, h: Node) -> void:
	bridge = b
	hud = h
	hud.root.add_child(self)
	# What a player has to do next is of no use here.
	hud.guide_on = false
	hud.guide.visible = false
	hud.banner.visible = false
	theme = Look.theme()
	pace = Look.pick(["Pause", "× 1", "× 2", "× 4", "× 8", "× 16", "× 32", "× 64"], 1, func(i: int) -> void: bridge.pace(PACES[i]))
	seat = Look.pick([], -1, func(i: int) -> void: bridge.sit(i))
	slide.custom_minimum_size = Vector2(380, 24)
	slide.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	slide.focus_mode = Control.FOCUS_NONE
	slide.tooltip_text = "Drag to another moment. A jump back computes the match again from its start."
	slide.drag_started.connect(func() -> void: drag = true)
	slide.drag_ended.connect(func(_c: bool) -> void:
		drag = false
		bridge.go_to(int(slide.value)))
	time.custom_minimum_size.x = 130
	add_child(Look.row([Look.label("Recording", 15, Look.GOLD), pace, slide, time, Look.label("View of", 14, Look.DIM), seat], 10))
	set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP, Control.PRESET_MODE_MINSIZE)
	grow_horizontal = Control.GROW_DIRECTION_BOTH
	offset_top = 50


func _clock(t: int) -> String:
	return "%d:%02d" % [t / 1200, t / 20 % 60]


# `players` holds what is known of each player, with the name from the 7th number on.
func take(m: Dictionary, players: Dictionary) -> void:
	if seat.item_count != players.size():
		seat.clear()
		for i in players.size():
			seat.add_item(hud.player_name(i))
			seat.selected = last[3]
	if m.has("loading"):
		time.text = "computing %d %%" % m.loading
	if m.has("recording"):
		last = m.recording
		slide.max_value = last[1]
		if not drag:
			slide.set_value_no_signal(last[0])
		time.text = "%s of %s" % [_clock(last[0]), _clock(last[1])]
		if not pace.get_popup().visible:
			pace.select(maxi(0, PACES.rfind(last[2])))
		if last[3] >= 0 and last[3] < seat.item_count and not seat.get_popup().visible:
			seat.select(last[3])
