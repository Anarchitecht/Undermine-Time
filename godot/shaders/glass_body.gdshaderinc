// What a level view shows without its ground: structures above the cut, and units above or below it.
#include "res://shaders/art.gdshaderinc"

void vertex() {
	vec3 p = VERTEX;
	vec3 n = NORMAL;
#ifdef FIGURE
	bend(p, n, UV, UV2, INSTANCE_CUSTOM, TIME);
	COLOR.rgb = person(COLOR, INSTANCE_CUSTOM.x);
#else
	bend(p, n, UV, UV2, vec4(0.0), TIME);
#endif
	VERTEX = p;
	NORMAL = n;
}

void fragment() {
	vec3 c = COLOR.a < 0.375 ? crystal(floor(COLOR.r * 2.0 + 0.5), TIME) : COLOR.rgb;
	// Faces that turn away are denser, so that the shape has a border.
	float turned = 1.0 - clamp(dot(normalize(NORMAL), VIEW), 0.0, 1.0);
	ALBEDO = mix(c, vec3(0.62, 0.78, 0.92), 0.12);
#ifdef BEHIND
	ALBEDO = mix(c, vec3(1.0, 0.86, 0.45), 0.5);
	ALPHA = 0.10 + 0.32 * turned;
#elif defined(FIGURE)
	ALPHA = 0.42 + 0.35 * turned;
#else
	ALPHA = 0.11 + 0.26 * turned * turned;
#endif
}
