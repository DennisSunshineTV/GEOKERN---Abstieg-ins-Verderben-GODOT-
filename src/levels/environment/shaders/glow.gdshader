shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;
// Leuchtende Flächen: Lichtleisten, Anzeigen, Fenster. Farbe je Vertex,
// Alpha unter 1 lässt die Leuchte unruhig flackern.

uniform float strength = 1.7;

// Rastermaß der Leuchtfelder in Metern.
const float CELL = 1.2;

varying float flicker;
varying vec3 world_position;
varying vec3 world_normal;

void vertex() {
	if (!OUTPUT_IS_SRGB) {
		COLOR.rgb = mix(pow((COLOR.rgb + 0.055) / 1.055, vec3(2.4)), COLOR.rgb / 12.92,
				lessThan(COLOR.rgb, vec3(0.04045)));
	}
	world_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	world_normal = abs(MODEL_NORMAL_MATRIX * NORMAL);
	float t = TIME * 9.0 + COLOR.a * 200.0;
	float noise = sin(t) * sin(t * 2.7 + 1.0) * sin(t * 0.31);
	flicker = COLOR.a > 0.99 ? 1.0 : mix(1.0, 0.12, step(0.22, noise));
}

void fragment() {
	// Der heiße Kern zieht ins Weiße, der Rand behält die Farbe.
	float core = pow(clamp(dot(normalize(NORMAL), VIEW), 0.0, 1.0), 3.0) * 0.12;
	// Große Flächen bestehen aus einzelnen Feldern mit schmaler Fuge und hellerer Mitte.
	vec2 p = world_normal.y > max(world_normal.x, world_normal.z) ? world_position.xz
			: vec2(world_normal.x > world_normal.z ? world_position.z : world_position.x, world_position.y);
	p /= CELL;
	vec2 inside = 0.5 - abs(fract(p) - 0.5);
	vec2 soft = max(fwidth(p), vec2(0.004));
	vec2 line = 1.0 - smoothstep(vec2(0.012), vec2(0.012) + soft * 1.5, inside);
	float visible = 1.0 - smoothstep(0.05, 0.25, max(soft.x, soft.y));
	float field = 0.90 + 0.16 * smoothstep(0.0, 0.42, min(inside.x, inside.y));
	field *= 1.0 - max(line.x, line.y) * 0.45;
	ALBEDO = mix(COLOR.rgb, vec3(1.0, 0.95, 0.85), core * COLOR.r) * strength * flicker * mix(0.97, field, visible);
}
