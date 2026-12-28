// The variants named _cut leave out pixels and show cracks, for level views, translucent and damaged things. The others do not,
// so that the graphics card can skip what is hidden before it computes colours.
shader_type spatial;
render_mode cull_back, specular_disabled;
stencil_mode write, compare_always, 1;
#define FIGURE
#define CUT
#include "res://shaders/art_figure_body.gdshaderinc"
