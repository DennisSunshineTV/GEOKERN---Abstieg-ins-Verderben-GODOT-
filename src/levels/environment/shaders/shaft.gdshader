shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
// Lichtkegel, der durch eine Öffnung fällt. Die Fläche dreht sich um ihre Achse zur Kamera,
// deshalb sieht man von keiner Seite eine Kante. NORMAL ist die Achse (nach oben),
// UV.x der Abstand zur Achse in Metern, UV.y läuft von unten (0) nach oben (1).

uniform sampler2D noise_map : hint_default_white, filter_linear_mipmap, repeat_enable;

varying vec2 local;
varying float seed;

void vertex() {
	if (!OUTPUT_IS_SRGB) {
		COLOR.rgb = mix(pow((COLOR.rgb + 0.055) / 1.055, vec3(2.4)), COLOR.rgb / 12.92,
				lessThan(COLOR.rgb, vec3(0.04045)));
	}
	vec3 axis = normalize(NORMAL);
	vec3 to_camera = CAMERA_POSITION_WORLD - (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	vec3 side = cross(axis, to_camera);
	VERTEX += side / max(length(side), 0.001) * UV.x;
	local = vec2(sign(UV.x), UV.y);
	seed = COLOR.a * 17.0;
}

void fragment() {
	float x = local.x;
	float y = local.y;
	// Einzelne Strahlen laufen leicht auseinander, dazu zieht langsam Staub hindurch.
	float rays = texture(noise_map, vec2(x * 0.11 + seed + TIME * 0.0022, 0.13 + y * 0.015)).r;
	float thin = texture(noise_map, vec2(x * 0.34 + seed * 1.7 - TIME * 0.0031, 0.61 + y * 0.02)).a;
	float dust = texture(noise_map, vec2(x * 0.25 + seed + TIME * 0.004, y * 0.9 - TIME * 0.007)).r;
	float body = smoothstep(0.30, 0.72, rays) * 0.75 + smoothstep(0.42, 0.70, thin) * 0.35;
	body = mix(0.42, body, 0.72) * (0.65 + dust * 0.7);
	float edge = 1.0 - x * x;
	float ends = smoothstep(0.0, 0.42, y) * smoothstep(1.0, 0.80, y);
	float near = smoothstep(2.0, 16.0, -VERTEX.z);
	ALBEDO = COLOR.rgb * body * edge * edge * ends * near;
}
