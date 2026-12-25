shader_type canvas_item;
render_mode blend_disabled, unshaded;
// Berechnet alle Oberflächentexturen. Jede Oberfläche besteht aus einer Höhe und
// daraus abgeleiteter Farbe, Rauheit und Normale. Alles ist nahtlos kachelbar.

uniform int kind; // siehe KINDS in bake_textures.gd
uniform int map; // 0 Farbe + Höhe, 1 Normale, 2 AO/Rauheit/Metall
uniform float size = 1024.0;
uniform float meters = 4.0;

float hash(vec2 p) {
	vec3 q = fract(vec3(p.xyx) * 0.1031);
	q += dot(q, q.yzx + 33.33);
	return fract((q.x + q.y) * q.z);
}

vec2 hash2(vec2 p) {
	return vec2(hash(p), hash(p + 71.7));
}

float noise(vec2 uv, float period) {
	vec2 p = uv * period;
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	float a = hash(mod(i, period));
	float b = hash(mod(i + vec2(1.0, 0.0), period));
	float c = hash(mod(i + vec2(0.0, 1.0), period));
	float d = hash(mod(i + vec2(1.0, 1.0), period));
	return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}

float fbm(vec2 uv, float period, int octaves) {
	float sum = 0.0;
	float weight = 0.5;
	for (int i = 0; i < octaves; i++) {
		sum += noise(uv + float(i) * 0.37, period) * weight;
		period *= 2.0;
		weight *= 0.5;
	}
	return sum / (1.0 - pow(0.5, float(octaves)));
}

// x: Abstand zum nächsten Punkt, y: Abstand zur Zellgrenze, z: Zufallswert der Zelle
vec3 voronoi(vec2 uv, float period) {
	vec2 p = uv * period;
	vec2 cell = floor(p);
	vec2 f = fract(p);
	vec2 nearest_offset;
	vec2 nearest;
	float best = 8.0;
	float id = 0.0;
	for (int y = -1; y <= 1; y++) {
		for (int x = -1; x <= 1; x++) {
			vec2 o = vec2(float(x), float(y));
			vec2 r = o + hash2(mod(cell + o, period)) * 0.85 - f;
			float d = dot(r, r);
			if (d < best) {
				best = d;
				nearest = r;
				nearest_offset = o;
				id = hash(mod(cell + o, period) + 13.0);
			}
		}
	}
	float edge = 8.0;
	for (int y = -2; y <= 2; y++) {
		for (int x = -2; x <= 2; x++) {
			vec2 o = nearest_offset + vec2(float(x), float(y));
			vec2 r = o + hash2(mod(cell + o, period)) * 0.85 - f;
			if (dot(r - nearest, r - nearest) > 0.0001) {
				edge = min(edge, dot(0.5 * (nearest + r), normalize(r - nearest)));
			}
		}
	}
	return vec3(sqrt(best), edge, id);
}

// Abstand zum Rand der Platte, in der uv liegt. cells = Platten je Kachel.
float plate_edge(vec2 uv, vec2 cells, out vec2 id, out vec2 local) {
	vec2 p = uv * cells;
	id = floor(p);
	local = fract(p);
	vec2 d = min(local, 1.0 - local) / cells;
	return min(d.x, d.y) * meters;
}

float cracks(vec2 uv, float period, float amount) {
	vec2 warp = vec2(fbm(uv, 8.0, 4), fbm(uv + 0.5, 8.0, 4)) * 0.09;
	float edge = voronoi(uv + warp, period).y;
	float mask = smoothstep(1.0 - amount, 1.0 - amount + 0.12, fbm(uv + 0.2, 3.0, 3));
	return (1.0 - smoothstep(0.0, 0.028, edge)) * mask;
}

struct Surface {
	float height;
	vec3 color;
	float roughness;
	float metal;
	float occlusion;
};

