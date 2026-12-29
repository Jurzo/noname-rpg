shader_type spatial;
render_mode specular_disabled;
// Cave rock: patches on the floor, layers on the walls, and a black cap where the
// rock is cut away so that the camera can look in. A paler rim along the cut shows
// where the wall ends. UV.x holds the metres from the edge of the floor.

#include "res://scenes/pixel_look/toon_light.gdshaderinc"
#include "res://scenes/concepts/hub/noise.gdshaderinc"

uniform vec3 ground : source_color = vec3(0.3);
uniform vec3 ground_other : source_color = vec3(0.35);
uniform vec3 wall : source_color = vec3(0.4);
uniform vec3 wall_other : source_color = vec3(0.35);
uniform vec3 rim : source_color = vec3(0.2);
uniform vec3 cap : source_color = vec3(0.05);
// Metres above the floor where the rock is cut away.
uniform float cap_from = 100.0;
// The rim ends this far from the edge of the floor.
uniform float rim_to = 1.5;
// Metres across a patch of the floor, and of a layer in the wall.
uniform float patch_size = 2.0;
uniform float layer = 0.7;

varying vec3 world;
varying vec3 world_normal;

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	world_normal = mat3(MODEL_MATRIX) * NORMAL;
}

void fragment() {
	float n = 0.65 * noise(world.xz / patch_size) + 0.35 * noise(world.xz * 4.0 / patch_size + 7.0);
	ALBEDO = n > 0.52 ? ground_other : ground;
	if (world.y > cap_from) {
		ALBEDO = UV.x < rim_to ? rim : cap;
	} else if (normalize(world_normal).y < 0.7) {
		ALBEDO = fract((world.y + n) / layer) > 0.5 ? wall_other : wall;
	}
}
