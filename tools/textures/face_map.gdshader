shader_type canvas_item;
render_mode unshaded, blend_disabled;
// Malt Tavens Haut nach docs/referenz/taven_rhyl.png: Hautton, Falten, Poren, Brauen und
// Bart aus einzelnen Haaren, Lippen und Narbe, dazu Augapfel und Haarsträhnen. Maße in
// Millimetern wie in TavenHeadForm: x zur Seite, y nach oben von den Augen aus.

/// Je Punkt der Textur (aus tools/bake_face.gd): x, y, Abstand zum Haaransatz, Bartdichte.
uniform sampler2D form_map : filter_linear, repeat_disable;
/// Offenheit (0 = tief in einer Falte), Wölbung (über 0 = erhaben), Brauendichte, z.
uniform sampler2D depth_map : filter_linear, repeat_disable;
/// Wuchsrichtung: Bart in xy, Brauen in zw.
uniform sampler2D way_map : filter_linear, repeat_disable;
/// 0 = Farbe und Rauheit, 1 = Neigung der Haut, 2 = Haarsträhnen, 3 = Augapfel.
uniform int map = 0;
/// Ausschnitt der Textur: Ecke und Größe.
uniform vec4 tile = vec4(0.0, 0.0, 1.0, 1.0);
/// Größe der Textur auf der Haut und Zeile am unteren Rand.
uniform vec2 extent = vec2(320.0, 262.0);
uniform float lowest = -110.0;
/// Freie Ecken für Ohr und Hals: Ort und Größe.
uniform vec4 ear_spot;
uniform vec4 neck_spot;

const vec3 SKIN = vec3(0.590, 0.408, 0.308);
const vec3 SKIN_RED = vec3(0.580, 0.330, 0.255);
const vec3 SKIN_LIGHT = vec3(0.685, 0.500, 0.390);
const vec3 SKIN_DEEP = vec3(0.290, 0.145, 0.102);

float hash(vec2 p) {
	vec3 q = fract(vec3(p.xyx) * 0.1031);
	q += dot(q, q.yzx + 33.33);
	return fract((q.x + q.y) * q.z);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y);
}

float fbm(vec2 p) {
	return noise(p) * 0.5 + noise(p * 2.1 + 7.3) * 0.27 + noise(p * 4.3 + 3.1) * 0.15 + noise(p * 8.7 + 1.7) * 0.08;
}

float bump(float value, float center, float width) {
	float o = (value - center) / width;
	return exp(-o * o);
}

float band(float value, float low, float high, float soft) {
	return smoothstep(low - soft, low + soft, value) * smoothstep(high + soft, high - soft, value);
}

/// Abstand zu einer Zelle: rund um Poren und Sommersprossen.
float cells(vec2 p) {
	vec2 i = floor(p);
	float best = 1.0;
	for (int y = -1; y <= 1; y++) {
		for (int x = -1; x <= 1; x++) {
			vec2 id = i + vec2(float(x), float(y));
			best = min(best, length(id + vec2(hash(id), hash(id + 17.3)) - p));
		}
	}
	return best;
}

vec2 to_uv(vec2 q) {
	return vec2(q.x / extent.x + 0.5, 1.0 - (q.y - lowest) / extent.y);
}

float lip_line(float side) {
	return -66.2 - 2.4 * smoothstep(12.0, 28.0, side);
}

// --- Haare ---------------------------------------------------------------------

