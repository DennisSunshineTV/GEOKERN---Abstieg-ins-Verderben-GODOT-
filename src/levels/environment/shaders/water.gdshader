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
	float light = smoothstep(0.35, 0.75, deep * 0.7 + here * 0.25);
	float foam = smoothstep(0.88, 1.06, here) * 0.20 * far;
	ALBEDO = COLOR.rgb * 0.12 + foam;
	EMISSION = COLOR.rgb * (mix(0.62, 0.20, COLOR.a) + light * 0.62 + smoothstep(0.02, 0.10, slope.x + slope.y) * 0.18 * far);
	ROUGHNESS = 0.22;
	SPECULAR = 0.3;
}
