shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
// Funken an den Rädern. Der Instanzursprung ist die Quelle, INSTANCE_CUSTOM: drei
// Zufallswerte für die Richtung und einer für den Zeitversatz.

// Anteil des vollen Fahrtempos, 0 = keine Funken.
uniform float strength = 0.0;
uniform float speed = 26.0;

varying float shine;

void vertex() {
	vec4 own = INSTANCE_CUSTOM;
	float t = fract(TIME * (1.1 + own.x) + own.w);
	// Die Quellen sprühen in unregelmäßigen Schüben.
	float gust = step(0.45, fract(sin(floor(TIME * 1.7 + MODEL_MATRIX[3].z) * 12.9898) * 43758.5));
	vec3 velocity = vec3((own.x - 0.5) * 7.0, 5.0 + own.y * 6.5, speed * (0.35 + own.z * 0.5) * strength);
	float age = t * 0.75;
	vec3 at = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz + velocity * age + vec3(0.0, -9.0 * age * age, 0.0);
	vec3 way = normalize(velocity + vec3(0.0, -18.0 * age, 0.0));
	vec3 side = normalize(cross(way, CAMERA_POSITION_WORLD - at));
	vec3 world = at + way * VERTEX.y * 0.5 + side * VERTEX.x * 0.03;
	POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(world, 1.0);
	shine = (1.0 - t) * gust * step(0.05, strength);
}

void fragment() {
	ALBEDO = mix(vec3(1.0, 0.36, 0.06), vec3(1.0, 0.86, 0.55), shine) * shine * 2.8;
}