/// Deckung und Ton der Haare an der Stelle q. kind: 0 Bart, 1 Braue, 2 Haaransatz.
vec2 strokes(vec2 q, int kind, float cell, float reach, float width, float seed) {
	vec2 result = vec2(0.0);
	float best = -1.0;
	vec2 base = floor(q / cell);
	for (int j = -4; j <= 4; j++) {
		for (int i = -4; i <= 4; i++) {
			vec2 id = base + vec2(float(i), float(j));
			vec2 key = id + seed * 17.0 + 300.0;
			vec2 root = (id + vec2(hash(key), hash(key + 31.7))) * cell;
			vec2 at = to_uv(root);
			vec4 s = textureLod(form_map, at, 0.0);
			float density;
			vec2 way;
			if (kind == 0) {
				density = s.w;
				way = textureLod(way_map, at, 0.0).xy;
			} else if (kind == 1) {
				density = textureLod(depth_map, at, 0.0).z;
				way = textureLod(way_map, at, 0.0).zw;
			} else {
				density = smoothstep(-4.0, 3.0, s.z);
				way = vec2(s.x * 0.014, 1.0 - 1.8 * smoothstep(46.0, 60.0, abs(s.x)));
			}
			if (density < 0.03 || hash(key + 5.1) > density) {
				continue;
			}
			way = normalize(way + 1e-5);
			// Büschel ziehen gemeinsam, einzelne Haare tanzen aus der Reihe.
			float bend = (noise(root * 0.22 + 9.0) - 0.5) * 0.9 + (hash(key + 9.2) - 0.5) * 0.7;
			way = mat2(vec2(cos(bend), sin(bend)), vec2(-sin(bend), cos(bend))) * way;
			float size = reach * mix(0.55, 1.10, hash(key + 2.9));
			vec2 off = q - root;
			float t = dot(off, way) / size;
			if (t < 0.0 || t > 1.0) {
				continue;
			}
			float curl = (hash(key + 12.4) - 0.5) * 0.34 * size;
			float d = abs(dot(off, vec2(-way.y, way.x)) - curl * t * t);
			float half_width = width * (1.0 - 0.75 * t);
			float cover = smoothstep(half_width * 1.5, half_width * 0.4, d);
			float order = hash(key + 7.7);
			if (cover > 0.05 && order > best) {
				best = order;
				result = vec2(max(cover, result.x * (1.0 - cover)), hash(key + 3.3));
			}
		}
	}
	return result;
}

// --- Haut ----------------------------------------------------------------------

/// Falten in Millimetern Tiefe, ohne Poren.
float wrinkles(vec4 s, vec4 f) {
	float side = abs(s.x);
	float y = s.y;
	float front = smoothstep(20.0, 45.0, f.w);
	float depth = 0.0;
	// Stirnfalten, unregelmäßig unterbrochen
	for (int k = 0; k < 3; k++) {
		float line = 31.0 + float(k) * 8.5 + (noise(vec2(s.x * 0.07, float(k) * 7.0)) - 0.5) * 4.0 - 2.5 * smoothstep(0.0, 40.0, side);
		depth += 0.34 * bump(y, line, 0.9) * smoothstep(42.0, 16.0, side) * smoothstep(0.22, 0.62, noise(vec2(s.x * 0.085, float(k) * 5.0 + 3.0)));
	}
	// Zornesfalten
	float crease = (s.x > 0.0 ? 4.6 : 5.6) + (y - 15.0) * 0.14;
	depth += 0.75 * bump(side, crease, 1.0) * bump(y, 15.0, 6.0);
	// Krähenfüße, Falte unter dem Auge
	for (int k = 0; k < 3; k++) {
		float ray = float(k) - 1.0;
		float line = -1.0 + ray * 3.6 + (side - 48.0) * ray * 0.34;
		depth += 0.30 * bump(y, line, 0.75) * band(side, 49.5, 58.0, 2.5);
	}
	float bag = -8.6 + 0.018 * pow(side - 30.0, 2.0);
	depth += 0.34 * bump(y, bag, 1.0) * band(side, 18.0, 41.0, 4.0);
	return depth * front;
}

float pores(vec2 q, float bare) {
	float fine = smoothstep(0.42, 0.10, cells(q * 1.35));
	float mid = smoothstep(0.36, 0.08, cells(q * 0.72 + 40.0));
	return (0.030 * fine + 0.030 * mid) * bare + 0.05 * (noise(q * 2.2) - 0.5) + 0.12 * (noise(q * 0.42) - 0.5);
}

vec3 plain_skin(vec2 q) {
	vec3 color = SKIN * (0.94 + 0.12 * fbm(q * 0.16));
	return mix(color, SKIN_RED, 0.30 * smoothstep(0.45, 0.75, fbm(q * 0.35 + 4.0)));
}

