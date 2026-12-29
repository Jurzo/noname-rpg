shader_type spatial;
render_mode unshaded;
// A crystal that shines by itself. Each side gets one of three flat colours, so
// that its shape stays clear without any light on it.

uniform vec3 dark : source_color = vec3(0.4, 0.2, 0.8);
uniform vec3 middle : source_color = vec3(0.7, 0.4, 1.0);
uniform vec3 bright : source_color = vec3(1.0, 0.8, 1.0);

varying vec3 world_normal;

void vertex() {
	world_normal = mat3(MODEL_MATRIX) * NORMAL;
}

void fragment() {
	float facing = dot(normalize(world_normal), normalize(vec3(-0.6, 0.7, 0.45)));
	ALBEDO = facing > 0.62 ? bright : (facing > 0.05 ? middle : dark);
}
