shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, shadows_disabled, fog_disabled, depth_draw_never;
// Kraftfeld um eine Kampffläche. Oben löst es sich auf, in der Nähe der Figur wird es
// deutlich, damit man die Grenze sieht, ohne dass sie das Bild füllt.

uniform vec4 tint : source_color = vec4(1.0, 0.45, 0.1, 1.0);
uniform vec3 focus = vec3(0.0);
uniform float power : hint_range(0.0, 1.0) = 1.0;
uniform vec2 size = vec2(60.0, 8.0);
varying vec3 world;

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

float hexagons(vec2 p) {
	const vec2 s = vec2(1.0, 1.7320508);
	vec4 center = floor(vec4(p, p - vec2(0.5, 1.0)) / s.xyxy) + 0.5;
	vec4 offset = vec4(p - center.xy * s, p - (center.zw + 0.5) * s);
	vec2 h = dot(offset.xy, offset.xy) < dot(offset.zw, offset.zw) ? offset.xy : offset.zw;
	h = abs(h);
	return max(dot(h, s * 0.5), h.x);
}

void fragment() {
	float height = 1.0 - UV.y;
	float line = smoothstep(0.43, 0.5, hexagons(UV * size * 0.9));
	float near = 1.0 - smoothstep(1.5, 7.0, distance(world, focus));
	float base = exp(-height * size.y * 1.1);
	float sweep = pow(0.5 + 0.5 * sin(height * 9.0 - TIME * 2.4), 8.0);
	float glow = base * 0.9 + line * (0.05 + near * 0.45) + near * 0.07 + sweep * 0.05;
	ALBEDO = tint.rgb * glow * pow(1.0 - height, 1.4) * power;
}
