shader_type spatial;
render_mode unshaded, shadows_disabled, fog_disabled, depth_test_disabled, depth_draw_never;
// Paints a part of a disc on whatever ground lies inside its box, also on slopes.
// Goes on a box around the ground. Angles in radians, to the left of -Z. Needs the
// Forward+ renderer.

uniform vec3 color : source_color = vec3(1.0, 0.2, 0.12);
// Cosine of the steepest slope that counts as ground.
uniform float flat_from = 0.8;
// Metres above and below the box's middle that count as ground. More than the
// height of a ledge that attacks reach over, and lower than the round top of a
// leaning character.
uniform float height = 1.15;

instance uniform float start = 0.0;
instance uniform float end = 0.0;
instance uniform float strength = 0.0;

uniform sampler2D depth_texture : hint_depth_texture, filter_nearest, repeat_disable;
uniform sampler2D normal_texture : hint_normal_roughness_texture, filter_nearest, repeat_disable;

varying flat mat4 to_box;

void vertex() {
	to_box = inverse(MODEL_MATRIX);
}

void fragment() {
	vec4 view = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, texture(depth_texture, SCREEN_UV).r, 1.0);
	vec3 at = (to_box * INV_VIEW_MATRIX * vec4(view.xyz / view.w, 1.0)).xyz;
	vec3 normal = mat3(INV_VIEW_MATRIX) * normalize(texture(normal_texture, SCREEN_UV).xyz * 2.0 - 1.0);
	float angle = atan(-at.x, -at.z);
	bool ground = normal.y > flat_from && abs(at.y) < height;
	bool inside = length(at.xz) < 1.0 && angle > start && angle < end;
	ALBEDO = color;
	ALPHA = ground && inside ? strength : 0.0;
}
