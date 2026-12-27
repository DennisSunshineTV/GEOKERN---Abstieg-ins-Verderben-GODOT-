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

// Haarrisse: nur stellenweise, dünn und ohne schwarze Kante.
float cracks(vec2 uv, float period, float amount) {
	vec2 warp = vec2(fbm(uv, 8.0, 5), fbm(uv + 0.5, 8.0, 5)) * 0.10;
	float edge = voronoi(uv + warp, period).y;
	float mask = smoothstep(1.0 - amount, 1.0 - amount + 0.10, fbm(uv + 0.2, 3.0, 3));
	return (1.0 - smoothstep(0.0, 0.010, edge)) * mask;
}

// Abstand zum Rand einer Platte mit abgeschrägten Ecken, in Metern. half_size ab Mitte.
float chamfer_edge(vec2 from_middle, vec2 half_size, float cut) {
	vec2 d = half_size - abs(from_middle);
	return min(min(d.x, d.y), (d.x + d.y - cut) * 0.707);
}

// Verschmutzung mit scharfen Rändern. Weiches Rauschen allein wirkt wie Wolken.
float grunge(vec2 uv, float period) {
	vec2 warp = vec2(fbm(uv + 0.13, period, 4), fbm(uv + 0.71, period, 4)) * (1.1 / period);
	float patches = fbm(uv + warp, period * 2.0, 7);
	float veins = 1.0 - abs(fbm(uv - warp + 0.4, period * 3.0, 6) * 2.0 - 1.0);
	return clamp(patches * 0.80 + veins * 0.28 - 0.06, 0.0, 1.0);
}

// Schmale Läufer, die von oben herabziehen. from_top: 0 = Oberkante, 1 = Unterkante.
float drips(vec2 uv, float from_top, float density) {
	float column = noise(vec2(uv.x, 0.37), 72.0) * 0.6 + noise(vec2(uv.x, 0.11), 190.0) * 0.4;
	float reach = 0.10 + 1.1 * noise(vec2(uv.x, 0.77), 27.0) * noise(vec2(uv.x, 0.23), 5.0);
	float torn = 0.65 + 0.35 * noise(uv * vec2(1.0, 0.25), 128.0);
	return smoothstep(density, density + 0.22, column) * (1.0 - smoothstep(reach * 0.35, reach, from_top)) * torn;
}

// Gekippte Bruchflächen. x: Höhe der Fläche, y: Abstand zur Kante, z: Zufallswert.
vec3 facets(vec2 uv, float period) {
	vec2 p = uv * period;
	vec2 cell = floor(p);
	vec2 f = fract(p);
	float best = 8.0;
	float second = 8.0;
	vec2 nearest = vec2(0.0);
	float id = 0.0;
	for (int y = -1; y <= 1; y++) {
		for (int x = -1; x <= 1; x++) {
			vec2 o = vec2(float(x), float(y));
			vec2 r = o + hash2(mod(cell + o, period)) * 0.9 - f;
			float d = dot(r, r);
			if (d < best) {
				second = best;
				best = d;
				nearest = r;
				id = hash(mod(cell + o, period) + 13.0);
			} else {
				second = min(second, d);
			}
		}
	}
	vec2 lean = vec2(fract(id * 17.3), fract(id * 41.9)) - 0.5;
	return vec3(id * 0.55 + dot(nearest, lean) * 0.9, sqrt(second) - sqrt(best), id);
}

vec3 rust_color(vec2 uv) {
	float tone = fbm(uv + 0.31, 24.0, 5);
	vec3 rust = mix(vec3(0.150, 0.100, 0.075), vec3(0.355, 0.225, 0.140), smoothstep(0.28, 0.72, tone));
	return rust * (0.78 + 0.44 * noise(uv, 260.0));
}

struct Surface {
	float height;
	vec3 color;
	float roughness;
	float metal;
	float occlusion;
};

