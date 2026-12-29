shader_type spatial;
render_mode specular_disabled;
// One flat colour in stepped light.

#include "toon_light.gdshaderinc"

uniform vec3 color : source_color = vec3(1.0);

void fragment() {
	ALBEDO = color;
}
