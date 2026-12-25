shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
// Funken und Glut, die an der Kamera vorbeitreiben. INSTANCE_CUSTOM: drei Zufallswerte
// für die Lage und einer für Größe und Tempo.

uniform vec3 area = vec3(16.0, 9.0, 9.0);

varying float shine;

void vertex() {
	vec3 at = INSTANCE_CUSTOM.xyz;
	float own = INSTANCE_CUSTOM.w;
	float t = TIME * (0.035 + own * 0.06);
	at = fract(at + vec3(-t * 0.5, t, t * 0.8));
	at = (at - 0.5) * area;
	at.x += sin(TIME * (0.6 + own) + own * 40.0) * 0.35;
	float size = 0.012 + own * own * 0.034;
	vec3 view = (MODELVIEW_MATRIX * vec4(at, 1.0)).xyz;
	POSITION = PROJECTION_MATRIX * vec4(view + vec3(VERTEX.xy, 0.0) * size, 1.0);
	shine = 0.45 + 0.55 * sin(TIME * (2.0 + own * 5.0) + own * 90.0);
	shine *= smoothstep(-0.8, -2.2, view.z);
}

void fragment() {
	float glow = max(1.0 - length(UV * 2.0 - 1.0), 0.0);
	ALBEDO = mix(vec3(1.0, 0.32, 0.06), vec3(1.0, 0.85, 0.55), glow) * glow * glow * shine * 2.6;
}
