shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, shadows_disabled, fog_disabled, depth_draw_never;
// Stromführende oder glühende Bodenfläche. Leuchtende Fugen, darüber wandernde Blitze.

instance uniform vec4 tint : source_color = vec4(1.0, 0.72, 0.2, 1.0);
// 0 = aus, 0,5 = Warnung, 1 = geladen.
instance uniform float power : hint_range(0.0, 1.0) = 0.0;
// Breite und Länge in Metern.
instance uniform vec2 size = vec2(4.0, 4.0);

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = smoothstep(0.0, 1.0, fract(p));
	vec4 h = fract(sin(vec4(dot(i, vec2(127.1, 311.7)), dot(i + vec2(1, 0), vec2(127.1, 311.7)),
			dot(i + vec2(0, 1), vec2(127.1, 311.7)), dot(i + vec2(1, 1), vec2(127.1, 311.7)))) * 43758.5453);
	return mix(mix(h.x, h.y, f.x), mix(h.z, h.w, f.x), f.y);
}

void fragment() {
	vec2 p = UV * size;
	vec2 border = min(p, size - p);
	float frame = 1.0 - smoothstep(0.04, 0.14, min(border.x, border.y));
	vec2 cell = abs(fract(p) - 0.5);
	float seam = smoothstep(0.455, 0.5, max(cell.x, cell.y));
	float on = smoothstep(0.55, 1.0, power);
	float warn = smoothstep(0.05, 0.5, power) * (1.0 - on);
	// Zwei gegeneinander laufende Wolken, deren Nahtlinie wie ein Blitz aussieht
	float a = noise(p * 1.4 + vec2(TIME * 2.6, -TIME * 1.9)) - noise(p * 1.7 - vec2(TIME * 2.2, TIME * 2.8));
	float bolt = exp(-abs(a) * 26.0);
	float blink = 0.5 + 0.5 * sin(TIME * 26.0);
	float light = frame * (0.10 + warn * 0.8 * blink + on * 1.3) + seam * (0.03 + warn * 0.3 * blink + on * 0.45)
			+ on * (bolt * 1.5 + 0.10);
	ALBEDO = tint.rgb * light;
}
