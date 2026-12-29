# One match on the screen: takes in what the server sends, keeps figures and structures up to
# date, and turns the player's clicks into commands.
extends Node3D

const R := preload("res://scripts/rules.gd")
const Art := preload("res://scripts/art.gd")
const Lattice := preload("res://scripts/lattice.gd")
const Terrain := preload("res://scripts/terrain.gd")
const Cam := preload("res://scripts/camera.gd")
const Sound := preload("res://scripts/sound.gd")
const Bits := preload("res://scripts/bits.gd")
const Recording := preload("res://scripts/recording.gd")
const Quality := preload("res://scripts/quality.gd")
const Settings := preload("res://scripts/settings.gd")
const LH := Art.LH

signal ended
signal saved(bytes: PackedByteArray)

var bridge: Object
var hud: Node
var cam: Cam
var land: Terrain
var sound: Sound
var player := 0
var tick := 0
var work_ms := 0.0      # time that this script needs for one picture
var number := 0
var started := false
var arriving := false
var whole := false      # the last frame held everything: nothing in it has just happened
var units := {}         # id -> {v, node, from, to, t, pos, face}
var blds := {}          # id -> {v, node, key}
var own := {}           # id -> ints
var items := {}         # kind -> {id -> ints}
var things := {}        # "kind:id" -> Node3D
var me := PackedInt32Array()
var status := PackedInt32Array([-1, 0, -1, -1, 0, 10, 0])
var techs: Array = []
var kinds: Array = []
var selection: Array[int] = []
var chosen := 0         # the selected structure, or 0
var chosen_more: Array[int] = []
var groups := {}
var hover := PackedInt32Array()
var hover_unit := 0
var hover_bld := 0
var see := 0
var lattice: Node3D
var crowd_glass := {}    # figures that are seen through, by the same keys as `crowd`
var crowd_below := {}    # figures in tunnels
var beat := 0
var view_style := 1     # the style of level views: 1 cut, 2 the level alone, 3 all
var own_level := false   # the view shows the level of the selected unit
var alarms: Array = []  # where and when the player was attacked, the newest last
var alarm_at := -1
var alarm_seen := 0
var chosen_job := 0     # the selected digging order, or 0
var watched := {}       # the last order to go somewhere: whether the units get there
var formation := 0
var rally_mark: MeshInstance3D
var ghosts: MultiMeshInstance3D
var marks: MultiMeshInstance3D
var rings: MultiMeshInstance3D
var crowd := {}
var shots: Array = []
var bits: Bits
var fallen := {}      # figures of units that are gone, until they lie on the ground
var dust_at := 0.0
var env: Environment
var drag_from := Vector2.INF
var dragging := false
var press_time := 0.0
var answers := {}
var query_id := 0
var tool := {}
var held_digits := {}
var frame_time := 0.1
var since_frame := 0.0
var card_dirty := true
var picture_at := 0.0
var sun: DirectionalLight3D
var recording: Recording  # the bar of a recording, or nothing
var mouse_override := Vector2.INF


func setup(b: Object, h: Node) -> void:
	bridge = b
	hud = h
	techs = bridge.techs()
	kinds = bridge.kinds()


func _ready() -> void:
	var world := WorldEnvironment.new()
	var e := Environment.new()
	env = e
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color(0.035, 0.04, 0.055)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.80, 0.86, 1.0)
	e.ambient_light_energy = 0.42
	e.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	world.environment = e
	add_child(world)
	sun = DirectionalLight3D.new()
	sun.rotation = Vector3(deg_to_rad(-52), deg_to_rad(-35), 0)
	sun.light_energy = 0.95
	sun.light_color = Color(1.0, 0.97, 0.90)
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 90.0
	add_child(sun)
	Quality.use(Quality.level(), get_viewport(), sun, env)
	cam = Cam.new()
	add_child(cam)
	cam.make_current()
	land = Terrain.new()
	land.bridge = bridge
	add_child(land)
	land.cut_changed.connect(_veil_all)
	lattice = Lattice.new()
	lattice.game = self
	add_child(lattice)
	bits = Bits.new()
	add_child(bits)
	sound = Sound.here
	sound.game = self
	ghosts = _cells_node()
	marks = _cells_node()
	rings = _crowd(Art.thing("ring"), false)
	rings.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	rally_mark = MeshInstance3D.new()
	rally_mark.mesh = Art.thing("ring")
	rally_mark.material_override = Art.material()
	rally_mark.visible = false
	rally_mark.scale = Vector3(0.4, 1, 0.4)
	add_child(rally_mark)


func _cells_node() -> MultiMeshInstance3D:
	var m := MultiMeshInstance3D.new()
	m.multimesh = MultiMesh.new()
	m.multimesh.transform_format = MultiMesh.TRANSFORM_3D
	m.multimesh.use_colors = true
	m.multimesh.mesh = Art.thing("hex")
	var s := ShaderMaterial.new()
	s.shader = load("res://shaders/ghost.gdshader")
	m.material_override = s
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(m)
	return m


# ---- what arrives ----

func _process(delta: float) -> void:
	var t0 := Time.get_ticks_usec()
	_step(delta)
	work_ms = lerpf(work_ms, (Time.get_ticks_usec() - t0) / 1000.0, 0.1)


func _step(delta: float) -> void:
	var m: Dictionary = bridge.poll()
	if m.has("lobby"):
		hud.lobby(m.lobby)
	if m.has("refused"):
		hud.stop(m.refused)
	if m.has("lost"):
		hud.stop(m.lost + " You can join again from the main menu.")
	if m.has("loading"):
		hud.banner.text = "The saved match is computed: %d %%" % m.loading if m.loading < 100 else ""
	if m.has("recording") or recording != null:
		if recording == null:
			recording = Recording.new()
			recording.setup(bridge, hud)
		recording.take(m, table(R.It.PLAYER))
	if m.has("saved"):
		saved.emit(m.saved)
	if m.has("welcome"):
		player = m.welcome
		number = m.number
		started = true
		hud.begin()
	if not started:
		return
	since_frame += delta
	if m.frames > 0:
		frame_time = clampf(lerpf(frame_time, since_frame, 0.2), 0.05, 0.25)
		since_frame = 0.0
		take(m)
	for a: Array in m.answers:
		if answers.has(a[0]):
			(answers[a[0]] as Callable).call(a[1], a[2])
			answers.erase(a[0])
	for e: Array in m.events:
		event(e[0], e[1])
	move_units(delta)
	arrive()
	effects(delta)
	# The shadow picture covers what is in view and no more, so that near shadows are sharp.
	sun.directional_shadow_max_distance = clampf(cam.dist * 2.4, 24.0, 160.0)
	land.refresh(cam.target)
	look_under_mouse()
	digits(delta)
	draw_tool()
	draw_marks()
	picture_at -= delta
	if picture_at <= 0.0:
		picture_at = 0.6
		hud.minimap(bridge.picture(PackedColorArray(Art.COLOURS), -1 if land.style == 0 else land.high(), R.crystal(0)), bridge.size())
	hud.refresh(delta)


func take(m: Dictionary) -> void:
	tick = m.tick
	whole = m.whole
	var first := units.is_empty()
	if m.whole:
		for u: int in units:
			units[u].node.queue_free()
		for b: int in blds:
			blds[b].node.queue_free()
		for t: String in things:
			things[t].queue_free()
		units.clear()
		fallen.clear()
		blds.clear()
		own.clear()
		items.clear()
		things.clear()
		player = m.player
		var s: Vector2i = bridge.size()
		cam.limit = Vector2(s.x, s.y * 0.866)
		land.reset()
	for g: Array in m.gone:
		gone(g[0], g[1])
	for c: Array in m.changed:
		changed(c[0], c[1], c[2])
	if m.whole and first:
		for id: int in units:
			if units[id].v[0] == player:
				cam.jump(units[id].to)
				break
	selection = selection.filter(func(i: int) -> bool: return units.has(i) and units[i].v[0] == player)
	chosen_more = chosen_more.filter(func(i: int) -> bool: return blds.has(i))
	if chosen != 0 and not blds.has(chosen):
		chosen = 0
		chosen_more.clear()
	if chosen_job != 0 and not table(R.It.JOB).has(chosen_job):
		chosen_job = 0
	watch_way()
	card_dirty = true


func table(kind: int) -> Dictionary:
	if not items.has(kind):
		items[kind] = {}
	return items[kind]


func changed(kind: int, id: int, v: PackedInt32Array) -> void:
	match kind:
		R.It.ME:
			var before := me
			me = v
			if before.size() > 14 and (before[13] != v[13] or before[14] != v[14]):
				hud.techs_changed()
		R.It.UNIT:
			unit(id, v)
		R.It.BUILDING:
			building(id, v)
		R.It.OWN:
			own[id] = v
			if blds.has(id):
				building(id, blds[id].v)
		R.It.STATUS:
			status = v
			land.mat.set_shader_parameter("tear", 1.0 if v[2] >= 0 else 0.0)
		_:
			table(kind)[id] = v
			thing(kind, id, v)


func gone(kind: int, id: int) -> void:
	match kind:
		R.It.UNIT:
			if units.has(id):
				# The figure stays for a moment: a death may be reported with this frame.
				var u: Dictionary = units[id]
				fallen[id] = {key = u.key, at = u.node.transform, seen = u.node.visible, id = u.pose.r, t = 0.0, dead = false}
				units[id].node.queue_free()
				units.erase(id)
		R.It.BUILDING:
			if blds.has(id):
				blds[id].node.queue_free()
				blds.erase(id)
		R.It.OWN:
			own.erase(id)
		_:
			table(kind).erase(id)
			var key := "%d:%d" % [kind, id]
			if things.has(key):
				things[key].queue_free()
				things.erase(key)


func has(t: int) -> bool:
	if me.size() < 15:
		return false
	return (me[13] >> t & 1) == 1 if t < 32 else (me[14] >> (t - 32) & 1) == 1


func stock() -> PackedInt32Array:
	return me.slice(0, 5) if me.size() > 5 else PackedInt32Array([0, 0, 0, 0, 0])


# ---- units ----

func place(cell: int, f: int) -> Vector3:
	return bridge.place(cell, f)


