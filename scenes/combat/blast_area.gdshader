shader_type spatial;
render_mode unshaded, shadows_disabled, fog_disabled, depth_test_disabled, depth_draw_never;
// The rim of a blast on the ground, with a ring that reaches it when the blast hits,
// and then a wave. The inside stays clear, for the warnings of enemies.

#include "res://scenes/combat/on_ground.gdshaderinc"

uniform vec3 rim_color : source_color = vec3(0.62, 0.36, 1.0);
uniform vec3 ring_color : source_color = vec3(0.35, 0.95, 0.88);
// Shares of the radius.
uniform float rim = 0.07;
uniform float ring = 0.05;
uniform float wave_width = 0.35;

// How much of the time before the hit has passed, and of the wave after it.
instance uniform float warning = 0.0;
instance uniform float wave = 0.0;

void fragment() {
	vec2 at;
	bool ground = on_ground(SCREEN_UV, INV_PROJECTION_MATRIX, INV_VIEW_MATRIX, to_box, at);
	float away = length(at);
	bool on_rim = away < 1.0 && away > 1.0 - rim;
	bool on_ring = away < warning && away > warning - ring;
	bool on_wave = away < wave && away > wave - wave_width * (1.0 - wave);
	ALBEDO = on_wave || on_ring && !on_rim ? ring_color : rim_color;
	float before = on_rim ? 0.95 : (on_ring ? 0.7 : 0.0);
	float after = on_wave ? 0.85 : (on_rim ? 1.0 - wave : 0.0);
	ALPHA = ground ? (wave > 0.0 ? after : before) : 0.0;
}
