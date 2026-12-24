shader_type canvas_item;
// Querschnitt der Erde mit fünf Schichten, passend zu den fünf Kapiteln.

uniform sampler2D noise : repeat_enable, filter_linear;
uniform vec2 rect_size = vec2(1920.0, 1080.0);
uniform vec2 center = vec2(0.71, 0.53);
uniform float radius : hint_range(0.1, 1.0) = 0.42;
// 0 = kein Kapitel, 1 bis 5 = hervorgehobene Schicht.
uniform float highlight = 0.0;

const vec3 SPACE = vec3(0.018, 0.024, 0.034);
const vec3 TURQUOISE = vec3(0.25, 0.84, 0.82);

vec3 layer_color(float index) {
	if (index < 1.5) return vec3(0.17, 0.30, 0.38);
	if (index < 2.5) return vec3(0.34, 0.33, 0.27);
	if (index < 3.5) return vec3(0.46, 0.28, 0.17);
	if (index < 4.5) return vec3(0.72, 0.34, 0.12);
	return vec3(0.94, 0.58, 0.16);
}

void fragment() {
	vec2 point = (UV - center) * vec2(rect_size.x / rect_size.y, 1.0) / radius;
	float dist = length(point);
	float coarse = texture(noise, point * 0.35 + TIME * 0.004).r;
	float fine = texture(noise, point * 1.1 - TIME * 0.007).r;
	float wobble = dist + (coarse - 0.5) * 0.05;

	float index = 1.0 + step(wobble, 0.915) + step(wobble, 0.756)
			+ step(wobble, 0.58) + step(wobble, 0.395);
	vec3 earth = layer_color(index) * mix(0.72, 1.18, fine);

	// Glutadern werden mit der Tiefe breiter und heller.
	float depth = 1.0 - clamp(dist, 0.0, 1.0);
	float vein = 1.0 - smoothstep(0.0, 0.015 + depth * 0.05, abs(fine - 0.5));
	earth += vec3(1.0, 0.42, 0.1) * vein * depth * 0.75;

	float pulse = 0.93 + 0.07 * sin(TIME * 1.3);
	float core = smoothstep(0.26, 0.16, wobble);
	earth = mix(earth, vec3(1.0, 0.89, 0.6) * mix(0.92, 1.08, coarse), core);
	earth += vec3(1.0, 0.5, 0.14) * exp(-dist * 4.2) * 0.55 * pulse;

	float selected = 1.0 - step(0.5, abs(index - highlight));
	earth *= mix(1.0, mix(0.55, 1.35, selected), step(0.5, highlight));

	float edge = fwidth(dist) * 1.5;
	float rim = 1.0 - smoothstep(0.0, 0.012, abs(dist - 0.994));
	earth = mix(earth, TURQUOISE, rim * 0.6);
	float halo = exp(-max(dist - 1.0, 0.0) * 9.0) * 0.16;
	vec3 space = SPACE + TURQUOISE * halo * (0.5 - 0.35 * point.y);
	COLOR = vec4(mix(earth, space, smoothstep(1.0 - edge, 1.0, dist)), 1.0);
}
