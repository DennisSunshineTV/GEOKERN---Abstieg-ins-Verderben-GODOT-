shader_type canvas_item;
// Schriftzug GEOKERN aus Abstandsfeldern, in jeder Auflösung scharf. Das O ist der
// Erdkern: ein Ring, in dem es glüht. Einheit ist die Buchstabenhöhe, y zeigt nach unten.

uniform sampler2D noise_map : repeat_enable, filter_linear_mipmap;
/// Breite zu Höhe der Fläche und Rand um die Schrift, in Buchstabenhöhen.
uniform vec2 extent = vec2(6.9, 1.6);
uniform vec2 origin = vec2(0.05, 0.3);
/// Fährt beim Start von 0 auf 1.
uniform float reveal : hint_range(0.0, 1.0) = 1.0;

const float S = 0.215;
const float W = 0.76;
const float GAP = 0.155;
/// Ab hier gilt die Rauschkarte als Schramme. Der obere Rand ihrer Werte liegt bei 0,9.
const float CHIP_FROM = 0.86;
const float SCRATCH_FROM = 0.80;
const vec3 PAPER = vec3(0.955, 0.94, 0.905);
const vec3 HOT = vec3(1.0, 0.50, 0.14);

float rect(vec2 p, vec2 a, vec2 b) {
	vec2 d = abs(p - (a + b) * 0.5) - (b - a) * 0.5;
	return length(max(d, 0.0)) + min(max(d.x, d.y), 0.0);
}

/// Schräger Balken mit waagerechten Enden, von a (oben) nach b (unten).
float slant(vec2 p, vec2 a, vec2 b, float width) {
	float middle = mix(a.x, b.x, (p.y - a.y) / (b.y - a.y));
	float lean = (b.x - a.x) / (b.y - a.y);
	return max((abs(p.x - middle) - width * 0.5) / sqrt(1.0 + lean * lean), max(a.y - p.y, p.y - b.y));
}

/// Schneidet eine Ecke ab. n zeigt aus der Ecke heraus.
float cut(float d, vec2 p, vec2 corner, vec2 n, float size) {
	return max(d, dot(p - corner, n) * 0.7071 + size);
}

float letter_g(vec2 p) {
	float d = rect(p, vec2(0.0), vec2(W, 1.0));
	d = cut(d, p, vec2(0.0), vec2(-1.0), 0.13);
	d = cut(d, p, vec2(W, 1.0), vec2(1.0), 0.13);
	d = max(d, -rect(p, vec2(S, S), vec2(W - S, 1.0 - S)));
	d = max(d, -rect(p, vec2(W - S - 0.01, S), vec2(W + 0.1, 0.46)));
	return min(d, rect(p, vec2(0.40, 0.46), vec2(W, 0.46 + S * 0.86)));
}

float letter_e(vec2 p) {
	float d = rect(p, vec2(0.0), vec2(S, 1.0));
	d = min(d, rect(p, vec2(0.0), vec2(W * 0.94, S)));
	d = min(d, rect(p, vec2(0.0, 0.5 - S * 0.46), vec2(W * 0.80, 0.5 + S * 0.46)));
	d = min(d, rect(p, vec2(0.0, 1.0 - S), vec2(W * 0.94, 1.0)));
	return cut(d, p, vec2(W * 0.94, 1.0), vec2(1.0), 0.07);
}

float letter_o(vec2 p) {
	return abs(length(p - vec2(0.5)) - 0.5 + S * 0.44) - S * 0.44;
}

float letter_k(vec2 p) {
	float d = rect(p, vec2(0.0), vec2(S, 1.0));
	d = min(d, slant(p, vec2(W - 0.115, 0.0), vec2(S + 0.03, 0.62), 0.285));
	return min(d, max(slant(p, vec2(S - 0.02, 0.22), vec2(W - 0.10, 1.0), 0.285), 0.44 - p.y));
}

float letter_r(vec2 p) {
	float d = rect(p, vec2(0.0), vec2(W, 0.66));
	d = cut(d, p, vec2(W, 0.0), vec2(1.0, -1.0), 0.13);
	d = max(d, -rect(p, vec2(S, S), vec2(W - S, 0.66 - S * 0.92)));
	d = min(d, rect(p, vec2(0.0), vec2(S, 1.0)));
	return min(d, slant(p, vec2(0.40, 0.60), vec2(W - 0.115, 1.0), 0.265));
}