// Alter Sichtbeton: Tafeln mit ausgebrochenen Kanten, Rostläufer unter den Ankerlöchern,
// Wasserspuren, Risse. In den Abplatzungen liegt die grobe Körnung frei.
Surface concrete(vec2 uv) {
	Surface s;
	vec2 id, local;
	float edge = plate_edge(uv, vec2(2.0, 2.0), id, local);
	float ragged = (noise(uv, 44.0) - 0.5) * 0.65 + (noise(uv, 130.0) - 0.5) * 0.35;
	float worn_edge = edge + ragged * 0.016;
	float seam = 1.0 - smoothstep(0.005, 0.012, worn_edge);
	float bevel = smoothstep(0.004, 0.030, worn_edge);
	float big = fbm(uv, 3.0, 7);
	float fine = fbm(uv, 96.0, 4);
	float grain = hash(floor(uv * size));
	float dirt = smoothstep(0.44, 0.72, grunge(uv, 3.0));
	float chip_field = fbm(uv + 0.23, 6.0, 7) + max(0.13 - edge, 0.0) * 0.85;
	float chip = smoothstep(0.705, 0.719, chip_field);
	float chip_rim = smoothstep(0.685, 0.706, chip_field) * (1.0 - chip);
	vec3 stones = voronoi(uv, 170.0);
	float aggregate = 1.0 - smoothstep(0.12, 0.42, stones.x);
	float pores = (1.0 - smoothstep(0.05, 0.05 + 0.13 * noise(uv, 61.0), voronoi(uv, 90.0).x)) * smoothstep(0.42, 0.72, noise(uv, 13.0));
	float crack = max(cracks(uv, 3.0, 0.34), cracks(uv + 0.37, 5.0, 0.24) * 0.7);
	vec2 at = local * 2.0;
	vec2 corner = min(at, 2.0 - at);
	float away = length(corner - 0.34);
	float hole = 1.0 - smoothstep(0.018, 0.022, away);
	// Rost sickert aus jedem Loch nach unten
	float below = at.y - (at.y < 1.0 ? 0.34 : 1.66);
	float bleed_length = 0.15 + 0.75 * hash(id * 3.1 + floor(at));
	float bleed_width = 0.016 + 0.030 * clamp(below / bleed_length, 0.0, 1.0) + ragged * 0.02;
	float bleed = (1.0 - smoothstep(bleed_width * 0.4, bleed_width, abs(corner.x - 0.34))) * step(0.0, below)
			* (1.0 - smoothstep(bleed_length * 0.3, bleed_length, below)) * step(0.35, hash(id * 5.7 + floor(at)));
	float streak = drips(uv, local.y, 0.56) * step(0.62, hash(id + 21.0));
	float chalk = drips(uv + vec2(0.31, 0.0), local.y, 0.62) * step(0.5, hash(id + 23.0));
	float board = 0.5 + 0.5 * sin((local.x + 0.004 * noise(uv, 24.0)) * 6.28318 * 8.0);
	float line = smoothstep(0.975, 1.0, board) * (1.0 - chip);
	s.height = 0.62 + bevel * 0.10 + (big - 0.5) * 0.10 + (fine - 0.5) * 0.050 - seam * 0.26 - pores * 0.09
			- crack * 0.16 - hole * 0.30 - line * 0.03 - chip * (0.15 - aggregate * 0.09);
	float shade = 0.43 + (big - 0.5) * 0.20 + (fine - 0.5) * 0.085 + (hash(id) - 0.5) * 0.060 + (grain - 0.5) * 0.035;
	s.color = vec3(shade) * mix(vec3(0.992, 1.0, 1.004), vec3(1.022, 1.0, 0.968), smoothstep(0.35, 0.65, fbm(uv + 0.6, 3.0, 5)));
	s.color = mix(s.color, vec3(0.30, 0.285, 0.265) * (0.65 + stones.z * 0.75), chip * 0.85);
	s.color = mix(s.color, vec3(0.56, 0.55, 0.53), chip_rim * 0.45);
	s.color *= mix(vec3(1.0), vec3(0.74, 0.72, 0.69), dirt * 0.80);
	s.color *= mix(vec3(1.0), vec3(0.52, 0.49, 0.46), streak * 0.85);
	s.color = mix(s.color, vec3(0.60, 0.595, 0.575), chalk * 0.32);
	s.color = mix(s.color, rust_color(uv) * 1.05, bleed * 0.72);
	s.color *= 1.0 - max(seam * 0.70, max(crack * 0.62, max(pores * 0.36, max(hole * 0.85, line * 0.10))));
	s.roughness = 0.76 + (fine - 0.5) * 0.25 - dirt * 0.10 - streak * 0.22 + chip * 0.14;
	s.metal = 0.0;
	s.occlusion = 1.0 - max(seam * 0.65, max(crack * 0.5, max(hole * 0.8, chip * (1.0 - aggregate) * 0.35)));
	return s;
}

// Lackierter Stahl in versetzten Blechen. Lack platzt von den Kanten her ab, darunter Rost.
Surface steel(vec2 uv) {
	Surface s;
	vec2 id, local, id2, local2;
	float edge = plate_edge(uv, vec2(2.0, 1.0), id, local);
	bool split = mod(id.x, 2.0) < 1.0;
	vec2 cells = split ? vec2(2.0, 2.0) : vec2(2.0, 1.0);
	float edge2 = plate_edge(uv, cells, id2, local2);
	edge = min(edge, edge2);
	float seam = 1.0 - smoothstep(0.0022, 0.0050, edge);
	float bevel = smoothstep(0.003, 0.012, edge);
	vec2 screw_at = min(local2, 1.0 - local2) * meters / cells - 0.045;
	float screw = 1.0 - smoothstep(0.0100, 0.0120, length(screw_at));
	float big = fbm(uv, 4.0, 6);
	float fine = fbm(uv, 128.0, 3);
	float brushed = noise(vec2(uv.x * 0.03, uv.y), 512.0) * 0.6 + noise(vec2(uv.x * 0.06 + 0.3, uv.y), 256.0) * 0.4;
	float scratch = smoothstep(0.83, 0.95, noise(vec2(uv.x * 0.10 + uv.y * 0.03, uv.y), 160.0)) * smoothstep(0.42, 0.62, noise(uv, 7.0));
	float field = fbm(uv + 0.2, 7.0, 7) + max(0.05 - edge, 0.0) * 2.4 + screw * 0.05;
	float bare = smoothstep(0.705, 0.718, field);
	float halo = smoothstep(0.640, 0.712, field);
	float dirt = smoothstep(0.46, 0.74, grunge(uv + 0.4, 3.0));
	float streak = drips(uv, local2.y, 0.56);
	float tone = hash(id2 * 3.0 + id);
	s.height = 0.5 + bevel * 0.07 - seam * 0.16 + (tone - 0.5) * 0.03 + screw * 0.035 - bare * (0.045 - fine * 0.05) + (brushed - 0.5) * 0.008 - scratch * 0.012;
	float shade = 0.47 + (tone - 0.5) * 0.10 + (big - 0.5) * 0.16 + (brushed - 0.5) * 0.045 + (fine - 0.5) * 0.05;
	s.color = vec3(shade) * vec3(0.99, 0.999, 1.006);
	s.color = mix(s.color, vec3(0.70), scratch * 0.38);
	s.color *= mix(vec3(1.0), vec3(0.62, 0.59, 0.55), dirt * 0.70);
	vec3 rust = rust_color(uv);
	s.color = mix(s.color, s.color * vec3(0.92, 0.70, 0.52), halo * 0.62);
	s.color = mix(s.color, rust, max(bare * 0.92, streak * 0.45));
	s.color *= 1.0 - max(seam * 0.70, (1.0 - smoothstep(0.012, 0.018, length(screw_at))) * (1.0 - screw) * 0.45);
	s.roughness = 0.44 + (tone - 0.5) * 0.14 + dirt * 0.26 + bare * 0.36 + streak * 0.12 - scratch * 0.14 + (fine - 0.5) * 0.12;
	s.metal = 0.45 * (1.0 - max(bare, dirt * 0.5));
	s.occlusion = 1.0 - seam * 0.6;
	return s;
}

