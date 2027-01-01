shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;
// Bildschirme (LevelGeometry.screen). Eingeschaltet laufen Messwerte und Protokolle durch,
// ausgeschaltet (Alpha 0) bleibt dunkles Glas mit einem Riss.
// UV: im Bruchteil die halbe Lage auf dem Schirm, ganzzahlig die Nummer und das Seitenverhältnis * 10.

uniform float strength = 1.7;
// Seiten mit Überschrift und fünf Zeilen, gezeichnet von tools/textures/screen_atlas.gd.
uniform sampler2D pages : filter_linear_mipmap_anisotropic, repeat_disable;

const vec2 PAGES = vec2(4.0, 6.0);
const float LINES = 6.0;
// So viele Sekunden steht eine Seite.
const float PAGE_TIME = 16.0;
// Breite einer Zeile im Verhältnis zu ihrer Höhe.
const float LINE_SHAPE = 9.0;

void vertex() {
	if (!OUTPUT_IS_SRGB) {
		COLOR.rgb = mix(pow((COLOR.rgb + 0.055) / 1.055, vec3(2.4)), COLOR.rgb / 12.92,
				lessThan(COLOR.rgb, vec3(0.04045)));
	}
}

float hash(vec2 p) {
	vec3 q = fract(vec3(p.xyx) * 0.1031);
	q += dot(q, q.yzx + 33.33);
	return fract((q.x + q.y) * q.z);
}

float noise(float x, float row) {
	float f = fract(x);
	return mix(hash(vec2(floor(x), row)), hash(vec2(floor(x) + 1.0, row)), f * f * (3.0 - 2.0 * f));
}

float inside(vec2 p, vec2 low, vec2 high, vec2 px) {
	vec2 a = smoothstep(low - px, low + px, p) * (1.0 - smoothstep(high - px, high + px, p));
	return a.x * a.y;
}

// Die ersten Zeilen einer Seite. Sie werden nacheinander geschrieben und bleiben dann stehen.
float text_page(vec2 p, float row_height, float rows, float seed, vec2 dx, vec2 dy) {
	float clock = TIME / PAGE_TIME + hash(vec2(seed, 3.0)) * 0.2;
	float page = mod(seed + floor(clock) * 7.0, PAGES.x * PAGES.y);
	float since = fract(clock) * PAGE_TIME;
	vec2 q = p / vec2(row_height * LINE_SHAPE, row_height);
	if (q.x < 0.0 || q.x > 0.995 || q.y < 0.0 || q.y > rows) {
		return 0.0;
	}
	float row = floor(q.y);
	float written = (since - row * 0.6) / 0.6;
	vec2 scale = 1.0 / (PAGES * vec2(row_height * LINE_SHAPE, row_height * LINES));
	vec2 corner = vec2(mod(page, PAGES.x), floor(page / PAGES.x));
	float ink = textureGrad(pages, (corner + vec2(q.x, q.y / LINES)) / PAGES, dx * scale, dy * scale).r;
	ink *= step(q.x, written);
	// Schreibmarke, am Ende blinkt sie unter der letzten Zeile weiter
	float mark = step(written - 0.045, q.x) * step(q.x, written) * step(0.0, written) * step(abs(fract(q.y) - 0.5), 0.36);
	return max(ink, mark) * (1.0 - smoothstep(PAGE_TIME - 0.3, PAGE_TIME, since));
}

// Messkurve, die nach links durchläuft.
float graph(vec2 p, vec2 size, float seed, float px) {
	vec2 q = p / size;
	if (min(q.x, q.y) < 0.0 || max(q.x, q.y) > 1.0) {
		return 0.0;
	}
	float x = q.x * 9.0 + TIME * 1.6;
	float value = 0.5 + (noise(x, seed) - 0.5) * 0.7 + (noise(x * 4.0, seed + 5.0) - 0.5) * 0.28;
	float away = abs(1.0 - q.y - value) * size.y;
	float curve = 1.0 - smoothstep(0.010, 0.016 + px * 1.5, away);
	float fill = step(1.0 - q.y, value) * 0.16;
	vec2 grid = abs(fract(q * vec2(6.0, 4.0) + 0.5) - 0.5) * size / vec2(6.0, 4.0);
	float raster = (1.0 - smoothstep(0.002, 0.003 + px, min(grid.x, grid.y))) * 0.12;
	return max(curve, max(fill, raster));
}

