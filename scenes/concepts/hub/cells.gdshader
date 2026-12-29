shader_type spatial;
render_mode specular_disabled;
// Two colours in rows of shifted cells: shingles, planks, bricks and paving.

#include "res://scenes/pixel_look/toon_light.gdshaderinc"

uniform vec3 color : source_color = vec3(1.0);
uniform vec3 other : source_color = vec3(0.5);
// Width and height of a cell, in metres.
uniform vec2 cell = vec2(0.5, 0.25);
// Share of the cells that get the other colour.
uniform float share = 0.35;

varying vec3 place;
varying vec3 side;

void vertex() {
	place = VERTEX;
	side = abs(NORMAL);
}

float random(vec2 at) {
	return fract(sin(dot(at, vec2(12.9898, 78.233))) * 43758.5453);
}

void fragment() {
	vec2 at = side.x > side.z ? place.zy : place.xy;
	if (side.y > 0.8) {
		at = place.xz;
	}
	at = at / cell + 0.013;
	at.x += 0.5 * mod(floor(at.y), 2.0);
	ALBEDO = random(floor(at)) < share ? other : color;
}
