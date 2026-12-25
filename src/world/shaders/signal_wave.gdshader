shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, shadows_disabled, fog_disabled, depth_draw_never;
// Schwebende Anzeige eines Funksignals. Echte Signale schwingen ruhig und gleichmäßig,
// falsche zacken, springen und reißen ab.

instance uniform vec4 tint : source_color = vec4(0.12, 0.92, 0.88, 1.0);
instance uniform float forgery : hint_range(0.0, 1.0) = 0.0;

float hash(float n) {
	return fract(sin(n * 78.233) * 43758.5453);
}

void vertex() {
	// Dreht sich um die Hochachse zur Kamera.
	vec3 toward = INV_VIEW_MATRIX[3].xyz - MODEL_MATRIX[3].xyz;
	vec3 z = normalize(vec3(toward.x, 0.0, toward.z));
	vec3 x = cross(vec3(0.0, 1.0, 0.0), z);
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(vec4(x, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(z, 0.0), MODEL_MATRIX[3]);
}

void fragment() {
	vec2 p = vec2(UV.x * 2.0 - 1.0, 1.0 - UV.y * 2.0);
	float calm = sin(p.x * 9.0 - TIME * 4.0) * 0.45;
	float step_index = floor(p.x * 11.0) + floor(TIME * 8.0) * 13.0;
	float jagged = mix(hash(step_index), hash(step_index + 1.0), fract(p.x * 11.0)) * 1.5 - 0.75;
	float wave = mix(calm, jagged, forgery);
	float thickness = mix(0.05, 0.09, forgery);
	float line = 1.0 - smoothstep(thickness * 0.4, thickness, abs(p.y - wave));
	float dropout = mix(1.0, step(0.22, hash(floor(p.x * 6.0) + floor(TIME * 5.0) * 7.0)), forgery);
	vec2 border = 1.0 - abs(p);
	float frame = 1.0 - smoothstep(0.02, 0.05, min(border.x * 2.0, border.y));
	float scan = 0.7 + 0.3 * sin(UV.y * 80.0 - TIME * 6.0);
	ALBEDO = tint.rgb * (line * dropout * 1.8 + frame * 0.7 + 0.07 * scan);
}