Surface concrete(vec2 uv) {
	Surface s;
	vec2 id, local;
	float edge = plate_edge(uv, vec2(2.0, 2.0), id, local);
	float seam = 1.0 - smoothstep(0.012, 0.03, edge);
	float big = fbm(uv, 3.0, 6);
	float fine = fbm(uv, 48.0, 4);
	float pits = (1.0 - smoothstep(0.04, 0.05 + 0.13 * noise(uv, 37.0), voronoi(uv, 52.0).x)) * smoothstep(0.58, 0.8, noise(uv, 11.0));
	float crack = cracks(uv, 5.0, 0.3);
	// Ankerlöcher der Schalung in den Ecken jeder Platte
	vec2 corner = min(local, 1.0 - local) * meters * 0.5;
	float hole = 1.0 - smoothstep(0.032, 0.042, length(corner - 0.3));
	// Regenläufer ziehen senkrecht nach unten
	float streak = smoothstep(0.5, 0.85, noise(vec2(uv.x, uv.y * 0.08 + 0.3), 42.0)
			* 0.55 + noise(uv, 5.0) * 0.5);
	s.height = 0.6 + big * 0.1 + fine * 0.07 - seam * 0.3 - pits * 0.16 - crack * 0.35 - hole * 0.4;
	float shade = 0.40 + (big - 0.5) * 0.30 + (fine - 0.5) * 0.12
			+ (hash(id) - 0.5) * 0.06;
	s.color = vec3(shade) * mix(vec3(1.0), vec3(1.0, 0.975, 0.93), smoothstep(0.4, 0.7, fbm(uv + 0.6, 4.0, 4)));
	s.color *= 1.0 - streak * 0.38;
	s.color = mix(s.color, s.color * vec3(0.72, 0.78, 0.6), smoothstep(0.62, 0.8, fbm(uv + 0.31, 6.0, 5)) * 0.35);
	s.color *= 1.0 - max(seam * 0.6, max(crack * 0.75, max(pits * 0.35, hole * 0.8)));
	s.roughness = 0.82 - streak * 0.12 + fine * 0.08;
	s.metal = 0.0;
	s.occlusion = 1.0 - max(seam * 0.6, max(crack * 0.6, hole * 0.8));
	return s;
}

Surface steel(vec2 uv) {
	Surface s;
	// Zwei verschieden geteilte Lagen ergeben ein unregelmäßiges Plattenbild
	vec2 id, local, id2, local2;
	float edge = plate_edge(uv, vec2(2.0, 1.0), id, local);
	bool split = mod(id.x, 2.0) < 1.0;
	float edge2 = plate_edge(uv, split ? vec2(2.0, 4.0) : vec2(4.0, 2.0), id2, local2);
	edge = min(edge, edge2);
	float seam = 1.0 - smoothstep(0.006, 0.014, edge);
	float bevel = smoothstep(0.012, 0.035, edge);
	vec2 rivet_uv = min(local2, 1.0 - local2) * meters / (split ? vec2(2.0, 4.0) : vec2(4.0, 2.0));
	float rivet = 1.0 - smoothstep(0.012, 0.018, length(rivet_uv - 0.055));
	float big = fbm(uv, 4.0, 5);
	float fine = fbm(uv, 64.0, 3);
	float scratch = smoothstep(0.78, 0.95, noise(vec2(uv.x * 0.12 + uv.y * 0.02, uv.y), 128.0))
			* smoothstep(0.45, 0.65, noise(uv, 7.0));
	float worn = (1.0 - smoothstep(0.012, 0.05, edge + (noise(uv, 40.0) - 0.5) * 0.05)) * (1.0 - seam);
	float rust = smoothstep(0.66, 0.86, fbm(uv + 0.7, 5.0, 6) + (1.0 - bevel) * 0.08);
	s.height = 0.5 + bevel * 0.12 + (hash(id2 + id * 7.0) - 0.5) * 0.06 - seam * 0.25
			+ rivet * 0.12 + fine * 0.015 - rust * 0.02;
	float shade = 0.46 + (hash(id2 * 3.0 + id) - 0.5) * 0.09 + (big - 0.5) * 0.16;
	s.color = vec3(shade) * vec3(0.96, 0.99, 1.03);
	s.color = mix(s.color, vec3(0.66), max(worn * 0.65, scratch * 0.35));
	s.color = mix(s.color, vec3(0.28, 0.155, 0.085) * (0.7 + fine * 0.6), rust * 0.75);
	s.color *= 1.0 - seam * 0.75;
	s.roughness = 0.5 + (big - 0.5) * 0.3 + rust * 0.35 - worn * 0.12;
	s.metal = 0.45 * (1.0 - rust * 0.8);
	s.occlusion = 1.0 - seam * 0.7;
	return s;
}

