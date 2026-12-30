shader_type spatial;
render_mode unshaded, shadows_disabled, depth_draw_always;
// Draws nothing, but lets a faded thing count as being in front of a character. See-
// through things leave no depth behind by themselves.

void fragment() {
	ALBEDO = vec3(0.0);
	ALPHA = 0.0;
}
