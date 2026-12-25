shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, shadows_disabled, fog_disabled, depth_draw_never;
// Projizierte Wand. Fest wirkt sie dicht und flimmert rot, durchlässig bleiben nur dünne Linien.

instance uniform vec4 tint : source_color = vec4(1.0, 0.2, 0.12, 1.0);
// 0 = durchlässig, 1 = gefährlich.
instance uniform float solidity : hint_range(0.0, 1.0) = 1.0;
instance uniform vec2 size = vec2(2.0, 3.0);

void fragment() {
	vec2 p = UV * size;
	vec2 border = min(p, size - p);
	float frame = 1.0 - smoothstep(0.02, 0.09, min(border.x, border.y));
	float lines = 0.5 + 0.5 * sin(p.y * 42.0 - TIME * 9.0);
	// Zeilen springen seitlich wie bei gestörtem Empfang
	float row = floor(p.y * 7.0);
	float jump = fract(sin(row * 91.7 + floor(TIME * 9.0) * 17.3) * 43758.5);
	vec2 cell = abs(fract(vec2(p.x * 1.6 + step(0.86, jump) * jump, p.y * 1.6)) - 0.5);
	float cross_line = smoothstep(0.42, 0.5, max(cell.x, cell.y));
	float body = mix(0.02, 0.24 + 0.20 * lines + step(0.93, jump) * 0.4, solidity);
	ALBEDO = tint.rgb * (body + cross_line * mix(0.03, 0.4, solidity) + frame * mix(0.28, 1.2, solidity));
}
