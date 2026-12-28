shader_type spatial;
render_mode unshaded, blend_premul_alpha, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
// Flammenzunge, die immer zur Kamera zeigt: heißer Kern, Rand in der Farbe der Waffe,
// am Ende etwas Ruß. INSTANCE_CUSTOM trägt Versatz im Rauschen und Alter (0 bis 1).

uniform sampler2D noise_map : filter_linear_mipmap, repeat_enable;
varying flat vec2 life;
varying flat float near;

void vertex() {
	life = INSTANCE_CUSTOM.xy;
	vec3 center = (MODELVIEW_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	float size = length(MODEL_MATRIX[0].xyz);
	// Direkt vor der Kamera verblassen sie, damit nie das ganze Bild brennt.
	near = smoothstep(0.5, 2.2, length(center));
	POSITION = PROJECTION_MATRIX * vec4(center + vec3(VERTEX.xy * size, 0.0), 1.0);
}

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float turn = life.x * 6.283;
	vec2 spin = mat2(vec2(cos(turn), sin(turn)), vec2(-sin(turn), cos(turn))) * p;
	float swirl = texture(noise_map, spin * 0.13 + life.x * 7.0 + vec2(0.0, life.y * 0.08)).r;
	float fine = texture(noise_map, spin * 0.34 + life.x * 3.0 - vec2(life.y * 0.1, 0.0) + swirl * 0.1).a;
	float body = swirl * 0.6 + fine * 0.4;
	// Mit dem Alter frisst sich das Feuer von außen auf.
	float edge = length(p) + (0.5 - body) * 1.5 + life.y * 0.45;
	float shape = smoothstep(0.95, 0.35, edge) * smoothstep(1.0, 0.8, length(p));
	float heat = clamp((1.0 - edge) * 1.5 * (1.0 - life.y * 0.7), 0.0, 1.0);
	vec3 rim = COLOR.rgb * vec3(1.0, 0.75, 0.5);
	vec3 fire = mix(rim, vec3(1.0, 0.47, 0.1), smoothstep(0.15, 0.6, heat));
	fire = mix(fire, vec3(1.0, 0.88, 0.58), smoothstep(0.62, 1.0, heat));
	float fade = (1.0 - smoothstep(0.55, 1.0, life.y)) * near;
	// Hohe Deckkraft, damit viele Zungen übereinander nicht zu Weiß werden.
	ALBEDO = fire * shape * fade * (0.5 + heat * 0.75);
	ALPHA = shape * fade * 0.9;
}
