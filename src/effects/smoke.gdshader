shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, shadows_disabled, depth_draw_never;
// Rauchballen, rund und zur Kamera gedreht. Farbe und Deckkraft kommen vom Partikel.

void vertex() {
	mat4 to_camera = mat4(normalize(INV_VIEW_MATRIX[0]) * length(MODEL_MATRIX[0]),
			normalize(INV_VIEW_MATRIX[1]) * length(MODEL_MATRIX[1]),
			normalize(INV_VIEW_MATRIX[2]) * length(MODEL_MATRIX[2]), MODEL_MATRIX[3]);
	MODELVIEW_MATRIX = VIEW_MATRIX * to_camera;
}

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float lump = sin(p.x * 5.0 + COLOR.a * 4.0) * sin(p.y * 6.0) * 0.12;
	float body = smoothstep(1.0, 0.15, length(p) + lump);
	ALBEDO = COLOR.rgb * (0.8 - p.y * 0.35);
	ALPHA = body * COLOR.a;
}
