shader_type sky;
// Abendhimmel nach dem Regen: tiefe Sonne, von hinten beleuchtete Wolken und die Umrisse
// einer zerstörten Stadt im Dunst. Die Stadt steht im Himmel, weil sie kilometerweit
// entfernt ist. Die Richtung der Sonne kommt vom Sonnenlicht des Levels.

uniform sampler2D noise_map : filter_linear_mipmap, repeat_enable;
uniform vec3 zenith : source_color = vec3(0.27, 0.33, 0.42);
uniform vec3 horizon : source_color = vec3(0.95, 0.62, 0.36);
uniform vec3 far_horizon : source_color = vec3(0.47, 0.47, 0.50);
uniform vec3 sun_color : source_color = vec3(1.0, 0.70, 0.38);
uniform vec3 cloud_shade : source_color = vec3(0.29, 0.29, 0.33);
uniform vec3 cloud_light : source_color = vec3(1.0, 0.74, 0.50);
uniform vec3 ground : source_color = vec3(0.20, 0.18, 0.16);
uniform float energy = 1.0;
uniform float sun_size = 1.0;
// Wie viel vom Himmel die Wolken bedecken.
uniform float cloudiness : hint_range(0.0, 1.0) = 0.55;
uniform float city_height = 1.0; // 0 = keine Stadt
uniform float aurora : hint_range(0.0, 1.0) = 0.0;

const float LAYERS = 3.0;

float hash(float n) {
	return fract(sin(n * 127.1) * 43758.5453);
}

float clouds(vec2 p, float drift) {
	float large = texture(noise_map, p * 0.055 + vec2(drift, drift * 0.3)).r;
	float middle = texture(noise_map, p * 0.15 + vec2(drift * 1.7, 0.37)).a;
	float small = texture(noise_map, p * 0.47 + vec2(drift * 2.6, 0.71)).a;
	return large * 0.52 + middle * 0.31 + small * 0.17;
}

// Wehende Vorhänge aus Polarlicht: unten eine scharfe grüne Kante, nach oben violett.
vec3 northern_lights(vec3 way) {
	vec2 p = way.xz / (way.y + 0.22);
	vec3 sum = vec3(0.0);
	for (float k = 0.0; k < 3.0; k += 1.0) {
		float fold = texture(noise_map, vec2(p.x * 0.05 + k * 0.31, TIME * 0.003 + k * 0.17)).r - 0.5;
		float ripple = texture(noise_map, vec2(p.x * 0.21 + k * 0.53, TIME * 0.007)).r - 0.5;
		float lift = p.y + 1.25 + k * 0.62 + fold * 2.2 + ripple * 0.35;
		float curtain = smoothstep(-0.05, 0.03, lift) * exp(-max(lift, 0.0) * (3.4 - k * 0.5));
		float rays = 0.25 + 1.5 * pow(texture(noise_map, vec2(p.x * 0.9 + ripple * 0.4 + k * 0.7, TIME * 0.005)).a, 1.6);
		sum += mix(vec3(0.08, 1.0, 0.50), vec3(0.50, 0.28, 1.0), clamp(lift * 1.7, 0.0, 1.0)) * curtain * rays * (1.0 - k * 0.22);
	}
	return sum * smoothstep(0.02, 0.16, way.y);
}

// Reihe von Hochhäusern. x: 1 = im Gebäude, y: Höhe im Gebäude von 0 bis 1.
vec2 skyline(float around, float elevation, float layer) {
	float count = mix(150.0, 62.0, layer / (LAYERS - 1.0));
	float place = around * count + layer * 7.3;
	float id = floor(place);
	float h = hash(id + layer * 31.0);
	float w = 0.32 + 0.18 * hash(id + 5.0);
	float across = fract(place) - 0.5 + (hash(id + 9.0) - 0.5) * 0.2;
	float top = (0.018 + 0.040 * h + 0.105 * h * h * h * h) * mix(0.8, 1.75, layer / (LAYERS - 1.0)) * city_height;
	// Abgebrochene Ecken und Aufbauten
	float step_id = floor(across * 14.0);
	top -= top * 0.22 * hash(step_id + id * 3.0) * step(0.45, hash(id + 2.0));
	float edge = 0.006 * count / 60.0;
	float inside = smoothstep(w, w - edge, abs(across)) * smoothstep(top, top - 0.0012, elevation);
	float mast = step(abs(across - 0.05), 0.012) * smoothstep(top * 1.25, top * 1.24, elevation) * step(0.7, h);
	float low = smoothstep(0.012 + 0.008 * hash(floor(place * 2.7)), 0.010, elevation);
	return vec2(max(max(inside, mast), low), clamp(elevation / max(top, 0.001), 0.0, 1.0));
}