/// Narbe von der Stirn außen hinab zur linken Braue: Kern und Rand.
vec2 scar(vec2 q, vec4 s) {
	vec2 from = vec2(-43.5, 48.0);
	vec2 along = vec2(-27.0, 17.5) - from;
	vec2 to_point = s.xy - from;
	float t = clamp(dot(to_point, along) / dot(along, along), 0.0, 1.0);
	float away = length(to_point - along * t) + (noise(q * 0.45) - 0.5) * 0.55;
	float wide = 0.58 * (0.35 + 0.65 * sin(PI * clamp(t * 0.85 + 0.12, 0.0, 1.0)));
	return vec2(smoothstep(wide * 1.35, wide * 0.45, away), smoothstep(wide * 3.4, wide * 1.3, away));
}

vec4 paint(vec2 q) {
	vec2 at = to_uv(q);
	vec4 s = texture(form_map, at);
	vec4 f = texture(depth_map, at);
	float x = s.x;
	float y = s.y;
	float side = abs(x);
	float front = smoothstep(20.0, 45.0, f.w);
	float line = lip_line(side);
	float bare = 1.0 - s.w;

	vec3 color = plain_skin(q);
	// Gut durchblutet: Wangen, Nase, Lidränder. Gelblich hell: Stirn, Nasenrücken, Jochbein.
	float red = 0.42 * bump(side, 42.0, 17.0) * bump(y, -28.0, 14.0) + 0.60 * bump(x, 0.0, 15.0) * bump(y, -37.0, 9.0);
	red += 0.40 * bump(side, 31.0, 16.0) * bump(y, -4.0, 8.0) + 0.25 * bump(y, 14.0, 5.0) * bump(x, 0.0, 9.0);
	color = mix(color, SKIN_RED, clamp(red, 0.0, 0.75) * front);
	float light = 0.42 * bump(x, 0.0, 30.0) * bump(y, 38.0, 16.0) + 0.40 * bump(side, 45.0, 10.0) * bump(y, -15.0, 6.0);
	light += 0.45 * bump(x, 0.0, 3.6) * band(y, -30.0, 6.0, 5.0) + 0.45 * bump(x, 0.0, 4.5) * bump(y, -36.0, 4.0);
	color = mix(color, SKIN_LIGHT, clamp(light, 0.0, 0.6) * front);
	// Flecken und Sommersprossen
	color *= 0.955 + 0.09 * fbm(q * 0.055 + 3.0);
	color *= 1.0 - 0.07 * smoothstep(0.24, 0.10, cells(q * 0.30 + 11.0)) * smoothstep(0.45, 0.7, noise(q * 0.08)) * bare;

	// Schattierung aus der Form: In Falten scheint das Blut dunkel durch.
	float open = clamp(f.x, 0.0, 1.0);
	color = mix(SKIN_DEEP, color, mix(1.0, smoothstep(0.10, 0.88, open), 0.92));
	color *= 1.0 + 0.16 * clamp(f.y, -1.0, 1.0);
	// Müde Schatten in den Augenhöhlen
	float socket = 0.40 * bump(side, 31.0, 17.0) * bump(y, 6.5, 4.5) + 0.34 * bump(side, 15.0, 5.0) * bump(y, 2.0, 7.0);
	socket += 0.20 * bump(side, 29.0, 11.0) * bump(y, -10.0, 3.2);
	color = mix(color, vec3(0.300, 0.160, 0.125), clamp(socket, 0.0, 0.7) * front);
	float folds = wrinkles(s, f);
	color = mix(color, SKIN_DEEP, clamp(folds * 1.05, 0.0, 0.85));
	color *= 1.0 - 0.9 * max(pores(q, bare), 0.0);
	// Nasenlöcher
	color = mix(color, vec3(0.045, 0.020, 0.016), 0.92 * smoothstep(1.15, 0.45, length(vec2(side - 7.6 - (y + 46.0) * 0.4, y + 46.2) / vec2(4.6, 2.3))) * front);

	float rough = 0.58 + 0.10 * (fbm(q * 0.3) - 0.5);
	rough -= 0.07 * front * (bump(x, 0.0, 20.0) * band(y, -44.0, 55.0, 6.0) + 0.6 * bump(side, 45.0, 12.0) * bump(y, -16.0, 9.0));

	// Bartschatten unter der Haut
	float beard = s.w * (0.92 + 0.35 * (fbm(q * 0.24) - 0.5));
	color = mix(color, vec3(0.235, 0.172, 0.138), clamp(beard * 0.76, 0.0, 0.76));
	rough = mix(rough, 0.78, s.w);

	// Lippen: oben schmal und dunkel, unten voller
	float upper_edge = line + 5.0 - 1.2 * bump(x, 0.0, 2.4) - 4.6 * smoothstep(7.0, 27.5, side);
	float lower_edge = line - 8.6 + 7.7 * smoothstep(5.0, 27.0, side);
	float lips = smoothstep(28.5, 24.5, side) * smoothstep(lower_edge - 1.2, lower_edge + 1.4, y) * smoothstep(upper_edge + 0.8, upper_edge - 1.0, y) * front;
	vec3 lip_color = y > line ? vec3(0.360, 0.200, 0.162) : vec3(0.490, 0.305, 0.250);
	lip_color *= 0.90 + 0.18 * noise(vec2(q.x * 1.3, q.y * 0.22)) + 0.10 * noise(q * 0.6);
	lip_color = mix(lip_color, vec3(0.68, 0.46, 0.38), 0.28 * bump(y, line - 4.6, 2.0) * bump(x, 0.0, 14.0));
	lip_color *= mix(0.55, 1.0, smoothstep(0.15, 0.75, open));
	color = mix(color, lip_color, lips * 0.88);
	rough = mix(rough, 0.42, lips);
	color = mix(color, vec3(0.075, 0.030, 0.024), 0.92 * smoothstep(30.0, 26.0, side) * bump(y, line - 0.1, 1.05) * front);

	vec2 cut = scar(q, s) * front;
	color = mix(color, vec3(0.79, 0.56, 0.47), 0.40 * cut.y);
	color = mix(color, vec3(0.400, 0.150, 0.115), 0.82 * cut.x);
	// Leberfleck auf der linken Wange
	color = mix(color, vec3(0.24, 0.13, 0.10), 0.75 * smoothstep(1.2, 0.5, length(s.xy - vec2(-44.0, -25.0))) * front);

	// Kopfhaut am Haaransatz
	color = mix(color, vec3(0.135, 0.096, 0.074), 0.90 * smoothstep(-2.0, 6.0, s.z));

	for (int layer = 0; layer < 4; layer++) {
		float up = float(layer) / 3.0;
		vec2 hair = strokes(q, 0, 1.25, 5.2, 0.20, float(layer));
		vec3 tone = mix(vec3(0.100, 0.072, 0.058), vec3(0.440, 0.335, 0.258), pow(hair.y, 1.7) * (0.45 + 0.45 * up));
		color = mix(color, tone, hair.x * 0.90);
	}
	color = mix(color, vec3(0.235, 0.165, 0.130), f.z * 0.66);
	for (int layer = 0; layer < 4; layer++) {
		vec2 hair = strokes(q, 1, 1.05, 6.6, 0.21, 20.0 + float(layer));
		color = mix(color, mix(vec3(0.115, 0.080, 0.063), vec3(0.370, 0.265, 0.200), hair.y * hair.y), hair.x * 0.92);
	}
	for (int layer = 0; layer < 2; layer++) {
		vec2 hair = strokes(q, 2, 1.30, 7.0, 0.22, 40.0 + float(layer));
		color = mix(color, mix(vec3(0.085, 0.060, 0.047), vec3(0.260, 0.185, 0.135), hair.y), hair.x * 0.92);
	}
	// Narbe trennt die Braue.
	color = mix(color, vec3(0.500, 0.290, 0.225), cut.x * f.z * 0.8);
	rough = mix(rough, 0.72, f.z);
	return vec4(color, rough);
}

