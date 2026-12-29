shader_type spatial;
render_mode unshaded, fog_disabled, shadows_disabled, depth_test_disabled, depth_draw_never;
// Draws a line one pixel wide around objects and along their sharp edges. Goes on
// a 2×2 quad that covers the picture. Needs the Forward+ renderer.

uniform vec3 color : source_color = vec3(0.13, 0.11, 0.17);
// Metres that the surface must drop away behind an edge.
uniform float min_drop = 0.25;
// Cosine of the angle from which a fold counts as sharp.
uniform float sharp_below = 0.75;

uniform sampler2D depth_texture : hint_depth_texture, filter_nearest, repeat_disable;
uniform sampler2D normal_texture : hint_normal_roughness_texture, filter_nearest, repeat_disable;

// Of the two sides of a fold, the one that points more this way gets the line.
// Mostly down, so that it lands on an object and not on the floor under it.
const vec3 LINE_SIDE = vec3(0.1, -1.0, 0.2);

void vertex() {
	POSITION = vec4(VERTEX.xy, 1.0, 1.0);
}

float distance_at(vec2 uv, mat4 from_clip) {
	vec4 view = from_clip * vec4(uv * 2.0 - 1.0, texture(depth_texture, uv).r, 1.0);
	return -view.z / view.w;
}

vec3 normal_at(vec2 uv, mat4 from_view) {
	return mat3(from_view) * normalize(texture(normal_texture, uv).xyz * 2.0 - 1.0);
}

void fragment() {
	vec2 pixel = 1.0 / VIEWPORT_SIZE;
	vec2 steps[4] = { vec2(pixel.x, 0.0), vec2(-pixel.x, 0.0), vec2(0.0, pixel.y), vec2(0.0, -pixel.y) };
	float here = distance_at(SCREEN_UV, INV_PROJECTION_MATRIX);
	vec3 normal = normal_at(SCREEN_UV, INV_VIEW_MATRIX);
	bool line = false;
	for (int i = 0; i < 4; i++) {
		float next = distance_at(SCREEN_UV + steps[i], INV_PROJECTION_MATRIX);
		float opposite = distance_at(SCREEN_UV - steps[i], INV_PROJECTION_MATRIX);
		// Compared with the slope on the other side, so that ground seen at an
		// angle and the curve of a pillar are no edges.
		line = line || next - here > max(min_drop, 4.0 * abs(here - opposite));
		vec3 next_normal = normal_at(SCREEN_UV + steps[i], INV_VIEW_MATRIX);
		bool fold = dot(normal, next_normal) < sharp_below && next - here > -min_drop;
		line = line || fold && dot(normal - next_normal, LINE_SIDE) > 0.0;
	}
	ALBEDO = color;
	ALPHA = line ? 1.0 : 0.0;
}
