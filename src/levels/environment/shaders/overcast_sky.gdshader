shader_type sky;
// Schwere Regenwolken, die langsam über die Anlage ziehen, davor drei Bergketten im
// Dunst. Die Berge stehen im Himmel, weil sie kilometerweit entfernt sind.

uniform vec3 zenith : source_color = vec3(0.20, 0.23, 0.27);
uniform vec3 horizon : source_color = vec3(0.55, 0.60, 0.65);
uniform vec3 ground : source_color = vec3(0.16, 0.17, 0.19);
uniform sampler2D noise_map : filter_linear_mipmap, repeat_enable;
uniform float energy = 1.0;
// Schein von unten, etwa von Lava oder einer Explosion. Schwarz = kein Schein.
uniform vec3 glow_color : source_color = vec3(0.0);

group_uniforms mountains;
uniform float mountain_height = 1.0; // 0 = keine Berge
uniform vec3 rock_color : source_color = vec3(0.13, 0.15, 0.18);
uniform vec3 snow_color : source_color = vec3(0.60, 0.65, 0.71);
uniform vec3 haze_color : source_color = vec3(0.40, 0.45, 0.51);

const float LAYERS = 3.0;

// Kammhöhe einer Bergkette. around läuft einmal um den Horizont von 0 bis 1.
float ridge(float around, float layer) {
	float row = 0.17 + layer * 0.29;
	float broad = textureLod(noise_map, vec2(around * 2.0 + layer * 0.37, row), 0.0).r;
	float peaks = textureLod(noise_map, vec2(around * 5.0 + layer * 0.21, row + 0.4), 0.0).g;
	float detail = textureLod(noise_map, vec2(around * 23.0, row + 0.7), 0.0).a;
	return (0.02 + broad * 0.16 + peaks * peaks * 0.20 + detail * 0.035) * mix(0.62, 1.25, layer / (LAYERS - 1.0));
}

vec3 add_mountains(vec3 color, vec3 direction) {
	float around = atan(direction.x, direction.z) / TAU + 0.5;
	float elevation = direction.y / max(length(direction.xz), 0.001);
	// Von hinten nach vorn übereinander
	for (float k = LAYERS - 1.0; k >= 0.0; k -= 1.0) {
		float top = ridge(around, k) * mountain_height;
		float inside = smoothstep(0.0, 0.0022, top - elevation);
		if (inside <= 0.0) {
			continue;
		}
		float below = clamp((top - elevation) / max(top, 0.001), 0.0, 1.0);
		// Rinnen laufen vom Kamm schräg nach unten
		vec2 slope = vec2(around * 17.0 + (textureLod(noise_map, vec2(around * 9.0, below * 0.5), 0.0).r - 0.5) * 0.5, below * 0.8 + k * 0.3);
		float gully = textureLod(noise_map, slope, 0.0).g;
		float fine = textureLod(noise_map, slope * vec2(3.0, 2.0), 0.0).a;
		float light = clamp(0.55 + (gully - textureLod(noise_map, slope + vec2(0.035, 0.02), 0.0).g) * 2.0, 0.3, 1.15);
		float snow = smoothstep(0.40, 0.62, fine * 0.5 + gully * 0.35 + (0.32 - below) * 0.5);
		vec3 mountain = mix(rock_color * (0.6 + fine * 0.9), snow_color, snow) * light;
		float drift = textureLod(noise_map, vec2(around * 3.0, elevation * 0.8 + k * 0.4), 0.0).r;
		float haze = mix(0.62, 0.84, k / (LAYERS - 1.0));
		haze = mix(haze, 1.0, smoothstep(0.15, 1.0, below + (drift - 0.5) * 0.7));
		color = mix(color, mix(mountain, haze_color, haze), inside);
	}
	return color;
}

void sky() {
	float up = EYEDIR.y;
	vec3 color = mix(horizon, zenith, pow(clamp(up, 0.0, 1.0), 0.55));
	if (up > 0.01) {
		vec2 p = EYEDIR.xz / (up + 0.22);
		// Die Spiegelungen brauchen keine Bewegung, das spart die Neuberechnung.
		float drift = AT_CUBEMAP_PASS ? 0.0 : TIME * 0.004;
		float large = texture(noise_map, p * 0.10 + vec2(drift, drift * 0.4)).r;
		float small = texture(noise_map, p * 0.31 + vec2(drift * 2.2, 0.3)).a;
		float cloud = smoothstep(0.30, 0.72, large * 0.72 + small * 0.28);
		float lit = smoothstep(0.38, 0.72, small * 0.5 + large * 0.5) * (1.0 - smoothstep(0.05, 0.9, up));
		color += glow_color * lit * lit;
		color *= mix(0.62, 1.32, mix(0.5, cloud, smoothstep(0.0, 0.22, up)));
	}
	if (mountain_height > 0.0 && up > -0.05) {
		color = add_mountains(color, EYEDIR);
	}
	COLOR = mix(color, ground, smoothstep(0.02, -0.12, up)) * energy;
}