func unit(id: int, v: PackedInt32Array) -> void:
	var fl := v[12]
	var to: Vector3
	if fl & R.FLIES:
		to = Vector3(v[14] / 1000.0, v[16] * LH, v[15] / 1000.0 * 0.866 + 0.14)
	else:
		to = place(v[6], v[7])
		if v[8] >= 0:
			to = to.lerp(place(v[8], v[9]), v[10] / 1000.0)
		elif fl & R.CLIMBS:
			to.y += v[10] / 100.0 * 1.6
		elif v[7] != 16:
			# Units that share a cell stand side by side.
			to += Vector3(((id * 37) % 11 - 5) * 0.045, 0, ((id * 53) % 11 - 5) * 0.045)
	var n := [v[2], v[3], v[4]]
	var key := "%d|%s|%d|%d%s" % [v[1], n, v[0], v[18] if fl & R.CARRIES else -1, "|" if fl & R.CLOAKED else ""]
	var known := units.has(id)
	if not known:
		var node := Node3D.new()
		add_child(node)
		node.position = to
		units[id] = {v = v, node = node, from = to, to = to, t = 0.0, face = 0.0, key = "", fly = null, pose = Color.BLACK, struck = -9.0, hurt = -9.0}
	var u: Dictionary = units[id]
	if u.key != key:
		u.key = key
		if not crowd.has(key):
			var good: int = v[18] if fl & R.CARRIES else -1
			crowd[key] = _crowd(Art.figure(v[1], n, v[0], good), true)
			crowd[key].set_meta("near", crowd[key].multimesh.mesh)
			crowd[key].set_meta("far", Art.figure(v[1], n, v[0], good, true) if v[1] < 3 else crowd[key].multimesh.mesh)
			crowd[key].material_override = Art.figure_material(fl & R.CLOAKED != 0)
	if u.to.distance_to(to) > 6.0:
		u.node.position = to
	u.from = u.node.position
	u.to = to
	u.t = 0.0
	u.v = v
	u.roof_at = -1
	if fl & R.FLIES and u.fly == null:
		u.fly = MeshInstance3D.new()
		u.fly.mesh = Art.glider(v[0], maxi(1, v[2] + v[3] + v[4]))
		u.fly.material_override = Art.material()
		u.node.add_child(u.fly)
		if known:
			sound.at("launch", to, cam)
		u.fly.position.y = 0.9 + 0.2 * (v[2] + v[3] + v[4])
	elif not (fl & R.FLIES) and u.fly != null:
		u.fly.queue_free()
		u.fly = null
		sound.at("land", to, cam)
	var way: Vector3 = to - u.from
	if fl & R.FLIES:
		u.face = [PI * 0.5, 0.0, -PI * 0.5, PI][v[17]]
		if u.fly != null:
			u.fly.rotation.y = -PI * 0.5
	elif Vector2(way.x, way.z).length() > 0.02:
		u.face = atan2(way.x, way.z)
	elif fl & R.WORKS and v.size() > 20 and v[19] >= 20:
		# A worker looks at its work.
		var p := where(v[20]) if v[19] in [26, 27, 33] else place(clampi(v[20], 0, bridge.size().x * bridge.size().y - 1), 0)
		if p != Vector3.INF and Vector2(p.x - to.x, p.z - to.z).length() > 0.2:
			u.face = atan2(p.x - to.x, p.z - to.z)
	elif v[13] != 0:
		var p := where(v[13])
		if p != Vector3.INF:
			u.face = atan2(p.x - to.x, p.z - to.z)
	var act := 0
	if fl & R.CLIMBS or fl & R.LADDER:
		act = 4
	elif fl & R.FIGHTS:
		act = 2
	elif fl & R.WORKS:
		# The movement and the tool that fit the order; of other players only the work is known.
		act = 1 if v.size() < 20 else {20: 7, 21: 5, 25: 7, 26: 6, 27: 6, 28: 10, 29: 10, 31: 7, 32: 7, 33: 11, 35: 7, 36: 10}.get(v[19], 1)
	elif fl & R.CARRIES:
		act = 3
	var walk := 0.55 if v[8] >= 0 else 0.0
	if fl & R.FLIES:
		act = 8
	var solid := 0.35 if fl & R.CLOAKED else 1.0
	u.pose = Color(fmod(id * 1.7, 100.0), walk, act + (20 if fl & R.FROZEN else 0), solid)


# Draws every figure with the same mesh in one step.
func _crowd(mesh: Mesh, moves: bool) -> MultiMeshInstance3D:
	var m := MultiMeshInstance3D.new()
	m.multimesh = MultiMesh.new()
	m.multimesh.transform_format = MultiMesh.TRANSFORM_3D
	m.multimesh.use_custom_data = moves
	m.multimesh.use_colors = moves
	m.multimesh.mesh = mesh
	m.multimesh.custom_aabb = AABB(Vector3(-50, -20, -50), Vector3(400, 60, 400))
	m.material_override = Art.figure_material() if moves else Art.material()
	add_child(m)
	return m


func where(id: int) -> Vector3:
	if units.has(id):
		return units[id].node.position
	if blds.has(id):
		return blds[id].node.position
	return Vector3.INF


func shown(u: Dictionary) -> bool:
	var v: PackedInt32Array = u.v
	if v[12] & R.HIDDEN:
		return false
	if land.style == 0:
		return true
	var y: float = u.node.position.y
	var top := (land.high() + 1) * LH
	if land.style == 3:
		return true
	if y > top + 0.1:
		return false
	return land.style == 1 or land.mask >> clampi(int(y / LH + 0.1), 0, 14) & 1 == 1


# Whether a unit is drawn seen through: it stands under ground that hides it, or above the cut.
func veiled(u: Dictionary) -> bool:
	var v: PackedInt32Array = u.v
	if v[12] & R.HIDDEN or land.style == 2:
		return false
	var f: int = v[7]
	if v[12] & R.FLIES or f > 14:
		return land.style == 3 or (land.style == 1 and u.node.position.y > (land.high() + 1) * LH + 0.1)
	var c: PackedInt32Array = bridge.cell(v[6])
	if land.style == 3:
		return f >= c[1]
	if land.style == 0:
		return f < c[1]
	if f > land.high():
		return true
	for l in range(f, land.high() + 1):
		if c[11 + l] != 0:
			return true
	return false


# Whether a unit stands in a tunnel that the view lights up: under a roof, and not above the cut.
func in_tunnel(u: Dictionary) -> bool:
	var v: PackedInt32Array = u.v
	if v[12] & (R.HIDDEN | R.FLIES) or v[7] > 14 or land.style == 2 or (land.style == 0 and see == 2):
		return false
	return v[7] < bridge.cell(v[6])[1] and (land.style != 1 or v[7] <= land.high())


# In a view of a level the structures above the cut are seen through, with their tubes and scaffolds.
func _veil(b: Dictionary) -> bool:
	var veil: bool = land.style == 3 or (land.style == 1 and b.v[3] > land.high())
	if veil == b.node.get_meta("veil", false):
		return false
	b.node.set_meta("veil", veil)
	return true


func _veil_all() -> void:
	for u: Dictionary in units.values():
		u.roof_at = -1
	for b: Dictionary in blds.values():
		if _veil(b):
			Art.dress(b.node, b.node.mesh, b.look if not b.look.is_empty() else [1.0, 0.0, 1.0, false, 1])
			_veil_parts(b)


func _veil_parts(b: Dictionary) -> void:
	var veil: bool = b.node.get_meta("veil", false)
	if b.site != null:
		b.site.material_override = Art.glass() if veil else Art.material(1.0, 0.0, 1.0, false, 1, false)
	if b.tube != null:
		b.tube.material_override = Art.glass() if veil else Art.material()


func move_units(delta: float) -> void:
	var lists := {}
	var glass := {}
	var below := {}
	var people := PackedInt32Array()
	beat += 1
	var spots := []
	# Figures outside the picture are not drawn; 3 cell widths beyond its edge they are, for shadows.
	var sides := cam.get_frustum().slice(2) if cam.is_inside_tree() else []
	for id: int in units:
		var u: Dictionary = units[id]
		u.t += delta / frame_time
		var node: Node3D = u.node
		node.position = (u.from as Vector3).lerp(u.to, minf(u.t, 1.15))
		node.rotation.y = lerp_angle(node.rotation.y, u.face, 1.0 - exp(-14.0 * delta))
		node.visible = shown(u)
		# The ground over a unit that stands still changes seldom: it is looked at every 16th picture.
		if u.get("roof_at", -1) < 0 or (beat + id) % 16 == 0:
			u.roof_at = 1 if veiled(u) else 0
			u.dug = in_tunnel(u)
		var veil: bool = u.roof_at == 1
		var dug: bool = u.dug
		if dug:
			people.append(u.v[6])
			people.append(u.v[7])
		if not node.visible and not veil:
			continue
		if u.fly == null and sides.any(func(p: Plane) -> bool: return p.distance_to(node.position) > 3.0 + (4.0 if u.v[1] == 3 else 0.0)):
			continue
		var to: Dictionary = below if dug else (glass if veil else lists)
		if not to.has(u.key):
			to[u.key] = []
		to[u.key].append(u)
		if u.fly != null:
			u.fly.material_override = Art.glass() if veil else Art.material()
		if selection.has(id):
			var s: float = 0.38 + 0.045 * (u.v[2] + u.v[3] + u.v[4])
			spots.append(Transform3D(Basis.IDENTITY.scaled(Vector3(s, 1, s)), node.position + Vector3(0, 0.05, 0)))
	for id: int in fallen.keys():
		var f: Dictionary = fallen[id]
		f.t += delta / (3.0 if f.dead else 0.4)
		if f.t >= 1.0 or not f.seen:
			fallen.erase(id)
		elif f.dead:
			if not lists.has(f.key):
				lists[f.key] = []
			lists[f.key].append({node = {transform = f.at}, struck = -9.0, hurt = -9.0, pose = Color(f.id, f.t, 9, 1)})
	for key: String in glass:
		if not crowd_glass.has(key):
			crowd_glass[key] = _crowd(crowd[key].multimesh.mesh, true)
			crowd_glass[key].material_override = Art.glass(true)
			crowd_glass[key].cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for key: String in below:
		if not crowd_below.has(key):
			crowd_below[key] = _crowd(crowd[key].multimesh.mesh, true)
			crowd_below[key].material_override = Art.below_material()
			crowd_below[key].cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for key: String in crowd_below:
		_figures(crowd_below[key].multimesh, key, below.get(key, []))
	land.light_rooms(people, delta)
	for key: String in crowd:
		_figures(crowd[key].multimesh, key, lists.get(key, []))
	for key: String in crowd_glass:
		_figures(crowd_glass[key].multimesh, key, glass.get(key, []))
	_room(rings.multimesh, spots.size())
	for i in spots.size():
		rings.multimesh.set_instance_transform(i, spots[i])


func _figures(mm: MultiMesh, key: String, list: Array) -> void:
	var mesh: Mesh = crowd[key].get_meta("far" if cam.dist > 10.0 else "near")
	if mm.mesh != mesh:
		mm.mesh = mesh
	_room(mm, list.size())
	for i in list.size():
		var pose: Color = list[i].pose
		if pose.b == 2.0:
			pose.g = clampf(bits.now - list[i].struck, 0.0, 1.0)
		if bits.now - list[i].hurt < 0.25 and pose.a == 1.0:
			pose.a = 1.0 + 0.6 * (1.0 - (bits.now - list[i].hurt) * 4.0)
		mm.set_instance_transform(i, list[i].node.transform)
		mm.set_instance_custom_data(i, pose)


func _room(mm: MultiMesh, n: int) -> void:
	if mm.instance_count < n:
		mm.instance_count = n + 8
		if mm.use_colors:
			for i in n + 8:
				mm.set_instance_color(i, Color.WHITE)
	mm.visible_instance_count = n


# ---- structures ----

func middle(cells: PackedInt32Array, base: int) -> Vector3:
	var p := Vector3.ZERO
	for c in cells:
		p += place(c, 0)
	p /= maxf(1.0, cells.size())
	p.y = base * LH
	return p


