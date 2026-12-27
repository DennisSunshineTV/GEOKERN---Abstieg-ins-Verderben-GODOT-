shader_type spatial;
render_mode unshaded, blend_add, cull_front, shadows_disabled, fog_disabled, depth_draw_never, depth_test_disabled;
// Welle des Lichtscanners: zeichnet ein Raster auf alles, was sie gerade überstreicht.
// Das Netz ist eine große Kugel um den Betrachter, gerechnet wird mit der Tiefe des Bildes.

uniform sampler2D depth_map : hint_depth_texture, filter_nearest, repeat_disable;
uniform vec3 origin;
uniform float front = 0.0;
uniform float fade : hint_range(0.0, 1.0) = 0.0;
uniform vec3 tint : source_color = vec3(0.12, 0.85, 0.86);

float grid(vec2 p) {
	vec2 width = clamp(fwidth(p), vec2(0.0005), vec2(0.6));
	vec2 away = abs(fract(p - 0.5) - 0.5);
	vec2 line = 1.0 - smoothstep(vec2(0.012), vec2(0.012) + width * 1.4, away);
	return max(line.x, line.y) * (1.0 - smoothstep(0.25, 0.6, max(width.x, width.y)));
}

void fragment() {
	float depth = texture(depth_map, SCREEN_UV).r;
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	vec3 ndc = vec3(SCREEN_UV, depth) * 2.0 - 1.0;
#else
	vec3 ndc = vec3(SCREEN_UV * 2.0 - 1.0, depth);
#endif
	vec4 view = INV_PROJECTION_MATRIX * vec4(ndc, 1.0);
	vec3 world = (INV_VIEW_MATRIX * vec4(view.xyz / view.w, 1.0)).xyz;
	vec3 n = abs(normalize(cross(dFdx(world), dFdy(world)) + vec3(1e-6)));
	vec2 p = n.y > max(n.x, n.z) ? world.xz : (n.x > n.z ? world.zy : world.xy);
	float away = distance(world, origin);
	float behind = front - away;
	float trail = step(0.0, behind) * exp(-behind * 0.16);
	float edge = step(0.0, behind) * exp(-behind * 2.2);
	float near = smoothstep(1.2, 3.0, away);
	float glow = grid(p * 0.8) * trail * 0.60 + trail * 0.045 + edge * 0.40;
	ALBEDO = tint * glow * fade * near;
}