// Verkleidung der Station: große Paneele mit abgeschrägten Ecken, eingelassene Felder,
// Lüftungsschlitze. Schmutz sammelt sich in den Fugen und läuft von dort herab.
Surface armor(vec2 uv) {
	Surface s;
	vec2 id, local;
	plate_edge(uv, vec2(2.0, 2.0), id, local);
	float side = meters * 0.5;
	vec2 from_middle = (local - 0.5) * side;
	float kind_of = hash(id + 4.0);
	float edge = chamfer_edge(from_middle, vec2(side * 0.5), 0.05);
	float seam = 1.0 - smoothstep(0.005, 0.011, edge);
	float bevel = smoothstep(0.006, 0.030, edge);
	bool wide = mod(id.x + id.y, 2.0) < 1.0;
	vec2 inset_middle = wide ? vec2(0.0, 0.30) : vec2(-0.36, 0.0);
	vec2 inset_half = wide ? vec2(0.98, 0.62) : vec2(0.62, 0.98);
	float inset = chamfer_edge(from_middle - inset_middle, inset_half, 0.18);
	float field = smoothstep(-0.004, 0.012, inset);
	float groove = 1.0 - smoothstep(0.003, 0.009, abs(inset));
	vec2 vent_at = wide ? from_middle - vec2(0.55, -0.74) : (from_middle - vec2(0.72, 0.55)).yx;
	float in_vent = step(abs(vent_at.x), 0.30) * step(abs(vent_at.y), 0.085);
	float vent = in_vent * smoothstep(0.25, 0.45, abs(fract(vent_at.x / 0.05) - 0.5));
	vec2 corner = side * 0.5 - abs(from_middle);
	float bolt_away = length(corner - 0.155);
	float bolt = 1.0 - smoothstep(0.013, 0.016, bolt_away);
	float cup = 1.0 - smoothstep(0.020, 0.024, bolt_away);
	float big = fbm(uv, 4.0, 7);
	float fine = fbm(uv, 128.0, 3);
	float dirt = smoothstep(0.45, 0.73, grunge(uv + 0.17, 4.0));
	float gather = (1.0 - smoothstep(0.0, 0.22, edge)) * (0.4 + 0.6 * fbm(uv, 20.0, 4)) + (1.0 - smoothstep(0.0, 0.07, abs(inset))) * 0.35;
	float streak = max(drips(uv, local.y, 0.52), in_vent > 0.5 ? 0.0 : drips(uv + vec2(0.5, 0.0), clamp((from_middle.y + 0.3) / side, 0.0, 1.0), 0.66) * 0.6);
	float chip_field = fbm(uv + 0.61, 9.0, 7) + max(0.045 - edge, 0.0) * 2.8;
	float chip = smoothstep(0.715, 0.727, chip_field);
	float scratch = smoothstep(0.85, 0.96, noise(vec2(uv.x * 0.2 + uv.y * 0.1, uv.y), 190.0)) * smoothstep(0.5, 0.7, noise(uv, 6.0));
	s.height = 0.52 + bevel * 0.13 - field * 0.055 - groove * 0.045 - seam * 0.24 - vent * 0.14 - cup * 0.04 + bolt * 0.035 - chip * 0.03 + (fine - 0.5) * 0.018;
	float shade = 0.44 + (kind_of - 0.5) * 0.07 - field * 0.045 + (big - 0.5) * 0.13 + (fine - 0.5) * 0.045;
	s.color = vec3(shade) * vec3(0.99, 0.998, 1.01);
	s.color = mix(s.color, vec3(0.64), scratch * 0.30);
	s.color *= mix(vec3(1.0), vec3(0.63, 0.60, 0.56), clamp(dirt * 0.62 + gather * 0.55, 0.0, 1.0));
	s.color *= mix(vec3(1.0), vec3(0.50, 0.45, 0.40), streak * 0.75);
	s.color = mix(s.color, rust_color(uv) * 0.95, chip * 0.80);
	s.color *= 1.0 - max(seam * 0.68, max(groove * 0.34, max(vent * 0.80, (cup - bolt) * 0.42)));
	s.roughness = 0.46 + (kind_of - 0.5) * 0.18 + field * 0.08 + dirt * 0.24 + gather * 0.18 + chip * 0.25 - scratch * 0.12;
	s.metal = 0.32 * (1.0 - max(chip, dirt * 0.4));
	s.occlusion = 1.0 - max(seam * 0.6, max(groove * 0.28, vent * 0.75));
	return s;
}

