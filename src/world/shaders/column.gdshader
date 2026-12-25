shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, shadows_disabled, fog_disabled, depth_draw_never;
// Lichtsäule über Rücksetzpunkten, Sprungfeldern und Zielen.

instance uniform vec4 tint : source_color = vec4(0.12, 0.92, 0.88, 1.0);

void fragment() {
	float height = 1.0 - UV.y;
	float facing = abs(dot(normalize(NORMAL), VIEW));
	float stripes = 0.75 + 0.25 * sin(height * 30.0 - TIME * 6.0);
	ALBEDO = tint.rgb * tint.a * pow(1.0 - height, 2.0) * facing * stripes * 0.55;
}
