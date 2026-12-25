shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
// Lichtschächte, aufsteigender Dunst und Wasserfälle. Farbe je Vertex, Schwarz ist
// unsichtbar. Alpha steuert die Strömung: 0 = schnell abwärts, 0,5 = ruhig, 1 = aufwärts.

uniform sampler2D noise_map : hint_default_white, filter_linear_mipmap, repeat_enable;

// 1 = feine senkrechte Strähnen, für Wasserfälle.
uniform float streaks : hint_range(0.0, 1.0) = 0.0;

varying vec3 world_position;
varying vec3 world_normal;

void vertex() {
	if (!OUTPUT_IS_SRGB) {
		COLOR.rgb = mix(pow((COLOR.rgb + 0.055) / 1.055, vec3(2.4)), COLOR.rgb / 12.92,
				lessThan(COLOR.rgb, vec3(0.04045)));
	}
	world_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	world_normal = MODEL_NORMAL_MATRIX * NORMAL;
}

void fragment() {
	float flow = COLOR.a - 0.5;
	// Strähnen zählen quer zur Fläche, sonst verschwinden sie bei schräg stehenden Fällen.
	vec2 across = vec2(-world_normal.z, world_normal.x) / max(length(world_normal.xz), 0.001);
	float along = mix(world_position.x + world_position.z, dot(world_position.xz, across), streaks);
	vec2 p = vec2(along * 0.11, world_position.y * mix(0.014, 0.03, abs(flow) * 2.0));
	p.x *= mix(1.0, 5.0, streaks);
	float slow = texture(noise_map, p + vec2(TIME * 0.006, TIME * flow * 0.5)).r;
	float fine = texture(noise_map, p * vec2(3.1, 1.7) + vec2(0.3, TIME * flow * 0.9)).a;
	float density = smoothstep(0.1, 0.9, slow * 0.7 + fine * 0.3);
	density = mix(density, density * density * 2.2 - 0.35, streaks);
	// Beim Durchlaufen weich ausblenden, von der Seite betrachtet ebenso.
	float near = smoothstep(1.0, 7.0, -VERTEX.z);
	float facing = smoothstep(0.05, 0.45, abs(dot(normalize(NORMAL), VIEW)));
	float body = mix(0.45 + density * 0.75, 0.34 + max(density, 0.0) * 0.72, streaks);
	// Zwischen den Strähnen wird die Farbe satter, das trennt sie auch bei hellem Glühen.
	vec3 tone = pow(max(COLOR.rgb, vec3(0.0)), vec3(1.0 + 0.7 * streaks * (1.0 - clamp(density, 0.0, 1.0))));
	ALBEDO = tone * max(body, 0.04) * near * facing;
}
