shader_type spatial;
render_mode specular_disabled;
// Forest floor that turns from tame on the left (-X) to wild on the right, in
// uneven patches of two flat colours each.

#include "res://scenes/pixel_look/toon_light.gdshaderinc"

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

float random(vec2 at) {
	// Whole numbers only, or rounding would leave straight seams in the patches.
	uvec2 cell = uvec2(ivec2(at) + 10000) * uvec2(1597334673u, 3812015801u);
	return float((cell.x ^ cell.y) * 1597334673u) / 4294967295.0;
}

float noise(vec2 at) {
	vec2 i = floor(at);
	vec2 f = smoothstep(0.0, 1.0, fract(at));
	return mix(
		mix(random(i), random(i + vec2(1.0, 0.0)), f.x),
		mix(random(i + vec2(0.0, 1.0)), random(i + vec2(1.0, 1.0)), f.x), f.y);
}

void fragment() {
	vec2 at = world.xz / patch_size;
	float n = 0.65 * noise(at) + 0.35 * noise(at * 4.0 + 7.0);
	float edge = border + 7.0 * (noise(at * 0.55 + 31.0) - 0.5) + 2.0 * (noise(at * 3.0) - 0.5);
	bool other = n > 0.53;
	ALBEDO = world.x > edge ? (other ? wild_other : wild) : (other ? tame_other : tame);
}