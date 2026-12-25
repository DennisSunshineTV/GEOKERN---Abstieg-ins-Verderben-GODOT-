shader_type spatial;
render_mode unshaded, blend_mix, shadows_disabled, depth_draw_never, fog_disabled;
// Weicher Schatten unter Figuren. Zeigt bei Sprüngen, wo man landet.

void fragment() {
	float r = length(UV * 2.0 - 1.0);
	ALBEDO = vec3(0.0);
	ALPHA = smoothstep(1.0, 0.15, r) * COLOR.a;
}