# The height of a structure as it is drawn, in cell widths.
func tall(v: PackedInt32Array) -> float:
	var h := maxi(1, v[4]) * LH + (0.9 if v[15] == 1 else 0.0)
	if v[0] == R.K.TIME_TOWER:
		h = Art.monument(v[9]) * (1.0 if v[8] == 1 else 0.4)
	# A level view shows what stands above it only seen through.
	return minf(h, (land.high() + 1 - v[3]) * LH) if land.style in [1, 2] else h


# A time tower grows out of the ground while it is built, and rises or sinks to a new stage.
func _grow(b: Dictionary, part: float, before: int) -> void:
	var goal := Vector3.ONE * (1.0 if b.v[8] == 1 else lerpf(0.30, 1.0, part))
	if b.rise != null:
		if not whole and b.rise.is_running() and b.goal == goal and (before == b.v[9] or b.v[8] == 0):
			return
		b.rise.kill()
		b.rise = null
	b.goal = goal
	if before >= 0 and b.v[8] == 1 and before != b.v[9]:
		b.node.scale.y = Art.monument(before) / Art.monument(b.v[9])
	if before < 0 or whole or b.node.scale.is_equal_approx(goal):
		b.node.scale = goal
		return
	b.rise = create_tween()
	b.rise.tween_property(b.node, "scale", goal, 1.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)


func fort(c: int, seen: Dictionary) -> bool:
	var b: int = bridge.on(c) if c >= 0 else 0
	return b != 0 and seen.has(b) and seen[b].v[0] in [R.K.TOWER, R.K.WALL, R.K.GATE, R.K.SLUICE]


func building(id: int, v: PackedInt32Array) -> void:
	var fresh := not blds.has(id)
	if fresh:
		var n := MeshInstance3D.new()
		n.material_override = Art.material()
		add_child(n)
		blds[id] = {v = v, node = n, key = "", tube = null, tube_to = 0, site = null, look = [], mesh = null, rise = null, goal = Vector3.ONE}
	var b: Dictionary = blds[id]
	var before: int = -1 if fresh else b.v[9]
	b.v = v
	var cells := v.slice(20, 20 + v[19])
	b.node.position = middle(cells, v[3])
	var part := 1.0
	var solid := 1.0
	if v[8] == 0:
		part = 0.25
		if own.has(id):
			part = clampf(0.08 + own[id][1] * 0.0092, 0.08, 0.95)
			solid = 1.0 if own[id][0] == 1 else 0.55
	var links := 0
	if v[0] in [R.K.WALL, R.K.GATE, R.K.SLUICE]:
		for d in 6:
			if fort(bridge.neighbour(v[2], d), blds):
				links |= 1 << d
		if fresh:
			# The neighbours join on to the new piece.
			for d in 6:
				var o: int = bridge.on(maxi(0, bridge.neighbour(v[2], d)))
				if o != id and blds.has(o) and blds[o].v[0] in [R.K.WALL, R.K.GATE, R.K.SLUICE]:
					_mesh(o)
	b.links = links
	_mesh(id)
	if v[0] == R.K.TIME_TOWER:
		_grow(b, part, before)
		part = 1.0
	b.look = [solid, clampf(1.0 - float(v[6]) / maxf(1.0, v[7]), 0.0, 1.0) if v[8] == 1 else 0.0, part, bits.busy(self, b), maxi(1, v[4])]
	_veil(b)
	Art.dress(b.node, b.node.mesh, b.look)
	if v[8] == 0 and v[0] != R.K.TIME_TOWER and (not own.has(id) or own[id][1] > 0):
		# The scaffold grows with the structure.
		if b.site == null:
			b.site = MeshInstance3D.new()
			b.site.material_override = Art.material(1.0, 0.0, 1.0, false, 1, false)
			b.node.add_child(b.site)
		b.site.mesh = Art.scaffold(v[19], clampi(ceili(part * maxi(1, v[4]) + 0.35), 1, maxi(1, v[4])))
	elif b.site != null:
		b.site.queue_free()
		b.site = null
	if b.tube != null and b.tube_to != v[16]:
		b.tube.queue_free()
		b.tube = null
	if v[16] != 0 and b.tube == null and blds.has(v[16]):
		var t := MeshInstance3D.new()
		t.mesh = Art.tube(_pipe(b.node.position, blds[v[16]], v[0]))
		t.material_override = Art.material()
		add_child(t)
		b.node.tree_exited.connect(t.queue_free)
		b.tube = t
		b.tube_to = v[16]
	_veil_parts(b)


# The ends of a tube: a socket of the center and the wall of the barracks. The way between them is
# free of everything else (§11.1).
func _pipe(at: Vector3, center: Dictionary, kind: int) -> PackedVector3Array:
	var from: Vector3 = center.node.position
	var out := Vector3(at.x - from.x, 0, at.z - from.z).normalized()
	# The wall of a barracks stands at another distance from its middle for each type.
	var wall: float = {R.K.MELEE: 0.8, R.K.MAGIC: 1.0, R.K.RANGED: 0.65}.get(kind, 1.0)
	return PackedVector3Array([from + out * 1.12 + Vector3(0, 0.54, 0), at - out * wall + Vector3(0, 0.54, 0)])


func _mesh(id: int) -> void:
	var b: Dictionary = blds[id]
	var v: PackedInt32Array = b.v
	var links := 0
	if v[0] in [R.K.WALL, R.K.GATE, R.K.SLUICE]:
		for d in 6:
			var c: int = bridge.neighbour(v[2], d)
			if fort(c, blds):
				links |= 1 << d
				if blds[bridge.on(c)].v[0] == R.K.TOWER:
					links |= 64 << d
	var key := "%d|%d|%d|%d|%d|%d|%d|%d" % [v[0], v[1], v[4], links, v[9] if v[0] == R.K.TIME_TOWER else v[9] / 12, v[13], v[14], v[15]]
	if key != b.key:
		b.key = key
		b.mesh = Art.structure(v[0], v[1], maxi(1, v[4]), links, v[9] / 5.0 if v[0] == R.K.TIME_TOWER else (v[9] / 12) / 5.0, v[13] == 1, v[15] == 1, v[14] == 1)
		Art.dress(b.node, b.mesh, b.look if not b.look.is_empty() else [1.0, 0.0, 1.0, false, 1])


# ---- things that lie on the map ----

func thing(kind: int, id: int, v: PackedInt32Array) -> void:
	var key := "%d:%d" % [kind, id]
	var name := ""
	var at := Vector3.ZERO
	match kind:
		R.It.DROP:
			var best := 0
			for i in 5:
				if v[i] > v[best]:
					best = i
			name = ["food", "timber", "stone", "metal", "crystal"][best]
			at = place(id, bridge.cell(id)[1])
		R.It.RUIN:
			# Ruins with time crystals show them.
			name = "shards" if v[4] > 0 else "ruin"
			at = place(v[6], bridge.cell(v[6])[1])
			if things.has(key):
				things[key].mesh = Art.thing(name)
		R.It.CHARGE:
			if v[1] == 1:
				name = "charge"
				at = place(v[4], bridge.cell(v[4])[1])
		R.It.PORTAL:
			name = "portal"
			at = place(id, bridge.cell(id)[1])
		R.It.WORM:
			name = "worm"
			at = place(v[0], bridge.cell(v[0])[1])
		R.It.SCRAP:
			name = "glider"
			at = place(id, 16 if bridge.on(id) != 0 else bridge.cell(id)[1]) + Vector3(0, 0.15, 0)
	if name == "":
		return
	if not things.has(key):
		var n := MeshInstance3D.new()
		n.mesh = Art.glider(255, v[0]) if name == "glider" else Art.thing(name)
		n.material_override = Art.material()
		n.position = at
		if kind == R.It.PORTAL:
			n.scale = Vector3(1.4, 1.4, 1.4)
			if not whole:
				sound.at("portal", at, cam)
		add_child(n)
		things[key] = n
	elif kind == R.It.WORM:
		var old: Vector3 = things[key].position
		if old.distance_to(at) > 0.05:
			things[key].rotation.y = atan2(at.x - old.x, at.z - old.z)
		create_tween().tween_property(things[key], "position", at, 0.25)
	else:
		things[key].position = at
	if kind == R.It.RUIN:
		things[key].scale = Vector3.ONE * (1.8 if v.size() > 9 else 1.0)


# ---- events ----

func event(v: PackedInt32Array, text: String) -> void:
	match v[0]:
		0:
			if hud.is_refusal(text):
				hud.refuse(text)
			else:
				hud.note(text)
			if "complete" in text:
				sound.play("done")
		1:
			alarms.append({p = place(v[1], bridge.cell(v[1])[1]), t = Time.get_ticks_msec()})
			if alarms.size() > 6:
				alarms.pop_front()
			alarm_at = -1
			hud.alarm(v[1])
			sound.play("alarm")
		2:
			shot(v)
		3:
			var p := place(v[1], mini(15, v[2]) if v[2] < 200 else bridge.cell(v[1])[1])
			var big := clampf(0.8 + v[3] * 0.004, 0.8, 1.8)
			bits.throw(Bits.FIRE, p + Vector3(0, 0.3, 0), 1, Color(1.0, 0.95, 0.75), 0.0, 1.7 * big, 0.22, 0.0)
			bits.throw(Bits.FIRE, p, 16, Color(1.0, 0.66, 0.20), 5.0 * big, 0.42, 0.55, 0.4, 0.9)
			bits.throw(Bits.DEBRIS, p, 42, Color(0.50, 0.46, 0.42), 4.5 * big, 0.17, 1.3, 0.5, 1.4)
			bits.throw(Bits.DUST, p, 26, Color(0.52, 0.50, 0.48), 4.0 * big, 0.62 * big, 2.0, 0.6, 0.6)
			cam.shake = clampf(1.4 - p.distance_to(cam.target) * 0.03, 0.0, 1.0)
			sound.at("stasis" if v[2] >= 200 else "blast", p, cam, v[3])
		4:
			var p := place(v[1], bridge.cell(v[1])[1])
			bits.throw(Bits.DEBRIS, p, 36, Color(0.62, 0.6, 0.56), 2.6, 0.20, 1.2, 0.8, 1.2)
			bits.throw(Bits.DUST, p, 34, Color(0.68, 0.66, 0.62), 4.2, 0.70, 2.2, 0.9, 0.35)
			cam.shake = maxf(cam.shake, clampf(0.7 - p.distance_to(cam.target) * 0.03, 0.0, 0.6))
			sound.fall(v[1], v[2], p, cam)
		5:
			var p := place(v[1], bridge.cell(v[1])[1])
			if fallen.has(v[2]):
				fallen[v[2]].dead = true
				fallen[v[2]].t = 0.0
			bits.throw(Bits.DEBRIS, p + Vector3(0, 0.5, 0), 8, Color(0.7, 0.12, 0.12), 1.2, 0.07, 0.7, 0.15)
			bits.throw(Bits.DUST, p, 4, Color(0.6, 0.58, 0.55), 1.0, 0.25, 0.9, 0.2, 0.4)
			sound.at("death", p, cam)
		6:
			var p := place(v[1], bridge.cell(v[1])[1])
			bits.throw(Bits.DUST, p, 30, Color(0.5, 0.9, 1.0), 4.0, 0.3, 1.2)
			sound.at("portal", p, cam)
		7:
			hud.rewinding(v[1], v[2])
			sound.play("rewind")
		8:
			hud.chat(v[1], v[2] == 1, text)
			sound.play("chat")
		9:
			hud.over()
		10:
			sound.slide(v[2], place(v[1], bridge.cell(v[1])[1]), cam)