/// Ohr und Hals: schlichte Haut, der Hals oben mit Stoppeln.
vec4 paint_spot(vec2 uv, vec2 q) {
	vec3 color = plain_skin(q);
	if (uv.x < 0.5) {
		color = mix(color, SKIN_RED, 0.55);
		return vec4(color * (1.0 - 0.6 * max(pores(q, 1.0), 0.0)), 0.50);
	}
	float down = (uv.y - neck_spot.y) / neck_spot.w;
	float stubble = smoothstep(0.62, 0.10, down);
	color = mix(color, vec3(0.265, 0.190, 0.150), 0.72 * stubble * (0.8 + 0.4 * fbm(q * 0.3)));
	float dots = smoothstep(0.40, 0.12, cells(q * 1.1)) * smoothstep(0.95, 0.35, down + 0.5 * hash(floor(q * 1.1)));
	color = mix(color, vec3(0.17, 0.12, 0.095), 0.65 * dots);
	return vec4(color * (1.0 - 0.7 * max(pores(q, 1.0), 0.0)), 0.60);
}

/// Höhe der feinen Hautstruktur in Millimetern.
float height_at(vec2 q) {
	vec2 at = to_uv(q);
	vec4 s = texture(form_map, at);
	vec4 f = texture(depth_map, at);
	float h = -wrinkles(s, f) * 0.8 - pores(q, 1.0 - 0.6 * s.w) * 1.2;
	h -= 0.22 * scar(q, s).x * smoothstep(20.0, 45.0, f.w);
	float side = abs(s.x);
	float lips = smoothstep(28.0, 24.0, side) * band(s.y, lip_line(side) - 8.0, lip_line(side) + 4.5, 1.0);
	h += lips * 0.10 * (noise(vec2(q.x * 1.3, q.y * 0.22)) - 0.5);
	h += strokes(q, 0, 1.25, 5.2, 0.24, 1.0).x * 0.16 + strokes(q, 0, 1.25, 5.2, 0.24, 3.0).x * 0.22;
	h += strokes(q, 1, 1.05, 6.6, 0.25, 22.0).x * 0.24;
	return h;
}

