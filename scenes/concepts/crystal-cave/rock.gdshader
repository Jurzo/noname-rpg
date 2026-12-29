shader_type spatial;
render_mode specular_disabled;
// Cave rock: patches on the floor, layers on the walls, and a dark cap where the
// rock is cut away so that the camera can look in. Rock under the floor fades to
// another colour in clear steps.

#include "res://scenes/pixel_look/toon_light.gdshaderinc"
#include "res://scenes/concepts/hub/noise.gdshaderinc"

uniform vec3 ground : source_color = vec3(0.3);
uniform vec3 ground_other : source_color = vec3(0.35);
uniform vec3 wall : source_color = vec3(0.4);
uniform vec3 wall_other : source_color = vec3(0.35);
uniform vec3 cap : source_color = vec3(0.05);
uniform vec3 deep : source_color = vec3(0.05);
// Metres above the floor where the rock is cut away.
uniform float cap_from = 100.0;
// Metres under the floor where only the deep colour is left.
uniform float deep_at = 6.0;
// Metres across a patch of the floor, and of a layer in the wall.
uniform float patch_size = 2.0;
uniform float layer = 0.7;

// Gives each object one colour from the floor's two, instead of patches.
uniform bool whole_blocks = false;

varying vec3 world;
varying flat float tone;
varying vec3 world_normal;

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	world_normal = mat3(MODEL_MATRIX) * NORMAL;
	tone = random(ivec2(round(MODEL_MATRIX[3].xz * 20.0)));
}


void fragment() {
	float n = 0.65 * noise(world.xz / patch_size) + 0.35 * noise(world.xz * 4.0 / patch_size + 7.0);
	vec3 color = (whole_blocks ? tone : n) > 0.52 ? ground_other : ground;
	if (normalize(world_normal).y < 0.7) {
		color = fract((world.y + n) / layer) > 0.5 ? wall_other : wall;
	}
	float depth = ceil(clamp((-world.y - 0.3) / deep_at, 0.0, 1.0) * 5.0) / 5.0;
	ALBEDO = world.y > cap_from ? cap : mix(color, deep, depth);
}
