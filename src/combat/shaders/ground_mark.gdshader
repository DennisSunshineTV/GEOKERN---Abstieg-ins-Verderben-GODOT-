shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, shadows_disabled, fog_disabled, depth_draw_never;
// Kreise auf dem Boden: Warnflächen, Druckwellen und Landemarken.
// INSTANCE_CUSTOM: x = Füllung 0..1, y = Art (0 Warnfläche, 1 Druckwelle).

varying vec2 kind;

void vertex() {
	kind = INSTANCE_CUSTOM.xy;
}

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p);
	float edge = fwidth(r) * 1.5;
	float inside = 1.0 - smoothstep(1.0 - edge, 1.0, r);
	float rim = smoothstep(0.92 - edge, 0.92, r) * inside;
	float body = (1.0 - smoothstep(kind.x - edge, kind.x, r)) * 0.45;
	float stripes = step(0.5, fract((p.x + p.y) * 4.0)) * 0.1;
	float warning = rim + (body + stripes) * inside;
	float wave = smoothstep(0.55, 0.97, r) * inside;
	ALBEDO = COLOR.rgb * mix(warning, wave * wave * 1.6, kind.y) * COLOR.a;
}