// Begehbares Stahlblech: Tränenblech und glatte Platten im Wechsel. Blank gelaufene Bahnen,
// Ölflecken und Schmutz in den Fugen brechen den Glanz auf.
Surface plates(vec2 uv) {
	Surface s;
	vec2 id, local;
	plate_edge(uv, vec2(2.0, 2.0), id, local);
	float side = meters * 0.5;
	vec2 from_middle = (local - 0.5) * side;
	float edge = chamfer_edge(from_middle, vec2(side * 0.5), 0.022);
	float seam = 1.0 - smoothstep(0.005, 0.011, edge);
	float bevel = smoothstep(0.006, 0.024, edge);
	float inner = chamfer_edge(from_middle, vec2(side * 0.5 - 0.13), 0.16);
	float groove = 1.0 - smoothstep(0.003, 0.008, abs(inner));
	vec2 corner = side * 0.5 - abs(from_middle);
	float bolt_away = length(corner - 0.075);
	float cup = 1.0 - smoothstep(0.018, 0.021, bolt_away);
	float bolt = 1.0 - smoothstep(0.011, 0.013, bolt_away);
	float big = fbm(uv, 4.0, 7);
	float fine = fbm(uv, 96.0, 4);
	// Tränen im Wechsel nach links und rechts geneigt
	vec2 tread_uv = uv * 56.0;
	vec2 tread_cell = floor(tread_uv);
	vec2 t = fract(tread_uv) - 0.5;
	float turn = mod(tread_cell.x + tread_cell.y, 2.0) < 1.0 ? 1.0 : -1.0;
	vec2 tilted = vec2(t.x + t.y * turn, t.y - t.x * turn) * 0.7071;
	float tear = 1.0 - smoothstep(0.75, 1.05, length(tilted / vec2(0.46, 0.115)));
	float tread_field = step(mod(id.x + id.y, 2.0), 0.5) * smoothstep(0.03, 0.05, inner);
	float dirt = smoothstep(0.42, 0.78, grunge(uv + 0.55, 6.0));
	float trodden = smoothstep(0.50, 0.66, fbm(uv + 0.27, 3.0, 6)) * (1.0 - dirt * 0.7);
	float worn_tread = 0.80 + 0.20 * trodden;
	tear *= tread_field * worn_tread;
	float oil = smoothstep(0.640, 0.760, fbm(uv + 0.81, 7.0, 6));
	float gather = (1.0 - smoothstep(0.0, 0.16, edge)) * (0.35 + 0.65 * fbm(uv + 0.1, 24.0, 4));
	float rusty = smoothstep(0.700, 0.760, fbm(uv + 0.47, 10.0, 7) + max(0.07 - edge, 0.0) * 1.3);
	float scratch = smoothstep(0.82, 0.95, noise(vec2(uv.x * 0.12 + uv.y * 0.35, uv.y - uv.x * 0.2), 128.0)) * trodden;
	s.height = 0.60 + bevel * 0.08 - seam * 0.24 - groove * 0.05 - cup * 0.04 + bolt * 0.03 + tear * 0.075 + (big - 0.5) * 0.10 + (fine - 0.5) * 0.030 - rusty * 0.02;
	float shade = 0.315 + (hash(id) - 0.5) * 0.035 + (big - 0.5) * 0.10 + (fine - 0.5) * 0.075;
	s.color = vec3(shade) * vec3(0.99, 1.0, 1.01);
	s.color = mix(s.color, vec3(0.46, 0.465, 0.47), max(tear * (0.25 + trodden * 0.35), max(scratch * 0.40, (1.0 - smoothstep(0.010, 0.026, edge)) * (1.0 - seam) * 0.25)));
	s.color *= mix(vec3(1.0), vec3(0.70, 0.665, 0.62), clamp(dirt * 0.70 + gather * 0.75, 0.0, 1.0));
	s.color = mix(s.color, rust_color(uv) * 0.85, rusty * 0.34);
	s.color *= 1.0 - oil * 0.24;
	s.color *= 1.0 - max(seam * 0.72, max(groove * 0.38, (cup - bolt) * 0.45));
	s.roughness = 0.60 + (hash(id + 9.0) - 0.5) * 0.10 - trodden * 0.24 + dirt * 0.22 + gather * 0.20 + rusty * 0.18 - oil * 0.30 + (fine - 0.5) * 0.14;
	s.metal = 0.30 * (1.0 - max(dirt * 0.6, rusty));
	s.occlusion = 1.0 - max(seam * 0.65, groove * 0.3);
	return s;
}

