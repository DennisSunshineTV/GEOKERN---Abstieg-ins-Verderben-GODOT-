shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, shadows_disabled, fog_disabled, depth_draw_never;
// Körper aus Licht: Zeilen laufen nach oben, einzelne Streifen springen seitlich.
// COLOR.rgb ist der Farbton, COLOR.a die Helligkeit.

// Wie stark nur die Umrisse leuchten.
uniform float rim : hint_range(0.0, 1.0) = 0.0;
// Seitlicher Sprung gestörter Zeilen in Metern.
uniform float glitch = 0.0;
// Umdrehungen je Sekunde um die Hochachse.
uniform float spin = 0.0;
uniform float strength = 1.0;

varying vec3 local;

void vertex() {
	float angle = TIME * spin * TAU;
	mat2 turn = mat2(vec2(cos(angle), sin(angle)), vec2(-sin(angle), cos(angle)));
	VERTEX.xz = turn * VERTEX.xz;
	NORMAL.xz = turn * NORMAL.xz;
	local = VERTEX;
	float row = floor(VERTEX.y * 6.0);
	float jump = fract(sin(row * 91.7 + floor(TIME * 7.0) * 17.3 + NODE_POSITION_WORLD.x) * 43758.5);
	VERTEX.x += step(0.88, jump) * (jump - 0.94) * 16.0 * glitch;
}

void fragment() {
	float scan = 0.62 + 0.38 * sin(local.y * 70.0 - TIME * 6.0);
	float sweep = smoothstep(0.06, 0.0, abs(fract(local.y * 0.2 - TIME * 0.12) - 0.5));
	float edge = pow(1.0 - abs(dot(normalize(NORMAL), VIEW)), 1.6);
	// Aus der Nähe dünner, damit nichts den Weg verdeckt
	float near = smoothstep(0.8, 3.5, length(VERTEX));
	ALBEDO = COLOR.rgb * COLOR.a * strength * scan * (1.0 + sweep) * mix(1.0, 0.16 + edge * 1.5, rim) * near;
}
