shader_type spatial;
// Weltraster ohne Textur: feine Linien je Meter, kräftige alle fünf Meter.

uniform vec3 base_color : source_color = vec3(0.16, 0.18, 0.21);
uniform vec3 line_color : source_color = vec3(0.25, 0.82, 0.8);
uniform float line_strength : hint_range(0.0, 1.0) = 0.35;

varying vec3 world_position;
varying vec3 world_normal;

void vertex() {
	world_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	world_normal = normalize(MODEL_NORMAL_MATRIX * NORMAL);
}

float grid(vec2 point, float cell, float width) {
	vec2 scaled = point / cell;
	vec2 pixel = max(fwidth(scaled), vec2(0.0001));
	vec2 distance_to_line = abs(fract(scaled - 0.5) - 0.5);
	vec2 line = 1.0 - smoothstep(vec2(width), vec2(width) + pixel * 1.5, distance_to_line);
	// Blendet Linien aus, die kleiner als ein Pixel würden, statt zu flimmern.
	line *= 1.0 - smoothstep(0.2, 0.6, pixel);
	return max(line.x, line.y);
}

void fragment() {
	vec3 axis = abs(world_normal);
	vec2 point = axis.y > 0.5 ? world_position.xz
			: (axis.x > axis.z ? world_position.zy : world_position.xy);
	float line = max(grid(point, 1.0, 0.01) * 0.4, grid(point, 5.0, 0.006));
	ALBEDO = mix(base_color, line_color, line * line_strength);
	ROUGHNESS = 0.85;
}
