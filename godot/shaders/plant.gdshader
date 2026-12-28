// Trees and bushes: they sway, darken towards the ground and inside the crown, and dim in fog.
// INSTANCE_CUSTOM holds the cell and a random number; UV2.x is 1 on leaves.
shader_type spatial;
render_mode cull_back, specular_disabled;
stencil_mode write, compare_always, 1;

uniform sampler2D sight_a : filter_nearest, repeat_disable;
uniform float cut_y = 1000.0;
varying vec3 tint;
varying float leaf;

void vertex() {
	vec3 root = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	float t = TIME * 1.3 + root.x * 0.45 + root.z * 0.30;
	leaf = UV2.x;
	// One slow push along the wind and one quick tremble of the leaves.
	vec2 push = vec2(0.8, 0.45) * (0.5 + 0.5 * sin(t)) + vec2(0.3, -0.5) * sin(t * 2.3 + INSTANCE_CUSTOM.z * 6.3);
	float bend = VERTEX.y * VERTEX.y * 0.030;
	VERTEX.xz += push * bend;
	VERTEX.y += leaf * 0.012 * sin(t * 4.0 + VERTEX.x * 9.0 + VERTEX.z * 7.0);
	float sight = texelFetch(sight_a, ivec2(INSTANCE_CUSTOM.xy + 0.5), 0).r * 255.0;
	tint = COLOR.rgb * mix(0.50, 0.96, smoothstep(-0.05, 1.25, VERTEX.y)) * (sight > 1.5 ? 1.0 : 0.58);
	if (root.y > cut_y) {
		VERTEX = vec3(0.0);
	}
}

void fragment() {
	ALBEDO = tint;
	ROUGHNESS = 1.0;
}

void light() {
	float n = dot(NORMAL, LIGHT);
	// Leaves let some light through.
	float band = 0.36 * smoothstep(-0.25 * leaf, 0.12, n) + 0.38 * smoothstep(0.40, 0.62, n);
	DIFFUSE_LIGHT += (0.05 + band * mix(0.25 * leaf, 1.0, ATTENUATION)) * LIGHT_COLOR / PI;
}
