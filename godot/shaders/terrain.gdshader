// The ground (terrain_body.gdshaderinc). What stands on the ground marks its picture points with 1
// (stencil), the ground with 0, so that tunnels show through the ground but not through structures.
shader_type spatial;
render_mode cull_back, specular_disabled;
stencil_mode write, compare_always, 0;
#include "res://shaders/terrain_body.gdshaderinc"
