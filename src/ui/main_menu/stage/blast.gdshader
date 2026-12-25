shader_type spatial;
render_mode unshaded, blend_premul_alpha, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
// Einschlag in der Ferne: Blitz, aufquellender Feuerball, dann Rauch, der sich auflöst.

uniform sampler2D noise_map : filter_linear_mipmap, repeat_enable;
uniform vec3 smoke_color : source_color = vec3(0.30, 0.24, 0.21);
uniform vec3 air : source_color = vec3(0.70, 0.50, 0.36);
instance uniform float age = 100.0;
instance uniform float shift = 0.0;

void vertex() {
	vec3 center = (MODELVIEW_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	float size = length(MODEL_MATRIX[0].xyz);
	float rise = (1.0 - exp(-age * 0.5)) * 0.22;
	vec3 view = center + vec3((UV.x - 0.5) * size, (0.5 - UV.y + rise) * size, 0.0);
	POSITION = age > 7.0 ? vec4(2.0, 2.0, 2.0, 1.0) : PROJECTION_MATRIX * vec4(view, 1.0);
}

void fragment() {
	vec2 p = UV - 0.5;
	float grow = 1.0 - exp(-age * 3.4);
	float radius = 0.10 + 0.24 * grow + age * 0.012;
	vec2 spin = p / max(radius, 0.01) * 0.16 + shift;
	float swirl = texture(noise_map, spin + vec2(0.0, age * 0.035)).r;
	float fine = texture(noise_map, spin * 2.6 - vec2(age * 0.02, 0.0) + swirl * 0.12).a;
	float body = swirl * 0.62 + fine * 0.38;
	float edge = length(p * vec2(1.0, 0.92)) / radius;
	float shape = smoothstep(1.0, 0.55, edge + (0.5 - body) * 1.15);
	// Das Feuer kühlt von außen nach innen ab.
	float heat = clamp((body * 1.7 - 0.15) * exp(-age * 1.15) * 2.1 - edge * 0.35, 0.0, 1.0);
	vec3 flame = mix(vec3(0.9, 0.16, 0.03), vec3(1.0, 0.62, 0.20), heat) * heat * 3.2 + vec3(1.0, 0.9, 0.7) * pow(heat, 4.0) * 2.0;
	float veil = shape * exp(-age * 0.42) * smoothstep(7.0, 4.0, age);
	vec3 smoke = mix(smoke_color * (0.55 + body * 0.9), air, 0.28 + 0.10 * age);
	float flash = exp(-age * 7.0) * exp(-dot(p, p) * 26.0) * 2.6;
	ALBEDO = smoke * veil + flame * shape + vec3(1.0, 0.78, 0.5) * flash;
	ALPHA = clamp(veil + heat * shape * 0.5, 0.0, 1.0);
}
