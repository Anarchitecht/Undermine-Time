// The part of a tunnel around the people in it, drawn through the ground above (§18.5).
shader_type spatial;
render_mode cull_back, specular_disabled, blend_mix, depth_draw_always, shadows_disabled;
stencil_mode read, compare_not_equal, 1;
#define ROOM
#include "res://shaders/terrain_body.gdshaderinc"
