// People in a tunnel: solid figures that show through the ground above them (§18.5).
shader_type spatial;
render_mode cull_back, specular_disabled, blend_mix, depth_draw_always, shadows_disabled;
#define FIGURE
#define THROUGH
#include "res://shaders/art_figure_body.gdshaderinc"
