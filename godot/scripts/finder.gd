# The open matches of the own network, found without typing an address. `chosen` gives the address.
extends VBoxContainer

const Look := preload("res://scripts/look.gd")

signal chosen(address: String)

var bridge: Object
var shown := ""
var since := 0.0
var next := 0.0
var own := PackedStringArray()


func _ready() -> void:
	add_theme_constant_override("separation", 6)
	for a: String in IP.get_local_addresses():
		if a.count(".") == 3:
			own.append(a)
	_show([])


func _process(delta: float) -> void:
	since += delta
	next -= delta
	if next > 0.0:
		return
	next = 0.25
	var list: Array = bridge.find(own)
	if str(list) != shown or (list.is_empty() and since > 4.0 and since - delta < 4.3):
		_show(list)


func _exit_tree() -> void:
	bridge.find_no_more()


func _show(list: Array) -> void:
	shown = str(list)
	for c in get_children():
		remove_child(c)
		c.queue_free()
	if list.is_empty():
		add_child(Look.label("Looking for open matches in your network …" if since < 4.0 else "No open match in your network yet. It appears here as soon as somebody opens one.", 14, Look.DIM))
	for a: Array in list:
		var v: PackedInt32Array = a[2]
		var text := "%s   map %d, size %d   %d of %d seats free" % [a[1], v[3], v[4], v[2], v[1]]
		var tip: String = a[0]
		if v[6] == 0:
			text += "   (another version of the game)"
		elif v[0] == 1:
			text += "   (running)"
			tip += ": a player who was in it can come back."
		var b := Look.button(text, func() -> void: chosen.emit(a[0]), tip, 16)
		b.custom_minimum_size.y = 40
		b.disabled = v[6] == 0 or v[2] == 0
		add_child(b)
