shader_type spatial;
render_mode cull_disabled;
// Ein Material für die ganze Figur. Die Werte je Bauteil stehen in den Vertexdaten
// (siehe MeshSculptor).

uniform float emission_strength = 0.95;
uniform vec3 rim_color : source_color = vec3(0.35, 0.75, 0.8);
uniform float rim_strength : hint_range(0.0, 1.0) = 0.12;
// Unter 1 löst sich die Figur in ein Punktraster auf, wenn die Kamera sehr nah ist.
uniform float visibility : hint_range(0.0, 1.0) = 1.0;

void vertex() {
	if (!OUTPUT_IS_SRGB) {
		COLOR.rgb = mix(pow((COLOR.rgb + 0.055) / 1.055, vec3(2.4)), COLOR.rgb / 12.92,
				lessThan(COLOR.rgb, vec3(0.04045)));
	}
}

void fragment() {
	if (visibility < 0.99 && !IN_SHADOW_PASS) {
		float dither = fract(52.9829189 * fract(dot(floor(FRAGCOORD.xy), vec2(0.06711056, 0.00583715))));
		if (dither >= visibility) {
			discard;
		}
	}
	ALBEDO = COLOR.rgb * (1.0 - UV2.x * 0.85);
	METALLIC = UV.x;
	ROUGHNESS = UV.y;
	// Feiner Lichtsaum löst die dunkle Figur auch vor dunklem Hintergrund ab.
	float rim = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.5) * rim_strength;
	EMISSION = COLOR.rgb * UV2.x * emission_strength + rim_color * rim;
}