void sky() {
	vec3 sun = LIGHT0_ENABLED ? LIGHT0_DIRECTION : normalize(vec3(0.2, 0.24, -0.95));
	float up = EYEDIR.y;
	float toward = max(dot(EYEDIR, sun), 0.0);
	float facing = dot(normalize(EYEDIR.xz + 0.0001), normalize(sun.xz)) * 0.5 + 0.5;
	vec3 low = mix(far_horizon, horizon, facing * facing);
	vec3 color = mix(low, zenith, pow(clamp(up, 0.0, 1.0), 0.48));
	vec3 glow = sun_color * (pow(toward, 5.0) * 0.20 + pow(toward, 40.0) * 0.45 + pow(toward, 260.0) * 0.9);
	color += glow;

	if (aurora > 0.0 && up > 0.03) {
		color += northern_lights(EYEDIR) * aurora;
	}
	float cover = 0.0;
	if (up > 0.005) {
		vec2 p = EYEDIR.xz / (up + 0.13);
		// Die Spiegelungen brauchen keine Bewegung, das spart die Neuberechnung.
		float drift = AT_CUBEMAP_PASS ? 0.0 : TIME * 0.0012;
		float body = clouds(p, drift);
		vec2 to_sun = normalize(sun.xz) * 0.55;
		float shadow = clouds(p + to_sun, drift);
		float edge = 0.62 - cloudiness * 0.30;
		cover = smoothstep(edge, edge + 0.13, body);
		// Zur Sonne hin dünne Stellen leuchten, dicke bleiben grau.
		float lit = clamp(0.42 + (body - shadow) * 3.6, 0.0, 1.0) * mix(0.35, 1.0, facing);
		float rim = cover * (1.0 - smoothstep(edge + 0.05, edge + 0.22, body));
		vec3 cloud = mix(cloud_shade, cloud_light, lit * lit * 0.85);
		cloud += sun_color * (rim * pow(toward, 3.0) * 0.9 + pow(toward, 14.0) * 0.35);
		cover *= smoothstep(0.005, 0.10, up);
		color = mix(color, cloud, cover * 0.92);
	}
	float disc = smoothstep(0.99925 - 0.0006 * sun_size, 0.99965 - 0.0006 * sun_size, toward);
	color += sun_color * disc * (AT_CUBEMAP_PASS ? 3.0 : 14.0) * (1.0 - cover * 0.6);

	if (city_height > 0.0 && up > -0.05) {
		float around = atan(EYEDIR.x, EYEDIR.z) / TAU + 0.5;
		float elevation = up / max(length(EYEDIR.xz), 0.001);
		for (float k = 0.0; k < LAYERS; k += 1.0) {
			vec2 house = skyline(around, elevation, k);
			if (house.x <= 0.0) {
				continue;
			}
			// Dunst verschluckt die fernen Reihen und unten auch die nahen.
			float haze = mix(0.93, 0.74, k / (LAYERS - 1.0));
			haze = mix(1.0, haze, smoothstep(0.0, 0.75, house.y));
			vec3 air = low * 0.86 + glow * 0.75;
			color = mix(color, mix(vec3(0.10, 0.095, 0.10), air, haze), house.x);
		}
	}
	vec3 mist = low * 0.82 + glow * 0.55;
	color = mix(color, mist, smoothstep(0.055, 0.0, abs(up)) * 0.75);
	COLOR = mix(color, ground, smoothstep(0.0, -0.12, up)) * energy;
}
