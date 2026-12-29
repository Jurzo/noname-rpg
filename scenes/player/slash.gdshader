shader_type spatial;
render_mode unshaded, shadows_disabled, cull_disabled, depth_draw_never;
// A part of a ring on a flat 2×2 plane. Angles in radians, to the left of -Z.

uniform vec3 color : source_color = vec3(1.0, 0.96, 0.8);
uniform float inner = 0.45;

instance uniform float start = 0.0;
instance uniform float end = 0.0;
instance uniform float strength = 0.0;

void fragment() {
	vec2 at = UV * 2.0 - 1.0;
	float angle = atan(-at.x, -at.y);
	float away = length(at);
	bool inside = away > inner && away < 1.0 && angle > start && angle < end;
	ALBEDO = color;
	ALPHA = inside ? strength : 0.0;
}
