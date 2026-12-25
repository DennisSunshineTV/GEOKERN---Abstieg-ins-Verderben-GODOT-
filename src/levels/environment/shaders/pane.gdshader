shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
// Durchsichtiges Glas. Farbe und Deckkraft je Vertex. Ab Alpha 0,95 undurchsichtig,
// so werden Sprünge gezeichnet.

uniform sampler2D noise_map : hint_default_white, filter_linear_mipmap, repeat_enable;

varying vec3 world_position;

void vertex() {
	if (!OUTPUT_IS_SRGB) {
		COLOR.rgb = mix(pow((COLOR.rgb + 0.055) / 1.055, vec3(2.4)), COLOR.rgb / 12.92,
				lessThan(COLOR.rgb, vec3(0.04045)));
	}
	world_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	float facing = abs(dot(normalize(NORMAL), VIEW));
	// Von vorn klar, zum Rand hin dichter und heller, dazu eine schmale Glanzlinie
	float edge = pow(1.0 - facing, 2.4);
	float shine = smoothstep(0.86, 0.93, facing) * smoothstep(0.99, 0.94, facing);
	// Schräge Schlieren wie eine schwache Spiegelung
	float streak = texture(noise_map, vec2((world_position.x + world_position.z) * 0.05 + world_position.y * 0.06, 0.37)).r;
	float body = COLOR.a * (0.34 + edge * 1.9 + shine * 0.35 + smoothstep(0.5, 0.75, streak) * 0.25);
	ALBEDO = mix(COLOR.rgb, COLOR.rgb * 1.35 + 0.10, clamp(edge * 0.8 + shine * 0.5, 0.0, 1.0));
	ALPHA = clamp(COLOR.a > 0.95 ? 0.6 : body, 0.0, 0.9);
}