float bars(vec2 p, vec2 size, float seed) {
	vec2 q = p / size;
	if (min(q.x, q.y) < 0.0 || max(q.x, q.y) > 1.0) {
		return 0.0;
	}
	float column = floor(q.x * 9.0);
	float value = 0.15 + 0.8 * noise(TIME * 1.3 + column * 3.7, column + seed);
	float block = step(0.2, fract((1.0 - q.y) * 10.0));
	float shape = step(0.12, fract(q.x * 9.0)) * step(fract(q.x * 9.0), 0.88) * block;
	return shape * mix(0.10, 0.85, step(floor((1.0 - q.y) * 10.0) / 10.0, value));
}

float radar(vec2 p, float radius, float seed, float px) {
	float r = length(p) / radius;
	if (r > 1.05) {
		return 0.0;
	}
	float soft = px / radius * 1.5;
	float rings = 1.0 - smoothstep(0.015, 0.02 + soft, abs(fract(r * 3.0 + 0.5) - 0.5) / 3.0);
	float turn = fract(atan(p.y, p.x) / TAU - TIME * 0.22);
	float sweep = pow(turn, 5.0) * step(r, 1.0);
	float light = max(rings * 0.35, sweep * 0.6);
	for (int k = 0; k < 3; k++) {
		float a = hash(vec2(float(k), seed)) * TAU;
		vec2 at = vec2(cos(a), sin(a)) * radius * (0.3 + 0.55 * hash(vec2(seed, float(k) + 4.0)));
		float since = fract(a / TAU - TIME * 0.22);
		light = max(light, (1.0 - smoothstep(0.05, 0.08 + soft, length(p - at) / radius)) * (0.15 + 0.85 * since));
	}
	return light;
}

float chart(vec2 p, vec2 size, float kind, float seed, float px) {
	if (kind < 0.5) {
		return graph(p, size, seed, px);
	} else if (kind < 1.5) {
		return bars(p, size, seed);
	}
	float radius = min(size.x, size.y) * 0.48;
	float light = radar(p - vec2(size.x - radius, size.y * 0.5), radius, seed, px);
	float left = size.x - radius * 2.0 - 0.05;
	return left > 0.2 ? light + graph(p, vec2(left, size.y), seed, px) : light;
}

float picture(vec2 p, float aspect, float seed, float px, vec2 dx, vec2 dy) {
	const float EDGE = 0.06;
	float width = aspect - EDGE * 2.0;
	float kind = mod(seed, 4.0);
	bool is_wide = aspect > 1.5;
	bool is_full = is_wide || kind > 2.5;
	float row_height = min(width / LINE_SHAPE, 0.135);
	vec2 q = p - vec2(EDGE, 0.06);
	// Überschrift auf hellem Balken, darunter Text und Messwerte
	float light = text_page(q, row_height, is_full ? 6.0 : 4.0, seed, dx, dy);
	light += inside(q, vec2(-0.02, 0.0), vec2(width + 0.02, row_height), vec2(px)) * 0.16;
	float below = row_height * 4.0 + 0.09;
	if (is_wide) {
		float left = row_height * LINE_SHAPE + 0.03;
		if (width - left > 0.2) {
			light += chart(q - vec2(left, row_height + 0.05), vec2(width - left, 0.60), mod(seed, 3.0), seed, px);
		}
	} else if (!is_full) {
		light += chart(q - vec2(0.0, below), vec2(width, 0.88 - below), kind, seed, px);
	}
	// Fortschritt am unteren Rand
	float progress = fract(TIME * (0.03 + 0.03 * hash(vec2(seed, 2.0))) + hash(vec2(seed, 1.0)));
	if (is_full) {
		light += inside(p, vec2(EDGE, 0.91), vec2(EDGE + width, 0.94), vec2(px)) * 0.2;
		light += inside(p, vec2(EDGE, 0.91), vec2(EDGE + width * progress, 0.94), vec2(px)) * 0.6;
	}
	return light;
}