func shot(v: PackedInt32Array) -> void:
	var a := where(v[1])
	var b := where(v[2]) if v[2] != 0 else Vector3.INF
	if a == Vector3.INF:
		a = place(v[3], bridge.cell(v[3])[1])
	if b == Vector3.INF:
		b = place(v[4], bridge.cell(v[4])[1])
	if units.has(v[1]):
		units[v[1]].struck = bits.now
	a += Vector3(0, 0.8, 0)
	b += Vector3(0, 0.6, 0)
	var n := MeshInstance3D.new()
	n.mesh = Art.thing("shot%d" % clampi(v[5], 0, 2))
	n.material_override = Art.material()
	n.position = a
	add_child(n)
	if Vector2(a.x - b.x, a.z - b.z).length() > 0.1:
		n.look_at(b, Vector3.UP, true)
	shots.append({to = v[2], hit = "hit_stone" if blds.has(v[2]) else ["hit_whip", "hit_spell", "hit_arrow"][clampi(v[5], 0, 2)], node = n, a = a, b = b, t = 0.0, span = maxf(0.08, v[6] * 0.05), arc = 0.12 * a.distance_to(b) if v[5] == 2 else 0.0})
	sound.at(["whip", "spell", "arrow"][clampi(v[5], 0, 2)], a, cam)


func effects(delta: float) -> void:
	for s: Dictionary in shots:
		s.t += delta / s.span
		var p: Vector3 = (s.a as Vector3).lerp(s.b, minf(s.t, 1.0))
		p.y += sin(PI * minf(s.t, 1.0)) * s.arc
		s.node.position = p
		if s.t >= 1.0:
			if units.has(s.to):
				units[s.to].hurt = bits.now
				bits.throw(Bits.DEBRIS, p, 4, Color(0.95, 0.80, 0.55), 1.4, 0.05, 0.4, 0.05, 0.8)
			s.node.queue_free()
			sound.at(s.hit, s.b, cam)
	shots = shots.filter(func(s: Dictionary) -> bool: return s.t < 1.0)
	bits.step(delta)
	dust_at -= delta
	if dust_at <= 0.0 and status[0] < 0:
		dust_at = 0.3
		bits.smoke(self)
		# Dust and chips at the feet of workers near the middle of the picture.
		var left := 8
		for id: int in units:
			var u: Dictionary = units[id]
			if left == 0:
				break
			if u.v[12] & R.WORKS and u.node.visible and randf() < 0.5 and u.node.position.distance_squared_to(cam.target) < 500.0:
				left -= 1
				var p: Vector3 = u.node.position + Vector3(sin(u.face), 0.1, cos(u.face)) * 0.45
				bits.throw(Bits.DUST, p, 2, Color(0.66, 0.62, 0.56), 0.5, 0.15, 0.8, 0.08, 0.5)
				bits.throw(Bits.DEBRIS, p, 2, Color(0.48, 0.44, 0.40), 1.1, 0.045, 0.6, 0.05, 1.6)


# ---- what lies under the mouse ----

func mouse() -> Vector2:
	return get_viewport().get_mouse_position() if mouse_override == Vector2.INF else mouse_override


func ray_at(m: Vector2) -> PackedInt32Array:
	return bridge.pick(cam.project_ray_origin(m), cam.project_ray_normal(m), land.style, land.mask)


func look_under_mouse() -> void:
	var m := mouse()
	hover = ray_at(m)
	hover_unit = unit_at(m)
	hover_bld = 0
	if hover.size() == 3:
		hover_bld = tall_at(m)
		if hover_bld == 0:
			hover_bld = bridge.on(hover[0])
		if hover_bld != 0 and blds.has(hover_bld) and land.style != 0 and blds[hover_bld].v[3] > land.high():
			hover_bld = 0


# A tower or building hides the ground behind it: the nearest one that the ray meets counts.
func tall_at(m: Vector2) -> int:
	var o := cam.project_ray_origin(m)
	var d := cam.project_ray_normal(m)
	var best := 0
	# Nothing behind the ground that the mouse shows counts.
	var near := (hover[1] * LH - o.y) / d.y if hover.size() == 3 and d.y < -0.01 else 1e9
	for id: int in blds:
		var v: PackedInt32Array = blds[id].v
		var p: Vector3 = blds[id].node.position
		var r := 2.1 if v[19] > 7 else 1.15 if v[19] > 4 else (0.9 if v[19] > 1 else 0.5)
		var h := tall(v)
		if h <= 0.0:
			continue
		# The point of the ray that is nearest to the axis of the structure.
		var a := Vector2(d.x, d.z)
		var w := Vector2(p.x - o.x, p.z - o.z)
		if a.length_squared() < 1e-6:
			continue
		var t := w.dot(a) / a.length_squared()
		if t < near and t > 0 and (w - a * t).length() < r:
			var y := o.y + d.y * t
			# A time tower is wide at its foot and narrow above.
			if v[0] == R.K.TIME_TOWER and (w - a * t).length() > lerpf(2.1, 0.5, clampf((y - p.y) / (h * 0.5), 0.0, 1.0)):
				continue
			if y > p.y and y < p.y + h:
				near = t
				best = id
	return best


func unit_at(m: Vector2) -> int:
	var best := 0
	var near := 1e9
	for id: int in units:
		var u: Dictionary = units[id]
		if not u.node.visible or cam.is_position_behind(u.node.position):
			continue
		var men: int = clampi(u.v[2] + u.v[3] + u.v[4], 1, 6)
		var h: float = Art.HEIGHTS[men if u.v[1] == 1 else 1] * LH * (2.0 if u.v[1] == 3 else 1.0)
		var a := cam.unproject_position(u.node.position)
		var b := cam.unproject_position(u.node.position + Vector3(0, h, 0))
		var d := Geometry2D.get_closest_point_to_segment(m, a, b).distance_to(m)
		if d < maxf(9.0, a.distance_to(b) * 0.30) and d < near:
			near = d
			best = id
	return best


# ---- level views (§18.5) ----

func digits(delta: float) -> void:
	if held_digits.is_empty():
		return
	for k: int in held_digits:
		held_digits[k] += delta
	if held_digits.size() > 1 and held_digits.values().min() > 1.0:
		var mask := 0
		for k: int in held_digits:
			mask |= 1 << _level_index(k)
		land.show_levels(2, mask)


func _level_index(digit: int) -> int:
	return 7 + digit if Settings.held(KEY_U) else 7 - digit


func show_level(level: int) -> void:
	# `level` runs from −7 to +7; the surface view is 99.
	own_level = false
	if level == 99:
		land.show_levels(0, 0x7FFF)
	else:
		land.show_levels(view_style, 1 << (level + 7))
	picture_at = 0.0
	sound.play("click")


# One level up or down; the surface lies between the levels −1 and +1.
func step_level(d: int) -> void:
	var l := level()
	if d > 0:
		show_level(1 if l == 99 else (99 if l == -1 else mini(7, l + 1)))
	else:
		show_level(-1 if l == 99 or l == 1 else maxi(-7, l - 1))


# The next style of the level views: the level and what lies below, the level alone, all levels.
func next_style() -> void:
	view_style = view_style % 3 + 1
	if land.style != 0:
		land.show_levels(view_style, land.mask)
	hud.note("A view of a level shows %s." % ["", "the level and what lies below", "the level alone", "every open level"][view_style])


func level() -> int:
	return 99 if land.style == 0 else land.high() - 7


# ---- commands ----

func act(op: int, a: Array, text := "") -> void:
	bridge.act(op, PackedInt32Array(a), text)


func order(what: int, p1 := 0, p2 := 0, ids: Array[int] = selection) -> void:
	if ids.is_empty():
		return
	var flags := (1 if Input.is_key_pressed(KEY_SHIFT) else 0) | formation << 1
	act(R.Op.ORDER, [what, flags, p1, p2] + ids)
	watched = {}
	if what in [R.Do.MOVE, R.Do.SWEEP] and flags & 1 == 0:
		watched = {ids = ids.duplicate(), cell = p1 / 17, tick = tick}


# Says so when units that were sent somewhere stop before they are there.
func watch_way() -> void:
	if watched.is_empty() or tick < watched.tick + 12:
		return
	var late := 0
	for id: int in watched.ids:
		if units.has(id) and units[id].v.size() > 19 and units[id].v[0] == player:
			if units[id].v[19] in [1, 2]:
				return
			if units[id].v[19] == 0 and bridge.dist(units[id].v[6], watched.cell) > 2 + watched.ids.size() / 3:
				late += 1
	watched = {}
	if late > 0:
		hud.refuse("No way leads there for %s. Walls, water, steep ground or a low tunnel can be in the way." % ("this unit" if late == 1 else "%d units" % late))


func ask(what: int, a: Array, then: Callable) -> void:
	query_id += 1
	answers[query_id] = then
	bridge.query(query_id, what, PackedInt32Array(a))


func picked(test: Callable) -> Array[int]:
	var out: Array[int] = []
	for id in selection:
		if test.call(units[id].v):
			out.append(id)
	return out


func workers() -> Array[int]:
	return picked(func(v: PackedInt32Array) -> bool: return v[1] == 0)


func soldiers() -> Array[int]:
	return picked(func(v: PackedInt32Array) -> bool: return v[1] == 1)


func spies() -> Array[int]:
	return picked(func(v: PackedInt32Array) -> bool: return v[1] == 2)


func hostile(p: int) -> bool:
	if p == player:
		return false
	var q: PackedInt32Array = table(R.It.PLAYER).get(p, PackedInt32Array())
	return p > 7 or q.size() < 5 or q[4] == 0


# The selected units that sit in gliders.
func pilots() -> Array[int]:
	var out: Array[int] = []
	for i in selection:
		if units[i].v[12] & R.FLIES:
			out.append(i)
	return out


# Before the first landing the player's glider stays selected and the view follows it.
func arrive() -> void:
	if me.size() < 30 or me[17] == 0:
		return
	if me[16] == 0:
		for id: int in units:
			if units[id].v[0] == player and units[id].v[12] & R.FLIES:
				if selection != [id]:
					choose([id])
				var p: Vector3 = units[id].node.position
				cam.goal = Vector3(p.x, cam.goal.y, p.z)
				if not arriving:
					arriving = true
					cam.goal_dist = 44.0
				return
	elif arriving:
		arriving = false
		cam.goal_dist = 26.0
		choose([])
		go_home()
		card_dirty = true


