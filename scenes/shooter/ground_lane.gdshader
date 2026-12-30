shader_type spatial;
render_mode unshaded, shadows_disabled, fog_disabled, depth_test_disabled, depth_draw_never;
// Paints a lane on the ground, from the middle of its box to the end at -Z.

#include "res://scenes/combat/on_ground.gdshaderinc"

uniform vec3 color : source_color = vec3(1.0, 0.2, 0.12);

// Share of its length that is painted strongly. The rest is fainter.
instance uniform float filled = 0.0;
instance uniform float strength = 0.0;

void fragment() {
	vec2 at;
	bool ground = on_ground(SCREEN_UV, INV_PROJECTION_MATRIX, INV_VIEW_MATRIX, to_box, at);
	bool inside = abs(at.x) < 1.0 && at.y < 0.0 && at.y > -1.0;
	ALBEDO = color;
	ALPHA = ground && inside ? (-at.y < filled ? strength : strength * 0.5) : 0.0;
}
