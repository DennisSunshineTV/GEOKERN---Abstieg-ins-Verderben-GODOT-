shader_type spatial;
render_mode unshaded, blend_add, cull_back, shadows_disabled, fog_disabled;
// Leuchtende Geschosse: weißer Kern, farbiger Saum. Farbe kommt aus dem MultiMesh.

void fragment() {
	float core = clamp(dot(normalize(NORMAL), VIEW), 0.0, 1.0);
	ALBEDO = mix(COLOR.rgb, vec3(1.0), smoothstep(0.72, 1.0, core) * 0.85) * (0.35 + core * 1.1);
}
