// Debris, dust and fire. The graphics card moves them: the matrix of an instance holds, by column,
// the speed; the time of birth, the life and the size; the kind, the weight and a random number;
// and the place of birth. Kind 0 is debris, 1 dust or smoke, 2 fire.
shader_type spatial;
render_mode unshaded, skip_vertex_transform, shadows_disabled;

uniform float now = 0.0;
varying flat vec4 tone;
varying flat float keep;

void vertex() {
	vec3 speed = MODEL_MATRIX[0].xyz;
	float age = now - MODEL_MATRIX[1].x;
	float life = MODEL_MATRIX[1].y;
	float size = MODEL_MATRIX[1].z;
	float kind = MODEL_MATRIX[2].x;
	float rnd = MODEL_MATRIX[2].z;
	vec3 at = MODEL_MATRIX[3].xyz;
	float t = clamp(age / life, 0.0, 1.0);
	vec3 p = VERTEX;
	vec3 n = NORMAL;
	float a = rnd * 6.3 + (kind < 0.5 ? age * 9.0 : age * 0.8);
	mat2 r = mat2(vec2(cos(a), sin(a)), vec2(-sin(a), cos(a)));
	p.xy = r * p.xy;
	n.xy = r * n.xy;
	p.yz = r * p.yz;
	n.yz = r * n.yz;
	keep = 1.0;
	if (kind < 0.5) {
		size *= 1.0 - t * t * t;
		at += speed * age;
	} else {
		// The air stops dust and smoke; they grow and thin out.
		at += speed * (1.0 - exp(-3.0 * age)) / 3.0;
		if (kind < 1.5) {
			size *= 0.45 + 0.75 * sqrt(t);
			keep = 1.0 - smoothstep(0.35, 1.0, t);
		} else {
			size *= sin(3.14159 * sqrt(0.06 + 0.94 * t));
		}
	}
	at.y -= 0.5 * MODEL_MATRIX[2].y * age * age;
	if (age < 0.0 || age > life) {
		size = 0.0;
	}
	float sun = dot(normalize(n), vec3(-0.3531, 0.7880, 0.5043));
	float band = kind > 1.5 ? 1.0 : 0.50 + 0.25 * step(0.05, sun) + 0.25 * step(0.55, sun);
	vec3 c = COLOR.rgb * band;
	if (kind > 1.5) {
		c = mix(c * 1.4, vec3(0.45, 0.06, 0.02), smoothstep(0.35, 1.0, t));
	}
	tone = vec4(c, 1.0);
	VERTEX = (VIEW_MATRIX * vec4(at + p * size, 1.0)).xyz;
	NORMAL = vec3(0.0, 0.0, 1.0);
}

void fragment() {
	if (keep < 0.99) {
		ivec2 p = ivec2(FRAGCOORD.xy) & ivec2(3);
		int k = ((p.x ^ p.y) & 1) * 8 + (p.y & 1) * 4 + (((p.x >> 1) ^ (p.y >> 1)) & 1) * 2 + ((p.y >> 1) & 1);
		if ((float(k) + 0.5) / 16.0 > keep) {
			discard;
		}
	}
	ALBEDO = tone.rgb;
}