Surface grate(vec2 uv) {
	Surface s;
	vec2 d = abs(fract(uv * vec2(24.0, 6.0)) - 0.5) / vec2(24.0, 6.0) * meters;
	float bar = max(1.0 - smoothstep(0.004, 0.007, 0.0208 - d.x), 1.0 - smoothstep(0.006, 0.009, 0.0833 - d.y));
	float border = min(min(uv.x, 1.0 - uv.x), min(uv.y, 1.0 - uv.y)) * meters;
	float frame = 1.0 - smoothstep(0.030, 0.034, border);
	float solid = max(bar, frame);
	float big = fbm(uv, 4.0, 5);
	s.height = solid * 0.7 + 0.1;
	s.color = mix(vec3(0.014), vec3(0.40 + (big - 0.5) * 0.12) * vec3(0.98, 1.0, 1.02), solid);
	s.color *= 1.0 - (1.0 - smoothstep(0.0, 0.004, border)) * 0.5;
	s.roughness = mix(0.95, 0.38, solid);
	s.metal = solid * 0.6;
	s.occlusion = mix(0.12, 1.0, solid);
	return s;
}

// Wie facets, aber mit eigener Zellenzahl je Richtung: flache Quader statt runder Brocken.
vec3 slabs(vec2 uv, vec2 period) {
	vec2 p = uv * period;
	vec2 cell = floor(p);
	vec2 f = fract(p);
	float best = 8.0;
	float second = 8.0;
	vec2 nearest = vec2(0.0);
	float id = 0.0;
	for (int y = -1; y <= 1; y++) {
		for (int x = -1; x <= 1; x++) {
			vec2 o = vec2(float(x), float(y));
			vec2 r = o + hash2(mod(cell + o, period)) * 0.85 - f;
			// Zwischen rund und eckig gemessen: Die Kanten knicken wie an gebrochenem Stein.
			float d = mix(length(r), max(abs(r.x), abs(r.y)), 0.75);
			if (d < best) {
				second = best;
				best = d;
				nearest = r;
				id = hash(mod(cell + o, period) + 13.0);
			} else {
				second = min(second, d);
			}
		}
	}
	vec2 lean = vec2(fract(id * 17.3), fract(id * 41.9)) - 0.5;
	return vec3((id - 0.5) * 0.7 + dot(nearest, lean) * 1.7, second - best, id);
}

// Höhe von gebrochenem Fels: Bänke, darin Quader in drei Größen, dazu Klüfte und Korn.
float rock_height(vec2 uv) {
	vec2 warp = (vec2(fbm(uv, 4.0, 6), fbm(uv + 0.4, 4.0, 6)) - 0.5) * 0.085;
	vec2 bent = uv + warp;
	vec3 large = slabs(bent, vec2(3.0, 5.0));
	vec3 middle = slabs(bent + 0.17, vec2(8.0, 13.0));
	vec3 small = slabs(uv + warp * 0.6 + 0.31, vec2(24.0, 35.0));
	vec3 tiny = slabs(uv + warp * 0.3 + 0.67, vec2(71.0, 89.0));
	float along = uv.y * 6.0 + (fbm(uv + 0.7, 2.0, 5) - 0.5) * 2.2;
	float bed = floor(along);
	float out_low = hash(vec2(mod(bed, 6.0), 4.0));
	float out_high = hash(vec2(mod(bed + 1.0, 6.0), 4.0));
	float step_out = mix(out_low, out_high, smoothstep(0.90, 1.0, fract(along)));
	float joint = 1.0 - smoothstep(0.0, 0.055, large.y);
	float split = (1.0 - smoothstep(0.0, 0.05, middle.y)) * smoothstep(0.40, 0.60, noise(uv, 6.0));
	float fine = fbm(uv, 48.0, 6) - 0.5;
	return 0.50 + large.x * 0.17 + middle.x * 0.15 + small.x * 0.075 + tiny.x * 0.022
			+ (step_out - 0.5) * 0.20 + fine * 0.13 - joint * 0.06 - split * 0.05;
}

