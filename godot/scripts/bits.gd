# Debris, dust, smoke and fire in one draw call. This script only writes where and when a piece
# starts; the shader computes the rest, so that flying pieces cost no script time.
extends MultiMeshInstance3D

const Art := preload("res://scripts/art.gd")
const ROOM := 768
enum { DEBRIS, DUST, FIRE }

var now := 0.0
var next := 0
var last := 0.0      # when the last piece ends
var jobs := 0        # bit i: workers of the player gather good i


func _ready() -> void:
	multimesh = MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.use_colors = true
	multimesh.mesh = Art.thing("lump")
	multimesh.instance_count = ROOM
	var none := Transform3D(Vector3.ZERO, Vector3(-100, 1, 0), Vector3.ZERO, Vector3.ZERO)
	for i in ROOM:
		multimesh.set_instance_transform(i, none)
	multimesh.custom_aabb = AABB(Vector3(-50, -20, -50), Vector3(400, 80, 400))
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/bits.gdshader")
	material_override = m
	visible = false


func step(delta: float) -> void:
	now += delta
	visible = now < last
	if visible:
		(material_override as ShaderMaterial).set_shader_parameter("now", now)


# Starts n pieces around p: `speed` in cells per second, `up` its share upwards.
func throw(kind: int, p: Vector3, n: int, col: Color, speed: float, size: float, life: float, spread := 0.4, up := 1.0) -> void:
	for i in n:
		var a := randf() * TAU
		var v := Vector3(sin(a), 0, cos(a)) * speed * sqrt(randf()) + Vector3(0, speed * up * randf_range(0.3, 1.0), 0)
		var end := life * randf_range(0.6, 1.2)
		var weight: float = [9.0, -0.15, 0.0][kind]
		var from := p + Vector3(randf() - 0.5, randf() * 0.5, randf() - 0.5) * 2.0 * spread
		multimesh.set_instance_transform(next, Transform3D(v, Vector3(now, end, size * randf_range(0.6, 1.3)), Vector3(kind, weight, randf()), from))
		multimesh.set_instance_color(next, col.lightened(randf() * 0.18))
		next = (next + 1) % ROOM
		last = maxf(last, now + end)


# Whether a structure works now: its wheels turn and smoke rises. Of other players only that the
# structure stands is known.
func busy(game: Node, b: Dictionary) -> bool:
	var v: PackedInt32Array = b.v
	if v[8] != 1:
		return false
	var o: PackedInt32Array = game.own.get(game.bridge.on(v[2]), PackedInt32Array())
	match v[0]:
		10, 11, 12:
			# Mine, quarry and mill: while the player's workers bring their goods.
			return v[1] != game.player or jobs & ({10: 24, 11: 4, 12: 2}[v[0]] as int) != 0
		15:
			return o.size() > 19 and o[19] >= 0
		0, 4, 5, 6, 7:
			return o.size() > 31 and o[31] > 0
	return false


# Smoke from the chimneys of structures that work, near the middle of the picture.
func smoke(game: Node) -> void:
	jobs = 0
	for u: Dictionary in game.units.values():
		if u.v[0] == game.player and u.v.size() > 19 and u.v[19] >= 20 and u.v[19] <= 24:
			jobs |= 1 << (u.v[19] - 20)
	var cut: bool = game.land.style != 0
	for id: int in game.blds:
		var b: Dictionary = game.blds[id]
		if b.look.is_empty() or b.v[0] in [1, 2, 3, 16]:
			continue
		var works := busy(game, b)
		if works != b.look[3]:
			b.look[3] = works
			b.node.material_override = Art.material.callv(b.look)
		if cut or not works or b.node.position.distance_squared_to(game.cam.target) > 700.0:
			continue
		var c := Art.chimney(b.v[0], maxi(1, b.v[4]))
		if c != Vector3.INF:
			throw(DUST, b.node.position + c, 1, Color(0.44, 0.43, 0.43), 0.16, 0.36, 3.2, 0.03, 3.0)
