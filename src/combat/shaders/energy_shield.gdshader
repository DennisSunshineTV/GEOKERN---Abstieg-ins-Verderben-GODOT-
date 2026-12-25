shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, shadows_disabled, fog_disabled, depth_draw_never;
// Energieschild mit Wabenmuster. Auf Kugeln heller am Rand, auf Flächen am Saum.

instance uniform vec4 shield_color : source_color = vec4(0.25, 0.85, 1.0, 1.0);
instance uniform float shield_flash : hint_range(0.0, 1.0) = 0.0;
uniform float cells = 7.0;
uniform bool is_sphere = false;

float hexagons(vec2 p) {
	const vec2 s = vec2(1.0, 1.7320508);
	vec4 center = floor(vec4(p, p - vec2(0.5, 1.0)) / s.xyxy) + 0.5;
	vec4 offset = vec4(p - center.xy * s, p - (center.zw + 0.5) * s);
	vec2 h = dot(offset.xy, offset.xy) < dot(offset.zw, offset.zw) ? offset.xy : offset.zw;
	h = abs(h);
	return max(dot(h, s * 0.5), h.x);
}

void fragment() {
	vec2 p = UV * cells * (is_sphere ? vec2(3.0, 1.6) : vec2(1.0));
	float line = smoothstep(0.42, 0.5, hexagons(p));
	float wave = 0.5 + 0.5 * sin(UV.y * 14.0 - TIME * 5.0);
	float rim = is_sphere ? pow(1.0 - abs(dot(normalize(NORMAL), VIEW)), 2.2)
			: pow(max(abs(UV.x - 0.5), abs(UV.y - 0.5)) * 2.0, 6.0);
	float power = 0.07 + line * 0.28 + rim * 0.75 + wave * 0.05 + shield_flash * 0.7;
	ALBEDO = shield_color.rgb * power * shield_color.a;
}
