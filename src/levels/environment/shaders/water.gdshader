shader_type spatial;
render_mode shadows_disabled;
// Bewegtes Wasser. Die Farbe je Vertex ist das Leuchten aus der Tiefe,
// Alpha 0 = seicht und gleichmäßig hell (Pfützen).

uniform sampler2D noise_map : hint_default_white, filter_linear_mipmap, repeat_enable;
uniform float wave_height = 0.55;

varying vec3 world_position;

void vertex() {
	if (!OUTPUT_IS_SRGB) {
		COLOR.rgb = mix(pow((COLOR.rgb + 0.055) / 1.055, vec3(2.4)), COLOR.rgb / 12.92,
				lessThan(COLOR.rgb, vec3(0.04045)));
	}
	world_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

float swell(vec2 p) {
	return texture(noise_map, p * 0.045 + TIME * vec2(0.010, 0.006)).r
			+ texture(noise_map, p * 0.13 - TIME * vec2(0.014, 0.019)).a * 0.4;
}

void fragment() {
	vec2 p = world_position.xz;
	float here = swell(p);
	vec2 slope = vec2(swell(p + vec2(0.35, 0.0)) - here, swell(p + vec2(0.0, 0.35)) - here);
	float far = smoothstep(90.0, 15.0, -VERTEX.z);
	vec3 normal = normalize(vec3(-slope.x, 0.35 / max(wave_height * far * 3.0, 0.05), -slope.y));
	NORMAL = normalize((VIEW_MATRIX * vec4(normal, 0.0)).xyz);

	float deep = texture(noise_map, p * 0.012 + here * 0.06).r;
	float light = smoothstep(0.38, 0.78, deep * 0.7 + here * 0.25);
	// Lichtnetze auf den Wellen, wie sie über einem hellen Grund entstehen
	float net_a = texture(noise_map, p * 0.085 + TIME * vec2(0.012, -0.008) + slope * 0.5).g;
	float net_b = texture(noise_map, p.yx * 0.071 - TIME * vec2(0.009, 0.011) - slope * 0.5).g;
	float net = smoothstep(0.80, 0.98, min(net_a, net_b) + 0.12) * far;
	float foam = smoothstep(0.90, 1.08, here) * 0.16 * far;
	// Von oben sieht man in die Tiefe, bei flachem Blick spiegelt sich die Umgebung.
	float fresnel = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);
	vec3 tone = mix(vec3(dot(COLOR.rgb, vec3(0.30, 0.59, 0.11))), COLOR.rgb, 0.72);
	ALBEDO = tone * 0.06 + foam;
	EMISSION = tone * (mix(0.46, 0.10, COLOR.a) + light * 0.40 + net * 0.34) * mix(1.0, 0.30, fresnel);
	ROUGHNESS = 0.12;
	SPECULAR = 0.5;
}
