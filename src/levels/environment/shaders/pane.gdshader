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
	float edge = pow(1.0 - abs(dot(normalize(NORMAL), VIEW)), 2.0);
	// Schräge Schlieren wie eine schwache Spiegelung
	float streak = texture(noise_map, vec2((world_position.x + world_position.z) * 0.05 + world_position.y * 0.06, 0.37)).r;
	float body = COLOR.a * (0.55 + edge * 0.9 + smoothstep(0.5, 0.75, streak) * 0.35);
	ALBEDO = COLOR.rgb;
	ALPHA = clamp(COLOR.a > 0.95 ? 0.6 : body, 0.0, 0.9);
}
