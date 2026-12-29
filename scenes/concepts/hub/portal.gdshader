shader_type spatial;
render_mode unshaded, cull_disabled;
// A slow swirl in three flat colours, on a disc that faces its own Y.

uniform vec3 deep : source_color = vec3(0.1, 0.2, 0.5);
uniform vec3 middle : source_color = vec3(0.2, 0.6, 0.9);
uniform vec3 bright : source_color = vec3(0.8, 1.0, 1.0);

varying vec2 place;

void vertex() {
	place = VERTEX.xz;
}

void fragment() {
	float out_from = length(place);
	float turn = atan(place.y, place.x);
	float wave = sin(turn * 3.0 + out_from * 4.5 - TIME * 1.5)
		+ 0.45 * sin(turn * 5.0 - out_from * 7.0 + TIME);
	ALBEDO = wave > 0.75 || out_from < 0.3 ? bright : (wave > -0.35 ? middle : deep);
}
