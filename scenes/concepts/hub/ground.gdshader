shader_type spatial;
render_mode specular_disabled;
// Uneven patches of two colours, for grass, moss and water.

#include "res://scenes/pixel_look/toon_light.gdshaderinc"
#include "res://scenes/concepts/hub/noise.gdshaderinc"

uniform vec3 color : source_color = vec3(0.3, 0.5, 0.2);
uniform vec3 other : source_color = vec3(0.4, 0.6, 0.3);
// Metres across a patch.
uniform vec2 patch_size = vec2(2.5, 2.5);
uniform float threshold = 0.55;

varying vec3 world;

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 at = world.xz / patch_size;
	float n = 0.65 * noise(at) + 0.35 * noise(at * 4.0 + 7.0);
	ALBEDO = n > threshold ? other : color;
}
