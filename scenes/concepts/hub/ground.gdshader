shader_type spatial;
render_mode specular_disabled;
// Uneven patches of two colours, for grass, moss and water.

#include "res://scenes/pixel_look/toon_light.gdshaderinc"

uniform vec3 color : source_color = vec3(0.3, 0.5, 0.2);
uniform vec3 other : source_color = vec3(0.4, 0.6, 0.3);
// Metres across a patch.
uniform vec2 patch_size = vec2(2.5, 2.5);
uniform float threshold = 0.55;

varying vec3 world;

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

float random(vec2 at) {
	return fract(sin(dot(at, vec2(12.9898, 78.233))) * 43758.5453);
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
	ALBEDO = n > threshold ? other : color;
}
