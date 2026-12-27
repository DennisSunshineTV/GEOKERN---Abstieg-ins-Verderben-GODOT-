// Aufhelllicht für alles Bewegliche. Es hebt Figuren und Geräte vom dunklen Hintergrund
// ab, ohne dass dafür eine weitere Lampe gerechnet werden muss.

// Weiches Licht aus dem Raum: oben kühl und heller, unten schwach.
vec3 room_fill(vec3 albedo, float upward, float metal) {
	vec3 tone = mix(vec3(0.150, 0.140, 0.135), vec3(0.300, 0.340, 0.390), upward * 0.5 + 0.5);
	return albedo * tone * (1.0 - metal * 0.35);
}

// Pralles Sonnenlicht würde helle Haut ausbrennen: Starke Lampen wirken etwas schwächer.
vec3 tame_light(vec3 light) {
	return light / (1.0 + 0.06 * max(light.r, max(light.g, light.b)));
}

// Lichtkante, von oben stärker als von unten.
float edge_light(vec3 normal, vec3 view, float upward, float strength) {
	float edge = pow(1.0 - clamp(dot(normal, view), 0.0, 1.0), 3.5);
	return edge * strength * (0.45 + 0.75 * clamp(upward * 0.5 + 0.5, 0.0, 1.0));
}