// Gebrochener Fels. Unter Tage gibt es kaum gerichtetes Licht, deshalb steckt der Schatten
// der Bruchkanten schon in der Farbe: hell, was nach oben zeigt, dunkel, was darunter liegt.
Surface rock(vec2 uv) {
	Surface s;
	float h = rock_height(uv);
	float near = 3.0 / 2048.0;
	float far = 15.0 / 2048.0;
	float wide = 44.0 / 2048.0;
	float over = rock_height(uv - vec2(0.0, near));
	float under = rock_height(uv + vec2(0.0, near));
	float roof = rock_height(uv - vec2(0.0, far));
	float base = rock_height(uv + vec2(0.0, far));
	float side = rock_height(uv - vec2(far, 0.0));
	float other = rock_height(uv + vec2(far, 0.0));
	float shelf = rock_height(uv - vec2(far * 0.6, wide));
	float around = (roof + base + side + other) * 0.25;
	// Oben liegt im Bild bei kleinem uv.y
	float slope = clamp((under - over) * 9.0, -1.0, 1.0);
	// Ganze Bruchflächen: nach oben und zur Seite gekippte sind heller
	float plane = clamp((base - roof) * 3.4 + (other - side) * 1.5, -1.0, 1.0);
	float shadow = clamp((roof - h) * 3.2, 0.0, 0.75) + clamp((shelf - h) * 1.5, 0.0, 0.5);
	float edge = clamp((h - around) * 6.0, -1.0, 1.0);
	float fine = fbm(uv + 0.23, 64.0, 5) - 0.5;
	float grain = noise(uv, 512.0) - 0.5;
	// Jede Bruchfläche fängt das Licht anders
	vec2 warp = (vec2(fbm(uv, 4.0, 6), fbm(uv + 0.4, 4.0, 6)) - 0.5) * 0.085;
	float large_tone = slabs(uv + warp, vec2(3.0, 5.0)).z;
	float middle_tone = slabs(uv + warp + 0.17, vec2(8.0, 13.0)).z;
	float shade = 0.285 * (1.0 + slope * 0.30 + plane * 0.42 + edge * 0.16 + (large_tone - 0.5) * 0.30 + (middle_tone - 0.5) * 0.34 + fine * 0.55 + grain * 0.22);
	shade *= 1.0 - min(shadow, 0.72) * 0.78;
	float mineral = fbm(uv + 0.8 + vec2(fine, grain) * 0.02 + (h - 0.5) * 0.06, 9.0, 6);
	vec3 tint = mix(vec3(1.0, 1.0, 0.985), vec3(1.05, 1.0, 0.93), smoothstep(0.30, 0.70, mineral));
	s.color = vec3(max(shade, 0.035)) * tint;
	// Heller Abrieb auf vorstehenden Kanten
	s.color = mix(s.color, vec3(0.47, 0.455, 0.43), smoothstep(0.5, 1.0, edge) * 0.10);
	s.height = clamp(h, 0.0, 1.0);
	s.roughness = 0.84 + fine * 0.24;
	s.metal = 0.0;
	s.occlusion = 1.0 - min(shadow, 0.7) * 0.6;
	return s;
}

// Aufgegebene Straße: Körnung, Netzrisse, ausgebrochene Löcher mit Schotter, brauner Schlamm.
Surface asphalt(vec2 uv) {
	Surface s;
	float big = fbm(uv, 3.0, 7);
	vec3 stones = voronoi(uv, 180.0);
	vec3 pebbles = voronoi(uv + 0.31, 90.0);
	float fine = noise(uv, 420.0);
	vec2 warp = vec2(fbm(uv, 9.0, 5), fbm(uv + 0.5, 9.0, 5)) * 0.07;
	float net_mask = smoothstep(0.55, 0.66, fbm(uv + 0.62, 3.0, 6));
	float net = (1.0 - smoothstep(0.0, 0.055, voronoi(uv + warp, 15.0).y)) * net_mask;
	float crack = max(cracks(uv, 3.0, 0.60), net);
	float hole_field = fbm(uv + 0.09, 4.0, 7);
	float hole = smoothstep(0.680, 0.705, hole_field);
	float rim = smoothstep(0.655, 0.688, hole_field) * (1.0 - hole);
	float stone = 1.0 - smoothstep(0.18, 0.46, stones.x);
	float pebble = 1.0 - smoothstep(0.14, 0.40, pebbles.x);
	float loose = pebble * step(0.80, pebbles.z);
	float mud = smoothstep(0.55, 0.82, grunge(uv + 0.44, 4.0));
	s.height = 0.36 + (big - 0.5) * 0.55 + stone * 0.045 + loose * 0.09 - crack * 0.14 - hole * (0.20 - pebble * 0.12) + rim * 0.03;
	float shade = 0.180 + (big - 0.5) * 0.12 + stone * (stones.z - 0.35) * 0.13 + loose * 0.12 + (fine - 0.5) * 0.06;
	s.color = vec3(shade) * vec3(1.0, 1.0, 1.0);
	s.color = mix(s.color, vec3(0.205, 0.180, 0.150) * (0.55 + pebbles.z * 0.9), hole * 0.85);
	s.color = mix(s.color, vec3(0.200, 0.165, 0.125) * (0.70 + 0.6 * fbm(uv, 40.0, 4)), mud * 0.70);
	s.color *= 1.0 - crack * 0.62;
	s.roughness = 0.86 - (big - 0.5) * 0.20 + stone * 0.06 - mud * 0.12;
	s.metal = 0.0;
	s.occlusion = 1.0 - max(crack * 0.5, hole * (1.0 - pebble) * 0.35);
	return s;
}

