shader_type spatial;
render_mode specular_disabled;
// Forest floor that turns from tame on the left (-X) to wild on the right, in
// uneven patches of two flat colours each.

#include "res://scenes/pixel_look/toon_light.gdshaderinc"
#include "res://scenes/concepts/hub/noise.gdshaderinc"

uniform vec3 tame : source_color = vec3(0.5);
uniform vec3 tame_other : source_color = vec3(0.6);
uniform vec3 wild : source_color = vec3(0.2);
uniform vec3 wild_other : source_color = vec3(0.3);
// X where the wild part starts.
uniform float border = 3.0;
// Metres across a patch.
uniform float patch_size = 2.2;

varying vec3 world;

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 at = world.xz / patch_size;
	float n = 0.65 * noise(at) + 0.35 * noise(at * 4.0 + 7.0);
	float edge = border + 7.0 * (noise(at * 0.55 + 31.0) - 0.5) + 2.0 * (noise(at * 3.0) - 0.5);
	bool other = n > 0.53;
	ALBEDO = world.x > edge ? (other ? wild_other : wild) : (other ? tame_other : tame);
}
