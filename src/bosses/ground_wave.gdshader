shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, shadows_disabled, fog_disabled, depth_draw_never;
// Wand einer Druckwelle: unten hell, nach oben ausgefranst.

instance uniform vec4 shield_color : source_color = vec4(1.0, 0.5, 0.1, 1.0);

void fragment() {
	float up = 1.0 - UV.y;
	float flicker = 0.5 + 0.5 * sin(UV.x * 160.0 + TIME * 22.0) * sin(UV.x * 57.0 - TIME * 13.0);
	float body = pow(1.0 - up, 1.6) * (0.65 + flicker * 0.5);
	float base = smoothstep(0.16, 0.0, up);
	ALBEDO = mix(shield_color.rgb, vec3(1.0), base * 0.7) * (body + base) * step(up, 0.55 + flicker * 0.45);
}
