// The variants named _cut leave out pixels, for level views and translucent things. The others do not,
// so that the graphics card can skip what is hidden before it computes colours.
shader_type spatial;
render_mode cull_back, specular_disabled;
#define FIGURE
#define CUT
#include "res://shaders/art_figure_body.gdshaderinc"