# The order that a right click means.
func smart() -> void:
	var up := pilots()
	if not up.is_empty() and hover.size() == 3:
		# The glider flies along the axis on which the clicked place lies farther away.
		for i in up:
			var d: Vector3 = place(hover[0], hover[1]) - units[i].node.position
			var way := (0 if d.x > 0 else 2) if absf(d.x) > absf(d.z) else (1 if d.z > 0 else 3)
			act(R.Op.STEER, [i, way])
		sound.play("order")
		mark(place(hover[0], hover[1]), Color(0.6, 0.9, 1.0))
		return
	if chosen != 0 and selection.is_empty():
		if hover.size() == 3 and own.has(chosen):
			var c := bridge.cell(hover[0]) as PackedInt32Array
			var source := c[5] > 0 or c[6] > 0 or (c[1] > 0 and c[10 + c[1]] in [2, 3, 4])
			for b in [chosen] + chosen_more:
				act(R.Op.RALLY, [b, hover[0] * 17 + hover[1], 1 if source else 0])
			mark(place(hover[0], hover[1]), Color(0.5, 1, 0.6))
		return
	if selection.is_empty():
		return
	sound.play("order")
	var ws := workers()
	if hover_unit != 0 and units.has(hover_unit) and units[hover_unit].v[0] != player:
		var v: PackedInt32Array = units[hover_unit].v
		if hostile(v[0]) or v[1] >= 3 or v[12] & R.CAUGHT:
			order(R.Do.ATTACK_UNIT, hover_unit)
			mark(units[hover_unit].node.position, Color(1, 0.3, 0.2))
			return
	if hover_bld != 0 and blds.has(hover_bld):
		var v: PackedInt32Array = blds[hover_bld].v
		var p: Vector3 = blds[hover_bld].node.position
		if spies().size() == selection.size() and v[8] == 1 and v[0] not in [R.K.WALL, R.K.GATE, R.K.SLUICE]:
			order(R.Do.ENTER, hover_bld)
			mark(p, Color(0.8, 0.6, 1.0))
			return
		if v[1] != player and hostile(v[1]):
			order(R.Do.ATTACK_BLD, hover_bld)
			mark(p, Color(1, 0.3, 0.2))
			return
		var rest: Array[int] = selection.duplicate()
		if not ws.is_empty():
			var o: PackedInt32Array = own.get(hover_bld, PackedInt32Array())
			var site := v[8] == 0 or (o.size() > 4 and (o[2] > v[4] or o[3] > v[5] or o[4] != 0))
			var todo := -1
			if site:
				todo = R.Do.BUILD
			elif v[6] < v[7]:
				todo = R.Do.REPAIR
			elif v[0] == R.K.GRANARY:
				todo = R.Do.FARM
			elif v[0] == R.K.PUMP:
				todo = R.Do.CRANK
			if todo >= 0:
				order(todo, hover_bld, 0, ws)
				rest = rest.filter(func(i: int) -> bool: return not ws.has(i))
				mark(p, Color(0.5, 1, 0.6))
		if rest.is_empty():
			return
		if v[8] == 1 and v[0] in [R.K.TOWER, R.K.HOSPITAL, R.K.COMBINING]:
			# The first soldier takes the top, from which the tower fires; the others stay below.
			order(R.Do.ENTER, hover_bld, 1 if v[0] == R.K.TOWER else 0, rest)
			mark(p, Color(0.5, 1, 0.6))
			return
		if v[0] in [R.K.WALL, R.K.GATE, R.K.TOWER]:
			order(R.Do.MOVE, v[2] * 17 + 16, 0, rest)
			mark(p, Color(0.5, 1, 0.6))
			return
		if hover.size() == 3 and rest.size() < selection.size():
			# The workers have their order already; the others only come along.
			order(R.Do.MOVE, hover[0] * 17 + hover[1], 0, rest)
			return
	if hover.size() != 3:
		return
	var cell := hover[0]
	var c := bridge.cell(cell) as PackedInt32Array
	var spot := place(cell, hover[1])
	if not ws.is_empty():
		var rest: Array[int] = selection.filter(func(i: int) -> bool: return not ws.has(i))
		var done := true
		if table(R.It.DROP).has(cell):
			order(R.Do.PICK, cell, 0, ws)
		elif _ruin_on(cell) != 0:
			order(R.Do.RUIN, _ruin_on(cell), 0, ws)
		elif _job_on(cell) != 0:
			order(R.Do.JOB, _job_on(cell), 0, ws)
		elif land.style == 0 and (c[5] > 0 or c[6] > 0 or (c[1] > 0 and c[10 + c[1]] in [2, 3, 4])):
			order(R.Do.GATHER, cell, -1, ws)
		elif land.style == 1 and c[11 + land.high()] in [2, 3, 4]:
			order(R.Do.GATHER, cell, land.high(), ws)
		elif c[10 + maxi(1, c[1])] == 7 and land.style == 0:
			order(R.Do.RECYCLE, cell, 0, ws)
		else:
			done = false
		if done:
			mark(spot, Color(1, 0.9, 0.4))
			if not rest.is_empty():
				order(R.Do.MOVE, cell * 17 + hover[1], 0, rest)
			return
	order(R.Do.MOVE, cell * 17 + hover[1])
	mark(spot, Color(0.5, 1, 0.6))


# What a right click would do here, in a few words; "" where it only moves units or does nothing.
func meaning() -> String:
	if hover.size() != 3:
		return ""
	if selection.is_empty():
		return "set the rally point" if chosen != 0 and own.has(chosen) and blds[chosen].v[0] in [R.K.CENTER, R.K.MELEE, R.K.MAGIC, R.K.RANGED, R.K.COMBINING] and hover_bld != chosen else ""
	if not pilots().is_empty():
		return "fly this way"
	var ws := not workers().is_empty()
	if hover_unit != 0 and units.has(hover_unit) and units[hover_unit].v[0] != player:
		var v: PackedInt32Array = units[hover_unit].v
		if hostile(v[0]) or v[1] >= 3 or v[12] & R.CAUGHT:
			return "attack"
	if hover_bld != 0 and blds.has(hover_bld):
		var v: PackedInt32Array = blds[hover_bld].v
		if v[1] != player and hostile(v[1]):
			return "attack"
		if ws:
			var o: PackedInt32Array = own.get(hover_bld, PackedInt32Array())
			if v[8] == 0 or (o.size() > 4 and (o[2] > v[4] or o[3] > v[5] or o[4] != 0)):
				return "help to build"
			if v[6] < v[7]:
				return "repair"
			if v[0] == R.K.GRANARY:
				return "farm"
			if v[0] == R.K.PUMP:
				return "work the pump"
		if v[8] == 1 and v[0] in [R.K.TOWER, R.K.HOSPITAL]:
			return "go inside"
		if v[0] in [R.K.WALL, R.K.GATE]:
			return "go up onto it"
		return ""
	if not ws:
		return ""
	var c := bridge.cell(hover[0]) as PackedInt32Array
	if table(R.It.DROP).has(hover[0]):
		return "pick up"
	if _ruin_on(hover[0]) != 0:
		return "clear the ruin"
	if _job_on(hover[0]) != 0:
		return "dig here" if table(R.It.JOB)[_job_on(hover[0])][0] == 0 else "fill here"
	var kind: int = c[10 + maxi(1, c[1])] if land.style == 0 else (c[11 + land.high()] if land.style == 1 else 0)
	if land.style == 0 and c[6] > 0:
		return "gather berries"
	if land.style == 0 and c[5] > 0:
		return "cut wood"
	return {2: "mine stone", 3: "mine ore", 4: "mine crystal", 7: "recycle rubble"}.get(kind, "")


func _ruin_on(c: int) -> int:
	for id: int in table(R.It.RUIN):
		if (table(R.It.RUIN)[id] as PackedInt32Array).slice(6).has(c):
			return id
	return 0


func _job_on(c: int) -> int:
	for id: int in table(R.It.JOB):
		var v: PackedInt32Array = table(R.It.JOB)[id]
		for i in range(4, v.size(), 2):
			if v[i] == c:
				return id
	return 0


func mark(p: Vector3, col: Color) -> void:
	var n := MeshInstance3D.new()
	n.mesh = Art.thing("ring")
	var s := StandardMaterial3D.new()
	s.albedo_color = col
	s.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	s.cull_mode = BaseMaterial3D.CULL_DISABLED
	n.material_override = s
	n.position = p + Vector3(0, 0.08, 0)
	n.scale = Vector3(0.9, 1, 0.9)
	add_child(n)
	var t := create_tween()
	t.tween_property(n, "scale", Vector3(0.15, 1, 0.15), 0.35)
	t.tween_callback(n.queue_free)


# ---- selection ----

func choose(ids: Array[int], add := false) -> void:
	hud.page = "main"
	chosen_job = 0
	hud.inspect(0)
	if not add:
		selection.clear()
	for i in ids:
		if not selection.has(i):
			selection.append(i)
	if not selection.is_empty():
		chosen = 0
		chosen_more.clear()
		sound.play("select")
	card_dirty = true


func click_at(m: Vector2, twice: bool) -> void:
	var add := Input.is_key_pressed(KEY_SHIFT)
	# Ctrl with a click selects the same kind too, like a double click.
	twice = twice or Input.is_key_pressed(KEY_CTRL)
	look_under_mouse()
	if hover_unit != 0 and units[hover_unit].v[0] == player:
		if twice:
			var v: PackedInt32Array = units[hover_unit].v
			var same: Array[int] = []
			for id: int in units:
				var w: PackedInt32Array = units[id].v
				if units[id].node.visible and w.slice(0, 5) == v.slice(0, 5) and _on_screen(units[id].node.position):
					same.append(id)
			choose(same, add)
		elif add and selection.has(hover_unit):
			selection.erase(hover_unit)
		else:
			choose([hover_unit], add)
		return
	if not add:
		selection.clear()
	hud.inspect(hover_unit)
	chosen_job = 0
	if hover_unit != 0:
		chosen = 0
		chosen_more.clear()
	elif hover_bld != 0 and blds.has(hover_bld):
		if add and chosen != 0 and blds[hover_bld].v[0] == blds[chosen].v[0]:
			if hover_bld != chosen and not chosen_more.has(hover_bld):
				chosen_more.append(hover_bld)
		else:
			chosen = hover_bld
			chosen_more.clear()
			if twice and own.has(chosen):
				for id: int in own:
					if id != chosen and blds.has(id) and blds[id].v[0] == blds[chosen].v[0] and _on_screen(blds[id].node.position):
						chosen_more.append(id)
		sound.play("select")
	else:
		chosen = 0
		chosen_more.clear()
		if hover.size() == 3:
			chosen_job = _job_on(hover[0])
	card_dirty = true


func _on_screen(p: Vector3) -> bool:
	return not cam.is_position_behind(p) and get_viewport().get_visible_rect().has_point(cam.unproject_position(p))


func box(r: Rect2) -> void:
	var men: Array[int] = []
	var others: Array[int] = []
	for id: int in units:
		var u: Dictionary = units[id]
		if u.v[0] != player or not u.node.visible or cam.is_position_behind(u.node.position):
			continue
		if r.has_point(cam.unproject_position(u.node.position + Vector3(0, 0.4, 0))):
			if u.v[1] == 1:
				men.append(id)
			else:
				others.append(id)
	# Soldiers go before workers, so that a box over a battle selects no workers.
	choose(men if not men.is_empty() else others, Input.is_key_pressed(KEY_SHIFT))
	if men.is_empty() and others.is_empty() and not Input.is_key_pressed(KEY_SHIFT):
		chosen = 0
		chosen_more.clear()
		# A box without units selects the structures in it, all of the kind that is there most.
		var kinds_in := {}
		for id: int in own:
			if blds.has(id) and not cam.is_position_behind(blds[id].node.position) and r.has_point(cam.unproject_position(blds[id].node.position)):
				var k: int = blds[id].v[0]
				if not kinds_in.has(k):
					kinds_in[k] = []
				kinds_in[k].append(id)
		var best := []
		for k: int in kinds_in:
			if kinds_in[k].size() > best.size():
				best = kinds_in[k]
		if not best.is_empty():
			chosen = best[0]
			chosen_more.assign(best.slice(1))
			sound.play("select")


