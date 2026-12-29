// Smooth random patches. Whole numbers go in, because the usual trick with a sine
// rounds differently from cell to cell and leaves straight seams.

float random(ivec2 at) {
	uint mixed = uint(at.x) * 374761393u + uint(at.y) * 668265263u;
	mixed = (mixed ^ (mixed >> 13u)) * 1274126177u;
	return float((mixed ^ (mixed >> 16u)) & 65535u) / 65535.0;
}

float noise(vec2 at) {
	ivec2 i = ivec2(floor(at));
	vec2 f = smoothstep(0.0, 1.0, fract(at));
	return mix(
		mix(random(i), random(i + ivec2(1, 0)), f.x),
		mix(random(i + ivec2(0, 1)), random(i + ivec2(1, 1)), f.x), f.y);
}
