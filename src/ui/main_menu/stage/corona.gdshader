shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
// Schein um den Erdkern: Flammenzungen am Rand, Strahlen, Glutdunst und Druckwelle.

uniform sampler2D noise : repeat_enable, filter_linear;
// Kante der Fläche geteilt durch den Radius des Kerns.
uniform float extent = 7.0;
uniform float burst = 100.0;

void fragment() {
	vec2 p = (UV - 0.5) * extent;
	p.y = -p.y;
	float dist = length(p);
	vec2 way = p / max(dist, 0.001);
	float kick = exp(-burst * 0.8);
	float out_by = max(dist - 0.94, 0.0);

	// Zungen ziehen nach außen, dazu eine zweite, langsamere Lage
	float a = texture(noise, way * 0.42 + vec2(0.0, -dist * 0.10 + TIME * 0.022)).r;
	float b = texture(noise, way * 0.95 + vec2(dist * 0.13 - TIME * 0.035, 0.4)).r;
	float tongue = a * 0.62 + b * 0.38;
	float height = 0.10 + 0.95 * pow(smoothstep(0.38, 0.78, tongue), 2.0) * (1.0 + kick * 1.3);
	float flame = exp(-pow(out_by / height, 1.4) * 2.2) * smoothstep(0.80, 0.98, dist);
	vec3 color = mix(vec3(1.0, 0.24, 0.035), vec3(1.5, 0.80, 0.30), exp(-out_by * 5.0)) * flame * (0.42 + 0.5 * b + kick * 0.7);

	color += vec3(1.0, 0.30, 0.07) * exp(-out_by * 1.5) * (0.22 + kick * 0.45);
	color += vec3(0.55, 0.13, 0.04) * exp(-out_by * 0.62) * 0.16;

	float turn = texture(noise, way * 0.31 + vec2(TIME * 0.0045, 0.7)).r;
	float rays = smoothstep(0.50, 0.72, turn) * exp(-out_by * 0.75) * smoothstep(0.9, 1.3, dist);
	color += vec3(1.0, 0.46, 0.16) * rays * (0.13 + kick * 0.6);

	float front = 1.0 + burst * 1.25;
	float ring = exp(-pow((dist - front) * 7.0, 2.0)) * exp(-burst * 0.8);
	color += mix(vec3(1.0, 0.55, 0.22), vec3(0.35, 0.95, 0.95), 0.4) * ring * 1.1;

	// Zum Rand der Fläche hin aus
	vec2 border = smoothstep(vec2(0.5), vec2(0.36), abs(UV - 0.5));
	ALBEDO = color * border.x * border.y;
}
