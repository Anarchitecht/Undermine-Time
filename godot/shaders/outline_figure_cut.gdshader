// The variants named _cut leave out pixels, for level views and translucent things. The others do not,
// so that the graphics card can skip what is hidden before it computes colours.
shader_type spatial;
render_mode cull_front, unshaded, shadows_disabled;
#define FIGURE
#define CUT
#include "res://shaders/outline_body.gdshaderinc"
