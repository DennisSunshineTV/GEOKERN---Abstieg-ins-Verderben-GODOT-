shader_type spatial;
render_mode unshaded, fog_disabled, shadows_disabled;
// Explosion des Erdkerns als Kulisse: Feuerball, der ständig nachquillt, Strahlen,
// Druckwelle und Höhlendunst. Alles auf einer großen Fläche hinter der Figur.

uniform sampler2D noise : repeat_enable, filter_linear;
// Breite und Höhe der Fläche, damit Kreise rund bleiben.
uniform vec2 size = vec2(120.0, 70.0);
uniform float radius = 13.0;
// Sekunden seit dem letzten Ausbruch.
uniform float burst = 100.0;

const vec3 NIGHT = vec3(0.012, 0.020, 0.030);
const vec3 TEAL = vec3(0.05, 0.20, 0.23);

// Weich zwischen den Bildpunkten, sonst zeichnet sich deren Raster im Feuer ab.
float smooth_noise(vec2 p) {
	vec2 pixels = vec2(textureSize(noise, 0));
	vec2 at = p * pixels + 0.5;
	vec2 part = fract(at);
	part = part * part * part * (part * (part * 6.0 - 15.0) + 10.0);
	return textureLod(noise, (floor(at) + part - 0.5) / pixels, 0.0).r;
}

float cloud(vec2 p) {
	return smooth_noise(p) * 0.62 + smooth_noise(p * 2.7 + 0.37) * 0.38;
}

// Rauschen, das endlos nach außen strömt: zwei versetzte Durchläufe blenden ineinander.
float outflow(vec2 p, float speed, float scale) {
	float a = fract(TIME * speed);
	float b = fract(TIME * speed + 0.5);
	float na = cloud(p * scale / (0.55 + a * 0.9) + 0.13);
	float nb = cloud(p * scale / (0.55 + b * 0.9) + 0.61);
	return mix(na, nb, abs(a * 2.0 - 1.0));
}

vec3 fire(float heat) {
	vec3 color = mix(vec3(0.020, 0.012, 0.012), vec3(0.24, 0.040, 0.014), smoothstep(0.05, 0.34, heat));
	color = mix(color, vec3(0.80, 0.20, 0.035), smoothstep(0.30, 0.62, heat));
	color = mix(color, vec3(1.0, 0.44, 0.085), smoothstep(0.58, 0.90, heat));
	return mix(color, vec3(1.1, 0.74, 0.30), smoothstep(0.90, 1.35, heat));
}

void fragment() {
	vec2 p = (UV - 0.5) * size;
	p.y = -p.y;
	float dist = length(p) / radius;
	vec2 way = p / max(length(p), 0.001);
	float kick = exp(-burst * 0.9);

	float big = outflow(p, 0.045, 0.021);
	float small = outflow(p + 7.0, 0.085, 0.058);
	float swirl = big * 0.68 + small * 0.32;

	// Feuerball mit ausgefranstem Rand
	float reach = 1.25 + kick * 0.40;
	float heat = 1.02 - dist / reach + (swirl - 0.5) * 3.2 * smoothstep(0.0, 0.45, dist);
	heat += kick * 0.22;
	float body = smoothstep(0.0, 0.22, heat);

	// Dunst und Fels der Höhle, vom Feuer angestrahlt
	float wall = cloud(p * 0.011 + 0.2);
	vec3 color = mix(NIGHT, TEAL, smoothstep(0.35, 0.8, wall) * 0.75);
	float glow = exp(-dist * 0.75) * (0.8 + kick * 0.9);
	color += vec3(1.0, 0.26, 0.05) * glow * (0.12 + wall * 0.55);

	// Strahlen
	float turn = texture(noise, way * 0.23 + vec2(TIME * 0.006, 0.0)).r;
	float rays = smoothstep(0.50, 0.74, turn) * exp(-dist * 0.55);
	color += vec3(1.0, 0.46, 0.14) * rays * (0.32 + kick * 0.7);

	// Rauch, der über dem Feuer aufsteigt und an den Rändern glimmt
	vec2 lifted = vec2(p.x, p.y - TIME * 0.55);
	float smoke = cloud(lifted * 0.026 + big * 0.10);
	float column = smoothstep(2.9, 0.9, dist) * smoothstep(0.40, 0.66, smoke);
	vec3 soot = mix(vec3(0.012, 0.013, 0.016), vec3(0.34, 0.075, 0.020), exp(-dist * 1.1) * (0.6 + kick));
	color = mix(color, soot, column * 0.85);

	color = mix(color, fire(heat) * (1.0 + kick * 0.35), body);
	color += vec3(1.0, 0.55, 0.20) * exp(-dist * dist * 6.0) * (0.35 + kick * 0.6);

	// Druckwelle
	float front = burst * 1.35;
	float ring = exp(-pow((dist - front) * 5.5, 2.0)) * exp(-burst * 0.75);
	color += mix(vec3(1.0, 0.52, 0.2), vec3(0.35, 0.95, 0.95), 0.35) * ring * 1.3;

	ALBEDO = color;
}
