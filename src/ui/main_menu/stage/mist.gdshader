shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
// Dunstschleier zwischen den Ebenen der Höhle. Zieht langsam und gibt dem Bild Tiefe.

uniform sampler2D noise : repeat_enable, filter_linear;
uniform vec3 low : source_color = vec3(1.0, 0.36, 0.10);
uniform vec3 high : source_color = vec3(0.14, 0.42, 0.50);
uniform float amount = 0.2;
uniform float drift = 0.004;

void fragment() {
	float a = texture(noise, UV * vec2(0.9, 0.5) + vec2(TIME * drift, -TIME * drift * 0.4)).r;
	float b = texture(noise, UV * vec2(2.1, 1.3) + vec2(-TIME * drift * 1.6, 0.3)).r;
	float cloud = smoothstep(0.34, 0.80, a * 0.65 + b * 0.35);
	vec2 border = smoothstep(vec2(0.5), vec2(0.22), abs(UV - 0.5));
	ALBEDO = mix(high * 0.55, low, smoothstep(0.35, 0.95, UV.y)) * cloud * border.x * border.y * amount;
}
