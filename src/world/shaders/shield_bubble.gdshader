shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, shadows_disabled, fog_disabled, depth_draw_never;
// Schutzschild um einen Boss. Leuchtet am Rand und dort, wo gerade etwas aufprallt.

instance uniform vec4 tint : source_color = vec4(0.2, 0.8, 1.0, 1.0);
instance uniform float power : hint_range(0.0, 1.0) = 1.0;
instance uniform float hit : hint_range(0.0, 1.0) = 0.0;

varying vec3 local;

void vertex() {
	local = VERTEX;
}

void fragment() {
	float rim = pow(1.0 - abs(dot(normalize(NORMAL), VIEW)), 3.0);
	vec2 grid = abs(fract(vec2(atan(local.x, local.z) * 3.1831, local.y * 5.0) + vec2(floor(local.y * 5.0) * 0.5, 0.0)) - 0.5);
	float line = smoothstep(0.465, 0.5, max(grid.x, grid.y));
	float sweep = pow(0.5 + 0.5 * sin(local.y * 7.0 - TIME * 3.0), 10.0);
	ALBEDO = tint.rgb * power * (rim * 0.6 + line * (0.02 + rim * 0.2 + sweep * 0.10 + hit * 0.10) + hit * 0.05);
}
