shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, shadows_disabled;
// Laufende Pfeile auf einem Förderband. Lokal -Z zeigt zum Ende des Bandes.

uniform vec3 tint : source_color = vec3(1.0, 0.55, 0.14);
uniform float speed = 2.0;
uniform vec2 size = vec2(3.0, 20.0);

void fragment() {
	vec2 p = vec2((UV.x - 0.5) * size.x, (1.0 - UV.y) * size.y);
	float way = speed < 0.0 ? -1.0 : 1.0;
	float along = (p.y - TIME * speed) * way + abs(p.x) * 0.8;
	float step_length = 3.2;
	float t = fract(along / step_length) * step_length;
	float soft = fwidth(along) + 0.02;
	float arrow = smoothstep(0.0, soft, t) * (1.0 - smoothstep(0.34, 0.34 + soft, t));
	arrow *= 1.0 - smoothstep(size.x * 0.34, size.x * 0.36, abs(p.x));
	float ends = smoothstep(0.0, 1.2, p.y) * smoothstep(0.0, 1.2, size.y - p.y);
	ALBEDO = tint * arrow * ends * 0.55;
}
