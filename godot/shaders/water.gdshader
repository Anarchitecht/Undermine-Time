// Clear water: the ground shows through; shine, ripples and light lines show the water (§18.4).
shader_type spatial;
render_mode cull_disabled, depth_draw_never, specular_disabled, unshaded, blend_mix;

uniform sampler2D sight_a : filter_nearest, repeat_disable;
uniform sampler2D sight_b : filter_nearest, repeat_disable;
#include "res://shaders/patterns.gdshaderinc"
varying flat ivec2 cell;
varying flat ivec2 code;
varying vec3 wpos;
varying vec3 wnrm;

void vertex() {
	cell = ivec2(UV + 0.5);
	code = ivec2(UV2 + 0.5);
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wnrm = NORMAL;
}

void fragment() {
	vec4 a = floor(texelFetch(sight_a, cell, 0) * 255.0 + 0.5);
	bool falls = abs(wnrm.y) < 0.5;
	vec2 uv = falls ? vec2((wpos.x + wpos.z) * 2.0, wpos.y * 0.7 + TIME * 1.6) : wpos.xz;
	vec2 r = pattern(uv * 1.1 + vec2(TIME * 0.16, TIME * 0.09), SOIL).ba
		+ pattern(uv * 1.7 - vec2(TIME * 0.11, TIME * 0.17), SOIL).ba - 1.0;
	vec3 v = normalize(CAMERA_POSITION_WORLD - wpos);
	vec3 col;
	float alpha;
	if (falls) {
		float w = pattern(uv * vec2(1.6, 0.8), SOIL).r;
		col = mix(vec3(0.50, 0.78, 0.86), vec3(0.97, 1.0, 1.0), smoothstep(0.42, 0.62, w));
		alpha = 0.45 + 0.35 * smoothstep(0.42, 0.62, w);
	} else {
		vec3 n = normalize(vec3(r.x * 1.3, 1.0, r.y * 1.3));
		// More depth, more blue-green; the bed stays visible (Q-V2-005).
		float deep = clamp(float(code.x - 10), 1.0, 6.0);
		col = mix(vec3(0.42, 0.76, 0.80), vec3(0.10, 0.42, 0.56), (deep - 1.0) / 5.0);
		alpha = 0.20 + 0.055 * deep;
		// The sky mirrored at flat angles, and the sun on ripples.
		float sky = 0.05 + 0.75 * pow(1.0 - clamp(dot(v, n), 0.0, 1.0), 3.0);
		col = mix(col, vec3(0.80, 0.90, 0.97), sky);
		alpha += 0.5 * sky;
		vec3 sun = vec3(-0.3531, 0.7880, 0.5043);
		float shine = smoothstep(0.955, 0.985, dot(n, normalize(sun + v)));
		col = mix(col, vec3(1.0), 0.85 * shine);
		alpha += 0.55 * shine;
		// Lines of light that the ripples focus on the bed.
		float net = pattern(wpos.xz * 1.8 + r * 0.9 + TIME * vec2(0.07, 0.05), ROCK).r;
		float bright = 0.30 * smoothstep(0.13, 0.0, net);
		col = mix(col, vec3(0.92, 1.0, 0.98), bright);
		alpha += 0.5 * bright;
		// Foam where the water meets a shore.
		float d;
		int side = side_of(wpos.xz - middle_of(cell), d);
		ivec2 q = cell + ((cell.y & 1) == 0 ? STEP_E[side] : STEP_O[side]);
		ivec2 size = textureSize(sight_b, 0);
		if (code.y >= 100 && q.x >= 0 && q.y >= 0 && q.x < size.x && q.y < size.y) {
			int look = int(texelFetch(sight_b, q, 0).g * 255.0 + 0.5);
			if ((look & 8) == 0 && texelFetch(sight_a, q, 0).r > 0.0) {
				float k = d + 0.10 * (pattern(wpos.xz * 2.5 + TIME * 0.12, SOIL).r - 0.5) + 0.025 * sin(TIME * 1.3 + wpos.x * 2.0 + wpos.z * 1.4);
				float foam = smoothstep(0.415, 0.445, k) + 0.45 * smoothstep(0.31, 0.325, k) * smoothstep(0.355, 0.34, k);
				col = mix(col, vec3(0.96, 1.0, 1.0), min(foam, 1.0) * 0.85);
				alpha += 0.45 * min(foam, 1.0);
			}
		}
	}
	if (int(a.r) != 2 && code.y >= 100) {
		col *= 0.55;
	}
	ALBEDO = col;
	ALPHA = clamp(alpha, 0.0, 0.92);
}
