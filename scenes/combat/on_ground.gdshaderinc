// For shapes painted on whatever ground lies inside a box, also on slopes. The
// shader goes on a box around the ground, with `depth_test_disabled` and
// `depth_draw_never`. Needs the Forward+ renderer.

// Cosine of the steepest slope that counts as ground.
uniform float flat_from = 0.8;
// Metres above and below the box's middle that count as ground. More than the
// height of a ledge that attacks reach over, and lower than the round top of a
// leaning character.
uniform float height = 1.15;

uniform sampler2D depth_texture : hint_depth_texture, filter_nearest, repeat_disable;
uniform sampler2D normal_texture : hint_normal_roughness_texture, filter_nearest, repeat_disable;

varying flat mat4 to_box;

void vertex() {
	to_box = inverse(MODEL_MATRIX);
}

// Whether the picture shows ground here, and where that is in the box, from above.
bool on_ground(vec2 screen_uv, mat4 from_clip, mat4 from_view, mat4 into_box, out vec2 place) {
	vec4 view = from_clip * vec4(screen_uv * 2.0 - 1.0, texture(depth_texture, screen_uv).r, 1.0);
	vec3 at = (into_box * from_view * vec4(view.xyz / view.w, 1.0)).xyz;
	vec3 normal = mat3(from_view) * normalize(texture(normal_texture, screen_uv).xyz * 2.0 - 1.0);
	place = at.xz;
	return normal.y > flat_from && abs(at.y) < height;
}
