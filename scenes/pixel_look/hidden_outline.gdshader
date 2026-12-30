shader_type spatial;
render_mode unshaded, fog_disabled, shadows_disabled, depth_test_inverted, depth_draw_never;
stencil_mode read, compare_not_equal, 1;
// A line one pixel wide around a character, only where something is in front of it.
// Draws the character again, moved by one pixel, and leaves out where it really is.
// Four of these, one for each side, make the whole line. See `hidden_outline.tres`.

uniform vec3 color : source_color = vec3(0.65, 0.95, 1.0);
// Pixels to the right and up.
uniform vec2 shift = vec2(0.0);
// Metres that something must be in front, so that the floor at the feet doesn't count.
uniform float min_gap = 0.1;

void vertex() {
	vec4 view = MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
	view.z += min_gap;
	POSITION = PROJECTION_MATRIX * view;
	POSITION.xy += shift * 2.0 / VIEWPORT_SIZE * POSITION.w;
}

void fragment() {
	ALBEDO = color;
	ALPHA = 1.0;
}
