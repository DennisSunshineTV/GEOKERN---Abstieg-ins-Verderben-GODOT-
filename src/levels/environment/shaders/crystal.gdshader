shader_type spatial;
render_mode unshaded, shadows_disabled;
// Leuchtende Kristalle. Farbe je Vertex, Alpha = Höhe im Kristall (1 = Spitze).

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
	float facing = clamp(dot(normalize(NORMAL), VIEW), 0.0, 1.0);
	// Der Blick ins Innere verschiebt das Muster und täuscht so Tiefe vor.
	vec3 inside = world_position - (INV_VIEW_MATRIX * vec4(VIEW, 0.0)).xyz * 0.7;
	float veins = texture(noise_map, vec2(inside.x + inside.z, inside.y * 0.55) * 0.17).r;
	float fine = texture(noise_map, vec2(inside.x - inside.z, inside.y * 0.8) * 0.42).a;
	float inner = mix(0.42, smoothstep(0.25, 0.80, veins * 0.75 + fine * 0.25), 0.45);
	float rim = pow(1.0 - facing, 3.0);
	// Jede Facette fängt das Licht anders.
	vec3 outward = normalize((INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz);
	float facet = 0.78 + 0.46 * dot(outward, normalize(vec3(0.5, 0.7, 0.3)));
	// Glanz wie auf geschliffenem Glas: ein heller Himmelsstreifen, der mit dem Blick wandert.
	vec3 mirrored = reflect(-(INV_VIEW_MATRIX * vec4(VIEW, 0.0)).xyz, outward);
	float sheen = smoothstep(0.30, 0.42, mirrored.y) * (1.0 - smoothstep(0.55, 0.80, mirrored.y));
	float glow = (0.34 + inner * 0.95 + rim * 0.7) * facet * mix(1.25, 0.85, COLOR.a);
	ALBEDO = COLOR.rgb * glow + vec3(1.0) * (inner * inner * 0.14 + rim * 0.22 + sheen * 0.10) * facet;
}
