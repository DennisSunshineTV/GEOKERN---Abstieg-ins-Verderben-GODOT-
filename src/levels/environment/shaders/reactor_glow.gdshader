shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;
// Leuchtbänder der Maschine GEOKERN. Sie wechseln von Glutrot nach Blau (siehe GeokernMachine).

uniform float calm : hint_range(0.0, 1.0) = 0.0;
// Unruhe des Reaktors: Die Bänder pulsieren stärker.
uniform float strain : hint_range(0.0, 1.0) = 0.4;
uniform float strength = 1.7;

varying vec3 place;

void vertex() {
	if (!OUTPUT_IS_SRGB) {
		COLOR.rgb = mix(pow((COLOR.rgb + 0.055) / 1.055, vec3(2.4)), COLOR.rgb / 12.92,
				lessThan(COLOR.rgb, vec3(0.04045)));
	}
	place = VERTEX;
}

void fragment() {
	// Ladungen laufen als hellere Felder die Bänder entlang.
	float around = atan(place.z, place.x) * 14.0;
	float pulse = 0.5 + 0.5 * sin(around - TIME * mix(1.2, 7.0, strain));
	float light = mix(0.92, 0.45 + 0.9 * pulse * pulse, strain);
	vec3 cold = vec3(0.10, 0.46, 1.0) * max(COLOR.r, COLOR.g);
	ALBEDO = mix(COLOR.rgb, cold, calm) * light * strength;
}
