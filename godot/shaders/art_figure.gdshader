shader_type spatial;
render_mode cull_back, specular_disabled;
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
	VERTEX = p;
	NORMAL = n;
	wy = (MODEL_MATRIX * vec4(p, 1.0)).y;
}

void fragment() {
	if (hidden(FRAGCOORD)) {
		discard;
	}
	vec3 c = COLOR.rgb;
	c = mix(c, vec3(1.0, 0.95, 0.9), seem.z);
	if (COLOR.a < 0.75) {
		ALBEDO = vec3(0.0);
		EMISSION = c;
	} else {
		ALBEDO = c;
	}
	ROUGHNESS = 1.0;
}

void light() {
	float n = dot(NORMAL, LIGHT);
	float band = 0.32 * smoothstep(0.04, 0.16, n) + 0.30 * smoothstep(0.46, 0.60, n);
	// A thin bright rim on the lit side separates the shape from the ground.
	float rim = smoothstep(0.62, 0.80, 1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0)) * smoothstep(0.0, 0.3, n);
	DIFFUSE_LIGHT += (0.04 + (band + 0.25 * rim) * ATTENUATION) * LIGHT_COLOR / PI;
}
