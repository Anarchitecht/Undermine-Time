// The dark outline: the back faces of a slightly larger copy.
#include "res://shaders/art.gdshaderinc"
#ifdef THROUGH
#include "res://shaders/through.gdshaderinc"
#endif

#ifdef FIGURE
void vertex() {
	vec3 p = VERTEX;
	vec3 n = NORMAL;
	vec4 pose = INSTANCE_CUSTOM;
	seem = vec3(min(pose.w, 1.0), 0.0, max(pose.z > 19.5 ? 0.55 : 0.0, pose.w - 1.0));
	bend(p, n, UV, UV2, pose, TIME);
#else
void vertex() {
	vec3 p = VERTEX;
	vec3 n = NORMAL;
	seem = vec3(look.x, look.y, 0.0);
	bend(p, n, UV, UV2, vec4(0.0), TIME);
#endif
	float far = length((MODELVIEW_MATRIX * vec4(p, 1.0)).xyz);
	p += n * clamp(far * 0.0016, 0.008, 0.05);
	if (COLOR.a < 0.75 && COLOR.a > 0.19) {
		p = vec3(0.0);
	}
	VERTEX = p;
	wy = (MODEL_MATRIX * vec4(p, 1.0)).y;
#ifdef THROUGH
	POSITION = through(PROJECTION_MATRIX * MODELVIEW_MATRIX * vec4(p, 1.0));
#endif
}

void fragment() {
#ifdef CUT
	if (hidden(FRAGCOORD) || seem.x < 0.99) {
		discard;
	}
#endif
	ALBEDO = vec3(0.012, 0.012, 0.016);
#ifdef THROUGH
	ALPHA = 1.0;
#endif
}
