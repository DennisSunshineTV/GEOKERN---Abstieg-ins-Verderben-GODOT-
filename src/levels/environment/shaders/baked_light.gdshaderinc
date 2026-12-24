// Vorberechnetes Lampenlicht, erzeugt von tools/levels/level_lighting.gd.
//
// CUSTOM0: rgb = Lampenlicht, a = sichtbarer Himmel (dunkelt das Umgebungslicht ab)
// CUSTOM1: xyz = Hauptrichtung des Lampenlichts, a = Nässe (1 = offener Regen)

varying vec4 baked;
varying vec4 baked_direction;

// Der Compatibility-Renderer erwartet Vertexfarben unverändert, Forward+ linear.
vec3 vertex_color(vec3 c, bool output_is_srgb) {
	return output_is_srgb ? c : mix(pow((c + 0.055) / 1.055, vec3(2.4)), c / 12.92, lessThan(c, vec3(0.04045)));
}

// Zieht eine Fläche zur Kamera, ohne dass sie sich im Bild verschiebt. So flackert
// nichts, wo Flächen aufeinander liegen. Schattenkarten (parallele Projektion) bleiben gleich.
vec4 pull_forward(vec4 view_position, mat4 projection, float priority) {
	float is_perspective = 1.0 - projection[3][3];
	view_position.xyz *= 1.0 - 0.0005 * priority * is_perspective;
	return projection * view_position;
}

// Streuung mit Relief, dazu Glanz aus der gespeicherten Hauptrichtung.
vec3 shade_baked(vec4 light, vec3 toward, vec3 flat_normal, vec3 normal, vec3 view, vec3 albedo,
		float roughness, float metal, float shine_amount) {
	float focus = length(toward);
	float relief = clamp(1.0 + dot(normal - flat_normal, toward) * 1.6, 0.0, 2.5);
	vec3 result = light.rgb * relief * albedo * (1.0 - metal * 0.7);
	float a = max(roughness * roughness, 0.02);
	float n_h = max(dot(normal, normalize(toward / max(focus, 0.001) + view)), 0.0);
	float d = n_h * n_h * (a * a - 1.0) + 1.0;
	float gloss = min(a * a / (d * d) * 0.08, 2.0) * shine_amount;
	float fresnel = 0.04 + 0.96 * pow(1.0 - clamp(dot(normal, view), 0.0, 1.0), 5.0);
	return result + light.rgb * gloss * focus * mix(vec3(0.25 + fresnel), albedo * 3.0, metal);
}
