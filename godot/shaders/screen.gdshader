// The picture while time runs back (§18.7).
shader_type canvas_item;
uniform sampler2D screen : hint_screen_texture, filter_linear;
uniform float amount = 0.0;
void fragment() {
	vec2 uv = SCREEN_UV;
	vec2 d = uv - 0.5;
	float r = length(d);
	float w = sin(r * 60.0 - TIME * 14.0) * 0.004 * amount;
	uv += normalize(d + 0.0001) * w;
	vec3 a = vec3(texture(screen, uv + d * 0.012 * amount).r, texture(screen, uv).g, texture(screen, uv - d * 0.012 * amount).b);
	float g = dot(a, vec3(0.3, 0.59, 0.11));
	COLOR = vec4(mix(a, vec3(g) * vec3(0.7, 0.95, 1.2), 0.55 * amount), 1.0);
}