# Keeps the selection as a group, adds it to the group, or selects the group. A group that is
# selected already is brought into view.
func group_key(i: int, assign: bool, add := false) -> void:
	if assign or add:
		if selection.is_empty() and chosen == 0:
			groups.erase(i)
			hud.note("Group %d is empty again." % (i + 1))
			return
		var old: Dictionary = groups.get(i, {}) if add else {}
		var us: Array = old.get("units", []).duplicate()
		for u in selection:
			if not us.has(u):
				us.append(u)
		# A unit belongs to one group.
		for g: int in groups:
			if g != i:
				groups[g].units = groups[g].units.filter(func(u: int) -> bool: return not selection.has(u))
		groups[i] = {units = us, blds = ([chosen] + chosen_more) if chosen != 0 and own.has(chosen) else old.get("blds", [])}
		hud.note("Group %d: %s." % [i + 1, hud.many(group_units(i).size(), "unit") if not us.is_empty() else hud.many(group_blds(i).size(), "structure")])
	elif groups.has(i):
		var ids := group_units(i)
		var bs := group_blds(i)
		var same := false
		if not ids.is_empty():
			same = ids == selection
			choose(ids)
		elif not bs.is_empty():
			same = selection.is_empty() and chosen == bs[0]
			choose([])
			chosen = bs[0]
			chosen_more.assign(bs.slice(1))
			sound.play("select")
		if same:
			show_selected()
	card_dirty = true


func group_units(i: int) -> Array[int]:
	var out: Array[int] = []
	if groups.has(i):
		out.assign((groups[i].units as Array).filter(func(u: int) -> bool: return units.has(u) and units[u].v[0] == player))
	return out


func group_blds(i: int) -> Array[int]:
	var out: Array[int] = []
	if groups.has(i):
		out.assign((groups[i].blds as Array).filter(func(b: int) -> bool: return blds.has(b) and own.has(b)))
	return out


# Moves the view to the middle of what is selected.
func show_selected() -> void:
	var ids: Array = selection if not selection.is_empty() else ([chosen] if chosen != 0 else [])
	var p := Vector3.ZERO
	for i: int in ids:
		p += where(i)
	if not ids.is_empty():
		cam.goal = p / ids.size()


# Cuts the ground at the level of the selected unit, and goes back.
func unit_level() -> void:
	if own_level and land.style != 0:
		show_level(99)
		return
	var f := -1
	if not selection.is_empty():
		f = units[selection[0]].v[7]
	elif chosen != 0:
		f = blds[chosen].v[3]
	if f < 0:
		hud.refuse("Select a unit first: this key shows the level it stands on.")
		return
	if not selection.is_empty():
		cam.goal = units[selection[0]].node.position
	show_level(clampi(f, 0, 14) - 7 if f < 15 else bridge.cell(units[selection[0]].v[6])[1] - 7)
	own_level = true


# Goes to the last place of an attack; pressed again soon, to the one before.
func next_alarm() -> void:
	if alarms.is_empty():
		hud.note("Nobody has attacked you yet.")
		return
	var now := Time.get_ticks_msec()
	alarm_at = alarm_at - 1 if alarm_at > 0 and now - alarm_seen < 4000 else alarms.size() - 1
	alarm_seen = now
	cam.goal = alarms[alarm_at].p


# ---- tools (§18.9) ----

func start_tool(t: Dictionary) -> void:
	tool = t
	tool.points = []
	tool.asked = -1
	tool.text = ""
	tool.good = true
	if not tool.has("turn"):
		tool.turn = 0
	card_dirty = true


func end_tool() -> void:
	tool = {}
	ghosts.multimesh.instance_count = 0
	card_dirty = true


func show_cells(node: MultiMeshInstance3D, list: Array) -> void:
	# Each entry: cell, level index of the lowest prism, height in levels, colour.
	var mm := node.multimesh
	if mm.instance_count != list.size():
		mm.instance_count = list.size()
	for i in list.size():
		var e: Array = list[i]
		var p := place(e[0], 0)
		p.y = e[1] * LH + 0.02
		mm.set_instance_transform(i, Transform3D(Basis.IDENTITY.scaled(Vector3(0.98, maxf(0.06, e[2] * LH), 0.98)), p))
		mm.set_instance_color(i, e[3])


# With `unknown`, prisms whose material the player has not seen are grey.
func prisms_cells(prisms: Dictionary, col: Color, out: Array, unknown := false) -> void:
	for c: int in prisms:
		var m: int = prisms[c]
		if unknown:
			var x := bridge.cell(c) as PackedInt32Array
			var hid := 0
			for l in 15:
				if m >> l & 1 and x[11 + l] == 6:
					hid |= 1 << l
			if hid:
				prisms_cells({c: hid}, Color(0.75, 0.75, 0.8, 0.5), out)
				m &= ~hid
		var l := 0
		while l < 15:
			if m >> l & 1:
				var a := l
				while l < 15 and m >> l & 1:
					l += 1
				out.append([c, a, l - a, col])
			else:
				l += 1


func count(prisms: Dictionary) -> int:
	var n := 0
	for c: int in prisms:
		var m: int = prisms[c]
		while m:
			n += m & 1
			m >>= 1
	return n


func draw_marks() -> void:
	var list := []
	for id: int in table(R.It.JOB):
		var v: PackedInt32Array = table(R.It.JOB)[id]
		var col := Color(0.35, 0.65, 1.0, 0.45) if v[0] == 1 else Color(1.0, 0.85, 0.25, 0.45)
		var d := {}
		for i in range(4, v.size() - 1, 2):
			d[v[i]] = v[i + 1]
		prisms_cells(d, col, list)
	for id: int in table(R.It.CHARGE):
		var v: PackedInt32Array = table(R.It.CHARGE)[id]
		var d := {}
		for i in range(6, v.size() - 1, 2):
			d[v[i]] = v[i + 1]
		prisms_cells(d, Color(1.0, 0.25, 0.2, 0.7 if v[1] == 1 else 0.4), list)
	if tool.get("kind", "") != "place" or tool.what not in [R.K.COMBINING, R.K.MELEE, R.K.MAGIC, R.K.RANGED]:
		for id: int in blds:
			if chosen == id and blds[id].v[0] == R.K.COMBINING and blds[id].v[1] == player:
				spaces(blds[id].v[2], -1, 0.6, list)
	if list.size() > 1500:
		list = list.slice(0, 1500)
	show_cells(marks, list)
	rally_mark.visible = false
	if chosen != 0 and own.has(chosen) and own[chosen][6] >= 0:
		var n: int = own[chosen][6]
		rally_mark.position = place(n / 17, n % 17) + Vector3(0, 0.1, 0)
		rally_mark.visible = true


# The spaces for barracks around a combining center, each in the colour of its type, and pale until
# the research opens it; with `only` ≥ 0 the spaces of one type. What does not fit shows red.
func spaces(center: int, only: int, strong: float, list: Array) -> void:
	var v: PackedInt32Array = bridge.spaces(center)
	# A place for a new center: the spaces of the others are taken.
	var taken := {}
	if bridge.on(center) == 0:
		for id: int in blds:
			if blds[id].v[0] == R.K.COMBINING and table(R.It.PLAYER).get(blds[id].v[1], [0, 0, 0, 0, 0])[4] == 2:
				var o: PackedInt32Array = bridge.spaces(blds[id].v[2])
				for i in range(0, o.size(), 5):
					# What cannot be used any more is not kept free either.
					if o[i + 4] == 0:
						continue
					taken[o[i + 1]] = true
					for c: int in bridge.disc(o[i + 2], 1):
						taken[c] = true
			elif blds[id].v[16] != 0 and blds.has(blds[id].v[16]):
				# The cell that a tube crosses lies in the middle between its ends.
				var way: Vector3 = (place(blds[id].v[2], 0) + place(blds[blds[id].v[16]].v[2], 0)) * 0.5
				taken[bridge.cell_at(way.x, way.z)] = true
	for i in range(0, v.size(), 5):
		if only >= 0 and v[i] != only:
			continue
		if taken.has(v[i + 1]) or Array(bridge.disc(v[i + 2], 1)).any(func(c: int) -> bool: return taken.has(c)):
			v[i + 4] = 0
		var col: Color = [Art.YELLOW, Art.MAGENTA, Art.CYAN][v[i]] if v[i + 4] == 1 else Color(1.0, 0.25, 0.2)
		col.a = strong * (0.45 if v[i + 3] == 1 and v[i + 4] == 1 and not has(R.T.TUBES) else 1.0)
		for c: int in bridge.disc(v[i + 2], 1):
			list.append([c, bridge.cell(c)[1], 0.1, col])
		list.append([v[i + 1], bridge.cell(v[i + 1])[1], 0.1, Color(1, 1, 1, col.a)])


# The nearest free space of the player's combining centers for a barracks, or the cell itself if no
# space lies within 3 cells of it.
func snap(kind: int, cell: int) -> int:
	var best := cell
	var near := 4
	if kind in [R.K.MELEE, R.K.MAGIC, R.K.RANGED]:
		for id: int in blds:
			if blds[id].v[0] == R.K.COMBINING and blds[id].v[1] == player:
				var v: PackedInt32Array = bridge.spaces(blds[id].v[2])
				for i in range(0, v.size(), 5):
					if v[i + 4] == 0 or v[i + 3] == 1 and not has(R.T.TUBES):
						continue
					var d: int = bridge.dist(v[i + 2], cell)
					if v[i] == kind - R.K.MELEE and d < near:
						near = d
						best = v[i + 2]
	return best


