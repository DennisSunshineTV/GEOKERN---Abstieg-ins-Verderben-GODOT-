shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, shadows_disabled, fog_disabled, depth_draw_never;
// Lichtkreis am Boden: weicher Schein mit klarer Kante, damit man sieht, wie weit er reicht.

instance uniform vec4 tint : source_color = vec4(0.72, 0.95, 1.0, 1.0);
instance uniform float power : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	float d = length(UV * 2.0 - 1.0);
	float edge = smoothstep(0.90, 0.965, d) * (1.0 - smoothstep(0.975, 1.0, d));
	float body = (1.0 - smoothstep(0.0, 0.97, d)) * 0.16 + 0.035 * step(d, 0.97);
	float sweep = pow(0.5 + 0.5 * sin(atan(UV.y - 0.5, UV.x - 0.5) * 2.0 - TIME * 1.6), 8.0) * 0.10 * step(d, 0.95);
	ALBEDO = tint.rgb * (edge * 0.7 + body + sweep * d) * power;
}