// --- Haarsträhnen der Frisur ----------------------------------------------------

/// Acht Felder nebeneinander: sechs Büschel, die zur Spitze zusammenlaufen, danach zwei mit
/// einzelnen Härchen. v läuft vom Ansatz (0) zur Spitze (1). Rot = Helligkeit, Alpha = Deckung.
vec4 strands(vec2 uv) {
	float field = floor(uv.x * 8.0);
	float u = fract(uv.x * 8.0) * 2.0 - 1.0;
	float v = uv.y;
	bool is_tuft = field < 5.5;
	int count = is_tuft ? 74 : 15;
	float cover = 0.0;
	float tone = 0.16;
	for (int k = 0; k < count; k++) {
		vec2 key = vec2(float(k) * 1.37 + 3.0, 11.0 + field * 7.0);
		float place = hash(key) * 2.0 - 1.0;
		// Auch der Ansatz ist ausgefranst, sonst zeigt jedes Band eine gerade Kante.
		float start = 0.16 * hash(key + 8.0) + 0.05 * abs(place);
		place = is_tuft ? place * (0.45 + 0.42 * abs(place)) : place * 0.9;
		float end = mix(is_tuft ? 0.62 : 0.55, 1.0, pow(hash(key + 4.0), 0.6)) - 0.22 * abs(place);
		float middle = is_tuft ? place * mix(1.0, 0.30, smoothstep(0.15, 1.0, v)) : place + (hash(key + 2.0) - 0.5) * 0.35 * v * v;
		middle += (hash(key + 2.0) - 0.5) * 0.42 * v * v + sin(v * 5.0 + hash(key + 6.0) * 6.3) * 0.05 * v;
		float width = mix(0.022, 0.060, hash(key + 1.0)) * (is_tuft ? 1.0 : 1.3) * (1.0 - 0.85 * smoothstep(end - 0.45, end, v));
		float d = abs(u - middle) / width;
		if (d < 1.0 && v > start && v < end) {
			float light = mix(0.12, 1.0, pow(hash(key + 3.0), 1.2)) * (1.0 - 0.45 * d * d);
			light *= 0.80 + 0.35 * noise(vec2(v * 7.0, float(k)));
			float edge = smoothstep(1.0, 0.55, d);
			tone = mix(tone, light, edge);
			cover = max(cover, edge);
		}
	}
	if (is_tuft) {
		cover = max(cover, smoothstep(0.55, 0.35, abs(u) + 1.05 * abs(v - 0.24)));
	}
	return vec4(vec3(tone * mix(0.70, 1.05, smoothstep(0.0, 0.45, v))), cover);
}

