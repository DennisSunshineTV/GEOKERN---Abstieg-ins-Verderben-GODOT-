shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, shadows_disabled, fog_disabled, depth_draw_never;
// Lichtblitze, die immer zur Kamera zeigen. INSTANCE_CUSTOM.x dreht sie.

void vertex() {
	float size = length(MODEL_MATRIX[0].xyz);
	float turn = INSTANCE_CUSTOM.x;
	mat2 spin = mat2(vec2(cos(turn), sin(turn)), vec2(-sin(turn), cos(turn)));
	vec3 center = (VIEW_MATRIX * vec4(MODEL_MATRIX[3].xyz, 1.0)).xyz;
	// Etwas nach vorn rücken, damit Blitze an Wänden nicht halb verschwinden.
	// Die scheinbare Größe bleibt dabei gleich und füllt nie das ganze Bild.
	float distance_to_eye = max(length(center), 0.01);
	float forward = min(size * 0.6, distance_to_eye * 0.6);
	size = min(size, distance_to_eye * 0.75) * (distance_to_eye - forward) / distance_to_eye;
	center *= (distance_to_eye - forward) / distance_to_eye;
	COLOR.a *= smoothstep(0.4, 2.5, distance_to_eye);
	POSITION = PROJECTION_MATRIX * vec4(center + vec3(spin * VERTEX.xy, 0.0) * size, 1.0);
}

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p);
	float glow = pow(max(1.0 - r, 0.0), 2.2);
	float star = max(1.0 - abs(p.x) * 9.0, 0.0) * max(1.0 - abs(p.y), 0.0)
			+ max(1.0 - abs(p.y) * 9.0, 0.0) * max(1.0 - abs(p.x), 0.0);
	ALBEDO = (mix(COLOR.rgb, vec3(1.0), smoothstep(0.35, 0.9, glow)) * glow * 1.6
			+ COLOR.rgb * star * star * 0.5) * COLOR.a;
}
