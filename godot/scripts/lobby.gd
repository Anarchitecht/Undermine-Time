# The waiting page of a match with several people: seats with colour, name, team and the mark
# "ready", a chat, and what the host may change. Every program shows what the server sent last.
extends VBoxContainer

const Look := preload("res://scripts/look.gd")
const Art := preload("res://scripts/art.gd")
const TEAMS := ["No team", "Team 1", "Team 2", "Team 3", "Team 4"]
const KINDS := {0: "Open for a person", 2: "Computer: medium", 3: "Computer: hard"}   # by strength

var bridge: Object
var hosting := false
var seats: Array = []        # [[strength, team, taken, ready], name] for each seat
var mine := -1
var host_seat := -1
var rows := VBoxContainer.new()
var about := Look.label("", 15, Look.DIM)
var lines := RichTextLabel.new()
var box := LineEdit.new()
var go: Button
var state := Look.label("", 14, Look.DIM)


func setup(b: Object, is_host: bool, port: int) -> void:
	bridge = b
	hosting = is_host
	add_theme_constant_override("separation", 10)
	about.text = "Connecting …"
	add_child(about)
	rows.add_theme_constant_override("separation", 4)
	add_child(rows)
	lines.custom_minimum_size = Vector2(0, 110)
	lines.scroll_following = true
	lines.focus_mode = Control.FOCUS_NONE
	add_child(lines)
	box.placeholder_text = "Message to everyone"
	box.max_length = 200
	box.keep_editing_on_text_submit = true
	box.text_submitted.connect(func(t: String) -> void:
		box.clear()
		if t.strip_edges() != "":
			bridge.talk(t))
	add_child(box)
	if hosting:
		var ips := []
		for a: String in IP.get_local_addresses():
			if a.count(".") == 3 and not a.begins_with("127.") and not a.begins_with("169.254."):
				ips.append(a)
		var l := Look.label("Players in your own network find this match on the page \"Join a match\", or join with your address: %s. Over the internet the router must forward TCP port %d to this computer, and others use your public address." % [", ".join(ips), port], 13, Look.DIM)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size.x = 600
		add_child(l)
	add_child(state)
	if hosting:
		go = Look.button("Start the match", func() -> void: bridge.begin(), "Seats without a person go to the computer.", 19)
	else:
		go = Look.button("I am ready", func() -> void: bridge.ready(not _ready_now()), "The host sees who is ready.", 19)
		go.disabled = true
	go.custom_minimum_size.y = 46
	add_child(go)


func _ready_now() -> bool:
	return mine >= 0 and mine < seats.size() and seats[mine][0][3] == 1


# Takes in what `Bridge.poll` gave.
func take(m: Dictionary) -> void:
	if m.has("lobby"):
		seats = m.lobby
		mine = m.about[4]
		host_seat = m.about[5]
		about.text = "Map %d, size %d, speed × %.1f" % [m.about[0], m.about[1], m.about[2] / 10.0]
		_fill()
	if m.has("loading"):
		state.text = "The saved match is computed: %d %%" % m.loading
	if m.has("talk"):
		for t: Array in m.talk:
			say(t[0], t[1])


func say(who: String, text: String) -> void:
	if who == "":
		lines.push_color(Look.DIM)
		lines.add_text(text)
	else:
		var i := seats.find_custom(func(s: Array) -> bool: return s[1] == who)
		lines.push_color(Art.owner_colour(maxi(0, i)).lightened(0.4))
		lines.add_text(who + ": ")
		lines.pop()
		lines.push_color(Look.INK)
		lines.add_text(text)
	lines.pop()
	lines.newline()


func _fill() -> void:
	for c in rows.get_children():
		rows.remove_child(c)
		c.queue_free()
	var waits := 0
	var free := 0
	for i in seats.size():
		var v: PackedInt32Array = seats[i][0]
		var person := v[2] == 1
		var dot := ColorRect.new()
		dot.color = Art.owner_colour(i)
		dot.custom_minimum_size = Vector2(20, 28)
		var name := Look.label(seats[i][1] if person else ("free" if v[0] == 0 else "Computer"), 16)
		name.custom_minimum_size.x = 170
		name.clip_text = true
		if not person:
			name.add_theme_color_override("font_color", Look.DIM)
		var items: Array = [dot, name]
		if hosting and not person:
			var k := Look.pick(KINDS.values(), KINDS.keys().find(v[0]), func(x: int) -> void: bridge.set_seat(i, KINDS.keys()[x], v[1]))
			k.custom_minimum_size.x = 180
			items.append(k)
		else:
			var text: String = KINDS[v[0]]
			if person:
				text = "opened the match" if i == host_seat else ("ready" if v[3] == 1 else "not ready yet")
			elif v[0] == 0:
				text = "waits for a person"
			var l := Look.label(text, 14, Look.GOOD if person and v[3] == 1 else Look.DIM)
			l.custom_minimum_size.x = 180
			items.append(l)
		if hosting or i == mine:
			items.append(Look.pick(TEAMS, clampi(v[1], 0, 4), func(x: int) -> void: bridge.set_seat(i, v[0], x)))
		else:
			items.append(Look.label(TEAMS[clampi(v[1], 0, 4)], 14, Look.DIM))
		items.append(Look.space())
		if not person and v[0] == 0:
			free += 1
			items.append(Look.button("Sit here", func() -> void: bridge.sit(i), "Changes your colour and your place on the map.", 13))
		elif hosting and person and i != mine:
			items.append(Look.button("Send away", func() -> void: bridge.send_away(i), "", 13))
		if person and i != host_seat and v[3] == 0:
			waits += 1
		rows.add_child(Look.row(items, 8))
	if hosting:
		state.text = "Everybody is ready." if waits + free == 0 else "%s%s" % ["%d not ready yet. " % waits if waits > 0 else "",
			"%d seats are free: they go to the computer at the start." % free if free > 0 else ""]
	else:
		go.disabled = mine < 0
		go.text = "I am not ready yet" if _ready_now() else "I am ready"
		state.text = "The player who opened the match starts it."