// Außenhaut der Maschinen: Bleche in drei Größen, Senkschrauben, Schlitze, blanke Kanten.
// Farbe trägt hier Werte: Rot = Helligkeit, Grün = blankes Metall, Blau = Fuge.
Surface hull(vec2 uv) {
	Surface s;
	vec2 p = uv * 4.0;
	float row = floor(p.y);
	float columns = hash(vec2(row, 3.0)) < 0.5 ? 2.0 : 4.0;
	vec2 cells = vec2(columns, 4.0);
	vec2 id, local;
	plate_edge(uv, cells, id, local);
	// Manche Bleche sind noch einmal waagerecht geteilt
	float pick = hash(id * 1.7 + columns);
	if (pick > 0.62) {
		cells.y = 8.0;
		plate_edge(uv, cells, id, local);
	}
	vec2 half_size = 0.5 * meters / cells;
	vec2 from_middle = (local - 0.5) * meters / cells;
	float edge = chamfer_edge(from_middle, half_size, pick < 0.35 ? 0.05 : 0.012);
	float seam = 1.0 - smoothstep(0.0035, 0.0065, edge);
	float bevel = smoothstep(0.005, 0.014, edge);
	float inset = chamfer_edge(from_middle, half_size - 0.055, 0.05);
	float has_field = step(0.35, pick) * step(pick, 0.62);
	float groove = (1.0 - smoothstep(0.002, 0.0045, abs(inset))) * has_field;
	float has_vent = step(0.86, pick);
	float in_vent = has_vent * step(abs(from_middle.x), half_size.x * 0.55) * step(abs(from_middle.y), half_size.y * 0.42);
	float vent = in_vent * smoothstep(0.22, 0.40, abs(fract(from_middle.x / 0.026) - 0.5));
	float bolt_away = length(half_size - abs(from_middle) - 0.026);
	float cup = 1.0 - smoothstep(0.0085, 0.0105, bolt_away);
	float bolt = 1.0 - smoothstep(0.0050, 0.0065, bolt_away);
	float rub = smoothstep(0.42, 0.70, fbm(uv + 0.3, 11.0, 5));
	float scratch = smoothstep(0.84, 0.96, noise(vec2(uv.x * 0.16 + uv.y * 0.05, uv.y), 128.0)) * smoothstep(0.5, 0.7, noise(uv, 7.0));
	float wear = (1.0 - smoothstep(0.004, 0.016, edge)) * (1.0 - seam) * (0.25 + 0.75 * rub);
	s.height = 0.5 + bevel * 0.08 + (hash(id + 6.0) - 0.5) * 0.03 - seam * 0.14 - groove * 0.05 - vent * 0.12 - (cup - bolt) * 0.06;
	float shade = 0.5 + (hash(id + 2.0) - 0.5) * 0.16 + (fbm(uv, 5.0, 6) - 0.5) * 0.14 - rub * 0.04;
	s.color = vec3(shade, clamp(max(wear, scratch * 0.45), 0.0, 1.0), max(seam, max(groove * 0.55, max(vent, (cup - bolt) * 0.7))));
	s.roughness = 0.5;
	s.metal = 0.0;
	s.occlusion = 1.0;
	return s;
}

// Gewebe für Anzug und Mantel: Köper, weiche Falten, vereinzelt hellere Fäden.
// Rot = Helligkeit, Grün = Abrieb, Blau = Tiefe zwischen den Fäden.
Surface fabric(vec2 uv) {
	Surface s;
	vec2 p = uv * 48.0;
	float over = mod(floor(p.x) + floor(p.y), 4.0) < 2.0 ? 1.0 : 0.0;
	vec2 f = fract(p) - 0.5;
	float thread = mix(1.0 - 4.0 * f.x * f.x, 1.0 - 4.0 * f.y * f.y, over);
	float fold = fbm(uv, 3.0, 5);
	float crease = 1.0 - abs(fbm(uv + vec2(0.3, 0.1), 4.0, 5) * 2.0 - 1.0);
	float rub = smoothstep(0.50, 0.75, fbm(uv + 0.6, 6.0, 5));
	s.height = 0.4 + thread * 0.035 + fold * 0.30 + smoothstep(0.80, 1.0, crease) * 0.07;
	s.color = vec3(0.5 + (thread - 0.6) * 0.18 + (fold - 0.5) * 0.09 + (hash(floor(p)) - 0.5) * 0.08, rub, 1.0 - thread);
	s.roughness = 0.9;
	s.metal = 0.0;
	s.occlusion = 1.0;
	return s;
}

