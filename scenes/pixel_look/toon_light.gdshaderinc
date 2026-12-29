// Light in three clear steps. Include this in every material in the world, so
// that they share one look. `toon.gdshader` is the plain one.

// How squarely light must hit a surface for the middle and the brightest step.
const float HALF_LIT_FROM = 0.3;
const float FULLY_LIT_FROM = 0.6;

void light() {
	float amount = clamp(dot(NORMAL, LIGHT), 0.0, 1.0) * ATTENUATION;
	float level = 0.5 * step(HALF_LIT_FROM, amount) + 0.5 * step(FULLY_LIT_FROM, amount);
	DIFFUSE_LIGHT += level * LIGHT_COLOR / PI;
}