// Einschlag mit gezackten Strahlen und Bruchstücken dazwischen. y = Helligkeit der Scherbe.
vec2 crack(vec2 p, float aspect, float seed, float px) {
	vec2 d = p - vec2(aspect * mix(0.28, 0.72, hash(vec2(seed, 11.0))), mix(0.3, 0.7, hash(vec2(seed, 12.0))));
	float r = length(d);
	const float RAYS = 9.0;
	float a = (atan(d.y, d.x) / TAU + 0.5) * RAYS;
	// Gerade Stücke mit Knicken, wie Glas bricht
	float bend = r * 6.0;
	a += (mix(hash(vec2(floor(bend), seed)), hash(vec2(floor(bend) + 1.0, seed)), fract(bend)) - 0.5) * 0.30;
	float k = mod(floor(a), RAYS);
	float at = 0.5 + (hash(vec2(k, seed + 20.0)) - 0.5) * 0.7;
	float away = abs(fract(a) - at) / RAYS * TAU * r;
	float reach = mix(0.35, 1.7, hash(vec2(k, seed + 30.0)));
	float width = mix(0.0035, 0.0008, clamp(r / reach, 0.0, 1.0));
	float line = (1.0 - smoothstep(width, width + px * 1.5, away)) * step(r, reach);
	// Querrisse verbinden die Strahlen
	float shard = mod(k + step(at, fract(a)), RAYS);
	for (int m = 0; m < 2; m++) {
		float f = float(m);
		float ring = (0.12 + 0.17 * f) * (0.75 + 0.5 * hash(vec2(shard, seed + 40.0 + f)));
		float across = fract(a - at) - 0.5;
		float chord = r * cos(across / RAYS * TAU) - ring - across * 0.12 * (hash(vec2(shard, seed + 50.0 + f)) - 0.5);
		line = max(line, (1.0 - smoothstep(0.001, 0.001 + px * 1.5, abs(chord)))
				* step(0.35 + 0.2 * f, hash(vec2(shard, seed + 60.0 + f))) * 0.7);
	}
	line = max(line, 1.0 - smoothstep(0.006, 0.018 + px, r));
	return vec2(line, hash(vec2(shard, seed + 70.0)));
}

void fragment() {
	vec2 uv = fract(UV) * 2.0;
	float seed = floor(UV.x);
	float aspect = floor(UV.y) * 0.1;
	vec2 p = vec2(uv.x * aspect, uv.y);
	// Aus der unveränderten UV, damit an ganzen Zahlen kein Sprung entsteht
	float px = max(length(vec2(dFdx(UV.y), dFdy(UV.y))) * 2.0, 0.0005);
	vec2 rim = min(p, vec2(aspect, 1.0) - p);
	float shade = smoothstep(0.0, 0.05, min(rim.x, rim.y));
	if (COLOR.a < 0.5) {
		vec2 broken = crack(p, aspect, seed, px);
		// Jede Scherbe spiegelt etwas anders
		float sheen = smoothstep(0.35, 0.0, abs(uv.x * 0.6 + uv.y - 0.75 - (broken.y - 0.5) * 0.5 - VIEW.x * 0.5));
		vec3 glass = vec3(0.016, 0.019, 0.022) + vec3(0.045, 0.050, 0.056) * (sheen + broken.y * 0.5);
		ALBEDO = glass * mix(0.5, 1.0, shade) + vec3(0.27, 0.29, 0.31) * broken.x;
	} else {
		float light = picture(p, aspect, seed, px, dFdx(UV) * 2.0 * vec2(aspect, 1.0), dFdy(UV) * 2.0 * vec2(aspect, 1.0));
		// Bildzeilen nur aus der Nähe, dazu ein heller Streifen, der langsam herabläuft
		float lines = mix(0.86 + 0.14 * sin(p.y * 380.0), 0.93, smoothstep(0.002, 0.006, px));
		float band = pow(fract(uv.y - TIME * 0.17 + seed * 0.37), 12.0) * 0.10;
		float glow = 0.13 + 0.06 * (1.0 - length(uv - 0.5)) + band;
		float unrest = 0.97 + 0.03 * sin(TIME * 13.0 + seed);
		ALBEDO = (COLOR.rgb * glow + mix(COLOR.rgb, vec3(1.0), 0.12) * light * 0.85)
				* lines * unrest * mix(0.35, 1.0, shade) * strength;
	}
}
