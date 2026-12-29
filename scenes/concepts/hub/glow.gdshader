shader_type spatial;
render_mode unshaded;
// Something that shines by itself: fire, lit windows, crystals.

uniform vec3 color : source_color = vec3(1.0);

void fragment() {
	ALBEDO = color;
}
