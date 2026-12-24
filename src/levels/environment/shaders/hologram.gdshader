shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_add, shadows_disabled;
// Projektion aus Licht: feine Linien, die flimmern und nach oben ausdünnen.

uniform vec3 color : source_color = vec3(1.0, 0.6, 0.2);
uniform float strength = 1.0;

varying vec3 local;

void vertex() {
	local = VERTEX;
}

void fragment() {
	float scan = 0.65 + 0.35 * sin(local.y * 90.0 - TIME * 7.0);
	float sweep = smoothstep(0.12, 0.0, abs(fract(local.y * 0.22 - TIME * 0.13) - 0.5) * 2.0 - 0.02);
	float unrest = 0.9 + 0.1 * sin(TIME * 23.0) * sin(TIME * 7.3);
	ALBEDO = color * strength * scan * unrest * (1.0 + sweep * 1.5) * COLOR.r;
}