// Große, gepflegte Panzerplatten für Station und Fabrik: kaum Flecken, damit sich auf
// hohen Wänden nichts sichtbar wiederholt.
Surface armor(vec2 uv) {
	Surface s;
	vec2 id, local, id2, local2;
	float edge = plate_edge(uv, vec2(2.0, 2.0), id, local);
	bool split = mod(id.x + id.y, 2.0) < 1.0;
	float edge2 = plate_edge(uv, split ? vec2(2.0, 4.0) : vec2(4.0, 2.0), id2, local2);
	float seam = 1.0 - smoothstep(0.012, 0.026, edge);
	float groove = (1.0 - smoothstep(0.006, 0.014, edge2)) * (1.0 - seam);
	float bevel = smoothstep(0.02, 0.07, edge);
	vec2 corner = min(local, 1.0 - local) * meters * 0.5;
	float bolt = 1.0 - smoothstep(0.030, 0.038, length(corner - 0.16));
	float big = fbm(uv, 4.0, 5);
	float fine = fbm(uv, 64.0, 3);
	float streak = smoothstep(0.45, 0.9, noise(vec2(uv.x, uv.y * 0.06 + 0.3), 64.0) * 0.6 + noise(uv, 6.0) * 0.4);
	float worn = (1.0 - smoothstep(0.02, 0.06, edge + (noise(uv, 32.0) - 0.5) * 0.06)) * (1.0 - seam);
	s.height = 0.5 + bevel * 0.14 - seam * 0.26 - groove * 0.10 + bolt * 0.10 + fine * 0.01;
	float shade = 0.45 + (hash(id2 + id * 5.0) - 0.5) * 0.035 + (big - 0.5) * 0.10 + (fine - 0.5) * 0.03;
	s.color = vec3(shade) * vec3(0.98, 0.99, 1.01);
	s.color *= 1.0 - streak * 0.13;
	s.color = mix(s.color, vec3(0.60), worn * 0.45);
	s.color *= 1.0 - max(seam * 0.72, max(groove * 0.5, bolt * 0.18));
	s.roughness = 0.52 + (big - 0.5) * 0.25 + streak * 0.1;
	s.metal = 0.25;
	s.occlusion = 1.0 - max(seam * 0.65, groove * 0.35);
	return s;
}

