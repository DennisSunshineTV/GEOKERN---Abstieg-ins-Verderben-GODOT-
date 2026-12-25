shader_type spatial;
render_mode unshaded, shadows_disabled, fog_disabled;
// Der Erdkern: dunkle Schollen auf flüssigem Metall. Beim Ausbruch klaffen die Risse auf.

uniform sampler2D noise : repeat_enable, filter_linear;
uniform float burst = 100.0;

varying vec3 local;

vec3 scatter(vec3 cell) {
	vec3 p = vec3(dot(cell, vec3(127.1, 311.7, 74.7)), dot(cell, vec3(269.5, 183.3, 246.1)), dot(cell, vec3(113.5, 271.9, 124.6)));
	return fract(sin(p) * 43758.5453);
}

// Abstand zum Rand der nächsten Scholle (x) und deren Zufallswert (y).
vec2 plates(vec3 p) {
	vec3 cell = floor(p);
	vec3 part = p - cell;
	float first = 8.0;
	float second = 8.0;
	float id = 0.0;
	for (int x = -1; x <= 1; x++) {
		for (int y = -1; y <= 1; y++) {
			for (int z = -1; z <= 1; z++) {
				vec3 at = vec3(float(x), float(y), float(z));
				vec3 own = scatter(cell + at);
				vec3 way = at + own - part;
				float d = dot(way, way);
				if (d < first) {
					second = first;
					first = d;
					id = own.x;
				} else {
					second = min(second, d);
				}
			}
		}
	}
	return vec2(sqrt(second) - sqrt(first), id);
}

void vertex() {
	local = VERTEX;
}

void fragment() {
	vec3 n = normalize(local);
	float kick = exp(-burst * 0.55) * smoothstep(0.0, 0.12, burst);
	float swirl = texture(noise, n.xy * 0.6 + n.z * 0.35 + TIME * 0.006).r;
	float fine = texture(noise, n.zy * 1.7 - n.x * 0.8 - TIME * 0.010).r;
	vec2 plate = plates(n * 2.3 + (swirl - 0.5) * 0.7);

	float width = 0.030 + 0.13 * smoothstep(0.56, 0.74, swirl) + kick * 0.15;
	float gap = 1.0 - smoothstep(width * 0.55, width, plate.x);
	float ember = exp(-max(plate.x - width, 0.0) * 9.0);

	// Schollen: rauer, dunkler Fels, an den Rändern durchgeglüht
	float light = 0.5 + 0.5 * dot(n, normalize(vec3(-0.35, 0.8, 0.5)));
	vec3 crust = mix(vec3(0.050, 0.026, 0.022), vec3(0.16, 0.070, 0.042), fine) * (0.45 + 0.9 * light) * (0.7 + 0.6 * plate.y);
	float scar = 1.0 - smoothstep(0.0, 0.035, abs(fine - 0.5));
	crust += vec3(1.0, 0.26, 0.04) * (ember * ember * (0.50 + kick) + scar * 0.16 * swirl);

	float heat = 0.46 + (fine - 0.5) * 1.5 + 0.18 * sin(TIME * 0.9 + plate.y * 20.0) + kick * 0.5;
	vec3 melt = mix(vec3(1.0, 0.20, 0.02), vec3(1.6, 0.72, 0.18), smoothstep(0.2, 0.8, heat));
	melt = mix(melt, vec3(2.0, 1.45, 0.80), smoothstep(0.75, 1.25, heat));
	vec3 color = mix(crust, melt, gap);

	float rim = pow(1.0 - max(dot(normalize(NORMAL), VIEW), 0.0), 1.9);
	color += vec3(1.0, 0.33, 0.08) * rim * (0.55 + kick * 1.2);
	ALBEDO = color;
}
