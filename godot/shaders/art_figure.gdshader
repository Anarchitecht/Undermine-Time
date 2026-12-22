shader_type spatial;
render_mode cull_disabled, specular_disabled;
#define FIGURE
#include "res://shaders/art.gdshaderinc"

varying vec3 lpos;

void vertex() {
	vec3 p = VERTEX;
	vec3 n = NORMAL;
#ifdef FIGURE
	vec4 pose = INSTANCE_CUSTOM;
	seem = vec3(pose.w, 0.0, pose.z > 9.5 ? 0.55 : 0.0);
#else
	vec4 pose = vec4(0.0);
	seem = seem.xyz;
#endif
	bend(p, n, int(UV2.x + 0.5), UV.x, pose, TIME);
	VERTEX = p;
	NORMAL = n;
	lpos = p;
	wy = (MODEL_MATRIX * vec4(p, 1.0)).y;
}

float hash(vec2 p) {
	vec3 q = fract(vec3(p.xyx) * 0.1031);
	q += dot(q, q.yzx + 33.33);
	return fract((q.x + q.y) * q.z);
}

void fragment() {
	if (hidden(FRAGCOORD)) {
		discard;
	}
	vec3 c = pow(COLOR.rgb, vec3(2.2));
	if (seem.y > 0.02) {
		// Cracks show the hit points that are lost.
		vec2 p = vec2(lpos.x + lpos.z * 1.7, lpos.y * 1.4) * 2.2;
		vec2 i = floor(p);
		float a = 9.0;
		float b = 9.0;
		for (int y = -1; y <= 1; y++) {
			for (int x = -1; x <= 1; x++) {
				vec2 q = i + vec2(float(x), float(y));
				float d = distance(p, q + vec2(hash(q), hash(q + 5.0)));
				if (d < a) {
					b = a;
					a = d;
				} else if (d < b) {
					b = d;
				}
			}
		}
		if (b - a < seem.y * 0.14) {
			c *= 0.25;
		}
	}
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
	float n = clamp(dot(NORMAL, LIGHT), 0.0, 1.0) * ATTENUATION;
	float band = 0.25 + 0.40 * smoothstep(0.08, 0.14, n) + 0.35 * smoothstep(0.5, 0.58, n);
	DIFFUSE_LIGHT += band * LIGHT_COLOR / PI;
}
