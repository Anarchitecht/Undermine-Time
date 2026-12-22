// The dark outline: the back faces of a slightly larger copy.
shader_type spatial;
render_mode cull_front, unshaded, shadows_disabled;
#define FIGURE
#include "res://shaders/art.gdshaderinc"

void vertex() {
	vec3 p = VERTEX;
	vec3 n = NORMAL;
#ifdef FIGURE
	vec4 pose = INSTANCE_CUSTOM;
	seem = vec3(pose.w, 0.0, pose.z > 9.5 ? 0.55 : 0.0);
#else
	vec4 pose = vec4(0.0);
	seem = look.xyz;
#endif
	bend(p, n, int(UV2.x + 0.5), UV.x, pose, TIME);
	float far = length((MODELVIEW_MATRIX * vec4(p, 1.0)).xyz);
	p += n * clamp(far * 0.0016, 0.008, 0.05);
	if (COLOR.a < 0.75) {
		p = vec3(0.0);
	}
	VERTEX = p;
	wy = (MODEL_MATRIX * vec4(p, 1.0)).y;
}

void fragment() {
	if (hidden(FRAGCOORD) || seem.x < 0.99) {
		discard;
	}
	ALBEDO = vec3(0.012, 0.012, 0.016);
}