// Aufgeweichter Boden: Erde, Kies, verrottetes Laub. Senken liegen tief und füllen sich.
Surface soil(vec2 uv) {
	Surface s;
	float big = fbm(uv, 3.0, 7);
	float clods = fbm(uv + 0.2, 17.0, 6);
	vec3 gravel = voronoi(uv, 64.0);
	vec3 pebbles = voronoi(uv + 0.4, 150.0);
	float stony = smoothstep(0.48, 0.62, fbm(uv + 0.7, 4.0, 6));
	float stone = (1.0 - smoothstep(0.18, 0.44, gravel.x)) * step(0.45, gravel.z) * stony;
	float pebble = (1.0 - smoothstep(0.16, 0.42, pebbles.x)) * (0.3 + 0.7 * stony);
	// Laub: kleine Ellipsen mit zufälliger Drehung
	float leaf = 0.0;
	float leaf_tone = 0.0;
	for (int k = 0; k < 2; k++) {
		float period = k == 0 ? 26.0 : 38.0;
		vec2 p = uv * period + float(k) * 0.5;
		vec2 cell = mod(floor(p), period);
		vec2 h = hash2(cell + float(k) * 31.0);
		vec2 q = fract(p) - 0.5 - (h - 0.5) * 0.35;
		float a = h.x * 6.283;
		q = vec2(q.x * cos(a) - q.y * sin(a), q.x * sin(a) + q.y * cos(a));
		float d = length(q / vec2(0.34, 0.15 * (1.0 - q.x * 1.3)));
		float here = (1.0 - smoothstep(0.88, 1.0, d)) * step(0.52, h.y);
		leaf = max(leaf, here * (1.0 - 0.35 * (1.0 - smoothstep(0.0, 0.03, abs(q.y)))));
		leaf_tone = here > 0.5 ? h.x : leaf_tone;
	}
	s.height = 0.30 + (big - 0.5) * 0.75 + (clods - 0.5) * 0.22 + stone * 0.14 + pebble * 0.05 + leaf * 0.05;
	vec3 earth = mix(vec3(0.135, 0.105, 0.075), vec3(0.255, 0.205, 0.150), smoothstep(0.25, 0.75, clods));
	s.color = earth * (0.80 + 0.4 * noise(uv, 300.0));
	s.color = mix(s.color, vec3(0.33, 0.315, 0.29) * (0.6 + gravel.z * 0.6), stone * 0.9);
	s.color = mix(s.color, vec3(0.30, 0.28, 0.25) * (0.5 + pebbles.z * 0.8), pebble * 0.55);
	s.color = mix(s.color, mix(vec3(0.24, 0.15, 0.065), vec3(0.42, 0.29, 0.11), leaf_tone), leaf * 0.85);
	s.color = mix(s.color, vec3(0.135, 0.140, 0.070), smoothstep(0.60, 0.74, fbm(uv + 0.33, 6.0, 7)) * 0.65);
	s.roughness = 0.88 - smoothstep(0.55, 0.35, big) * 0.30;
	s.metal = 0.0;
	s.occlusion = mix(0.65, 1.0, smoothstep(0.15, 0.50, s.height));
	return s;
}

// Autoblech und Behälter: Lackreste, großflächiger Rost, Läufer.
Surface rust(vec2 uv) {
	Surface s;
	float big = fbm(uv + 0.4, 3.0, 7);
	float fine = fbm(uv, 90.0, 4);
	float field = fbm(uv + 0.1, 4.0, 7) + drips(uv, fract(uv.y * 2.0), 0.55) * 0.10;
	float bare = smoothstep(0.500, 0.522, field);
	float halo = smoothstep(0.42, 0.515, field);
	float deep = smoothstep(0.62, 0.66, field);
	float blister = voronoi(uv, 70.0).x;
	s.height = 0.55 - bare * 0.05 - deep * 0.05 + bare * (fine - 0.5) * 0.18 + (1.0 - smoothstep(0.1, 0.4, blister)) * halo * 0.03;
	float shade = 0.50 + (big - 0.5) * 0.16 + (fine - 0.5) * 0.07;
	s.color = vec3(shade) * mix(vec3(1.0), vec3(0.86, 0.72, 0.58), halo * 0.8);
	vec3 brown = rust_color(uv * 1.0);
	s.color = mix(s.color, brown * 1.15, bare * 0.95);
	s.color *= 1.0 - deep * 0.35;
	s.color *= mix(vec3(1.0), vec3(0.62, 0.58, 0.52), smoothstep(0.48, 0.74, grunge(uv + 0.3, 3.0)) * 0.6);
	s.roughness = mix(0.42, 0.92, bare) + (fine - 0.5) * 0.12;
	s.metal = 0.15 * (1.0 - bare);
	s.occlusion = 1.0 - deep * 0.25;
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
		case 7: return hull(uv);
		case 8: return fabric(uv);
		case 9: return soil(uv);
		case 10: return rust(uv);
		default: return armor(uv);
	}
}

// Nur die Höhe. Beim Fels ist sie viel schneller berechnet als die ganze Oberfläche.
float get_height(vec2 uv) {
	return kind == 4 ? rock_height(fract(uv)) : evaluate(uv).height;
}

vec3 to_srgb(vec3 c) {
	return mix(c * 12.92, 1.055 * pow(c, vec3(1.0 / 2.4)) - 0.055, step(0.0031308, c));
}

void fragment() {
	if (kind == 11) {
		// Rauschen für Wolken, Nebel, Pfützen und Energie: weich, faserig, Zellen, fein
		float cells = voronoi(UV, 8.0).x;
		COLOR = vec4(fbm(UV, 4.0, 7), 1.0 - abs(fbm(UV + 0.3, 5.0, 6) * 2.0 - 1.0), cells, fbm(UV + 0.6, 16.0, 5));
	} else if (map == 0) {
		Surface s = evaluate(UV);
		// Die Farbwerte oben sind bereits so gewählt, wie sie im Bild erscheinen sollen.
		COLOR = vec4(clamp(s.color, 0.0, 1.0), clamp(s.height, 0.0, 1.0));
	} else if (map == 1) {
		float e = 1.0 / size;
		float depth = 0.055 * size / meters * (kind == 4 ? 3.2 : 1.0);
		float l = get_height(UV - vec2(e, 0.0));
		float r = get_height(UV + vec2(e, 0.0));
		float t = get_height(UV - vec2(0.0, e));
		float b = get_height(UV + vec2(0.0, e));
		vec3 n = normalize(vec3((l - r) * depth, (b - t) * depth, 2.0));
		COLOR = vec4(n * 0.5 + 0.5, 1.0);
	} else {
		Surface s = evaluate(UV);
		COLOR = vec4(s.occlusion, clamp(s.roughness, 0.04, 1.0), s.metal, 1.0);
	}
}
