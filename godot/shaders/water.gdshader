// Clear water: the ground shows through; shine, ripples and light lines show the water (§18.4).
shader_type spatial;
render_mode cull_disabled, depth_draw_never, specular_disabled, unshaded, blend_mix;

uniform sampler2D sight_a : filter_nearest, repeat_disable;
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

float hash(vec2 p) {
	vec3 q = fract(vec3(p.xyx) * 0.1031);
	q += dot(q, q.yzx + 33.33);
	return fract((q.x + q.y) * q.z);
}

float cells(vec2 p) {
	vec2 i = floor(p);
	float a = 9.0;
	for (int y = -1; y <= 1; y++) {
		for (int x = -1; x <= 1; x++) {
			vec2 c = i + vec2(float(x), float(y));
			vec2 o = c + 0.5 + 0.45 * sin(TIME * (0.6 + 0.6 * hash(c)) + 6.28 * vec2(hash(c), hash(c + 9.0)));
			a = min(a, distance(p, o));
		}
	}
	return a;
}

void fragment() {
	vec4 a = floor(texelFetch(sight_a, cell, 0) * 255.0 + 0.5);
	bool falls = abs(wnrm.y) < 0.5;
	vec2 uv = falls ? vec2(wpos.x + wpos.z, wpos.y * 0.8 + TIME * 1.6) : wpos.xz;
	float c = cells(uv * 1.7 + vec2(TIME * 0.05, 0.0));
	float line = smoothstep(0.62, 0.92, c);
	vec3 v = normalize(CAMERA_POSITION_WORLD - wpos);
	float edge = pow(1.0 - clamp(abs(v.y), 0.0, 1.0), 2.0);
	vec3 col = mix(vec3(0.42, 0.72, 0.84), vec3(0.96, 1.0, 1.0), line);
	float alpha = 0.30 + 0.35 * edge + 0.40 * line + (falls ? 0.15 : 0.0);
	if (int(a.r) != 2 && code.y >= 100) {
		col *= 0.55;
	}
	ALBEDO = col;
	ALPHA = clamp(alpha, 0.0, 0.92);
}
