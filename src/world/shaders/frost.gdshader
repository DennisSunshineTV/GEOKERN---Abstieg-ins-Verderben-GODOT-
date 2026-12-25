shader_type spatial;
render_mode cull_disabled, depth_draw_never, shadows_disabled;
// Gefrorener Boden. Wächst beim Entstehen von innen nach außen und reißt am Ende auf.

uniform sampler2D noise_map : hint_default_white, filter_linear_mipmap, repeat_enable;
// 0 = unsichtbar, 1 = fest gefroren.
instance uniform float frozen : hint_range(0.0, 1.0) = 0.0;
// Ankündigung, blinkt.
instance uniform float warning : hint_range(0.0, 1.0) = 0.0;

varying vec3 world;

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	float coarse = texture(noise_map, world.xz * 0.09).r;
	float fine = texture(noise_map, world.xz * 0.37 + 0.4).r;
	// UV.x läuft von innen nach außen, UV.y entlang des Rands
	float edge = min(1.0 - UV.x, min(UV.y, 1.0 - UV.y) * 4.0);
	float cover = smoothstep(0.0, 0.12, frozen * 1.25 - UV.x * 0.9 - (coarse - 0.5) * 0.5) * step(0.001, frozen);
	float crack = 1.0 - smoothstep(0.0, 0.035, abs(fine - coarse));
	float blink = 0.55 + 0.45 * sin(TIME * 16.0);
	float rim = 1.0 - smoothstep(0.02, 0.07, edge);
	ALBEDO = mix(vec3(0.30, 0.55, 0.74), vec3(0.86, 0.95, 1.0), clamp(fine * 0.7 + crack * 0.6, 0.0, 1.0));
	ROUGHNESS = mix(0.10, 0.55, fine);
	METALLIC = 0.1;
	EMISSION = vec3(0.25, 0.70, 1.0) * (cover * (0.12 + crack * 0.35) + warning * blink * (0.22 + rim * 1.6));
	ALPHA = clamp(max(cover * (0.72 + crack * 0.2), warning * blink * (0.14 + rim * 0.7)), 0.0, 0.94);
}
