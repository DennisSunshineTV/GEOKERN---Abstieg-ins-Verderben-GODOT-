shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, shadows_disabled, fog_disabled, depth_draw_never;
// Strahlen: Zylinder entlang Y mit hellem Kern und laufender Energie.

instance uniform vec4 beam_color : source_color = vec4(0.3, 0.9, 1.0, 1.0);

void fragment() {
	float core = abs(dot(normalize(NORMAL), VIEW));
	float pulse = 0.85 + 0.15 * sin(UV.y * 60.0 - TIME * 45.0);
	ALBEDO = mix(beam_color.rgb, vec3(1.0), smoothstep(0.6, 1.0, core))
			* pow(core, 1.4) * 1.8 * pulse * beam_color.a;
}
