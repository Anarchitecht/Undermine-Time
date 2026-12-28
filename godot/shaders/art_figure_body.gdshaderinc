// Figures (art_figure.gdshader, art_figure_cut.gdshader); art.gdshaderinc moves their limbs.
#include "res://shaders/art.gdshaderinc"
#ifdef THROUGH
#include "res://shaders/through.gdshaderinc"
#endif

void vertex() {
	vec3 p = VERTEX;
	vec3 n = NORMAL;
	vec4 pose = INSTANCE_CUSTOM;
	seem = vec3(min(pose.w, 1.0), 0.0, max(pose.z > 19.5 ? 0.55 : 0.0, pose.w - 1.0));
	bend(p, n, UV, UV2, pose, TIME);
	VERTEX = p;
	NORMAL = n;
	COLOR.rgb = person(COLOR, pose.x);
	wy = (MODEL_MATRIX * vec4(p, 1.0)).y;
#ifdef THROUGH
	POSITION = through(PROJECTION_MATRIX * MODELVIEW_MATRIX * vec4(p, 1.0));
#endif
}

void fragment() {
#ifdef CUT
	if (hidden(FRAGCOORD)) {
		discard;
	}
#endif
	vec3 c = mix(COLOR.rgb, vec3(1.0, 0.95, 0.9), seem.z);
	if (COLOR.a < 0.375) {
		// Lit facets over a light from within, and a bright border where the face turns away.
		vec3 g = crystal(floor(COLOR.r * 2.0 + 0.5), TIME) * (0.28 + 0.85 * COLOR.g);
		float rim = pow(1.0 - clamp(dot(normalize(NORMAL), VIEW), 0.0, 1.0), 3.0);
		g = mix(g, vec3(1.0), 0.45 * smoothstep(0.70, 1.0, COLOR.g));
		ALBEDO = g * 0.75;
		EMISSION = g * 0.42 + vec3(0.25 * rim * COLOR.g);
	} else if (COLOR.a < 0.75) {
		ALBEDO = vec3(0.0);
		EMISSION = c;
	} else {
		ALBEDO = c;
	}
	ROUGHNESS = 1.0;
#ifdef THROUGH
	// Light of their own, because no sun reaches them, and a bright border against the earth.
	float border = pow(1.0 - clamp(dot(normalize(NORMAL), VIEW), 0.0, 1.0), 2.0);
	EMISSION += c * 0.22 + vec3(1.0, 0.92, 0.70) * 0.30 * border;
	ALPHA = 1.0;
#endif
}

void light() {
	float n = dot(NORMAL, LIGHT);
	float band = 0.32 * clamp(n * 8.3 - 0.33, 0.0, 1.0) + 0.30 * clamp(n * 7.1 - 3.27, 0.0, 1.0);
	// A thin bright rim on the lit side separates the shape from the ground.
	float rim = clamp(2.1 - 5.5 * dot(NORMAL, VIEW), 0.0, 1.0) * clamp(n * 3.3, 0.0, 1.0);
	DIFFUSE_LIGHT += (0.04 + (band + 0.25 * rim) * ATTENUATION) * LIGHT_COLOR / PI;
}
