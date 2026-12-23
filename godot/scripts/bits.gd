# Debris, dust, smoke and fire in one draw call. This script only writes where and when a piece
# starts; the shader computes the rest, so that flying pieces cost no script time.
extends MultiMeshInstance3D

const Art := preload("res://scripts/art.gd")
const ROOM := 768
enum { DEBRIS, DUST, FIRE }

var now := 0.0
var next := 0
var last := 0.0      # when the last piece ends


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
