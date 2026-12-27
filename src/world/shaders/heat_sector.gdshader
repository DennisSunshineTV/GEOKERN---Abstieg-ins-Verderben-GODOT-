shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, shadows_disabled, depth_draw_never;
// Bodenfeld der Notkühlung: glühend heiß oder bereift. Wechsel blenden weich über.

uniform sampler2D noise_map : hint_default_white, filter_linear_mipmap, repeat_enable;
instance uniform float heat : hint_range(0.0, 1.0) = 0.0;
instance uniform float frost : hint_range(0.0, 1.0) = 0.0;
// Vorwarnung: Der Rand blinkt in der Farbe, die gleich kommt.
instance uniform float warning : hint_range(0.0, 1.0) = 0.0;

varying vec3 place;

void vertex() {
	place = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec4 broad = texture(noise_map, place.xz * 0.06 + vec2(TIME * 0.01, 0.0));
	vec4 fine = texture(noise_map, place.xz * 0.23 - vec2(0.0, TIME * 0.02));
	float veins = pow(1.0 - abs(broad.a * 2.0 - 1.0), 5.0);
	float rim = 1.0 - smoothstep(0.0, 0.05, min(min(UV.x, 1.0 - UV.x), min(UV.y, 1.0 - UV.y)));
	vec3 hot = mix(vec3(0.55, 0.05, 0.0), vec3(1.7, 0.62, 0.10), clamp(veins + fine.r * 0.35, 0.0, 1.0));
	float hot_alpha = heat * clamp(0.32 + veins * 0.7 + fine.r * 0.2, 0.0, 0.95);
	vec3 cold = mix(vec3(0.34, 0.60, 0.82), vec3(0.95, 1.05, 1.12), smoothstep(0.35, 0.75, fine.a * 0.6 + broad.r * 0.5));
	float cold_alpha = frost * clamp(0.28 + fine.a * 0.55, 0.0, 0.85);
	float blink = 0.5 + 0.5 * sin(TIME * 18.0);
	vec3 alarm = vec3(1.6, 0.34, 0.05);
	float alarm_alpha = warning * (rim * 0.9 + 0.16) * (0.35 + 0.65 * blink);
	float sum = max(hot_alpha + cold_alpha + alarm_alpha, 0.001);
	ALBEDO = (hot * hot_alpha + cold * cold_alpha + alarm * alarm_alpha) / sum;
	ALPHA = clamp(sum, 0.0, 0.95);
}
