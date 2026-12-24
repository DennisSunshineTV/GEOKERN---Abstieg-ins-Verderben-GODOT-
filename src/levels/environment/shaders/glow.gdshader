shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;
// Leuchtende Flächen: Lichtleisten, Anzeigen, Fenster. Farbe je Vertex,
// Alpha unter 1 lässt die Leuchte unruhig flackern.

uniform float strength = 1.7;

varying float flicker;

void vertex() {
	if (!OUTPUT_IS_SRGB) {
		COLOR.rgb = mix(pow((COLOR.rgb + 0.055) / 1.055, vec3(2.4)), COLOR.rgb / 12.92,
				lessThan(COLOR.rgb, vec3(0.04045)));
	}
	float t = TIME * 9.0 + COLOR.a * 200.0;
	float noise = sin(t) * sin(t * 2.7 + 1.0) * sin(t * 0.31);
	flicker = COLOR.a > 0.99 ? 1.0 : mix(1.0, 0.12, step(0.22, noise));
}

void fragment() {
	// Der heiße Kern zieht ins Weiße, der Rand behält die Farbe.
	float core = pow(clamp(dot(normalize(NORMAL), VIEW), 0.0, 1.0), 3.0) * 0.12;
	ALBEDO = mix(COLOR.rgb, vec3(1.0, 0.95, 0.85), core * COLOR.r) * strength * flicker;
}