func draw_tool() -> void:
	if tool.is_empty():
		return
	var list := []
	var good := Color(0.4, 1.0, 0.5, 0.8)
	var bad := Color(1.0, 0.25, 0.2, 0.8)
	var on := hover.size() == 3
	match tool.kind:
		"place":
			if tool.what in [R.K.MELEE, R.K.MAGIC, R.K.RANGED]:
				for id: int in blds:
					if blds[id].v[0] == R.K.COMBINING and blds[id].v[1] == player:
						spaces(blds[id].v[2], tool.what - R.K.MELEE, 0.7, list)
			if on:
				var f := -1
				if land.style == 1 and hover[1] <= land.high():
					f = hover[1]
				var at: int = snap(tool.what, hover[0]) if f < 0 else hover[0]
				tool.at = at
				var key: int = at * 6 + tool.turn + 1000000 * (f + 1)
				if tool.asked != key:
					tool.asked = key
					ask(0, [tool.what, at, tool.turn, f], func(v: PackedInt32Array, t: String) -> void:
						if not tool.is_empty() and tool.kind == "place":
							tool.good = t == ""
							tool.text = t
							tool.base = v[0] if v.size() > 0 else -1)
				tool.level = f
				if tool.good:
					tool.text = hud.place_text(tool.what, tool.h)
				var h: int = tool.h if tool.what in [R.K.TOWER, R.K.GATE] else kinds[tool.what][3]
				for c: int in bridge.footprint(tool.what, at, tool.turn):
					var b: int = f if f >= 0 else bridge.cell(c)[1]
					list.append([c, b, h, good if tool.good else bad])
				if tool.what == R.K.COMBINING and f < 0:
					spaces(at, -1, 0.7, list)
		"wall":
			var pts: Array = tool.points.duplicate()
			if on:
				pts.append([hover[0], 1])
			var cost := [0, 0, 0, 0]
			var seen := {}
			for i in pts.size():
				if pts[i][1] > 0 and bridge.on(pts[i][0]) == 0:
					var gate: bool = pts[i][1] == 2 or (i == pts.size() - 1 and on and Settings.held(KEY_G))
					var h: int = tool.h if gate else tool.th
					var cells: PackedInt32Array = bridge.footprint(R.K.GATE if gate else R.K.TOWER, pts[i][0], 0)
					for c in cells:
						seen[c] = true
						list.append([c, bridge.cell(c)[1], h, Color(1.0, 0.8, 0.3, 0.8) if gate else good])
					var k: PackedInt32Array = bridge.tower_cost(h)
					for r in 4:
						cost[r] += k[r]
			for i in range(1, pts.size()):
				for c: int in bridge.line(pts[i - 1][0], pts[i][0]):
					if seen.has(c) or bridge.on(c) != 0:
						continue
					seen[c] = true
					var t: int = bridge.cell(c)[1]
					list.append([c, t - tool.depth, tool.h + tool.depth, Color(0.75, 0.9, 1.0, 0.7)])
					var k: PackedInt32Array = bridge.wall_cost(tool.h, tool.depth)
					for r in 4:
						cost[r] += k[r]
			tool.text = "Wall height %d, depth %d, towers %d. Cost: %s" % [tool.h, tool.depth, tool.th, R.cost_text(cost)] + hud.lacking(cost)
		"tunnel":
			if on:
				var p := tunnel(tool.points + [[hover[0], tunnel_level()]])
				tool.good = p.ok
				prisms_cells(p.prisms, Color(1.0, 0.85, 0.3, 0.7) if p.ok else bad, list, true)
				tool.text = "Tunnel %d wide, %d high%s, next point at level %+d: %s%s" % [tool.w, tool.h, _fits(tool.h), tunnel_level() - 7, volume_text(p.prisms), "" if p.ok else " The slope is too steep."]
		"dig", "fill":
			var d := volume()
			prisms_cells(d, Color(1.0, 0.85, 0.3, 0.7) if tool.kind == "dig" else Color(0.4, 0.7, 1.0, 0.7), list, tool.kind == "dig")
			var word := "deep" if tool.kind == "dig" else "high"
			var deep: int = tool.get("real", tool.deep) if tool.kind == "dig" and land.style == 0 else tool.deep
			tool.text = "%d cells, %d level%s %s: %s%s The wheel changes the levels." % [d.size(), deep, "" if deep == 1 else "s", word, volume_text(d), water_text(d)]
		"charge":
			if on:
				var d := charge_prisms(hover[0], charge_base())
				var n := count(d)
				var full: bool = n <= tool.room
				prisms_cells(d, Color(1.0, 0.35, 0.25, 0.8) if full else Color(0.6, 0.1, 0.1, 0.8), list)
				tool.text = "\"%s\": %d of %d prisms of explosive. R turns it, the wheel moves it up or down." % [tool.name, n, tool.room]
		"target":
			if on:
				var r: int = tool.get("radius", 0)
				for c: int in bridge.disc(hover[0], r):
					list.append([c, bridge.cell(c)[1] if land.style == 0 else hover[1], 0.1, tool.get("col", Color(0.6, 1.0, 1.0, 0.9))])
	if list.size() > 1500:
		list = list.slice(0, 1500)
	show_cells(ghosts, list)


# The largest unit that walks upright through a tunnel of this height (§18.2).
func _fits(h: int) -> String:
	return " (%s)" % ["", "for 1 soldier", "up to 3 soldiers", "for every unit", "for every unit"][clampi(h, 1, 4)]


# How many prisms an order holds, what is known of them, and the timber that shores them (§6.2).
func volume_text(prisms: Dictionary) -> String:
	var n := 0
	var kinds_of := {}
	var timber := 0
	for c: int in prisms:
		var x := bridge.cell(c) as PackedInt32Array
		for l in 15:
			if prisms[c] >> l & 1:
				n += 1
				kinds_of[x[11 + l]] = kinds_of.get(x[11 + l], 0) + 1
				if l < x[1] - 1:
					timber += 1
	var out := "%d prism%s" % [n, "" if n == 1 else "s"]
	if tool.kind == "fill":
		return out + "."
	for k: Array in [[2, "stone"], [3, "ore"], [4, "crystal"], [7, "rubble"], [6, "unknown"]]:
		if kinds_of.has(k[0]):
			out += ", %d %s" % [kinds_of[k[0]], k[1]]
	return out + ". Cost: %s." % ("%d timber" % timber if timber > 0 else "none")


func tunnel_level() -> int:
	# The floor of the next point: the cut level, or the surface for the first point.
	if land.style != 0:
		return land.high()
	if tool.points.is_empty():
		return bridge.cell(hover[0])[1]
	return clampi(tool.floor, 0, 14)


func tunnel(points: Array) -> Dictionary:
	var out := {}
	var ok := true
	for i in range(1, points.size()):
		var a: Array = points[i - 1]
		var b: Array = points[i]
		var cells: PackedInt32Array = bridge.line(a[0], b[0])
		var n := cells.size() - 1
		if n < absi(b[1] - a[1]):
			ok = false
		for j in cells.size():
			var f := int(round(lerpf(a[1], b[1], float(j) / maxf(1.0, n))))
			var g := int(round(lerpf(a[1], b[1], float(mini(n, j + 1)) / maxf(1.0, n))))
			var h: int = tool.h + absi(f - g)
			f = mini(f, g)
			for c: int in _broad(cells, j, tool.w):
				var x := bridge.cell(c) as PackedInt32Array
				var m := 0
				for l in range(maxi(0, f), mini(15, f + h)):
					# Ground that nobody has looked into counts as solid.
					if l < x[1] or x[11 + l] == 6:
						m |= 1 << l
				if m:
					out[c] = out.get(c, 0) | m
	return {prisms = out, ok = ok}


func _broad(cells: PackedInt32Array, j: int, w: int) -> Array:
	var out := [cells[j]]
	if w >= 3:
		return Array(bridge.disc(cells[j], w / 2))
	if w == 2:
		var next := cells[mini(j + 1, cells.size() - 1)]
		if next == cells[j] and j > 0:
			next = cells[j - 1]
		for d in 6:
			if bridge.neighbour(cells[j], d) == next:
				var s: int = bridge.neighbour(cells[j], d + 2)
				if s >= 0:
					out.append(s)
	return out


func volume() -> Dictionary:
	var out := {}
	if hover.size() != 3 and tool.points.size() < 2:
		return out
	var a: int = tool.points[0] if tool.points.size() > 0 else hover[2]
	var b: int = tool.points[1] if tool.points.size() > 1 else hover[2]
	var p := place(a, 0)
	var q := place(b, 0)
	var r := Rect2(Vector2(p.x, p.z), Vector2.ZERO).expand(Vector2(q.x, q.z)).grow(0.05)
	var s: Vector2i = bridge.size()
	var start: int = bridge.cell(a)[1]
	var cells := []
	# A drag that begins or ends in a lake asks for a channel: it gets deep enough for the water.
	var lake := 15
	for c: int in [a, b]:
		if water_level(c) >= 0:
			lake = mini(lake, water_level(c))
	tool.real = maxi(tool.deep, start - lake)
	for y in range(int(r.position.y / 0.866) - 1, int(r.end.y / 0.866) + 2):
		for x in range(int(r.position.x) - 1, int(r.end.x) + 2):
			if x < 0 or y < 0 or x >= s.x or y >= s.y:
				continue
			var c := y * s.x + x
			var m := place(c, 0)
			if not r.has_point(Vector2(m.x, m.z)):
				continue
			cells.append(c)
	for c: int in cells:
		var k := bridge.cell(c) as PackedInt32Array
		var bits_ := 0
		if tool.kind == "dig":
			var top: int = start if land.style == 0 else land.high() + 1
			var low := maxi(0, top - (tool.real if land.style == 0 else tool.deep))
			var high := 15 if land.style == 0 else top
			for l in range(low, high):
				if k[11 + l] != 0:
					bits_ |= 1 << l
		else:
			var low: int = start if land.style == 0 else maxi(0, land.high() + 1 - tool.deep)
			var high := mini(15, low + tool.deep) if land.style == 0 else land.high() + 1
			for l in range(low if land.style != 0 else mini(low, k[1]), high):
				if k[11 + l] == 0:
					bits_ |= 1 << l
		if bits_:
			out[c] = bits_
		if out.size() > 600:
			return out
	return out


# The level index of the highest water over the ground of a cell, or −1 without water.
func water_level(c: int) -> int:
	var k := bridge.cell(c) as PackedInt32Array
	for l in range(14, k[1] - 1, -1):
		if k[2] >> l & 1:
			return l
	return -1


# What the player has to know of the water in and beside a volume to dig: it runs in below its
# surface, passes along a floor at the level of its surface, and stays out above it.
func water_text(d: Dictionary) -> String:
	if tool.kind != "dig" or land.style != 0 or d.is_empty():
		return ""
	var low := 15
	var lake := -1
	for c: int in d:
		for l in 15:
			if d[c] >> l & 1:
				low = mini(low, l)
				break
		lake = maxi(lake, water_level(c))
		for i in 6:
			var q: int = bridge.neighbour(c, i)
			if q >= 0 and not d.has(q):
				lake = maxi(lake, water_level(q))
	if lake < 0:
		return ""
	if low < lake:
		return " Water runs in."
	# Above the level of the lakes stands only water that a pump lifted; it does not pass.
	if low == lake and lake < 7:
		return " Water passes along it to lower ground; 1 level deeper fills it."
	var n := low - lake + (1 if lake >= 7 else 0)
	return " The water beside it stays out: %d level%s deeper let%s it in." % [n, "" if n == 1 else "s", "s" if n == 1 else ""]


func charge_base() -> int:
	# The level index at which level 0 of the design lies: the highest solid prism, or the cut.
	return (hover[1] - 1 if land.style == 0 else land.high()) + tool.up


func charge_prisms(cell: int, base: int) -> Dictionary:
	var out := {}
	var o: Vector2i = bridge.axial(cell)
	for p: Array in tool.shape:
		var t: Vector2i = bridge.turned(Vector2i(p[0], p[1]), tool.turn)
		var c: int = bridge.of_axial(o + t)
		var l: int = base + p[2]
		if c >= 0 and l >= 0 and l < 15:
			out[c] = out.get(c, 0) | 1 << l
	return out


func flat_prisms(d: Dictionary) -> Array:
	var out := []
	for c: int in d:
		out.append(c)
		out.append(d[c])
	return out