Surface plates(vec2 uv) {
	Surface s;
	vec2 id, local;
	float edge = plate_edge(uv, vec2(2.0, 2.0), id, local);
	float seam = 1.0 - smoothstep(0.012, 0.024, edge);
	vec2 in_plate = min(local, 1.0 - local) * meters * 0.5;
	float bolt = 1.0 - smoothstep(0.03, 0.036, length(in_plate - 0.13));
	float big = fbm(uv, 4.0, 6);
	float fine = fbm(uv, 64.0, 3);
	// Jede zweite Platte trägt ein Rautenmuster gegen Ausrutschen
	vec2 tread_uv = uv * 40.0;
	vec2 tread_cell = floor(tread_uv);
	vec2 tread_local = fract(tread_uv) - 0.5;
	tread_local = mod(tread_cell.x + tread_cell.y, 2.0) < 1.0 ? tread_local : tread_local.yx;
	tread_local = vec2(tread_local.x + tread_local.y, tread_local.x - tread_local.y) * 0.707;
	float tread = (1.0 - smoothstep(0.75, 1.0, length(tread_local / vec2(0.46, 0.13))))
			* step(mod(id.x + id.y, 2.0), 0.5) * step(0.2, min(in_plate.x, in_plate.y));
	float crack = cracks(uv, 4.0, 0.34);
	s.height = 0.6 + big * 0.08 + tread * 0.06 - seam * 0.3 + bolt * 0.05 - crack * 0.2;
	float shade = 0.30 + (big - 0.5) * 0.22 + (fine - 0.5) * 0.08 + (hash(id) - 0.5) * 0.05;
	s.color = vec3(shade) * vec3(0.98, 1.0, 1.02);
	s.color = mix(s.color, s.color * 1.5, tread * 0.35 * big);
	s.color *= 1.0 - max(seam * 0.7, max(crack * 0.55, (1.0 - smoothstep(0.0, 0.09, edge)) * 0.25));
	s.roughness = 0.58 + (big - 0.5) * 0.45;
	s.metal = 0.1;
	s.occlusion = 1.0 - max(seam * 0.7, crack * 0.4);
	return s;
}

Surface grate(vec2 uv) {
	Surface s;
	vec2 p = uv * vec2(24.0, 6.0);
	vec2 d = abs(fract(p) - 0.5) / vec2(24.0, 6.0) * meters;
	float bar = max(smoothstep(0.009, 0.012, d.x), smoothstep(0.074, 0.077, d.y));
	bar = max(1.0 - smoothstep(0.004, 0.008, 0.0208 - d.x), 1.0 - smoothstep(0.006, 0.010, 0.0833 - d.y));
	float frame = 1.0 - smoothstep(0.028, 0.034, min(min(uv.x, 1.0 - uv.x), min(uv.y, 1.0 - uv.y)) * meters);
	float solid = max(bar, frame);
	float big = fbm(uv, 4.0, 5);
	s.height = solid * 0.7 + 0.1;
	s.color = mix(vec3(0.012), vec3(0.34 + (big - 0.5) * 0.2), solid);
	s.color = mix(s.color, vec3(0.26, 0.15, 0.08), smoothstep(0.6, 0.75, big) * solid * 0.5);
	s.roughness = mix(0.95, 0.45, solid);
	s.metal = solid * 0.4;
	s.occlusion = mix(0.12, 1.0, solid);
	return s;
}

Surface rock(vec2 uv) {
	Surface s;
	vec2 warp = vec2(fbm(uv, 4.0, 5), fbm(uv + 0.4, 4.0, 5)) * 0.16;
	vec3 large = voronoi(uv + warp, 4.0);
	vec3 small = voronoi(uv + warp * 1.6, 11.0);
	float ridge = 1.0 - abs(fbm(uv + warp, 5.0, 6) * 2.0 - 1.0);
	float layers = 0.5 + 0.5 * sin((uv.y * 7.0 + fbm(uv, 3.0, 4) * 1.6) * 6.28318);
	float fine = fbm(uv, 40.0, 4);
	float gap = (1.0 - smoothstep(0.0, 0.05, large.y)) * smoothstep(0.35, 0.65, noise(uv, 5.0));
	float gap2 = (1.0 - smoothstep(0.0, 0.06, small.y)) * smoothstep(0.4, 0.7, noise(uv + 0.4, 6.0));
	s.height = 0.25 + large.z * 0.30 + small.z * 0.14 + ridge * 0.16 + layers * 0.07 + fine * 0.10
			- gap * 0.18 - gap2 * 0.06;
	float shade = 0.27 + (large.z - 0.5) * 0.14 + (small.z - 0.5) * 0.07 + (ridge - 0.5) * 0.14 + (fine - 0.5) * 0.14;
	s.color = vec3(shade) * mix(vec3(0.97, 0.99, 1.03), vec3(1.04, 0.995, 0.94), smoothstep(0.35, 0.65, fbm(uv + 0.8, 3.0, 4)));
	s.color *= 1.0 - max(gap * 0.5, gap2 * 0.3);
	s.roughness = 0.88 - ridge * 0.12;
	s.metal = 0.0;
	s.occlusion = 1.0 - max(gap * 0.6, gap2 * 0.35);
	return s;
}

