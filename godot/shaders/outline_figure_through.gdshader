// The outline of people in a tunnel (art_figure_through.gdshader).
shader_type spatial;
render_mode cull_front, unshaded, shadows_disabled, blend_mix, depth_draw_always;
stencil_mode read, compare_not_equal, 1;
#define FIGURE
#define THROUGH
#include "res://shaders/outline_body.gdshaderinc"
