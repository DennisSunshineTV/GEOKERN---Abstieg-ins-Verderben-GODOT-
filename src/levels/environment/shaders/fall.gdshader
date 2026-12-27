shader_type spatial;
render_mode unshaded, blend_premul_alpha, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
// Wasser- und Lavafälle. Farbe je Vertex, Schwarz ist unsichtbar. Alpha steuert die Strömung:
// 0 = schnell abwärts. Wasser legt sich als Licht über den Fels, Lava verdeckt ihn.

uniform sampler2D noise_map : hint_default_white, filter_linear_mipmap, repeat_enable;

varying vec3 world_position;
varying vec3 world_normal;
varying float heat;
varying float presence;

void vertex() {
	// Vor der Umrechnung bestimmen, damit beide Farbräume dasselbe Ergebnis liefern
	heat = smoothstep(0.25, 0.60, COLOR.r - COLOR.b);
	presence = clamp(max(COLOR.r, max(COLOR.g, COLOR.b)), 0.0, 1.0);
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
	float along = dot(world_position.xz, across);
	float near = smoothstep(1.0, 7.0, -VERTEX.z);
	float facing = smoothstep(0.05, 0.45, abs(dot(normalize(NORMAL), VIEW)));

	vec2 p = vec2(along * 0.55, world_position.y * 0.03);
	float slow = texture(noise_map, p + vec2(TIME * 0.006, TIME * flow * 0.5)).r;
	float fine = texture(noise_map, p * vec2(3.1, 1.7) + vec2(0.3, TIME * flow * 0.9)).a;
	float density = smoothstep(0.1, 0.9, slow * 0.7 + fine * 0.3);
	float strands = density * density * 2.2 - 0.35;
	// Zwischen den Strähnen wird die Farbe satter, das trennt sie auch bei hellem Glühen.
	vec3 tone = pow(max(COLOR.rgb, vec3(0.0)), vec3(1.0 + 0.7 * (1.0 - clamp(strands, 0.0, 1.0))));
	vec3 water = tone * max(0.34 + max(strands, 0.0) * 0.72, 0.04) * near * facing;

	// Lava fließt zäh: breite Bahnen, die sich winden, darauf treibt dunkle Kruste.
	vec2 q = vec2(along * 0.16, world_position.y * 0.035 + TIME * flow * 0.16);
	q.x += (texture(noise_map, q * vec2(0.6, 0.9)).r - 0.5) * 0.22;
	float bands = texture(noise_map, q).r;
	float crust = texture(noise_map, q * vec2(3.4, 2.1) + vec2(0.37, TIME * flow * 0.05)).r;
	float glow = smoothstep(0.22, 0.85, bands * 0.62 + crust * 0.38);
	vec3 lava = mix(vec3(0.16, 0.022, 0.006), vec3(0.92, 0.20, 0.020), smoothstep(0.05, 0.50, glow));
	lava = mix(lava, vec3(1.25, 0.62, 0.17), smoothstep(0.50, 0.95, glow));
	float cover = smoothstep(0.05, 0.75, presence + (glow - 0.5) * 0.5 * (1.0 - presence)) * near;

	ALBEDO = mix(water, lava * cover, heat);
	ALPHA = heat * cover;
}