Surface asphalt(vec2 uv) {
	Surface s;
	float big = fbm(uv, 3.0, 6);
	float fine = noise(uv, 220.0) * 0.6 + noise(uv, 110.0) * 0.4;
	float crack = max(cracks(uv, 5.0, 0.36), cracks(uv + 0.37, 11.0, 0.3) * 0.6);
	float gravel = smoothstep(0.55, 0.75, fbm(uv + 0.13, 5.0, 5)) * (1.0 - smoothstep(0.2, 0.4, voronoi(uv, 60.0).x));
	s.height = 0.35 + big * 0.42 + fine * 0.05 - crack * 0.18 + gravel * 0.12;
	float shade = 0.20 + (big - 0.5) * 0.12 + (fine - 0.5) * 0.09 + gravel * 0.12;
	s.color = vec3(shade) * vec3(0.98, 1.0, 1.03);
	s.color = mix(s.color, vec3(0.17, 0.15, 0.115), smoothstep(0.55, 0.75, fbm(uv + 0.55, 4.0, 5)) * 0.6);
	s.color *= 1.0 - crack * 0.7;
	s.roughness = 0.86 - big * 0.1;
	s.metal = 0.0;
	s.occlusion = 1.0 - crack * 0.6;
	return s;
}

Surface evaluate(vec2 uv) {
	uv = fract(uv);
	switch (kind) {
		case 0: return concrete(uv);
		case 1: return steel(uv);
		case 2: return plates(uv);
		case 3: return grate(uv);
		case 4: return rock(uv);
		case 5: return asphalt(uv);
		default: return armor(uv);
	}
}

vec3 to_srgb(vec3 c) {
	return mix(c * 12.92, 1.055 * pow(c, vec3(1.0 / 2.4)) - 0.055, step(0.0031308, c));
}

void fragment() {
	if (kind == 7) {
		// Rauschen für Wolken, Nebel, Pfützen und Energie: weich, faserig, Zellen, fein
		float cells = voronoi(UV, 8.0).x;
		COLOR = vec4(fbm(UV, 4.0, 7), 1.0 - abs(fbm(UV + 0.3, 5.0, 6) * 2.0 - 1.0), cells, fbm(UV + 0.6, 16.0, 5));
	} else if (map == 0) {
		Surface s = evaluate(UV);
		// Die Farbwerte oben sind bereits so gewählt, wie sie im Bild erscheinen sollen.
		COLOR = vec4(clamp(s.color, 0.0, 1.0), clamp(s.height, 0.0, 1.0));
	} else if (map == 1) {
		float e = 1.0 / size;
		float depth = 0.055 * size / meters * (kind == 4 ? 2.6 : 1.0);
		float l = evaluate(UV - vec2(e, 0.0)).height;
		float r = evaluate(UV + vec2(e, 0.0)).height;
		float t = evaluate(UV - vec2(0.0, e)).height;
		float b = evaluate(UV + vec2(0.0, e)).height;
		vec3 n = normalize(vec3((l - r) * depth, (b - t) * depth, 2.0));
		COLOR = vec4(n * 0.5 + 0.5, 1.0);
	} else {
		Surface s = evaluate(UV);
		COLOR = vec4(s.occlusion, clamp(s.roughness, 0.04, 1.0), s.metal, 1.0);
	}
}
