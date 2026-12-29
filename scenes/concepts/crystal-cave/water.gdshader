shader_type spatial;
render_mode unshaded;
// Water that glows from below, in three flat colours that drift slowly.

#include "res://scenes/concepts/hub/noise.gdshaderinc"

uniform vec3 deep : source_color = vec3(0.05, 0.3, 0.4);
uniform vec3 middle : source_color = vec3(0.1, 0.6, 0.6);
uniform vec3 bright : source_color = vec3(0.6, 1.0, 0.9);

varying vec3 world;

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}


void fragment() {
	float n = 0.6 * noise(world.xz * vec2(0.5, 0.8) + TIME * 0.1)
		+ 0.4 * noise(world.xz * vec2(1.3, 2.2) - TIME * 0.15);
	ALBEDO = n > 0.68 ? bright : (n > 0.45 ? middle : deep);
}
