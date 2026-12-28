// People in a tunnel where a structure stands over them: seen through, so that they do not seem to
// stand on its roof.
shader_type spatial;
render_mode unshaded, blend_mix, cull_back, depth_draw_never, depth_test_disabled, shadows_disabled;
stencil_mode read, compare_equal, 1;
#define FIGURE
#define BEHIND
#include "res://shaders/glass_body.gdshaderinc"
