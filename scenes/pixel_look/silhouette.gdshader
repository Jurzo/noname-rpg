shader_type spatial;
render_mode unshaded, shadows_disabled, depth_test_disabled, depth_draw_never;
stencil_mode write, compare_always, 1;
// Draws nothing, but marks where a character is, also where something hides it. The
// line of `hidden_outline.gdshader` then stays outside all of its parts.

void fragment() {
	ALBEDO = vec3(0.0);
	ALPHA = 0.0;
}