// --- Auge ----------------------------------------------------------------------

/// Augapfel von vorn, p von -1 bis 1 über den ganzen Durchmesser.
vec4 eyeball(vec2 p) {
	float r = length(p);
	float turn = atan(p.y, p.x);
	vec3 white = mix(vec3(0.560, 0.510, 0.470), vec3(0.440, 0.270, 0.225), smoothstep(0.55, 1.0, r));
	float vein = abs(noise(vec2(turn * 5.0, r * 5.0)) - 0.5) + 0.35 * abs(noise(vec2(turn * 14.0 + 5.0, r * 11.0)) - 0.5);
	white = mix(white, vec3(0.520, 0.160, 0.130), 0.45 * smoothstep(0.07, 0.0, vein) * smoothstep(0.50, 0.85, r));
	// Regenbogenhaut: Fasern um die Pupille, dunkler Rand
	const float IRIS = 0.470;
	float t = r / IRIS;
	float fiber = noise(vec2(turn * 13.0, t * 2.2)) * 0.6 + noise(vec2(turn * 31.0 + 7.0, t * 4.0)) * 0.4;
	vec3 iris = mix(vec3(0.135, 0.073, 0.042), vec3(0.345, 0.215, 0.128), fiber);
	iris = mix(iris, vec3(0.370, 0.225, 0.120), 0.40 * bump(t, 0.52, 0.13) * (0.5 + fiber));
	// Das Licht sammelt sich gegenüber seiner Quelle.
	iris *= 0.62 + 0.75 * smoothstep(-0.5, 0.9, p.y / IRIS);
	iris *= mix(1.0, 0.16, smoothstep(0.76, 1.0, t));
	vec3 color = mix(iris, white, smoothstep(0.94, 1.10, t));
	color = mix(vec3(0.012, 0.009, 0.008), color, smoothstep(0.33, 0.40, t + 0.03 * (fiber - 0.5)));
	return vec4(color, 1.0);
}

void fragment() {
	vec2 uv = tile.xy + UV * tile.zw;
	vec2 q = vec2((uv.x - 0.5) * extent.x, lowest + (1.0 - uv.y) * extent.y);
	bool is_spot = uv.y < ear_spot.y + ear_spot.w + 0.004 && (uv.x < ear_spot.x + ear_spot.z + 0.004 || uv.x > neck_spot.x - 0.004);
	if (map == 2) {
		COLOR = strands(uv);
	} else if (map == 3) {
		COLOR = eyeball(uv * 2.0 - 1.0);
	} else if (map == 0) {
		COLOR = is_spot ? paint_spot(uv, q) : paint(q);
	} else if (is_spot) {
		vec2 e = vec2(0.17, 0.0);
		vec2 slope = -vec2(pores(q + e, 1.0) - pores(q - e, 1.0), pores(q + e.yx, 1.0) - pores(q - e.yx, 1.0)) * 1.2 / (2.0 * e.x);
		COLOR = vec4(slope * 0.5 + 0.5, 0.0, 1.0);
	} else {
		vec2 e = vec2(0.17, 0.0);
		vec2 slope = vec2(height_at(q + e) - height_at(q - e), height_at(q + e.yx) - height_at(q - e.yx)) / (2.0 * e.x);
		vec4 s = texture(form_map, to_uv(q));
		// Blau: Behaarung. Dort glänzt keine Haut.
		float hairy = max(max(s.w, texture(depth_map, to_uv(q)).z), smoothstep(-1.0, 4.0, s.z));
		// Alpha: wie frei die Stelle liegt, für das Licht aus der Umgebung.
		COLOR = vec4(clamp(slope * 0.5 + 0.5, 0.0, 1.0), hairy, clamp(texture(depth_map, to_uv(q)).x, 0.0, 1.0));
	}
}