# A left click while a tool is in the hand.
func use_tool(twice: bool) -> void:
	if hover.size() != 3 and tool.kind not in ["dig", "fill"]:
		return
	var keep := Input.is_key_pressed(KEY_SHIFT)
	match tool.kind:
		"place":
			if not tool.good:
				hud.refuse(tool.text)
				return
			act(R.Op.PLACE, [tool.what, tool.get("at", hover[0]), tool.turn, tool.level, tool.h] + workers())
			sound.play("place")
			tool.asked = -1
			if not keep:
				end_tool()
		"wall":
			var gate := Settings.held(KEY_G)
			if tool.points.size() > 2 and hover[0] == tool.points[0][0]:
				finish_wall(true)
				return
			if not twice:
				var kind := 2 if gate else (0 if Input.is_key_pressed(KEY_CTRL) else 1)
				tool.points.append([hover[0], kind])
				sound.play("click")
			else:
				finish_wall(false)
		"tunnel":
			if twice:
				finish_tunnel()
			else:
				tool.points.append([hover[0], tunnel_level()])
				sound.play("click")
		"dig", "fill":
			if tool.points.size() == 2:
				var d := volume()
				if d.is_empty():
					hud.refuse("There is nothing to %s in this volume." % tool.kind)
				else:
					act(R.Op.JOB, [1 if tool.kind == "fill" else 0, 1 if tool.mine else 0, tool.get("pile", -1), d.size()] + flat_prisms(d) + workers())
					sound.play("place")
				var deep: int = tool.deep
				var mine: bool = tool.mine
				if keep:
					start_tool({kind = tool.kind, deep = deep, mine = mine})
				else:
					end_tool()
		"charge":
			var d := charge_prisms(hover[0], charge_base())
			if count(d) > tool.room:
				hud.refuse("The charge holds %d prisms. The spy has explosive for %d." % [count(d), tool.room])
				return
			if tool.warp and not tool.has("spot"):
				tool.spot = flat_prisms(d)
				var t := tool
				hud.note("Choose where the soil of the warp explosion falls.")
				start_tool({kind = "target", col = Color(0.8, 0.5, 1.0, 0.9), radius = 2, text = "", then = func() -> void:
					act(R.Op.CHARGE, [t.spy, t.mode, t.secs, hover[0], 0, t.spot.size() / 2] + t.spot)})
				return
			act(R.Op.CHARGE, [tool.spy, tool.mode, tool.secs, -1, 1 if keep else 0, d.size()] + flat_prisms(d))
			sound.play("place")
			if keep:
				tool.room -= count(d)
			else:
				end_tool()
		"target":
			var then: Callable = tool.then
			var again: bool = tool.get("again", false) and keep
			if not again:
				end_tool()
			then.call()
			sound.play("order")


func finish_wall(closed: bool) -> void:
	if tool.points.size() < 1:
		end_tool()
		return
	var a := [tool.h, tool.depth, tool.th, 1 if closed else 0, tool.points.size()]
	for p: Array in tool.points:
		a.append_array(p)
	act(R.Op.WALL, a + workers())
	sound.play("place")
	end_tool()


func finish_tunnel() -> void:
	if tool.points.size() > 1:
		var p := tunnel(tool.points)
		if p.ok and not p.prisms.is_empty():
			act(R.Op.JOB, [0, 1 if tool.mine else 0, tool.get("pile", -1), p.prisms.size()] + flat_prisms(p.prisms) + workers())
			sound.play("place")
		else:
			hud.refuse("The tunnel climbs more than 1 level in a cell." if not p.ok else "There is nothing to dig on this way.")
	end_tool()


func wheel(steps: int) -> void:
	var t: String = tool.get("kind", "")
	if t != "wall" and Input.is_key_pressed(KEY_CTRL):
		step_level(steps)
		return
	if t == "wall":
		if Input.is_key_pressed(KEY_CTRL):
			tool.depth = clampi(tool.depth + steps, 0, 7)
		elif Input.is_key_pressed(KEY_SHIFT):
			tool.th = clampi(tool.th + steps, 1, 40)
		else:
			tool.h = clampi(tool.h + steps, 1, 20)
	elif t == "place" and tool.what in [R.K.TOWER, R.K.GATE]:
		tool.h = clampi(tool.h + steps, 1, 40 if tool.what == R.K.TOWER else 3)
	elif t == "tunnel" and land.style == 0:
		tool.floor = clampi(tool.floor + steps, 0, 14)
	elif t in ["dig", "fill"]:
		tool.deep = clampi(tool.deep + steps, 1, 14)
	elif t == "charge":
		tool.up = clampi(tool.up + steps, -14, 14)
	else:
		cam.zoom(steps)
	card_dirty = true


# ---- keys and mouse ----

func _unhandled_input(e: InputEvent) -> void:
	if not started:
		if e is InputEventKey and e.pressed and e.physical_keycode == KEY_ESCAPE:
			hud.pause_menu()
		return
	if e is InputEventMouseButton:
		button(e)
	elif e is InputEventMouseMotion:
		if e.button_mask & MOUSE_BUTTON_MASK_MIDDLE:
			if Input.is_key_pressed(KEY_CTRL):
				cam.pan(-e.relative * cam.goal_dist * 0.0014)
			else:
				cam.drag(e.relative)
		if drag_from != Vector2.INF and drag_from.distance_to(e.position) > 6.0:
			dragging = true
		hud.rubber(Rect2(drag_from, e.position - drag_from).abs() if dragging and tool.is_empty() else Rect2())
	elif e is InputEventKey:
		if e.pressed and not e.echo:
			key(e)
		elif not e.pressed:
			var d: int = e.physical_keycode - KEY_0
			held_digits.erase(d)


func button(e: InputEventMouseButton) -> void:
	match e.button_index:
		MOUSE_BUTTON_WHEEL_UP:
			if e.pressed:
				wheel(1)
		MOUSE_BUTTON_WHEEL_DOWN:
			if e.pressed:
				wheel(-1)
		MOUSE_BUTTON_RIGHT:
			if not e.pressed:
				return
			if not tool.is_empty():
				if tool.kind == "wall" and tool.points.size() > 1:
					finish_wall(false)
				elif tool.kind == "tunnel" and tool.points.size() > 1:
					finish_tunnel()
				else:
					end_tool()
				return
			look_under_mouse()
			smart()
		MOUSE_BUTTON_LEFT:
			if e.pressed:
				# The click that uses a tool selects nothing when it is let go.
				drag_from = e.position if tool.is_empty() else Vector2.INF
				dragging = false
				if not tool.is_empty():
					look_under_mouse()
					if tool.kind in ["dig", "fill"] and tool.points.size() < 2:
						if hover.size() == 3:
							tool.points = [hover[2]]
					else:
						use_tool(e.double_click)
				elif e.double_click:
					click_at(e.position, true)
					drag_from = Vector2.INF
			else:
				if not tool.is_empty():
					if tool.kind in ["dig", "fill"] and tool.points.size() == 1 and hover.size() == 3:
						tool.points.append(hover[2])
						tool.fixed = true
				elif drag_from != Vector2.INF:
					if dragging:
						box(Rect2(drag_from, e.position - drag_from).abs())
					else:
						click_at(e.position, false)
				drag_from = Vector2.INF
				dragging = false
				hud.rubber(Rect2())


func key(e: InputEventKey) -> void:
	var k := Settings.canon(e.physical_keycode)
	# Ctrl with a number sets a group, Alt with a number selects it: the numbers alone show levels.
	if k >= KEY_1 and k <= KEY_8 and (e.ctrl_pressed or e.alt_pressed):
		group_key(k - KEY_1, e.ctrl_pressed)
		return
	if k >= KEY_1 and k <= KEY_7:
		held_digits[k - KEY_0] = 0.0
		show_level(_level_index(k - KEY_0) - 7)
		return
	if k == KEY_0:
		show_level(99)
		return
	if k >= KEY_F1 and k <= KEY_F8:
		group_key(k - KEY_F1, e.ctrl_pressed, e.shift_pressed)
		return
	if not tool.is_empty():
		match k:
			KEY_ESCAPE:
				end_tool()
				return
			KEY_ENTER, KEY_KP_ENTER:
				if tool.kind == "wall":
					finish_wall(false)
				elif tool.kind == "tunnel":
					finish_tunnel()
				return
			KEY_BACKSPACE:
				tool.points.pop_back()
				return
			KEY_R:
				tool.turn = (tool.turn + 1) % 6
				tool.asked = -1
				return
			KEY_BRACKETLEFT, KEY_BRACKETRIGHT:
				if tool.kind == "tunnel":
					tool.h = clampi(tool.h + (1 if k == KEY_BRACKETRIGHT else -1), 1, 4)
				return
			KEY_COMMA, KEY_PERIOD:
				if tool.kind == "tunnel":
					tool.w = clampi(tool.w + (1 if k == KEY_PERIOD else -1), 1, 5)
				return
			KEY_N:
				if tool.has("mine"):
					tool.mine = not tool.mine
					card_dirty = true
				return
	if hud.key(k):
		return
	match k:
		KEY_ESCAPE:
			if not selection.is_empty() or chosen != 0 or chosen_job != 0:
				selection.clear()
				chosen = 0
				chosen_more.clear()
				chosen_job = 0
				card_dirty = true
			else:
				hud.pause_menu()
		KEY_SPACE:
			next_alarm()
		KEY_8:
			unit_level()
		KEY_HOME:
			go_home()
		KEY_TAB:
			see = (see + 1) % 3
			land.mat.set_shader_parameter("see", see)
			land.wire.set_shader_parameter("see", see)
			for u: Dictionary in units.values():
				u.roof_at = -1
			hud.note("See-through ground: %s." % ["above everything known", "only in sight", "off"][see])
		KEY_QUOTELEFT:
			next_style()
		KEY_PAGEUP:
			step_level(1)
		KEY_PAGEDOWN:
			step_level(-1)


# Goes to a city center of the player; pressed again there, to the next one.
func go_home() -> void:
	var all := []
	for id: int in blds:
		if blds[id].v[0] == R.K.CENTER and blds[id].v[1] == player:
			all.append(blds[id].node.position)
	if not all.is_empty():
		var i := 0
		for j in all.size():
			if (all[j] as Vector3).distance_to(cam.goal) < 0.5:
				i = (j + 1) % all.size()
		cam.goal = all[i]
		return
	for id: int in units:
		if units[id].v[0] == player:
			cam.goal = units[id].node.position
			return


func idle_workers() -> Array[int]:
	var out: Array[int] = []
	for id: int in units:
		var v: PackedInt32Array = units[id].v
		if v[0] == player and v[1] == 0 and v.size() > 19 and v[19] == 0 and v[12] & (R.HIDDEN | R.FLIES) == 0:
			out.append(id)
	out.sort()
	return out


# Selects the next worker without work, or all of them.
func idle_worker(all := false) -> void:
	var ids := idle_workers()
	if ids.is_empty():
		hud.note("Every worker has work.")
		return
	if all:
		choose(ids)
	else:
		var i := 0
		if selection.size() == 1:
			while i < ids.size() and ids[i] <= selection[0]:
				i += 1
		choose([ids[i % ids.size()]])
	show_selected()
