shader_type spatial;
render_mode unshaded, shadows_disabled, fog_disabled, depth_test_disabled, depth_draw_never;
// Paints a part of a disc on the ground. Angles in radians, to the left of -Z.

#include "res://scenes/combat/on_ground.gdshaderinc"

uniform vec3 color : source_color = vec3(1.0, 0.2, 0.12);

instance uniform float start = 0.0;
instance uniform float end = 0.0;
instance uniform float strength = 0.0;

void fragment() {
	vec2 at;
	bool ground = on_ground(SCREEN_UV, INV_PROJECTION_MATRIX, INV_VIEW_MATRIX, to_box, at);
	float angle = atan(-at.x, -at.y);
	bool inside = length(at) < 1.0 && angle > start && angle < end;
	ALBEDO = color;
	ALPHA = ground && inside ? strength : 0.0;
}
