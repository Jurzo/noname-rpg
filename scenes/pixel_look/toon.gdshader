shader_type spatial;
render_mode specular_disabled;
// One flat colour in stepped light.

#include "toon_light.gdshaderinc"

uniform vec3 color : source_color = vec3(1.0);
// Per object: 1 makes it bright white in any light.
instance uniform float flash : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	ALBEDO = color * (1.0 - flash);
	EMISSION = vec3(flash);
}