float letter_n(vec2 p) {
	float d = rect(p, vec2(0.0), vec2(S, 1.0));
	d = min(d, rect(p, vec2(W - S + 0.03, 0.0), vec2(W + 0.03, 1.0)));
	return min(d, slant(p, vec2(S * 0.66, 0.0), vec2(W + 0.03 - S * 0.66, 1.0), 0.29));
}

void fragment() {
	vec2 p = UV * extent - origin;
	float step_x = W + GAP;
	float d = letter_g(p);
	d = min(d, letter_e(p - vec2(step_x, 0.0)));
	vec2 core_at = vec2(step_x * 2.0 - 0.03, 0.0);
	d = min(d, letter_o(p - core_at));
	float x = core_at.x + 1.0 + GAP;
	d = min(d, letter_k(p - vec2(x, 0.0)));
	d = min(d, letter_e(p - vec2(x + step_x - 0.02, 0.0)));
	d = min(d, letter_r(p - vec2(x + step_x * 2.0 - 0.06, 0.0)));
	d = min(d, letter_n(p - vec2(x + step_x * 3.0 - 0.06, 0.0)));

	// Beim Start baut sich die Schrift vom Kern nach außen auf.
	float away = abs(p.x - core_at.x - 0.5);
	float shown = smoothstep(0.0, 0.5, reveal * 5.4 - away);
	float pixel = extent.y * fwidth(UV.y);
	float ink = clamp(0.5 - d / pixel, 0.0, 1.0);

	// Abgeschabte Farbe: feine Kratzer und ausgebrochene Kanten.
	float grain = texture(noise_map, p * vec2(0.55, 0.62)).r;
	float scratch = texture(noise_map, vec2(p.x * 0.9 + p.y * 0.75, p.y * 0.05 - p.x * 0.035)).r;
	float chips = smoothstep(CHIP_FROM, CHIP_FROM + 0.05, grain + smoothstep(-0.05, 0.0, d) * 0.10);
	float lines = smoothstep(SCRATCH_FROM, SCRATCH_FROM + 0.05, scratch) * 0.4;
	float worn = max(chips * 0.55, lines);
	vec3 color = PAPER * mix(1.0, 0.80, smoothstep(0.1, 1.0, p.y)) * (0.94 + 0.12 * grain);

	// Glut im Kern
	vec2 q = p - core_at - vec2(0.5);
	float r = length(q);
	float pulse = 0.88 + 0.12 * sin(TIME * 1.7) + 0.05 * sin(TIME * 5.3);
	float swirl = texture(noise_map, q * 0.8 + vec2(TIME * 0.02, -TIME * 0.013)).r;
	float ball = clamp((0.175 - r) / pixel + 0.5, 0.0, 1.0);
	float halo = exp(-max(r - 0.12, 0.0) * 7.0) * 0.85 * pulse;
	color += HOT * exp(-max(r - 0.3, 0.0) * 4.2) * 0.75 * pulse * step(0.0, 0.62 - r) + HOT * exp(-r * 1.7) * 0.22;
	float sweep = p.x + p.y * 0.35 - mod(TIME * 2.6, 26.0) + 1.0;
	color += vec3(1.0, 0.86, 0.66) * exp(-sweep * sweep * 24.0) * 0.4;

	float alpha = ink * (1.0 - worn) * shown;
	float shade = exp(-max(d, 0.0) * 7.0) * 0.36 * shown;
	vec3 fire = mix(HOT * 1.05, vec3(1.0, 0.90, 0.66), smoothstep(0.17, 0.03, r + (swirl - 0.5) * 0.16));
	float core_alpha = max(ball, halo * (1.0 - ink)) * smoothstep(0.0, 0.25, reveal);
	// Von hinten nach vorn: Schatten, Schrift, Kern
	float total = alpha + shade * (1.0 - alpha);
	vec3 mixed = color * alpha / max(total, 0.001);
	COLOR = vec4(mix(mixed, fire, core_alpha), max(total, core_alpha + total * (1.0 - core_alpha))) * vec4(1.0, 1.0, 1.0, COLOR.a);
}
